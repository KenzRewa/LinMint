#Requires -RunAsAdministrator
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$AppName = 'LinMint'
$Root = Join-Path $env:LOCALAPPDATA 'LinMint'
$InstallDir = Join-Path $Root 'rootfs'
$Archive = Join-Path $Root 'LinMint-rootfs-amd64.tar.gz'
$RootfsUrl = 'https://github.com/KenzRewa/LinMint/releases/latest/download/LinMint-rootfs-amd64.tar.gz'
function Require-ExitCode([string]$Step) { if ($LASTEXITCODE -ne 0) { throw "$Step failed (exit code $LASTEXITCODE)." } }
if (-not [Environment]::Is64BitOperatingSystem) { throw 'LinMint requires 64-bit Windows.' }
$build = [Environment]::OSVersion.Version.Build
if ($build -lt 19041) { throw "LinMint requires Windows 10 build 19041 or newer. Detected build: $build" }
Write-Host 'Linux Milyzer Thunder — LinMint Setup' -ForegroundColor Green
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
  Write-Warning 'Windows features were enabled. Restart Windows, then run LinMint-Setup.exe again.'
  exit 3010
}
# Windows 10 19041 commonly needs the separate WSL 2 kernel MSI.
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
if (-not (Test-Path $Archive)) {
  Write-Host 'Downloading the LinMint minimal Debian root filesystem...'
  Invoke-WebRequest -Uri $RootfsUrl -OutFile $Archive
}
if ((Get-Item $Archive).Length -lt 5MB) { throw 'Downloaded root filesystem is unexpectedly small. Check the GitHub Release asset.' }
$registered = @(& wsl.exe --list --quiet 2>$null | ForEach-Object { ([string]$_).Replace([string][char]0,'').Trim() })
if ($LASTEXITCODE -eq 0 -and ($registered -contains $AppName)) {
  Write-Host 'LinMint is already registered. Existing data was not changed.'
  Write-Host 'Launch with: wsl -d LinMint' -ForegroundColor Cyan
  exit 0
}
New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
Write-Host 'Importing LinMint as a WSL 2 distribution...'
& wsl.exe --import $AppName $InstallDir $Archive --version 2
if ($LASTEXITCODE -ne 0) {
  Write-Warning 'WSL 2 import failed. On Windows 10 build 19041, install/update the WSL 2 kernel, restart Windows, and run this installer again.'
  throw 'Could not import LinMint.'
}
Write-Host 'Starting LinMint first-run setup...' -ForegroundColor Green
& wsl.exe -d $AppName -u root -- /usr/local/sbin/linmint-first-run
Require-ExitCode 'LinMint first-run setup'
Write-Host 'LinMint is installed. Launch with: wsl -d LinMint' -ForegroundColor Green
