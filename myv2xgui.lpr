program myv2xgui;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}{$IFDEF UseCThreads}
  cthreads,
  {$ENDIF}{$ENDIF}
  Interfaces, // this includes the LCL widgetset
  Forms, myv2xGUI1, Settings1, lazbbUpdateDlg;

{$R *.res}

begin
  RequireDerivedFormResource:=True;
  Application.Scaled:=True;
  Application.Initialize;
  Application.CreateForm(TFv2xGUI, Fv2xGUI);
  Application.CreateForm(TFSettings, FSettings);
  Application.Run;
end.

