param(
    [Parameter(Mandatory=$true)][string]$InputJar,
    [Parameter(Mandatory=$true)][string]$OutputJar,
    [string]$AdapterClasses
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$inputPath = (Resolve-Path $InputJar).Path
$outputPath = [IO.Path]::GetFullPath($OutputJar)
if ($inputPath -eq $outputPath) { throw 'InputJar and OutputJar must be different files.' }
if (-not (Test-Path -LiteralPath $inputPath -PathType Leaf)) { throw "Input JAR not found: $inputPath" }
if (Test-Path -LiteralPath $outputPath) { throw "Output already exists; choose another path: $outputPath" }

$adapterPath = $null
if ($AdapterClasses) {
    $adapterPath = (Resolve-Path $AdapterClasses).Path
    if (-not (Test-Path -LiteralPath $adapterPath -PathType Container)) { throw 'AdapterClasses must be a directory of compiled .class files.' }
}

$temp = Join-Path ([IO.Path]::GetTempPath()) ('alpha-jar-adapter-' + [guid]::NewGuid().ToString('N'))
$null = New-Item -ItemType Directory -Path $temp
try {
    $source = [IO.Compression.ZipFile]::OpenRead($inputPath)
    try {
        foreach ($entry in $source.Entries) {
            if ($entry.FullName -match '^META-INF/[^/]+\.(SF|RSA|DSA|EC)$' -or $entry.FullName -eq 'META-INF/SIG-*') { continue }
            $dest = Join-Path $temp ($entry.FullName.Replace('/', [IO.Path]::DirectorySeparatorChar))
            if ($entry.FullName.EndsWith('/')) { $null = New-Item -ItemType Directory -Force -Path $dest; continue }
            $null = New-Item -ItemType Directory -Force -Path (Split-Path $dest)
            [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $dest, $true)
        }
    } finally { $source.Dispose() }

    if ($adapterPath) {
        Get-ChildItem -LiteralPath $adapterPath -Recurse -File -Filter '*.class' | ForEach-Object {
            $relative = $_.FullName.Substring($adapterPath.Length).TrimStart('\','/')
            $dest = Join-Path $temp $relative
            $null = New-Item -ItemType Directory -Force -Path (Split-Path $dest)
            Copy-Item -LiteralPath $_.FullName -Destination $dest -Force
        }
    }

    $parent = Split-Path $outputPath
    if (-not (Test-Path $parent)) { $null = New-Item -ItemType Directory -Force -Path $parent }
    [IO.Compression.ZipFile]::CreateFromDirectory($temp, $outputPath, [IO.Compression.CompressionLevel]::Optimal, $false)
    Write-Host "Created adapted JAR: $outputPath"
    if (-not $adapterPath) { Write-Warning 'No adapter classes were overlaid. This is a repackaged JAR, not yet a CoreWindow-adapted client.' }
} finally {
    Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction SilentlyContinue
}
