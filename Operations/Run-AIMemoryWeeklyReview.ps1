[CmdletBinding()]
param(
    [string]$InboxRoot,
    [string]$ReviewRoot
)

$collector = Join-Path $PSScriptRoot 'New-AIMemoryReviewBundle.ps1'
if (-not (Test-Path -LiteralPath $collector -PathType Leaf)) { throw "Collector missing: $collector" }
$arguments = @{}
if ($InboxRoot) { $arguments.InboxRoot = $InboxRoot }
if ($ReviewRoot) { $arguments.ReviewRoot = $ReviewRoot }
& $collector @arguments
if (Test-Path -LiteralPath Variable:LASTEXITCODE) { exit $LASTEXITCODE }
exit 0
