unit SPANDATA;
{ The retail data segment holds the initialized chunks back to back, and several tables start in one chunk
  and end in a later one. The Win32 linker pads each chunk to four bytes, drops unreferenced ones and moves
  units around, so a table that spans chunks is assembled here in storage of its own before the game starts. }
interface

implementation
uses SysUtils, SCHIRM, GFX, KOMPASS, DATEN, SCHLUSS, GELDMENU, UBERMENU, CREDIT;

const
  ChunkBlockBytes = 512;
  Data1600SplitOffset = $14C;
  NewsCategoryTableBytes = 180;
  NewsCategoryStartSize = 30;
  NewsCategoryWords15And16Size = 4;
  NewsCategoryWords15And16Offset = NewsCategoryStartSize;
  NewsCategoryWords17To48Size = 64;
  NewsCategoryWords17To48Offset = NewsCategoryWords15And16Offset + NewsCategoryWords15And16Size;
  NewsCategoryTailOffset = NewsCategoryWords17To48Offset + NewsCategoryWords17To48Size;
  Data3200BaseOffset = $3200;
  FinanceModeAndTaxCycleOffset = $328E;
  Data3200L017COffset = $337C;
  Data3400BaseOffset = $3400;
  SpawnOffsetBackingOffset = $34B0;
  Data3600BaseOffset = $3600;
  EventSiteBackingOffset = $36A0;
  Data3800BaseOffset = $3800;
  Data3A00BaseOffset = $3A00;
  Data3C00BaseOffset = $3C00;
  TerrainPathPointBoundsOffset = $3CF4;
  Data3C00L0180Offset = $3D80;
  SoundReplayDelayOffset = $3DCE;
  Data3E00BaseOffset = $3E00;

procedure CopyChunk(const Chunk; ChunkSize: Integer; var Table; TableSize, Offset: Integer);
begin
  if (Offset < 0) or (ChunkSize <= 0) then raise Exception.Create('Invalid span chunk bounds');
  if Offset + ChunkSize > TableSize then ChunkSize := TableSize - Offset;
  if ChunkSize <= 0 then raise Exception.Create('Data chunk lies outside its table');
  Move(Chunk, PChar(@Table)[Offset], ChunkSize);
end;

{ The chunks at 3200 to 3E24. The method tables between them stay zero. }
procedure CopyAnimationChunks(var Table; TableSize, TableStart: Integer);

  procedure Copy(const Chunk; ChunkSize, ChunkStart: Integer);
  begin
    if (ChunkStart >= TableStart) and (ChunkStart < TableStart + TableSize) then
      CopyChunk(Chunk, ChunkSize, Table, TableSize, ChunkStart - TableStart);
  end;

begin
  Copy(SCHLUSS.Data3200_L0000, SizeOf(SCHLUSS.Data3200_L0000), Data3200BaseOffset);
  Copy(GELDMENU.FinanceModeAndTaxCycleBytes, SizeOf(GELDMENU.FinanceModeAndTaxCycleBytes), FinanceModeAndTaxCycleOffset);
  Copy(UBERMENU.Data3200_L017C, SizeOf(UBERMENU.Data3200_L017C), Data3200L017COffset);
  Copy(UBERMENU.Data3400_L0000, SizeOf(UBERMENU.Data3400_L0000), Data3400BaseOffset);
  Copy(UBERMENU.SpawnOffsetBackingBytes, SizeOf(UBERMENU.SpawnOffsetBackingBytes), SpawnOffsetBackingOffset);
  Copy(UBERMENU.Data3600_L0000, SizeOf(UBERMENU.Data3600_L0000), Data3600BaseOffset);
  Copy(UBERMENU.EventSiteBackingBytes, SizeOf(UBERMENU.EventSiteBackingBytes), EventSiteBackingOffset);
  Copy(UBERMENU.Data3800, SizeOf(UBERMENU.Data3800), Data3800BaseOffset);
  Copy(UBERMENU.Data3A00, SizeOf(UBERMENU.Data3A00), Data3A00BaseOffset);
  Copy(UBERMENU.Data3C00_L0000, SizeOf(UBERMENU.Data3C00_L0000), Data3C00BaseOffset);
  Copy(UBERMENU.TerrainPathPointBoundsBytes, SizeOf(UBERMENU.TerrainPathPointBoundsBytes), TerrainPathPointBoundsOffset);
  Copy(CREDIT.Data3C00_L0180, SizeOf(CREDIT.Data3C00_L0180), Data3C00L0180Offset);
  Copy(CREDIT.SoundReplayDelayHeadBytes, SizeOf(CREDIT.SoundReplayDelayHeadBytes), SoundReplayDelayOffset);
  Copy(CREDIT.Data3E00_L0000, SizeOf(CREDIT.Data3E00_L0000), Data3E00BaseOffset);
