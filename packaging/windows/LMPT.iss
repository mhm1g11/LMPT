; Inno Setup 6 script for the Let Me PDF This! (LMPT!) Windows installer.
;
; Build the folder app first (python -m PyInstaller --noconfirm "LMPT!.spec"),
; then run: python tools/build_windows_installer.py
; which calls ISCC with /DAppVersion taken from pyproject.toml.
;
; Installs per user into %LOCALAPPDATA%\Programs\LMPT without administrator
; rights (an all-users install can be chosen in the setup dialog). Paths below are
; relative to this file.

#ifndef AppVersion
  #define AppVersion "2.0.0"
#endif
#ifndef NumericVersion
  #define NumericVersion "2.0.0.0"
#endif
#define AppName "Let Me PDF This!"
#define AppShortName "LMPT!"
#define AppExe "LMPT!.exe"
#define AppUserModelID "LMPT.DocumentWorkspace.2"
#define ProgID "LMPT.Document"

[Setup]
; Never change AppId: Windows uses it to recognise upgrades and the uninstaller.
AppId={{678A68CA-8CC7-4E09-9361-8E031D022BC1}
AppName={#AppName}
AppVersion={#AppVersion}
VersionInfoVersion={#NumericVersion}
; SignPath checks the product name and version of every file it signs: keep them
; identical to the exe's (packaging/windows-version.txt).
VersionInfoProductName={#AppName} (LMPT!)
VersionInfoProductTextVersion={#AppVersion}
VersionInfoTextVersion={#AppVersion}
VersionInfoCompany=Mats Marquardt
VersionInfoCopyright=Copyright (c) 2026 Mats Marquardt. MIT licence.
AppVerName={#AppName} {#AppVersion}
DefaultDirName={autopf}\LMPT
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\..\dist\installer
OutputBaseFilename=LMPT-Setup-{#AppVersion}
SetupIconFile=..\..\src\lmmt\ui\assets\app.ico
UninstallDisplayIcon={app}\{#AppExe}
UninstallDisplayName={#AppName}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
ChangesAssociations=yes
CloseApplications=yes

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked
; The update check is LMPT!'s only network request of its own, so the installer
; says so and lets it be turned off (also possible later under About LMPT!).
Name: "checkupdates"; Description: "Check for updates when {#AppShortName} starts (asks github.com for the latest version number; no documents or personal data are sent)"; GroupDescription: "Privacy:"

[InstallDelete]
; Upgrades replace the bundled runtime completely so no stale libraries remain.
Type: filesandordirs; Name: "{app}\_internal"

[Files]
Source: "..\..\dist\LMPT\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\{#AppName}"; Filename: "{app}\{#AppExe}"; AppUserModelID: "{#AppUserModelID}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExe}"; AppUserModelID: "{#AppUserModelID}"; Tasks: desktopicon

[Registry]
; Offer LMPT! under "Open with" and in Default apps without taking over any
; existing default. HKA is per user, or per machine for an all-users install.
Root: HKA; Subkey: "Software\Classes\{#ProgID}"; ValueType: string; ValueData: "PDF document"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\{#ProgID}\DefaultIcon"; ValueType: string; ValueData: "{app}\{#AppExe},0"
Root: HKA; Subkey: "Software\Classes\{#ProgID}\shell\open\command"; ValueType: string; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\.pdf\OpenWithProgids"; ValueType: string; ValueName: "{#ProgID}"; ValueData: ""; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\LMPT\Capabilities"; ValueType: string; ValueName: "ApplicationName"; ValueData: "{#AppName}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\LMPT\Capabilities"; ValueType: string; ValueName: "ApplicationDescription"; ValueData: "Organise, edit and compress PDFs"
Root: HKA; Subkey: "Software\LMPT\Capabilities\FileAssociations"; ValueType: string; ValueName: ".pdf"; ValueData: "{#ProgID}"
; The app's own setting (QSettings "LMPT"/"LMPT", key updates/check_at_start).
Root: HKCU; Subkey: "Software\LMPT\LMPT\updates"; ValueType: string; ValueName: "check_at_start"; ValueData: "true"; Tasks: checkupdates
Root: HKCU; Subkey: "Software\LMPT\LMPT\updates"; ValueType: string; ValueName: "check_at_start"; ValueData: "false"; Tasks: not checkupdates
Root: HKA; Subkey: "Software\RegisteredApplications"; ValueType: string; ValueName: "LMPT"; ValueData: "Software\LMPT\Capabilities"; Flags: uninsdeletevalue

[Run]
Filename: "{app}\{#AppExe}"; Description: "{cm:LaunchProgram,{#AppShortName}}"; Flags: nowait postinstall skipifsilent
; Windows lets only the user choose the default PDF app: open that page in Settings.
; The address is the file name, opened through the shell. Passing it to explorer.exe
; instead made Explorer open the Documents folder.
Filename: "ms-settings:defaultapps?registeredAppUser=LMPT"; Description: "Choose {#AppShortName} as the app for PDF files"; Flags: nowait postinstall skipifsilent shellexec; Check: not IsAdminInstallMode
Filename: "ms-settings:defaultapps?registeredAppMachine=LMPT"; Description: "Choose {#AppShortName} as the app for PDF files"; Flags: nowait postinstall skipifsilent shellexec; Check: IsAdminInstallMode
