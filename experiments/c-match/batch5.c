/* Batch 5: random sample (seed 20261212, first 6 not used in batch 4).
   Written once in the batch 1-4 conventions; no asmopt rule added for it. */
typedef unsigned char Byte;
typedef signed char ShortInt;
typedef unsigned short Word;
typedef Byte far *PByte;

extern void far pascal FreeMem(void far *P, Word Size);
void far pascal ReleaseByteBuffer(PByte far *Buffer)
{ FreeMem(*Buffer, 256); }

typedef struct { PByte Values, XCoordinates, YCoordinates; } TCoordinateQueue;
extern void far pascal ReadByteBuffer(void far *Stream, PByte far *Buffer);
void far pascal ReadCoordinateQueue(void far *StateFile, TCoordinateQueue far *Queue)
{ ReadByteBuffer(StateFile, &Queue->Values); ReadByteBuffer(StateFile, &Queue->XCoordinates);
  ReadByteBuffer(StateFile, &Queue->YCoordinates); }

extern void far pascal InitializeByteBuffer(PByte far *Buffer);
void far pascal InitializeCoordinateQueue(TCoordinateQueue far *Queue)
{ InitializeByteBuffer(&Queue->Values); InitializeByteBuffer(&Queue->XCoordinates);
  InitializeByteBuffer(&Queue->YCoordinates); }

extern Byte near ModeButtonStates[24];
void far pascal ResetModeButtonStates(void)
{ ShortInt ButtonIndex;
  ButtonIndex = 0; goto body;
  next: ButtonIndex++;
  body: ModeButtonStates[ButtonIndex] = 0;
  if (ButtonIndex != 23) goto next;
  ModeButtonStates[22] = 1; }

typedef struct { Byte Pad[0x1b]; int SelectedIndex; int ItemCount; } TListSelection;
Byte far pascal HasValidListSelection(TListSelection far *Selection)
{ Byte Result;
  if (Selection->SelectedIndex > 0 && Selection->SelectedIndex <= Selection->ItemCount) goto t;
  _AL = 0; goto e; t: _AL = 1; e: Result = _AL; return Result; }

/* VCL: TTimer.Enabled's setter takes (Value, Self) in Pascal order. */
typedef struct { Byte Pad[0xc]; long Tag; } TTimer;
typedef struct { Byte Pad[0x194]; TTimer far *WOScrolltimer; } TOverviewForm;
extern TOverviewForm far * near OverviewMapFormPtr;
extern Byte near ActorFrameEnabled;
extern void far pascal TTimer_SetEnabled(Byte Value, TTimer far *Self);
void far pascal StopOverviewHorizontalScroll(void far *UnusedWindow)
{ OverviewMapFormPtr->WOScrolltimer->Tag = 0;
  TTimer_SetEnabled(0, OverviewMapFormPtr->WOScrolltimer);
  ActorFrameEnabled = 1; }
