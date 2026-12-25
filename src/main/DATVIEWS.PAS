unit DATVIEWS;
interface
uses ExtCtrls, Graphics{$IFDEF HD_WIN32}, UIBASE{$ENDIF};
type
  TImageBitmapFormView = packed record
    FormFields: array[0..{$IFDEF HD_WIN32}VclFormBytes - 1{$ELSE}379{$ENDIF}] of Byte;
    Image: TImage;
    Bitmap: TBitmap;
    HintKind: ShortInt;
  end;
  PImageBitmapFormView = ^TImageBitmapFormView;
  THighScoreFormView = packed record
    FormAndImageFields: array[0..{$IFDEF HD_WIN32}VclFormBytes + 3{$ELSE}383{$ENDIF}] of Byte;
    ActionButtonBitmap: Pointer;
    PressedActionButtonBitmap: Pointer;
    CategoryToggleBitmap: Pointer;
    SelectedCategoryToggleBitmap: Pointer;
{$IFDEF ENGLISH}
    ButtonsAndCategoryToggles: array[0..4499{$IFDEF HD_WIN32} + 16 * ControlExtraBytes{$ENDIF}] of Byte;
{$ELSE}
    ButtonsAndCategoryToggles: array[0..2807{$IFDEF HD_WIN32} + 10 * ControlExtraBytes{$ENDIF}] of Byte;
{$ENDIF}
    HighScoreBackgroundBitmap: Pointer;
    ReturnToOptions: Byte;
  end;
  PHighScoreFormView = ^THighScoreFormView;
  TProgressImageAnchor = packed record
    OpaqueHead: array[0..0] of Byte;
  end;
  PProgressImageAnchor = ^TProgressImageAnchor;
  TProgressIndicatorDispatchView = packed record
    LeadingDispatchSlots: array[0..19] of Byte;
    Draw: procedure(Receiver, Image: Pointer);
  end;
  PProgressIndicatorDispatchView = ^TProgressIndicatorDispatchView;
  TProgressIndicatorPrefix = packed record
    Top, Left, Width, Height: SmallInt;
    Enabled: Byte;
    DispatchStorage: PProgressIndicatorDispatchView;
    Rest: array[0..5] of Byte;
  end;
  TProgressWindowView = packed record
    LeadingFormFields: array[0..33] of Byte;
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
