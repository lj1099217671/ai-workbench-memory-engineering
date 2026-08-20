[CmdletBinding()]
param(
    [string]$RepositoryRoot = (Split-Path -Parent $PSScriptRoot),
    [string]$MemoryRoot,
    [string]$InboxRoot,
    [string]$ReviewRoot
)

. (Join-Path $PSScriptRoot 'AIWorkbench.Common.ps1')

$results = [Collections.Generic.List[object]]::new()
function Add-HealthCheck {
    param([string]$Name, [bool]$Passed, [string]$Evidence)
    $results.Add([pscustomobject]@{ name = $Name; passed = $Passed; evidence = $Evidence })
}

$repo = Assert-AIWorkbenchDirectory -Path $RepositoryRoot
$required = @(
    'README.md', 'AGENTS.md', 'LICENSE', 'CONTRIBUTING.md', 'SECURITY.md',
    'Memory\POLICY.md', 'Operations\Test-AIWorkbenchV3.ps1'
)
foreach ($relative in $required) {
    $path = Join-Path $repo $relative
    Add-HealthCheck -Name ('required_' + ($relative -replace '[\\/]', '_')) -Passed (Test-Path -LiteralPath $path -PathType Leaf) -Evidence $relative
}

foreach ($rootSpec in @(
    @{ Name = 'memory'; Value = $MemoryRoot },
    @{ Name = 'inbox'; Value = $InboxRoot },
    @{ Name = 'reviews'; Value = $ReviewRoot }
)) {
    if ([string]::IsNullOrWhiteSpace([string]$rootSpec.Value)) {
        Add-HealthCheck -Name ($rootSpec.Name + '_root_not_requested') -Passed $true -Evidence 'not requested'
        continue
    }
    $item = Get-Item -LiteralPath $rootSpec.Value -Force -ErrorAction SilentlyContinue
    $isReparse = $false
    if ($item) { $isReparse = (($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) }
    Add-HealthCheck -Name ($rootSpec.Name + '_root_exists_and_is_not_reparse') -Passed ([bool]$item -and $item.PSIsContainer -and -not $isReparse) -Evidence ([string]$rootSpec.Value)
}

$failed = @($results | Where-Object { -not $_.passed })
[pscustomobject]@{
    schema = 'ai-workbench-health-v1'
    status = if ($failed.Count) { 'FAIL' } else { 'PASS' }
    passed = @($results | Where-Object passed).Count
    failed = $failed.Count
    checks = @($results)
} | ConvertTo-Json -Depth 6
if ($failed.Count) { exit 1 }
