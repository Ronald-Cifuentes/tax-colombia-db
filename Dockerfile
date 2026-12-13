ARG TARGETARCH

FROM rust:1.100.1-slim-trixie@sha256:391b75c3f92c9be38199a8c5b93a4e05394f1b33e288aac99f327706f918a578 AS rust

FROM rust AS build
WORKDIR /src
COPY Cargo.toml Cargo.lock build.rs ./
COPY migrations migrations
COPY src src
RUN cargo build --release --locked --bin dian-db

FROM gcr.io/distroless/cc-debian13:nonroot@sha256:147226966a55b5d45e282d5c504872f2b0abcc2ef2a3a7eba44f8e175f872bdd AS migrate
COPY --from=build /src/target/release/dian-db /usr/local/bin/dian-db
ENTRYPOINT ["/usr/local/bin/dian-db"]

FROM scratch AS tools-amd64
ADD --checksum=sha256:d01fe75620737e7319bedcee93cd3a44d312ed0c0702cff6d4ea3e1a1f98b482 https://github.com/taiki-e/cargo-llvm-cov/releases/download/v0.9.4/cargo-llvm-cov-x86_64-unknown-linux-gnu.tar.gz /cargo-llvm-cov.tar.gz
ADD --checksum=sha256:b77993532b253fcbf550996d7716465ec3d734d4e74e7f87bfb65a19add0fb59 https://github.com/rustsec/rustsec/releases/download/cargo-audit%2Fv0.23.0/cargo-audit-x86_64-unknown-linux-gnu-v0.23.0.tgz /cargo-audit.tgz

FROM scratch AS tools-arm64
ADD --checksum=sha256:ec696360f94e7fca7ab941f4ac234edb5e6172c3132eff7fd6458b240f8d22b9 https://github.com/taiki-e/cargo-llvm-cov/releases/download/v0.9.4/cargo-llvm-cov-aarch64-unknown-linux-gnu.tar.gz /cargo-llvm-cov.tar.gz
ADD --checksum=sha256:00eff3158429b9629abe8748e971f29f99ee53d4cff54a25072cbb15167bdda8 https://github.com/rustsec/rustsec/releases/download/cargo-audit%2Fv0.23.0/cargo-audit-aarch64-unknown-linux-gnu-v0.23.0.tgz /cargo-audit.tgz

FROM tools-${TARGETARCH} AS tools

FROM rust AS test
RUN rustup component add clippy rustfmt llvm-tools-preview \
 && useradd --uid 10001 --user-group --no-create-home --shell /usr/sbin/nologin tester \
 && install -d -o tester -g tester /reports
RUN --mount=from=tools,target=/tools \
    tar -xzf /tools/cargo-llvm-cov.tar.gz --no-same-owner -C /usr/local/cargo/bin cargo-llvm-cov \
 && tar -xzf /tools/cargo-audit.tgz --no-same-owner -C /usr/local/cargo/bin --strip-components=1 --wildcards '*/cargo-audit'
WORKDIR /src
COPY . .
USER 10001
ENV CARGO_HOME=/cargo CARGO_TARGET_DIR=/target CARGO_INCREMENTAL=0 CARGO_PROFILE_DEV_DEBUG=0
