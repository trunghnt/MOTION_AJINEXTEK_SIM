# Rebuilds the simulated AXL.dll (shim) from the vendor headers and copies it to runtime\.
# Needs: Python 3 (generator, dev-time only) and MinGW-w64 in tools\mingw64 (or on PATH).
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$gxx = Join-Path $root 'tools\mingw64\bin\g++.exe'
if (-not (Test-Path $gxx)) { $gxx = (Get-Command g++ -ErrorAction Stop).Source }
python (Join-Path $root 'tools\gen_shim.py')
$inc = Join-Path $root 'lib\Ajinextek\AXL\include\c-cpp'
$out = Join-Path $root 'runtime'
New-Item -ItemType Directory -Force $out | Out-Null
& $gxx -std=c++17 -O2 -shared -I $inc -o (Join-Path $out 'AXL.dll') (Join-Path $root 'shim\axl_shim.cpp') (Join-Path $root 'shim\axl_shim.def') -lws2_32 -static "-Wl,--out-implib,$(Join-Path $out 'libAXL.dll.a')"
if ($LASTEXITCODE -ne 0) { throw 'shim build failed' }
Write-Host "runtime\AXL.dll and runtime\libAXL.dll.a updated"
