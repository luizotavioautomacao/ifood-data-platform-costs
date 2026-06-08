# Design: Fase 1 — Fundação

**Projeto:** `ifood-data-platform-costs`  
**Data:** 2026-06-08  
**Autor:** Luiz Otávio  
**Status:** Aprovado (brainstorming)

## Objetivo

Entregar o scaffold inicial do portfólio de governança de custos de plataforma de dados: estrutura de pastas, ambiente Docker local funcional (`make up`), README com arquitetura alvo completa e rastreabilidade de decisões via changelog.

**Fora de escopo (Fase 1):** ingestion, modelos dbt, DAGs de negócio, detecção de anomalias, dashboard Streamlit, ADRs.

## Decisões registradas

| ID changelog | Área | Decisão |
|--------------|------|---------|
| 1 | docker-compose | LocalStack S3 + Postgres + Airflow LocalExecutor (sem Athena) |
| 3 | dependencies | `requirements.txt` único na raiz |
| 4 | makefile | `up`, `down`, `logs`, `ps`, `shell` |
| 5 | readme | Diagrama Mermaid com todos os módulos; futuros marcados como planejado |

Decisão adicional nesta spec:

| Área | Decisão |
|------|---------|
| abordagem | Compose oficial Airflow + Dockerfile fino + init S3 |
| validação | Target `make verify` com `scripts/verify-phase1.sh` |

## Arquitetura

### Diagrama alvo (README)

```mermaid
flowchart LR
    subgraph implemented ["✅ Fase 1"]
        LS[LocalStack S3]
        PG[(Postgres)]
        AF[Airflow LocalExecutor]
    end

    subgraph planned ["📋 Planejado"]
        ING[ingestion/]
        DBT[dbt/]
        ANO[anomaly/]
        DASH[dashboards/]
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

### Serviços Docker

| Serviço | Imagem / build | Porta host | Função |
|---------|----------------|------------|--------|
| `postgres` | `postgres:15` | — (rede interna) | Metadados Airflow |
| `localstack` | `localstack/localstack:3` | 4566 | Simula S3 |
| `localstack-init` | `amazon/aws-cli:2` | — | Cria bucket `cost-data` |
| `airflow-init` | build `docker/airflow` | — | Migrations + usuário admin |
| `airflow-webserver` | build `docker/airflow` | 8080 | UI Airflow |
| `airflow-scheduler` | build `docker/airflow` | — | Scheduler LocalExecutor |

### Ordem de startup

1. `postgres` e `localstack` sobem com healthcheck.
2. `localstack-init` executa após LocalStack healthy → `aws s3 mb s3://cost-data` (idempotente).
3. `airflow-init` executa após Postgres healthy → `airflow db migrate` + usuário admin.
4. `airflow-scheduler` e `airflow-webserver` iniciam após `airflow-init` completed successfully.

### Healthchecks

| Serviço | Comando | Intervalo / retries |
|---------|---------|---------------------|
| `postgres` | `pg_isready -U airflow` | 5s, 5 retries |
| `localstack` | `curl -f http://localhost:4566/_localstack/health` | 5s, 10 retries |
| `airflow-webserver` | `curl -f http://localhost:8080/health` | 10s, 10 retries |

## Estrutura de arquivos

```
ifood-data-platform-costs/
├── .cursor/
│   ├── commands/changelog.md
│   └── skills/changelog/
├── .plans/
│   ├── README.md
│   └── changelog.csv
├── airflow/dags/.gitkeep
├── anomaly/.gitkeep
├── dashboards/.gitkeep
├── dbt/.gitkeep
├── docs/
│   └── superpowers/specs/
│       └── 2026-06-08-fase1-fundacao-design.md
├── ingestion/.gitkeep
├── docker/
│   ├── airflow/Dockerfile
│   └── localstack/init-s3.sh
├── scripts/verify-phase1.sh
├── docker-compose.yml
├── Makefile
├── requirements.txt
├── .env.example
├── .gitignore
└── README.md
```

### Volumes pré-mapeados (vazios na Fase 1)

- `./airflow/dags` → `/opt/airflow/dags`
- `./ingestion` → `/opt/airflow/ingestion`
- `./dbt` → `/opt/airflow/dbt`

Evita refactor do compose na Fase 2.

## Componentes

### `docker/airflow/Dockerfile`

