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

## Rust Backend Build Stage
FROM rust:1.98-slim-bookworm AS backend-builder

WORKDIR /rustrak

RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential \
    && rm -rf /var/lib/apt/lists/*

COPY rustrak/ .

COPY --from=builder /rustrak/apps/dashboard/dist /rustrak/apps/server/static

ARG FEATURES=sqlite

RUN --mount=type=cache,target=/usr/local/cargo/registry \
    --mount=type=cache,target=/usr/local/cargo/git \
    --mount=type=cache,target=/rustrak/apps/server/target \
    cargo build --manifest-path apps/server/Cargo.toml \
        --release --locked --no-default-features --features ${FEATURES} \
    && mkdir -p /app \
    && cp apps/server/target/release/rustrak /app/rustrak

RUN mkdir -p /data && chown 65532:65532 /data

## Runtime Stage
FROM gcr.io/distroless/cc-debian12:nonroot

COPY --from=backend-builder /app/rustrak /app/rustrak

COPY --from=backend-builder --chown=65532:65532 /rustrak/apps/server/static /app/static

COPY --from=backend-builder --chown=65532:65532 /data /data

WORKDIR /app

VOLUME /data

ENV INGEST_DIR=/data/ingest

ENV RUSTRAK_PLUGINS_DIR=/data/plugins

EXPOSE 8080

ENTRYPOINT ["/app/rustrak"]

HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 CMD ["/app/rustrak", "healthcheck"]