# Rustrak ECS Deployment

Containerisation and planned AWS deployment of Rustrak, an open-source error tracking and monitoring platform.

**Current status:** Local containerisation complete. AWS infrastructure and CI/CD are pending.

---

## Overview

- **Application:** Rust backend and React dashboard.
- **Containerisation:** Custom multi-stage Dockerfile with Cargo Chef and pnpm.
- **Runtime:** Minimal Distroless image running as a non-root user.
- **Local deployment:** Docker Compose.
- **Database:** SQLite with persistent Docker storage.
- **Planned deployment:** AWS ECS, Terraform, HTTPS and GitHub Actions.

---

## Architecture

### Local Deployment

```mermaid
flowchart LR
    Client["Browser / HTTP client"] -->|"localhost:8080"| App
    subgraph Docker["Docker host"]
        subgraph Network["Compose default network"]
            App["Rustrak container<br/>Rust API + React dashboard<br/>Distroless non-root"]
        end
        App <-->|"/data"| Volume[("Named volume<br/>SQLite + application data")]
    end
```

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

### Prerequisites

- Docker with Docker Compose v2
- Git
- OpenSSL

### Quick Start

```bash
git clone https://github.com/akarim74/rustrak-ecs.git
cd rustrak-ecs
cp .env.example .env
openssl rand -hex 32
```

Set the following values in `.env`:

- `SESSION_SECRET_KEY` — required; use the generated hexadecimal secret.
- `CREATE_SUPERUSER` — optional; uncomment and set an initial administrator in `email:password` format.

The actual `.env` is excluded from Git and the Docker build context.

```bash
docker compose config -q
docker compose up -d --build
```

