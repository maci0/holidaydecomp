/* Third batch: for/while loops, a System helper call in a loop, a nested
   procedure. Offsets and helper argument order from the reference. */
typedef unsigned char Byte;
typedef unsigned short Word;

extern Byte near MusicTrackEnabledFlags[7];
extern Word near SelectedMusicTrack;
extern long near SavedMusicPosition;
extern Byte near MusicOptionsEnabled;

void far pascal ResetMidiPlaylist(void)
{ int TrackIndex;
  for (TrackIndex = 0; TrackIndex <= 6; TrackIndex++) MusicTrackEnabledFlags[TrackIndex] = 1;
  SelectedMusicTrack = 0; SavedMusicPosition = 12345;
  if (MusicOptionsEnabled != 0) {} }
void far pascal ResetMidiPlaylist_V1(void)
{ int TrackIndex;
  TrackIndex = 0; goto body;
  next: TrackIndex++;
  body: MusicTrackEnabledFlags[TrackIndex] = 1;
  if (TrackIndex != 6) goto next;
  SelectedMusicTrack = 0; SavedMusicPosition = 12345;
  if (MusicOptionsEnabled != 0) {} }

extern long near BidLimits[9];
extern long near pascal ComputeActorAuctionBidLimit(Byte ActorIndex, long Amount);
void far pascal InitializeAuctionBidLimits(long Amount)
{ int ActorIndex;
  for (ActorIndex = 1; ActorIndex <= 8; ActorIndex++)
    BidLimits[ActorIndex] = ComputeActorAuctionBidLimit((Byte)ActorIndex, Amount); }
void far pascal InitializeAuctionBidLimits_V1(long Amount)
{ int ActorIndex;
  ActorIndex = 1; goto body;
  next: ActorIndex++;
  body: BidLimits[ActorIndex] = ComputeActorAuctionBidLimit((Byte)ActorIndex, Amount);
  if (ActorIndex != 8) goto next; }

typedef struct TPlacementNode { Byte Pad[9]; struct TPlacementNode far *Next; } TPlacementNode;
extern TPlacementNode far * near PlacementHead;
extern Word near PlacementNodeCount;
extern void far pascal FreeMem(void far *P, Word Size);   /* System unit helper */
void far pascal FreePlacementList(void)
{ TPlacementNode far *Next;
  while (PlacementHead != 0) { Next = PlacementHead->Next; FreeMem(PlacementHead, 13); PlacementHead = Next; }
  PlacementNodeCount = 0; }
void far pascal FreePlacementList_V1(void)
{ TPlacementNode far *Next;
  top: if (PlacementHead == 0) goto done;
  Next = PlacementHead->Next; FreeMem(PlacementHead, 13); PlacementHead = Next; goto top;
  done: PlacementNodeCount = 0; }

/* Nested procedure: Delphi passes the parent's BP last; outer locals sit below it. */
void near pascal EnterCell(Byte NextTileX, Byte NextTileY, Byte _ss *ParentFrame)
{ ParentFrame[-4] = NextTileX; ParentFrame[-3] = NextTileY; ParentFrame[-2] = 0; }

/* Delphi-order variants: LongInt halves stored low word first, zero through AX. */
void far pascal ResetMidiPlaylist_V2(void)
{ int TrackIndex;
  _AX = 0; TrackIndex = _AX; goto body;
  next: TrackIndex++;
  body: MusicTrackEnabledFlags[TrackIndex] = 1;
  if (TrackIndex != 6) goto next;
  _AX = 0; SelectedMusicTrack = _AX;
  ((Word near *)&SavedMusicPosition)[0] = 12345; ((Word near *)&SavedMusicPosition)[1] = 0;
  if (MusicOptionsEnabled == 0) goto done;
  done: ; }

void far pascal InitializeAuctionBidLimits_V2(long Amount)
{ int ActorIndex;
  ActorIndex = 1; goto body;
  next: ActorIndex++;
  body: ComputeActorAuctionBidLimit((Byte)ActorIndex, Amount);
  _DI = ActorIndex << 2;
  *(Word near *)((char near *)BidLimits + _DI) = _AX; *(Word near *)((char near *)BidLimits + 2 + _DI) = _DX;
  if (ActorIndex != 8) goto next; }

typedef struct { Word Lo, Hi; } TWords;
void far pascal FreePlacementList_V2(void)
{ TWords Next;
  top: if (PlacementHead == 0) goto done;
  Next.Lo = ((TWords far *)&PlacementHead->Next)->Lo; Next.Hi = ((TWords far *)&PlacementHead->Next)->Hi;
  FreeMem(PlacementHead, 13);
  ((TWords near *)&PlacementHead)->Lo = Next.Lo; ((TWords near *)&PlacementHead)->Hi = Next.Hi; goto top;
  done: _AX = 0; PlacementNodeCount = _AX; }
void far pascal FreePlacementList_V3(void)
{ TPlacementNode far *Next;
  top: if (PlacementHead == 0) goto done;
  Next = PlacementHead->Next; FreeMem(PlacementHead, 13); PlacementHead = Next; goto top;
  done: _AX = 0; PlacementNodeCount = _AX; }
