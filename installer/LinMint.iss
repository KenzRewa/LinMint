#define AppName "LinMint — Linux Milyzer Thunder"
#define AppVersion "0.1.0"
[Setup]
AppId={{9E4D0C9B-6B1A-4E31-9B5C-0D4E61B3F1A2}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher=KenzRewa
DefaultDirName={autopf}\LinMint
DefaultGroupName=LinMint
OutputDir=..\dist
OutputBaseFilename=LinMint-Setup
Compression=lzma2
SolidCompression=yes
ArchitecturesInstallIn64BitMode=x64
ArchitecturesAllowed=x64
PrivilegesRequired=admin
WizardStyle=modern
Uninstallable=yes

[Files]
Source: "Install-LinMint.ps1"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\LinMint Setup"; Filename: "powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{app}\Install-LinMint.ps1"""; WorkingDir: "{app}"
Name: "{group}\LinMint Terminal"; Filename: "{sys}\wsl.exe"; Parameters: "-d LinMint"

[Run]
Filename: "powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{app}\Install-LinMint.ps1"""; Description: "Install LinMint Linux environment"; Flags: postinstall runascurrentuser waituntilterminated
