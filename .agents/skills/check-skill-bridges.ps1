param(
    [string]$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
)

$ErrorActionPreference = "Stop"

$sourceRoot = Join-Path $RepoRoot ".agents/skills"
$bridgeRoot = Join-Path $RepoRoot ".agent/skills"

function Get-SkillData {
    param([string]$SkillMdPath)

    $raw = Get-Content $SkillMdPath -Raw
    $fmMatch = [regex]::Match($raw, "(?ms)^---\r?\n(.*?)\r?\n---")
    if (-not $fmMatch.Success) {
        throw "No YAML frontmatter in $SkillMdPath"
    }

    $frontmatter = $fmMatch.Groups[1].Value
    $body = $raw.Substring($fmMatch.Index + $fmMatch.Length).Trim()
    $name = [regex]::Match($frontmatter, "(?m)^name:\s*(.+)$").Groups[1].Value.Trim()
    $description = [regex]::Match($frontmatter, "(?m)^description:\s*(.+)$").Groups[1].Value.Trim()
    $sourceSkill = [regex]::Match(
        $frontmatter,
        "(?m)^\s*source_skill:\s*`"?([^`"\r\n]+)`"?\s*$"
    ).Groups[1].Value.Trim()

    return @{
        body = $body
        name = $name
        description = $description
        source_skill = $sourceSkill
    }
}

if (-not (Test-Path $sourceRoot)) {
    throw "Source skills path not found: $sourceRoot"
}
if (-not (Test-Path $bridgeRoot)) {
    throw "Bridge skills path not found: $bridgeRoot"
}

$errors = New-Object System.Collections.Generic.List[string]

$sourceSkills = Get-ChildItem $sourceRoot -Directory |
    Where-Object { Test-Path (Join-Path $_.FullName "SKILL.md") } |
    Sort-Object Name
$bridgeSkills = Get-ChildItem $bridgeRoot -Directory |
    Where-Object { Test-Path (Join-Path $_.FullName "SKILL.md") } |
    Sort-Object Name

$sourceNames = @($sourceSkills.Name)
$bridgeNames = @($bridgeSkills.Name)

foreach ($source in $sourceSkills) {
    $name = $source.Name
    $bridgeSkillMd = Join-Path $bridgeRoot "$name/SKILL.md"

    if (-not (Test-Path $bridgeSkillMd)) {
        $errors.Add("Missing bridge SKILL.md for '$name'.")
        continue
    }

    $sourceData = Get-SkillData -SkillMdPath (Join-Path $source.FullName "SKILL.md")
    $bridgeData = Get-SkillData -SkillMdPath $bridgeSkillMd
    $expectedSourceSkill = "../../../.agents/skills/$name/SKILL.md"

    if ($bridgeData.name -ne $name) {
        $errors.Add("Bridge name mismatch for '$name': '$($bridgeData.name)'")
    }
    if ($bridgeData.description -ne $sourceData.description) {
        $errors.Add("Bridge description mismatch for '$name'.")
    }
    if ($bridgeData.source_skill -ne $expectedSourceSkill) {
        $errors.Add("Bridge source_skill mismatch for '$name': '$($bridgeData.source_skill)'")
    }
    if ($bridgeData.body -notmatch [regex]::Escape($expectedSourceSkill)) {
        $errors.Add("Bridge reference mismatch for '$name'.")
    }
}

foreach ($bridgeName in $bridgeNames) {
    if ($sourceNames -notcontains $bridgeName) {
        $errors.Add("Bridge skill exists without source skill: '$bridgeName'.")
    }
}

if ($errors.Count -gt 0) {
    Write-Host "Skill bridge check failed with $($errors.Count) issue(s):" -ForegroundColor Red
    foreach ($errorItem in $errors) {
        Write-Host "- $errorItem"
    }
    exit 1
}

Write-Host "Skill bridge check passed:"
Write-Host "- source skills: $($sourceSkills.Count)"
Write-Host "- bridges: $($bridgeSkills.Count)"
exit 0
