[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateSet('codex','claude','opencode','grok','kiro','cursor','antigravity','workbuddy','zcode')][string]$Tool,
    [Parameter(Mandatory)][string]$ProjectPath,
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$Summary,
    [Parameter(Mandatory)][ValidateScript({ Test-Path -LiteralPath $_ -PathType Leaf })][string]$BodyPath,
    [string[]]$Tags = @('candidate'),
    [string]$InboxRoot,
    [switch]$WhatIf
)

. (Join-Path $PSScriptRoot 'AIWorkbench.Common.ps1')

$root = Get-AIWorkbenchRoot -Override $InboxRoot -EnvironmentName 'AI_MEMORY_INBOX_ROOT' -ChildPath 'Memory\Inbox'
$root = Assert-AIWorkbenchDirectory -Path $root -Create
$toolInbox = Assert-AIWorkbenchDirectory -Path (Join-Path $root $Tool) -Create
$body = Get-Content -LiteralPath $BodyPath -Raw -Encoding UTF8
if ($body.Length -gt 65536) { throw 'Candidate body exceeds 64 KiB.' }
$secret = Find-AIWorkbenchSecretPattern -Text ($Summary + "`n" + $body)
if ($secret) { throw 'Candidate contains a credential pattern.' }
$now = [DateTime]::UtcNow
$id = [guid]::NewGuid().ToString('N')
$target = Join-Path $toolInbox ($now.ToString('yyyyMMddTHHmmssfffZ') + '-' + $id + '.md')
$safeTags = @($Tags | ForEach-Object { $_ -replace '[^\p{L}\p{N}._-]', '-' })
$content = @"
schema: ai-memory-candidate-v1
id: $id
created_utc: $($now.ToString('o'))
tool: $Tool
scope: shared_candidate
project_path: $ProjectPath
tags: [$($safeTags -join ', ')]
summary: $Summary

# Candidate

$body
"@
if ($WhatIf) {
    $bytes = [Text.UTF8Encoding]::new($false).GetBytes($content)
    $stream = [IO.MemoryStream]::new($bytes)
    try { $hash = (Get-FileHash -InputStream $stream -Algorithm SHA256).Hash } finally { $stream.Dispose() }
    [pscustomobject]@{ mode = 'WHAT_IF'; target = $target; id = $id; sha256 = $hash } | ConvertTo-Json
    exit 0
}
$written = Write-AIWorkbenchUtf8Atomic -Path $target -Content $content
[pscustomobject]@{ mode = 'WROTE'; path = $written; id = $id; sha256 = (Get-FileHash -LiteralPath $written -Algorithm SHA256).Hash } | ConvertTo-Json
