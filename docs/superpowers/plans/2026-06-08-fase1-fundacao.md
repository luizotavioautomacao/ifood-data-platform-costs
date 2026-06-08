# Fase 1 — Fundação Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Entregar scaffold Docker funcional (LocalStack S3 + Postgres + Airflow LocalExecutor), estrutura de pastas do PDI, README com arquitetura alvo e validação via `make verify`.

**Architecture:** Compose baseado no padrão oficial Apache Airflow 2.8 com `LocalExecutor`, imagem customizada via `docker/airflow/Dockerfile` que instala `requirements.txt`, LocalStack 3 só com S3, init idempotente do bucket `cost-data`, volumes pré-mapeados para Fase 2.

**Tech Stack:** Python 3.11, Apache Airflow 2.8.4, Postgres 15, LocalStack 3, Docker Compose v2, Make, aws-cli (host ou container para verify)

**Spec:** `docs/superpowers/specs/2026-06-08-fase1-fundacao-design.md`

---

## File map

| File | Responsibility |
|------|----------------|
| `.gitignore` | Ignorar `.env`, logs, caches, artefatos dbt |
| `airflow/dags/.gitkeep` | Placeholder DAGs (Fase 2) |
| `ingestion/.gitkeep` | Placeholder scripts de coleta |
| `dbt/.gitkeep` | Placeholder modelos dbt |
| `anomaly/.gitkeep` | Placeholder detector |
| `dashboards/.gitkeep` | Placeholder Streamlit |
| `docs/.gitkeep` | ADRs futuros (pasta `docs/superpowers/` já existe) |
| `requirements.txt` | Deps Python raiz (mínimo Fase 1) |
| `docker/airflow/Dockerfile` | Extensão da imagem oficial Airflow |
| `docker/localstack/init-s3.sh` | Cria bucket S3 idempotente |
| `docker-compose.yml` | Orquestra todos os serviços |
| `Makefile` | Targets `up`, `down`, `logs`, `ps`, `shell`, `verify` |
| `.env.example` | Variáveis documentadas |
| `scripts/verify-phase1.sh` | Validação end-to-end Fase 1 |
| `README.md` | Documentação pública do portfólio |

---

### Task 1: Scaffold de pastas e `.gitignore`

**Files:**
- Create: `.gitignore`
- Create: `airflow/dags/.gitkeep`
- Create: `airflow/logs/.gitkeep`
- Create: `ingestion/.gitkeep`
- Create: `dbt/.gitkeep`
- Create: `anomaly/.gitkeep`
- Create: `dashboards/.gitkeep`

- [ ] **Step 1: Criar `.gitignore`**

```gitignore
.env
__pycache__/
*.pyc
.pytest_cache/
dbt/target/
dbt/dbt_packages/
dbt/logs/
airflow/logs/*
!airflow/logs/.gitkeep
*.log
.DS_Store
.idea/
.vscode/
```

- [ ] **Step 2: Criar diretórios com `.gitkeep`**

Run:

```bash
mkdir -p airflow/dags airflow/logs ingestion dbt anomaly dashboards scripts docker/airflow docker/localstack
touch airflow/dags/.gitkeep airflow/logs/.gitkeep ingestion/.gitkeep dbt/.gitkeep anomaly/.gitkeep dashboards/.gitkeep
```

- [ ] **Step 3: Verificar estrutura**

Run: `find airflow ingestion dbt anomaly dashboards docker scripts -type f | sort`

Expected:

```
airflow/dags/.gitkeep
airflow/logs/.gitkeep
anomaly/.gitkeep
dashboards/.gitkeep
dbt/.gitkeep
ingestion/.gitkeep
```

- [ ] **Step 4: Commit**

```bash
git add .gitignore airflow/ ingestion/ dbt/ anomaly/ dashboards/
git commit -m "chore: add Phase 1 folder scaffold and gitignore"
```

---

### Task 2: `requirements.txt` e `Dockerfile` Airflow

**Files:**
- Create: `requirements.txt`
- Create: `docker/airflow/Dockerfile`

- [ ] **Step 1: Criar `requirements.txt`**

```text
# Fase 1: base image já inclui apache-airflow 2.8.4
# Adicionar deps de ingestion/dbt na Fase 2
psycopg2-binary==2.9.9
```

