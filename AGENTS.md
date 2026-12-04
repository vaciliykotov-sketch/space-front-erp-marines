# Инструкции для агентов Samosbor

Режим работы: **Caveman (Lite)** — максимально кратко, без приветствий, вежливости и вводных слов. Только результат, код и минимум пояснений.

Это короткий вход. Полные правила лежат в `.agents/rules`, скиллы — в `.agents/skills`, совместимые мосты — в `.agent`.

## 1. Старт сессии

В начале сессии и после сжатия контекста:

1. Прочитать `AGENTS.md` и `.agents/rules`. Обязательно: `ss14-codebase-prefix-detection.md`, `ss14-interaction-flow.md`, `ss14-testing-guidelines.md`, `samosbor-development-standards.md`.
2. Выбрать нужные скиллы из `.agents/skills` по таблице ниже.
3. Если требуется Rider MCP, а он недоступен — работать обычными инструментами.

Не перечитывать всё на каждое сообщение, если задача не сменилась.

## 2. Проект и репозитории

- **Проект:** Samosbor — своя сборка Space Station 14 на RobustToolbox.
- **upstream:** https://github.com/vaciliykotov-sketch/space-front-erp-marines
- **fork / origin:** https://github.com/dan4ikk3/space-front-erp-marines
- **Активная ветка сборки:** `samosbor`.
- Новую ветку делать от актуального `upstream/samosbor`.
- Пуш — в личный форк, PR — в `samosbor` основного репозитория.
- Наличие файлов проверять через `git ls-tree upstream/samosbor` и `git log --grep`.

## 3. Папки, префиксы и маркеры

### 3.1 Папки

- Код: `Content.Shared/_Samosbor`, `Content.Server/_Samosbor`, `Content.Client/_Samosbor`.
- Прототипы: `Resources/Prototypes/_Samosbor`.
- Ресурсы: `Resources/Textures/_Samosbor`, `Resources/Audio/_Samosbor`, `Resources/Maps/_Samosbor`.
- Тесты: `Content.IntegrationTests/Tests/_Samosbor`.
- Локали: `Resources/Locale/ru-RU/_samosbor`, `Resources/Locale/en-US/_samosbor`.

Папки называть точно так. Свой код в ванильные папки не класть.

### 3.2 Префикс

Классы, компоненты, CVar, ID прототипов и ключи FTL — с префиксом `Sam`: `SamFooComponent`, `SamCCVars`, `ent-SamFoo`.

### 3.3 Маркеры правок

- C#: `// sam-edit` для одной строки, `// sam-start` / `// sam-end` для блока.
- YAML / FTL: `# sam-edit`, `# sam-start` / `# sam-end`.
- Других вариантов не придумывать. Если рядом уже используется локальный стиль `Samosbor-start` / `Samosbor-end` — повторять его, не смешивать.
- Причина правки — по-русски, после маркера.
- Чужие маркеры не трогать. Правишь ту же строку — заменить маркер на `sam`.
- Каждую правку ванильного файла регистрировать в `PATCHES.md`.

## 4. Git и коммиты

- Ветку делать от актуального `upstream/samosbor`, не от рабочей ветки с чужой историей.
- Имена веток — кратко и по делу.
- Пуш — в `fork`, PR — в `samosbor`.
- Коммиты только от имени `dan4ikk3`. Без `Co-Authored-By`, ссылок на сессии и упоминаний ИИ.
- Сообщение коммита — как указал пользователь; если не указано — коротко по-русски.
- Не плодить лишние коммиты: перед PR склеивать в один. Серию фиксов продолжать по нумерации из `git log`.
- Историю ветки с открытым PR не переписывать без просьбы.
- Хук «unpushed commits» ложный: он сверяет с `origin`, а пуш идёт в `fork`. Проверять `git rev-list --count fork/<ветка>..HEAD`.
- Сетевые git-команды запускать с таймаутом: `timeout 90 git fetch ...`.
- Без `dotnet` не заявлять «собрано», «проверено», «работает».

## 5. Язык и комментарии

- Комментарии — мало, по-русски, простым языком. Только «почему», одна короткая строка.
- Идентификаторы, имена типов, API и loc-key не переводить.
- Для `Sponsor*` писать «спонсор», не `donor`/`donator`.
- Не оставлять TODO в готовом PR, не пересказывать очевидный код, не шутить и не материться.
- FTL: `ru-RU` и `en-US` менять вместе; `.suffix` и `.desc` совпадают с YAML.
- В `ru-RU` не использовать `THE()`, писать `{ $item }`; избегать родовых окончаний в скобках.

## 6. Код

