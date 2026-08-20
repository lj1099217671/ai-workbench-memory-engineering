[CmdletBinding()]
param(
    [string]$InboxRoot,
    [string]$ReviewRoot,
    [ValidateRange(1, 5000)][int]$MaxCandidates = 500
)

. (Join-Path $PSScriptRoot 'AIWorkbench.Common.ps1')

$inbox = Get-AIWorkbenchRoot -Override $InboxRoot -EnvironmentName 'AI_MEMORY_INBOX_ROOT' -ChildPath 'Memory\Inbox'
$reviews = Get-AIWorkbenchRoot -Override $ReviewRoot -EnvironmentName 'AI_MEMORY_REVIEW_ROOT' -ChildPath 'Memory\Runtime\reviews'
$inbox = Assert-AIWorkbenchDirectory -Path $inbox -Create
$reviews = Assert-AIWorkbenchDirectory -Path $reviews -Create
$allowedTools = @('codex','claude','opencode','grok','kiro','cursor','antigravity','workbuddy','zcode')
$files = @(Get-ChildItem -LiteralPath $inbox -Recurse -File -Filter '*.md' -Force | Sort-Object FullName | Select-Object -First $MaxCandidates)
$records = [Collections.Generic.List[object]]::new()
$ids = @{}
$failed = $false

foreach ($file in $files) {
    $errors = [Collections.Generic.List[string]]::new()
    $relative = Get-AIWorkbenchRelativePath -Path $file.FullName -Root $inbox
    if (($file.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) { $errors.Add('reparse file') }
    if ($file.Length -gt 65536) { $errors.Add('file over 64 KiB') }
    if ($file.Name -notmatch '^[0-9]{8}T[0-9]{9}Z-[0-9a-f]{32}\.md$') { $errors.Add('unsafe file name') }
    $text = Get-Content -LiteralPath $file.FullName -Raw -Encoding UTF8
    foreach ($key in @('schema','id','created_utc','tool','scope','project_path','tags','summary')) {
        if ($text -notmatch "(?m)^$([regex]::Escape($key)):\s*.+$") { $errors.Add("missing $key") }
    }
    if ($text -notmatch '(?m)^schema:\s*ai-memory-candidate-v1\s*$') { $errors.Add('wrong schema') }
    if ($text -notmatch '(?m)^scope:\s*shared_candidate\s*$') { $errors.Add('wrong scope') }
    $toolMatch = [regex]::Match($text, '(?m)^tool:\s*(\S+)\s*$')
    if (-not $toolMatch.Success -or $allowedTools -notcontains $toolMatch.Groups[1].Value) { $errors.Add('invalid tool') }
    $idMatch = [regex]::Match($text, '(?m)^id:\s*(\S+)\s*$')
    $id = if ($idMatch.Success) { $idMatch.Groups[1].Value } else { '' }
    if ($id -and $ids.ContainsKey($id)) { $errors.Add('duplicate id') } elseif ($id) { $ids[$id] = $file.FullName }
    $createdMatch = [regex]::Match($text, '(?m)^created_utc:\s*(.+?)\s*$')
    $createdTime = [datetime]::MinValue
    if (-not ($createdMatch.Success -and [datetime]::TryParse($createdMatch.Groups[1].Value, [ref]$createdTime))) { $errors.Add('invalid created_utc') }
    $secret = Find-AIWorkbenchSecretPattern -Text $text
    if ($secret) { $errors.Add('credential pattern') }
    if ($errors.Count) { $failed = $true }
    $records.Add([pscustomobject]@{
        path = $relative
        id = $id
        sha256 = (Get-FileHash -Algorithm SHA256 -LiteralPath $file.FullName).Hash
        status = if ($errors.Count) { 'REJECT' } else { 'REVIEW' }
        errors = @($errors)
    })
}

$created = [DateTime]::UtcNow
$bundle = [pscustomobject]@{
    schema = 'ai-memory-review-bundle-v1'
    status = if ($failed) { 'FAIL' } else { 'READY_FOR_HUMAN_REVIEW' }
    created_utc = $created.ToString('o')
    candidate_count = $records.Count
    candidates = @($records)
}
$final = Join-Path $reviews ($created.ToString('yyyyMMddTHHmmssfffZ') + '.json')
$written = Write-AIWorkbenchUtf8Atomic -Path $final -Content (($bundle | ConvertTo-Json -Depth 7) + "`n")
$bundle | Add-Member -NotePropertyName review_path -NotePropertyValue $written
$bundle | ConvertTo-Json -Depth 7
if ($failed) { exit 1 }
