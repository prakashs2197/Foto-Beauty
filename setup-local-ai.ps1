$ErrorActionPreference = "Stop"

$toolsDirectory = Join-Path $PSScriptRoot "tools\realesrgan"
$existingExecutable = Get-ChildItem -Path $toolsDirectory -Filter "realesrgan-ncnn-vulkan.exe" -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
if ($existingExecutable) {
    Write-Host "Real-ESRGAN is already installed at $($existingExecutable.FullName)"
    exit 0
}

$releaseUrl = "https://github.com/xinntao/Real-ESRGAN/releases/download/v0.2.5.0/realesrgan-ncnn-vulkan-20220424-windows.zip"
$archivePath = Join-Path $env:TEMP "realesrgan-ncnn-vulkan-20220424-windows.zip"

New-Item -ItemType Directory -Path $toolsDirectory -Force | Out-Null
Write-Host "Downloading the official Real-ESRGAN Windows package..."
Invoke-WebRequest -Uri $releaseUrl -OutFile $archivePath -UseBasicParsing
Expand-Archive -LiteralPath $archivePath -DestinationPath $toolsDirectory -Force
Remove-Item -LiteralPath $archivePath -Force

$installedExecutable = Get-ChildItem -Path $toolsDirectory -Filter "realesrgan-ncnn-vulkan.exe" -Recurse | Select-Object -First 1
if (-not $installedExecutable) {
    throw "The download completed, but realesrgan-ncnn-vulkan.exe was not found in the extracted package."
}

Write-Host "Real-ESRGAN is ready at $($installedExecutable.FullName)"
