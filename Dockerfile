# syntax=docker/dockerfile:1

## React UI Dashboard Build Stage
FROM node:24-alpine AS builder

ENV PNPM_HOME="/pnpm"
ENV PATH="$PNPM_HOME:$PATH"

RUN corepack enable

WORKDIR /rustrak

COPY rustrak/package.json rustrak/pnpm-lock.yaml rustrak/pnpm-workspace.yaml ./

COPY rustrak/apps/dashboard/package.json apps/dashboard/
COPY rustrak/apps/server/package.json apps/server/

COPY rustrak/packages/client/package.json packages/client/
COPY rustrak/packages/plugin/package.json packages/plugin/
COPY rustrak/packages/ui/package.json packages/ui/

COPY rustrak/apps/server/tests/fixtures/hello-plugin/package.json apps/server/tests/fixtures/hello-plugin/


RUN pnpm install --frozen-lockfile

COPY rustrak/ .

RUN pnpm --filter "@rustrak/dashboard..." build

## Cargo Chef Base Stage
# Shared build environment for the planner and backend builder
FROM lukemathwalker/cargo-chef:0.1.78-rust-1.98-slim-bookworm AS chef

WORKDIR /rustrak

RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential \
    && rm -rf /var/lib/apt/lists/*

## Rust Dependency Planning Stage
FROM chef AS planner

COPY rustrak/ .

WORKDIR /rustrak/apps/server

RUN cargo chef prepare --recipe-path recipe.json

## Rust Backend Build Stage
FROM chef AS backend-builder

WORKDIR /rustrak/apps/server

ARG FEATURES=sqlite

COPY --from=planner /rustrak/apps/server/recipe.json .

COPY rustrak/rust-toolchain.toml /rustrak/rust-toolchain.toml

COPY rustrak/apps/server/.cargo/ .cargo/

RUN cargo chef cook --release --locked --no-default-features \
    --features ${FEATURES} --recipe-path recipe.json

COPY rustrak/apps/server/ .

COPY --from=builder /rustrak/apps/dashboard/dist static/

RUN cargo build --release --locked --no-default-features \
    --features ${FEATURES}

RUN mkdir -p /data && chown 65532:65532 /data

## Runtime Stage
FROM gcr.io/distroless/cc-debian12:nonroot

COPY --from=backend-builder /rustrak/apps/server/target/release/rustrak /app/rustrak

COPY --from=backend-builder --chown=65532:65532 /rustrak/apps/server/static /app/static

COPY --from=backend-builder --chown=65532:65532 /data /data

WORKDIR /app

VOLUME /data

ENV INGEST_DIR=/data/ingest

ENV RUSTRAK_PLUGINS_DIR=/data/plugins

EXPOSE 8080

ENTRYPOINT ["/app/rustrak"]

HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 CMD ["/app/rustrak", "healthcheck"]