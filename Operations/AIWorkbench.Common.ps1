Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Get-AIWorkbenchHome {
    param([string]$Override)

    if (-not [string]::IsNullOrWhiteSpace($Override)) {
        return [IO.Path]::GetFullPath($Override).TrimEnd('\')
    }

    $configured = [Environment]::GetEnvironmentVariable('AI_WORKBENCH_HOME', 'Process')
    if ([string]::IsNullOrWhiteSpace($configured)) {
        $configured = [Environment]::GetEnvironmentVariable('AI_WORKBENCH_HOME', 'User')
    }
    if ([string]::IsNullOrWhiteSpace($configured)) {
        $configured = Join-Path $env:LOCALAPPDATA 'AI-Workbench'
    }
    [IO.Path]::GetFullPath($configured).TrimEnd('\')
}

function Get-AIWorkbenchRoot {
    param(
        [string]$Override,
        [Parameter(Mandatory)][string]$EnvironmentName,
        [Parameter(Mandatory)][string]$ChildPath
    )

    if (-not [string]::IsNullOrWhiteSpace($Override)) {
        return [IO.Path]::GetFullPath($Override).TrimEnd('\')
    }

    $configured = [Environment]::GetEnvironmentVariable($EnvironmentName, 'Process')
    if ([string]::IsNullOrWhiteSpace($configured)) {
        $configured = [Environment]::GetEnvironmentVariable($EnvironmentName, 'User')
    }
    if ([string]::IsNullOrWhiteSpace($configured)) {
        $configured = Join-Path (Get-AIWorkbenchHome) $ChildPath
    }
    [IO.Path]::GetFullPath($configured).TrimEnd('\')
}

function Test-AIWorkbenchPathInside {
    param(
        [Parameter(Mandatory)][string]$Path,
        [Parameter(Mandatory)][string]$Parent
    )

    $child = [IO.Path]::GetFullPath($Path).TrimEnd('\')
    $root = [IO.Path]::GetFullPath($Parent).TrimEnd('\')
    $child.Equals($root, [StringComparison]::OrdinalIgnoreCase) -or
        $child.StartsWith($root + '\', [StringComparison]::OrdinalIgnoreCase)
}

function Assert-AIWorkbenchDirectory {
    param(
        [Parameter(Mandatory)][string]$Path,
        [switch]$Create
    )

    $full = [IO.Path]::GetFullPath($Path).TrimEnd('\')
    if (-not (Test-Path -LiteralPath $full -PathType Container)) {
        if (-not $Create) { throw "Directory is missing: $full" }
        New-Item -ItemType Directory -Path $full -Force | Out-Null
    }
    $item = Get-Item -LiteralPath $full -Force
    if (($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) {
        throw "Reparse-point directory is not accepted: $full"
    }
    $item.FullName.TrimEnd('\')
}

function Read-AIWorkbenchJson {
    param([Parameter(Mandatory)][string]$Path)

    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        throw "JSON file is missing: $Path"
    }
    Get-Content -LiteralPath $Path -Raw -Encoding UTF8 | ConvertFrom-Json
}

function Write-AIWorkbenchUtf8Atomic {
    param(
        [Parameter(Mandatory)][string]$Path,
        [Parameter(Mandatory)][string]$Content
    )

    $full = [IO.Path]::GetFullPath($Path)
    $parent = Split-Path -Parent $full
    if (-not (Test-Path -LiteralPath $parent -PathType Container)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }
    $tmp = $full + '.tmp-' + [guid]::NewGuid().ToString('N')
    $bytes = [Text.UTF8Encoding]::new($false).GetBytes($Content)
    $stream = [IO.FileStream]::new($tmp, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write, [IO.FileShare]::None, 4096, [IO.FileOptions]::WriteThrough)
    try {
        $stream.Write($bytes, 0, $bytes.Length)
        $stream.Flush($true)
    }
    finally {
        $stream.Dispose()
    }
    if (Test-Path -LiteralPath $full) {
        Remove-Item -LiteralPath $tmp -Force
        throw "Refusing to overwrite existing file: $full"
    }
    [IO.File]::Move($tmp, $full)
    $full
}

function Find-AIWorkbenchSecretPattern {
    param([Parameter(Mandatory)][string]$Text)

    $patterns = @(
        '(?i)\b(?:ghp|gho|ghu|ghs|ghr|github_pat)_[A-Za-z0-9_]{20,}\b',
        '(?i)\b(?:sk|xai)-[A-Za-z0-9_-]{20,}\b',
        '(?i)\b(?:AKIA|ASIA)[0-9A-Z]{16}\b',
        '(?i)\b(?:api[_-]?key|access[_-]?token|refresh[_-]?token|password|passwd|secret|private[_-]?key|authorization|bearer)\s*[:=]\s*[^\s,;]+',
        '(?i)-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----'
    )
    foreach ($pattern in $patterns) {
        if ($Text -match $pattern) { return $pattern }
    }
    $null
}

function Get-AIWorkbenchRelativePath {
    param(
        [Parameter(Mandatory)][string]$Path,
        [Parameter(Mandatory)][string]$Root
    )
    $fullPath = [IO.Path]::GetFullPath($Path)
    $fullRoot = [IO.Path]::GetFullPath($Root).TrimEnd('\') + '\'
    if (-not $fullPath.StartsWith($fullRoot, [StringComparison]::OrdinalIgnoreCase)) {
        throw "Path is outside root: $Path"
    }
    $fullPath.Substring($fullRoot.Length)
}
