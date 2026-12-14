#define AppName "LinMint WSL"
#define AppVersion "0.1.0"
[Setup]
AppId={{2D1A42B4-0E1C-4C50-8B80-2A66D6D8A7B1}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher=KenzRewa
DefaultDirName={autopf}\LinMint
DefaultGroupName=LinMint
OutputDir=..\dist
OutputBaseFilename=LinMint-WSL-Setup
Compression=lzma2
SolidCompression=yes
ArchitecturesInstallIn64BitMode=x64
PrivilegesRequired=admin
WizardStyle=modern

[Files]
Source: "Install-LinMint.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\linmint"; DestDir: "{app}\payload"; Flags: ignoreversion

[Icons]
Name: "{group}\Install LinMint WSL prerequisites"; Filename: "powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{app}\Install-LinMint.ps1"""
Name: "{group}\LinMint installation guide"; Filename: "https://github.com/KenzRewa/LinMint#quick-install"

[Run]
Filename: "powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{app}\Install-LinMint.ps1"""; Description: "Enable WSL prerequisites"; Flags: postinstall runascurrentuser
