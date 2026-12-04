unit DATVIEWS;
interface
uses ExtCtrls, Graphics;
type
  TImageBitmapFormView = packed record
    Pad17C: array[0..$17B] of Byte;
    Image: TImage;
    Bitmap: TBitmap;
    Flag: ShortInt;
  end;
  PImageBitmapFormView = ^TImageBitmapFormView;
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
  TProgressImageAnchor = packed record
    Pad: array[0..0] of Byte;
  end;
  PProgressImageAnchor = ^TProgressImageAnchor;
  TProgressIndicatorDispatchView = packed record
    Pad0: array[0..19] of Byte;
    Draw: procedure(Receiver, Image: Pointer);
  end;
  PProgressIndicatorDispatchView = ^TProgressIndicatorDispatchView;
  TProgressIndicatorPrefix = packed record
    Pad0: array[0..8] of Byte;
    DispatchStorage: PProgressIndicatorDispatchView;
    Rest: array[0..5] of Byte;
  end;
  TProgressWindowView = packed record
    Pad22: array[0..$21] of Byte;
    MessageDrawWidth: Word;
    UnresolvedWordAfterMessageWidth: Word;
    Pad26: array[0..$155] of Byte;
    Image: PProgressImageAnchor;
    Percent: Word;
    MessageText: string;
    MessageBuffer: Pointer;
    BackgroundBitmap: Pointer;
    PercentBaseBitmap, PercentOverlayBitmap: TBitmap;
    PercentIndicator: TProgressIndicatorPrefix;
    IndicatorPercent: LongInt;
  end;
  PProgressWindowView = ^TProgressWindowView;
implementation
end.
