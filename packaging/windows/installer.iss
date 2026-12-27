[Setup]
AppId={{94145754-4E4C-4348-89FB-60B9C3EB31D7}
AppName=CashSolo
AppVersion={#ProductVersion}
VersionInfoVersion={#ProductVersion}
DefaultDirName={autopf}\CashSolo
DefaultGroupName=CashSolo
PrivilegesRequired=admin
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
DisableProgramGroupPage=yes
DisableDirPage=yes
OutputDir=..\..\dist
OutputBaseFilename=cashsolo_{#ProductVersion}_windows_x64
Compression=lzma2
SolidCompression=yes
CloseApplications=no
Uninstallable=yes
UninstallDisplayName=CashSolo
SetupLogging=yes
[Tasks]
Name: lan; Description: "Allow ports 3333 and 8000 on private local subnets"; Flags: unchecked
[Files]
Source: "..\..\dist\cashsolo\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion
Source: "CashSoloCore.xml"; DestDir: "{app}"; Flags: ignoreversion
Source: "CashSoloWeb.xml"; DestDir: "{app}"; Flags: ignoreversion
Source: "services.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\..\.work\WinSW-x64.exe"; DestDir: "{app}"; DestName: "CashSoloCore.exe"; Flags: ignoreversion
Source: "..\..\.work\WinSW-x64.exe"; DestDir: "{app}"; DestName: "CashSoloWeb.exe"; Flags: ignoreversion
Source: "..\..\dist\THIRD-PARTY-NOTICES.txt"; DestDir: "{app}"; Flags: ignoreversion
[Icons]
Name: "{group}\Admin Console"; Filename: "http://127.0.0.1:8001"
Name: "{group}\Dashboard"; Filename: "http://127.0.0.1:8000"
Name: "{group}\Uninstall CashSolo"; Filename: "{uninstallexe}"
Name: "{group}\Setup Code (Run as administrator)"; Filename: "{cmd}"; Parameters: "/k """"{app}\cashsolo.exe"" admin setup-token"""
[UninstallDelete]
Type: files; Name: "{app}\service-install.log"
[Run]
Filename: "http://127.0.0.1:8001"; Description: "Open Admin Console"; Flags: shellexec postinstall skipifsilent nowait
[Code]
function Maintain(Action: String): Boolean;
var Status: Integer;
begin
 Result := Exec(ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe'),
   '-NoProfile -NonInteractive -ExecutionPolicy Bypass -File "' + ExpandConstant('{app}\services.ps1') + '" -Action ' + Action,
   ExpandConstant('{app}'), SW_HIDE, ewWaitUntilTerminated, Status);
 Log(Format('CashSolo service maintenance %s returned %d', [Action, Status]));
 Result := Result and (Status = 0);
end;
function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
 Result := '';
 if FileExists(ExpandConstant('{app}\services.ps1')) then
   if not Maintain('Prepare') then Result := 'Service stop or backup failed.';
end;
procedure CurStepChanged(Step: TSetupStep);
var Action: String;
begin
 if Step = ssPostInstall then begin
   Action := 'Install';
   if WizardIsTaskSelected('lan') then Action := Action + ' -Lan';
   if not Maintain(Action) then RaiseException('Service configuration failed. See ' + ExpandConstant('{app}\service-install.log'));
 end;
end;
procedure CurUninstallStepChanged(Step: TUninstallStep);
begin
 if Step = usUninstall then begin
   if not Maintain('Remove') then RaiseException('Could not remove services.');
   if not UninstallSilent then
     if MsgBox('Permanently delete all CashSolo data and local backups?', mbConfirmation, MB_YESNO or MB_DEFBUTTON2) = IDYES then
       if not Maintain('Purge') then RaiseException('Data retained. Check directory permissions.');
 end;
end;
