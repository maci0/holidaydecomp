{ Canonical initializers and views for the owning game unit. }

const
  ProgressPercentIndicatorVMTAnchor: packed record end = ();
type
  PNativeProgressPercentIndicator = ^TNativeProgressPercentIndicator;
  TNativeProgressPercentIndicator = object(TBitmapPercentIndicator) end;

type
  TByteSet = set of 0..255;
  TOptionWords = packed record EconomyDifficulty, UnresolvedOptionWord: Word; end;
  TControlVMT0 = packed record Size, NegativeSize: Word; Parent: LongInt; end;
  TControlVMT5 = packed record
    Size, NegativeSize: Word; Parent: LongInt;
    Slots: array[0..4] of Pointer;
  end;
  TControlVMT6 = packed record
    Size, NegativeSize: Word; Parent: LongInt;
    Slots: array[0..5] of Pointer;
  end;
  TControlVMT8 = packed record
    Size, NegativeSize: Word; Parent: LongInt;
    Slots: array[0..7] of Pointer;
  end;
  TControlVMT7 = packed record
    Size, NegativeSize: Word; Parent: LongInt;
    Slots: array[0..6] of Pointer;
  end;


var
  ProgressPercentIndicatorVMT: TControlVMT5 absolute ProgressPercentIndicatorVMTAnchor;
  BytesProgressPercentIndicatorVMT: array[0..27] of Byte absolute ProgressPercentIndicatorVMTAnchor;
