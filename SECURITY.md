# Security policy

## Reporting a vulnerability

Report vulnerabilities privately through the repository's **Security** tab (**Report a vulnerability**). Do not open
public issues for them.

## Secrets

- No secret is stored in this repository, its images, its Compose file or the published crate, not even a default or a
  throwaway test value.
- Running services receive their secrets through Compose `secrets:` whose source is an environment variable, injected
  by a secret manager: `infisical run -- docker compose up`. Compose refuses to start a service whose secret variable is
  unset.
- Secrets reach the containers as files under `/run/secrets`, readable only by the consuming user, and the programs read
  them through `*_FILE` variables: `MARIADB_ROOT_PASSWORD_FILE`, `MARIADB_PASSWORD_FILE` and `DATABASE_URL_FILE`.
- `dian-db` never prints the database URL; a test checks that its diagnostics leave out the password.
- The test database has no password. It is ephemeral, kept in memory and reachable only from the test container on an
  internal network.
- `.gitleaks.toml` is the secret policy. CI scans the whole history with it on every push and pull request.

## Containers

Images are pinned by tag and digest. Containers run as non-root users with every capability dropped,
`no-new-privileges`, CPU, memory and process limits, and no Docker socket. MariaDB is never published outside its
internal network. `db` and `migrate` keep a writable root filesystem only because Compose cannot place
environment-sourced secrets in a read-only container; every other container is read-only.

## Releases

- The crate is published only from GitHub Actions through crates.io trusted publishing (OIDC), after the CI workflow
  passes, from the `release` environment, which requires a maintainer's approval. There is no long-lived registry
  token.
- crates.io requires a token for the first publication of a new crate. That token is short-lived, scoped to
  `dian-db`, injected with `infisical run` and revoked afterwards.
- Actions are pinned by commit SHA, workflows default to read-only permissions, `Cargo.lock` is committed and used
  with `--locked`, and Dependabot waits seven days before proposing a new release of a dependency.
