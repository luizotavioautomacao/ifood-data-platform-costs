# PDI — Engenheiro de Dados Especialista (iFood)
## Projeto: `ifood-data-platform-costs`
**Autor:** Luiz Otávio  
**Stack alvo:** Python · dbt · Airflow · AWS S3 · Spark · Streamlit  
**Objetivo:** Construir um portfólio público que demonstre capacidade de monitorar, analisar e otimizar custos de plataforma de dados em cloud — alinhado diretamente com o time de Governança de Dados do iFood.

---

## Fase 1 — Fundação (Semanas 1–2)

### Estudos
- [ ] **FinOps Fundamentals** — `learn.finops.org` (Cloud FinOps Practitioner, gratuito)
- [ ] **dbt Core** — `courses.getdbt.com` (Fundamentos, ~4h)
- [ ] **Databricks Community Edition** — criar conta, rodar primeiro notebook Spark
- [ ] **LocalStack** — setup local para simular S3, Athena, Lambda sem custo

### Entregáveis
- [ ] Repositório público criado: `github.com/luizotavioautomacao/ifood-data-platform-costs`
- [ ] `README.md` inicial com arquitetura planejada (diagrama Mermaid)
- [ ] `docker-compose.yml` com Airflow + LocalStack + Postgres

### Estrutura de pastas
```
ifood-data-platform-costs/
├── ingestion/          # scripts Python de coleta e geração de dados
├── dbt/                # modelos de transformação (raw → staging → marts)
├── airflow/
│   └── dags/           # DAGs de orquestração
├── dashboards/         # app Streamlit
├── anomaly/            # detecção de anomalias de custo
├── docs/               # ADRs, diagramas, decisões técnicas
└── docker-compose.yml
```

---

## Fase 2 — Pipeline de Dados (Semanas 3–5)

### Entregável 1 — Geração de dados sintéticos
- [ ] Script Python com **Faker** simulando eventos de uso de plataforma:
  - Databricks DBUs consumidos por job/domínio
  - Leituras/escritas S3 por bucket e prefixo
  - Queries Athena por workgroup
- [ ] Output em Parquet particionado por `dt=YYYY-MM-DD` no LocalStack S3

### Entregável 2 — Transformação com dbt
- [ ] Camada `raw` — tabelas externas sobre os Parquets do S3
- [ ] Camada `staging` — limpeza, tipagem, enriquecimento com metadados de domínio
- [ ] Camada `marts` — modelos analíticos:
  - `mart_cost_by_domain` — custo agregado por domínio de dados
  - `mart_cost_trend` — série temporal de custos diários
  - `mart_top_consumers` — ranking de maiores consumidores de recursos
- [ ] Testes dbt: `not_null`, `unique`, `accepted_values`

### Entregável 3 — Orquestração com Airflow
- [ ] DAG `daily_cost_ingestion` — coleta diária dos dados sintéticos → S3
- [ ] DAG `daily_dbt_run` — executa modelos dbt em sequência após ingestão
- [ ] DAG `daily_anomaly_check` — aciona detecção de anomalias pós-transformação
- [ ] Uso de `TaskGroup` e `sensor` para dependências entre DAGs

---

## Fase 3 — Detecção de Anomalias (Semana 6)

### Entregável 4 — Anomaly Detection em Python
- [ ] Módulo `anomaly/detector.py` com duas estratégias:
  - **Z-Score** para desvios em séries longas
  - **IQR (Interquartile Range)** para outliers pontuais
- [ ] Output: tabela `anomalies` no dbt mart com flag, score e domínio afetado
- [ ] Mock de alerta: log estruturado JSON + webhook Slack opcional

### Conceitos demonstrados
- Monitoramento de uso de plataforma de dados
- Identificação de oportunidades de otimização de custos
- Observabilidade de pipelines (logs, métricas, alertas)

---

## Fase 4 — Dashboard Streamlit (Semana 7)

### Entregável 5 — App de Custos
- [ ] Página **Overview** — custo total, tendência 30 dias, variação vs. semana anterior
- [ ] Página **Por Domínio** — ranking, drill-down por serviço (S3, Athena, Databricks)
- [ ] Página **Anomalias** — lista de eventos detectados com score e contexto
- [ ] Página **Eficiência** — custo por GB processado, custo por job executado
- [ ] Deploy no **Streamlit Cloud** (gratuito) com link público no portfólio

---

## Fase 5 — Documentação Técnica (Semana 8)

### Entregável 6 — README e ADRs
- [ ] **Diagrama de arquitetura** em Mermaid no README
- [ ] **ADR-001** — Por que dbt e não transformações diretas em Spark?
- [ ] **ADR-002** — Por que Airflow e não Prefect/Dagster?
- [ ] **ADR-003** — Por que LocalStack para simular AWS?
- [ ] Seção "Como rodar localmente" com `make up` via Makefile
- [ ] Seção "Próximos passos" — Databricks real, AWS real, FinOps tags