- [ ] **Step 2: Criar `docker/airflow/Dockerfile`**

```dockerfile
FROM apache/airflow:2.8.4-python3.11

USER root
RUN apt-get update \
    && apt-get install -y --no-install-recommends curl \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

USER airflow

COPY requirements.txt /requirements.txt
RUN pip install --no-cache-dir -r /requirements.txt \
    --constraint "https://raw.githubusercontent.com/apache/airflow/constraints-2.8.4/constraints-3.11.txt"
```

- [ ] **Step 3: Build de smoke test da imagem**

Run:

```bash
docker build -f docker/airflow/Dockerfile -t ifood-costs-airflow:test .
```

Expected: build termina com `Successfully tagged ifood-costs-airflow:test`

- [ ] **Step 4: Commit**

```bash
git add requirements.txt docker/airflow/Dockerfile
git commit -m "feat: add Airflow Dockerfile and root requirements.txt"
```

---

### Task 3: Script init S3 LocalStack

**Files:**
- Create: `docker/localstack/init-s3.sh`

- [ ] **Step 1: Criar `docker/localstack/init-s3.sh`**

```bash
#!/usr/bin/env bash
set -euo pipefail

ENDPOINT="${AWS_ENDPOINT_URL:-http://localstack:4566}"
BUCKET="${S3_BUCKET:-cost-data}"
REGION="${AWS_DEFAULT_REGION:-us-east-1}"

echo "Waiting for LocalStack at ${ENDPOINT}..."
for i in $(seq 1 30); do
  if aws --endpoint-url="${ENDPOINT}" s3 ls >/dev/null 2>&1; then
    break
  fi
  sleep 2
done

if ! aws --endpoint-url="${ENDPOINT}" s3 ls >/dev/null 2>&1; then
  echo "ERROR: LocalStack S3 not reachable at ${ENDPOINT}" >&2
  exit 1
fi

if aws --endpoint-url="${ENDPOINT}" s3 ls "s3://${BUCKET}" >/dev/null 2>&1; then
  echo "Bucket s3://${BUCKET} already exists"
else
  aws --endpoint-url="${ENDPOINT}" s3 mb "s3://${BUCKET}" --region "${REGION}"
  echo "Created bucket s3://${BUCKET}"
fi
```

- [ ] **Step 2: Tornar executável**

Run: `chmod +x docker/localstack/init-s3.sh`

- [ ] **Step 3: Commit**

```bash
git add docker/localstack/init-s3.sh
git commit -m "feat: add idempotent LocalStack S3 bucket init script"
```

---

### Task 4: `docker-compose.yml`

**Files:**
- Create: `docker-compose.yml`

- [ ] **Step 1: Criar `docker-compose.yml`**

