{*******************************************************}
{                                                       }
{       Delphi Visual Component Library                 }
{                                                       }
{       Copyright (c) 1995 Borland International        }
{                                                       }
{*******************************************************}

{ Reconstructed SDK provider. Unlinked declarations may retain empty bodies. }
unit Graphics;

{$P+,S-,W-,R-}
{$C PRELOAD}

interface

uses WinTypes, WinProcs, SysUtils, Classes;

{ Graphics Objects }

type
  TColor = -(COLOR_ENDCOLORS + 1)..$2FFFFFF;

const
  clScrollBar = TColor(-COLOR_SCROLLBAR - 1);
  clBackground = TColor(-COLOR_BACKGROUND - 1);
  clActiveCaption = TColor(-COLOR_ACTIVECAPTION - 1);
  clInactiveCaption = TColor(-COLOR_INACTIVECAPTION - 1);
  clMenu = TColor(-COLOR_MENU - 1);
  clWindow = TColor(-COLOR_WINDOW - 1);
  clWindowFrame = TColor(-COLOR_WINDOWFRAME - 1);
  clMenuText = TColor(-COLOR_MENUTEXT - 1);
  clWindowText = TColor(-COLOR_WINDOWTEXT - 1);
  clCaptionText = TColor(-COLOR_CAPTIONTEXT - 1);
  clActiveBorder = TColor(-COLOR_ACTIVEBORDER - 1);
  clInactiveBorder = TColor(-COLOR_INACTIVEBORDER - 1);
  clAppWorkSpace = TColor(-COLOR_APPWORKSPACE - 1);
  clHighlight = TColor(-COLOR_HIGHLIGHT - 1);
  clHighlightText = TColor(-COLOR_HIGHLIGHTTEXT - 1);
  clBtnFace = TColor(-COLOR_BTNFACE - 1);
  clBtnShadow = TColor(-COLOR_BTNSHADOW - 1);
  clGrayText = TColor(-COLOR_GRAYTEXT - 1);
  clBtnText = TColor(-COLOR_BTNTEXT - 1);
  clInactiveCaptionText = TColor(-COLOR_INACTIVECAPTIONTEXT - 1);
  clBtnHighlight = TColor(-COLOR_BTNHIGHLIGHT - 1);

  clBlack = TColor($000000);
  clMaroon = TColor($000080);
  clGreen = TColor($008000);
  clOlive = TColor($008080);
  clNavy = TColor($800000);
  clPurple = TColor($800080);
  clTeal = TColor($808000);
  clGray = TColor($808080);
  clSilver = TColor($C0C0C0);
  clRed = TColor($0000FF);
  clLime = TColor($00FF00);
  clYellow = TColor($00FFFF);
  clBlue = TColor($FF0000);
  clFuchsia = TColor($FF00FF);
  clAqua = TColor($FFFF00);
  clLtGray = TColor($C0C0C0);
  clDkGray = TColor($808080);
  clWhite = TColor($FFFFFF);

const
  cmBlackness = BLACKNESS;
  cmDstInvert = DSTINVERT;
  cmMergeCopy = MERGECOPY;
  cmMergePaint = MERGEPAINT;
  cmNotSrcCopy = NOTSRCCOPY;
  cmNotSrcErase = NOTSRCERASE;
  cmPatCopy = PATCOPY;
  cmPatInvert = PATINVERT;
  cmPatPaint = PATPAINT;
  cmSrcAnd = SRCAND;
  cmSrcCopy = SRCCOPY;
  cmSrcErase = SRCERASE;
  cmSrcInvert = SRCINVERT;
  cmSrcPaint = SRCPAINT;
  cmWhiteness = WHITENESS;

type
  HMETAFILE = THandle;
  TExtension = string[3];

  EInvalidGraphic = class(Exception);
  EInvalidGraphicOperation = class(Exception);

  TGraphic = class;
  TBitmap = class;
  TIcon = class;
  TMetafile = class;

  TResData = record
    Handle: Word;
  end;

  TFontStyle = (fsBold, fsItalic, fsUnderline, fsStrikeOut);
  TFontStyles = set of TFontStyle;
  TFontPitch = (fpDefault, fpVariable, fpFixed);
  TFontName = string[LF_FACESIZE - 1];

  TFontData = record
    Handle: Word;
    Height: Integer;
    Pitch: TFontPitch;
    Style: TFontStyles;
    Name: TFontName;
  end;

  TPenStyle = (psSolid, psDash, psDot, psDashDot, psDashDotDot, psClear,
    psInsideFrame);
  TPenMode = (pmBlack, pmWhite, pmNop, pmNot, pmCopy, pmNotCopy,
    pmMergePenNot, pmMaskPenNot, pmMergeNotPen, pmMaskNotPen, pmMerge,
    pmNotMerge, pmMask, pmNotMask, pmXor, pmNotXor);

  TPenData = record
    Handle: Word;
    Color: TColor;
    Width: Integer;
    Style: TPenStyle;
  end;

  TBrushStyle = (bsSolid, bsClear, bsHorizontal, bsVertical,
    bsFDiagonal, bsBDiagonal, bsCross, bsDiagCross);

  TBrushData = record
    Handle: HBrush;
    Color: TColor;
    Bitmap: TBitmap;
    Style: TBrushStyle;
  end;

  PResource = ^TResource;
  TResource = record
    Next: PResource;
    RefCount: Integer;
    Handle: Word;
    HashCode: Word;
    { Anonymous variant labels are proposals; member offsets/types are recovered. }
    case Integer of
      0: (Data: TResData);
      1: (Font: TFontData);
      2: (Pen: TPenData);
      3: (Brush: TBrushData);
  end;

  TGraphicsObject = class(TPersistent)
private
  FOnChange: TNotifyEvent; { offset 4 }
  FResource: PResource; { offset 12 }
  protected
    procedure Changed; dynamic;
  public
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
  end;

  TFont = class(TGraphicsObject)
private
  FColor: TColor; { offset 16 }
  FPixelsPerInch: Integer; { offset 20 }
  procedure GetData(var FontData: TFontData);
  procedure SetData(const FontData: TFontData);
  protected
    function GetHandle: HFont;
    function GetHeight: Integer;
    function GetName: TFontName;
    function GetPitch: TFontPitch;
    function GetSize: Integer;
    function GetStyle: TFontStyles;
    procedure SetColor(Value: TColor);
    procedure SetHandle(Value: HFont);
    procedure SetHeight(Value: Integer);
    procedure SetName(const Value: TFontName);
    procedure SetPitch(Value: TFontPitch);
    procedure SetSize(Value: Integer);
    procedure SetStyle(Value: TFontStyles);
  public
    constructor Create;
    destructor Destroy; override;
    procedure Assign(Source: TPersistent); override;
    property Handle: HFont read GetHandle write SetHandle;
    property PixelsPerInch: Integer read FPixelsPerInch write FPixelsPerInch;
  published
    property Color: TColor read FColor write SetColor;
    property Height: Integer read GetHeight write SetHeight;
    property Name: TFontName read GetName write SetName;
    property Pitch: TFontPitch read GetPitch write SetPitch default fpDefault;
    property Size: Integer read GetSize write SetSize stored False;
    property Style: TFontStyles read GetStyle write SetStyle;
  end;

  TPen = class(TGraphicsObject)
private
  FMode: TPenMode; { offset 16 }
  procedure GetData(var PenData: TPenData);
  procedure SetData(const PenData: TPenData);
  protected
    function GetColor: TColor;
    procedure SetColor(Value: TColor);
    function GetHandle: HPen;
    procedure SetHandle(Value: HPen);
    procedure SetMode(Value: TPenMode);
    function GetStyle: TPenStyle;
    procedure SetStyle(Value: TPenStyle);
    function GetWidth: Integer;
    procedure SetWidth(Value: Integer);
  public
    constructor Create;
    destructor Destroy; override;
    procedure Assign(Source: TPersistent); override;
    property Handle: HPen read GetHandle write SetHandle;
  published
    property Color: TColor read GetColor write SetColor default clBlack;
    property Mode: TPenMode read FMode write SetMode default pmCopy;
    property Style: TPenStyle read GetStyle write SetStyle default psSolid;
    property Width: Integer read GetWidth write SetWidth default 1;
  end;

  TBrush = class(TGraphicsObject)
private
  procedure GetData(var BrushData: TBrushData);
  procedure SetData(const BrushData: TBrushData);
  protected
    function GetBitmap: TBitmap;
    procedure SetBitmap(Value: TBitmap);
    function GetColor: TColor;
    procedure SetColor(Value: TColor);
    function GetHandle: HBrush;
    procedure SetHandle(Value: HBrush);
    function GetStyle: TBrushStyle;
    procedure SetStyle(Value: TBrushStyle);
  public
    constructor Create;
    destructor Destroy; override;
    procedure Assign(Source: TPersistent); override;
    property Bitmap: TBitmap read GetBitmap write SetBitmap;
    property Handle: HBrush read GetHandle write SetHandle;
  published
    property Color: TColor read GetColor write SetColor default clWhite;
    property Style: TBrushStyle read GetStyle write SetStyle default bsSolid;
  end;

  TFillStyle = (fsSurface, fsBorder);

  TFillMode = (fmAlternate, fmWinding);

  TCopyMode = Longint;

  TCanvasStates = (csHandleValid, csFontValid, csPenValid, csBrushValid);
  TCanvasState = set of TCanvasStates;

  TCanvas = class(TPersistent)
private
  FHandle: Word; { offset 4 }
  State: TCanvasState; { offset 6 }
  FFont: TFont; { offset 7 }
  FPen: TPen; { offset 11 }
  FBrush: TBrush; { offset 15 }
  FPenPos: TPoint; { offset 19 }
  FCopyMode: LongInt; { offset 23 }
  FOnChange: TNotifyEvent; { offset 27 }
  FOnChanging: TNotifyEvent; { offset 35 }
  procedure CreateBrush;
  procedure CreateFont;
  procedure CreatePen;
  procedure BrushChanged(ABrush: TObject);
  procedure DeselectHandles;
  function GetClipRect: TRect;
  function GetHandle: Word;
  function GetPenPos: TPoint;
  function GetPixel(X: Integer; Y: Integer): TColor;
  procedure FontChanged(AFont: TObject);
  procedure PenChanged(APen: TObject);
  procedure SetBrush(Value: TBrush);
  procedure SetFont(Value: TFont);
  procedure SetHandle(Value: Word);
  procedure SetPen(Value: TPen);
  procedure SetPenPos(Value: TPoint);
  procedure SetPixel(X: Integer; Y: Integer; Value: TColor);
  procedure RequiredState(ReqState: TCanvasState);
  protected
    procedure Changed; virtual;
    procedure Changing; virtual;
    procedure CreateHandle; virtual;
  public
    constructor Create;
    destructor Destroy; override;
    procedure Arc(X1, Y1, X2, Y2, X3, Y3, X4, Y4: Integer);
    procedure BrushCopy(const Dest: TRect; Bitmap: TBitmap;
      const Source: TRect; Color: TColor);
    procedure Chord(X1, Y1, X2, Y2, X3, Y3, X4, Y4: Integer);
    procedure CopyRect(const Dest: TRect; Canvas: TCanvas;
      const Source: TRect);
    procedure Draw(X, Y: Integer; Graphic: TGraphic);
    procedure DrawFocusRect(const Rect: TRect);
    procedure Ellipse(X1, Y1, X2, Y2: Integer);
    procedure FillRect(const Rect: TRect);
    procedure FloodFill(X, Y: Integer; Color: TColor; FillStyle: TFillStyle);
    procedure FrameRect(const Rect: TRect);
    procedure LineTo(X, Y: Integer);
    procedure MoveTo(X, Y: Integer);
    procedure Pie(X1, Y1, X2, Y2, X3, Y3, X4, Y4: Integer);
    procedure Polygon(const Points: array of TPoint);
    procedure Polyline(const Points: array of TPoint);
    procedure Rectangle(X1, Y1, X2, Y2: Integer);
    procedure Refresh;
    procedure RoundRect(X1, Y1, X2, Y2, X3, Y3: Integer);
    procedure StretchDraw(const Rect: TRect; Graphic: TGraphic);
    function TextHeight(const Text: string): Integer;
    procedure TextOut(X, Y: Integer; const Text: string);
    procedure TextRect(Rect: TRect; X, Y: Integer; const Text: string);
    function TextWidth(const Text: string): Integer;
    property ClipRect: TRect read GetClipRect;
    property Handle: HDC read GetHandle write SetHandle;
    property PenPos: TPoint read GetPenPos write SetPenPos;
    property Pixels[X, Y: Integer]: TColor read GetPixel write SetPixel;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
    property OnChanging: TNotifyEvent read FOnChanging write FOnChanging;
  published
    property Brush: TBrush read FBrush write SetBrush;
    property CopyMode: TCopyMode read FCopyMode write FCopyMode default cmSrcCopy;
    property Font: TFont read FFont write SetFont;
    property Pen: TPen read FPen write SetPen;
  end;

  { The TGraphic class is a abstract base class for dealing with graphic images
    such as metafile, bitmaps and icons; but is not limited to such.
      LoadFromFile - Read the graphic from the file system.  The old contents of
        the graphic are lost.  If the file is not of the right format, an
        exception will be generated.
      SaveToFile - Writes the graphic to disk in the file provided.
      LoadFromStream - Like LoadFromFile except source is a stream (e.g.
        TBlobStream).
      SaveToStream - stream analogue of SaveToFile.
      LoadFromClipboardFormat - Replaces the current image with the data
        provided.  If the TGraphic does not support that format it will generate
        an exception.
      SaveToClipboardFormats - Converts the image to a clipboard format.  If the
        image does not support being translated into a clipboard format it
        will generate an exception.
      Height - The native, unstretched, height of the graphic.
      Width - The native, unstretched, width of the graphic.
      OnChange - Called whenever the graphic changes }

  TGraphic = class(TPersistent)
private
  FOnChange: TNotifyEvent; { offset 4 }
  FModified: Boolean; { offset 12 }
  FReserved: Byte; { offset 13 }
  procedure SetModified(Value: Boolean);
  protected
    constructor Create; virtual;
    procedure Changed(Sender: TObject);
    procedure DefineProperties(Filer: TFiler); override;
    procedure Draw(ACanvas: TCanvas; const Rect: TRect); virtual; abstract;
    function GetEmpty: Boolean; virtual; abstract;
    function GetHeight: Integer; virtual; abstract;
    function GetWidth: Integer; virtual; abstract;
    procedure ReadData(Stream: TStream); virtual;
    procedure SetHeight(Value: Integer); virtual; abstract;
    procedure SetWidth(Value: Integer); virtual; abstract;
    procedure WriteData(Stream: TStream); virtual;
  public
    procedure Assign(Source: TPersistent); override;
    procedure LoadFromFile(const Filename: string); virtual;
    procedure SaveToFile(const Filename: string); virtual;
    procedure LoadFromStream(Stream: TStream); virtual; abstract;
    procedure SaveToStream(Stream: TStream); virtual; abstract;
    procedure LoadFromClipboardFormat(AFormat: Word; AData: THandle;
      APalette: HPALETTE); virtual; abstract;
    procedure SaveToClipboardFormat(var AFormat: Word; var AData: THandle;
      var APalette: HPALETTE); virtual; abstract;
    property Empty: Boolean read GetEmpty;
    property Height: Integer read GetHeight write SetHeight;
    property Modified: Boolean read FModified write SetModified;
    property Width: Integer read GetWidth write SetWidth;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
  end;

  TGraphicClass = class of TGraphic;

  { TPicture }
  { TPicture is a TGraphic container.  It is used in place of a TGraphic if the
    graphic can be of any TGraphic class.  LoadFromFile and SaveToFile are
    polymorphic. For example, if the TPicture is holding an Icon, you can
    LoadFromFile a bitmap file, where if the class was TIcon you could only read
    .ICO files.
      LoadFromFile - Reads a picture from disk.  The TGraphic class created
        determined by the file extension of the file.  If the file extension is
        not recognized an exception is generated.
      SaveToFile - Writes the picture to disk.
      LoadFromClipboardFormat - Reads the picture from the handle provided in
        the given clipboard format.  If the format is not supported, an
        exception is generated.
      SaveToClipboardFormats - Allocates a global handle and writes the picture
        in its native clipboard format (CF_BITMAP for bitmaps, CF_METAFILE
        for metafiles, etc.).  Formats will contain the formats written.
        Returns the number of clipboard items written to the array pointed to
        by Formats and Datas or would be written if either Formats or Datas are
        nil.
      SupportsClipboardFormat - Returns true if the given clipboard format
        is supported by LoadFromClipboardFormat.
      Assign - Copys the contents of the given TPicture.  Used most often in
        the implementation of TPicture properties.
      RegisterFileFormat - Register a new TGraphic class for use in
        LoadFromFile.
      RegisterClipboardFormat - Registers a new TGraphic class for use in
        LoadFromClipboardFormat.
      Height - The native, unstretched, height of the picture.
      Width - The native, unstretched, width of the picture.
      Graphic - The TGraphic object contained by the TPicture
      Bitmap - Returns a bitmap.  If the contents is not already a bitmap, the
        contents are thrown away and a blank bitmap is returned.
      Icon - Returns an icon.  If the contents is not already an icon, the
        contents are thrown away and a blank icon is returned.
      Metafile - Returns a metafile.  If the contents is not already a bitmap,
        the contents are thrown away and a blank metafile is returned. }
  TPicture = class(TPersistent)
