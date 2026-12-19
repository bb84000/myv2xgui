//******************************************************************************
// MyV2X GUI
// bb - sdtp - December 2026
//******************************************************************************

unit Myv2xGUI1;

{$mode objfpc}{$H+}

interface

uses

  {$IFDEF WINDOWS}
    Win32Proc, windows,  LazbbTlHelp32,
  {$ENDIF}Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls,
  AsyncProcess, ExtCtrls, Buttons, Spin, MaskEdit, Process, lazbbinifiles,
  lazbbutils, settings1, lazbbOsVersion, lazbbcontrols, LazUTF8, translations,
  lazbbaboutdlg, lazbbUpdateDlg, FileUtil;

type

  TSaveMode = (None, Setting, All);
  { TFv2xGUI }

  TFv2xGUI = class(TForm)
    BtnAbout: TButton;
    BtnGo: TButton;
    BtnQuit: TButton;
    BtnSettings: TButton;
    BtnStop: TButton;
    CBEncoder: TComboBox;
    LEncoder: TLabel;
    Memo1: TMemo;
    OsVersion: TbbOsVersion;
    CBLevel: TComboBox;
    CBShader: TComboBox;
    CBProfile: TComboBox;
    CBTransform: TComboBox;
    EInFile: TEdit;
    EOutFile: TEdit;
    LBitrate: TLabel;
    LHeight: TLabel;
    LInFile: TLabel;
    LLevel: TLabel;
    LSynchro: TLabel;
    LOutFile: TLabel;
    LScaling: TLabel;
    LThreads: TLabel;
    LNoise: TLabel;
    LShader: TLabel;
    LProfil: TLabel;
    LTransform: TLabel;
    LWidth: TLabel;
    OD1: TOpenDialog;
    PMain: TPanel;
    Pbuttons: TPanel;
    PMemo: TPanel;
    SBtnIn: TSpeedButton;
    SBtnOut: TSpeedButton;
    SD1: TSaveDialog;
    SEBitrate: TSpinEdit;
    SEHeight: TSpinEdit;
    SENoise: TSpinEdit;
    SESynchro: TSpinEdit;
    SEThreads: TSpinEdit;
    SEWidth: TSpinEdit;
    SEScaling: TSpinEdit;
    SpeedButton1: TSpeedButton;
    StMessages: TStaticText;
    procedure BtnAboutClick(Sender: TObject);
    procedure BtnGoClick(Sender: TObject);
    procedure BtnQuitClick(Sender: TObject);
    procedure BtnStopClick(Sender: TObject);
    procedure BtnSettingsClick(Sender: TObject);
    procedure CBEncoderChange(Sender: TObject);
    procedure CBProfileChange(Sender: TObject);
    procedure CBTransformChange(Sender: TObject);
    procedure FileEnter(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormDropFiles(Sender: TObject; const FileNames: array of string);
    procedure MainProcessReadData(Sender: TObject);
    procedure MainProcessTerminate(Sender: TObject);
    procedure Memo1Change(Sender: TObject);
    procedure SBtnInClick(Sender: TObject);
    procedure SBtnOutClick(Sender: TObject);
    procedure SENoiseChange(Sender: TObject);
  private
    Initialized: Boolean;
    CompileDateTime: TDateTime;
    ProgName: String;
    CurLangStr: String;
    LangFile: TBbIniFile;
    OS, OSTarget: String;
    UserPath, UserAppsDataPath, ProgAppDataPath: String;
    ConfigFileName, ConfigFileNameWoExt: String;
    sUse64bitcaption: String;
    sNoLongerChkUpdates, sCannotGetNewVerList: String;
    sUpdateAlertBox: String;
    OKBtn, YesBtn, NoBtn, CancelBtn: String;
    MainProcess: TAsyncProcess;
    v2xpath: String;
    version: string;
    LangNums: TStringList;
    LangFound: boolean;
    SettingsChanged: boolean;
    ChkVerInterval: Integer;
    HttpErrMsgNames: array [0..16] of string;
    idHttpErrMsgNames: array [0..16] of string;
    procedure Initialize;
    procedure InitAboutBox;
    procedure CheckUpdate(days: PtrInt);
    procedure ChkOtherVxRun;
    procedure LoadSettings(Filename: string);
    function SaveSettings(Typ: TSaveMode): boolean;
    procedure SettingsOnChange(Sender: TObject);
    procedure SettingsOnStateChange(Sender: TObject);
    procedure Translate(LngFile: TBbInifile);
  public

  end;

const
  aProcessors    : array of String = (
                 'libplacebo',
                 'realesrgan',
                 'realcugan',
                 'rife');

  aShaders       : array of String = (
                 'libplacebo-shader',
                 'realesrgan-model',
                 'realcugan-model',
                 'rife-model');

  aShaLibplacebo : array of String = (
                 'anime4k-v4-a',
                 'anime4k-v4-a+a',
                 'anime4k-v4-b',
                 'anime4k-v4-b+b',
                 'anime4k-v4-c',
                 'anime4k-v4-c+a',
                 'anime4k-v4.1-gan');

  aShadRealesrgan: array of String = (
                  'realesr-animevideov3',
                  'realesrgan-plus-anime',
                  'realesrgan-plus');

  aShadRealcugan  : array of String = (
                   'models-nose',
                   'models-pro',
                   'models-se');

  aEncoders       : array of String = (
                   '',
                   'libx264',
                   'libx265',
                   'libsvtav1',
                   'libvpx-vp9');
 ah264profile      : array of String = (
                   'baseline',
                   'main',
                   'high',
                   'high10',
                   'high422',
                   'high444');
  ah264level        : array of String = (
                   '3.0',
                   '3.1',
                   '3.2',
                   '4.0',
                   '4.1',
                   '4.2');
  ah265profile     : array of String = (
                   'main',
                   'mainstillpicture',
                   'main444-8',
                   'main444-intra');
  ah265level       : array of String = (
                   '3.0',
                   '3.1',
                   '3.2',
                   '4.0',
                   '4.1',
                   '4.2',
                   '5.0',
                   '5.1',
                   '5.2',
                   '6.0',
                   '6.1',
                   '6.2');



var
  Fv2xGUI: TFv2xGUI;

implementation

{$R *.lfm}

{ TFv2xGUI }

procedure TFv2xGUI.FormCreate(Sender: TObject);
var
  s: string;
{$IFDEF Linux}
   x: Integer;
{$ENDIF}
begin
  CompileDateTime:= StringToTimeDate({$I %DATE%}+' '+{$I %TIME%}, 'yyyy/mm/dd hh:nn:ss');
  ProgName:= 'MyV2xGUI';
  LangNums := TStringList.Create;
  LangFile:= TBbIniFile.Create(ExtractFilePath(Application.ExeName) + 'lang'+PathDelim+'fr.lng');
  {$IFDEF CPU32}
     OSTarget := '32 bits';
  {$ENDIF}
  {$IFDEF CPU64}
     OSTarget := '64 bits';
  {$ENDIF}
    {$IFDEF Linux}
    OS := 'Linux';
    CurLangStr := GetEnvironmentVariable('LANG');
    x := pos('.', CurLangStr);
    CurLangStr := Copy(CurLangStr, 0, 2);
    //wxbitsrun := 0;
    //OSTarget:= '';
    UserAppsDataPath := GetUserDir;
  {$ENDIF}
  {$IFDEF WINDOWS}
    OS := 'Windows ';
    // get user data folder
    s := ExtractFilePath(ExcludeTrailingPathDelimiter(GetAppConfigDir(False)));
    if Ord(WindowsVersion) < 7 then
      UserAppsDataPath := s                     // NT to XP
    else
    UserAppsDataPath := ExtractFilePath(ExcludeTrailingPathDelimiter(s)) + 'Roaming'; // Vista to W10
    LazGetShortLanguageID(CurLangStr);
    CurLangStr:= GetLanguageID.LanguageCode;
  {$ENDIF}
  version := GetVersionInfo.FileVersion;
  ProgAppDataPath := UserAppsDataPath + PathDelim + ProgName + PathDelim;
  if not DirectoryExists(ProgAppDataPath) then
  begin
    CreateDir(ProgAppDataPath);
  end;
  ConfigFileName:= ProgAppDataPath+'settings.xml';
  LangNums := TStringList.Create;
  Initialized:= false;
end;

procedure TFv2xGUI.FormActivate(Sender: TObject);
begin
   if not Initialized then
  begin
    Initialize;
    Application.ProcessMessages;
    // async call to let icons loading
    Application.QueueAsyncCall(@CheckUpdate, ChkVerInterval);         //second parameter implicitly transtyped to PtrInt,
  end;
end;

procedure TFv2xGUI.Initialize;
var
  winstate: TWindowState;
  i: integer;
begin
  if initialized then exit;
  //Center buttons
  BtnGo.Left:= (Pbuttons.Width-((BtnGo.Width+BtnStop.Width+BtnSettings.Width+
                                 BtnAbout.Width+BtnQuit.Width)+40)) div 2;
  BtnStop.Left:= BtnGo.Left+BtnGo.Width+10;
  BtnSettings.Left:= BtnStop.Left+BtnStop.Width+10;
  BtnAbout.Left:= BtnSettings.Left+BtnSettings.Width+10;
  BtnQuit.Left:= BtnAbout.Left+BtnAbout.Width+10;
  CBTransformChange(self);      // to remove non pertinent boxes for default processor
  CBTransform.Items.Delete(3);  // RIFE not currently implemented
  CBEncoderChange(self);        // update checkboxes
  ChkOtherVxRun;                // Check if anbother instance of vide2x is running
  // Now, main settings
  FSettings.Settings.AppName:= LowerCase(ProgName);
  ConfigFileName:= ProgAppDataPath+'settings.xml';
  FSettings.Settings.LangStr:= CurLangStr;
  LoadSettings(ConfigFileName);
  LangFile:= TBbIniFile.Create(ExtractFilePath(Application.ExeName) + 'lang'+PathDelim+FSettings.Settings.LangStr+'.lng');
  Translate(LangFile);
   // check Vidceo2x path
  v2xpath:= FSettings.Settings.video2xPath;
  if (length(v2xpath)=0) or (not FileExists(v2xpath))   then
  begin
    ShowMessage('video2x.exe non trouvé. Veuillez indiquer son emplacement.');
    OD1.Filter:= 'video2x|video2x.exe';
    if OD1.Execute then
    begin
      v2xpath:= OD1.filename;
      FSettings.Settings.video2xPath:= v2xpath;
      SettingsChanged:= true;
    end;
    OD1.Filter:= '';
    OD1.Filename:='';
  end;

  InitAboutBox;
  // In case of program's first use
  if length(FSettings.Settings.LastVersion)=0 then FSettings.Settings.LastVersion:= version;
  Application.Title:=Caption;
  if (Pos('64', OSVersion.Architecture)>0) and (OsTarget='32 bits') then
    MsgDlg(Caption, sUse64bitcaption, mtInformation,  [mbOK], [OKBtn]);
  Application.ProcessMessages;
  FSettings.Settings.OnChange := @SettingsOnChange;
  FSettings.Settings.OnStateChange := @SettingsOnStateChange;
    // OS version in Settings dialog status line
  FSettings.LStatus.Caption := OSVersion.VerDetail;
  UserPath := GetUserDir;
  Memo1.Text:='';
  Initialized:= true;
end;

procedure TFv2xGUI.InitAboutBox;
var
  IniFile: TBbIniFile;
begin
  // Check inifile with URLs, if not present, then use default
  IniFile:= TBbInifile.Create('mailsinbox.ini');
  AboutBox.ChkVerURL := IniFile.ReadString('urls', 'ChkVerURL','https://api.github.com/repos/bb84000/myv2xgui/releases/latest');
  AboutBox.UrlWebsite:= IniFile.ReadString('urls', 'UrlWebSite','https://www.sdtp.com');
  AboutBox.UrlProgSite:=  IniFile.ReadString('urls', 'UrlProgSite','https://github.com/bb84000/myv2xgui');
  AboutBox.UrlSourceCode:= IniFile.ReadString('urls', 'UrlSourceCode','https://github.com/bb84000/myv2xgui');
  UpdateDlg.ChkVerUrl:=  AboutBox.ChkVerURL;
  //UpdateDlg.UrlInstall:= IniFile.ReadString('urls', 'UrlInstall', 'https://github.com/bb84000/mailsinbox/raw/refs/heads/master/mailsinbox.zip');
  //UpdateDlg.ExeInstall:= IniFile.ReadString('urls', 'ExeInstall', 'InstallMailsInBox.exe');
  ChkVerInterval:= IniFile.ReadInt64('urls', 'ChkVerInterval', 3);
  if Assigned(IniFile) then IniFile.free;
  // Language dependent variables are updated in ModLangue procedure
  AboutBox.Width:= 400; // to have more place for the long product name
  AboutBox.Image1.Picture.LoadFromResourceName(HInstance, 'MAINICON');
  AboutBox.LCopyright.Caption := GetVersionInfo.CompanyName + ' - ' + DateTimeToStr(CompileDateTime);
  AboutBox.LVersion.Caption := 'Version: ' + Version + ' (' + OS + OSTarget + ')';
  AboutBox.LUpdate.Hint := AboutBox.sLastUpdateSearch + ': ' + DateToStr(FSettings.Settings.LastUpdChk);
  AboutBox.Version:= Version;
  AboutBox.ProgName:= ProgName;
  AboutBox.LastUpdate:= FSettings.Settings.LastUpdChk;
  AboutBox.LastVersion:= FSettings.Settings.LastVersion;
  AboutBox.autoUpdate:= true;
 // Populate UpdateBox with proper variables
  UpdateDlg.ProgName:= ProgName;
  UpdateDlg.NewVersion:= false;
  AboutBox.Translate(LangFile);
  UpdateDlg.Translate(LangFile);
end;

procedure TFv2xGUI.CheckUpdate(days: PtrInt);
var
  errmsg: string;
  sNewVer: string;
  CurVer, NewVer: int64;
  alertpos: TPosition;
  alertmsg: string;
begin
  //Dernière recherche il y a plus de 'days' jours ?
  errmsg := '';
  alertmsg:= '';

  if not visible then alertpos:= poDesktopCenter
  else alertpos:= poMainFormCenter;
  if (Trunc(Now)>Trunc(FSettings.Settings.LastUpdChk)+days) and (not FSettings.Settings.NoChkNewVer) then
  begin
     FSettings.Settings.LastUpdChk := Trunc(Now);
     AboutBox.Checked:= true;
     AboutBox.ErrorMessage:='';
     sNewVer:= AboutBox.ChkNewVersion;
     errmsg:= AboutBox.ErrorMessage;
     // Retry if nothing found the first time
     if (length(sNewVer)=0) and (length(errmsg)=0)then
     begin
       Application.ProcessMessages;
       sNewVer:= UpdateDlg.ChkNewVersion(UpdateDlg.ChkVerUrl, errmsg) ;
     end;
     if length(sNewVer)=0 then
     begin
       if length(errmsg)=0 then alertmsg:= sCannotGetNewVerList
       else alertmsg:= TranslateidHttpErrorMsg(errmsg, idHttpErrMsgNames);
       if AlertDlg(Caption,  alertmsg, [OKBtn, CancelBtn, sNoLongerChkUpdates],
                    true, mtError, alertpos)= mrYesToAll then FSettings.Settings.NoChkNewVer:= true;
       exit;
     end;
     // Cannot get new version
     //version:= '0.1.0.0';     //Test version check
     if CompareVersions(sNewVer, version)= Greater then
     begin
       FSettings.Settings.LastVersion:= sNewVer;
       AboutBox.LUpdate.Caption := Format(AboutBox.sUpdateAvailable, [sNewVer]);
       AboutBox.NewVersion:= true;
       UpdateDlg.sNewVer:= sNewVer;
       UpdateDlg.NewVersion:= true;
       {$IFDEF WINDOWS}
       if UpdateDlg.ShowModal = mryes then BtnQuitClick(nil);    // New version install experimental
       {$ELSE}
         AboutBox.ShowModal;
       {$ENDIF}
     end else
     begin
       AboutBox.LUpdate.Caption:= AboutBox.sNoUpdateAvailable;
     end;
     FSettings.Settings.LastUpdChk:= now;
   end else
   begin
    if VersionToInt(FSettings.Settings.LastVersion)>VersionToInt(version) then
    begin
       AboutBox.LUpdate.Caption := Format(AboutBox.sUpdateAvailable, [FSettings.Settings.LastVersion]);
       AboutBox.NewVersion:= true;
    end else
    begin
      AboutBox.LUpdate.Caption:= AboutBox.sNoUpdateAvailable;
      // Already checked the same day
      if Trunc(FSettings.Settings.LastUpdChk) = Trunc(now) then AboutBox.checked:= true;
    end;
  end;
  // AboutBox.Translate(LangFile);

end;

procedure TFv2xGUI.LoadSettings(Filename: string);
var
  winstate: TWindowState;
  i: integer;
begin
  with FSettings do
  begin
   Settings.LoadXMLFile(Filename);
    self.Position:= poDesktopCenter;
    if Settings.SavSizePos then
    try
      WinState := TWindowState(StrToInt('$' + Copy(Settings.WState, 1, 4)));
      self.Top := StrToInt('$' + Copy(Settings.WState, 5, 4));
      self.Left := StrToInt('$' + Copy(Settings.WState, 9, 4));
      //self.Height := StrToInt('$' + Copy(Settings.WState, 13, 4));
      //self.Width := StrToInt('$' + Copy(Settings.WState, 17, 4));
    except
    end;
    // Détermination de la langue (si pas dans settings, langue par défaut)
    if Settings.LangStr = '' then Settings.LangStr := CurLangStr;
    try
      FindAllFiles(LangNums, ExtractFilePath(Application.ExeName) + 'lang', '*.lng', true); //find all language files
      if LangNums.count > 0 then
      begin
        for i:= 0 to LangNums.count-1 do
        begin
          LangFile:= TBbInifile.Create(LangNums.Strings[i]);
          LangNums.Strings[i]:= TrimFileExt(ExtractFileName(LangNums.Strings[i]));
          FSettings.CBLangue.Items.Add(LangFile.ReadString('common', 'Language', 'Inconnu'));
          if LangNums.Strings[i] = Settings.LangStr then LangFound := True;
        end;
      end;
    except
      LangFound := false;
    end;
    // Si la langue n'est pas traduite, alors on passe en Anglais
    if not LangFound then
    begin
      Settings.LangStr := 'en';
    end;
    LangFile:= TBbIniFile.Create(ExtractFilePath(Application.ExeName) + 'lang'+PathDelim+FSettings.Settings.LangStr+'.lng');
    Translate(LangFile);
    SettingsChanged := false;
  end;
end;


function TFv2xGUI.SaveSettings(Typ: TSaveMode): boolean;
begin
  result:= false;
  if (Typ= Setting) or (Typ = All) then
  with FSettings do
  begin
    Settings.WState:= '';
    if self.Top < 0 then self.Top:= 10;
    if self.Left < 0 then self.Left:= 20;
    // Main form size and position
    Settings.WState:= IntToHex(ord(self.WindowState), 4)+IntToHex(self.Top, 4)+
                      IntToHex(self.Left, 4)+IntToHex(self.Height, 4)+IntToHex(self.width, 4);
    Settings.Version:= version;
    settings.SaveToXMLfile(ConfigFileName); ;
    result:= true;
  end;
end;


procedure TFv2xGUI.SettingsOnChange(Sender: TObject);
begin
  SettingsChanged := True;
end;

procedure TFv2xGUI.SettingsOnStateChange(Sender: TObject);
begin
  SettingsChanged := True;
end;

procedure TFv2xGUI.FormClose(Sender: TObject; var CloseAction: TCloseAction);
var
  iniCfg: TBbInifile;
begin
  SaveSettings(all);
end;


procedure TFv2xGUI.FormDestroy(Sender: TObject);
begin
  if assigned(MainProcess) then MainProcess.Free;
  if assigned(LangNums) then LangNums.free;
end;

// C:\PortableApps\Video2x\video2x -i input.mp4 -o output.mkv -w 768 -h 576 -p libplacebo --libplacebo-shader anime4k-v4-a+a --bit-rate 1500000 -e profile=main -e level=4.0

procedure TFv2xGUI.BtnGoClick(Sender: TObject);
var
  Procstr, ShadStr, ShadOption : string;
begin
  if (length(EInFile.text)=0) or (length(EOutFile.text)=0) then
  begin
    memo1.Clear ;
    memo1.Lines.Add('Fichier d''entrée et/ou de sortie vidéo non choisis');
    exit;
  end;
  Procstr:= aProcessors[CBTransform.ItemIndex];
  ShadStr:= aShaders[CBTransform.ItemIndex];
  BtnGo.Enabled:= False;
  BtnStop.Enabled:= True;
  BtnQuit.Enabled:= False;
  BtnSettings.Enabled:= False;
  PMain.Enabled:= False;
  Try
    MainProcess := TAsyncProcess.Create(nil);
    MainProcess.Priority:= ppNormal;
    MainProcess.ShowWindow:= swoNone;
    MainProcess.OnReadData:= @MainProcessReadData;
    MainProcess.OnTerminate:=@MainProcessTerminate;
    MainProcess.Executable := v2xpath;
    MainProcess.Parameters.Add('-i');
    MainProcess.Parameters.Add('"'+EInFile.Text+'"');
    MainProcess.Parameters.Add('-o');
    MainProcess.Parameters.Add('"'+EOutFile.Text+'"');
    MainProcess.Parameters.Add('-c');
    MainProcess.Parameters.Add(aEncoders[CBEncoder.ItemIndex]);
    Case CBTransform.ItemIndex of
      0: begin
        ShadOption:= aShaLibplacebo[CBShader.ItemIndex];
        MainProcess.Parameters.Add('-w');
        MainProcess.Parameters.Add(InttoStr(SEWidth.Value)); //'768');
        MainProcess.Parameters.Add('-h');
        MainProcess.Parameters.Add(InttoStr(SEHeight.Value));//'576');
      end;
      1: begin
        ShadOption:= aShadRealesrgan[CBShader.ItemIndex];
        MainProcess.Parameters.Add('-s');
        MainProcess.Parameters.Add(InttoStr(SEScaling.Value));
      end;
      2: begin
        ShadOption:= aShadRealcugan[CBShader.ItemIndex];
        MainProcess.Parameters.Add('-s');
        MainProcess.Parameters.Add(InttoStr(SEScaling.Value));
        MainProcess.Parameters.Add('--realcugan-threads');
        MainProcess.Parameters.Add(InttoStr(SEThreads.Value));
      end;
    end;
    MainProcess.Parameters.Add('-p');
    MainProcess.Parameters.Add(ProcStr);
    MainProcess.Parameters.Add('--'+ShadStr);
    MainProcess.Parameters.Add(ShadOption);
    MainProcess.Parameters.Add('--bit-rate');
    MainProcess.Parameters.Add(InttoStr(SEBitrate.Value*1000));
    if CBEncoder.ItemIndex in [1..2] then           // H264 and h265
    begin
      MainProcess.Parameters.Add('-e');
      MainProcess.Parameters.Add('profile='+CBProfile.Items[CBProfile.ItemIndex]);
      end;
    if CBEncoder.ItemIndex = 1 then                  //H264
    begin
      MainProcess.Parameters.Add('-e');
      MainProcess.Parameters.Add('level='+CBLevel.Items[CBLevel.ItemIndex]);
    end;

    MainProcess.Options := [poUsePipes, poNoConsole, poStderrToOutPut];
    MainProcess.Execute;
  except
  end;
end;

procedure TFv2xGUI.BtnAboutClick(Sender: TObject);
begin
  AboutBox.ShowModal ;
end;

procedure TFv2xGUI.BtnQuitClick(Sender: TObject);
begin
  Close;
end;

procedure TFv2xGUI.BtnStopClick(Sender: TObject);
begin
  MainProcess.Terminate(0);
  BtnGo.Enabled:= True;
  BtnSettings.Enabled:= True;
  BtnStop.Enabled:= False;;
end;

procedure TFv2xGUI.BtnSettingsClick(Sender: TObject);
var
   i, oldlng: Integer;
begin
  With FSettings do
  begin
    Evideo2xPath.Text:= Settings.video2xPath ;
    CBSavePos.Checked:= Settings.SavSizePos;
    CBNoChkNewVer.Checked:= Settings.NoChkNewVer;
    CBLangue.ItemIndex := LangNums.IndexOf(Settings.LangStr);
    oldlng := CBLangue.ItemIndex;
    if ShowModal = mrOK then
    begin
      Settings.SavSizePos := CBSavePos.Checked;
      Settings.NoChkNewVer := CBNoChkNewVer.Checked;
      Settings.LangStr := LangNums.Strings[CBLangue.ItemIndex];
      if (CBLangue.ItemIndex<>oldlng) then
      begin
        LangFile:= TBbIniFile.Create(ExtractFilePath(Application.ExeName) + 'lang'+PathDelim+Settings.LangStr+'.lng');
        self.Translate(LangFile);
      end;
    end;
  end;
end;

procedure TFv2xGUI.CBEncoderChange(Sender: TObject);
var
  i: Integer;
begin
  LProfil.Visible:= True;
  CBProfile.Visible:= True;
  LLevel.Visible:= True;
  CBLevel.Visible:= True;
  CBProfile.Items.Clear;
  Case CBEncoder.ItemIndex of
    0: begin                              // Default
      LProfil.Visible:= False;
      CBProfile.Visible:= False;
      LLevel.Visible:= False;
      CBLevel.Visible:= False;
    end;
    1: begin                              // H264
      for i:=0 to length(ah264profile)-1 do
         CBProfile.Items[i]:= ah264profile[i];
      CBProfile.ItemIndex:= 1;            // Main
      for i:=0 to length(ah264level)-1 do
        CBLevel.Items[i]:= ah264level[i];
      CBLevel.ItemIndex:= 1;            // 3.1
    end;
    2: begin                              // H265
      LProfil.Visible:= False;
      CBProfile.Visible:= False;
      LLevel.Visible:= False;             // Level dont work
      CBLevel.Visible:= False;
    end;
    3: begin
      LProfil.Visible:= False;
      CBProfile.Visible:= False;
      LLevel.Visible:= False;
      CBLevel.Visible:= False;                                               //Vp9
      end;
  end;
end;

procedure TFv2xGUI.CBProfileChange(Sender: TObject);
begin

end;



procedure TFv2xGUI.CBTransformChange(Sender: TObject);
var
  i: Integer;
begin
  CBShader.Items.Clear;
  CBShader.Text:='';
  LScaling.visible:= false;
  LScaling.Left:= LWidth.Left;     // Déplace à la place de Width
  LScaling.Top:= LWidth.Top;
  SEScaling.visible:= false;
  SEScaling.Left:= SEWidth.Left;
  SEScaling.Top:= SEWidth.Top;
  SEWidth.Visible:= false;
  LWidth.visible:= false;
  SEHeight.Visible:= False;
  LHeight.Visible:= False;
  LNoise.Visible:= False;
  SENoise.Visible:= False;
  LNoise.Top:= LHeight.Top;
  LNoise.Left:= LHeight.Left;
  SENoise.Visible:= False;
  SENoise.Top:= SEHeight.Top;
  SENoise.Left:= SEHeight.Left;
  LThreads.Visible:= False;
  SEThreads.Visible:= False;
  LSynchro.Visible:= False;
  SESynchro.Visible:= False;
   Case CBTransform.Itemindex of
    0: begin                                  //libplacebo
      SEWidth.visible:= True;
      LWidth.visible:= True;
      SEHeight.visible:= True;
      LHeight.visible:= True;
      for i:= 0 to length(aShaLibplacebo)-1 do
      CBShader.Items.Add(aShaLibplacebo[i]);
    end;
    1: begin                                  //RealEsrgan
      SEScaling.Visible:= True;
      LScaling.visible:= True;
      for i:= 0 to length(aShadRealesrgan)-1 do
      CBShader.Items.Add(aShadRealesrgan[i]);
    end;
    2: begin                                   //Realcugan
      SEScaling.Visible:= True;
      LScaling.visible:= True;
      SENoise.Visible:= True;
      LNoise.Visible:= True;
      LThreads.Visible:= True;
      SEThreads.Visible:= True;
      LSynchro.Visible:= True;
      SESynchro.Visible:= True;
      for i:= 0 to length(aShadRealcugan)-1 do
      CBShader.Items.Add(aShadRealcugan[i]);
    end;

  end;
  CBShader.ItemIndex:=0;
end;

procedure TFv2xGUI.FileEnter(Sender: TObject);
begin
  // Enable go button only if infile exists and outfile selected
  if (length(EInFile.text)*length(EOutFile.Text) > 0) and
             FileExists (EInFile.text) then
             BtnGo.Enabled:= true else BtnGo.Enabled:= False;
end;

procedure TFv2xGUI.FormDropFiles(Sender: TObject;
  const FileNames: array of string);
var
  ClientPt: TPoint;
begin
  if Length(FileNames) = 0 then Exit;
  // Position de la souris convertie dans le repère de la Form
  ClientPt := ScreenToClient(Mouse.CursorPos);
  if PtInRect(EInFile.BoundsRect, ClientPt) then
  begin
    EInFile.Text := FileNames[0]
   end else
   if PtInRect(EOutFile.BoundsRect, ClientPt) then
   begin
     EOutFile.Text := FileNames[0];
   end;
end;

procedure TFv2xGUI.MainProcessReadData(Sender: TObject);
begin
  if Sender is TAsyncProcess then
  begin
    Memo1.Lines.LoadFromStream(TAsyncProcess(Sender).Output);
    Memo1.SelStart := Length(memo1.Text);
  end;

end;

procedure TFv2xGUI.MainProcessTerminate(Sender: TObject);
begin
    Memo1.Lines.Add('Opération terminée');
    Memo1.SelStart := Length(memo1.Text);
    BtnGo.Enabled:= True;
    BtnSettings.Enabled:= True;
    BtnStop.Enabled:= False;
    BtnQuit.Enabled:= True;
    PMain.Enabled:= True;
end;

procedure TFv2xGUI.Memo1Change(Sender: TObject);
begin

end;

procedure TFv2xGUI.SBtnInClick(Sender: TObject);
begin
 // openFileDialog.Filter = "Images (*.jpg;*.png)|*.jpg;*.png|Tous les fichiers (*.*)|*.*";

  OD1.Filter:= 'Video files (*.mp4,*.mkv,*.ts,...)|*.ts;*.mp4;*.mkv;*.mov;*.avi|Tous les fichiers (*.*)|*.*';
  if OD1.Execute then
     EInFile.Text:= OD1.FileName;
end;

procedure TFv2xGUI.SBtnOutClick(Sender: TObject);
begin
  if SD1.Execute then
    EoutFile.Text:= SD1.FileName;
end;

procedure TFv2xGUI.SENoiseChange(Sender: TObject);
begin
////
end;



procedure TFv2xGUI.ChkOtherVxRun;     // Windows only
var
  hProcessSnap: THandle;
  pe32: PROCESSENTRY32;
  AHandle: Thandle;
begin
  // Take a snapshot of all processes
  hProcessSnap:= CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0);
  if hProcessSnap = INVALID_HANDLE_VALUE then exit;
  pe32.dwSize:= sizeof(PROCESSENTRY32);
  // Retrieve information about the first process
  if (Process32First(hProcessSnap, pe32))then
  begin
    while Process32Next(hProcessSnap, pe32) do
    begin
      //memo1.lines.add('Process ID: '+InttoStr(pe32.th32ProcessID)+'Executable Name: '+pe32.szExeFile);
      if UpperCase(pe32.szExeFile)='VIDEO2X.EXE' then
      begin
        Memo1.lines.Add('Une autre instance de Video2X est en cours d''exécution');
        if MessageDlg('Information', 'Une autre instance de Video2X est en cours d''exécution'+sLineBreak+
                                     'Cela risque de ralenbtir le traitement envisagé.'+sLineBreak+
                                     'Voulez-vous la fermer maintenant ?', mtInformation, [mbYes, mbNo], 0) = mrYes then
         begin
         Try    //trying to get access to process
            AHandle := OpenProcess (PROCESS_ALL_ACCESS,False,pe32.th32ProcessID); //uses windows
            if AHandle = 0 then
            begin
               Memo1.lines.add('Impossible de fermer l''autre instance de Video2x');
              exit;
            end;
            // try to kill th eprocess (in a nasty way)
            if TerminateProcess(AHandle,255) then
            begin
              Memo1.lines.add('La précéédente instance de video2x a été arrêtée.');
            end else
            begin
              Memo1.lines.add('Impossible de fermer l''autre instance de Video2x');
              exit;
            end;
          Finally
            CloseHandle(AHandle);
          end;
        end;

        break;
      end;
    end;
  end;
  hProcessSnap:= 0;
