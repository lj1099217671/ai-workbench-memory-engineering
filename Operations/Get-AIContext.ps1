[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$Query,
    [string]$MemoryRoot,
    [ValidatePattern('^[0-9a-fA-F]{40,64}$')][string]$Commit,
    [ValidateRange(1, 100)][int]$MaxResults = 20
)

. (Join-Path $PSScriptRoot 'AIWorkbench.Common.ps1')

$root = Get-AIWorkbenchRoot -Override $MemoryRoot -EnvironmentName 'AI_SHARED_MEMORY_ROOT' -ChildPath 'Memory\Shared'
Assert-AIWorkbenchDirectory -Path $root | Out-Null
if (-not (Test-Path -LiteralPath (Join-Path $root '.git') -PathType Container)) {
    throw "Shared memory root is not a Git repository: $root"
}
$git = @(Get-Command git -CommandType Application -All -ErrorAction Stop)[0].Source
$head = (& $git -C $root rev-parse HEAD).Trim()
$pin = if ([string]::IsNullOrWhiteSpace($Commit)) { $head } else { $Commit }
& $git -C $root merge-base --is-ancestor $pin $head
if ($LASTEXITCODE) { throw "Commit is not reachable from the current shared-memory HEAD: $pin" }
$grepMatches = @(& $git -C $root grep --no-color -n -i -- $Query $pin -- '*.md' 2>$null | Select-Object -First $MaxResults)
[pscustomobject]@{
    schema = 'ai-context-result-v1'
    query = $Query
    repository = $root
    shared_commit = $pin
    match_count = $grepMatches.Count
    matches = $grepMatches
} | ConvertTo-Json -Depth 5