private
  FGraphic: TGraphic; { offset 4 }
  FOnChange: TNotifyEvent; { offset 8 }
  procedure ForceType(GraphicType: TGraphicClass);
  function GetBitmap: TBitmap;
  function GetHeight: Integer;
  function GetIcon: TIcon;
  function GetMetafile: TMetafile;
  function GetWidth: Integer;
  procedure ReadData(Stream: TStream);
  procedure SetBitmap(Value: TBitmap);
  procedure SetGraphic(Value: TGraphic);
  procedure SetIcon(Value: TIcon);
  procedure SetMetafile(Value: TMetafile);
  procedure WriteData(Stream: TStream);
  protected
    procedure Changed(Sender: TObject);
    procedure DefineProperties(Filer: TFiler); override;
  public
    destructor Destroy; override;
    procedure LoadFromFile(const Filename: string);
    procedure SaveToFile(const Filename: string);
    procedure LoadFromClipboardFormat(AFormat: Word; AData: THandle;
      APalette: HPALETTE);
    procedure SaveToClipboardFormat(var AFormat: Word; var AData: THandle;
      var APalette: HPALETTE);
    class function SupportsClipboardFormat(AFormat: Word): Boolean;
    procedure Assign(Source: TPersistent); override;
    class procedure RegisterFileFormat(const AExtension, ADescription: string;
      AGraphicClass: TGraphicClass);
    class procedure RegisterClipboardFormat(AFormat: Word;
      AGraphicClass: TGraphicClass);
    property Bitmap: TBitmap read GetBitmap write SetBitmap;
    property Graphic: TGraphic read FGraphic write SetGraphic;
    property Height: Integer read GetHeight;
    property Icon: TIcon read GetIcon write SetIcon;
    property Metafile: TMetafile read GetMetafile write SetMetafile;
    property Width: Integer read GetWidth;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
  end;

  { TMetafile }
  { TMetafile is an encapsulation of Windows metafile rendering.
      Handle - The metafile handle.
      Inch - The units per inch assumed by the metafile.  Changing this
        value changes the coordinate system and, therefore, the width
        and height of the metafile.  New metafiles default to the device
        LOGPIXELSPERINCH value given by Windows GDI. }

  TMetafileImage = class(TObject)
private
  FRefCount: Integer; { offset 4 }
  FHandle: Word; { offset 6 }
  FWidth: Integer; { offset 8 }
  FHeight: Integer; { offset 10 }
  FInch: Word; { offset 12 }
  FReserved: Word; { offset 14 }
  procedure Reference;
  procedure Release;
  end;

  TMetafile = class(TGraphic)
private
  FImage: TMetafileImage; { offset 14 }
  function GetHandle: Word;
  function GetInch: Word;
  procedure NewImage;
  procedure SetHandle(Value: Word);
  procedure SetInch(Value: Word);
  procedure UniqueImage;
  protected
    function GetEmpty: Boolean; override;
    function GetHeight: Integer; override;
    function GetWidth: Integer; override;
    procedure Draw(ACanvas: TCanvas; const Rect: TRect); override;
    procedure ReadData(Stream: TStream); override;
    procedure SetHeight(Value: Integer); override;
    procedure SetWidth(Value: Integer); override;
    procedure WriteData(Stream: TStream); override;
  public
    constructor Create;
    destructor Destroy; override;
    procedure LoadFromStream(Stream: TStream); override;
    procedure SaveToStream(Stream: TStream); override;
    procedure LoadFromClipboardFormat(AFormat: Word; AData: THandle;
      APalette: HPALETTE); override;
    procedure SaveToClipboardFormat(var AFormat: Word; var AData: THandle;
      var APalette: HPALETTE); override;
    procedure Assign(Source: TPersistent); override;
    property Handle: HMETAFILE read GetHandle write SetHandle;
    property Inch: Word read GetInch write SetInch;
  end;

  { TBitmap }
  { TBitmap is an encapuslation of a Windows HBITMAP and HPALETTE.  It manages
    the palette realizing automatically as well as having a Canvas to allow
    modifications to the palette.  Creating copies of a TBitmap is very fast
    since the handles is copied not the image.  If the image is modified, and
    the handle is shared by more than one TBitmap object, the image is copied
    before the modification is performed (i.e. copy on write).
      Canvas - Allows drawing on the bitmap.
      Handle - The HBITMAP encapsulated by the TBitmap.  Grabbing the handle
        directly should be avoided since it causes the HBITMAP to be copied if
        more than one TBitmap share the handle.
      Palette - The HPALETTE realized by the TBitmap.  Grabbing this handle
        directly should be avoided since it causes the HPALETTE to be copied if
        more than one TBitmap share the handle.
      Monochrome - True if the bitmap is a monochrome bitmap }

  TInternalImage = class(TObject)
private
  FRefCount: Integer; { offset 4 }
  FMemoryImage: TMemoryStream; { offset 6 }
  procedure Reference;
  procedure Release;
  procedure FreeHandle; virtual; abstract;
  end;

  TBitmapImage = class(TInternalImage)
private
  FHandle: Word; { offset 10 }
  FPalette: Word; { offset 12 }
  FWidth: Integer; { offset 14 }
  FHeight: Integer; { offset 16 }
  FMonochrome: Boolean; { offset 18 }
  FReserved: Byte; { offset 19 }
  procedure FreeHandle; override;
  end;

  TBitmap = class(TGraphic)
private
  FImage: TBitmapImage; { offset 14 }
  FCanvas: TCanvas; { offset 18 }
  procedure Changing(Sender: TObject);
  procedure CopyImage(AHandle: Word; APalette: Word; AWidth: Integer; AHeight: Integer; AMonochrome: Boolean);
  procedure FreeContext;
  function GetCanvas: TCanvas;
  function GetHandle: Word;
  function GetMonochrome: Boolean;
  function GetPalette: Word;
  function GetTransparentColor: TColor;
  procedure HandleNeeded;
  procedure ReadStream(Size: LongInt; Stream: TStream);
  procedure SetHandle(Value: Word);
  procedure SetMonochrome(Value: Boolean);
  procedure SetPalette(Value: Word);
  procedure MemoryImageNeeded;
  procedure NewImage(NewHandle: Word; NewPalette: Word; NewWidth: Integer; NewHeight: Integer; NewMonochrome: Boolean;
    NewImage: TMemoryStream);
  procedure WriteStream(Stream: TStream; WriteSize: Boolean);
  protected
    procedure Draw(ACanvas: TCanvas; const Rect: TRect); override;
    function GetEmpty: Boolean; override;
    function GetHeight: Integer; override;
    function GetWidth: Integer; override;
    procedure ReadData(Stream: TStream); override;
    procedure SetWidth(Value: Integer); override;
    procedure SetHeight(Value: Integer); override;
    procedure WriteData(Stream: TStream); override;
  public
    constructor Create; override;
    destructor Destroy; override;
    procedure Assign(Source: TPersistent); override;
    procedure Dormant;
    procedure FreeImage;
    procedure LoadFromClipboardFormat(AFormat: Word; AData: THandle;
      APalette: HPALETTE); override;
    procedure LoadFromStream(Stream: TStream); override;
    function ReleaseHandle: HBITMAP;
    function ReleasePalette: HPALETTE;
    procedure SaveToClipboardFormat(var Format: Word; var Data: THandle;
      var APalette: HPALETTE); override;
    procedure SaveToStream(Stream: TStream); override;
    property Canvas: TCanvas read GetCanvas;
    property Handle: HBITMAP read GetHandle write SetHandle;
    property Monochrome: Boolean read GetMonochrome write SetMonochrome;
    property Palette: HPALETTE read GetPalette write SetPalette;
    property TransparentColor: TColor read GetTransparentColor;
  end;

  { TIcon }
  { TIcon encapsulates window HICON handle. Drawing of an icon does not stretch
    so calling stretch draw is not meaningful.
      Handle - The HICON used by the TIcon. }

  TIconImage = class(TInternalImage)
private
  FHandle: Word; { offset 10 }
  procedure FreeHandle; override;
  end;

  TIcon = class(TGraphic)
private
  FImage: TIconImage; { offset 14 }
  function GetHandle: Word;
  procedure HandleNeeded;
  procedure ImageNeeded;
  procedure NewImage(NewHandle: Word; NewImage: TMemoryStream);
  procedure SetHandle(Value: Word);
  protected
    procedure Draw(ACanvas: TCanvas; const Rect: TRect); override;
    function GetEmpty: Boolean; override;
    function GetHeight: Integer; override;
    function GetWidth: Integer; override;
    procedure SetHeight(Value: Integer); override;
    procedure SetWidth(Value: Integer); override;
    procedure SaveToClipboardFormat(var Format: Word; var Data: THandle;
      var APalette: HPALETTE); override;
  public
    constructor Create; override;
    destructor Destroy; override;
    procedure Assign(Source: TPersistent); override;
    procedure LoadFromStream(Stream: TStream); override;
    function ReleaseHandle: HICON;
    procedure SaveToStream(Stream: TStream); override;
    property Handle: HICON read GetHandle write SetHandle;
  end;

  { TImageList }

  TImageList = class
private
  FWidth: Integer; { offset 4 }
  FHeight: Integer; { offset 6 }
  FUsed: LongInt; { offset 8 }
  FDelta: Integer; { offset 12 }
  FImage: TBitmap; { offset 14 }
  FMask: TBitmap; { offset 18 }
  FInfo: TList; { offset 22 }
  function AllocateSpace: Integer;
  procedure CheckImage(Value: TBitmap);
  function GetCount: Integer;
  public
    constructor Create(AWidth, AHeight: Integer);
    destructor Destroy; override;
    function Add(Image, Mask: TBitmap): Integer;
    function AddMasked(Image: TBitmap; MaskColor: TColor): Integer;
    procedure Replace(Index: Integer; Image, Mask: TBitmap);
    procedure ReplaceMasked(Index: Integer; Image: TBitmap; MaskColor: TColor);
    procedure Draw(Canvas: TCanvas; X, Y: Integer; Index: Integer);
    procedure Delete(Index: Integer);
    property Count: Integer read GetCount;
    property Delta: Integer read FDelta write FDelta;
    property Width: Integer read FWidth;
    property Height: Integer read FHeight;
  end;

function GraphicFilter(GraphicClass: TGraphicClass): string;
function GraphicExtension(GraphicClass: TGraphicClass): string;

function ColorToRGB(Color: TColor): Longint;
function ColorToString(Color: TColor): string;
function StringToColor(S: string): TColor;
procedure GetColorValues(Proc: TGetStrProc);
function ColorToIdent(Color: Longint; var Ident: string): Boolean;
function IdentToColor(const Ident: string; var Color: Longint): Boolean;

function MemAlloc(Size: Longint): Pointer;
procedure GetDIBSizes(Bitmap: HBITMAP; var InfoHeaderSize: Integer;
  var ImageSize: Longint);
function GetDIB(Bitmap: HBITMAP; Palette: HPALETTE; var BitmapInfo; var Bits): Boolean;

procedure InitGraphics;
procedure PaletteChanged;
procedure FreeMemoryContexts;
implementation

uses Controls, Forms, Consts;

{ Implementation-only class. Member roles/offsets come from native users;
  saved-handle spellings remain reviewed semantic names. }


  { Native resource manager: instance10, ResList offset4, ResDataSize offset8. }

  { Native class name, instance size12 and parent TList are proved by RTTI.
    FindHandle/AddHandle bodies are recovered; other cache roles remain unknown. }



type
  TColorEntry = record Value:LongInt; Name:PChar; end;








{ Complete typed record: native Handle0, Height0, Pitch0, Style[], NameSystem. }



{ Each pointer/handle has one owner here. Initialization is recovered; remaining users and cleanup are unresolved. }



type
  TIconFileHeader = packed record Reserved, wType, Count: Word; end;
type
  TCursorOrIcon = packed record
    Reserved, wType, Count: Word;
  end;
  TIconRec = packed record
    Width, Height: Byte;
    Colors, Reserved1, Reserved2: Word;
    DIBSize, DIBOffset: Longint;
  end;

type
  PNativeIconImage = ^TNativeIconImage;
  TNativeIconImage = packed record
    UnknownWord0, UnknownWord2: Word;
    Width, Height: Integer;
    UnknownWord8: Word;
    UnknownByte10, UnknownByte11: Byte;
  end;


type
  TIconDIBColors = array[0..1] of LongInt; PIconDIBColors = ^TIconDIBColors;
  TCoreDIBInfo = record bmiHeader:TBitmapCoreHeader; Colors:array[0..0]of TRGBTriple; end; PCoreDIBInfo=^TCoreDIBInfo;









