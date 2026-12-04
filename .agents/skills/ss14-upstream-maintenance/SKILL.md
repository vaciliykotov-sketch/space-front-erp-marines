---
name: ss14-upstream-maintenance
description: Guide to working with the Samosbor Space Station 14 fork with project-folder isolation (`_Samosbor`, `_samosbor`) to minimize merge conflicts with the upstream. Use when modifying vanilla code or prototypes.
---

# 🛡️ Working with upstream code and minimizing conflicts

This skill describes the standards adopted in Samosbor for working with code inherited from upstream Space Station 14.
**Main goal:** keep the ability to receive upstream updates (merge) with minimal manual conflict resolution.

Before making changes, determine the project folder and edit markers using the `ss14-codebase-prefix-detection` rule. In Samosbor they are always the same: folder `_Samosbor`, locale folder `_samosbor`, prefix `Sam`.

Keep all new fork-owned code in `_Samosbor`. Do not move new files into vanilla folders just because the behavior is vanilla, came from another fork, or looks "not fork-specific".

## ⚠️ Golden rule

> [!IMPORTANT]
> **Minimizing changes to vanilla files is MORE IMPORTANT than "pretty" architecture.**
> It is better to leave a one-line hook in a vanilla file than to rewrite half the system and create merge hell.

## 📁 Folder structure

To separate vanilla code from ours, use folders starting with `_`:

- `Content.Shared/_Samosbor`
- `Content.Server/_Samosbor`
- `Content.Client/_Samosbor`
- `Resources/Prototypes/_Samosbor`
- `Resources/Textures/_Samosbor`
- `Resources/Audio/_Samosbor`
- `Resources/Maps/_Samosbor`
- `Content.IntegrationTests/Tests/_Samosbor`
- `Resources/Locale/ru-RU/_samosbor`, `Resources/Locale/en-US/_samosbor`

**Why `_`?**
- The folder is always at the top of the file list and is easy to find.
- It visually separates our code from vanilla.

**What goes into `_Samosbor`?**
1. **New files:** new systems, components, prototypes.
2. **Partial classes:** extensions of vanilla classes (see below).
3. **Assets:** new sprites, sounds, textures, maps.

> [!TIP]
> **Isolation principle:**
> Try to keep 99% of unique code inside `_Samosbor`.
> Only **minimal** edits (hooks, events) that connect vanilla code to ours should remain in vanilla folders.

## 🛠️ Modifying C# code

When modifying vanilla code (outside the project folder), use these patterns.

### 1. Pattern `sam-edit`

Used for a one-line change inside an existing method or property.

**Format:**
```csharp
component.Field = 123; // sam-edit - увеличиваем радиус для баланса
```

### 2. Pattern `sam-start` / `sam-end`

Used for a block of new or changed logic.

**Format:**
```csharp
// sam-start - краткая причина изменений
if (TryComp<AirlockComponent>(uid, out var airlock))
{
    // ...новая логика...
}
// sam-end
```

Rules:
1. `sam-edit` marks exactly one line.
2. `sam-start` / `sam-end` wrap a block; `end` has no reason phrase.
3. The reason is written in Russian after ` - `.
4. If the file already uses the local `Samosbor-start` / `Samosbor-end` style, repeat it and do not mix styles in one file.
5. Do not touch other people's markers. If you edit the same line, replace the marker with `sam`.

### 3. Partial classes

If you need to add a **new field, property or method** to an existing class or system, **DO NOT** write it in a vanilla file.
Instead, create a `partial` class in `_Samosbor`.

**Pattern:**
1. Find the upstream file that owns the behavior being extended.
2. Mirror its name:
   - `<UpstreamFile>.cs` → `<UpstreamFile>.Sam.cs`;
   - `<UpstreamFile>.<Section>.cs` → `<UpstreamFile>.<Section>.Sam.cs`.
