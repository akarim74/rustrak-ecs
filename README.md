# Rustrak ECS Deployment

Containerisation and AWS deployment project for Rustrak, an open-source error tracking and monitoring platform.

**Current status:** Local containerisation complete; AWS deployment pending.

---

## Overview

- **Application:** Rust backend and React dashboard.
- **Planned deployment:** AWS ECS, Terraform, HTTPS and GitHub Actions.

---

## Architecture

### Components

- **Frontend:** Node.js 24 Alpine builds the React dashboard.
- **Backend:** Rust 1.98 and Cargo Chef compile dependencies and the release binary.
- **Runtime:** Distroless Debian 12, with UID/GID 65532.
- **Storage:** Named volume mounted at `/data`.
- **Networking:** Compose default network with port 8080 published to the host.

The Rust server serves both the API and dashboard, removing the need for a separate NGINX container.

---

## Repository Structure

```text
├── rustrak/
├── Dockerfile
├── compose.yaml
├── .env.example
├── .dockerignore
├── .gitignore
├── screenshots/
└── README.md
```

---

## Local Development

### Quick Start

Requires Docker Compose v2, Git and OpenSSL.

```bash
git clone https://github.com/akarim74/rustrak-ecs.git
cd rustrak-ecs

cp .env.example .env
openssl rand -hex 32
```

Set `SESSION_SECRET_KEY` in `.env` using the generated secret. Optionally configure `CREATE_SUPERUSER` to create an initial administrator.

```bash
docker compose up -d --build
```

The first source-based build took approximately 18 minutes in local testing. Subsequent deployments can reuse the built image.

### Local Services

- **Rustrak application:** http://localhost:8080
- **Liveness:** http://localhost:8080/health
- **Readiness:** http://localhost:8080/health/ready

### Development Features

- SQLite with a named volume mounted at `/data`.
- Externalised configuration and secrets through `.env`.
- Automatic restart after unexpected process exits and graceful shutdown.
- External HTTP health checks to retain a minimal Distroless runtime.

---

## Screenshots

### Docker Compose Deployment

![Compose deployment](./screenshots/compose-deployment.webp)

### Application Liveness

![Liveness check](./screenshots/compose-liveness.webp)

### Database Readiness

![Readiness check](./screenshots/compose-readiness.webp)

### Authenticated Dashboard

![Rustrak dashboard](./screenshots/compose-dashboard.webp)

---

## Cleanup

```bash
docker compose down
```

The named volume is retained.

---

## Author & Attribution

Abdikarim Regal — [GitHub](https://github.com/akarim74)

This project focuses on deployment and infrastructure for the existing open-source Rustrak application. See the retained upstream licence files for licensing terms.
# Rustrak ECS Deployment

Containerisation and AWS deployment project for Rustrak, an open-source error tracking and monitoring platform.

**Current status:** Local containerisation complete; AWS deployment pending.

---

## Overview

- **Containerisation:** Docker multi-stage build with Cargo Chef and pnpm.
- **Runtime:** Distroless non-root image.
- **Local deployment:** Docker Compose.
- **Database:** SQLite with persistent storage.

AWS infrastructure, Terraform and CI/CD will be added in subsequent deployment phases.

---

## Repository Structure

```text
├── rustrak/
├── Dockerfile
├── compose.yaml
├── .env.example
├── .dockerignore
├── .gitignore
├── screenshots/
└── README.md
```

---

## Local Development

### Quick Start

Requires Docker Compose v2, Git and OpenSSL.

```bash
git clone https://github.com/akarim74/rustrak-ecs.git
cd rustrak-ecs

cp .env.example .env
openssl rand -hex 32
```

Set `SESSION_SECRET_KEY` in `.env` using the generated secret. Optionally configure `CREATE_SUPERUSER` to create an initial administrator.

```bash
docker compose up -d --build
```

The first source-based build took approximately 18 minutes in local testing. Subsequent deployments can reuse the built image.

### Local Services

- **Rustrak application:** http://localhost:8080
- **Liveness:** http://localhost:8080/health
- **Readiness:** http://localhost:8080/health/ready

### Development Features

- SQLite with a named volume mounted at `/data`.
- Externalised configuration and secrets through `.env`.
- Automatic restart after unexpected process exits and graceful shutdown.
- External HTTP health checks to retain a minimal Distroless runtime.

---

## Screenshots

### Docker Compose Deployment

![Compose deployment](./screenshots/compose-deployment.webp)

### Application Liveness

![Liveness check](./screenshots/compose-liveness.webp)

### Database Readiness

![Readiness check](./screenshots/compose-readiness.webp)

### Authenticated Dashboard

![Rustrak dashboard](./screenshots/compose-dashboard.webp)

---

## Cleanup

```bash
docker compose down
```

The named volume is retained.

---

## Author & Attribution

Abdikarim Regal — [GitHub](https://github.com/akarim74)

This project focuses on containerisation and infrastructure for the existing Rustrak application. Refer to the upstream source licence files for applicable licensing terms.