```yaml
x-airflow-common:
  &airflow-common
  build:
    context: .
    dockerfile: docker/airflow/Dockerfile
  environment:
    &airflow-common-env
    AIRFLOW__CORE__EXECUTOR: LocalExecutor
    AIRFLOW__DATABASE__SQL_ALCHEMY_CONN: postgresql+psycopg2://airflow:airflow@postgres/airflow
    AIRFLOW__CORE__FERNET_KEY: ''
    AIRFLOW__CORE__DAGS_ARE_PAUSED_AT_CREATION: 'true'
    AIRFLOW__CORE__LOAD_EXAMPLES: 'false'
    AIRFLOW__API__AUTH_BACKENDS: 'airflow.api.auth.backend.basic_auth,airflow.api.auth.backend.session'
    AWS_ENDPOINT_URL: http://localstack:4566
    S3_BUCKET: cost-data
  volumes:
    - ./airflow/dags:/opt/airflow/dags
    - ./ingestion:/opt/airflow/ingestion
    - ./dbt:/opt/airflow/dbt
    - ./airflow/logs:/opt/airflow/logs
  user: "${AIRFLOW_UID:-50000}:0"
  depends_on:
    &airflow-common-depends-on
    postgres:
      condition: service_healthy

services:
  postgres:
    image: postgres:15
    environment:
      POSTGRES_USER: airflow
      POSTGRES_PASSWORD: airflow
      POSTGRES_DB: airflow
    volumes:
      - postgres-db-volume:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD", "pg_isready", "-U", "airflow"]
      interval: 5s
      retries: 5
      start_period: 5s
    restart: always

  localstack:
    image: localstack/localstack:3
    ports:
      - "4566:4566"
    environment:
      SERVICES: s3
      DEBUG: "0"
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:4566/_localstack/health"]
      interval: 5s
      retries: 10
      start_period: 10s
    restart: always

  localstack-init:
    image: amazon/aws-cli:2
    depends_on:
      localstack:
        condition: service_healthy
    environment:
      AWS_ACCESS_KEY_ID: test
      AWS_SECRET_ACCESS_KEY: test
      AWS_DEFAULT_REGION: us-east-1
      AWS_ENDPOINT_URL: http://localstack:4566
      S3_BUCKET: cost-data
    volumes:
      - ./docker/localstack/init-s3.sh:/scripts/init-s3.sh:ro
    entrypoint: ["/bin/bash", "/scripts/init-s3.sh"]
    restart: "no"

  airflow-init:
    <<: *airflow-common
    entrypoint: /bin/bash
    command:
      - -c
      - |
        airflow db migrate
        airflow users create \
          --username admin \
          --password admin \
          --firstname Admin \
          --lastname User \
          --role Admin \
          --email admin@example.com || true
    environment:
      <<: *airflow-common-env
      _AIRFLOW_DB_MIGRATE: 'true'
      _AIRFLOW_WWW_USER_CREATE: 'true'
      _AIRFLOW_WWW_USER_USERNAME: admin
      _AIRFLOW_WWW_USER_PASSWORD: admin
    restart: "no"

  airflow-webserver:
    <<: *airflow-common
    command: webserver
    ports:
      - "${AIRFLOW_WEBSERVER_PORT:-8080}:8080"
    healthcheck:
      test: ["CMD", "curl", "--fail", "http://localhost:8080/health"]
      interval: 10s
      timeout: 10s
      retries: 10
      start_period: 30s
    restart: always
    depends_on:
      <<: *airflow-common-depends-on
      airflow-init:
        condition: service_completed_successfully

  airflow-scheduler:
    <<: *airflow-common
    command: scheduler
    healthcheck:
      test: ["CMD", "curl", "--fail", "http://localhost:8974/health"]
      interval: 10s
      timeout: 10s
      retries: 5
      start_period: 30s
    restart: always
    depends_on:
      <<: *airflow-common-depends-on
      airflow-init:
        condition: service_completed_successfully

volumes:
  postgres-db-volume:
```

- [ ] **Step 2: Validar sintaxe do compose**

Run: `docker compose config --quiet`

Expected: exit 0, sem output de erro

- [ ] **Step 3: Commit**

```bash
git add docker-compose.yml
git commit -m "feat: add docker-compose for Airflow, Postgres and LocalStack"
```

---

### Task 5: `Makefile` e `.env.example`

**Files:**
- Create: `Makefile`
- Create: `.env.example`

- [ ] **Step 1: Criar `.env.example`**

```env
AIRFLOW_UID=50000
_POSTGRES_USER=airflow
_POSTGRES_PASSWORD=airflow
_POSTGRES_DB=airflow
AWS_ENDPOINT_URL=http://localstack:4566
S3_BUCKET=cost-data
AIRFLOW_WEBSERVER_PORT=8080
```

- [ ] **Step 2: Criar `Makefile`**

```makefile
.PHONY: up down logs ps shell verify

up:
	docker compose up -d --build

down:
	docker compose down

logs:
	docker compose logs -f

ps:
	docker compose ps

shell:
	docker compose exec airflow-webserver bash

verify:
	bash scripts/verify-phase1.sh
```

- [ ] **Step 3: Criar `.env` local para teste (não commitar)**

Run:

```bash
cp .env.example .env
echo "AIRFLOW_UID=$(id -u)" >> .env.tmp && grep -v '^AIRFLOW_UID=' .env >> .env.tmp && mv .env.tmp .env
```

Ou manualmente: `echo "AIRFLOW_UID=$(id -u)" > .env` e copiar demais vars de `.env.example`.

- [ ] **Step 4: Commit**

```bash
git add Makefile .env.example
git commit -m "feat: add Makefile targets and env example for local dev"
```

---

