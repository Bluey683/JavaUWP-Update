param(
    [Parameter(Mandatory=$true)][string]$InputJar,
    [Parameter(Mandatory=$true)][string]$OutputJar,
    [Parameter(Mandatory=$true)][string]$AdapterClasses
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$inputPath = (Resolve-Path -LiteralPath $InputJar).Path
$outputPath = [IO.Path]::GetFullPath($OutputJar)
$adapterPath = (Resolve-Path -LiteralPath $AdapterClasses).Path
if ($inputPath -eq $outputPath) { throw 'InputJar and OutputJar must be different files.' }
if (-not (Test-Path -LiteralPath $adapterPath -PathType Container)) { throw 'AdapterClasses must be a directory of compiled .class files.' }
if (Test-Path -LiteralPath $outputPath) { throw "Output already exists: $outputPath" }

$required = @(
    'org/lwjgl/opengl/Display.class',
    'org/lwjgl/input/Keyboard.class',
    'org/lwjgl/input/Mouse.class'
)
foreach ($relative in $required) {
    $candidate = Join-Path $adapterPath ($relative.Replace('/', [IO.Path]::DirectorySeparatorChar))
    if (-not (Test-Path -LiteralPath $candidate -PathType Leaf)) {
        throw "Missing LWJGL 2 replacement class: $relative. Refusing to create a misleading, unadapted JAR."
    }
    $bytes = [IO.File]::ReadAllBytes($candidate)
    if ($bytes.Length -lt 8 -or $bytes[0] -ne 0xCA -or $bytes[1] -ne 0xFE -or $bytes[2] -ne 0xBA -or $bytes[3] -ne 0xBE) {
        throw "Invalid Java class file: $relative"
    }
    $major = ([int]$bytes[6] -shl 8) -bor [int]$bytes[7]
    if ($major -gt 52) { throw "$relative uses class-file version $major; Alpha 1.2.6 adapter must target Java 8 (52) or older." }
}

$temp = Join-Path ([IO.Path]::GetTempPath()) ('alpha-jar-adapter-' + [guid]::NewGuid().ToString('N'))
$null = New-Item -ItemType Directory -Path $temp
try {
    $source = [IO.Compression.ZipFile]::OpenRead($inputPath)
    try {
        if (-not ($source.Entries | Where-Object { $_.FullName -eq 'META-INF/MANIFEST.MF' })) {
            Write-Warning 'Input has no META-INF/MANIFEST.MF; continuing because some legacy client JARs omit it.'
        }
        foreach ($entry in $source.Entries) {
            if ($entry.FullName -match '^META-INF/[^/]+\.(SF|RSA|DSA|EC)$' -or $entry.FullName -match '^META-INF/SIG-[^/]+$') { continue }
            $dest = Join-Path $temp ($entry.FullName.Replace('/', [IO.Path]::DirectorySeparatorChar))
            if ($entry.FullName.EndsWith('/')) { $null = New-Item -ItemType Directory -Force -Path $dest; continue }
            $null = New-Item -ItemType Directory -Force -Path (Split-Path $dest)
            [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $dest, $true)
        }
    } finally { $source.Dispose() }

    Get-ChildItem -LiteralPath $adapterPath -Recurse -File -Filter '*.class' | ForEach-Object {
        $relative = $_.FullName.Substring($adapterPath.Length).TrimStart('\','/')
        $dest = Join-Path $temp $relative
        $null = New-Item -ItemType Directory -Force -Path (Split-Path $dest)
        Copy-Item -LiteralPath $_.FullName -Destination $dest -Force
    }

    $parent = Split-Path $outputPath
    if ($parent -and -not (Test-Path -LiteralPath $parent)) { $null = New-Item -ItemType Directory -Force -Path $parent }
    [IO.Compression.ZipFile]::CreateFromDirectory($temp, $outputPath, [IO.Compression.CompressionLevel]::Optimal, $false)
    Write-Host "Created LWJGL 2 adapter JAR: $outputPath"
} finally {
    Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction SilentlyContinue
}
