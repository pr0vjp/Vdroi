; Script Inno Setup 6 đóng gói Vdroi cho Windows x64
; Dựa trên VietDroid (© 2026 Vietdroid.com · GNU GPL v3.0)

#ifndef MyAppVersion
  #define MyAppVersion "1.23.12.12.16.06"
#endif
#ifndef MyAppWinVersion
  #define MyAppWinVersion "1.23.12.12"
#endif

#define MyAppName "Vdroi"
#define MyAppPublisher "Vdroi"
#define MyAppURL "https://github.com/svfuns/Vietdroid"
#define MyAppCopyright "Vdroi (GPL-3.0, based on VietDroid © 2026 Vietdroid.com)"
#define MyAppExeName "Vdroi.exe"

[Setup]
AppId={{9A3E5C14-6D82-4B7F-A219-5F4C8E7D2026}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppName} {#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}
AppUpdatesURL={#MyAppURL}
AppCopyright={#MyAppCopyright}
DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
LicenseFile=LICENSE_VI.txt
OutputDir=..
OutputBaseFilename=Vdroi-Setup
SetupIconFile=..\Vdroi.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
UninstallDisplayName={#MyAppName}
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog commandline
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
CloseApplications=yes
RestartApplications=no
VersionInfoVersion={#MyAppWinVersion}
VersionInfoCompany={#MyAppPublisher}
VersionInfoDescription=Trình cài đặt Vdroi cho Windows
VersionInfoCopyright={#MyAppCopyright}
VersionInfoProductName={#MyAppName}
VersionInfoProductVersion={#MyAppVersion}

[Languages]
Name: "vietnamese"; MessagesFile: "compiler:Default.isl,Vietnamese.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "..\Vdroi.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\README.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\LICENSE"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\{#MyAppName}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Comment: "Vdroi - Trình quản lý máy ảo Android 14"
Name: "{autoprograms}\{#MyAppName}\{cm:UninstallProgram,{#MyAppName}}"; Filename: "{uninstallexe}"; Comment: "Gỡ cài đặt Vdroi"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon; Comment: "Vdroi - Trình quản lý máy ảo Android 14"

[Run]
Filename: "{app}\{#MyAppExeName}"; Parameters: "--auto-setup"; Description: "{cm:LaunchProgram,{#StringChange(MyAppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent
Filename: "{app}\{#MyAppExeName}"; Parameters: "--auto-setup"; Flags: nowait skipifnotsilent; Check: ShouldLaunchAfterSilentUpdate

[Code]
function ShouldLaunchAfterSilentUpdate: Boolean;
begin
  Result := ExpandConstant('{param:LAUNCHAFTERUPDATE|0}') <> '0';
  if not Result then
    Result := Pos('/LAUNCHAFTERUPDATE', Uppercase(GetCmdTail)) > 0;
end;
