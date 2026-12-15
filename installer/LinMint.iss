#define AppName "LinMint"
#define AppVersion "1.0.1"

[Setup]
AppId={{9E4D0C9B-6B1A-4E31-9B5C-0D4E61B3F1A2}
AppName={#AppName}
AppVerName={#AppName} {#AppVersion}
AppVersion={#AppVersion}
VersionInfoVersion=1.0.1.0
VersionInfoDescription=LinMint Linux Milyzer Thunder
VersionInfoProductName=LinMint
VersionInfoProductVersion=1.0.1
AppPublisher=KenzRewa
DefaultDirName={autopf}\LinMint
DefaultGroupName=LinMint
OutputDir=..\dist
OutputBaseFilename=LinMint-1.0.1
SetupIconFile=linmint.ico
UninstallDisplayIcon={app}\linmint.ico
Compression=lzma2/ultra64
SolidCompression=yes
ArchitecturesInstallIn64BitMode=x64
ArchitecturesAllowed=x64
PrivilegesRequired=admin
WizardStyle=modern
Uninstallable=yes
DisableProgramGroupPage=yes

[Files]
Source: "Install-LinMint.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "Launch-LinMint.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "linmint.ico"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\dist\LinMint-rootfs-amd64.tar.gz"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\LinMint"; Filename: "powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{app}\Launch-LinMint.ps1"""; WorkingDir: "{app}"; IconFilename: "{app}\linmint.ico"

[Run]
Filename: "powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{app}\Install-LinMint.ps1"""; Description: "Install LinMint Debian environment"; Flags: postinstall waituntilterminated
