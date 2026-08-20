[CmdletBinding()]
param(
    [string]$RepositoryRoot = (Split-Path -Parent $PSScriptRoot)
)

. (Join-Path $PSScriptRoot 'AIWorkbench.Common.ps1')

$repo = Assert-AIWorkbenchDirectory -Path $RepositoryRoot
$results = [Collections.Generic.List[object]]::new()
function Add-Check {
    param([string]$Name, [bool]$Passed, [string]$Evidence)
    $results.Add([pscustomobject]@{ name = $Name; passed = $Passed; evidence = $Evidence })
}

$required = @(
    'README.md', 'AGENTS.md', 'LICENSE', 'CONTRIBUTING.md', 'SECURITY.md',
    'SUPPORT.md', 'GOVERNANCE.md', 'CODE_OF_CONDUCT.md', 'CHANGELOG.md',
    '.gitignore', '.gitattributes', '.editorconfig', 'PSScriptAnalyzerSettings.psd1',
    '.github\CODEOWNERS', '.github\dependabot.yml', '.github\workflows\validate.yml',
    'Memory\README.md', 'Memory\POLICY.md', 'Operations\AIWorkbench.Common.ps1',
    'Operations\Get-AIContext.ps1', 'Operations\Submit-AIMemoryCandidate.ps1',
    'Operations\New-AIMemoryReviewBundle.ps1', 'Operations\Run-AIMemoryWeeklyReview.ps1',
    'Operations\Run-AIWorkbenchHealthCheck.ps1', 'Operations\Test-AIWorkbenchV3.ps1',
    'Operations\Invoke-WorkspaceMigrationBatch.ps1', 'Operations\Read-AISharedMemoryFile.ps1',
    'Launchers\Invoke-AITool.ps1', 'examples\manifests\tools.example.json',
    'examples\manifests\projects.example.json', 'examples\manifests\receipt.example.json'
)
foreach ($relative in $required) {
    $path = Join-Path $repo $relative
    Add-Check -Name ('required_' + ($relative -replace '[\\/]', '_')) -Passed (Test-Path -LiteralPath $path -PathType Leaf) -Evidence $relative
}

$jsonFiles = @(Get-ChildItem -LiteralPath $repo -File -Recurse -Filter '*.json' -Force)
foreach ($file in $jsonFiles) {
    $valid = $true
    try { Get-Content -LiteralPath $file.FullName -Raw -Encoding UTF8 | ConvertFrom-Json | Out-Null } catch { $valid = $false }
    Add-Check -Name ('json_' + (Get-AIWorkbenchRelativePath -Path $file.FullName -Root $repo)) -Passed $valid -Evidence $file.Name
}

$scriptFiles = @(Get-ChildItem -LiteralPath $repo -File -Recurse -Include '*.ps1','*.psd1' -Force)
foreach ($file in $scriptFiles) {
    $parseErrors = $null
    $tokens = $null
    [System.Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$tokens, [ref]$parseErrors) | Out-Null
    $parseEvidence = if (@($parseErrors).Count) { 'parse errors' } else { 'parsed' }
    Add-Check -Name ('powershell_' + (Get-AIWorkbenchRelativePath -Path $file.FullName -Root $repo)) -Passed (@($parseErrors).Count -eq 0) -Evidence $parseEvidence
}

# Publication scan: detect concrete local-machine paths without flagging the
# placeholder paths documented with <workbench-root>.
$privatePathPattern = '(?i)[A-Z]:(?:\\Users\\|\\WpSystem\\|\\AI\\|\\AI-CLI\\|\\Codex\\|\\ZCodeProject\\|\\ClaudeWorkspace\\|\\Cursor_work\\|\\Antigravity_work\\|\\workbuddy_workspace\\)'
$credentialPattern = '(?i)(?:ghp|gho|ghu|ghs|ghr|github_pat)_[A-Za-z0-9_]{20,}|(?:AKIA|ASIA)[0-9A-Z]{16}|(?:sk|xai)-[A-Za-z0-9_-]{20,}'
$blockedExtensionPattern = '(?i)\.(?:env|key|pem|pfx|sqlite|sqlite-shm|sqlite-wal|dmp|xlsx|xls|csv)$'
$textFiles = @(Get-ChildItem -LiteralPath $repo -File -Recurse -Force | Where-Object { $_.FullName -notmatch '\\.git\\' })
$pathHits = [Collections.Generic.List[string]]::new()
$credentialHits = [Collections.Generic.List[string]]::new()
$blockedFiles = [Collections.Generic.List[string]]::new()
foreach ($file in $textFiles) {
    $relative = Get-AIWorkbenchRelativePath -Path $file.FullName -Root $repo
    if ($relative -match $blockedExtensionPattern) { $blockedFiles.Add($relative); continue }
    try { $text = Get-Content -LiteralPath $file.FullName -Raw -Encoding UTF8 } catch { continue }
    if ($text -match $privatePathPattern) { $pathHits.Add($relative) }
    if ($text -match $credentialPattern) { $credentialHits.Add($relative) }
}
Add-Check -Name 'publication_no_concrete_private_windows_paths' -Passed ($pathHits.Count -eq 0) -Evidence ($pathHits -join ', ')
Add-Check -Name 'publication_no_obvious_credentials' -Passed ($credentialHits.Count -eq 0) -Evidence ($credentialHits -join ', ')
Add-Check -Name 'publication_no_blocked_file_extensions' -Passed ($blockedFiles.Count -eq 0) -Evidence ($blockedFiles -join ', ')

$failed = @($results | Where-Object { -not $_.passed })
[pscustomobject]@{
    schema = 'ai-workbench-public-validator-v1'
    status = if ($failed.Count) { 'FAIL' } else { 'PASS' }
    passed = @($results | Where-Object passed).Count
    failed = $failed.Count
    checks = @($results)
} | ConvertTo-Json -Depth 6
if ($failed.Count) { exit 1 }
