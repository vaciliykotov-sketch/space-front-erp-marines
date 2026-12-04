# Skill Authoring Policy

## Scope

В репозитории две ветки скиллов:

- `.agents/skills` — источник истины, здесь лежит полный текст скиллов и ресурсы.
- `.agent/skills` — слой совместимости Antigravity.

## Required Rule

Для каждого скилла `.agents/skills/<skill-name>` держать мост:

- `.agent/skills/<skill-name>/SKILL.md`

При создании, обновлении, переименовании или удалении скилла в `.agents/skills`
в том же PR менять и мост в `.agent/skills`.

## Bridge Contract

Каждый мост в `.agent/skills` должен содержать:

- `name`: точное имя папки `<skill-name>` в hyphen-case.
- `description`: копию `description` из `.agents/skills/<skill-name>/SKILL.md`.
- `metadata.source_skill`: `../../../.agents/skills/<skill-name>/SKILL.md`.
- Ссылку в теле markdown на `../../../.agents/skills/<skill-name>/SKILL.md`.

## PR Checklist Gate

PR неполный, если скилл есть в `.agents/skills`, но нет моста в `.agent/skills`.

Проверка перед пушем:

`pwsh ./.agents/skills/check-skill-bridges.ps1`