end;

{ The map header, playlist and actor lookup tables run on from a full 512-byte chunk, which the linker does not pad. }
procedure CheckAdjacent(const First, Second);
begin
  if PChar(@Second) - PChar(@First) <> ChunkBlockBytes then raise Exception.Create('Data chunks are not adjacent');
end;

initialization
  CopyChunk(DATEN.MapImageHeightAndMenuBytes, SizeOf(DATEN.MapImageHeightAndMenuBytes),
    DATEN.ModeBarGeometry, SizeOf(DATEN.ModeBarGeometry), 0);
  CopyChunk(DATEN.PadData1200_00CA_L0000, SizeOf(DATEN.PadData1200_00CA_L0000),
    DATEN.ModeBarGeometry, SizeOf(DATEN.ModeBarGeometry), SizeOf(DATEN.MapImageHeightAndMenuBytes));

  CopyChunk(SCHIRM.PadData1600_0000_L0000, SizeOf(SCHIRM.PadData1600_0000_L0000),
    SCHIRM.Data1600, SizeOf(SCHIRM.Data1600), 0);
  CopyChunk(GFX.PadData1600_0000_L014C, SizeOf(GFX.PadData1600_0000_L014C),
    SCHIRM.Data1600, SizeOf(SCHIRM.Data1600), Data1600SplitOffset);

  CopyChunk(KOMPASS.NewsCategoryTableStartBytes, NewsCategoryStartSize,
    KOMPASS.NewsCategoryByMessageKind, NewsCategoryTableBytes, 0);
  CopyChunk(KOMPASS.NewsCategoryWords15And16Bytes, NewsCategoryWords15And16Size,
    KOMPASS.NewsCategoryByMessageKind, NewsCategoryTableBytes, NewsCategoryWords15And16Offset);
  CopyChunk(KOMPASS.NewsCategoryWords17To48Bytes, NewsCategoryWords17To48Size,
    KOMPASS.NewsCategoryByMessageKind, NewsCategoryTableBytes, NewsCategoryWords17To48Offset);
  CopyChunk(KOMPASS.Data1A00_0000, SizeOf(KOMPASS.Data1A00_0000),
    KOMPASS.NewsCategoryByMessageKind, NewsCategoryTableBytes, NewsCategoryTailOffset);

  CopyAnimationChunks(SCHLUSS.Data3200, SizeOf(SCHLUSS.Data3200), Data3200BaseOffset);
  CopyAnimationChunks(UBERMENU.Data3600, SizeOf(UBERMENU.Data3600), Data3600BaseOffset);
  CopyAnimationChunks(UBERMENU.Data3C00, SizeOf(UBERMENU.Data3C00), Data3C00BaseOffset);
  CopyAnimationChunks(CREDIT.SoundReplayDelayBytes, SizeOf(CREDIT.SoundReplayDelayBytes), SoundReplayDelayOffset);

  CheckAdjacent(SCHLUSS.Data2E00, SCHLUSS.Data3000);
  CheckAdjacent(SCHLUSS.Data3000, SCHLUSS.Data3200_L0000);
  CheckAdjacent(UBERMENU.Data3A00, UBERMENU.Data3C00_L0000);
end.