type
  { Only the default registry records' complete16-byte extent is established. }
  PFileFormatView = ^TFileFormatView;
  TFileFormatView = record
    GraphicClass: TGraphicClass;
    Extension: TExtension;
    Unknown08: Pointer;
    Next: PFileFormatView;
  end;



const
  ResInfoSize = SizeOf(TResource) - SizeOf(TFontData);


{$F+}

{$F-}
procedure InvalidGraphic(Ident: Word); forward;
procedure InvalidBitmap; forward;
procedure DeselectBitmap(Bitmap: HBitmap); forward;
procedure InvalidIcon; forward;
procedure InvalidOperation(Ident: Word); forward;
procedure OutOfResources; forward;
function CopyBitmap(Handle: HBitmap; Palette: HPalette; Width, Height: Integer;
  Canvas: TCanvas; Monochrome: Boolean): HBitmap; forward;
function CopyPalette(Palette: HPalette): HPalette; forward;
function StretchBitmap(Bitmap: HBitmap; Height, Width: Integer;
  Monochrome: Boolean): HBitmap; forward;
function DIBColorCount(BitCount: Word): Integer; forward;
function PaletteFromInfoDIB(var Info: TBitmapInfo): HPalette; forward;
function PaletteFromCoreDIB(var Info: TCoreDIBInfo): HPalette; forward;
function DIBScanlineBytes(Width: LongInt): LongInt; forward;
function IconScanlineBytes(Width: LongInt): LongInt; forward;
procedure InitializeBitmapInfo(Bitmap: HBitmap; var Header: TBitmapInfoHeader;
  Colors: Word); forward;
procedure GetBitmapDIBSizes(Bitmap: HBitmap; var InfoSize: Integer;
  var ImageSize: LongInt; Colors: Word); forward;
function GetBitmapDIB(Bitmap: HBitmap; Palette: HPalette;
  var BitmapInfo; var Bits; Colors: Word): Boolean; forward;
function BitmapDIB(Bitmap: HBitmap; Palette: HPalette; Colors: Word;
  var Size: LongInt): Pointer; forward;
procedure WriteDIB(Stream: TStream; Bitmap: HBitmap; Palette: HPalette;
  WriteSize: Boolean); forward;
procedure TwoBitsFromDIB(var BI: TBitmapInfoHeader;
  var XorBits, AndBits: HBitmap); forward;
procedure ReadInfoDIB(Stream: TStream; var Bitmap: HBitmap;
  var Palette: HPalette; HeaderSize, Size: LongInt); forward;
procedure ReadCoreDIB(Stream: TStream; var Bitmap: HBitmap;
  var Palette: HPalette; HeaderSize, Size: LongInt); forward;
procedure ReadDIB(Stream: TStream; var Bitmap: HBitmap;
  var Palette: HPalette; Size: LongInt); forward;
procedure ReadIcon(Stream: TStream; var Icon: HICON; ImageCount: Integer;
  StartOffset: Integer); forward;
procedure WriteIcon(Stream: TStream; Icon: HICON; WriteLength: Boolean); forward;
{$F+}

{$F-}

{$F+}

{$F-}

{$F+}

{$F-}

{$F+}

{$F-}

{$F+}

{$F-}

{$F+}

{$F-}

{$F+}

{$F-}

{$F+}

{$F-}

{$F+}

{$F-}

{$F+}

{$F-}


{$F+}

{$F-}


{$F+}

{$F-}


{$F+}

{$F-}


{$F+}

{$F-}


{$F+}

{$F-}


{$F+}

{$F-}


{$F+}

{$F-}


{$F+}

{$F-}


{$F+}

{$F-}


{$F+}

{$F-}


{$F+}

{$F-}


{$F+}

{$F-}


{$F+}

{$F+}


{$F+}


{$F+}


{$F+}


{ Partial owning source scaffold. Unrecovered methods remain empty stubs. }

{$F-}


{$F-}


{$F-}


{$F+}

{$F+}



{ Native constructor, destructor and virtual override remain unrecovered. }











{ Native handle registration uses an Integer sentinel and counted list slots. }




type
  TImageListEntry = record
    case Integer of
      0: (Value: Pointer);
      1: (Offset: Integer; Masked: Boolean);
  end;






























































































































{$F+}





















































































































































{$F-}



type
  TPlaceableMetafileHeader = packed record
    Key: LongInt;
    Handle: Word;
    Bounds: TRect;
    Inch: Word;
    Reserved: LongInt;
    Checksum: Word;
  end;
  PMetafileWord = ^Word;






{$F+}















































{$F+}


{$F+}


{$F+}


{$F+}


{$F+}


{$F+}


{$F+}


{$F+}









{$F+}


{$F+}










{$F+}


{$F+}


{$F+}


{$F+}


{$F+}






{$F+}


{$F+}


{$F+}


{$F+}


{$F+}


{$F+}


{$F+}





{$F+}


{$F+}


{$F+}






{$F+}


{$F+}








































{$F+}


{$F+}




{$F+}


{$F+}


{$F+}




{$F+}


{$F+}


{$F+}








{$F+}








{$F+}


{$F+}


{$F+}








{$F+}





var
  ScreenLogPixels: Integer;
  StockPen: HPen;
  StockBrush: HBrush;
  StockFont: HFont;
  StockIcon: HIcon;

const
Colors: array[0..36] of TColorEntry = (
    (Value:clBlack; Name:'clBlack'),
    (Value:clMaroon; Name:'clMaroon'),
    (Value:clGreen; Name:'clGreen'),
    (Value:clOlive; Name:'clOlive'),
    (Value:clNavy; Name:'clNavy'),
    (Value:clPurple; Name:'clPurple'),
    (Value:clTeal; Name:'clTeal'),
    (Value:clGray; Name:'clGray'),
    (Value:clSilver; Name:'clSilver'),
    (Value:clRed; Name:'clRed'),
    (Value:clLime; Name:'clLime'),
    (Value:clYellow; Name:'clYellow'),
    (Value:clBlue; Name:'clBlue'),
    (Value:clFuchsia; Name:'clFuchsia'),
    (Value:clAqua; Name:'clAqua'),
    (Value:clWhite; Name:'clWhite'),
    (Value:clScrollBar; Name:'clScrollBar'),
    (Value:clBackground; Name:'clBackground'),
    (Value:clActiveCaption; Name:'clActiveCaption'),
    (Value:clInactiveCaption; Name:'clInactiveCaption'),
    (Value:clMenu; Name:'clMenu'),
    (Value:clWindow; Name:'clWindow'),
    (Value:clWindowFrame; Name:'clWindowFrame'),
    (Value:clMenuText; Name:'clMenuText'),
    (Value:clWindowText; Name:'clWindowText'),
    (Value:clCaptionText; Name:'clCaptionText'),
    (Value:clActiveBorder; Name:'clActiveBorder'),
    (Value:clInactiveBorder; Name:'clInactiveBorder'),
    (Value:clAppWorkSpace; Name:'clAppWorkSpace'),
    (Value:clHighlight; Name:'clHighlight'),
    (Value:clHighlightText; Name:'clHighlightText'),
    (Value:clBtnFace; Name:'clBtnFace'),
    (Value:clBtnShadow; Name:'clBtnShadow'),
    (Value:clGrayText; Name:'clGrayText'),
    (Value:clBtnText; Name:'clBtnText'),
    (Value:clInactiveCaptionText; Name:'clInactiveCaptionText'),
    (Value:clBtnHighlight; Name:'clBtnHighlight'));
DefFontData: TFontData = (Handle:0; Height:0; Pitch:fpDefault;
    Style:[]; Name:'System');
DefPenData:TPenData=(Handle:0;Color:clBlack;Width:1;Style:psSolid);
PenStyles:array[TPenStyle]of Word=(PS_SOLID,PS_DASH,PS_DOT,PS_DASHDOT,
    PS_DASHDOTDOT,PS_NULL,PS_INSIDEFRAME);
DefBrushData: TBrushData = (Handle:0; Color:clWhite; Bitmap:nil; Style:bsSolid);
PenModes: array[TPenMode] of Integer = (
    R2_BLACK, R2_WHITE, R2_NOP, R2_NOT, R2_COPYPEN, R2_NOTCOPYPEN,
    R2_MERGEPENNOT, R2_MASKPENNOT, R2_MERGENOTPEN, R2_MASKNOTPEN,
    R2_MERGEPEN, R2_NOTMERGEPEN, R2_MASKPEN, R2_NOTMASKPEN,
    R2_XORPEN, R2_NOTXORPEN);

type
  TResourceManager = class
    ResList: PResource;
    ResDataSize: Word;
    constructor Create(AResDataSize: Word);
    function AllocResource(const ResData): PResource;
    procedure FreeResource(Resource: PResource);
    procedure ChangeResource(GraphicsObject: TGraphicsObject; const ResData);
    procedure AssignResource(GraphicsObject: TGraphicsObject; AResource: PResource);
  end;
var
  FontManager, PenManager, BrushManager: TResourceManager;


{$I SDKPRIM.INC}
{$F+}

{$F+}
constructor TResourceManager.Create(AResDataSize: Word);
begin
  ResDataSize := AResDataSize;
end;

{$F+}
function TResourceManager.AllocResource(const ResData): PResource;
var
  ResHash: Word;
begin
  ResHash := GetHashCode(ResData, ResDataSize);
  Result := ResList;
  while (Result <> nil) and ((Result^.HashCode <> ResHash) or
    not BlockCompare(Result^.Data, ResData, ResDataSize)) do
    Result := Result^.Next;
  if Result = nil then
  begin
    GetMem(Result, ResDataSize + ResInfoSize);
    with Result^ do
    begin
      Next := ResList;
      RefCount := 0;
      Handle := TResData(ResData).Handle;
      HashCode := ResHash;
      Move(ResData, Data, ResDataSize);
    end;
    ResList := Result;
  end;
  Inc(Result^.RefCount);
end;

{$F+}
procedure TResourceManager.FreeResource(Resource: PResource);
var
  P: PResource;
begin
  if Resource <> nil then
    with Resource^ do
    begin
      Dec(RefCount);
      if RefCount = 0 then
      begin
        if Handle <> 0 then DeleteObject(Handle);
        if Resource = ResList then ResList := Resource^.Next else
        begin
          P := ResList;
          while P^.Next <> Resource do P := P^.Next;
          P^.Next := Resource^.Next;
        end;
        FreeMem(Resource, ResDataSize + ResInfoSize);
      end;
    end;
end;

{$F+}
procedure TResourceManager.ChangeResource(GraphicsObject: TGraphicsObject;
  const ResData);
var
  P: PResource;
begin
  P := GraphicsObject.FResource;
  GraphicsObject.FResource := AllocResource(ResData);
  if GraphicsObject.FResource <> P then GraphicsObject.Changed;
  FreeResource(P);
end;

{$F+}
procedure TResourceManager.AssignResource(GraphicsObject: TGraphicsObject;
  AResource: PResource);
var
  P: PResource;
begin
  P := GraphicsObject.FResource;
  if P <> AResource then
  begin
    Inc(AResource^.RefCount);
    GraphicsObject.FResource := AResource;
    GraphicsObject.Changed;
    FreeResource(P);
  end;
end;

var CanvasList: TList;

{$F+}
function ColorToRGB;
begin
  Result:=Color;
  if Color<0 then Result:=GetSysColor(-Color-1);
end;

{$F+}
procedure PaletteChanged;
var I:Integer;
  {$F-}
  procedure ClearColor(Resource:PResource);
  begin
    while Resource<>nil do
    begin
      with Resource^ do
      if (Handle<>0) and (Pen.Color<0) then
      begin
        DeleteObject(Handle);
        Handle:=0;
      end;
      Resource:=Resource^.Next;
    end;
  end;
{$F+}
begin
  for I:=0 to CanvasList.Count-1 do
    TCanvas(CanvasList[I]).DeselectHandles;
  ClearColor(PenManager.ResList);
  ClearColor(BrushManager.ResList);
end;

{$F+}
function ColorToIdent;
var I:Integer;
begin
  Result:=False;
  for I:=Low(Colors) to High(Colors) do
  begin
    if Colors[I].Value=Color then
    begin
      Result:=True;
      Ident:=StrPas(Colors[I].Name);
      Exit;
    end;
  end;
end;

{$F+}
function IdentToColor;
var I:Integer; Buffer:array[0..63]of Char;
begin
  Result:=False;
  StrPLCopy(Buffer,Ident,SizeOf(Buffer)-1);
  for I:=Low(Colors) to High(Colors) do
  begin
    if StrIComp(Colors[I].Name,Buffer)=0 then
    begin
      Result:=True;
      Color:=Colors[I].Value;
      Exit;
    end;
  end;
end;

{$F+}
procedure TGraphicsObject.Changed;
begin
  if Assigned(FOnChange) then FOnChange(Self);
end;

{$F+}
constructor TFont.Create;
begin
  FResource:=FontManager.AllocResource(DefFontData);
  FColor:=clWindowText;
  FPixelsPerInch:=ScreenLogPixels;
end;

{$F+}
destructor TFont.Destroy;
begin
  FontManager.FreeResource(FResource);
end;

{$F+}
procedure TFont.Assign(Source: TPersistent);
begin
  if Source is TFont then begin
    FontManager.AssignResource(Self,TFont(Source).FResource);
    Color:=TFont(Source).Color;
    if PixelsPerInch<>TFont(Source).PixelsPerInch then Size:=TFont(Source).Size;
  end else inherited Assign(Source);
end;

{$F+}
procedure TFont.GetData(var FontData: TFontData);
begin
  FontData := FResource^.Font;
  FontData.Handle := 0;
end;

{$F+}
procedure TFont.SetData(const FontData: TFontData);
begin
  FontManager.ChangeResource(Self, FontData);
end;

{$F+}
procedure TFont.SetColor(Value: TColor);
begin
  if FColor<>Value then begin FColor:=Value; Changed; end;
end;

{$F+}
function TFont.GetHandle: HFont;
var LogFont:TLogFont;
begin
  with FResource^ do begin
    if Handle=0 then begin
      with LogFont do begin
        lfHeight:=Font.Height;
        lfWidth:=0;
        lfEscapement:=0;
        lfOrientation:=0;
        if fsBold in Font.Style then lfWeight:=FW_BOLD else lfWeight:=FW_NORMAL;
        lfItalic:=Byte(fsItalic in Font.Style);
        lfUnderline:=Byte(fsUnderline in Font.Style);
        lfStrikeOut:=Byte(fsStrikeOut in Font.Style);
        lfCharSet:=DEFAULT_CHARSET;
        StrPCopy(lfFaceName,Font.Name);
        lfQuality:=DEFAULT_QUALITY;
        lfOutPrecision:=OUT_DEFAULT_PRECIS;
        lfClipPrecision:=CLIP_DEFAULT_PRECIS;
        case Pitch of
          fpVariable:lfPitchAndFamily:=VARIABLE_PITCH;
          fpFixed:lfPitchAndFamily:=FIXED_PITCH;
        else lfPitchAndFamily:=DEFAULT_PITCH;
        end;
      end;
      Handle:=CreateFontIndirect(LogFont);
    end;
    Result:=Handle;
  end;
end;

{$F+}
function TFont.GetHeight: Integer;
begin
  Result := FResource^.Font.Height;
end;

{$F+}
procedure TFont.SetHeight(Value: Integer);
var FontData:TFontData;
begin
  GetData(FontData);
  FontData.Height:=Value;
  SetData(FontData);
end;

{$F+}
function TFont.GetName: TFontName;
begin
  Result:=FResource^.Font.Name;
end;

{$F+}
procedure TFont.SetName(const Value: TFontName);
var FontData:TFontData;
begin
  if Value<>'' then begin
    GetData(FontData);
    FillChar(FontData.Name,SizeOf(FontData.Name),0);
    FontData.Name:=Value;
    SetData(FontData);
  end;
end;

{$F+}
function TFont.GetSize: Integer;
begin
  Result:=-MulDiv(Height,72,FPixelsPerInch);
end;

{$F+}
procedure TFont.SetSize(Value: Integer);
begin
  Height:=-MulDiv(Value,FPixelsPerInch,72);
end;

{$F+}
function TFont.GetStyle: TFontStyles;
begin
  Result := FResource^.Font.Style;
end;

{$F+}
procedure TFont.SetStyle(Value: TFontStyles);
var FontData:TFontData;
begin
  GetData(FontData);
  FontData.Style:=Value;
  SetData(FontData);
end;

{$F+}
function TFont.GetPitch: TFontPitch;
begin
  Result := FResource^.Font.Pitch;
end;

{$F+}
procedure TFont.SetPitch(Value: TFontPitch);
var FontData:TFontData;
begin
  GetData(FontData);
  FontData.Pitch:=Value;
  SetData(FontData);
end;

{$F+}
constructor TPen.Create;
begin
  FResource:=PenManager.AllocResource(DefPenData);
  FMode:=pmCopy;
end;

{$F+}
destructor TPen.Destroy;
begin
  PenManager.FreeResource(FResource);
end;

{$F+}
procedure TPen.Assign(Source: TPersistent);
begin
  if Source is TPen then begin
    PenManager.AssignResource(Self,TPen(Source).FResource);
    Mode:=TPen(Source).Mode;
  end else inherited Assign(Source);
end;

{$F+}
procedure TPen.GetData(var PenData: TPenData);
begin
  PenData := FResource^.Pen;
  PenData.Handle := 0;
end;

{$F+}
procedure TPen.SetData(const PenData: TPenData);
begin
  PenManager.ChangeResource(Self, PenData);
end;

{$F+}
function TPen.GetColor: TColor;
begin Result:=FResource^.Pen.Color; end;

{$F+}
procedure TPen.SetColor(Value: TColor);
var PenData:TPenData;
begin
  GetData(PenData);
  PenData.Color:=Value;
  SetData(PenData);
end;

{$F+}
function TPen.GetHandle: HPen;
var LogPen:TLogPen;
begin
  with FResource^ do begin
    if Handle=0 then begin
      LogPen.lopnStyle:=PenStyles[Pen.Style];
      LogPen.lopnWidth.X:=Pen.Width;
      LogPen.lopnColor:=ColorToRGB(Pen.Color);
      Handle:=CreatePenIndirect(LogPen);
    end;
    Result:=Handle;
  end;
end;

{$F+}
procedure TPen.SetMode(Value: TPenMode);
begin
  if FMode<>Value then begin FMode:=Value; Changed; end;
end;

{$F+}
function TPen.GetStyle: TPenStyle;
begin
  Result := FResource^.Pen.Style;
end;

{$F+}
procedure TPen.SetStyle(Value: TPenStyle);
var PenData:TPenData;
begin
  GetData(PenData);
  PenData.Style:=Value;
  SetData(PenData);
end;

{$F+}
function TPen.GetWidth: Integer;
begin
  Result := FResource^.Pen.Width;
end;

{$F+}
procedure TPen.SetWidth(Value: Integer);
var PenData:TPenData;
begin
  if Value>=0 then begin
  GetData(PenData);
  PenData.Width:=Value;
  SetData(PenData);
  end;
end;

{$F+}
constructor TBrush.Create;
begin
  FResource := BrushManager.AllocResource(DefBrushData);
end;

{$F+}
destructor TBrush.Destroy;
begin
  BrushManager.FreeResource(FResource);
end;

{$F+}
procedure TBrush.Assign(Source: TPersistent);
begin
  if Source is TBrush then
    BrushManager.AssignResource(Self, TBrush(Source).FResource)
  else
    inherited Assign(Source);
end;

{$F+}
procedure TBrush.GetData(var BrushData: TBrushData);
begin
  BrushData := FResource^.Brush;
  BrushData.Handle := 0;
  BrushData.Bitmap := nil;
end;

{$F+}
procedure TBrush.SetData(const BrushData: TBrushData);
begin
  BrushManager.ChangeResource(Self, BrushData);
end;

{$F+}
function TBrush.GetColor: TColor;
begin
  Result := FResource^.Brush.Color;
end;

{$F+}
procedure TBrush.SetColor(Value: TColor);
var
  BrushData: TBrushData;
begin
  GetData(BrushData);
  BrushData.Color := Value;
  if BrushData.Style = bsClear then BrushData.Style := bsSolid;
  SetData(BrushData);
end;

{$F+}
function TBrush.GetHandle: HBrush;
var
  LogBrush: TLogBrush;
begin
  with FResource^ do
  begin
    if Handle = 0 then
    begin
      if Brush.Bitmap <> nil then
      begin
        LogBrush.lbStyle := BS_PATTERN;
        LogBrush.lbHatch := Brush.Bitmap.Handle;
      end
      else
      begin
        LogBrush.lbHatch := 0;
        case Brush.Style of
          bsSolid: LogBrush.lbStyle := BS_SOLID;
          bsClear: LogBrush.lbStyle := BS_HOLLOW;
        else
          LogBrush.lbStyle := BS_HATCHED;
          LogBrush.lbHatch := Ord(Brush.Style) - Ord(bsHorizontal);
        end;
      end;
      LogBrush.lbColor := ColorToRGB(Brush.Color);
      Handle := CreateBrushIndirect(LogBrush);
    end;
    Result := Handle;
  end;
end;

{$F+}
function TBrush.GetStyle: TBrushStyle;
begin
  Result := FResource^.Brush.Style;
end;

{$F+}
procedure TBrush.SetStyle(Value: TBrushStyle);
var
  BrushData: TBrushData;
begin
  GetData(BrushData);
  BrushData.Style := Value;
  if BrushData.Style = bsClear then BrushData.Color := clWhite;
  SetData(BrushData);
end;

{$F+}
constructor TCanvas.Create;
begin
  inherited Create;
  FFont := TFont.Create;
  FFont.OnChange := FontChanged;
  FPen := TPen.Create;
  FPen.OnChange := PenChanged;
  FBrush := TBrush.Create;
  FBrush.OnChange := BrushChanged;
  FCopyMode := cmSrcCopy;
  State := [];
  CanvasList.Add(Self);
end;

{$F+}
destructor TCanvas.Destroy;
begin
  CanvasList.Remove(Self);
  Handle := 0;
  FFont.Free;
  FPen.Free;
  FBrush.Free;
  inherited Destroy;
end;

{$F+}
procedure TCanvas.BrushCopy(const Dest: TRect; Bitmap: TBitmap;
      const Source: TRect; Color: TColor);
var
  Mask: TBitmap;
  OldBkColor, OldTextColor: LongInt;
begin
  if Bitmap = nil then Exit;
  Changing;
  Mask := TBitmap.Create;
  try
    Mask.Assign(Bitmap);
    Mask.Canvas.Brush.Color := Color;
    Mask.Monochrome := False;
    Mask.Monochrome := True;
    Bitmap.Canvas.RequiredState([csHandleValid]);
    Mask.Canvas.RequiredState([csHandleValid]);
    RequiredState([csHandleValid, csBrushValid]);
    StretchBlt(FHandle, Dest.Left, Dest.Top, Dest.Right - Dest.Left, Dest.Bottom - Dest.Top,
      Bitmap.Canvas.FHandle, Source.Left, Source.Top, Source.Right - Source.Left, Source.Bottom - Source.Top, SRCCOPY);
    OldTextColor := SetTextColor(FHandle, 0);
    OldBkColor := SetBkColor(FHandle, $FFFFFF);
    StretchBlt(FHandle, Dest.Left, Dest.Top, Dest.Right - Dest.Left, Dest.Bottom - Dest.Top,
      Mask.Canvas.FHandle, Source.Left, Source.Top, Source.Right - Source.Left, Source.Bottom - Source.Top, $E20746);
    SetTextColor(FHandle, OldTextColor);
    SetBkColor(FHandle, OldBkColor);
  finally
    Mask.Free;
  end;
  Changed;
end;

{$F+}
procedure TCanvas.CopyRect(const Dest: TRect; Canvas: TCanvas;
      const Source: TRect);
begin
  Changing;
  RequiredState([csHandleValid, csFontValid, csBrushValid]);
  Canvas.RequiredState([csHandleValid]);
  StretchBlt(FHandle, Dest.Left, Dest.Top, Dest.Right - Dest.Left, Dest.Bottom - Dest.Top,
    Canvas.FHandle, Source.Left, Source.Top, Source.Right - Source.Left, Source.Bottom - Source.Top, FCopyMode);
  Changed;
end;

{$F+}
procedure TCanvas.Draw(X, Y: Integer; Graphic: TGraphic);
begin
  if (Graphic <> nil) and not Graphic.Empty then
  begin
    Changing;
    RequiredState([csHandleValid]);
    SetBkColor(FHandle, ColorToRGB(FBrush.Color));
    SetTextColor(FHandle, ColorToRGB(FFont.Color));
    Graphic.Draw(Self, Rect(X, Y, X + Graphic.Width, Y + Graphic.Height));
    Changed;
  end;
end;

{$F+}
procedure TCanvas.FillRect(const Rect: TRect);
begin
  Changing;
  RequiredState([csHandleValid, csBrushValid]);
  WinProcs.FillRect(FHandle, Rect, FBrush.Handle);
  Changed;
end;

{$F+}
procedure TCanvas.LineTo(X, Y: Integer);
begin
  Changing;
  RequiredState([csHandleValid, csPenValid]);
  WinProcs.LineTo(FHandle, X, Y);
  Changed;
end;

{$F+}
procedure TCanvas.MoveTo(X, Y: Integer);
begin
  RequiredState([csHandleValid]);
  MoveToEx(FHandle, X, Y, nil);
end;

{$F+}
procedure TCanvas.Polyline(const Points: array of TPoint);
begin
  Changing;
  RequiredState([csHandleValid, csPenValid, csBrushValid]);
  WinProcs.Polyline(FHandle, Pointer(@Points)^, High(Points) + 1);
  Changed;
end;

{$F+}
procedure TCanvas.Rectangle(X1, Y1, X2, Y2: Integer);
begin
  Changing;
  RequiredState([csHandleValid, csPenValid, csBrushValid]);
  WinProcs.Rectangle(FHandle, X1, Y1, X2, Y2);
  Changed;
end;

{$F+}
procedure TCanvas.StretchDraw(const Rect: TRect; Graphic: TGraphic);
begin
  if Graphic <> nil then
  begin
    Changing;
    RequiredState([csHandleValid, csFontValid, csPenValid, csBrushValid]);
    Graphic.Draw(Self, Rect);
    Changed;
  end;
end;

{$F+}
function TCanvas.TextWidth(const Text: string): Integer;
var
  Size: TSize;
begin
  RequiredState([csHandleValid, csFontValid]);
  if GetTextExtentPoint(FHandle, @Text[1], Length(Text), Size) then
    Result := Size.cx
  else
    Result := 0;
end;

{$F+}
function TCanvas.TextHeight(const Text: string): Integer;
var
  Size: TSize;
begin
  RequiredState([csHandleValid, csFontValid]);
  if GetTextExtentPoint(FHandle, @Text[1], Length(Text), Size) then
    Result := Size.cy
  else
    Result := 0;
end;

{$F+}
procedure TCanvas.SetFont(Value: TFont);
begin
  FFont.Assign(Value);
end;

{$F+}
procedure TCanvas.SetPen(Value: TPen);
begin
  FPen.Assign(Value);
end;

{$F+}
procedure TCanvas.SetBrush(Value: TBrush);
begin
  FBrush.Assign(Value);
end;

{$F+}
function TCanvas.GetPenPos: TPoint;
begin
  RequiredState([csHandleValid]);
  GetCurrentPositionEx(FHandle, @Result);
end;

{$F+}
procedure TCanvas.SetPenPos(Value: TPoint);
begin
  MoveTo(Value.X, Value.Y);
end;

{$F+}
function TCanvas.GetPixel(X: Integer; Y: Integer): TColor;
begin
  RequiredState([csHandleValid]);
  Result := WinProcs.GetPixel(FHandle, X, Y);
end;

{$F+}
procedure TCanvas.SetPixel(X: Integer; Y: Integer; Value: TColor);
begin
  Changing;
  RequiredState([csHandleValid]);
  WinProcs.SetPixel(FHandle, X, Y, ColorToRGB(Value));
  Changed;
end;

{$F+}
function TCanvas.GetHandle: Word;
begin
  Changing;
  RequiredState([csHandleValid, csFontValid, csPenValid, csBrushValid]);
  Result := FHandle;
end;

{$F+}
procedure TCanvas.DeselectHandles;
begin
  if (FHandle<>0) and
    (State-[csFontValid,csPenValid,csBrushValid]<>State) then
  begin
    SelectObject(FHandle,StockPen);
    SelectObject(FHandle,StockBrush);
    SelectObject(FHandle,StockFont);
    State:=State-[csFontValid,csPenValid,csBrushValid];
  end;
end;

{$F+}
procedure TCanvas.CreateHandle;
begin
end;

{$F+}
procedure TCanvas.SetHandle(Value: Word);
begin
  if FHandle <> Value then
  begin
    if FHandle <> 0 then
    begin
      DeselectHandles;
      FPenPos := GetPenPos;
      FHandle := 0;
      Exclude(State, csHandleValid);
    end;
    if Value <> 0 then
    begin
      Include(State, csHandleValid);
      FHandle := Value;
      SetPenPos(FPenPos);
    end;
  end;
end;

{$F+}
procedure TCanvas.RequiredState(ReqState: TCanvasState);
var
  NeededState: TCanvasState;
begin
  NeededState := ReqState - State;
  if NeededState <> [] then
  begin
    if csHandleValid in NeededState then
    begin
      CreateHandle;
      if FHandle = 0 then
        raise EInvalidOperation.Create(LoadStr(SNoCanvasHandle));
    end;
    if csFontValid in NeededState then CreateFont;
    if csPenValid in NeededState then CreatePen;
    if csBrushValid in NeededState then CreateBrush;
    State := State + NeededState;
  end;
end;

{$F+}
procedure TCanvas.Changing;
begin
  if Assigned(FOnChanging) then FOnChanging(Self);
end;

{$F+}
procedure TCanvas.Changed;
begin
  if Assigned(FOnChange) then FOnChange(Self);
end;

{$F+}
procedure TCanvas.CreateFont;
begin
  SelectObject(FHandle, FFont.Handle);
  SetTextColor(FHandle, ColorToRGB(FFont.Color));
end;

{$F+}
procedure TCanvas.CreatePen;
begin
  SelectObject(FHandle, FPen.Handle);
  SetROP2(FHandle, PenModes[FPen.Mode]);
end;

{$F+}
procedure TCanvas.CreateBrush;
begin
  UnrealizeObject(FBrush.Handle);
  SelectObject(FHandle, FBrush.Handle);
  SetBkColor(FHandle, ColorToRGB(FBrush.Color));
  if FBrush.Style = bsSolid then
    SetBkMode(FHandle, OPAQUE)
  else
    SetBkMode(FHandle, TRANSPARENT);
end;

{$F+}
procedure TCanvas.FontChanged(AFont: TObject);
begin
  if csFontValid in State then
  begin
    Exclude(State, csFontValid);
    SelectObject(FHandle, StockFont);
  end;
end;

{$F+}
procedure TCanvas.PenChanged(APen: TObject);
begin
  if csPenValid in State then
  begin
    Exclude(State, csPenValid);
    SelectObject(FHandle, StockPen);
  end;
end;

{$F+}
procedure TCanvas.BrushChanged(ABrush: TObject);
begin
  if csBrushValid in State then
  begin
    Exclude(State, csBrushValid);
    SelectObject(FHandle, StockBrush);
  end;
end;

{$F-}
procedure InvalidOperation(Ident: Word);
begin
  raise EInvalidGraphicOperation.Create(LoadStr(Ident));
end;

{$F-}
procedure InvalidGraphic(Ident: Word);
begin
  raise EInvalidGraphic.Create(LoadStr(Ident));
end;

{$F-}
procedure InvalidBitmap;
begin
  InvalidGraphic($F019);
end;

{$F-}
procedure InvalidIcon;
begin
  InvalidGraphic($F01A);
end;

{$F-}
procedure InvalidMetafile;
begin
  InvalidGraphic($F01B);
end;

{$F-}
procedure OutOfResources;
begin
  raise EOutOfResources.Create(LoadStr($F020));
end;

{$F+}
function MemAlloc;
var Mem:THandle;
begin
  if Size<65535 then GetMem(Result,Size)
  else begin
    Mem:=GlobalAlloc(HeapAllocFlags,Size);
    Result:=GlobalLock(Mem);
  end;
end;

{$F-}
function StretchBitmap(Bitmap: HBitmap; Height, Width: Integer;
  Monochrome: Boolean): HBitmap;
var
  ScreenDC, SourceDC, DestDC: HDC;
  OldSourceBitmap, OldDestBitmap: HBitmap;
  BitmapInfo: WinTypes.TBitmap;
  { Native frame has four further bytes with no reads or writes. }
  UnresolvedLocal: array[0..3] of Byte;
begin
  SourceDC := CreateCompatibleDC(0);
  DestDC := CreateCompatibleDC(0);
  GetObject(Bitmap, SizeOf(BitmapInfo), @BitmapInfo);
  if Monochrome then
    Result := CreateBitmap(Width, Height, 1, 1, nil)
  else
  begin
    ScreenDC := GetDC(0);
    if ScreenDC = 0 then OutOfResources;
    try
      Result := CreateCompatibleBitmap(ScreenDC, Width, Height);
      if Result = 0 then OutOfResources;
    finally
      ReleaseDC(0, ScreenDC);
    end;
  end;
  if Result <> 0 then
  begin
    OldSourceBitmap := SelectObject(SourceDC, Bitmap);
    OldDestBitmap := SelectObject(DestDC, Result);
    StretchBlt(DestDC, 0, 0, Width, Height, SourceDC, 0, 0,
      BitmapInfo.bmWidth, BitmapInfo.bmHeight, SRCCOPY);
    if OldSourceBitmap <> 0 then SelectObject(SourceDC, OldSourceBitmap);
    if OldDestBitmap <> 0 then SelectObject(DestDC, OldDestBitmap);
  end;
  DeleteDC(SourceDC);
  DeleteDC(DestDC);
end;

{$F-}
function DIBColorCount(BitCount: Word): Integer;
begin
  case BitCount of
    1, 4, 8: Result := 1 shl BitCount;
  else
    Result := 0;
  end;
end;

{$F-}
function PaletteFromInfoDIB(var Info: TBitmapInfo): HPalette;
var
  Palette: PLogPalette;
  ColorCount, I: Integer;
  PaletteSize: Longint;
  DC: HDC;
  Window: HWnd;
  { Native frame contains this unread region; its original declaration is unknown. }
  UnresolvedLocals: array[0..63] of Byte;
  SystemColorCount, HalfCount: Integer;
begin
  Result := 0;
  with Info do
    if bmiHeader.biClrUsed <> 0 then ColorCount := bmiHeader.biClrUsed
    else ColorCount := DIBColorCount(bmiHeader.biBitCount);
  if ColorCount > 2 then
  begin
    PaletteSize := SizeOf(TLogPalette) + (ColorCount - 1) * SizeOf(TPaletteEntry);
    Palette := MemAlloc(PaletteSize);
    try
      FillChar(Palette^, PaletteSize, 0);
      with Palette^ do
      begin
        palNumEntries := ColorCount;
        palVersion := $300;
        Window := GetFocus;
        DC := GetDC(Window);
        try
          SystemColorCount := GetDeviceCaps(DC, SIZEPALETTE);
          if (ColorCount = 16) and (SystemColorCount >= 16) then
          begin
            GetSystemPaletteEntries(DC, 0, 8, palPalEntry);
            HalfCount := 8;
            GetSystemPaletteEntries(DC, SystemColorCount - HalfCount, HalfCount,
              palPalEntry[HalfCount]);
          end
          else
            for I := 0 to ColorCount - 1 do
            begin
              palPalEntry[I].peRed := Info.bmiColors[I].rgbRed;
              palPalEntry[I].peGreen := Info.bmiColors[I].rgbGreen;
              palPalEntry[I].peBlue := Info.bmiColors[I].rgbBlue;
              palPalEntry[I].peFlags := 0;
            end;
        finally
          ReleaseDC(Window, DC);
        end;
      end;
      Result := CreatePalette(Palette^);
    finally
      FreeMem(Palette, PaletteSize);
    end;
  end;
end;

{$F-}
procedure ReadInfoDIB(Stream: TStream; var Bitmap: HBitmap;
  var Palette: HPalette; HeaderSize, Size: LongInt);
var
  ColorTableSize: Word;
  Window: HWnd;
  DC: HDC;
  Bits: Pointer;
  Header: TBitmapInfoHeader;
  Info: PBitmapInfo;
  OldPalette: HPalette;
  UnresolvedLocal: array[0..3] of Byte;
begin
  Stream.Read(Header.biWidth, SizeOf(Header) - SizeOf(Header.biSize));
  Header.biSize := HeaderSize;
  if Header.biPlanes <> 1 then InvalidBitmap;
  if Header.biClrUsed = 0 then Header.biClrUsed := DIBColorCount(Header.biBitCount);
  ColorTableSize := Header.biClrUsed * SizeOf(TRGBQuad);
  Info := MemAlloc(ColorTableSize + SizeOf(Header));
  try
    with Info^ do
    begin
      bmiHeader := Header;
      Stream.Read(bmiColors, ColorTableSize);
      Palette := PaletteFromInfoDIB(Info^);
      with bmiHeader do
      begin
        Dec(Size, ColorTableSize + SizeOf(Header));
        if (biSizeImage <> 0) and (biSizeImage < Size) then Size := biSizeImage;
      end;
      Bits := MemAlloc(Size);
      try
        Stream.Read(Bits^, Size);
        Window := GetFocus;
        DC := GetDC(Window);
        if DC = 0 then OutOfResources;
        try
          if Palette <> 0 then
          begin
            OldPalette := SelectPalette(DC, Palette, False);
            RealizePalette(DC);
          end
          else OldPalette := 0;
          try
            Bitmap := CreateDIBitmap(DC, Info^.bmiHeader, CBM_INIT, Bits, Info^, DIB_RGB_COLORS);
            if Bitmap = 0 then OutOfResources;
          finally
            if OldPalette <> 0 then SelectPalette(DC, OldPalette, False);
          end;
        finally
          ReleaseDC(Window, DC);
        end;
      finally
        FreeMem(Bits, Size);
      end;
    end;
  finally
    FreeMem(Info, ColorTableSize + SizeOf(Header));
  end;
end;

{$F-}
function PaletteFromCoreDIB(var Info: TCoreDIBInfo): HPalette;
var
  Palette: PLogPalette;
  ColorCount, I: Integer;
  PaletteSize: Longint;
begin
  Result := 0;
  ColorCount := DIBColorCount(Info.bmiHeader.bcBitCount);
  if ColorCount <> 0 then
  begin
    PaletteSize := SizeOf(TLogPalette) + (ColorCount - 1) * SizeOf(TPaletteEntry);
    Palette := MemAlloc(PaletteSize);
    FillChar(Palette^, PaletteSize, 0);
    try
      with Palette^ do
      begin
        palNumEntries := ColorCount;
        palVersion := $300;
        for I := 0 to ColorCount - 1 do
        begin
          palPalEntry[I].peRed := Info.Colors[I].rgbtRed;
          palPalEntry[I].peGreen := Info.Colors[I].rgbtGreen;
          palPalEntry[I].peBlue := Info.Colors[I].rgbtBlue;
          palPalEntry[I].peFlags := 0;
        end;
      end;
      Result := CreatePalette(Palette^);
    finally
      FreeMem(Palette, PaletteSize);
    end;
  end;
end;

{$F-}
procedure ReadCoreDIB(Stream: TStream; var Bitmap: HBitmap;
  var Palette: HPalette; HeaderSize, Size: LongInt);
var
  ColorTableSize: Word;
  Window: HWnd;
  DC: HDC;
  Bits: Pointer;
  Header: TBitmapCoreHeader;
  Info: PCoreDIBInfo;
  OldPalette: HPalette;
  ImageSize: LongInt;
begin
  Stream.Read(Header.bcWidth, SizeOf(Header) - SizeOf(Header.bcSize));
  Header.bcSize := HeaderSize;
  if Header.bcPlanes <> 1 then InvalidBitmap;
  ColorTableSize := DIBColorCount(Header.bcBitCount) * SizeOf(TRGBTriple);
  Info := MemAlloc(ColorTableSize + SizeOf(TCoreDIBInfo));
  try
    with Info^ do
    begin
      bmiHeader := Header;
      Stream.Read(Colors, ColorTableSize);
      Palette := PaletteFromCoreDIB(Info^);
      with bmiHeader do
        ImageSize := ((bcWidth * bcBitCount + 31) shr 5 shl 2) * bcHeight;
      Bits := MemAlloc(ImageSize);
      try
        Stream.Read(Bits^, ImageSize);
        Window := GetFocus;
        DC := GetDC(Window);
        if DC = 0 then OutOfResources;
        try
          OldPalette := 0;
          if Palette <> 0 then
          begin
            OldPalette := SelectPalette(DC, Palette, False);
            RealizePalette(DC);
          end;
          try
            Bitmap := CreateDIBitmap(DC, PBitmapInfoHeader(@bmiHeader)^, CBM_INIT,
              Bits, PBitmapInfo(Info)^, DIB_RGB_COLORS);
            if Bitmap = 0 then OutOfResources;
          finally
            if OldPalette <> 0 then SelectPalette(DC, OldPalette, False);
          end;
        finally
          ReleaseDC(Window, DC);
        end;
      finally
        FreeMem(Bits, ImageSize);
      end;
    end;
  finally
    FreeMem(Info, ColorTableSize + SizeOf(TCoreDIBInfo));
  end;
end;

{$F-}
procedure ReadDIB(Stream: TStream; var Bitmap: HBitmap;
  var Palette: HPalette; Size: LongInt);
var HeaderSize: LongInt;
begin
  Stream.Read(HeaderSize, SizeOf(HeaderSize));
  if HeaderSize = SizeOf(TBitmapInfoHeader) then
    ReadInfoDIB(Stream, Bitmap, Palette, HeaderSize, Size)
  else if HeaderSize = SizeOf(TBitmapCoreHeader) then
    ReadCoreDIB(Stream, Bitmap, Palette, HeaderSize, Size)
  else InvalidBitmap;
end;

{$F-}
function DIBScanlineBytes(Width: LongInt): LongInt;
begin
  Result := (Width + 31) div 32 * 4;
end;

{$F-}
function IconScanlineBytes(Width: LongInt): LongInt;
begin
  Result := (Width + 15) div 16 * 2;
end;

{$F-}
procedure TwoBitsFromDIB(var BI: TBitmapInfoHeader;
  var XorBits, AndBits: HBitmap);
var
  Bitmap: HBitmap;
  Colors: Integer;
  DC: HDC;
  Bits: Pointer;
  ColorTable: PIconDIBColors;
  Height, Width: Integer;
begin
  Width := GetSystemMetrics(SM_CXICON);
  Height := GetSystemMetrics(SM_CYICON);
  with BI do
  begin
    biHeight := biHeight shr 1;
    biSizeImage := DIBScanlineBytes(biWidth * biBitCount) * biHeight;
    Colors := DIBColorCount(biBitCount);
  end;
  DC := GetDC(0);
  if DC = 0 then OutOfResources;
  try
    Bits := Pointer(LongInt(@PBitmapInfo(@BI)^.bmiColors) + Colors * SizeOf(TRGBQuad));
    Bitmap := CreateDIBitmap(DC, BI, CBM_INIT, Bits, PBitmapInfo(@BI)^, DIB_RGB_COLORS);
    if Bitmap = 0 then OutOfResources;
    try
      XorBits := StretchBitmap(Bitmap, Height, Width, False);
    finally
      DeleteObject(Bitmap);
    end;
    with BI do
    begin
      Inc(LongInt(Bits), biSizeImage);
      biBitCount := 1;
      biSizeImage := DIBScanlineBytes(biWidth * biBitCount) * biHeight;
      biClrUsed := 2;
      biClrImportant := 2;
    end;
    ColorTable := @PBitmapInfo(@BI)^.bmiColors;
    ColorTable^[0] := 0;
    ColorTable^[1] := $FFFFFF;
    Bitmap := CreateDIBitmap(DC, BI, CBM_INIT, Bits, PBitmapInfo(@BI)^, DIB_RGB_COLORS);
    if Bitmap = 0 then OutOfResources;
    try
      AndBits := StretchBitmap(Bitmap, Height, Width, True);
    finally
      DeleteObject(Bitmap);
    end;
  finally
    ReleaseDC(0, DC);
  end;
end;

{$F-}
procedure ReadIcon(Stream: TStream; var Icon: HICON; ImageCount: Integer;
  StartOffset: Integer);
type
  PIconRecArray = ^TIconRecArray;
  TIconRecArray = array[0..300] of TIconRec;
var
  List: PIconRecArray;
  HeaderLen, Length: Integer;
  Colors, BitsPerPixel: Word;
  C1, C2, N, Index: Integer;
  IconSize: TPoint;
  DC: HDC;
  BI: PBitmapInfoHeader;
  ResData: Pointer;
  XorBits, AndBits: HBITMAP;
  XorInfo, AndInfo: WinTypes.TBitmap;
  XorMem, AndMem: Pointer;
  XorLen, AndLen: Integer;
begin
  HeaderLen := SizeOf(TIconRec) * ImageCount;
  List := MemAlloc(HeaderLen);
  try
    Stream.Read(List^, HeaderLen);
    IconSize.X := GetSystemMetrics(SM_CXICON);
    IconSize.Y := GetSystemMetrics(SM_CYICON);
    DC := GetDC(0);
    if DC = 0 then OutOfResources;
    try
      BitsPerPixel := GetDeviceCaps(DC, PLANES) * GetDeviceCaps(DC, BITSPIXEL);
      if BitsPerPixel = 24 then
        Colors := 0
      else
        Colors := 1 shl BitsPerPixel;
    finally
      ReleaseDC(0, DC);
    end;
    Index := -1;

    { the following code determines which image most closely matches the
      current device. It is not meant to absolutely match Windows
      (known broken) algorithm }
    C2 := 0;
    for N := 0 to ImageCount - 1 do
    begin
      C1 := List^[N].Colors;
      if C1 = Colors then
      begin
        Index := N;
        Break;
      end
      else if Index = -1 then
      begin
        if C1 <= Colors then
        begin
          Index := N;
          C2 := List^[N].Colors;
        end;
      end
      else
        if C1 > C2 then
          Index := N;
    end;
    if Index = -1 then Index := 0;
    with List^[Index] do
    begin
      if DIBSize >= $FFFF then InvalidIcon;
      BI := MemAlloc(DIBSize);
      try
        Stream.Seek(DIBOffset  - (HeaderLen + StartOffset), 1);
        Stream.Read(BI^, DIBSize);
        TwoBitsFromDIB(BI^, XorBits, AndBits);
        GetObject(AndBits, SizeOf(WinTypes.TBitmap), @AndInfo);
        GetObject(XorBits, SizeOf(WinTypes.TBitmap), @XorInfo);
        with AndInfo do
          AndLen := bmWidthBytes * bmHeight * bmPlanes;
        with XorInfo do
          XorLen :=  bmWidthBytes * bmHeight * bmPlanes;
        Length := AndLen + XorLen;
        ResData := MemAlloc(Length);
        try
          AndMem := ResData;
          with AndInfo do
            XorMem := Pointer(Longint(ResData) + AndLen);
          GetBitmapBits(AndBits, AndLen, AndMem);
          GetBitmapBits(XorBits, XorLen, XorMem);
          DeleteObject(XorBits);
          DeleteObject(AndBits);
          Icon := CreateIcon(HInstance, IconSize.X, IconSize.Y,
            XorInfo.bmPlanes, XorInfo.bmBitsPixel, AndMem, XorMem);
          if Icon = 0 then OutOfResources;
        finally
          FreeMem(ResData, Length);
        end;
      finally
        FreeMem(BI, DIBSize);
      end;
    end;
  finally
    FreeMem(List, HeaderLen);
  end;
end;

{$F-}
function MetafileChecksum(const Header: TPlaceableMetafileHeader): Word;
var P, Last: PMetafileWord;
begin
  Result := 0;
  P := @Header;
  Last := @Header.Checksum;
  while LongInt(P) < LongInt(Last) do
  begin
    Result := Result xor P^;
    Inc(LongInt(P), 2);
  end;
end;

{$F-}
procedure ReadMetafileData(Stream: TStream; var Handle: HMETAFILE; Size: LongInt;
  var Width, Height: Integer; var Inch: Word);
var Header: TPlaceableMetafileHeader; Memory: THandle; Bits: Pointer;
begin
  Stream.Read(Header, SizeOf(Header));
  if (Header.Key <> $9AC6CDD7) or
    (MetafileChecksum(Header) <> Header.Checksum) then InvalidMetafile;
  Dec(Size, SizeOf(Header));
  Memory := GlobalAlloc(GMEM_MOVEABLE, Size);
  try
    Bits := GlobalLock(Memory);
    Stream.Read(Bits^, Size);
    Handle := SetMetaFileBitsBetter(Memory);
    if Handle = 0 then InvalidMetafile;
    Width := Header.Bounds.Right - Header.Bounds.Left;
    Height := Header.Bounds.Bottom - Header.Bounds.Top;
    Inch := Header.Inch;
  except
    GlobalUnlock(Memory);
    GlobalFree(Memory);
    raise;
  end;
end;

{$F-}
procedure InitializeBitmapInfo(Bitmap: HBitmap; var Header: TBitmapInfoHeader;
  Colors: Word);
var
  BitmapInfo: WinTypes.TBitmap;
begin
  GetObject(Bitmap, SizeOf(BitmapInfo), @BitmapInfo);
  with Header do
  begin
    biSize := SizeOf(Header);
    biWidth := BitmapInfo.bmWidth;
    biHeight := BitmapInfo.bmHeight;
    if Colors <> 0 then
      case Colors of
        2: biBitCount := 1;
        16: biBitCount := 4;
        256: biBitCount := 8;
      end
    else biBitCount := BitmapInfo.bmBitsPixel * BitmapInfo.bmPlanes;
    biPlanes := 1;
    biXPelsPerMeter := 0;
    biYPelsPerMeter := 0;
    biClrUsed := 0;
    biClrImportant := 0;
    biCompression := 0;
    if biBitCount in [16, 32] then biBitCount := 24;
    biSizeImage := DIBScanlineBytes(biWidth * biBitCount) * biHeight;
  end;
end;

{$F-}
procedure GetBitmapDIBSizes(Bitmap: HBitmap; var InfoSize: Integer;
  var ImageSize: LongInt; Colors: Word);
var Header: TBitmapInfoHeader;
begin
  InitializeBitmapInfo(Bitmap, Header, Colors);
  case Header.biBitCount of
    24: InfoSize := SizeOf(Header);
  else InfoSize := SizeOf(Header) + (1 shl Header.biBitCount) * SizeOf(TRGBQuad);
  end;
  ImageSize := Header.biSizeImage;
end;

{$F-}
function GetBitmapDIB(Bitmap: HBitmap; Palette: HPalette;
  var BitmapInfo; var Bits; Colors: Word): Boolean;
var
  OldPalette: HPalette;
  Window: HWnd;
  DC: HDC;
begin
  InitializeBitmapInfo(Bitmap, TBitmapInfoHeader(BitmapInfo), Colors);
  OldPalette := 0;
  Window := GetFocus;
  DC := GetDC(Window);
  try
    if Palette <> 0 then
    begin
      OldPalette := SelectPalette(DC, Palette, False);
      RealizePalette(DC);
    end;
    Result := GetDIBits(DC, Bitmap, 0, TBitmapInfoHeader(BitmapInfo).biHeight,
      @Bits, TBitmapInfo(BitmapInfo), DIB_RGB_COLORS) <> 0;
  finally
    if OldPalette <> 0 then SelectPalette(DC, OldPalette, False);
    ReleaseDC(Window, DC);
  end;
end;

{$F-}
function BitmapDIB(Bitmap: HBitmap; Palette: HPalette; Colors: Word;
  var Size: LongInt): Pointer;
var
  InfoSize: Integer;
  ImageSize: LongInt;
  FileHeader: PBitmapFileHeader;
  Info: PBitmapInfo;
  Bits: Pointer;
begin
  if Bitmap = 0 then InvalidBitmap;
  GetBitmapDIBSizes(Bitmap, InfoSize, ImageSize, Colors);
  Size := InfoSize + SizeOf(TBitmapFileHeader) + ImageSize;
  Result := MemAlloc(Size);
  try
    FillChar(Result^, Size, 0);
    FileHeader := Result;
    with FileHeader^ do
    begin
      bfType := $4D42;
      bfSize := Size;
      bfOffBits := InfoSize + SizeOf(TBitmapFileHeader);
    end;
    Info := Pointer(LongInt(FileHeader) + SizeOf(TBitmapFileHeader));
    Bits := Pointer(LongInt(Info) + InfoSize);
    GetBitmapDIB(Bitmap, Palette, Info^, Bits^, Colors);
  except
    FreeMem(Result, Size);
    raise;
  end;
end;

{$F-}
procedure WriteDIB(Stream: TStream; Bitmap: HBitmap; Palette: HPalette;
  WriteSize: Boolean);
var
  Size: LongInt;
  Buffer: Pointer;
begin
  Buffer := BitmapDIB(Bitmap, Palette, 0, Size);
  try
    if WriteSize then Stream.Write(Size, SizeOf(Size));
    Stream.Write(Buffer^, Size);
  finally
    FreeMem(Buffer, Size);
  end;
end;

{$F-}
procedure WriteIcon(Stream: TStream; Icon: HICON; WriteLength: Boolean);
var
  Length, MonoSize, ColorSize: Longint;
  CI: TCursorOrIcon;
  List: TIconRec;
  IconData: Pointer;
  MonoBitmap, ColorBitmap: HBITMAP;
  MonoDIB, ColorDIB: Pointer;
  MonoHeaderSize, ColorHeaderSize: Integer;
  DevicePlanes, BitsPerPixel: Word;
  Height, Width, Colors: Integer;
  DC: HDC;
begin
  FillChar(CI, SizeOf(CI), 0);
  FillChar(List, SizeOf(List), 0);
  IconData := LockResource(Icon);
  if IconData = nil then InvalidIcon;
  DC := GetDC(0);
  if DC = 0 then OutOfResources;
  try
    BitsPerPixel := GetDeviceCaps(DC, BITSPIXEL);
    DevicePlanes := GetDeviceCaps(DC, PLANES);
  finally
    ReleaseDC(0, DC);
  end;
  Width := PNativeIconImage(IconData)^.Width;
  Height := PNativeIconImage(IconData)^.Height;
  MonoDIB := Pointer(Longint(IconData) + SizeOf(TNativeIconImage));
  ColorDIB := Pointer(Longint(MonoDIB) + Height * IconScanlineBytes(Width));
  ColorBitmap := CreateBitmap(Width, Height, DevicePlanes, BitsPerPixel, ColorDIB);
  try
    MonoBitmap := CreateBitmap(Width, Height, 1, 1, MonoDIB);
    try
      Colors := 16;
      if (BitsPerPixel = 1) and (DevicePlanes = 1) then Colors := 2;
      ColorDIB := BitmapDIB(ColorBitmap, 0, Colors, ColorSize);
      try
        MonoDIB := BitmapDIB(MonoBitmap, 0, 2, MonoSize);
        try
          MonoHeaderSize := 62;
          ColorHeaderSize := 14;
          Length := SizeOf(CI) + SizeOf(List) + ColorSize - ColorHeaderSize + MonoSize - MonoHeaderSize;
          if WriteLength then Stream.Write(Length, SizeOf(Length));
          CI.wType := 1;
          CI.Count := 1;
          Stream.Write(CI, SizeOf(CI));
          List.Width := Width;
          List.Height := Height;
          List.Colors := Colors;
          List.DIBSize := MonoSize - MonoHeaderSize + ColorSize - ColorHeaderSize;
          List.DIBOffset := SizeOf(CI) + SizeOf(List);
          Stream.Write(List, SizeOf(List));
          with PBitmapInfoHeader(Pointer(Longint(ColorDIB) + ColorHeaderSize))^ do
            Inc(biHeight, biHeight);
          Stream.Write(Pointer(Longint(ColorDIB) + ColorHeaderSize)^, ColorSize - ColorHeaderSize);
          Stream.Write(Pointer(Longint(MonoDIB) + MonoHeaderSize)^, MonoSize - MonoHeaderSize);
        finally
          FreeMem(MonoDIB, MonoSize);
        end;
      finally
        FreeMem(ColorDIB, ColorSize);
      end;
    finally
      DeleteObject(MonoBitmap);
    end;
  finally
    DeleteObject(ColorBitmap);
  end;
end;

{$F-}
procedure WriteMetafileData(Stream: TStream; Handle: HMETAFILE; WriteSize: Boolean;
  Width, Height: Integer; Inch: Word);
var Header: TPlaceableMetafileHeader; Meta: HMETAFILE; Memory: THandle;
  Bits: Pointer; Size: LongInt;
begin
  FillChar(Header, SizeOf(Header), 0);
  Header.Key := $9AC6CDD7;
  Header.Bounds := Classes.Rect(0, 0, Width, Height);
  Header.Inch := Inch;
  Header.Checksum := MetafileChecksum(Header);
  Meta := CopyMetaFile(Handle, nil);
  if Meta = 0 then OutOfResources;
  try
    Memory := GetMetaFileBits(Meta);
  except
    DeleteMetaFile(Meta);
    raise;
  end;
  try
    Bits := GlobalLock(Memory);
    try
      Size := GlobalSize(Memory) + SizeOf(Header);
      if WriteSize then Stream.Write(Size, SizeOf(Size));
      Stream.Write(Header, SizeOf(Header));
      Stream.Write(Bits^, Size - SizeOf(Header));
    finally
      GlobalUnlock(Memory);
    end;
  finally
    GlobalFree(Memory);
  end;
end;

type
  THandleRegistration = packed record
    Handle: Word;
    RegistrationCount: Word;
  end;
  PHandleRegistration = ^THandleRegistration;
  THandleCache = class(TList)
  private
    procedure FindHandle(Handle: Word; var Index: Integer);
  public
    procedure AddHandle(Handle: Word);
  end;
var
  UnknownHandleCache1, UnknownHandleCache2, UnknownHandleCache3: THandleCache;
  IconHandleCache: THandleCache;
  UnknownGraphicsText1, UnknownGraphicsText2, UnknownGraphicsText3: string[15];

const
  DefaultMetafileFormat: TFileFormatView = (GraphicClass:TMetafile;
    Extension:'WMF'; Unknown08:@UnknownGraphicsText1; Next:nil);
  DefaultIconFormat: TFileFormatView = (GraphicClass:TIcon;
    Extension:'ICO'; Unknown08:@UnknownGraphicsText2; Next:@DefaultMetafileFormat);
  DefaultBitmapFormat: TFileFormatView = (GraphicClass:TBitmap;
    Extension:'BMP'; Unknown08:@UnknownGraphicsText3; Next:@DefaultIconFormat);
  FileFormatList: PFileFormatView = @DefaultBitmapFormat;

{$F+}
procedure THandleCache.FindHandle(Handle: Word; var Index: Integer);
var
  I: Integer;
begin
  Index := -1;
  for I := 0 to Count - 1 do
    if PHandleRegistration(@List^[I])^.Handle = Handle then
    begin
      Index := I;
      Exit;
    end;
end;

{$F+}
procedure THandleCache.AddHandle(Handle: Word);
var
  Index: Integer;
begin
  if Handle = 0 then Exit;
  FindHandle(Handle, Index);
  if Index < 0 then
    Add(Pointer(LongInt(Handle) + $10000))
  else
    Inc(PHandleRegistration(@List^[Index])^.RegistrationCount);
end;

{$F+}
constructor TGraphic.Create;
begin
  inherited Create;
end;

{$F+}
procedure TGraphic.Assign(Source: TPersistent);
begin
  if (Source is TPicture) and (TPicture(Source).Graphic is ClassType) then
    Assign(TPicture(Source).Graphic)
  else
    inherited Assign(Source);
end;

{$F+}
procedure TGraphic.Changed(Sender: TObject);
begin
  FModified := True;
  if Assigned(FOnChange) then FOnChange(Self);
end;

{$F+}
procedure TGraphic.DefineProperties(Filer: TFiler);
begin
  Filer.DefineBinaryProperty('Data', ReadData, WriteData, not Empty);
end;

{$F+}
procedure TGraphic.LoadFromFile(const Filename: string);
var
  Stream: TFileStream;
begin
{$IFDEF ENGLISH}
  Stream := TFileStream.Create(Filename, fmOpenRead);
{$ELSE}
  Stream := TFileStream.Create(Filename, fmOpenRead or fmShareDenyNone);
{$ENDIF}
  try
    LoadFromStream(Stream);
  finally
    Stream.Free;
  end;
end;

{$F+}
procedure TGraphic.SaveToFile(const Filename: string);
var
  Stream: TFileStream;
begin
  Stream := TFileStream.Create(Filename, fmCreate);
  try
    SaveToStream(Stream);
  finally
    Stream.Free;
  end;
end;

{$F+}
procedure TGraphic.ReadData(Stream: TStream);
begin
  LoadFromStream(Stream);
end;

{$F+}
procedure TGraphic.WriteData(Stream: TStream);
begin
  SaveToStream(Stream);
end;

{$F+}
destructor TPicture.Destroy;
begin
  FGraphic.Free;
  inherited Destroy;
end;

{$F+}
procedure TPicture.SetGraphic(Value: TGraphic);
var
  NewGraphic: TGraphic;
begin
  NewGraphic := nil;
  if Value <> nil then
  begin
    NewGraphic := TGraphic(Value.ClassType.Create);
    NewGraphic.Assign(Value);
    NewGraphic.OnChange := Changed;
  end;
  try
    FGraphic.Free;
    FGraphic := NewGraphic;
    Changed(Self);
  except
    NewGraphic.Free;
    raise;
  end;
end;

{$F+}
procedure TPicture.LoadFromFile(const Filename: string);
var
  Ext: TExtension;
  Format: PFileFormatView;
  { Native BP-0A word has no access in the complete body; original role unresolved. }
  Reserved: Integer;
  I: Integer;
  NewGraphic: TGraphic;
begin
  I := Length(Filename);
  while (I > 0) and (Filename[I] <> '.') do Dec(I);
  Ext := '';
  if (Filename[I] = '.') and (Length(Filename) - I <= 3) then
    Ext := UpperCase(Copy(Filename, I + 1, 3));
  Format := FileFormatList;
  while Format <> nil do
    with Format^ do
      if Extension <> Ext then Format := Next
      else
      begin
        NewGraphic := GraphicClass.Create;
        try
          NewGraphic.LoadFromFile(Filename);
        except
          NewGraphic.Free;
          raise;
        end;
        FGraphic.Free;
        FGraphic := NewGraphic;
        FGraphic.OnChange := Changed;
        Changed(Self);
        Exit;
      end;
  raise EInvalidGraphic.Create(FmtLoadStr($F01E, [Ext]));
end;

{$F+}
procedure TPicture.Assign(Source: TPersistent);
begin
  if Source = nil then
    SetGraphic(nil)
  else if Source is TPicture then
    SetGraphic(TPicture(Source).Graphic)
  else if Source is TGraphic then
    SetGraphic(TGraphic(Source))
  else
    inherited Assign(Source);
end;

{$F+}
procedure TPicture.Changed(Sender: TObject);
begin
  if Assigned(FOnChange) then FOnChange(Self);
end;

{$F+}
procedure TPicture.ReadData(Stream: TStream);
var
  CName: string[63];
  Format: PFileFormatView;
  NewGraphic: TGraphic;
begin
  with Stream do
  begin
    Read(CName[0], 1);
    Read(CName[1], Integer(CName[0]));
    Format := FileFormatList;
    while Format <> nil do
      with Format^ do
        if GraphicClass.ClassName <> CName then Format := Next
        else
        begin
          NewGraphic := GraphicClass.Create;
          try
            NewGraphic.ReadData(Stream);
          except
            NewGraphic.Free;
            raise;
          end;
          FGraphic.Free;
          FGraphic := NewGraphic;
          FGraphic.OnChange := Changed;
          Changed(Self);
          Exit;
        end;
  end;
end;

{$F+}
procedure TPicture.WriteData(Stream: TStream);
var
  CName: string[63];
begin
  with Stream do
  begin
    CName := Graphic.ClassName;
    Write(CName, Length(CName) + 1);
    Graphic.WriteData(Stream);
  end;
end;

{$F+}
procedure TPicture.DefineProperties(Filer: TFiler);
begin
  Filer.DefineBinaryProperty('Data', ReadData, WriteData, FGraphic <> nil);
end;

{$F+}
function TPicture.GetWidth: Integer;
begin
  Result := 0;
  if FGraphic <> nil then Result := FGraphic.Width;
end;

{$F+}
function TPicture.GetHeight: Integer;
begin
  Result := 0;
  if FGraphic <> nil then Result := FGraphic.Height;
end;

{$F+}
procedure TMetafileImage.Reference;
begin
  Inc(FRefCount);
end;

{$F+}
procedure TMetafileImage.Release;
begin
  if Self <> nil then
  begin
    Dec(FRefCount);
    if FRefCount = 0 then
    begin
      if FHandle <> 0 then DeleteMetaFile(FHandle);
      Free;
    end;
  end;
end;

{$F+}
destructor TMetafile.Destroy;
begin
  FImage.Release;
  inherited Destroy;
end;

{$F+}
procedure TMetafile.Assign(Source: TPersistent);
begin
  if (Source = nil) or (Source is TMetafile) then
  begin
    FImage.Release;
    if Source <> nil then
      FImage := TMetafile(Source).FImage
    else
      FImage := TMetafileImage.Create;
    FImage.Reference;
    Changed(Self);
  end
  else
    inherited Assign(Source);
end;

{$F+}
procedure TMetafile.UniqueImage;
var Image: TMetafileImage;
begin
  if FImage.FRefCount > 1 then
  begin
    Image := TMetafileImage.Create;
    Image.FHandle := CopyMetaFile(FImage.FHandle, nil);
    Image.FHeight := FImage.FHeight;
    Image.FWidth := FImage.FWidth;
    Image.FInch := FImage.FInch;
    FImage.Release;
    FImage := Image;
    FImage.Reference;
  end;
end;

{$F+}
procedure TMetafile.NewImage;
begin
  FImage.Release;
  FImage := TMetafileImage.Create;
  FImage.Reference;
end;

{$F+}
function TMetafile.GetEmpty: Boolean;
begin
  Result := FImage = nil;
end;

{$F+}
function TMetafile.GetHeight: Integer;
begin
  Result := 0;
  if FImage <> nil then
    with FImage do
    begin
      Result := FHeight;
      if FInch <> 0 then
        Result := MulDiv(FHeight, Screen.PixelsPerInch, FInch);
    end;
end;

{$F+}
function TMetafile.GetWidth: Integer;
begin
  Result := 0;
  if FImage <> nil then
    with FImage do
    begin
      Result := FWidth;
      if FInch <> 0 then
        Result := MulDiv(FWidth, Screen.PixelsPerInch, FInch);
    end;
end;

{$F+}
procedure TMetafile.SetHeight(Value: Integer);
begin
  if FImage = nil then NewImage;
  with FImage do
    if FInch <> 0 then
      Value := MulDiv(Value, FInch, Screen.PixelsPerInch);
  if FImage.FHeight <> Value then
  begin
    UniqueImage;
    FImage.FHeight := Value;
    Changed(Self);
  end;
end;

{$F+}
procedure TMetafile.SetWidth(Value: Integer);
begin
  if FImage = nil then NewImage;
  with FImage do
    if FInch <> 0 then Value := MulDiv(Value, FInch, 96);
  if FImage.FWidth <> Value then
  begin
    UniqueImage;
    FImage.FWidth := Value;
    Changed(Self);
  end;
end;

{$F+}
procedure TMetafile.ReadData(Stream: TStream);
var Size: LongInt;
begin
  NewImage;
  Stream.Read(Size, SizeOf(Size));
  with FImage do ReadMetafileData(Stream, FHandle, Size, FWidth, FHeight, FInch);
  Changed(Self);
end;

{$F+}
procedure TMetafile.WriteData(Stream: TStream);
begin
  if FImage <> nil then
    with FImage do WriteMetafileData(Stream, FHandle, True, FWidth, FHeight, FInch);
end;

{$F+}
procedure TMetafile.Draw(ACanvas: TCanvas; const Rect: TRect);
var SavedDC: Integer; DC: HDC; Origin: TPoint;
begin
  if FImage <> nil then
  begin
    DC := ACanvas.Handle;
    SavedDC := SaveDC(DC);
    SetMapMode(DC, MM_ANISOTROPIC);
    with FImage do SetWindowExtEx(DC, FWidth, FHeight, nil);
    SetViewportExtEx(DC, Rect.Right - Rect.Left, Rect.Bottom - Rect.Top, nil);
    GetViewportOrgEx(DC, @Origin);
    with Rect do SetViewportOrgEx(DC, Origin.X + Left, Origin.Y + Top, nil);
    PlayMetaFile(DC, FImage.FHandle);
    RestoreDC(DC, SavedDC);
  end;
end;

{$F+}
procedure TMetafile.LoadFromStream(Stream: TStream);
begin
  NewImage;
  with FImage do
    ReadMetafileData(Stream, FHandle, Stream.Size - Stream.Position, FWidth, FHeight, FInch);
  Changed(Self);
end;

{$F+}
procedure TMetafile.SaveToStream(Stream: TStream);
begin
  if FImage <> nil then
    with FImage do WriteMetafileData(Stream, FHandle, False, FWidth, FHeight, FInch);
end;

{$F+}
procedure TMetafile.LoadFromClipboardFormat(AFormat: Word; AData: THandle;
      APalette: HPALETTE);
var MetaPict: PMetaFilePict;
begin
  if (AFormat <> CF_METAFILEPICT) or (AData = 0) then InvalidGraphic($F01F);
  MetaPict := GlobalLock(AData);
  try
    NewImage;
    with MetaPict^, FImage do
    begin
      if (xExt < 1) or (yExt < 1) then InvalidGraphic($F01F);
      case mm of
        MM_HIMETRIC, MM_ISOTROPIC, MM_ANISOTROPIC: FInch := 2540;
        MM_HIENGLISH: FInch := 1000;
        MM_LOMETRIC: FInch := 254;
        MM_LOENGLISH: FInch := 100;
        MM_TEXT: FInch := Screen.PixelsPerInch;
        MM_TWIPS: FInch := 1440;
      end;
      FWidth := xExt;
      FHeight := yExt;
      FHandle := CopyMetaFile(hMF, nil);
    end;
  finally
    GlobalUnlock(AData);
  end;
  Changed(Self);
end;

{$F+}
procedure TMetafile.SaveToClipboardFormat(var AFormat: Word; var AData: THandle;
      var APalette: HPALETTE);
const
  Inches: array[0..4] of Integer = (100, 254, 1000, 1440, 2540);
  MapModes: array[0..4] of Integer =
    (MM_LOENGLISH, MM_LOMETRIC, MM_HIENGLISH, MM_TWIPS, MM_HIMETRIC);
var MetaPict: PMetaFilePict; I: Integer;
begin
  if FImage <> nil then
  begin
    AFormat := CF_METAFILEPICT;
    AData := GlobalAlloc(GMEM_MOVEABLE, SizeOf(TMetaFilePict));
    APalette := 0;
    try
      MetaPict := GlobalLock(AData);
      try
        with MetaPict^, FImage do
        begin
          mm := MM_HIMETRIC;
          if FInch = Screen.PixelsPerInch then mm := MM_TEXT
          else
            for I := 0 to 4 do
              if FInch <= Inches[I] then
              begin
                mm := MapModes[I];
                Break;
              end;
          xExt := FWidth;
          yExt := FHeight;
          hMF := CopyMetaFile(FHandle, nil);
        end;
      finally
        GlobalUnlock(AData);
      end;
    except
      GlobalFree(AData);
      raise;
    end;
  end;
end;

var BitmapCanvasList: TList;
type
  TBitmapCanvas = class(TCanvas)
  private
    FBitmap: TBitmap;
    FOldBitmap: HBitmap;
    FOldPalette: HPalette;
    procedure FreeContext;
  protected
    procedure CreateHandle; override;
  public
    constructor Create(ABitmap: TBitmap);
    destructor Destroy; override;
  end;

{$F+}
procedure FreeMemoryContexts;
begin
  while BitmapCanvasList.Count > 0 do
    TBitmapCanvas(BitmapCanvasList[0]).FreeContext;
end;

{$F-}
procedure DeselectBitmap(Bitmap: HBitmap);
var I: Integer;
begin
  for I := BitmapCanvasList.Count - 1 downto 0 do
  begin
    with TBitmapCanvas(BitmapCanvasList[I]) do
      if (FBitmap <> nil) and (FBitmap.FImage.FHandle = Bitmap) then
        FreeContext;
  end;
end;

{$F+}
constructor TBitmapCanvas.Create(ABitmap: TBitmap);
begin
  inherited Create;
  FBitmap:=ABitmap;
end;

{$F+}
destructor TBitmapCanvas.Destroy;
begin
  FreeContext;
  inherited Destroy;
end;

{$F+}
procedure TBitmapCanvas.FreeContext;
var SavedDC: HDC;
begin
  if FHandle <> 0 then
  begin
    if FOldBitmap <> 0 then SelectObject(FHandle, FOldBitmap);
    if FOldPalette <> 0 then SelectPalette(FHandle, FOldPalette, True);
    SavedDC := FHandle;
    Handle := 0;
    DeleteDC(SavedDC);
    BitmapCanvasList.Remove(Self);
  end;
end;

{$F+}
procedure TBitmapCanvas.CreateHandle;
var DC:HDC;
begin
  if FBitmap<>nil then begin
    FBitmap.HandleNeeded;
    DeselectBitmap(FBitmap.FImage.FHandle);
    DC:=CreateCompatibleDC(0);
    if FBitmap.FImage.FHandle<>0 then
      FOldBitmap:=SelectObject(DC,FBitmap.FImage.FHandle)
    else FOldBitmap:=0;
    if FBitmap.FImage.FPalette<>0 then begin
      FOldPalette:=SelectPalette(DC,FBitmap.FImage.FPalette,True);
      RealizePalette(DC);
    end else FOldPalette:=0;
    Handle:=DC;
    BitmapCanvasList.Add(Self);
  end;
end;

{$F+}
procedure TInternalImage.Reference;
begin
  Inc(FRefCount);
end;

{$F+}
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

{$F+}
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

{$F-}
function CopyBitmap(Handle: HBitmap; Palette: HPalette; Width, Height: Integer;
  Canvas: TCanvas; Monochrome: Boolean): HBitmap;
var
  { Native frame reserves 14 bytes with no accesses in this complete body. }
  UnusedFrameBytes: array[0..13] of Byte;
  OldSourceBitmap, OldBitmap: HBitmap;
  ScreenDC, DestDC, SourceDC: HDC;
begin
  Result := 0;
  if (Handle = 0) and ((Width = 0) or (Height = 0)) then Exit;
  ScreenDC := GetDC(0);
  DestDC := CreateCompatibleDC(ScreenDC);
  try
    if Monochrome then
      Result := CreateBitmap(Width, Height, 1, 1, nil)
    else
      Result := CreateCompatibleBitmap(ScreenDC, Width, Height);
    if Result = 0 then OutOfResources;
    try
      OldBitmap := SelectObject(DestDC, Result);
      if Canvas <> nil then
      begin
        WinProcs.FillRect(DestDC, Rect(0, 0, Width, Height), Canvas.Brush.Handle);
        SetTextColor(DestDC, ColorToRGB(Canvas.Font.Color));
        SetBkColor(DestDC, ColorToRGB(Canvas.Brush.Color));
      end
      else PatBlt(DestDC, 0, 0, Width, Height, WHITENESS);
      if Handle <> 0 then
      begin
        SourceDC := CreateCompatibleDC(ScreenDC);
        if SourceDC = 0 then OutOfResources;
        try
          DeselectBitmap(Handle);
          OldSourceBitmap := SelectObject(SourceDC, Handle);
          if Palette <> 0 then
          begin
            SelectPalette(SourceDC, Palette, True);
            RealizePalette(SourceDC);
            SelectPalette(DestDC, Palette, True);
            RealizePalette(DestDC);
          end;
          if Canvas <> nil then
          begin
            SetTextColor(SourceDC, ColorToRGB(Canvas.Font.Color));
            SetBkColor(SourceDC, ColorToRGB(Canvas.Brush.Color));
          end;
          BitBlt(DestDC, 0, 0, Width, Height, SourceDC, 0, 0, SRCCOPY);
          SelectObject(SourceDC, OldSourceBitmap);
        finally
          DeleteDC(SourceDC);
        end;
      end;
    except
      SelectObject(DestDC, OldBitmap);
      DeleteObject(Result);
      raise;
    end;
  finally
    DeleteDC(DestDC);
    ReleaseDC(0, ScreenDC);
  end;
end;

{$F-}
function CopyPalette(Palette: HPalette): HPalette;
var
  Count: Word;
  Size: Integer;
  LogPalette: PLogPalette;
begin
  Result := 0;
  if Palette = 0 then Exit;
  GetObject(Palette, SizeOf(Count), @Count);
  Size := SizeOf(TLogPalette) + (Count - 1) * SizeOf(TPaletteEntry);
  GetMem(LogPalette, Size);
  try
    with LogPalette^ do
    begin
      palVersion := $300;
      palNumEntries := Count;
      GetPaletteEntries(Palette, 0, Count, palPalEntry);
    end;
    Result := CreatePalette(LogPalette^);
  finally
    FreeMem(LogPalette, Size);
  end;
end;

{$F+}
constructor TBitmap.Create;
begin
  inherited Create;
  FImage := TBitmapImage.Create;
  FImage.Reference;
end;

{$F+}
destructor TBitmap.Destroy;
begin
  FImage.Release;
  FCanvas.Free;
  inherited Destroy;
end;

{$F+}
procedure TBitmap.Assign(Source: TPersistent);
begin
  if (Source = nil) or (Source is TBitmap) then
  begin
    if Source <> nil then
    begin
      TBitmap(Source).FImage.Reference;
      FImage.Release;
      FImage := TBitmap(Source).FImage;
    end
    else NewImage(0, 0, 0, 0, False, nil);
    Changed(Self);
  end
  else inherited Assign(Source);
end;

{$F+}
procedure TBitmap.CopyImage(AHandle: Word; APalette: Word;
  AWidth: Integer; AHeight: Integer; AMonochrome: Boolean);
begin
  FreeContext;
  AHandle := CopyBitmap(AHandle, APalette, AWidth, AHeight, FCanvas, AMonochrome);
  try
    APalette := CopyPalette(APalette);
    try
      NewImage(AHandle, APalette, AWidth, AHeight, AMonochrome, nil);
    except
      DeleteObject(APalette);
      raise;
    end;
  except
    DeleteObject(AHandle);
    raise;
  end;
end;

{$F+}
procedure TBitmap.Changing(Sender: TObject);
begin
  FreeImage;
end;

{$F+}
procedure TBitmap.Dormant;
begin
  MemoryImageNeeded;
  FImage.FreeHandle;
end;

{$F+}
procedure TBitmap.Draw(ACanvas: TCanvas; const Rect: TRect);
begin
  Canvas.RequiredState([csHandleValid, csFontValid, csPenValid, csBrushValid]);
  if not Monochrome then SetStretchBltMode(ACanvas.Handle, COLORONCOLOR);
  with Rect, FImage do
    StretchBlt(ACanvas.Handle, Left, Top, Right - Left, Bottom - Top,
      Canvas.FHandle, 0, 0, FWidth, FHeight, ACanvas.CopyMode);
end;

{$F+}
procedure TBitmap.FreeImage;
begin
  with FImage do
    if FRefCount > 1 then
      CopyImage(FHandle, FPalette, FWidth, FHeight, FMonochrome)
    else
    begin
      FMemoryImage.Free;
      FMemoryImage := nil;
    end;
end;

{$F+}
function TBitmap.GetEmpty: Boolean;
begin
  with FImage do
    Result := (FHandle = 0) and (FMemoryImage = nil);
end;

{$F+}
function TBitmap.GetCanvas: TCanvas;
begin
  if FCanvas = nil then
  begin
    HandleNeeded;
    FCanvas := TBitmapCanvas.Create(Self);
    FCanvas.OnChange := Changed;
    FCanvas.OnChanging := Changing;
  end;
  Result := FCanvas;
end;

{$F+}
function TBitmap.GetHandle: Word;
begin
  FreeContext;
  HandleNeeded;
  Changing(Self);
  Result := FImage.FHandle;
end;

{$F+}
function TBitmap.GetHeight: Integer;
begin
  Result := FImage.FHeight;
end;

{$F+}
function TBitmap.GetMonochrome: Boolean;
begin
  Result := FImage.FMonochrome;
end;

{$F+}
function TBitmap.GetPalette: Word;
begin
  Result := FImage.FPalette;
end;

{$F+}
function TBitmap.GetTransparentColor: TColor;
begin
  if Monochrome then Result:=clWhite
  else Result:=Canvas.Pixels[0,Height-1];
  Result:=Result or $02000000;
end;

{$F+}
function TBitmap.GetWidth: Integer;
begin
  Result := FImage.FWidth;
end;

{$F+}
procedure TBitmap.FreeContext;
begin
  if FCanvas <> nil then TBitmapCanvas(FCanvas).FreeContext;
end;

{$F+}
procedure TBitmap.HandleNeeded;
var FileHeader: TBitmapFileHeader;
begin
  with FImage do
  begin
    if FHandle <> 0 then Exit;
    if FMemoryImage = nil then Exit;
    FMemoryImage.Position := 0;
    if FMemoryImage.Size <> 0 then
    begin
      FMemoryImage.Read(FileHeader, SizeOf(FileHeader));
      ReadDIB(FMemoryImage, FHandle, FPalette,
        FMemoryImage.Size - SizeOf(FileHeader));
    end;
  end;
end;

{$F+}
procedure TBitmap.MemoryImageNeeded;
var MemoryStream: TMemoryStream;
begin
  with FImage do
    if FMemoryImage = nil then
    begin
      MemoryStream := TMemoryStream.Create;
      try
        if FHandle <> 0 then WriteDIB(MemoryStream, FHandle, FPalette, False);
        MemoryStream.Position := 0;
      except
        MemoryStream.Free;
        raise;
      end;
      FMemoryImage := MemoryStream;
    end;
end;

{$F+}
procedure TBitmap.LoadFromClipboardFormat(AFormat: Word; AData: THandle;
  APalette: HPalette);
var
  NewBitmap: HBitmap;
  Bitmap: WinTypes.TBitmap;
begin
  if (AFormat <> CF_BITMAP) or (AData = 0) then InvalidGraphic($F01F);
  FreeContext;
  GetObject(AData, SizeOf(Bitmap), @Bitmap);
  NewBitmap := CopyBitmap(AData, APalette, Bitmap.bmWidth, Bitmap.bmHeight,
    nil, (Bitmap.bmPlanes = 1) and (Bitmap.bmBitsPixel = 1));
  try
    APalette := CopyPalette(APalette);
    try
      NewImage(NewBitmap, APalette, Bitmap.bmWidth, Bitmap.bmHeight,
        (Bitmap.bmPlanes = 1) and (Bitmap.bmBitsPixel = 1), nil);
    except
      DeleteObject(APalette);
      raise;
    end;
  except
    DeleteObject(NewBitmap);
    raise;
  end;
  Changed(Self);
end;

{$F+}
procedure TBitmap.LoadFromStream(Stream: TStream);
begin
  ReadStream(Stream.Size - Stream.Position, Stream);
  Changed(Self);
end;

{$F+}
procedure TBitmap.NewImage;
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
    Image.FMemoryImage := NewImage;
  except
    Image.Free;
    raise;
  end;
  FImage.Release;
  FImage := Image;
  FImage.Reference;
end;

{$F+}
procedure TBitmap.ReadData(Stream: TStream);
var Size: LongInt;
begin
  Stream.Read(Size, SizeOf(Size));
  ReadStream(Size, Stream);
  Changed(Self);
end;

{$F+}
procedure TBitmap.ReadStream;
var
  FileHeader: TBitmapFileHeader;
  CoreHeader: TBitmapCoreHeader;
  InfoHeader: TBitmapInfoHeader;
  MemoryStream: TMemoryStream;
  Width, Height: Integer;
  Monochrome: Boolean;
{$IFNDEF ENGLISH}
  SavedPosition: LongInt;
{$ENDIF}
begin
  FreeContext;
  if Size = 0 then
    NewImage(0, 0, 0, 0, False, nil)
  else
  begin
    MemoryStream := TMemoryStream.Create;
    try
{$IFNDEF ENGLISH}
      SavedPosition := Stream.Position;
      Stream.ReadBuffer(FileHeader, SizeOf(FileHeader));
      Stream.Seek(-SizeOf(FileHeader), 1);
      Size := FileHeader.bfSize;
{$ENDIF}
      MemoryStream.SetSize(Size);
      Stream.ReadBuffer(MemoryStream.Memory^, Size);
      MemoryStream.Read(FileHeader, SizeOf(FileHeader));
      if FileHeader.bfType <> $4D42 then InvalidBitmap;
      MemoryStream.Read(Size, SizeOf(Size));
      MemoryStream.Seek(-SizeOf(Size), 1);
      if Size = SizeOf(CoreHeader) then
      begin
        MemoryStream.Read(CoreHeader, SizeOf(CoreHeader));
        Height := CoreHeader.bcHeight;
        Width := CoreHeader.bcWidth;
        Monochrome := (CoreHeader.bcPlanes = 1) and (CoreHeader.bcBitCount = 1);
      end
      else if Size = SizeOf(InfoHeader) then
      begin
        MemoryStream.Read(InfoHeader, SizeOf(InfoHeader));
        Height := InfoHeader.biHeight;
        Width := InfoHeader.biWidth;
        Monochrome := (InfoHeader.biPlanes = 1) and (InfoHeader.biBitCount = 1);
      end
      else InvalidBitmap;
      MemoryStream.Position := 0;
{$IFNDEF ENGLISH}
      Stream.Seek(SavedPosition + FileHeader.bfSize, 0);
{$ENDIF}
      NewImage(0, 0, Width, Height, Monochrome, MemoryStream);
    except
      MemoryStream.Free;
      raise;
    end;
  end;
end;

{$F+}
procedure TBitmap.SetHandle(Value: Word);
var BitmapInfo:WinTypes.TBitmap; APalette:HPalette;
begin
  with FImage do
    if FHandle<>Value then begin
      FreeContext;
      if Value<>0 then GetObject(Value,SizeOf(BitmapInfo),@BitmapInfo)
      else FillChar(BitmapInfo,SizeOf(BitmapInfo),0);
      if FRefCount=1 then begin
        APalette:=FPalette;
        FPalette:=0;
      end else APalette:=CopyPalette(FPalette);
      try
        NewImage(Value,APalette,BitmapInfo.bmWidth,BitmapInfo.bmHeight,
          (BitmapInfo.bmPlanes=1) and (BitmapInfo.bmBitsPixel=1),nil);
      except
        DeleteObject(APalette);
        raise;
      end;
      Changed(Self);
    end;
end;

{$F+}
procedure TBitmap.SetHeight(Value: Integer);
begin
  with FImage do
    if FHeight <> Value then
    begin
      CopyImage(FHandle, FPalette, FWidth, Value, FMonochrome);
      Changed(Self);
    end;
end;

{$F+}
procedure TBitmap.SetMonochrome(Value: Boolean);
begin
  with FImage do
    if Value<>FMonochrome then begin
      CopyImage(FHandle,FPalette,FWidth,FHeight,Value);
      Changed(Self);
    end;
end;

{$F+}
procedure TBitmap.SetWidth(Value: Integer);
begin
  with FImage do
    if FWidth <> Value then
    begin
      CopyImage(FHandle, FPalette, Value, FHeight, FMonochrome);
      Changed(Self);
    end;
end;

{$F+}
procedure TBitmap.WriteData(Stream: TStream);
begin
  WriteStream(Stream, True);
end;

{$F+}
procedure TBitmap.WriteStream(Stream: TStream; WriteSize: Boolean);
var Size: LongInt;
begin
  with FImage do
  begin
    MemoryImageNeeded;
    Size := FMemoryImage.Size;
    if WriteSize then Stream.WriteBuffer(Size, SizeOf(Size));
    if Size <> 0 then Stream.WriteBuffer(FMemoryImage.Memory^, Size);
  end;
end;

{$F+}
procedure TBitmap.SaveToStream(Stream: TStream);
begin
  WriteStream(Stream, False);
end;

{$F+}
procedure TBitmap.SaveToClipboardFormat(var Format: Word; var Data: THandle;
  var APalette: HPalette);
var NewBitmap: HBitmap;
begin
  Format := CF_BITMAP;
  with FImage do
    NewBitmap := CopyBitmap(FHandle, FPalette, FWidth, FHeight, FCanvas, FMonochrome);
  Data := NewBitmap;
  try
    APalette := CopyPalette(FImage.FPalette);
  except
    DeleteObject(NewBitmap);
    raise;
  end;
end;

{$F+}
procedure TIconImage.FreeHandle;
begin
  if FHandle <> 0 then DestroyIcon(FHandle);
  FHandle := 0;
end;

{$F+}
constructor TIcon.Create;
begin
  inherited Create;
  FImage := TIconImage.Create;
  FImage.Reference;
end;

{$F+}
destructor TIcon.Destroy;
begin
  FImage.Release;
  inherited Destroy;
end;

{$F+}
procedure TIcon.Assign(Source: TPersistent);
begin
  if (Source = nil) or (Source is TIcon) then
  begin
    if Source <> nil then
    begin
      TIcon(Source).FImage.Reference;
      FImage.Release;
      FImage := TIcon(Source).FImage;
    end else
      NewImage(0, nil);
    Changed(Self);
  end else
    inherited Assign(Source);
end;

{$F+}
procedure TIcon.Draw(ACanvas: TCanvas; const Rect: TRect);
begin
  with Rect do
  begin
    ACanvas.RequiredState([csHandleValid]);
    DrawIcon(ACanvas.FHandle, Left, Top, Handle);
  end;
end;

{$F+}
function TIcon.GetEmpty: Boolean;
begin
  with FImage do
    Result := (FHandle = 0) and (FMemoryImage = nil);
end;

{$F+}
function TIcon.GetHandle: Word;
begin
  HandleNeeded;
  Result := FImage.FHandle;
end;

{$F+}
function TIcon.GetHeight: Integer;
begin
  Result := GetSystemMetrics(SM_CYICON);
end;

{$F+}
function TIcon.GetWidth: Integer;
begin
  Result := GetSystemMetrics(SM_CXICON);
end;

{$F+}
procedure TIcon.HandleNeeded;
var CI: TIconFileHeader; NewHandle: HIcon;
begin
  with FImage do
  begin
    if FHandle <> 0 then Exit;
    if FMemoryImage = nil then Exit;
    FMemoryImage.Position := 0;
    FMemoryImage.ReadBuffer(CI, SizeOf(CI));
    case CI.wType of
      0: NewHandle := StockIcon;
      1: ReadIcon(FMemoryImage, NewHandle, CI.Count, SizeOf(CI));
    else
      InvalidIcon;
    end;
    FHandle := NewHandle;
  end;
end;

{$F+}
procedure TIcon.ImageNeeded;
var Image: TMemoryStream; CI: TIconFileHeader;
begin
  with FImage do
  begin
    if FMemoryImage <> nil then Exit;
    if FHandle = 0 then InvalidIcon;
    Image := TMemoryStream.Create;
    try
      if GetHandle = StockIcon then
      begin
        FillChar(CI, SizeOf(CI), 0);
        Image.WriteBuffer(CI, SizeOf(CI));
      end
      else
        WriteIcon(Image, Handle, False);
    except
      Image.Free;
      raise;
    end;
    FMemoryImage := Image;
  end;
end;

{$F+}
procedure TIcon.LoadFromStream(Stream: TStream);
var Image: TMemoryStream; CI: TIconFileHeader;
begin
  Image := TMemoryStream.Create;
  try
    Image.SetSize(Stream.Size - Stream.Position);
    Stream.ReadBuffer(Image.Memory^, Image.Size);
    Image.ReadBuffer(CI, SizeOf(CI));
    if not (CI.wType in [0, 1]) then InvalidIcon;
    NewImage(0, Image);
  except
    Image.Free;
    raise;
  end;
  Changed(Self);
end;

{$F+}
procedure TIcon.NewImage(NewHandle: Word; NewImage: TMemoryStream);
var Image: TIconImage;
begin
  Image := TIconImage.Create;
  try
    Image.FHandle := NewHandle;
    Image.FMemoryImage := NewImage;
  except
    Image.Free;
    raise;
  end;
  Image.Reference;
  FImage.Release;
  FImage := Image;
end;

{$F+}
procedure TIcon.SetHandle(Value: Word);
begin
  NewImage(Value, nil);
  Changed(Self);
end;

{$F+}
procedure TIcon.SetHeight(Value: Integer);
begin
  InvalidOperation($F01D);
end;

{$F+}
procedure TIcon.SetWidth(Value: Integer);
begin
  InvalidOperation($F01D);
end;

{$F+}
procedure TIcon.SaveToStream(Stream: TStream);
begin
  ImageNeeded;
  with FImage.FMemoryImage do
    Stream.WriteBuffer(Memory^, Size);
end;

{$F+}
procedure TIcon.SaveToClipboardFormat(var Format: Word; var Data: THandle;
      var APalette: HPALETTE);
begin
  InvalidOperation($F0A8);
end;

{$F+}
constructor TImageList.Create(AWidth, AHeight: Integer);
begin
  inherited Create;
  if (AHeight < 1) or (AWidth < 1) then InvalidOperation($F022);
  FImage := TBitmap.Create;
  FImage.Height := AHeight;
  FMask := TBitmap.Create;
  FInfo := TList.Create;
  FHeight := AHeight;
  FWidth := AWidth;
  FDelta := 4;
end;

{$F+}
destructor TImageList.Destroy;
begin
  FImage.Free;
  FMask.Free;
  FInfo.Free;
  inherited Destroy;
end;

{$F+}
function TImageList.AllocateSpace: Integer;
var NewWidth: LongInt; Offset: Integer;
begin
  Offset := FUsed;
  Inc(FUsed, FWidth);
  if FUsed > FImage.Width then
  begin
    NewWidth := FImage.Width + LongInt(FDelta) * FWidth;
    if NewWidth > 32768 then InvalidOperation($F023);
    FImage.Width := NewWidth;
  end;
  Result := FInfo.Count;
  FInfo.Add(Pointer(LongInt(Offset)));
end;

{$F+}
procedure TImageList.CheckImage(Value: TBitmap);
begin
  if Value = nil then Exit;
  with Value do
    if (Height <> FHeight) or (Width <> FWidth) then InvalidOperation($F024);
end;

{$F+}
function TImageList.Add(Image, Mask: TBitmap): Integer;
begin
  CheckImage(Image);
  CheckImage(Mask);
  Result := AllocateSpace;
  Replace(Result, Image, Mask);
end;

{$F+}
procedure TImageList.Replace(Index: Integer; Image, Mask: TBitmap);
var Info: TImageListEntry;
begin
  CheckImage(Image);
  CheckImage(Mask);
  Info.Value := FInfo[Index];
  if Assigned(Image) then FImage.Canvas.Draw(Info.Offset, 0, Image);
  Info.Masked := Assigned(Mask);
  if Info.Masked then
  begin
    FMask.Monochrome := True;
    FMask.Height := FImage.Height;
    FMask.Width := FImage.Width;
    FMask.Canvas.Draw(Info.Offset, 0, Mask);
  end;
  FInfo[Index] := Info.Value;
end;

{$F+}
procedure TImageList.ReplaceMasked(Index: Integer; Image: TBitmap; MaskColor: TColor);
var Mask, ColorImage: TBitmap;
begin
  CheckImage(Image);
  Mask := TBitmap.Create;
  try
    Mask.Assign(Image);
    Mask.Canvas.Brush.Color := MaskColor;
    Mask.Monochrome := True;
    ColorImage := TBitmap.Create;
    try
      ColorImage.Assign(Image);
      with ColorImage.Canvas do
      begin
        CopyMode := cmSrcAnd;
        Brush.Color := clBlack;
        Font.Color := clWhite;
        Draw(0, 0, Mask);
      end;
      Replace(Index, ColorImage, Mask);
    finally
      ColorImage.Free;
    end;
  finally
    Mask.Free;
  end;
end;

{$F+}
procedure TImageList.Draw(Canvas: TCanvas; X, Y: Integer; Index: Integer);
var
  SourceRect, DestRect: TRect;
  UnusedFrameBytes: array[0..7] of Byte;
  Info: TImageListEntry;
  OldMode: TCopyMode;
  OldText, OldBackground: TColor;
begin
  Info.Value := FInfo[Index];
  DestRect.Left := X;
  DestRect.Top := Y;
  DestRect.Right := X + FWidth;
  DestRect.Bottom := Y + FHeight;
  SourceRect.Left := Info.Offset;
  SourceRect.Top := 0;
  SourceRect.Right := Info.Offset + FWidth;
  SourceRect.Bottom := FHeight;
  with Canvas do
    if not Info.Masked then
    begin
      OldMode := CopyMode;
      CopyRect(DestRect, FImage.Canvas, SourceRect);
      CopyMode := OldMode;
    end
    else
    begin
      OldMode := CopyMode;
      CopyMode := cmSrcAnd;
      OldText := SetTextColor(Handle, clBlack);
      OldBackground := SetBkColor(Handle, clWhite);
      CopyRect(DestRect, FMask.Canvas, SourceRect);
      CopyMode := cmSrcInvert;
      CopyRect(DestRect, FImage.Canvas, SourceRect);
      CopyMode := OldMode;
      SetTextColor(Handle, OldText);
      SetBkColor(Handle, OldBackground);
    end;
end;

{$F+}
procedure InitGraphics;
var DC: HDC;
begin
  DC := CreateCompatibleDC(0);
  ScreenLogPixels := GetDeviceCaps(DC, LOGPIXELSY);
  DeleteDC(DC);
  DefFontData.Height := -MulDiv(10, ScreenLogPixels, 72);
  StockPen := GetStockObject(BLACK_PEN);
  StockBrush := GetStockObject(NULL_BRUSH);
  StockFont := GetStockObject(SYSTEM_FONT);
  StockIcon := LoadIcon(0, IDI_APPLICATION);
  FontManager := TResourceManager.Create(SizeOf(TFontData));
  PenManager := TResourceManager.Create(SizeOf(TPenData));
  BrushManager := TResourceManager.Create(SizeOf(TBrushData));
  BitmapCanvasList := TList.Create;
  UnknownHandleCache1 := THandleCache.Create;
  UnknownHandleCache2 := THandleCache.Create;
  UnknownHandleCache3 := THandleCache.Create;
  IconHandleCache := THandleCache.Create;
  IconHandleCache.AddHandle(StockIcon);
  CanvasList := TList.Create;
  UnknownGraphicsText1 := LoadStr($F052);
  UnknownGraphicsText2 := LoadStr($F053);
  UnknownGraphicsText3 := LoadStr($F054);
  RegisterIntegerConsts(TypeInfo(TColor), IdentToColor, ColorToIdent);
end;

{$F+}
procedure TFont.SetHandle(Value: HFont);
begin
end;

{$F+}
procedure TPen.SetHandle(Value: HPen);
begin
end;

{$F+}
function TBrush.GetBitmap: TBitmap;
begin
end;

{$F+}
procedure TBrush.SetBitmap(Value: TBitmap);
begin
end;

{$F+}
procedure TBrush.SetHandle(Value: HBrush);
begin
end;

{$F+}
function TCanvas.GetClipRect: TRect;
begin
end;

{$F+}
procedure TCanvas.Arc(X1, Y1, X2, Y2, X3, Y3, X4, Y4: Integer);
begin
end;

{$F+}
procedure TCanvas.Chord(X1, Y1, X2, Y2, X3, Y3, X4, Y4: Integer);
begin
end;

{$F+}
procedure TCanvas.DrawFocusRect(const Rect: TRect);
begin
end;

{$F+}
procedure TCanvas.Ellipse(X1, Y1, X2, Y2: Integer);
begin
end;

{$F+}
procedure TCanvas.FloodFill(X, Y: Integer; Color: TColor; FillStyle: TFillStyle);
begin
end;

{$F+}
procedure TCanvas.FrameRect(const Rect: TRect);
begin
end;

{$F+}
procedure TCanvas.Pie(X1, Y1, X2, Y2, X3, Y3, X4, Y4: Integer);
begin
end;

{$F+}
procedure TCanvas.Polygon(const Points: array of TPoint);
begin
end;

{$F+}
procedure TCanvas.Refresh;
begin
end;

{$F+}
procedure TCanvas.RoundRect(X1, Y1, X2, Y2, X3, Y3: Integer);
begin
end;

{$F+}
procedure TCanvas.TextOut(X, Y: Integer; const Text: string);
begin
end;

{$F+}
procedure TCanvas.TextRect(Rect: TRect; X, Y: Integer; const Text: string);
begin
end;

{$F+}
procedure TGraphic.SetModified(Value: Boolean);
begin
end;

{$F+}
procedure TPicture.ForceType(GraphicType: TGraphicClass);
begin
end;

{$F+}
function TPicture.GetBitmap: TBitmap;
begin
end;

{$F+}
function TPicture.GetIcon: TIcon;
begin
end;

{$F+}
function TPicture.GetMetafile: TMetafile;
begin
end;

{$F+}
procedure TPicture.SetBitmap(Value: TBitmap);
begin
end;

{$F+}
procedure TPicture.SetIcon(Value: TIcon);
begin
end;

{$F+}
procedure TPicture.SetMetafile(Value: TMetafile);
begin
end;

{$F+}
procedure TPicture.SaveToFile(const Filename: string);
begin
end;

{$F+}
procedure TPicture.LoadFromClipboardFormat(AFormat: Word; AData: THandle;
      APalette: HPALETTE);
begin
end;

{$F+}
procedure TPicture.SaveToClipboardFormat(var AFormat: Word; var AData: THandle;
      var APalette: HPALETTE);
begin
end;

{$F+}
class function TPicture.SupportsClipboardFormat(AFormat: Word): Boolean;
begin
end;

{$F+}
class procedure TPicture.RegisterFileFormat(const AExtension, ADescription: string;
      AGraphicClass: TGraphicClass);
begin
end;

{$F+}
class procedure TPicture.RegisterClipboardFormat(AFormat: Word;
      AGraphicClass: TGraphicClass);
begin
end;

{$F+}
function TMetafile.GetHandle: Word;
begin
end;

{$F+}
function TMetafile.GetInch: Word;
begin
end;

{$F+}
procedure TMetafile.SetHandle(Value: Word);
begin
end;

{$F+}
procedure TMetafile.SetInch(Value: Word);
begin
end;

{$F+}
constructor TMetafile.Create;
begin
end;

{$F+}
procedure TBitmap.SetPalette(Value: Word);
begin
end;

{$F+}
function TBitmap.ReleaseHandle: HBITMAP;
begin
end;

{$F+}
function TBitmap.ReleasePalette: HPALETTE;
begin
end;

{$F+}
function TIcon.ReleaseHandle: HICON;
begin
end;

{$F+}
function TImageList.GetCount: Integer;
begin
end;

{$F+}
function TImageList.AddMasked(Image: TBitmap; MaskColor: TColor): Integer;
begin
end;

{$F+}
procedure TImageList.Delete(Index: Integer);
begin
end;

{$F+}
function GraphicFilter(GraphicClass: TGraphicClass): string;
begin
end;

{$F+}
function GraphicExtension(GraphicClass: TGraphicClass): string;
begin
end;

{$F+}
function ColorToString(Color: TColor): string;
begin
end;

{$F+}
function StringToColor(S: string): TColor;
begin
end;

{$F+}
procedure GetColorValues(Proc: TGetStrProc);
begin
end;

{$F+}
procedure GetDIBSizes(Bitmap: HBITMAP; var InfoHeaderSize: Integer;
  var ImageSize: Longint);
begin
end;

{$F+}
function GetDIB(Bitmap: HBITMAP; Palette: HPALETTE; var BitmapInfo; var Bits): Boolean;
begin
end;

end.
