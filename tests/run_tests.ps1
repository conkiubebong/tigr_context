# Runs every tigr_context check on a Windows x64 host.
#   powershell -NoProfile -ExecutionPolicy Bypass -File tests\run_tests.ps1 [-Daomai PATH] [-NoArm]
# 1. daomai run: test_context
# 2. windows-x64 native build of the same, run
# 3. leak gate: live blocks must not grow with N (--mem-stats, P02 method)
# 4. ARM build gate (build only, nothing runs: no device): android-arm64 / android-armv7
param(
    [string]$Daomai = $(if ($env:DAOMAI) { $env:DAOMAI } else { 'daomai' }),
    [string]$WireRoot = 'E:\github\tigr_wire',
    [string]$ShaRoot = 'E:\github\tigr_sha256',
    [switch]$NoArm
)
$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root
$bin = Join-Path $root 'work\bin'
New-Item -ItemType Directory -Force $bin | Out-Null
$fail = 0
$p = @('--path', $root, '--path', (Join-Path $root 'tests'), '--path', $WireRoot, '--path', $ShaRoot)

Write-Host '== test_context (daomai run)'
& $Daomai run @p tests/test_context.tg | Select-String -Pattern 'passed|FAIL'
if ($LASTEXITCODE -ne 0) { Write-Host 'FAILED test_context (run)'; $fail++ }

Write-Host '== test_context (windows-x64 native)'
& $Daomai build @p tests/test_context.tg -o "$bin\test_context.exe" --target windows-x64
if ($LASTEXITCODE -ne 0) { Write-Host 'FAILED test_context (build)'; $fail++ }
else {
    & "$bin\test_context.exe" | Select-String -Pattern 'passed|FAIL'
    if ($LASTEXITCODE -ne 0) { Write-Host 'FAILED test_context (native)'; $fail++ }
}

Write-Host '== leak_context (live blocks must not grow with N)'
& $Daomai build @p tests/leak_context.tg -o "$bin\leak_context.exe" --target windows-x64 --mem-stats
if ($LASTEXITCODE -ne 0) { $fail++ }
else {
    $small = (& "$bin\leak_context.exe" 10 2>&1 | Out-String); $big = (& "$bin\leak_context.exe" 200 2>&1 | Out-String)
    $l1 = [int][regex]::Match($small, 'live=(\d+)').Groups[1].Value; $l2 = [int][regex]::Match($big, 'live=(\d+)').Groups[1].Value
    Write-Host "live N=10: $l1, N=200: $l2"
    if ($l2 -ne $l1) { Write-Host 'FAILED leak_context: live grows'; $fail++ }
}

if (-not $NoArm) {
    foreach ($target in 'android-arm64', 'android-armv7') {
        foreach ($t in 'test_context', 'leak_context') {
            Write-Host "== $t ($target, build only)"
            & $Daomai build @p "tests/$t.tg" -o "$bin\$t-$target" --target $target
            if ($LASTEXITCODE -ne 0) { Write-Host "FAILED $t ($target build)"; $fail++ }
        }
    }
}

if ($fail -eq 0) { Write-Host 'ALL PASSED'; exit 0 }
Write-Host "FAILURES: $fail"
exit 1
