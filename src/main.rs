use std::error::Error;
use std::process::ExitCode;
use std::time::Duration;
use std::{env, fs};

use sqlx::mysql::MySqlPoolOptions;

const DEADLINE: Duration = Duration::from_secs(60);

#[tokio::main(flavor = "current_thread")]
async fn main() -> ExitCode {
    match migrate().await {
        Ok(()) => ExitCode::SUCCESS,
        Err(error) => {
            eprintln!("dian-db: {error}");
            ExitCode::FAILURE
        }
    }
}

async fn migrate() -> Result<(), Box<dyn Error>> {
    let pool = MySqlPoolOptions::new()
        .max_connections(1)
        .acquire_timeout(DEADLINE)
        .connect(&database_url()?)
        .await?;
    dian_db::MIGRATOR.run(&pool).await?;
    pool.close().await;
    Ok(())
}

fn database_url() -> Result<String, String> {
    let (source, value) = match env::var_os("DATABASE_URL_FILE") {
        Some(path) => (
            "DATABASE_URL_FILE",
            fs::read_to_string(&path).map_err(|error| {
                format!("cannot read DATABASE_URL_FILE {}: {error}", path.display())
            })?,
        ),
        None => (
            "DATABASE_URL",
            env::var("DATABASE_URL")
                .map_err(|_| "DATABASE_URL_FILE or DATABASE_URL is required".to_owned())?,
        ),
    };
    let url = value.trim();
    if url.is_empty() {
        return Err(format!("{source} is empty"));
    }
    Ok(url.to_owned())
}
