use std::borrow::Cow;
use std::fmt::Write;
use std::path::PathBuf;
use std::process::Stdio;
use std::time::Duration;
use std::{env, fs, process};

use dian_db::MIGRATOR;
use sqlx::migrate::{Migration, MigrationType, Migrator};
use sqlx::{AssertSqlSafe, MySqlPool, SqlStr};
use tokio::io::copy_bidirectional;
use tokio::net::{TcpListener, TcpStream};
use tokio::process::Command;
use tokio::time::sleep;

struct Released {
    version: i64,
    description: &'static str,
    sql: &'static str,
    checksum: &'static str,
}

const RELEASED: [Released; 2] = [
    Released {
        version: 1,
        description: "apidian",
        sql: include_str!(concat!(
            env!("CARGO_MANIFEST_DIR"),
            "/migrations/0001_apidian.sql"
        )),
        checksum: "316be312eb5505d70f2e8548cc06d45ae9f5d8b4635c8a9e01f64a04ef88e46da9f55417615b0b8ec81a42a1f8fc8408",
    },
    Released {
        version: 2,
        description: "webhooks",
        sql: include_str!(concat!(
            env!("CARGO_MANIFEST_DIR"),
            "/migrations/0002_webhooks.sql"
        )),
        checksum: "5d3452ebef6509cd47467124d8567ef7ff840757c6361952d9ef0669b1871c0d1c34439891315f9e2740e3e95180442f",
    },
];

type History = Vec<(i64, String, bool, String)>;

fn simple(version: i64, description: &'static str, sql: &'static str) -> Migration {
    Migration::new(
        version,
        Cow::Borrowed(description),
        MigrationType::Simple,
        SqlStr::from_static(sql),
        false,
    )
}

fn legacy() -> Migrator {
    Migrator::with_migrations(
        RELEASED
            .iter()
            .map(|released| simple(released.version, released.description, released.sql))
            .collect(),
    )
}

fn hex(bytes: &[u8]) -> String {
    bytes.iter().fold(String::new(), |mut hex, byte| {
        let _ = write!(hex, "{byte:02x}");
        hex
    })
}

fn released_history() -> History {
    RELEASED
        .iter()
        .map(|released| {
            (
                released.version,
                released.description.to_owned(),
                true,
                released.checksum.to_owned(),
            )
        })
        .collect()
}

fn server() -> String {
    env::var("DIAN_DB_TEST_SERVER")
        .expect("DIAN_DB_TEST_SERVER names the test MariaDB host and port")
}

fn scratch(name: &str) -> PathBuf {
    PathBuf::from(env!("CARGO_TARGET_TMPDIR")).join(name)
}

async fn fresh(name: &str) -> String {
    let server = format!("mysql://root@{}", server());
    let admin = MySqlPool::connect(&server).await.expect("test server");
    sqlx::raw_sql(AssertSqlSafe(format!(
        "DROP DATABASE IF EXISTS {name}; CREATE DATABASE {name}"
    )))
    .execute(&admin)
    .await
    .expect("fresh database");
    admin.close().await;
    format!("{server}/{name}")
}

async fn migrated_by(migrator: Migrator, name: &str) -> String {
    let url = fresh(name).await;
    let pool = MySqlPool::connect(&url).await.expect("database");
    migrator.run(&pool).await.expect("prior migrations");
    pool.close().await;
    url
}

async fn history(url: &str) -> History {
    let pool = MySqlPool::connect(url).await.expect("migrated database");
    let rows: Vec<(i64, String, bool, Vec<u8>)> = sqlx::query_as(
        "SELECT version, description, success, checksum FROM _sqlx_migrations ORDER BY version",
    )
    .fetch_all(&pool)
    .await
    .expect("migration history");
    pool.close().await;
    rows.into_iter()
        .map(|(version, description, success, checksum)| {
            (version, description, success, hex(&checksum))
        })
        .collect()
}

fn dian_db() -> Command {
    let mut command = Command::new(env!("CARGO_BIN_EXE_dian-db"));
    command
        .env_remove("DATABASE_URL_FILE")
        .env_remove("DATABASE_URL")
        .stderr(Stdio::piped());
    command
}

async fn run(command: &mut Command) -> (bool, String) {
    let output = command.output().await.expect("dian-db runs");
    (
        output.status.success(),
        String::from_utf8(output.stderr).expect("UTF-8 diagnostics"),
    )
}