### Entrada no portfólio
Adicionar em `luizotavio.gotech.education/portifolio`:
> **iFood-style Data Cost Governance** → [GitHub] [Dashboard ao vivo]  
> *Monitoramento de custos de plataforma de dados: Python, dbt, Airflow, S3/LocalStack, Streamlit. Detecção de anomalias por domínio de dados.*

---

## Cronograma

| Semana | Fase | Entregável principal |
|--------|------|----------------------|
| 1 | Fundação | Repo + Docker Compose + estudos FinOps/dbt |
| 2 | Fundação | Estrutura completa de pastas + README arquitetura |
| 3 | Pipeline | Geração de dados sintéticos → S3 |
| 4 | Pipeline | Modelos dbt (raw → staging → marts) |
| 5 | Pipeline | DAGs Airflow orquestrando tudo |
| 6 | Anomalias | Detector Python + tabela `anomalies` |
| 7 | Dashboard | App Streamlit deployado publicamente |
| 8 | Docs | README técnico + ADRs + portfólio atualizado |

---

## Referências de Estudo

| Recurso | Link | Prioridade |
|---------|------|------------|
| FinOps Practitioner | `learn.finops.org` | 🔴 Alta |
| dbt Fundamentals | `courses.getdbt.com` | 🔴 Alta |
| Databricks Academy | `academy.databricks.com` | 🟡 Média |
| Airflow Quickstart | `airflow.apache.org/docs` | 🔴 Alta |
| LocalStack Docs | `docs.localstack.cloud` | 🟡 Média |
| AWS CUR Reference | `docs.aws.amazon.com/cur` | 🟡 Média |

---

# .spec

```
codex spec init ifood-data-platform-costs
```

## Spec: `ifood-data-platform-costs`

```yaml
name: ifood-data-platform-costs
description: >
  Pipeline de monitoramento de custos e eficiência de plataforma de dados,
  simulando o ambiente de Governança de Dados do iFood.
  Gera dados sintéticos de uso (Databricks, S3, Athena), transforma com dbt,
  orquestra com Airflow, detecta anomalias em Python e expõe dashboard Streamlit.

version: 0.1.0
author: Luiz Otávio <luizotavioautomacao@gmail.com>
repo: https://github.com/luizotavioautomacao/ifood-data-platform-costs

stack:
  language: python
  version: "3.11"
  infrastructure:
    - localstack       # simulação AWS local (S3, Athena)
    - docker-compose   # orquestração local de serviços
  data:
    - dbt-core         # transformação SQL em camadas (raw, staging, marts)
    - apache-airflow   # orquestração de DAGs
    - pandas           # manipulação de dados
    - faker            # geração de dados sintéticos
    - pyarrow          # escrita em Parquet
  analytics:
    - streamlit        # dashboard interativo
    - plotly           # visualizações
  testing:
    - pytest
    - dbt-tests        # not_null, unique, accepted_values

modules:
  - name: ingestion
    description: Geração de dados sintéticos de custo (DBUs, S3, Athena) e upload para S3/LocalStack
    entrypoint: ingestion/generate_costs.py

  - name: dbt
    description: Modelos de transformação em três camadas
    layers:
      - raw: tabelas externas sobre Parquet no S3
      - staging: limpeza, tipagem, metadados de domínio
      - marts:
          - mart_cost_by_domain
          - mart_cost_trend
          - mart_top_consumers

  - name: airflow
    description: DAGs de orquestração diária
    dags:
      - daily_cost_ingestion
      - daily_dbt_run
      - daily_anomaly_check

  - name: anomaly
    description: Detecção de anomalias de custo por domínio (Z-Score + IQR)
    entrypoint: anomaly/detector.py
    output: tabela dbt `marts.anomalies`

  - name: dashboards
    description: App Streamlit com páginas Overview, Por Domínio, Anomalias e Eficiência
    entrypoint: dashboards/app.py
    deploy: streamlit-cloud

tasks:
  - id: scaffold
    description: Criar estrutura de pastas, docker-compose e Makefile
    priority: 1

  - id: synthetic-data
    description: Implementar generate_costs.py com Faker gerando eventos de uso
    priority: 2
    depends_on: scaffold

  - id: dbt-models
    description: Criar modelos raw, staging e marts com testes
    priority: 3
    depends_on: synthetic-data

  - id: airflow-dags
    description: Implementar as três DAGs com TaskGroup e sensors
    priority: 4
    depends_on: dbt-models

  - id: anomaly-detection
    description: Implementar detector Z-Score/IQR e integrar com dbt mart
    priority: 5
    depends_on: dbt-models

  - id: streamlit-dashboard
    description: Construir app com 4 páginas e deploy no Streamlit Cloud
    priority: 6
    depends_on:
      - dbt-models
      - anomaly-detection

  - id: documentation
    description: README com diagrama Mermaid, ADRs e instruções de execução local
    priority: 7
    depends_on: streamlit-dashboard

acceptance_criteria:
  - Pipeline roda end-to-end com `make up && make run`
  - dbt models passam em todos os testes
  - Dashboard acessível publicamente via Streamlit Cloud
  - Anomalias detectadas e logadas para pelo menos 2 domínios simulados
  - README documenta arquitetura, decisões e como rodar localmente
```