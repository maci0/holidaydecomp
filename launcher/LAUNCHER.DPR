program LAUNCHER;

uses
  Windows,
  Forms,
  ASSETS in 'ASSETS.PAS',
  PAINT in 'PAINT.PAS',
  FLAT in 'FLAT.PAS',
  GAMES in 'GAMES.PAS',
  LOBBY in 'LOBBY.PAS',
  TUNNEL in 'TUNNEL.PAS',
  WORK in 'WORK.PAS',
  MAINWIN in 'MAINWIN.PAS';

{$R LAUNCHER.RES}

var
  MainForm: TMainForm;

begin
  Application.Initialize;
  Application.Title := 'Holiday Island';
  Application.CreateForm(TMainForm, MainForm);
  { Only the main window belongs in the taskbar and the window switcher. Wine shows the application's window again. }
  SetWindowLong(Application.Handle, GWL_EXSTYLE,
    GetWindowLong(Application.Handle, GWL_EXSTYLE) and not WS_EX_APPWINDOW or WS_EX_TOOLWINDOW);
  ShowWindow(Application.Handle, SW_HIDE);
  Application.Run;
end.
