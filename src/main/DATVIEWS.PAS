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
implementation
end.
