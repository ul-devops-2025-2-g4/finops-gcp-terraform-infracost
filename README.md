# Izipay FinOps Mono-repo

Incluye:
- `app/` microservicio Node.js (demo)
- `db/` migraciones Flyway (SQL)
- `infra/terraform/` IaC para GCP (GCE baseline + Cloud Run)
- `infra/compose/` docker-compose local (app + postgres + flyway)
- `.github/workflows/` (se añadirá más adelante CI/CD)

> Todo bajo control de versiones: código, dependencias, BD (migraciones), IaC, contenedores y pruebas.