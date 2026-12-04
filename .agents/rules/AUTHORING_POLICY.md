# Rule Authoring Policy

## Scope

В репозитории две ветки правил:

- `.agents/rules` — источник истины, здесь лежит полный текст правил.
- `.agent/rules` — слой совместимости Antigravity.

## Required Rule

Для каждого файла `.agents/rules/<rule-name>.md` держать мост:

- `.agent/rules/<rule-name>.md`

При создании, обновлении, переименовании или удалении правила в `.agents/rules`
в том же PR менять и мост в `.agent/rules`.

## Bridge Contract

Каждый мост в `.agent/rules` должен содержать:

- `trigger`: копию `trigger` из `.agents/rules/<rule-name>.md`.
- `metadata.source_rule`: `../../../.agents/rules/<rule-name>.md`.
- Ссылку в теле markdown на `../../../.agents/rules/<rule-name>.md`.

## PR Checklist Gate

PR неполный, если правило есть в `.agents/rules`, но нет моста в `.agent/rules`.

Проверка перед пушем:

`pwsh ./.agents/rules/check-rule-bridges.ps1`
