unit Credit;
{ Reconstructed scaffold, holiday.exe code segment 6 (16269 bytes).
  This is form unit for TCreditform; the original kept its forms inside the segment's own  unit
  (docs/tree.md).
  Evidence: form TCreditform, 1 components.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Known close-handler bodies are recovered;
  other method bodies remain stubs. }
{$F+}
interface

uses ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, GFX, DATEN, UIBASE;

type
  TCreditCloseButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;

procedure ShowCredits(var Window);
procedure CloseCredits(P: Pointer);


type
  TCreditform = class(TForm)
    Bild: TImage;
  private
    { shortcut: opaque private storage; name fields as accesses are recovered. }
    UnrecoveredState: array[0..567] of Byte;
  published
    procedure BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  end;

{$I CREDIT.INC}

implementation

{$IFDEF ENGLISH}
uses WINPROCS, WINTYPES, WASNUN, INFOBOXU, KOMPASS, LADEN, OPTIONEN, ANIM, OBJEKT, MAP;
{$ELSE}
uses WinProcs, WinTypes, INFOBOXU, KOMPASS, LADEN, OPTIONEN, WASNUN, OBJEKT, MAP;
{$ENDIF}


{ ADDRESS: MAIN 0x00063c0f }
procedure TCreditCloseButton.Activate;
begin
  CloseCredits(@PByteValue(MAP.MapWorkspacePointers[MAP.CreditWindowSlot])^);
end;

{ ADDRESS: MAIN 0x00063c42 }
procedure ShowCredits(var Window);
type
  TCreditWindowStateView = packed record
    Pad0: array[0..$17B] of Byte;
    Image: TImage;
    BackgroundBitmap, ButtonBitmap, PressedButtonBitmap: Graphics.TBitmap;
    CloseButton, CornerCloseButton: TCreditCloseButton;
  end;
  PCreditCaptionView = ^TCreditCaptionView;
  TCreditCaptionView = packed record Pad0: array[0..$CFF] of Byte; Caption: String; end;
  PAssetPathString = ^String;
const
  CreditWindowSizeCheck = 1 div Ord(SizeOf(TCreditWindowStateView) = $3B8);

var Credit:TCreditWindowStateView absolute Window;
begin
  Credit.BackgroundBitmap := Graphics.TBitmap.Create;
  Credit.ButtonBitmap := Graphics.TBitmap.Create;
  Credit.PressedButtonBitmap := Graphics.TBitmap.Create;
{$IFDEF ENGLISH}
  Credit.BackgroundBitmap.LoadFromFile(MAP.UpgradeDirectoryPath + 'credits.bmp');
{$ELSE}
  Credit.BackgroundBitmap.LoadFromFile(MAP.BitmapDirectory + 'credits.bmp');
{$ENDIF}
  Credit.ButtonBitmap.LoadFromFile(MAP.BitmapDirectory + 'stkn.bmp');
  Credit.PressedButtonBitmap.LoadFromFile(MAP.BitmapDirectory + 'stknpr.bmp');
  PNativeCreditCloseButton(@Credit.CloseButton)^.Initialize(
    @Credit.ButtonBitmap, @Credit.PressedButtonBitmap,
    PCreditCaptionView(PPointerSlot(@MAP.Pad734E)^)^.Caption, 9, $F8, $1C4, $90, $16);
  PNativeCreditCloseButton(@Credit.CornerCloseButton)^.Initialize(
    @MAP.ShutdownObjects[0], @MAP.ShutdownObjects[1], '', 9, 0, 0, $10, $10);
  Credit.Image.Height := 480;
  Credit.Image.Width := 640;
  Credit.Image.Top := 0;
  Credit.Image.Left := 0;
  Credit.Image.Canvas.Draw(0, 0, Credit.BackgroundBitmap);
  TForm(@Window).Height := 480;
  TForm(@Window).Width := 640;
  TForm(@Window).Top := (Integer(MAP.DisplayHeight) - 480) div 2;
  TForm(@Window).Left := (Integer(MAP.DisplayWidth) - 640) div 2;
  Credit.CornerCloseButton.Enable(Pointer(Credit.Image));
  TControl(PPointerSlot(@MAP.OptionsFormSlot.FormPtr)^).Enabled := False;
  TForm(@Window).Show;
end;

{ ADDRESS: MAIN 0x00063e6f }
procedure CloseCredits;
begin
  TCreditform(P).Hide;
  TControl(PPointerSlot(@MAP.OptionsFormSlot.FormPtr)^).Enabled := True;
  TObject(PPointerSlot(@TCreditform(P).UnrecoveredState[0])^).Free;
  TObject(PPointerSlot(@TCreditform(P).UnrecoveredState[4])^).Free;
  TObject(PPointerSlot(@TCreditform(P).UnrecoveredState[8])^).Free;
  TCreditform(P).Close;
end;

{ ADDRESS: MAIN 0x00063ec4 }
procedure TCreditform.BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if OPTIONEN.PControlDispatchView(@PCreditMouseDownView(Self)^.CornerCloseButton)^.HandleMouseDown(X, Y,
    PCreditMouseDownView(Self)^.Image) or
     OPTIONEN.PControlDispatchView(@PCreditMouseDownView(Self)^.CloseButton)^.HandleMouseDown(X, Y,
    PCreditMouseDownView(Self)^.Image) then
    Bild.Refresh;
end;

{ ADDRESS: MAIN 0x00063f22 }
procedure TCreditform.BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if OPTIONEN.PControlDispatchView(@PCreditMouseUpView(Self)^.CornerCloseButton)^.HandleMouseUp(X, Y,
    PCreditMouseUpView(Self)^.Image) or
     OPTIONEN.PControlDispatchView(@PCreditMouseUpView(Self)^.CloseButton)^.HandleMouseUp(X, Y,
    PCreditMouseUpView(Self)^.Image) then
    Bild.Refresh;
end;

{ ADDRESS: MAIN 0x00063f80 }
procedure TCreditform.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;
end.