#[test]
fn embedded_migrations_are_the_released_ones() {
    assert_eq!(format!("{MIGRATOR:?}"), format!("{:?}", legacy()));
    let embedded: Vec<_> = MIGRATOR
        .iter()
        .map(|migration| {
            (
                migration.version,
                migration.description.as_ref(),
                migration.migration_type,
                migration.no_tx,
                hex(&migration.checksum),
            )
        })
        .collect();
    let released: Vec<_> = RELEASED
        .iter()
        .map(|released| {
            (
                released.version,
                released.description,
                MigrationType::Simple,
                false,
                released.checksum.to_owned(),
            )
        })
        .collect();
    assert_eq!(embedded, released);
}

#[tokio::test]
async fn keeps_the_history_written_by_the_legacy_backend() {
    let url = migrated_by(legacy(), "dian_db_legacy").await;
    let file = scratch("legacy.url");
    fs::write(&file, format!("{url}\n")).expect("URL file");
    let (success, diagnostics) = run(dian_db().env("DATABASE_URL_FILE", &file)).await;
    assert!(success, "{diagnostics}");
    assert_eq!(history(&url).await, released_history());
}

#[tokio::test]
async fn refuses_a_database_whose_history_was_modified() {
    let modified = Migrator::with_migrations(vec![simple(1, "apidian", "SELECT 1")]);
    let url = migrated_by(modified, "dian_db_modified").await;
    assert_eq!(
        run(dian_db().env("DATABASE_URL", &url)).await,
        (
            false,
            "dian-db: migration 1 was previously applied but has been modified\n".to_owned()
        )
    );
}

#[tokio::test]
async fn migrates_an_empty_database_named_by_database_url() {
    let url = fresh("dian_db_empty").await;
    let (success, diagnostics) = run(dian_db().env("DATABASE_URL", &url)).await;
    assert!(success, "{diagnostics}");
    assert_eq!(history(&url).await, released_history());
}

#[tokio::test]
async fn waits_for_a_server_that_starts_late() {
    let url = fresh("dian_db_late").await;
    let address = TcpListener::bind("127.0.0.1:0")
        .await
        .expect("free port")
        .local_addr()
        .expect("port");
    let child = dian_db()
        .env(
            "DATABASE_URL",
            format!("mysql://root@{address}/dian_db_late"),
        )
        .spawn()
        .expect("dian-db starts");
    sleep(Duration::from_secs(1)).await;
    let listener = TcpListener::bind(address).await.expect("late server");
    let server = server();
    let proxy = tokio::spawn(async move {
        loop {
            let (mut inbound, _) = listener.accept().await.expect("client");
            let mut outbound = TcpStream::connect(&server).await.expect("test server");
            tokio::spawn(async move { copy_bidirectional(&mut inbound, &mut outbound).await });
        }
    });
    let output = child.wait_with_output().await.expect("dian-db exits");
    proxy.abort();
    assert!(
        output.status.success(),
        "{}",
        String::from_utf8_lossy(&output.stderr)
    );
    assert_eq!(history(&url).await, released_history());
}

#[tokio::test]
async fn requires_a_database_url() {
    assert_eq!(
        run(&mut dian_db()).await,
        (
            false,
            "dian-db: DATABASE_URL_FILE or DATABASE_URL is required\n".to_owned()
        )
    );
}

#[tokio::test]
async fn reports_an_unreadable_url_file() {
    let file = scratch("absent.url");
    assert_eq!(
        run(dian_db().env("DATABASE_URL_FILE", &file)).await,
        (
            false,
            format!(
                "dian-db: cannot read DATABASE_URL_FILE {}: No such file or directory (os error 2)\n",
                file.display()
            )
        )
    );
}

#[tokio::test]
async fn rejects_an_empty_url_file() {
    let file = scratch("blank.url");
    fs::write(&file, " \n").expect("URL file");
    assert_eq!(
        run(dian_db().env("DATABASE_URL_FILE", &file)).await,
        (false, "dian-db: DATABASE_URL_FILE is empty\n".to_owned())
    );
}

#[tokio::test]
async fn keeps_the_password_out_of_its_diagnostics() {
    let rejected = format!("rejected{}", process::id());
    let (success, diagnostics) = run(dian_db().env(
        "DATABASE_URL",
        format!("mysql://root:{rejected}@{}/mysql", server()),
    ))
    .await;
    assert!(!success);
    assert!(
        diagnostics.starts_with(
            "dian-db: error returned from database: 1045 (28000): Access denied for user 'root'@"
        ),
        "{diagnostics}"
    );
    assert!(!diagnostics.contains(&rejected), "{diagnostics}");
}
