/* Batch 4: random sample (seed 20261211, 6 of 234 EXACT procedures of 20-80
   bytes). Written once in the batch 1-3 conventions; no asmopt rule added for it. */
typedef unsigned char Byte;
typedef signed char ShortInt;
typedef unsigned short Word;

extern void near pascal RenderMapColumns(int First, int Last, int Delta);
void far pascal RedrawTopMapRows(int RowCount)
{ if (RowCount > 0) RenderMapColumns(0, 19, -RowCount); }

extern Byte near HoldMouseHistory;
extern Byte near PointerShiftBits;
extern Word near ActiveMapToolMode;
void far pascal ClearMouseHistoryHold(void)
{ HoldMouseHistory = 0;
  if (PointerShiftBits & 8) { switch (ActiveMapToolMode) { case 16: break; } } }

extern Byte near ModeButtonStates[0x18];
extern void far pascal BlockWrite(void far *F, void far *Buf, Word Count, Word far *Result);
void far pascal WriteModeButtonStates(void far *StateFile)
{ BlockWrite(StateFile, (void far *)ModeButtonStates, 0x18, 0); }

typedef struct { Byte far *Values, far *XCoordinates, far *YCoordinates; } TQueuePointers;
extern void far pascal ClearByteBuffer(Byte far * far *Buffer);
void far pascal ClearCoordinateQueue(TQueuePointers far *Queue)
{ ClearByteBuffer(&Queue->Values); ClearByteBuffer(&Queue->XCoordinates); ClearByteBuffer(&Queue->YCoordinates); }

typedef struct { int Left, Width, Height; Byte Pad[0x23]; int Top; } TInfoBoxButton;
extern TInfoBoxButton far * near InfoBoxButtons;
Byte near pascal PointInInfoBoxButton(int X, int Y, ShortInt ButtonIndex)
{ Byte Result; TInfoBoxButton far *With;
  With = &InfoBoxButtons[ButtonIndex];
  if (With->Left <= X && With->Top <= Y && With->Left + With->Width >= X && With->Top + With->Height >= Y)
    Result = 1; else Result = 0;
  return Result; }
