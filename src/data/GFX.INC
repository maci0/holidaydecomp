{ Canonical initializers and views for the owning game unit. }

const
  CalendarStateVMTAnchor: packed record end = ();
type
  PNativeCalendarState = ^TNativeCalendarState;
  TNativeCalendarState = object(TCalendarState) end;
const
  CalendarMonthLengths: array[0..3, 1..12] of Byte = (
    (31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31),
    (31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31),
    (31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31),
    (31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31));

var
  CalendarStateVMT: UIBASE.TControlVMT0 absolute CalendarStateVMTAnchor;
  BytesCalendarStateVMT: array[0..7] of Byte absolute CalendarStateVMTAnchor;
  ClassSlotIndices: TClassSlotIndices absolute DATEN.ClassSlotIndexBytes;
