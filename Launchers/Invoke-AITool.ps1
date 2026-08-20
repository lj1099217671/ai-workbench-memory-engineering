[CmdletBinding()]
param(
    [Parameter(Position = 0)][string]$Tool,
    [string]$ProjectPath,
    [switch]$Scratch,
    [string]$NewProject,
    [ValidateSet('Default','CLI','Desktop')][string]$Surface = 'Default',
    [string]$ManifestRoot = (Join-Path (Split-Path -Parent $PSScriptRoot) 'examples\manifests'),
    [switch]$ListTools,
    [switch]$WhatIf,
    [switch]$Apply,
    [Parameter(ValueFromRemainingArguments = $true)][string[]]$ToolArgs
)

. (Join-Path (Split-Path -Parent $PSScriptRoot) 'Operations\AIWorkbench.Common.ps1')

function Resolve-ToolRecord {
    param([Parameter(Mandatory)][object]$Manifest, [Parameter(Mandatory)][string]$Name)
    $needle = $Name.Trim().ToLowerInvariant()
    $resolvedTools = @($Manifest.tools | Where-Object {
        $_.id.ToLowerInvariant() -eq $needle -or
        $_.canonical_name.ToLowerInvariant() -eq $needle -or
        @($_.aliases | ForEach-Object { $_.ToLowerInvariant() }) -contains $needle
    })
    if ($resolvedTools.Count -ne 1) { throw "Tool must resolve to exactly one manifest record: $Name" }
    $resolvedTools[0]
}

function Resolve-ExistingProject {
    param([Parameter(Mandatory)][string]$Path)
    $full = [IO.Path]::GetFullPath($Path).TrimEnd('\')
    if (-not (Test-Path -LiteralPath $full -PathType Container)) { throw "Project directory does not exist: $full" }
    $item = Get-Item -LiteralPath $full -Force
    if (($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) { throw "Project directory is a reparse point: $full" }
    $item.FullName.TrimEnd('\')
}

function Assert-ProjectAllowed {
    param([Parameter(Mandatory)][string]$Path, [Parameter(Mandatory)][object]$Projects)
    foreach ($blocked in @($Projects.protected_roots)) {
        if (Test-AIWorkbenchPathInside -Path $Path -Parent $blocked) { throw "Protected project root is not available: $blocked" }
    }
    $roots = @($Projects.canonical_new_project_root, $Projects.canonical_workspace_root) + @($Projects.legacy_roots | ForEach-Object { $_.path })
    $containingRoots = @($roots | Where-Object { Test-AIWorkbenchPathInside -Path $Path -Parent $_ })
    if (-not $containingRoots.Count) { throw "Project path is outside registered roots: $Path" }
    foreach ($root in $containingRoots) {
        if ([IO.Path]::GetFullPath($root).TrimEnd('\').Equals($Path, [StringComparison]::OrdinalIgnoreCase)) {
            throw "Select a concrete project directory, not a registered container: $Path"
        }
    }
}

$manifestDirectory = Assert-AIWorkbenchDirectory -Path $ManifestRoot
$tools = Read-AIWorkbenchJson -Path (Join-Path $manifestDirectory 'tools.example.json')
$projects = Read-AIWorkbenchJson -Path (Join-Path $manifestDirectory 'projects.example.json')
if ($ListTools) {
    $tools.tools | Select-Object id, canonical_name, launch_enabled, verification_status, default_surface, workspace
    exit 0
}
if (-not $Tool) { throw 'Specify a tool or use -ListTools.' }
$record = Resolve-ToolRecord -Manifest $tools -Name $Tool

if ($Scratch) {
    $selectedPath = Resolve-ExistingProject -Path $record.workspace
}
elseif ($NewProject) {
    if ($NewProject -notmatch '^[\p{L}\p{N}][\p{L}\p{N}._-]{0,79}$') { throw 'NewProject must use 1-80 safe characters.' }
    $selectedPath = [IO.Path]::GetFullPath((Join-Path $projects.canonical_new_project_root $NewProject)).TrimEnd('\')
    if (-not $WhatIf -and -not $Apply) { throw 'New project creation requires -Apply; use -WhatIf for a plan.' }
    if ($Apply) {
        if (Test-Path -LiteralPath $selectedPath) { throw "New project target already exists: $selectedPath" }
        New-Item -ItemType Directory -Path $selectedPath -Force | Out-Null
        $selectedPath = Resolve-ExistingProject -Path $selectedPath
    }
}
elseif ($ProjectPath) {
    $selectedPath = Resolve-ExistingProject -Path $ProjectPath
    Assert-ProjectAllowed -Path $selectedPath -Projects $projects
}
else {
    throw 'Provide -ProjectPath, -Scratch, or -NewProject. Interactive selection is disabled in the public reference launcher.'
}

$effectiveSurface = if ($Surface -eq 'Default') { $record.default_surface.ToLowerInvariant() } else { $Surface.ToLowerInvariant() }
$plan = [pscustomobject]@{
    tool = $record.id; canonical_name = $record.canonical_name; surface = $effectiveSurface
    selected_project = $selectedPath; launch_enabled = [bool]$record.launch_enabled
    verification_status = $record.verification_status; mode = if ($WhatIf -or -not $Apply) { 'WHAT_IF' } else { 'EXECUTE' }
}
$plan | Format-List
if ($WhatIf -or -not $Apply) { exit 0 }
if (-not [bool]$record.launch_enabled -or $record.verification_status -ne 'VERIFIED') { throw "Launcher is not enabled and verified for $($record.canonical_name)." }

if ($effectiveSurface -eq 'cli') {
    if (-not $record.cli_entrypoint -or -not (Test-Path -LiteralPath $record.cli_entrypoint -PathType Leaf)) { throw "CLI entrypoint is unavailable: $($record.cli_entrypoint)" }
    if ($record.cli_cwd_argument) {
        & $record.cli_entrypoint $record.cli_cwd_argument $selectedPath @ToolArgs
        exit $LASTEXITCODE
    }
    Push-Location -LiteralPath $selectedPath
    try { & $record.cli_entrypoint @ToolArgs; exit $LASTEXITCODE } finally { Pop-Location }
}
if ($effectiveSurface -eq 'desktop') {
    if (-not $record.desktop_aumid) { throw "Desktop AUMID is not registered for $($record.canonical_name)." }
    Start-Process -FilePath 'explorer.exe' -ArgumentList "shell:AppsFolder\$($record.desktop_aumid)"
    Write-Output "Select this project folder in the desktop application: $selectedPath"
    exit 0
}
throw "Unsupported surface: $effectiveSurface"
