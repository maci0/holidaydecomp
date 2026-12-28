{ Canonical initializers and views for the owning game unit. }

const
  ProgressPercentIndicatorVMTAnchor: packed record end = ();
type
  PNativeProgressPercentIndicator = ^TNativeProgressPercentIndicator;
  TNativeProgressPercentIndicator = object(TBitmapPercentIndicator) end;

type
  TByteSet = set of 0..255;
  TOptionWords = packed record EconomyDifficulty, UnusedOptionWord: Word; end;
  TModeButtonBounds = packed record Left, Right: SmallInt; end;
  TModeButtonBoundsTable = array[0..22] of TModeButtonBounds;
  TModeBarGeometry = packed record ImageHeight: SmallInt; Bounds: TModeButtonBoundsTable; end;
  TBuildMenuCycleKeys = packed record
    VisibleRows: array[1..2] of SmallInt;
    PreviousMode, NextMode: array[9..20] of Byte;
  end;
  TConstructionPreviewSprites = packed record
    case Byte of
      0: (UnusedPrefix: array[0..8] of Byte;
          Base: Byte);
      1: (SpriteBase: array[0..9] of Byte;
          Height, Width, SourceX, SourceY, MaskX, MaskY, HeightBias, OffsetX: SmallInt);
  end;
  TControlVMT0 = packed record Size, NegativeSize: Word; Parent: LongInt; end;
  TControlVMT5 = packed record
    Size, NegativeSize: Word; Parent: LongInt;
    Slots: array[0..4] of Pointer;
  end;
  TControlVMT6 = packed record
    Size, NegativeSize: Word; Parent: LongInt;
    Slots: array[0..5] of Pointer;
  end;
  TControlVMT7 = packed record
    Size, NegativeSize: Word; Parent: LongInt;
    Slots: array[0..6] of Pointer;
  end;
  TControlVMT8 = packed record
    Size, NegativeSize: Word; Parent: LongInt;
    Slots: array[0..7] of Pointer;
  end;

var
  ProgressPercentIndicatorVMT: TControlVMT5 absolute ProgressPercentIndicatorVMTAnchor;
