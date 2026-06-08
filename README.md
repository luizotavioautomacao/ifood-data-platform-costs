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

Registrar nova entrada: skill `/changelog` ou `.cursor/skills/changelog/scripts/log-changelog.sh`.

## Troubleshooting

| Problema | Solução |
|----------|---------|
| Porta 8080 ocupada | Defina `AIRFLOW_WEBSERVER_PORT=8081` no `.env` |
| Permissão negada em `airflow/logs` | Recrie `.env` com `AIRFLOW_UID=$(id -u)` e `make down && make up` |
| `localstack-init` falhou | `docker compose logs localstack-init` |
