[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidatePattern('^[0-9a-fA-F]{40,64}$')][string]$Commit,
    [Parameter(Mandatory)][ValidatePattern('^[^/\\:*?"<>|\r\n]+\.md$')][string]$Path,
    [string]$MemoryRoot
)

. (Join-Path $PSScriptRoot 'AIWorkbench.Common.ps1')

$root = Get-AIWorkbenchRoot -Override $MemoryRoot -EnvironmentName 'AI_SHARED_MEMORY_ROOT' -ChildPath 'Memory\Shared'
Assert-AIWorkbenchDirectory -Path $root | Out-Null
$git = @(Get-Command git -CommandType Application -All -ErrorAction Stop)[0].Source
$head = (& $git -C $root rev-parse HEAD).Trim()
& $git -C $root merge-base --is-ancestor $Commit $head
if ($LASTEXITCODE) { throw 'Commit is not reachable from the current shared memory authority.' }
& $git -C $root cat-file -e "${Commit}:$Path"
if ($LASTEXITCODE) { throw 'Pinned memory path is not a tracked object.' }
& $git -C $root show "${Commit}:$Path"
if ($LASTEXITCODE) { throw 'Pinned memory read failed.' }
