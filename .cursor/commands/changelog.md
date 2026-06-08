---
description: >-
  Registrar decisão ou alteração em .plans/changelog.csv.
  Use quando o usuário pedir /changelog, log de mudanças ou audit trail do PDI.
---

# /changelog

Aplicar a skill **`changelog`**: ler `.cursor/skills/changelog/SKILL.md` e acrescentar uma linha em `.plans/changelog.csv` via `scripts/log-changelog.sh` (ou manualmente se o script não couber no contexto).
