param(
    [Parameter(Mandatory = $true)][string]$OutputDir
)

$ErrorActionPreference = "Stop"
$sourceDir = $PSScriptRoot
$buildDir = Join-Path $OutputDir "cmake"
New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null

$cmake = Get-Command cmake -ErrorAction SilentlyContinue
if (-not $cmake) {
    throw "CMake 3.21 or newer is required to build the PDH compatibility shim."
}

Write-Host "Configuring BanditVaultPdhShim.dll with CMake (x64)..."
$configureArgs = @(
    "-S", $sourceDir,
    "-B", $buildDir,
    "-A", "x64",
    "-DCMAKE_SYSTEM_NAME:STRING=WindowsStore",
    "-DCMAKE_SYSTEM_VERSION:STRING=10.0",
    "-DCMAKE_RUNTIME_OUTPUT_DIRECTORY:PATH=$OutputDir",
    "-DCMAKE_RUNTIME_OUTPUT_DIRECTORY_RELEASE:PATH=$OutputDir"
)
& $cmake.Source @configureArgs
if ($LASTEXITCODE -ne 0) {
    throw "CMake configure failed for the PDH compatibility shim."
}

& $cmake.Source --build $buildDir --config Release --parallel
if ($LASTEXITCODE -ne 0) {
    throw "CMake build failed for the PDH compatibility shim."
}

$name = "BanditVaultPdhShim.dll"
$path = Join-Path $OutputDir $name
if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
    throw "Expected CMake output was not produced: $path"
}

Write-Host "CMake built $name in $OutputDir"
