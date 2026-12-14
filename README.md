# tax-colombia-db

`dian-db` owns the MariaDB schema of Tax Colombia, the apidian-compatible DIAN electronic invoicing system for
Colombia. It ships the schema as [sqlx](https://github.com/launchbadge/sqlx) migrations embedded in a Rust crate, and a
`dian-db` binary that applies them. The wider system is documented in
[tax-colombia-docs](https://github.com/Ronald-Cifuentes/tax-colombia-docs).

## Library

```toml
[dependencies]
dian-db = "0.1"
```

```rust
dian_db::MIGRATOR.run(&pool).await?;
```

`MIGRATOR` is a `sqlx::migrate::Migrator` built at compile time from `migrations/`. `run` takes a MariaDB or MySQL
pool or connection from sqlx 0.9, holds sqlx's advisory lock on the database while it works, applies pending
migrations and refuses a database whose recorded history differs from the embedded one.

## Binary

`dian-db` applies the migrations once and exits.

| Variable | Meaning |
|---|---|
| `DATABASE_URL_FILE` | File holding the database URL, such as `/run/secrets/database_url`. Preferred; surrounding whitespace is ignored |
| `DATABASE_URL` | The database URL itself, read only when `DATABASE_URL_FILE` is unset |

The URL is any sqlx MySQL URL, `mysql://user:password@host:3306/database`, including TLS options such as
`ssl-mode=verify_identity`. While the server is still starting and refuses connections, `dian-db` keeps retrying for
60 seconds. It exits with 0 once every migration is applied, or with 1 after printing one `dian-db: <reason>` line on
standard error. It never prints the URL.

## Docker Compose

Docker Compose runs and tests this repository on its own; nothing outside this folder is needed.

### Run

```sh
infisical run -- docker compose up
```

`db` starts MariaDB 11.8.10, an LTS release supported until June 2028, with the database `dian` and the user `dian`.
`migrate`, built from this crate, waits until MariaDB is healthy, applies the migrations and exits. The data lives in
the `data` volume. MariaDB is only reachable on the internal `database` network and no port is published;
`docker compose exec db mariadb -u root -p` opens a client inside the container.

The secrets come from the environment, typically injected by [Infisical](https://infisical.com). Compose turns them
into files under `/run/secrets`, owned by the consuming user with mode `0400`, and refuses to start a service whose
secret is missing.

| Secret | Holds |
|---|---|
| `MARIADB_ROOT_PASSWORD` | Password of `root`, which can only log in from inside the `db` container |
| `MARIADB_PASSWORD` | Password of the `dian` user |
| `DATABASE_URL` | `mysql://dian:<MARIADB_PASSWORD>@db:3306/dian`; an Infisical secret reference to `MARIADB_PASSWORD` keeps both in step |

### Test

```sh
docker compose run --rm test
```

The `test` service runs every gate in containers and exits non-zero on the first failure:

1. `cargo fmt --check`
2. `cargo clippy --all-targets -- -D warnings`, saved as a JSON report
3. `cargo llvm-cov clean`, then the tests with 100% line coverage; the integration tests use the ephemeral `test-db`
   MariaDB, kept in memory on the internal `test` network
4. `cargo audit --deny warnings`
5. `cargo publish --dry-run --locked`

`test-db` keeps running for later runs; remove it with `docker compose --profile test down`. CI runs the same command.

### SonarQube

The gates write `lcov.info` and `clippy.json` to `/reports`. Mount a host folder there and scan:

```sh
docker compose run --rm -v "$PWD/target/sonar:/reports" test
sonar-scanner
```

`sonar-project.properties` declares the project `tax-colombia-db` and imports both reports instead of running Clippy
again. The report paths are relative to the repository, so the scan works on the host. `build.rs`, which only tells
Cargo to watch `migrations/`, is analysed but left out of coverage, as cargo-llvm-cov does.

### Hardening

Every image is pinned by tag and digest. Containers run as non-root users with every capability dropped,
`no-new-privileges`, CPU, memory and process limits, and no Docker socket. `test` and `test-db` also have a read-only
root filesystem and write only to tmpfs mounts and, for `test`, the `/reports` volume. `db` and `migrate` keep a
writable root filesystem because Compose copies environment-sourced secrets into the container and refuses to do so
for read-only services.

## Migration contract

The backend applied these files itself before this crate existed, as `Migrator::with_migrations` entries with
`MigrationType::Simple` and transactions enabled. `migrate!()` derives the same values from the file names and
contents, so databases migrated by the backend keep working:

| Version | Description | SHA-384 checksum |
|---|---|---|
| 1 | `apidian` | `316be312eb5505d70f2e8548cc06d45ae9f5d8b4635c8a9e01f64a04ef88e46da9f55417615b0b8ec81a42a1f8fc8408` |
| 2 | `webhooks` | `5d3452ebef6509cd47467124d8567ef7ff840757c6361952d9ef0669b1871c0d1c34439891315f9e2740e3e95180442f` |

`tests/migrations.rs` enforces it: the embedded migrator must equal the backend's, a database migrated by the
backend's migrator must be accepted unchanged, and a database with a modified history must be refused.

- Never edit a released migration. sqlx stores each checksum in `_sqlx_migrations` and refuses to run against a
  database whose recorded checksum differs.
- `.gitattributes` keeps `*.sql` files with LF line endings, so checkouts on any platform produce the same checksums.
- Add a change as a new file, `migrations/0003_<description>.sql`, and pin its checksum in the test once it is
  released. `build.rs` makes Cargo rebuild the crate when a migration file is added.

## Release

A `v<version>` tag runs the full test suite, then publishes `dian-db` to crates.io from the protected `release`
environment through trusted publishing, without long-lived registry tokens. crates.io only lets you configure trusted
publishing for a crate that already exists, so the first version was published once by hand.

## License

MIT, see [LICENSE](LICENSE).