end;

procedure TFv2xGUI.Translate(LngFile: TBbInifile);
var
  prgName: String;
begin
  If Assigned(lngFile) then
  With LngFile do
  begin
    prgName:= ReadString('common', 'ProgName', 'Erreur');
    if prgName<>ProgName then ShowMessage(ReadString('common', 'ProgErr',
                         'Fichier de langue erroné. Réinstallez le programme'));
    OsVersion.Translate(LngFile);
     // general strings
    //sRetConfBack:= ReadString('main','RetConfBack','Recharge la dernière configuration sauvegardée');
    //sCreNewConf:= ReadString('main','CreNewConf','Création d''une nouvelle configuration');
    //sLoadConf:= ReadString('main','LoadConf','Chargement de la configuration');
    OKBtn:= ReadString('common', 'OKBtn','OK');
    YesBtn:= ReadString('common','YesBtn','Oui');
    NoBtn:= ReadString('common','NoBtn','Non');
    CancelBtn:= ReadString('common','CancelBtn','Annuler');
    //Main Form  & components captions
    Caption:= ReadString('main','Caption','MyV2XGUI');
    sUse64bitcaption:= ReadString('main','sUse64bitcaption', 'Utilisez la version 64 bits de ce programme');
    sNoLongerChkUpdates:= ReadString('main','sNoLongerChkUpdates', 'Ne plus rechercher de mise à jour');
    sUpdateAlertBox:= ReadString('main','sUpdateAlertBox', 'Version actuelle: %sUne nouvelle version %s est disponible');
    sCannotGetNewVerList:= ReadString('main','sCannotGetNewVerList', 'Liste des nouvelles versions indisponible');
    LInFile.Caption:= ReadString('main','LInFile.Caption', 'Fichier d''entrée');
    LOutFile.Caption:= ReadString('main','LOutFile.Caption', 'Fichier de sortie');
    LTransform.Caption:= ReadString('main','LTransform.Caption','Traitement');
    LShader.Caption:=  ReadString('main','LShader.Caption','Shader');
    LWidth.Caption:= ReadString('main','LWidth.Caption','Largeur');
    LHeight.Caption:= ReadString('main','LHeight.Caption','Hauteur');
    LBitrate.Caption:= ReadString('main','LBitrate.Caption','Débit (Kb/s)');
    LScaling.Caption:= ReadString('main','LScaling.Caption','Mise à l''échelle');
    LProfil.Caption:= ReadString('main','LProfil.Caption','Profil');
    LLevel.Caption:=  ReadString('main','LLevel.Caption','Niveau');
    LNoise.Caption:= ReadString('main','LNoise.Caption','Niveau de bruit');
    LThreads.Caption:= ReadString('main','LThreads.Caption','Threads');
    LSynchro.Caption:= ReadString('main','LSynchro.Caption','Décal. synchro');
    BtnGo.Caption:= ReadString('main','BtnGo.Caption','Démarrer');
    BtnStop.Caption:= ReadString('main','BtnStop.Caption','Arrêter');
    BtnSettings.Caption:= ReadString('main','BtnSettings.Caption','Configuration');
    BtnAbout.Caption:= ReadString('main','BtnAbout.Caption', 'A propos');;
    BtnQuit.Caption:= ReadString('main','BtnQuit.Caption','Quitter');

    //Settings
    FSettings.Translate(LngFile);
    FSettings.Lstatus.Caption:= OSVersion.VerDetail;

    // About box
    AboutBox.LVersion.Hint:= OSVersion.VerDetail;
    AboutBox.Translate(LngFile);

    // UpdateDlg
    UpdateDlg.Translate (LangFile);

    // Alert
    sUpdateAlertBox:=ReadString('main','UpdateAlertBox','Version actuelle: %sUne nouvelle version %s est disponible. Cliquer pour la télécharger');
    sNoLongerChkUpdates:=ReadString('main','NoLongerChkUpdates','Ne plus rechercher les mises à jour');

    // indy Error messages
    idHttpErrMsgNames[0]:= ReadString('idHttpErr','idSSLLibraryNotFound','Bibliothèque SSL introuvable');
    idHttpErrMsgNames[1]:= ReadString('idHttpErr','IdUnknownProtocol', 'Protocole inconnu');
    idHttpErrMsgNames[2]:= ReadString('idHttpErr','IdHostNotFound', 'Hôte non trouvé');
    idHttpErrMsgNames[3]:= ReadString('idHttpErr','idHTTP302','Page redirigée provisoirement (302)');
    idHttpErrMsgNames[10]:= ReadString('idHttpErr','IdUnknownError', 'Erreur inconnue: %s');

    // No longer valid. Error codes are not yet translated  (version 1.0.6.2)
    // HTTP Error messages
    HttpErrMsgNames[0] := ReadString('HttpErr','SErrInvalidProtocol','Protocole "%s" invalide');
    HttpErrMsgNames[1] := ReadString('HttpErr','SErrReadingSocket','Erreur de lecture des données à partir du socket');
    HttpErrMsgNames[2] := ReadString('HttpErr','SErrInvalidProtocolVersion','Version de protocole invalide en réponse: %s');
    HttpErrMsgNames[3] := ReadString('HttpErr','SErrInvalidStatusCode','Code de statut de réponse invalide: %s');
    HttpErrMsgNames[4] := ReadString('HttpErr','SErrUnexpectedResponse','Code de statut de réponse non prévu: %s');
    HttpErrMsgNames[5] := ReadString('HttpErr','SErrChunkTooBig','Bloc trop grand');
    HttpErrMsgNames[6] := ReadString('HttpErr','SErrChunkLineEndMissing','Fin de ligne du bloc manquante');
    HttpErrMsgNames[7] := ReadString('HttpErr','SErrMaxRedirectsReached','Nombre maximum de redirections atteint: %s');
    // Socket error messages
    HttpErrMsgNames[8] := ReadString('HttpErr','strHostNotFound','Résolution du nom d''hôte pour "%s" impossible.');
    HttpErrMsgNames[9] := ReadString('HttpErr','strSocketCreationFailed','Echec de la création du socket: %s');
    HttpErrMsgNames[10] := ReadString('HttpErr','strSocketBindFailed','Echec de liaison du socket: %s');
    HttpErrMsgNames[11] := ReadString('HttpErr','strSocketListenFailed','Echec de l''écoute sur le port n° %s, erreur %s');
    HttpErrMsgNames[12]:=ReadString('HttpErr','strSocketConnectFailed','Echec de la connexion à %s');
    HttpErrMsgNames[13]:=ReadString('HttpErr','strSocketAcceptFailed','Connexion refusée d''un client sur le socket: %s, erreur %s');
    HttpErrMsgNames[14]:=ReadString('HttpErr','strSocketAcceptWouldBlock','La connexion pourrait bloquer le socket: %s');
    HttpErrMsgNames[15]:=ReadString('HttpErr','strSocketIOTimeOut','Impossible de fixer le timeout E/S à %s');
    HttpErrMsgNames[16]:=ReadString('HttpErr','strErrNoStream','Flux du socket non assigné');


  end;

end;

end.

