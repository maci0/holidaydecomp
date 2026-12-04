unit DATVIEWS;
interface
uses ExtCtrls, Graphics;
type
  TBitmapForm8 = packed record
    Pad17C: array[0..$17B] of Byte;
    Image: TImage;
    Bitmap: TBitmap;
    Flag: ShortInt;
  end;
  PBitmapForm8 = ^TBitmapForm8;
  TScoreBitmapView = packed record
    Pad180: array[0..$17F] of Byte;
    PrimaryBitmap: Pointer;
    PressedActionButtonBitmap: Pointer;
    CategoryToggleBitmap: Pointer;
    SelectedCategoryToggleBitmap: Pointer;
{$IFDEF ENGLISH}
    Pad190: array[0..$1193] of Byte;
{$ELSE}
    Pad190: array[0..$AF7] of Byte;
{$ENDIF}
    HighScoreBackgroundBitmap: Pointer;
    ReturnToOptions: Byte;
  end;
  PScoreBitmapView = ^TScoreBitmapView;
  TBlob8 = packed record
    Pad: array[0..0] of Byte;
  end;
  PBlob8 = ^TBlob8;
  TDisp14 = packed record
    Pad0: array[0..19] of Byte;
    H14: procedure(A0, A1: Pointer);
  end;
  PDisp14 = ^TDisp14;
  TSub292 = packed record
    Pad0: array[0..8] of Byte;
    Disp: PDisp14;
    Rest: array[0..5] of Byte;
  end;
  TRec8 = packed record
    Pad22: array[0..$21] of Byte;
    W22: Word;
    W24: Word;
    Pad26: array[0..$155] of Byte;
    F17C: PBlob8;
    W180: Word;
    F182: string;
    Buf: Pointer;
    P286: Pointer;
    Bitmap28A, Bitmap28E: TBitmap;
    Sub292: TSub292;
    L2A5: LongInt;
  end;
  PRec8 = ^TRec8;
implementation
end.
