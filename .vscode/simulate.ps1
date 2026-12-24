
param(
    [Parameter(Mandatory = $true)]
    [string]$Testbench
)

$ErrorActionPreference = "Stop"

$root = Split-Path $PSScriptRoot -Parent
$rtlDir = Join-Path $root "rtl"
$simDir = Join-Path $root "sim"

New-Item -ItemType Directory -Force -Path $simDir | Out-Null

if (!(Test-Path $Testbench)) {
    throw "Testbench file not found: $Testbench"
}

if (!(Get-Command iverilog -ErrorAction SilentlyContinue)) {
    throw "iverilog not found. Add Icarus Verilog to PATH or open VS Code from an initialized OSS CAD Suite terminal."
}

if (!(Get-Command vvp -ErrorAction SilentlyContinue)) {
    throw "vvp not found. Check your Icarus Verilog installation and PATH."
}

$rtlFiles = @(
    Get-ChildItem $rtlDir -File |
    Where-Object { $_.Extension -in ".sv", ".v" } |
    ForEach-Object { $_.FullName }
)

$tbName = [System.IO.Path]::GetFileNameWithoutExtension($Testbench)
$output = Join-Path $simDir "$tbName.vvp"

Write-Host "`n=== Compiling $tbName ===" -ForegroundColor Cyan

$compileArgs = @("-g2012", "-s", $tbName, "-o", $output) +
               $rtlFiles + @((Resolve-Path $Testbench).Path)

& iverilog @compileArgs

if ($LASTEXITCODE -ne 0) {
    throw "Compilation failed. Fix the errors above."
}

Write-Host "`n=== Running simulation ===" -ForegroundColor Cyan

& vvp $output

if ($LASTEXITCODE -ne 0) {
    throw "Simulation failed with exit code $LASTEXITCODE."
}

Write-Host "`n=== Simulation finished ===" -ForegroundColor Green
Write-Host "Check the sim folder for generated VCD waveform files."
