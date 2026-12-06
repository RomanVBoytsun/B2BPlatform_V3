#requires -Version 5.1
# Offline negative tests for Gate receipt validation; does not use SSH or Docker.
[CmdletBinding()]
param()
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$Runner = Join-Path $PSScriptRoot 'Invoke-PrototypeStage.ps1'
$Dir = Join-Path ([System.IO.Path]::GetTempPath()) ('b2b-gate-test-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $Dir -Force | Out-Null
$GateFile = Join-Path $Dir 'gate-approvals.json'
$Target = 'prototype-admin@test.example.internal'
$DeploymentId = 'test-deployment-001'
$ConfigurationRevision = 'commit-aaaaaaaaaaaaaaaa'
$now = [DateTimeOffset]::UtcNow
$base = @{
    records = @(@{
        gate_id = 'G-P0'; target = $Target; deployment_id = $DeploymentId
        configuration_revision = $ConfigurationRevision; status = 'PASS'
        decision = 'ALLOW'; reviewer = 'test-reviewer'; evidence_ref = 'offline-fixture'
        reviewed_at_utc = $now.AddMinutes(-5).ToString('o')
        valid_until_utc = $now.AddMinutes(30).ToString('o')
    })
}
function Write-Fixture($value) {
    ConvertTo-Json -InputObject $value -Depth 12 | Set-Content -LiteralPath $GateFile -Encoding UTF8
}
function Invoke-Check($testName, $expectAllow, $revision = $ConfigurationRevision) {
    $passed = $false
    try {
        & $Runner -Target $Target -Stage Host -GateApprovalFile $GateFile -DeploymentId $DeploymentId -ConfigurationRevision $revision -ValidateGateOnly | Out-Null
        $passed = $true
    } catch {
        $passed = $false
    }
    if ($passed -ne $expectAllow) { throw "FAIL: $testName (expected allow=$expectAllow, actual=$passed)" }
    Write-Host "PASS: $testName"
}
try {
    Write-Fixture $base
    Invoke-Check 'valid current PASS' $true
    Invoke-Check 'wrong configuration revision' $false 'commit-bbbbbbbbbbbbbbbb'
    $fixture = ConvertFrom-Json (Get-Content $GateFile -Raw)
    $fixture.records[0].valid_until_utc = $now.AddMinutes(-1).ToString('o')
    Write-Fixture $fixture
    Invoke-Check 'expired PASS rejected' $false
    Write-Fixture $base
    $fixture = ConvertFrom-Json (Get-Content $GateFile -Raw)
    $fixture.records[0].reviewed_at_utc = $now.AddMinutes(10).ToString('o')
    Write-Fixture $fixture
    Invoke-Check 'future-dated review rejected' $false
    Write-Fixture $base
    $fixture = ConvertFrom-Json (Get-Content $GateFile -Raw)
    $fixture.records[0].target = 'different-host'
    Write-Fixture $fixture
    Invoke-Check 'wrong target rejected' $false
    Write-Fixture $base
    $fixture = ConvertFrom-Json (Get-Content $GateFile -Raw)
    $fixture.records[0].status = 'BLOCKED'
    Write-Fixture $fixture
    Invoke-Check 'non-PASS rejected' $false
    Set-Content -LiteralPath $GateFile -Value '{invalid JSON' -Encoding UTF8
    Invoke-Check 'malformed JSON rejected' $false
    Remove-Item -LiteralPath $GateFile
    Invoke-Check 'missing file rejected' $false
    Write-Host 'Offline Gate tests completed successfully. Runtime/VM acceptance remains NOT RUN.'
} finally {
    Remove-Item -LiteralPath $Dir -Recurse -Force -ErrorAction SilentlyContinue
}
