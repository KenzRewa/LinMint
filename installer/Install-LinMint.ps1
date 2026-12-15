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

if (-not [Environment]::Is64BitOperatingSystem) { throw 'LinMint 1.0.2 requires 64-bit Windows.' }
$build = [Environment]::OSVersion.Version.Build
if ($build -lt 19041) { throw "Requires Windows 10 build 19041 or newer. Detected: $build" }
if (-not (Test-Path -LiteralPath $Archive)) { throw "LinMint root filesystem archive is missing: $Archive" }
if ((Get-Item -LiteralPath $Archive).Length -lt 1MB) { throw 'Root filesystem archive is invalid or incomplete.' }

Write-Host 'LinMint 1.0.2 — Linux Milyzer Thunder' -ForegroundColor Cyan
$wslFeature = Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Windows-Subsystem-Linux
$vmFeature = Get-WindowsOptionalFeature -Online -FeatureName VirtualMachinePlatform
$needsRestart = $false
if ($wslFeature.State -ne 'Enabled') {
    & dism.exe /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart
    Require-ExitCode 'Enabling Windows Subsystem for Linux'
    $needsRestart = $true
}
if ($vmFeature.State -ne 'Enabled') {
    & dism.exe /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart
    Require-ExitCode 'Enabling Virtual Machine Platform'
    $needsRestart = $true
}
if ($needsRestart) {
    Write-Warning 'Required Windows features were enabled. Restart Windows, then run this installer again.'
    exit 0
}

$null = & wsl.exe --set-default-version 2 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host 'Installing Microsoft WSL 2 kernel update...'
    $KernelMsi = Join-Path $env:TEMP 'wsl_update_x64.msi'
    Invoke-WebRequest -Uri 'https://wslstorestorage.blob.core.windows.net/wslblob/wsl_update_x64.msi' -OutFile $KernelMsi
    $msi = Start-Process -FilePath 'msiexec.exe' -ArgumentList @('/i', $KernelMsi, '/qn', '/norestart') -Wait -PassThru
    if ($msi.ExitCode -notin @(0, 3010)) { throw "WSL kernel installer failed: $($msi.ExitCode)" }
    $null = & wsl.exe --set-default-version 2 2>&1
    if ($LASTEXITCODE -ne 0) { throw 'WSL2 is not ready. Restart Windows and update WSL, then retry.' }
}

New-Item -ItemType Directory -Force -Path $Root | Out-Null
$registered = @(& wsl.exe --list --quiet 2>$null | ForEach-Object { ([string]$_).Replace([string][char]0,'').Trim() })
if ($LASTEXITCODE -eq 0 -and ($registered -contains $AppName)) {
    Write-Host 'LinMint is already installed. Existing Linux data was preserved.' -ForegroundColor Yellow
    exit 0
}
if (Test-Path -LiteralPath $InstallDir) {
    $items = Get-ChildItem -Force -LiteralPath $InstallDir -ErrorAction SilentlyContinue
    if ($items) { throw "Unregistered data exists at $InstallDir. Back it up or rename it before installing." }
} else {
    New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
}

Write-Host 'Importing independent LinMint root filesystem into WSL2...'
& wsl.exe --import $AppName $InstallDir $Archive --version 2
Require-ExitCode 'WSL2 import'
Write-Host 'Create your Linux account. This does not affect your Windows password.' -ForegroundColor Green
& wsl.exe -d $AppName -u root -- /usr/local/sbin/linmint-first-run
Require-ExitCode 'LinMint first-run account setup'
& wsl.exe --terminate $AppName 2>$null
Write-Host 'LinMint 1.0.2 installation finished.' -ForegroundColor Green
Write-Host 'Launch with: wsl -d LinMint'