- Base: `apache/airflow:2.8.4-python3.11`
- Copia `requirements.txt` da raiz e instala com constraint file oficial do Airflow 2.8.4 / Python 3.11.
- Usuário `airflow` (não root).

### `requirements.txt` (Fase 1)

Conteúdo mínimo:

- `apache-airflow==2.8.4`
- Constraint file referenciado no Dockerfile (URL oficial Apache Airflow).

Sem Faker, pandas ou pyarrow — adicionados na Fase 2 com `ingestion/`.

### `docker/localstack/init-s3.sh`

- Usa `AWS_ENDPOINT_URL=http://localstack:4566`.
- Cria bucket `cost-data`; ignora erro se bucket já existir.
- Exit 1 em falha de conectividade.

### `Makefile`

| Target | Ação |
|--------|------|
| `up` | `docker compose up -d --build` |
| `down` | `docker compose down` |
| `logs` | `docker compose logs -f` |
| `ps` | `docker compose ps` |
| `shell` | `docker compose exec airflow-webserver bash` |
| `verify` | `scripts/verify-phase1.sh` |

### `scripts/verify-phase1.sh`

1. Verifica containers em estado `running` ou `healthy`.
2. `curl -sf http://localhost:8080/health`.
3. `aws --endpoint-url=http://localhost:4566 s3 ls s3://cost-data`.

Exit 0 = Fase 1 validada; exit 1 com mensagem clara por etapa.

### `.env.example`

```env
AIRFLOW_UID=50000
_POSTGRES_USER=airflow
_POSTGRES_PASSWORD=airflow
_POSTGRES_DB=airflow
AWS_ENDPOINT_URL=http://localstack:4566
S3_BUCKET=cost-data
AIRFLOW_WEBSERVER_PORT=8080
```

README documenta criação de `.env` no Linux: `echo -e "AIRFLOW_UID=$(id -u)" > .env`.

### `README.md`

Seções obrigatórias:

1. Objetivo (portfólio alinhado à Governança de Dados iFood)
2. Diagrama Mermaid completo com legenda ✅ implementado / 📋 planejado
3. Stack e versões (Python 3.11, Airflow 2.8, LocalStack 3, Postgres 15)
4. Pré-requisitos (Docker, Docker Compose v2, Make)
5. Quick start (`cp .env.example .env`, ajustar `AIRFLOW_UID`, `make up`, `make verify`)
6. URLs e credenciais padrão (admin / documentado em `.env.example`)
7. Estrutura de pastas
8. Roadmap por fase (checklist linkando `.plans/README.md`)
9. Changelog → `.plans/changelog.csv`

## Error handling

| Situação | Comportamento |
|----------|---------------|
| Porta 8080 ocupada | Documentar override `AIRFLOW_WEBSERVER_PORT` no `.env` |
| `AIRFLOW_UID` incorreto | Instrução no README para Linux |
| LocalStack init falha | Log em `localstack-init`; script retorna exit 1 |
| Re-execução de `make up` | Init scripts idempotentes |
| Endpoint S3 em containers | Sempre `AWS_ENDPOINT_URL`, nunca `localhost` dentro de containers |

## `.gitignore`

```
.env
__pycache__/
*.pyc
.pytest_cache/
dbt/target/
dbt/dbt_packages/
dbt/logs/
airflow/logs/
*.log
.DS_Store
.idea/
.vscode/
```

## Critérios de aceite (Fase 1)

- [ ] `make up` sobe todos os serviços sem erro
- [ ] Airflow UI acessível em `http://localhost:8080`
- [ ] Bucket `s3://cost-data` existe no LocalStack
- [ ] `make verify` retorna exit 0
- [ ] Estrutura de pastas conforme PDI
- [ ] README com diagrama completo e roadmap
- [ ] Decisões registradas em `.plans/changelog.csv`

## Convenções para fases futuras

- Athena no LocalStack: Fase 2, junto com modelos dbt `raw`.
- Toda decisão de implementação: registrar via skill `/changelog`.
- Dependências de ingestion (Faker, pandas, pyarrow): adicionar ao `requirements.txt` na Fase 2.

## Referências

- PDI: `.plans/README.md`
- Changelog: `.plans/changelog.csv`
- Skill changelog: `.cursor/skills/changelog/SKILL.md`
