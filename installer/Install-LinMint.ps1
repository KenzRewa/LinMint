#Requires -RunAsAdministrator
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$AppName = 'LinMint'
$Root = Join-Path $env:LOCALAPPDATA 'LinMint'
$InstallDir = Join-Path $Root 'rootfs'
$Archive = Join-Path $PSScriptRoot 'LinMint-rootfs-amd64.tar.gz'
function Require-ExitCode([string]$Step) {
    if ($LASTEXITCODE -ne 0) { throw "$Step failed (exit code $LASTEXITCODE)." }
}
if (-not [Environment]::Is64BitOperatingSystem) { throw 'LinMint requires 64-bit Windows.' }
$build = [Environment]::OSVersion.Version.Build
if ($build -lt 19041) { throw "LinMint requires Windows 10 build 19041 or newer. Detected build: $build" }
if (-not (Test-Path $Archive)) { throw 'The bundled Debian archive is missing. Re-download LinMint 1.0.1.' }
if ((Get-Item $Archive).Length -lt 5MB) { throw 'The bundled Debian archive is invalid or incomplete.' }
Write-Host 'LinMint 1.0.1 — Linux Milyzer Thunder' -ForegroundColor Green
$wslFeature = Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Windows-Subsystem-Linux
$vmFeature = Get-WindowsOptionalFeature -Online -FeatureName VirtualMachinePlatform
$needsRestart = $false
if ($wslFeature.State -ne 'Enabled') {
    dism.exe /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart
    Require-ExitCode 'Enabling Windows Subsystem for Linux'
    $needsRestart = $true
}
if ($vmFeature.State -ne 'Enabled') {
    dism.exe /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart
    Require-ExitCode 'Enabling Virtual Machine Platform'
    $needsRestart = $true
}
if ($needsRestart) {
    Write-Warning 'Windows components were enabled. Restart Windows, then run LinMint 1.0.1 again.'
    exit 0
}
$kernelCheck = & wsl.exe --set-default-version 2 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host 'Installing the Microsoft WSL 2 kernel update...'
    $KernelMsi = Join-Path $env:TEMP 'wsl_update_x64.msi'
    Invoke-WebRequest -Uri 'https://wslstorestorage.blob.core.windows.net/wslblob/wsl_update_x64.msi' -OutFile $KernelMsi
    $msi = Start-Process -FilePath 'msiexec.exe' -ArgumentList @('/i', $KernelMsi, '/qn', '/norestart') -Wait -PassThru
    if ($msi.ExitCode -notin @(0, 3010)) { throw "WSL 2 kernel installer failed with code $($msi.ExitCode)." }
    $kernelCheck = & wsl.exe --set-default-version 2 2>&1
    if ($LASTEXITCODE -ne 0) { throw "WSL 2 is not ready. Restart Windows and try again. Details: $kernelCheck" }
}
New-Item -ItemType Directory -Force -Path $Root | Out-Null
$registered = @(& wsl.exe --list --quiet 2>$null | ForEach-Object { ([string]$_).Replace([string][char]0,'').Trim() })
if ($LASTEXITCODE -eq 0 -and ($registered -contains $AppName)) {
    Write-Host 'LinMint is already installed. Existing Linux data was preserved.' -ForegroundColor Yellow
    exit 0
}
if (Test-Path $InstallDir) {
    $existingItems = Get-ChildItem -Force -LiteralPath $InstallDir -ErrorAction SilentlyContinue
    if ($existingItems) { throw "An unregistered folder already exists at $InstallDir. Rename or back it up before installing." }
} else {
    New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
}
Write-Host 'Importing the bundled Debian environment into WSL 2...'
& wsl.exe --import $AppName $InstallDir $Archive --version 2
Require-ExitCode 'WSL 2 import'
Write-Host 'First launch setup: create your Linux username and password.' -ForegroundColor Green
& wsl.exe -d $AppName -u root -- /usr/local/sbin/linmint-first-run
Require-ExitCode 'LinMint first-run setup'
Write-Host 'LinMint 1.0.1 is ready. Open LinMint from the Start menu.' -ForegroundColor Green
