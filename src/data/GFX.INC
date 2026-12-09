{ Canonical initializers and views for the owning game unit. }

const
  CalendarStateVMTAnchor: packed record end = ();
type
  PNativeCalendarState = ^TNativeCalendarState;
  TNativeCalendarState = object(TCalendarState) end;
const
  PadData1600_0000_L014C: array[0..61] of Byte = (
    $1F, $1D, $1F, $1E, $1F, $1E, $1F, $1F, $1E, $1F, $1E, $1F, $1F, $1C, $1F, $1E, $1F, $1E,
    $1F, $1F, $1E, $1F, $1E, $1F, $1F, $1C, $1F, $1E, $1F, $1E, $1F, $1F, $1E, $1F, $1E, $1F,
    $1F, $1C, $1F, $1E, $1F, $1E, $1F, $1F, $1E, $1F, $1E, $1F, $0D, $01, $00, $02, $03, $04,
    $05, $06, $0B, $07, $08, $09, $0A, $00);

var
  CalendarStateVMT: UIBASE.TControlVMT0 absolute CalendarStateVMTAnchor;
  BytesCalendarStateVMT: array[0..7] of Byte absolute CalendarStateVMTAnchor;
  CalendarMonthLengths: array[0..3, 1..12] of Byte absolute PadData1600_0000_L014C;
  ClassSlotIndices: TClassSlotIndices absolute DATEN.ClassSlotIndexBytes;
