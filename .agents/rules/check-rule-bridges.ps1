param(
    [string]$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
)

$ErrorActionPreference = "Stop"

$sourceRoot = Join-Path $RepoRoot ".agents/rules"
$bridgeRoot = Join-Path $RepoRoot ".agent/rules"

function Get-RuleData {
    param([string]$RulePath)

    $raw = Get-Content $RulePath -Raw
    $fmMatch = [regex]::Match($raw, "(?ms)^---\r?\n(.*?)\r?\n---")
    if (-not $fmMatch.Success) {
        throw "No YAML frontmatter in $RulePath"
    }

    $frontmatter = $fmMatch.Groups[1].Value
    $body = $raw.Substring($fmMatch.Index + $fmMatch.Length).Trim()
    $trigger = [regex]::Match($frontmatter, "(?m)^trigger:\s*(.+)$").Groups[1].Value.Trim()
    $sourceRule = [regex]::Match(
        $frontmatter,
        "(?m)^\s*source_rule:\s*`"?([^`"\r\n]+)`"?\s*$"
    ).Groups[1].Value.Trim()

    return @{
        body = $body
        trigger = $trigger
        source_rule = $sourceRule
    }
}

if (-not (Test-Path $sourceRoot)) {
    throw "Source rules path not found: $sourceRoot"
}
if (-not (Test-Path $bridgeRoot)) {
    throw "Bridge rules path not found: $bridgeRoot"
}

$errors = New-Object System.Collections.Generic.List[string]

$sourceRules = Get-ChildItem $sourceRoot -File -Filter "*.md" |
    Where-Object { $_.Name -ne "AUTHORING_POLICY.md" } |
    Sort-Object Name
$bridgeRules = Get-ChildItem $bridgeRoot -File -Filter "*.md" |
    Sort-Object Name

$sourceNames = @($sourceRules.Name)
$bridgeNames = @($bridgeRules.Name)

foreach ($source in $sourceRules) {
    $name = $source.Name
    $bridgeRuleMd = Join-Path $bridgeRoot $name

    if (-not (Test-Path $bridgeRuleMd)) {
        $errors.Add("Missing bridge rule for '$name'.")
        continue
    }

    $sourceData = Get-RuleData -RulePath $source.FullName
    $bridgeData = Get-RuleData -RulePath $bridgeRuleMd
    $expectedSourceRule = "../../../.agents/rules/$name"

    if ($bridgeData.trigger -ne $sourceData.trigger) {
        $errors.Add("Bridge trigger mismatch for '$name'.")
    }
    if ($bridgeData.source_rule -ne $expectedSourceRule) {
        $errors.Add("Bridge source_rule mismatch for '$name': '$($bridgeData.source_rule)'")
    }
    if ($bridgeData.body -notmatch [regex]::Escape($expectedSourceRule)) {
        $errors.Add("Bridge reference mismatch for '$name'.")
    }
}

foreach ($bridgeName in $bridgeNames) {
    if ($sourceNames -notcontains $bridgeName) {
        $errors.Add("Bridge rule exists without source rule: '$bridgeName'.")
    }
}

if ($errors.Count -gt 0) {
    Write-Host "Rule bridge check failed with $($errors.Count) issue(s):" -ForegroundColor Red
    foreach ($errorItem in $errors) {
        Write-Host "- $errorItem"
    }
    exit 1
}

Write-Host "Rule bridge check passed:"
Write-Host "- source rules: $($sourceRules.Count)"
Write-Host "- bridges: $($bridgeRules.Count)"
exit 0
