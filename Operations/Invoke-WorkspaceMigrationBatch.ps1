[CmdletBinding()]
param(
    [string]$PlanPath = (Join-Path (Split-Path -Parent $PSScriptRoot) 'examples\manifests\migration-plan.example.json'),
    [string]$SandboxRoot,
    [string]$ReceiptRoot,
    [switch]$Apply,
    [switch]$AcknowledgeRisk
)

. (Join-Path $PSScriptRoot 'AIWorkbench.Common.ps1')

if (-not (Test-Path -LiteralPath $PlanPath -PathType Leaf)) { throw "Migration plan is missing: $PlanPath" }
$plan = Read-AIWorkbenchJson -Path $PlanPath
$sandbox = Get-AIWorkbenchRoot -Override $SandboxRoot -EnvironmentName 'AI_MIGRATION_SANDBOX_ROOT' -ChildPath 'MigrationSandbox'
$receipts = Get-AIWorkbenchRoot -Override $ReceiptRoot -EnvironmentName 'AI_MIGRATION_RECEIPT_ROOT' -ChildPath 'Memory\Runtime\receipts'
$sandbox = Assert-AIWorkbenchDirectory -Path $sandbox
$receipts = Assert-AIWorkbenchDirectory -Path $receipts -Create
if ($plan.status -eq 'EXAMPLE_ONLY') { throw 'The checked-in migration plan is a fixture. Supply a private plan before running.' }
if ($Apply -and -not $AcknowledgeRisk) { throw 'Apply requires -AcknowledgeRisk. Public examples default to dry-run.' }

function Get-MigrationSnapshot {
    param([Parameter(Mandatory)][string]$Path)
    $item = Get-Item -LiteralPath $Path -Force
    if ($item.PSIsContainer) {
        $files = @(Get-ChildItem -LiteralPath $Path -Recurse -File -Force -ErrorAction Stop)
        $total = [int64]0
        foreach ($file in $files) { $total += [int64]$file.Length }
        return [pscustomobject]@{ kind = 'directory'; file_count = $files.Count; total_bytes = $total }
    }
    [pscustomobject]@{ kind = 'file'; length = [int64]$item.Length; sha256 = (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash }
}

function Test-SnapshotEqual {
    param($Before, $After)
    if ($Before.kind -ne $After.kind) { return $false }
    if ($Before.kind -eq 'file') {
        return $Before.length -eq $After.length -and $Before.sha256 -eq $After.sha256
    }
    $Before.file_count -eq $After.file_count -and $Before.total_bytes -eq $After.total_bytes
}

$prepared = [Collections.Generic.List[object]]::new()
foreach ($move in @($plan.moves)) {
    $from = [IO.Path]::GetFullPath([string]$move.from)
    $to = [IO.Path]::GetFullPath([string]$move.to)
    if ($move.from -match '<[^>]+>' -or $move.to -match '<[^>]+>') { throw 'Migration plan contains an unresolved placeholder.' }
    if (-not (Test-AIWorkbenchPathInside -Path $from -Parent $sandbox)) { throw "Source is outside sandbox: $from" }
    if (-not (Test-AIWorkbenchPathInside -Path $to -Parent $sandbox)) { throw "Target is outside sandbox: $to" }
    if ($from.Equals($to, [StringComparison]::OrdinalIgnoreCase)) { throw "Source and target are identical: $from" }
    if (-not (Test-Path -LiteralPath $from)) { throw "Source is missing: $from" }
    if (Test-Path -LiteralPath $to) { throw "Target already exists: $to" }
    $parent = Split-Path -Parent $to
    if (-not (Test-Path -LiteralPath $parent -PathType Container)) { throw "Target parent is missing: $parent" }
    $item = Get-Item -LiteralPath $from -Force
    if (($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) { throw "Reparse-point source is not accepted: $from" }
    $prepared.Add([pscustomobject]@{ id = $move.id; from = $from; to = $to; snapshot_before = Get-MigrationSnapshot -Path $from })
}

if (-not $Apply) {
    [pscustomobject]@{
        schema = 'ai-operation-receipt-v1'
        status = 'DRY_RUN'
        operation = 'workspace-migration'
        plan = [IO.Path]::GetFullPath($PlanPath)
        sandbox = $sandbox
        moves = @($prepared | ForEach-Object { [pscustomobject]@{ id = $_.id; from = $_.from; to = $_.to; snapshot_before = $_.snapshot_before } })
        note = 'No change made. Supply -Apply -AcknowledgeRisk only after reviewing the private plan.'
    } | ConvertTo-Json -Depth 8
    exit 0
}

$moved = [Collections.Generic.List[object]]::new()
$verifiedMoves = [Collections.Generic.List[object]]::new()
$errorMessage = $null
try {
    foreach ($entry in $prepared) {
        Move-Item -LiteralPath $entry.from -Destination $entry.to
        $moved.Add($entry)
        $after = Get-MigrationSnapshot -Path $entry.to
        if (-not (Test-SnapshotEqual -Before $entry.snapshot_before -After $after)) { throw "Post-move verification failed: $($entry.to)" }
        $verifiedMoves.Add([pscustomobject]@{ id = $entry.id; from = $entry.from; to = $entry.to; snapshot_before = $entry.snapshot_before; snapshot_after = $after })
    }
}
catch {
    $errorMessage = $_.Exception.Message
    for ($index = $moved.Count - 1; $index -ge 0; $index--) {
        $entry = $moved[$index]
        if ((Test-Path -LiteralPath $entry.to) -and -not (Test-Path -LiteralPath $entry.from)) {
            Move-Item -LiteralPath $entry.to -Destination $entry.from
        }
    }
}

$stamp = [DateTime]::UtcNow.ToString('yyyyMMddTHHmmssfffZ')
$receiptPath = Join-Path $receipts ($stamp + '-workspace-migration.json')
if ($errorMessage) {
    $receipt = [pscustomobject]@{
        schema = 'ai-operation-receipt-v1'; status = 'ROLLED_BACK'; operation = 'workspace-migration'
        executed_utc = [DateTime]::UtcNow.ToString('o'); error = $errorMessage; moves = @(); rollback = 'completed for moves already applied'
    }
    Write-AIWorkbenchUtf8Atomic -Path $receiptPath -Content (($receipt | ConvertTo-Json -Depth 8) + "`n") | Out-Null
    $receipt | ConvertTo-Json -Depth 8
    exit 1
}

$receipt = [pscustomobject]@{
    schema = 'ai-operation-receipt-v1'; status = 'COMPLETE'; operation = 'workspace-migration'
    executed_utc = [DateTime]::UtcNow.ToString('o'); plan_sha256 = (Get-FileHash -LiteralPath $PlanPath -Algorithm SHA256).Hash
    moves = @($verifiedMoves); rollback = 'Move each entry from to -> from after confirming the exact receipt and target scope'
}
Write-AIWorkbenchUtf8Atomic -Path $receiptPath -Content (($receipt | ConvertTo-Json -Depth 10) + "`n") | Out-Null
$receipt | Add-Member -NotePropertyName receipt_path -NotePropertyValue $receiptPath
$receipt | ConvertTo-Json -Depth 10
