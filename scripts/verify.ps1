# 一键验证：clean -> build -> test -> demo -> verify -> sql
# 用法：powershell -ExecutionPolicy Bypass -File scripts/verify.ps1
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root
$exe = "target/release/bin/main.exe"

function Fail($msg) { Write-Host "[FAIL] $msg"; exit 1 }

try { $null = Get-Command cjpm -ErrorAction Stop } catch { Fail "cjpm not found in PATH" }
try { $null = Get-Command cjc  -ErrorAction Stop } catch { Fail "cjc not found in PATH" }

Write-Host "[1/6] clean (best-effort; Windows may briefly lock test-runner temp files)"
cjpm clean 2>&1 | Out-Null
if ($LASTEXITCODE -ne 0) { Write-Host "       WARN: cjpm clean skipped (locked target/). Rebuild still validates the project." }
else { Write-Host "       clean ok" }

Write-Host "[2/6] build"
cjpm build
if ($LASTEXITCODE -ne 0) { Fail "cjpm build" }

Write-Host "[3/6] test"
cjpm test
if ($LASTEXITCODE -ne 0) { Fail "cjpm test" }

Write-Host "[4/6] demo"
if (-not (Test-Path $exe)) { Fail "executable not found: $exe" }
& $exe
if ($LASTEXITCODE -ne 0) { Fail "demo" }

Write-Host "[5/6] verify (determinism + legality)"
& $exe verify
if ($LASTEXITCODE -ne 0) { Fail "verify" }

Write-Host "[6/6] sql integration"
& $exe sql
if ($LASTEXITCODE -ne 0) { Fail "sql" }

Write-Host "ALL CHECKS PASSED"