**Application:** [http://localhost:8080](http://localhost:8080)

The first image build took approximately 18 minutes in the measured local environment. Compose builds from source so the repository remains reproducible without a published image or access to ECR. Subsequent starts can reuse the local image.

### Compose Features

- Named volume for SQLite and application data.
- `restart: unless-stopped` for recovery after unexpected process exits.
- `stop_grace_period: 30s` for graceful shutdown.
- Externalised runtime configuration through `.env`.

---

## Docker Build Performance

The Dockerfile uses dependency-first layer ordering, Cargo Chef, locked dependencies and a minimal non-root runtime.

### Build Benchmark

Measured using `--no-cache`, Rust 1.98, and SQLite:

| Stage | Upstream | Custom |
|---|---:|---:|
| Cargo Chef prepare | 0.3s | 22.6s |
| Cargo Chef cook | 404.7s | 447.7s |
| Rust release build | 626.5s | 601.5s |
| **Combined Rust stages** | **17m 12s** | **17m 52s** |
| Full image build | 17m 30s | 18m 26s |

The custom Rust build was approximately 40 seconds slower (3.9%), within the project's five-minute investigation threshold. Its full image build also includes dashboard compilation, unlike the upstream backend benchmark.

These are single-run observations rather than controlled cold-cache or cached rebuild benchmarks.

---

## Testing & Validation

| Check | Result |
|---|---|
| Docker image build | Passed |
| Compose configuration | Passed |
| Container, network and volume creation | Passed |
| Application liveness | Passed |
| Database readiness | Passed |
| Dashboard and administrator authentication | Passed |

Named-volume persistence is configured; persistence across Compose container recreation was not retested.

### Health Checks

```bash
curl -fsS http://localhost:8080/health
curl -fsS http://localhost:8080/health/ready
```

- **Liveness:** `/health` confirms the server is responding.
- **Readiness:** `/health/ready` checks database connectivity and reports digest status.

The Distroless image omits a shell and HTTP utilities. Rather than add a runtime dependency solely for Docker-native health checks, health is validated externally. Docker therefore does not report application health status automatically; the restart policy only handles process exits. Automated ALB health checks are planned for the ECS phase.

---

## Screenshots

### Docker Compose Deployment

![Docker Compose startup](./screenshots/compose-deployment.webp)

### Application Liveness

![Liveness response](./screenshots/compose-liveness.webp)

### Database Readiness

![Readiness response](./screenshots/compose-readiness.webp)

### Authenticated Dashboard

![Rustrak dashboard](./screenshots/compose-dashboard.webp)

---

## Troubleshooting

**Dashboard returns HTTP 404 while the API responds:**
- Ensure the compiled dashboard is copied to `/app/static`.
- Set the runtime working directory to `/app`.

**Application fails to start:**
- Ensure `.env` exists and contains a generated session secret.
- Check application logs with `docker compose logs rustrak`.

---

## Cleanup

```bash
docker compose down
```

The named volume is retained. Only use `docker compose down -v` if you intentionally want to remove the stored application data.

---

## Author & Attribution

Abdikarim Regal — [GitHub](https://github.com/akarim74)

This project focuses on containerisation and infrastructure for the existing Rustrak application. Refer to the upstream source licence files for applicable licensing terms.
# Rustrak ECS Deployment

Containerisation and planned AWS deployment of Rustrak, an open-source error tracking and monitoring platform.

**Current status:** Local containerisation complete. AWS infrastructure and CI/CD are pending.

---

## Overview

- **Application:** Rust backend and React dashboard.
- **Containerisation:** Custom multi-stage Dockerfile with Cargo Chef and pnpm.
- **Runtime:** Minimal Distroless image running as a non-root user.
- **Local deployment:** Docker Compose.
- **Database:** SQLite with persistent Docker storage.
- **Planned deployment:** AWS ECS, Terraform, HTTPS and GitHub Actions.

---

## Architecture

### Local Deployment

```mermaid
flowchart LR
    Client["Browser / HTTP client"] -->|"localhost:8080"| App
    subgraph Docker["Docker host"]
        subgraph Network["Compose default network"]
            App["Rustrak container<br/>Rust API + React dashboard<br/>Distroless non-root"]
        end
        App <-->|"/data"| Volume[("Named volume<br/>SQLite + application data")]
    end
```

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

### Prerequisites

- Docker with Docker Compose v2
- Git
- OpenSSL

### Quick Start

```bash
git clone https://github.com/akarim74/rustrak-ecs.git
cd rustrak-ecs
cp .env.example .env
openssl rand -hex 32
```

Set the following values in `.env`:

- `SESSION_SECRET_KEY` — required; use the generated hexadecimal secret.
- `CREATE_SUPERUSER` — optional; uncomment and set an initial administrator in `email:password` format.

The actual `.env` is excluded from Git and the Docker build context.

```bash
docker compose config -q
docker compose up -d --build
```

**Application:** [http://localhost:8080](http://localhost:8080)

The first image build took approximately 18 minutes in the measured local environment. Compose builds from source so the repository remains reproducible without a published image or access to ECR. Subsequent starts can reuse the local image.

### Compose Features

- Named volume for SQLite and application data.
- `restart: unless-stopped` for recovery after unexpected process exits.
- `stop_grace_period: 30s` for graceful shutdown.
- Externalised runtime configuration through `.env`.

---

## Docker Build Performance

The Dockerfile uses dependency-first layer ordering, Cargo Chef, locked dependencies and a minimal non-root runtime.

### Build Benchmark

Measured using `--no-cache`, Rust 1.98, and SQLite:

| Stage | Upstream | Custom |
|---|---:|---:|
| Cargo Chef prepare | 0.3s | 22.6s |
| Cargo Chef cook | 404.7s | 447.7s |
| Rust release build | 626.5s | 601.5s |
| **Combined Rust stages** | **17m 12s** | **17m 52s** |
| Full image build | 17m 30s | 18m 26s |

The custom Rust build was approximately 40 seconds slower (3.9%), within the project's five-minute investigation threshold. Its full image build also includes dashboard compilation, unlike the upstream backend benchmark.

These are single-run observations rather than controlled cold-cache or cached rebuild benchmarks.

---

## Testing & Validation

| Check | Result |
|---|---|
| Docker image build | Passed |
| Compose configuration | Passed |
| Container, network and volume creation | Passed |
| Application liveness | Passed |
| Database readiness | Passed |
| Dashboard and administrator authentication | Passed |

Named-volume persistence is configured; persistence across Compose container recreation was not retested.

### Health Checks

```bash
curl -fsS http://localhost:8080/health
curl -fsS http://localhost:8080/health/ready
```

- **Liveness:** `/health` confirms the server is responding.
- **Readiness:** `/health/ready` checks database connectivity and reports digest status.

The Distroless image omits a shell and HTTP utilities. Rather than add a runtime dependency solely for Docker-native health checks, health is validated externally. Docker therefore does not report application health status automatically; the restart policy only handles process exits. Automated ALB health checks are planned for the ECS phase.

---

## Screenshots

### Docker Compose Deployment

![Docker Compose startup](./screenshots/compose-deployment.webp)

### Application Liveness

![Liveness response](./screenshots/compose-liveness.webp)

### Database Readiness

![Readiness response](./screenshots/compose-readiness.webp)

### Authenticated Dashboard

![Rustrak dashboard](./screenshots/compose-dashboard.webp)

---

## Troubleshooting

**Dashboard returns HTTP 404 while the API responds:**
- Ensure the compiled dashboard is copied to `/app/static`.
- Set the runtime working directory to `/app`.

**Application fails to start:**
- Ensure `.env` exists and contains a generated session secret.
- Check application logs with `docker compose logs rustrak`.

---

## Cleanup

```bash
docker compose down
```

The named volume is retained. Only use `docker compose down -v` if you intentionally want to remove the stored application data.

---

## Author & Attribution

Abdikarim Regal — [GitHub](https://github.com/akarim74)

This project focuses on containerisation and infrastructure for the existing Rustrak application. Refer to the upstream source licence files for applicable licensing terms.