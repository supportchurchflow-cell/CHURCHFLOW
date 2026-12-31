#define AppName "ChurchFlow Countdown"
#define AppVersion "1.0.0"
#define AppPublisher "ChurchFlow"
#define AppExeName "ChurchFlowBridge.exe"

[Setup]
AppId={{B8D2B2F0-76AA-4F4B-8E91-6C4A7D2F1A60}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher={#AppPublisher}
DefaultDirName={autopf}\ChurchFlow
DefaultGroupName={#AppName}
OutputDir=..\installer-output
OutputBaseFilename=ChurchFlow-Setup-{#AppVersion}-x64
ArchitecturesInstallIn64BitMode=x64
ArchitecturesAllowed=x64
PrivilegesRequired=admin
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
UninstallDisplayName={#AppName}
SetupLogging=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Additional shortcuts:"; Flags: unchecked

[Files]
Source: "ChurchFlowBridge.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "*.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "*.dat"; DestDir: "{app}"; Flags: ignoreversion skipifsourcedoesntexist
Source: "web\*"; DestDir: "{app}\web"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "START-CHURCHFLOW.bat"; DestDir: "{app}"; Flags: ignoreversion
Source: "STOP-CHURCHFLOW.bat"; DestDir: "{app}"; Flags: ignoreversion
Source: "README.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "NDI License Agreement.pdf"; DestDir: "{app}"; Flags: ignoreversion skipifsourcedoesntexist
Source: "NDI SDK License Agreement.pdf"; DestDir: "{app}"; Flags: ignoreversion skipifsourcedoesntexist

[Icons]
Name: "{group}\ChurchFlow Countdown"; Filename: "{app}\START-CHURCHFLOW.bat"; WorkingDir: "{app}"
Name: "{group}\Uninstall ChurchFlow Countdown"; Filename: "{uninstallexe}"
Name: "{autodesktop}\ChurchFlow Countdown"; Filename: "{app}\START-CHURCHFLOW.bat"; WorkingDir: "{app}"; Tasks: desktopicon

[Run]
Filename: "{app}\START-CHURCHFLOW.bat"; Description: "Launch ChurchFlow Countdown"; Flags: postinstall nowait skipifsilent
