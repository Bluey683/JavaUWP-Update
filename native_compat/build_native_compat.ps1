param(
    [Parameter(Mandatory = $true)][string]$ClExe,
    [Parameter(Mandatory = $true)][string]$MsvcRoot,
    [Parameter(Mandatory = $true)][string]$SdkRoot,
    [Parameter(Mandatory = $true)][string]$SdkVersion,
    [Parameter(Mandatory = $true)][string]$OutputDir
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null

$include = @(
    (Join-Path $MsvcRoot "include"),
    (Join-Path $SdkRoot "Include\$SdkVersion\ucrt"),
    (Join-Path $SdkRoot "Include\$SdkVersion\shared"),
    (Join-Path $SdkRoot "Include\$SdkVersion\um"),
    (Join-Path $SdkRoot "Include\$SdkVersion\winrt")
) -join ";"
$lib = @(
    (Join-Path $MsvcRoot "lib\x64"),
    (Join-Path $SdkRoot "Lib\$SdkVersion\ucrt\x64"),
    (Join-Path $SdkRoot "Lib\$SdkVersion\um\x64")
) -join ";"

$oldInclude = $env:INCLUDE
$oldLib = $env:LIB
try {
    $env:INCLUDE = $include
    $env:LIB = $lib

    $targets = @(
        @{ Source = (Join-Path $PSScriptRoot "ole32_shim.cpp"); Output = (Join-Path $OutputDir "BanditVaultOle32Shim.dll") },
        @{ Source = (Join-Path $PSScriptRoot "pdh_shim.cpp"); Output = (Join-Path $OutputDir "BanditVaultPdhShim.dll") }
    )

    foreach ($target in $targets) {
        Write-Host "Building $([IO.Path]::GetFileName($target.Output)) (x64 UWP)..."
        & $ClExe /nologo /LD /EHsc /O2 /W4 /DWINAPI_FAMILY=WINAPI_FAMILY_APP /D_WIN32_WINNT=0x0A00 $target.Source /link /MACHINE:X64 "/OUT:$($target.Output)" kernel32.lib
        if ($LASTEXITCODE -ne 0) {
            throw "Native compatibility build failed: $($target.Source)"
        }
        if (-not (Test-Path -LiteralPath $target.Output -PathType Leaf)) {
            throw "Native compatibility output missing: $($target.Output)"
        }
    }
}
finally {
    $env:INCLUDE = $oldInclude
    $env:LIB = $oldLib
}

Write-Host "Native compatibility DLLs built in $OutputDir"
