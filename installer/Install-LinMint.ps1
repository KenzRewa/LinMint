#Requires -RunAsAdministrator
$ErrorActionPreference = "Stop"
Write-Host "LinMint WSL setup" -ForegroundColor Green
$build = [Environment]::OSVersion.Version.Build
if ([Environment]::Is64BitOperatingSystem -eq $false) { throw "LinMint WSL requires 64-bit Windows." }
if ($build -lt 19041) { throw "Windows build 19041 or newer is required for this installer path." }

Write-Host "Enabling WSL and Virtual Machine Platform..."
dism.exe /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart
if ($LASTEXITCODE -ne 0) { throw "Could not enable WSL optional feature." }
dism.exe /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart
if ($LASTEXITCODE -ne 0) { throw "Could not enable Virtual Machine Platform." }

wsl.exe --set-default-version 2
if ($LASTEXITCODE -ne 0) { Write-Warning "Could not set WSL 2 default yet; a reboot may be required." }

Write-Host ""
Write-Host "Next: reboot Windows if requested, then install Ubuntu with:" -ForegroundColor Yellow
Write-Host "  wsl --install -d Ubuntu"
Write-Host "Open Ubuntu once and create your Linux username/password."
Write-Host "Then run the LinMint install command shown in the README."
Write-Host ""
Write-Host "This installer does NOT replace Windows or modify disk partitions."
