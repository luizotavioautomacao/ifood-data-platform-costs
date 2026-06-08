---
name: changelog
description: >-
  Registra decisões e alterações do projeto em .plans/changelog.csv.
  Use quando o usuário pedir /changelog, registrar mudanças, log de decisões
  de brainstorming, audit trail da sessão ou histórico do PDI.
---

# Changelog

Registro centralizado em **`.plans/changelog.csv`**.

## Colunas

| Coluna | Valores | Obrigatório |
|--------|---------|-------------|
| `id` | Inteiro sequencial (próximo = max(id)+1) | sim |
| `timestamp` | ISO 8601 com timezone (`2026-06-08T14:30:00-03:00`) | sim |
| `phase` | `Fase 1` … `Fase 5`, ou `geral` | sim |
| `category` | `decision`, `implementation`, `docs`, `brainstorming`, `fix`, `chore` | sim |
| `area` | Módulo ou tema (`docker-compose`, `dbt`, `airflow`, `plans`, `skill`, etc.) | sim |
| `summary` | Título em uma linha (≤ 120 chars) | sim |
| `detail` | Descrição completa da mudança | sim |
| `rationale` | Motivo / contexto | sim |
| `author` | Quem registrou (padrão: `Luiz Otávio`) | sim |
| `status` | `pending`, `approved`, `implemented`, `superseded` | sim |

## Quando registrar

- Decisões de design (brainstorming, ADRs, escolhas de stack)
- Implementações concluídas (scaffold, DAG, modelo dbt)
- Correções e mudanças de escopo
- Criação/alteração de docs ou skills do projeto

**Não registrar**: commits triviais, typos isolados sem impacto, ou passos intermediários de debug.

## Como registrar

### Preferido — script

```bash
.cursor/skills/changelog/scripts/log-changelog.sh \
  --phase "Fase 1" \
  --category decision \
  --area docker-compose \
  --summary "Título curto" \
  --detail "Descrição completa." \
  --rationale "Por que essa escolha." \
  --status approved
```

Opções: `--author` (padrão `Luiz Otávio`), `--timestamp` (padrão: agora em `-03:00`).

### Manual

1. Ler `.plans/changelog.csv` e obter o próximo `id`.
2. Escapar campos com vírgula ou aspas usando CSV RFC (aspas duplas internas duplicadas).
3. Acrescentar uma linha ao final do arquivo.
4. Confirmar ao usuário: `id`, `summary` e `status`.

## Regras

- Uma linha por evento significativo; não agrupar decisões distintas.
- Se uma decisão substituir outra, marcar a antiga como `superseded` e criar linha nova.
- `summary` deve ser legível isoladamente; `detail` traz o contexto.
- Após registrar, mencionar brevemente na resposta ao usuário (sem colar o CSV inteiro).

## Exemplos

**Decisão de brainstorming:**
```bash
.cursor/skills/changelog/scripts/log-changelog.sh \
  --phase "Fase 1" --category decision --area docker-compose \
  --summary "MVP local stack — LocalStack S3 only" \
  --detail "Sem Athena na fundação." \
  --rationale "Reduz atrito no setup inicial." \
  --status approved
```

**Implementação concluída:**
```bash
.cursor/skills/changelog/scripts/log-changelog.sh \
  --phase "Fase 1" --category implementation --area scaffold \
  --summary "Estrutura de pastas e docker-compose.yml" \
  --detail "Criados ingestion/, dbt/, airflow/dags/, dashboards/, anomaly/, docs/." \
  --rationale "Entregável da Fase 1 conforme PDI." \
  --status implemented
```