### Task 6: Script de verificação `verify-phase1.sh`

**Files:**
- Create: `scripts/verify-phase1.sh`

- [ ] **Step 1: Criar `scripts/verify-phase1.sh`**

```bash
#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "${ROOT}"

PORT="${AIRFLOW_WEBSERVER_PORT:-8080}"
BUCKET="${S3_BUCKET:-cost-data}"

echo "==> Checking docker compose services"
RUNNING=$(docker compose ps --status running --format '{{.Name}}' | wc -l)
if [[ "${RUNNING}" -lt 4 ]]; then
  echo "ERROR: expected at least 4 running services, got ${RUNNING}" >&2
  docker compose ps
  exit 1
fi
echo "OK: ${RUNNING} services running"

echo "==> Checking Airflow health on :${PORT}"
curl -sf "http://localhost:${PORT}/health" >/dev/null
echo "OK: Airflow healthy"

echo "==> Checking S3 bucket s3://${BUCKET}"
if command -v aws >/dev/null 2>&1; then
  aws --endpoint-url=http://localhost:4566 s3 ls "s3://${BUCKET}" >/dev/null
else
  docker run --rm \
    -e AWS_ACCESS_KEY_ID=test \
    -e AWS_SECRET_ACCESS_KEY=test \
    -e AWS_DEFAULT_REGION=us-east-1 \
    --add-host=host.docker.internal:host-gateway \
    amazon/aws-cli:2 \
    s3 ls "s3://${BUCKET}" --endpoint-url "http://host.docker.internal:4566" >/dev/null
fi
echo "OK: bucket exists"

echo "Phase 1 verification passed."
```

- [ ] **Step 2: Tornar executável**

Run: `chmod +x scripts/verify-phase1.sh`

- [ ] **Step 3: Commit**

```bash
git add scripts/verify-phase1.sh
git commit -m "feat: add Phase 1 end-to-end verification script"
```

---

### Task 7: `README.md`

**Files:**
- Modify: `README.md`

- [ ] **Step 1: Substituir `README.md` pelo conteúdo completo**

```markdown
# iFood Data Platform Costs

Portfólio público de monitoramento, análise e otimização de custos de plataforma de dados em cloud — alinhado ao time de Governança de Dados do iFood.

- [Cartão de visita](https://luizotavio.gotech.education)
- [Portfólio](https://luizotavio.gotech.education/portifolio)

## Arquitetura

```mermaid
flowchart LR
    subgraph implemented ["✅ Fase 1 — Implementado"]
        LS[LocalStack S3]
        PG[(Postgres)]
        AF[Airflow LocalExecutor]
    end

    subgraph planned ["📋 Planejado"]
        ING[ingestion/]
        DBT[dbt/]
        ANO[anomaly/]
        DASH[dashboards/ Streamlit]
    end

    ING -->|Parquet| LS
    LS --> DBT
    AF --> ING
    AF --> DBT
    AF --> ANO
    DBT --> DASH
    ANO --> DASH
    AF --- PG
```

## Stack

| Componente | Versão |
|------------|--------|
| Python | 3.11 |
| Apache Airflow | 2.8.4 |
| Postgres | 15 |
| LocalStack | 3.x (S3) |
| Docker Compose | v2 |

## Pré-requisitos

- Docker Engine + Docker Compose v2
- Make
- curl
- aws CLI (opcional; `make verify` usa Docker se ausente)

## Quick start

```bash
cp .env.example .env
# Linux: ajuste permissões do Airflow
echo "AIRFLOW_UID=$(id -u)" >> .env

