---
trigger: always_on
---

# Правило: префикс, папки и маркеры правок Samosbor

Обязательно для любой задачи в этом репозитории.

## 1. Фиксированные значения

| Что | Значение |
| --- | --- |
| Префикс кода | `Sam` |
| Папка кода | `_Samosbor` |
| Папка локалей | `_samosbor` |
| Маркер одной строки | `sam-edit` |
| Блок | `sam-start` / `sam-end` |
| Основной репозиторий | `vaciliykotov-sketch/space-front-erp-marines` |
| Личный форк | `dan4ikk3/space-front-erp-marines` |
| Ветка сборки | `samosbor` |

В этом репозитории всегда используется Samosbor. Определять чужой форк и подставлять чужие префиксы не нужно.

## 2. Где что лежит

1. Общая логика: `Content.Shared/_Samosbor`.
2. Серверные эффекты: `Content.Server/_Samosbor`.
3. Клиентский UI и визуал: `Content.Client/_Samosbor`.
4. Прототипы: `Resources/Prototypes/_Samosbor`.
5. Текстуры, звук, карты: `Resources/Textures/_Samosbor`, `Resources/Audio/_Samosbor`, `Resources/Maps/_Samosbor`.
6. Тесты: `Content.IntegrationTests/Tests/_Samosbor`.
7. Локали: `Resources/Locale/ru-RU/_samosbor`, `Resources/Locale/en-US/_samosbor`.

Новую логику в ванильные папки не класть. Ванилу трогать только минимальным хуком.

## 3. Префикс

Классы, компоненты, CVar, ID прототипов и ключи FTL получают префикс `Sam`:

- `SamFooComponent`
- `SamCCVars`
- `SamFooSystem`
- `ent-SamFoo`
- `id: SamFoo`

Не переименовывать ванильные сущности и маркеры без просьбы.

## 4. Маркеры правок

Маркер берётся отсюда, а не из соседнего файла:

| Тип файла | Одна строка | Блок |
| --- | --- | --- |
| `.cs`, `.swsl`, `.cpp`, `.hpp`, `.h`, `.java` | `// sam-edit` | `// sam-start` … `// sam-end` |
| `.yml`, `.yaml`, `.ftl`, `.py`, `.sh` | `# sam-edit` | `# sam-start` … `# sam-end` |
| `.xaml`, `.xml`, `.csproj`, `.props`, `.targets`, `.html` | `<!-- sam-edit -->` | `<!-- sam-start -->` … `<!-- sam-end -->` |

Правила:

1. `sam-edit` — одна строка; `sam-start` / `sam-end` — блок из нескольких строк.
2. `start` и `end` только парами; у `end` причины нет.
3. Причина — по-русски после маркера через ` - `: `// sam-start - правим гравитацию`.
4. Если в файле уже используется локальный стиль `Samosbor-start` / `Samosbor-end`, повторять его и не смешивать с `sam-*` в одном файле.
5. Чужие маркеры не трогать. Если правишь ту же строку — заменить маркер на `sam`.
6. Каждую правку ванильного файла регистрировать в `PATCHES.md`.

## 5. Прототипы и локали

1. Свои прототипы — только в `Resources/Prototypes/_Samosbor`, ID начинается с `Sam`.
2. В общем прототипе — только минимальная ссылка с `# sam-edit` или `# sam-start` / `# sam-end`.
3. Ключи FTL для своих сущностей — `ent-SamFoo`; `.suffix` и `.desc` совпадают с YAML.
4. Перед использованием ID, API, `using` или ключа FTL проверять, что они есть в репозитории.
