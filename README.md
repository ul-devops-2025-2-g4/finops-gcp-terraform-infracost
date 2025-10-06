# Izipay FinOps Mono‑repo

> **Universidad de Lima – Facultad de Ingeniería (Ing. de Sistemas)**
> **Curso:** DevOps · **Docente:** Henry Joe Wong Urquiza
> **Ciclo:** 2025‑2 · **Lugar:** Lima, Perú

**Integrantes:** Luz A. Ramirez · Diego A. Salirrosas · Jorge A. Del Aguila · Erick Obradovich · Eduardo G. Tello · José D. Linares

---

## 🔎 Resumen

Mono‑repositorio demostrativo de **FinOps desde DevOps** en **Google Cloud Platform**. Compara costos entre **Google Compute Engine (GCE)** y **Cloud Run** con **Terraform (IaC)** e integra **Infracost** en **GitHub Actions** para estimar y comentar en cada **Pull Request** el impacto económico de los cambios (shift‑left de costos).

---

## 🧱 Arquitectura (essentials)

* **App**: microservicio Node.js containerizado (imagen en Artifact Registry).
* **IaC**: dos rutas de despliegue comparables con Terraform:

  * **Baseline**: GCE (VM e2‑standard‑2, firewall HTTP, startup script con Docker).
  * **Optimizada**: Cloud Run (serverless, escala automática y a cero).
* **FinOps en CI/CD**: Infracost genera **baseline** y **diff** en cada PR y publica un comentario con el costo mensual estimado y validaciones (p.ej., tags mínimos).

---

## 📁 Estructura del repo

```
.
├─ app/                      # Node.js + Dockerfile
├─ db/migrations/            # Flyway SQL (demo)
├─ infra/
│  ├─ compose/               # Entorno local (app + postgres + flyway)
│  ├─ terraformGCE/          # gce.tf (VM baseline)
│  └─ terraformCloudRun/     # cloudrun.tf (serverless)
├─ .github/workflows/        # cost-estimate.yml (Infracost en PR)
├─ infracost.yml             # Config de proyectos Terraform a evaluar
├─ infracost-usage.yml       # Parámetros de simulación de uso
└─ README.md
```

---

## ⚙️ Prerrequisitos

* **CLI**: Git · Docker · Terraform · gcloud · Infracost
* **GCP**: Proyecto con facturación y APIs habilitadas (Artifact Registry, Compute Engine, Cloud Run)
* **Secrets en GitHub (Actions)**: `GCP_SA_KEY` (JSON de SA) · `INFRACOST_API_KEY`

> **Nota:** editar `local.project_id` y la ruta de `image_name` en los `.tf` para apuntar a tu proyecto/registro.

---

## 🚀 Uso rápido

**1) Build & push de la imagen** (ejemplo):

```bash
docker build -t $REGION-docker.pkg.dev/$PROYECTO/finops-repo/hello-finops:1.0 ./app
docker push  $REGION-docker.pkg.dev/$PROYECTO/finops-repo/hello-finops:1.0
```

**2) Despliegue con Terraform**:

```bash
# Baseline (GCE)
cd infra/terraformGCE && terraform init && terraform apply
# Alternativa (Cloud Run)
cd ../terraformCloudRun && terraform init && terraform apply
```

**3) FinOps en PR**: abre un **Pull Request** → el workflow `cost-estimate.yml` ejecuta Infracost y comenta el **costo estimado** (baseline vs cambios) y checks de políticas.

---

## 📊 Resultados (demo)

| Escenario                      | GCE (USD/mes) | Cloud Run (USD/mes) | Ahorro con Cloud Run |
| ------------------------------ | ------------: | ------------------: | -------------------: |
| Base (15M req/mes)             |         52.92 |                6.00 |            **88.6%** |
| Carga productiva (50M req/mes) |         62.52 |               20.12 |            **67.8%** |

> Estimaciones generadas automáticamente por Infracost a partir de los `.tf` y `infracost-usage.yml`. Valores referenciales para fines académicos.

---

## 🧪 Comandos útiles

```bash
# Autenticación para Artifact Registry (ej.)
gcloud auth configure-docker $REGION-docker.pkg.dev -q

# Ver tabla local del diff de costos del último run (debug)
infracost output --path=/tmp/infracost.json --format=table
```

---

## 🔐 Políticas y tagging mínimo

Recomendado para trazabilidad FinOps: `environment`, `service`, `owner`, `cost_center`.
(Validadas en PR vía Infracost/policies según alcance del repositorio.)

---

## 📎 Créditos y contexto

Proyecto académico del **Grupo 4 (2025‑2)**: FinOps – *Optimización de costos cloud desde DevOps*.
**Uso académico**. Evidencias (capturas/diagramas) y código de apoyo en `/infra` y `.github/workflows/`.