3. Declare the class as `partial` with the same namespace.
4. Suppress the namespace mismatch warning if necessary.

**Example:**

*Vanilla file (`Content.Shared/Example/Systems/SharedExampleSystem.cs`):*
```csharp
namespace Content.Shared.Example.Systems;

public abstract partial class SharedExampleSystem : EntitySystem
{
    // Ванильный код...
}
```

*Your file (`Content.Shared/_Samosbor/Example/Systems/SharedExampleSystem.Sam.cs`):*
```csharp
using Content.Shared.Example.Systems; // Ванильное пространство имён

// Подавляем предупреждение, так как файл физически находится в другой папке
// ReSharper disable once CheckNamespace
namespace Content.Shared.Example.Systems;

public abstract partial class SharedExampleSystem
{
    // Новая логика, доступная «как будто» внутри оригинального класса
    public void SamNewMethod() { ... }
}
```

## 🧬 Modifying prototypes (YAML)

Changing vanilla YAML files (`Resources/Prototypes/Entities/...`) is **BAD PRACTICE**: it guarantees a conflict on the next upstream change.

### 🌌 Ideal prototype change pattern

Instead of editing the original, create a **replacement heir**.

**Algorithm:**
1. Find the vanilla entity ID (for example, `AirlockHatchSyndicate`).
2. Create a **new** YAML file in `Resources/Prototypes/_Samosbor/...`.
3. Create a new entity:
   - `id`: `Sam...` (for example, `SamAirlockHatchSyndicateLocked`).
   - `parent`: the vanilla ID.
   - Apply the necessary changes.
4. **Migration magic:** register the replacement in `Resources/migration.yml`.

**Implementation example:**

*1. New prototype (`Resources/Prototypes/_Samosbor/Entities/Structures/Doors/Airlocks/access.yml`):*
```yaml
- type: entity
  parent: AirlockHatchSyndicate  # Наследуемся от оригинала
  id: SamAirlockHatchSyndicateLocked
  suffix: Syndicate, Locked
  categories: [ HideSpawnMenu ] # sam-edit - скрываем из спавна, если это техническая сущность
  components:
  - type: AccessReader
    access: [["SyndicateAgent"]]
```

*2. Migration file (`Resources/migration.yml`):*
```yaml
# sam-edit
AirlockHatchSyndicate: SamAirlockHatchSyndicateLocked
```

**Result:**
When loading the map, the engine replaces `AirlockHatchSyndicate` with `SamAirlockHatchSyndicateLocked`.
When the upstream adds components to `AirlockHatchSyndicate`, your prototype receives them through `parent`. File conflicts: **0**.

> [!WARNING]
> **Migration DOES NOT update links in other prototypes!**
> `migration.yml` replaces the entity only when spawning on the map and in saves.
> If the old ID is used in spawn pools, crafting recipes or fields of other components
> (for example, `SpawnOnDeath`), find and replace those uses manually.

### 🛠️ Minor changes in vanilla files

If migration is not possible (but try to use it first), use `sam-edit` comments directly in YAML, preferably on one line.

```yaml
- type: entity
  id: VanillaEntity
  components:
  - type: Item
    path: _Samosbor/Objects/123.rsi # sam-edit - замена спрайта
```

### 🚫 Anti-patterns

❌ **Direct code removal.**
Instead of deleting, comment out the code and leave the `sam-edit` / `sam-start` / `sam-end` marker.

```csharp
// ПЛОХО:
// public void DeletedMethod() { }

// ХОРОШО:
// sam-start - удалено, потому что мешает механике X
// public void DeletedMethod() { ... }
// sam-end
```

❌ **Rewriting entire files.**
If you copy the entire file into your folder and disable the original, you lose all future upstream updates. Do this only if the logic changes fundamentally and irreversibly.

❌ **Replacing an entity ID without inheritance.**
If you simply copy the YAML and change it, you will not receive upstream component updates. Always use `parent`.
