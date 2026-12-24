program LAUNCHER;

uses
  Windows,
  Forms,
  ASSETS in 'ASSETS.PAS',
  FLAT in 'FLAT.PAS',
  GAMES in 'GAMES.PAS',
  LOBBY in 'LOBBY.PAS',
  TUNNEL in 'TUNNEL.PAS',
  MAINWIN in 'MAINWIN.PAS';

{$R LAUNCHER.RES}

var
  MainForm: TMainForm;

begin
  Application.Initialize;
  Application.Title := 'Holiday Island';
  Application.CreateForm(TMainForm, MainForm);
  ShowWindow(Application.Handle, SW_HIDE); { the main window has its own taskbar button }
  Application.Run;
end.