- Общая логика — в `Content.Shared/_Samosbor`, серверные эффекты — в `Content.Server/_Samosbor`, UI — в `Content.Client/_Samosbor`.
- Один тип на файл. Большие системы делить на `partial`-файлы по ответственности.
- Компоненты — `sealed partial`, `[RegisterComponent]`, `[DataField]`, `[AutoNetworkedField]` для полей, нужных клиенту.
- Логику не пихать в компонент, сеттеры, конструктор или `OnDeserialized`.
- Подписки — `SubscribeLocalEvent` в `Initialize()`; пару «компонент + событие» подписывать ровно один раз.
- `[ByRefEvent]` и `record struct` принимать с `ref`; классовые события — без `ref`.
- Перед записью в чужой компонент проверять `[Access]`; иначе анализатор `RA0002`.
- Где анализатор требует — `TryComp(uid, out TransformComponent? xform)` без generic.
- `Can*`/`Try*` не показывают сообщения без `quiet == false`. Цепочка: `OnEvent → TryDo → CanDo → Do`.
- Всё настраиваемое — в YAML через `[DataField]`; магических чисел, строк и путей в C# нет.
- CVar — в `Content.Shared/_Samosbor/.../SamCCVars.<Тема>.cs`, имя вида `"service.enabled"`, флаги `CVar.SERVERONLY` (для сохраняемых `| CVar.ARCHIVE`).
- Новые интеграции по умолчанию выключены.
- Консольные команды — `snake_case` (`sam_spawn_anomaly`), каждое действие писать в админ-лог.
- HTTP: ретраи только на сетевые сбои, таймауты и 5xx; `CancellationToken` пробрасывать; `OperationCanceledException` ловить отдельно.
- Создал сущность — удалять в `ComponentShutdown` / `EntityTerminatingEvent`; таймеры отменять в `Shutdown`; на ручные подписки — отписываться.
- Удаление вне обычного выхода не должно оставлять счётчики и списки грязными.

Подробности — в `.agents/rules/samosbor-development-standards.md`.

## 7. Rider MCP

Проверять доступность Rider MCP. Если доступен:

1. Проверять им изменённые файлы и исправлять его ошибки, кроме случаев, когда предложение противоречит логике (например, сделать приватным задуманный public API).
2. Использовать его для остальных задач.

Приоритет: `search_symbol`, `search_text`, `search_regex`, `search_file`, `list_directory_tree` → `read_file`, `get_symbol_info`, `get_file_problems` → `replace_text_in_file`, `rename_refactoring`, `reformat_file`.

Запрещены: `execute_terminal_command`, `execute_run_configuration`, `get_run_configurations`, `get_project_modules`, `get_project_dependencies`.

Если Rider MCP недоступен — работать обычными инструментами.

## 8. Скиллы

Всегда:

- `ss14-naming-conventions`
- `ss14-ecs-prototypes`
- `ss14-upstream-maintenance`

Если нужен C#:

- `ss14-ecs-components`
- `ss14-ecs-entities`
- `ss14-ecs-prototypes`
- `ss14-ecs-systems`
- `ss14-events`
- `ss14-prediction`

По теме:

- Звук — `ss14-audio-system-api`; `ss14-audio-system-core` только для глубокой архитектуры.
- UI — нужный `ss14-ui-*`.
- Сеть/предсказание — `ss14-netcode`, `ss14-pvs`, `ss14-prediction`.
- БД/миграции — `ss14-databases`, `ss14-migrations`.
- Большие C#-правки (примерно 300+ строк) — `ss14-documentation-writing`.
- Горячие пути — `ss14-standard-optimizations`.

Если составляешь план — включи в него нужные скиллы. Для большой задачи заведи временный файл с решениями и важными местами, удали после.

## 9. Тестирование

- YAML/FTL: `dotnet run --project Content.YAMLLinter/Content.YAMLLinter.csproj --no-build`; если линтер не собран — сначала `dotnet build Content.YAMLLinter/Content.YAMLLinter.csproj --configuration Release --no-restore /m`.
- C#: `dotnet build <проект>.csproj --configuration Debug`.
- Клиент: `dotnet run --project Content.Client/Content.Client.csproj` (или `--configuration Tools`).
- Все тесты: `dotnet test SpaceStation14.slnx --configuration DebugOpt --no-build`.
- Один тест: `dotnet test Content.IntegrationTests/Content.IntegrationTests.csproj --configuration DebugOpt --no-build --filter "FullyQualifiedName~GravityGridTest"`.
- Не запускать больше двух тестов одновременно. Завершать запущенные процессы.
- Без `dotnet`: писать скрипт с `assert` на число вхождений, проверять парсинг YAML, наличие ID и ключей локали в обеих локалях.
- Упавший CI сверять с `git diff --stat upstream/samosbor`. Если упавших файлов нет в diff — «не моё», не трогать.

## 10. PR и ответ

- PR заполнять по `.github/PULL_REQUEST_TEMPLATE.md`; менять только описание и ченджлог, скриншоты не добавлять без просьбы.
- Ченджлог: `:cl: dan4ikk3`, далее `- add:` / `- tweak:` / `- fix:` / `- remove:`, до `:end-cl:`. Писать «Добавлена…», продолжение переносить на следующую строку.
- Разбор ревью: исправлять реальные ошибки; спорные пункты оставлять и кратко объяснять почему.
- Делать ровно то, что просили. «Идеи» и «обсудить» — разговор без реализации.
- Ответ пользователю: коротко, по-русски, без пересказа шагов. В конце 1–2 строки: **что не проверялось и какой риск**.

## 11. CI

Workflows лежат в `.github/workflows` и запускаются на ветке `samosbor`: сборка и тесты, YAML-линтер, проверка CRLF, упаковка, валидация карт/RSI/RGA и map checker. Перед пушем по возможности прогнать те же проверки локально.
