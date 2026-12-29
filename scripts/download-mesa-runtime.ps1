param(
    [string]$Ref = "main"
)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

$root = Split-Path -Parent $PSScriptRoot
$destination = Join-Path $root "mesa-runtime"
$repository = "veroxsity/JavaUWP"
$apiHeaders = @{
    "Accept" = "application/vnd.github+json"
    "User-Agent" = "JavaUWP-Update-MesaRuntime-Downloader"
}

Write-Host "=== Downloading Mesa UWP runtime from $repository ($Ref) ==="

$commitUri = "https://api.github.com/repos/$repository/commits/$Ref"
$commit = Invoke-RestMethod -Uri $commitUri -Headers $apiHeaders -Method Get
$treeSha = [string]$commit.commit.tree.sha
if ([string]::IsNullOrWhiteSpace($treeSha)) {
    throw "Could not resolve commit tree for $repository ($Ref)."
}

$treeUri = "https://api.github.com/repos/$repository/git/trees/$treeSha?recursive=1"
$tree = Invoke-RestMethod -Uri $treeUri -Headers $apiHeaders -Method Get
$files = @($tree.tree | Where-Object {
    $_.type -eq "blob" -and $_.path.StartsWith("mesa-runtime/", [StringComparison]::OrdinalIgnoreCase)
})

if (-not $files -or $tree.truncated) {
    throw "Could not retrieve a complete mesa-runtime file list from $repository ($Ref)."
}

New-Item -ItemType Directory -Path $destination -Force | Out-Null
$downloaded = 0

foreach ($file in $files) {
    $relativePath = $file.path.Substring("mesa-runtime/".Length)
    if ([string]::IsNullOrWhiteSpace($relativePath)) { continue }

    $target = Join-Path $destination ($relativePath.Replace("/", [IO.Path]::DirectorySeparatorChar))
    $fullTarget = [IO.Path]::GetFullPath($target)
    $fullRoot = [IO.Path]::GetFullPath($destination) + [IO.Path]::DirectorySeparatorChar
    if (-not $fullTarget.StartsWith($fullRoot, [StringComparison]::OrdinalIgnoreCase)) {
        throw "Unsafe path received from GitHub: $($file.path)"
    }

    $parent = Split-Path -Parent $fullTarget
    New-Item -ItemType Directory -Path $parent -Force | Out-Null
    $temporary = "$fullTarget.download"
    $rawUri = "https://raw.githubusercontent.com/$repository/$Ref/$($file.path)"

    Invoke-WebRequest -UseBasicParsing -Uri $rawUri -OutFile $temporary
    if ((Get-Item -LiteralPath $temporary).Length -ne $file.size) {
        Remove-Item -LiteralPath $temporary -Force -ErrorAction SilentlyContinue
        throw "Downloaded size mismatch for $($file.path)"
    }

    Move-Item -LiteralPath $temporary -Destination $fullTarget -Force
    $downloaded++
    Write-Host "Downloaded: $relativePath"
}

if ($downloaded -eq 0) {
    throw "No files were downloaded from mesa-runtime."
}

Write-Host "Mesa runtime download complete: $downloaded file(s) in $destination"
