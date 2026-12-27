unit READBMP;
{ Isolated source reconstruction probe, not the production Graphics unit.
  Original private bodies and metadata-backed field layouts are retained.
  Probe class names and canvas list allocation do not claim original ownership. }
{$F+}
interface
uses WinTypes, Classes, Graphics;
type
  TInternalImage = class
    FRefCount: Integer;
    FMemoryImage: TMemoryStream;
    procedure FreeHandle; virtual; abstract;
    procedure Reference;
    procedure Release;
  end;
  TBitmapImage = class(TInternalImage)
    FHandle: HBitmap;
    FPalette: HPalette;
    FWidth, FHeight: Integer;
    FMonochrome: Boolean;
    FReserved: Byte;
    procedure FreeHandle; override;
  end;
  TBitmapReadProbe = class;
  { Non-owning view of metadata-backed TCanvas.FHandle at offset 4. }
  PCanvasHandleView = ^TCanvasHandleView;
  TCanvasHandleView = packed record
    ClassPointer: Pointer;
    Handle: HDC;
  end;
  TBitmapCanvasAccess = class(TCanvas)
  public
    { Field roles and offsets proved by native users; original spellings unknown. }
    FBitmap: TBitmapReadProbe;
    SavedBitmap: HBitmap;
    SavedPalette: HPalette;
    procedure FreeContext;
  end;
  TBitmapReadProbe = class(TGraphic)
    FImage: TBitmapImage;
    FCanvas: TCanvas;
    procedure FreeContext;
    procedure NewImage(NewHandle: HBitmap; NewPalette: HPalette;
      NewWidth, NewHeight: Integer; NewMonochrome: Boolean;
      NewMemoryImage: TMemoryStream);
    procedure ReadStream(ImageSize: LongInt; Stream: TStream);
  end;
var BitmapCanvasList: TList;
implementation
uses SysUtils, WinProcs;
{$F-}
procedure InvalidGraphic(Ident: Word);
begin
  raise EInvalidGraphic.Create(LoadStr(Ident));
end;
procedure InvalidBitmap;
begin
  InvalidGraphic($F019);
end;
{$F+}
{$F-}
procedure DeselectBitmap(Bitmap: HBitmap);
var I: Integer;
begin
  for I := BitmapCanvasList.Count - 1 downto 0 do
  begin
    with TBitmapCanvasAccess(BitmapCanvasList[I]) do
      if (FBitmap <> nil) and (FBitmap.FImage.FHandle = Bitmap) then
        FreeContext;
  end;
end;
{$F+}
procedure TBitmapCanvasAccess.FreeContext;
var SavedDC: HDC;
begin
  if PCanvasHandleView(Self)^.Handle <> 0 then
  begin
    if SavedBitmap <> 0 then SelectObject(PCanvasHandleView(Self)^.Handle, SavedBitmap);
    if SavedPalette <> 0 then SelectPalette(PCanvasHandleView(Self)^.Handle, SavedPalette, True);
    SavedDC := PCanvasHandleView(Self)^.Handle;
    Handle := 0;
    DeleteDC(SavedDC);
    BitmapCanvasList.Remove(Self);
  end;
end;
procedure TInternalImage.Reference;
begin
  Inc(FRefCount);
end;
procedure TInternalImage.Release;
begin
  if Self <> nil then
  begin
    Dec(FRefCount);
    if FRefCount = 0 then
    begin
      FMemoryImage.Free;
      FreeHandle;
      Free;
    end;
  end;
end;
procedure TBitmapImage.FreeHandle;
begin
  if FHandle <> 0 then
  begin
    DeselectBitmap(FHandle);
    DeleteObject(FHandle);
  end;
  if FPalette <> 0 then DeleteObject(FPalette);
  FHandle := 0;
  FPalette := 0;
end;
procedure TBitmapReadProbe.FreeContext;
begin
  if FCanvas <> nil then TBitmapCanvasAccess(FCanvas).FreeContext;
end;
procedure TBitmapReadProbe.NewImage;
var
  Image: TBitmapImage;
begin
  Image := TBitmapImage.Create;
  try
    Image.FHandle := NewHandle;
    Image.FPalette := NewPalette;
    Image.FWidth := NewWidth;
    Image.FHeight := NewHeight;
    Image.FMonochrome := NewMonochrome;
    Image.FMemoryImage := NewMemoryImage;
  except
    Image.Free;
    raise;
  end;
  FImage.Release;
  FImage := Image;
  FImage.Reference;
end;
procedure TBitmapReadProbe.ReadStream;
var
  FileHeader: TBitmapFileHeader;
  CoreHeader: TBitmapCoreHeader;
  InfoHeader: TBitmapInfoHeader;
  MemoryStream: TMemoryStream;
  Width, Height: Integer;
  Monochrome: Boolean;
  SavedPosition: LongInt;
begin
  FreeContext;
  if ImageSize = 0 then
    NewImage(0, 0, 0, 0, False, nil)
  else
  begin
    MemoryStream := TMemoryStream.Create;
    try
      SavedPosition := Stream.Position;
      Stream.ReadBuffer(FileHeader, SizeOf(FileHeader));
      Stream.Seek(-SizeOf(FileHeader), 1);
      ImageSize := FileHeader.bfSize;
      MemoryStream.SetSize(ImageSize);
      Stream.ReadBuffer(MemoryStream.Memory^, ImageSize);
      MemoryStream.Read(FileHeader, SizeOf(FileHeader));
      if FileHeader.bfType <> $4D42 then InvalidBitmap;
      MemoryStream.Read(ImageSize, SizeOf(ImageSize));
      MemoryStream.Seek(-SizeOf(ImageSize), 1);
      if ImageSize = SizeOf(CoreHeader) then
      begin
        MemoryStream.Read(CoreHeader, SizeOf(CoreHeader));
        Height := CoreHeader.bcHeight;
        Width := CoreHeader.bcWidth;
        Monochrome := (CoreHeader.bcPlanes = 1) and (CoreHeader.bcBitCount = 1);
      end
      else if ImageSize = SizeOf(InfoHeader) then
      begin
        MemoryStream.Read(InfoHeader, SizeOf(InfoHeader));
        Height := InfoHeader.biHeight;
        Width := InfoHeader.biWidth;
        Monochrome := (InfoHeader.biPlanes = 1) and (InfoHeader.biBitCount = 1);
      end
      else InvalidBitmap;
      MemoryStream.Position := 0;
      Stream.Seek(SavedPosition + FileHeader.bfSize, 0);
      NewImage(0, 0, Width, Height, Monochrome, MemoryStream);
    except
      MemoryStream.Free;
      raise;
    end;
  end;
end;
end.
