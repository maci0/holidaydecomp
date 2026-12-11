unit DATVIEWS;
interface
uses ExtCtrls, Graphics;
type
  TImageBitmapFormView = packed record
    FormFields: array[0..379] of Byte;
    Image: TImage;
    Bitmap: TBitmap;
    HintKind: ShortInt;
  end;
  PImageBitmapFormView = ^TImageBitmapFormView;
  THighScoreFormView = packed record
    Pad180: array[0..383] of Byte;
    ActionButtonBitmap: Pointer;
    PressedActionButtonBitmap: Pointer;
    CategoryToggleBitmap: Pointer;
    SelectedCategoryToggleBitmap: Pointer;
{$IFDEF ENGLISH}
    Pad190: array[0..4499] of Byte;
{$ELSE}
    Pad190: array[0..2807] of Byte;
{$ENDIF}
    HighScoreBackgroundBitmap: Pointer;
    ReturnToOptions: Byte;
  end;
  PHighScoreFormView = ^THighScoreFormView;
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
    Pad22: array[0..33] of Byte;
    MessageDrawWidth: Word;
    UnusedWordAfterMessageWidth: Word;
    FormFieldsAfterMessageWidth: array[0..341] of Byte;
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
