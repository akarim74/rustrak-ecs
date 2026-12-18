# Rustrak → AWS ECS Fargate

A containerised deployment of Rustrak, an open-source error tracking and monitoring platform, using Docker, Terraform and GitHub Actions.

## Project Objectives

- Custom multi-stage Docker build.
- Build caching and image optimisation.
- Secure, non-root container runtime.
- AWS ECS Fargate deployment.
- Persistent storage.
- Infrastructure as Code using Terraform.
- Automated CI/CD and secure HTTPS access.

## Upstream Attribution

This project uses [Rustrak](https://github.com/rustrak/rustrak) as its underlying application, based on upstream commit `a3e42dfa`.

The application source is retained under `rustrak/`, with modifications to repository organisation and container build configuration.

Original licensing is preserved in [LICENSE](rustrak/LICENSE) and [LICENSING.md](rustrak/LICENSING.md).