make up        # sobe LocalStack, Postgres, Airflow
make verify    # valida health + bucket S3
```

- **Airflow UI:** http://localhost:8080 (admin / admin)
- **LocalStack S3:** http://localhost:4566

## Comandos Make

| Comando | Descrição |
|---------|-----------|
| `make up` | Sobe stack (`docker compose up -d --build`) |
| `make down` | Para serviços |
| `make logs` | Tail dos logs |
| `make ps` | Status dos containers |
| `make shell` | Bash no container `airflow-webserver` |
| `make verify` | Valida Fase 1 end-to-end |

## Estrutura de pastas

```
├── ingestion/          # geração de dados sintéticos (Fase 2)
├── dbt/                # modelos raw → staging → marts (Fase 2)
├── airflow/dags/       # DAGs de orquestração (Fase 2)
├── anomaly/            # detecção Z-Score / IQR (Fase 3)
├── dashboards/         # app Streamlit (Fase 4)
├── docker/             # Dockerfile e scripts de init
├── docs/               # specs, plans e ADRs
└── .plans/             # PDI e changelog de decisões
```

## Roadmap

| Fase | Status | Entregável |
|------|--------|------------|
| 1 — Fundação | 🟡 Em progresso | Docker Compose + scaffold |
| 2 — Pipeline | ⬜ Planejado | Ingestion + dbt + Airflow DAGs |
| 3 — Anomalias | ⬜ Planejado | `anomaly/detector.py` |
| 4 — Dashboard | ⬜ Planejado | Streamlit Cloud |
| 5 — Docs | ⬜ Planejado | ADRs + portfólio |

Detalhes: [.plans/README.md](.plans/README.md)

## Changelog de decisões

Decisões de design e implementação: [.plans/changelog.csv](.plans/changelog.csv)

Registrar nova entrada: skill `/changelog` ou `scripts/log-changelog.sh`.

## Troubleshooting

| Problema | Solução |
|----------|---------|
| Porta 8080 ocupada | Defina `AIRFLOW_WEBSERVER_PORT=8081` no `.env` |
| Permissão negada em `airflow/logs` | Recrie `.env` com `AIRFLOW_UID=$(id -u)` e `make down && make up` |
| `localstack-init` falhou | `docker compose logs localstack-init` |
```

- [ ] **Step 2: Commit**

```bash
git add README.md
git commit -m "docs: add README with full architecture and quick start"
```

---

### Task 8: Integração e validação final

**Files:**
- Modify: `.plans/changelog.csv` (via script)

- [ ] **Step 1: Subir stack**

Run: `make up`

Expected: todos os serviços `running` ou `healthy` após ~2 min; `airflow-init` e `localstack-init` em `exited (0)`.

- [ ] **Step 2: Rodar verificação**

Run: `make verify`

Expected:

```
==> Checking docker compose services
OK: N services running
==> Checking Airflow health on :8080
OK: Airflow healthy
==> Checking S3 bucket s3://cost-data
OK: bucket exists
Phase 1 verification passed.
```

- [ ] **Step 3: Smoke test Airflow UI**

Run: `curl -sf http://localhost:8080/health | head -c 200`

Expected: JSON com status saudável

- [ ] **Step 4: Registrar implementação no changelog**

Run:

```bash
.cursor/skills/changelog/scripts/log-changelog.sh \
  --phase "Fase 1" \
  --category implementation \
  --area scaffold \
  --summary "Fase 1 fundação implementada" \
  --detail "Docker Compose (LocalStack S3, Postgres, Airflow LocalExecutor), Makefile, verify-phase1.sh, README e estrutura de pastas. make up e make verify passando." \
  --rationale "Critérios de aceite da spec 2026-06-08-fase1-fundacao-design.md atendidos." \
  --status implemented
```

- [ ] **Step 5: Commit changelog**

```bash
git add .plans/changelog.csv
git commit -m "chore: log Phase 1 foundation implementation in changelog"
```

---

## Spec coverage checklist

| Spec requirement | Task |
|------------------|------|
| Estrutura de pastas PDI | Task 1 |
| `requirements.txt` raiz | Task 2 |
| `docker/airflow/Dockerfile` | Task 2 |
| `docker/localstack/init-s3.sh` | Task 3 |
| `docker-compose.yml` (6 serviços) | Task 4 |
| Healthchecks e depends_on | Task 4 |
| Volumes pré-mapeados | Task 4 |
| Makefile 6 targets | Task 5 |
| `.env.example` | Task 5 |
| `scripts/verify-phase1.sh` | Task 6 |
| README completo | Task 7 |
| `make up` + `make verify` passando | Task 8 |
| Changelog atualizado | Task 8 |

## Self-review

- [x] Sem placeholders TBD/TODO
- [x] Código completo em cada step de criação de arquivo
- [x] Comandos com output esperado
- [x] Cobertura total da spec Fase 1
- [x] Escopo Fase 2+ explicitamente ausente
