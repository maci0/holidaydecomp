unit SPANDATA;
{ The retail data segment holds the initialized chunks back to back, and several tables start in one chunk
  and end in a later one. The Win32 linker pads each chunk to four bytes, drops unreferenced ones and moves
  units around, so a table that spans chunks is assembled here in storage of its own before the game starts. }
interface

implementation
uses SysUtils, DATEN;

procedure CopyChunk(const Chunk; ChunkSize: Integer; var Table; TableSize, Offset: Integer);
begin
  if (Offset < 0) or (ChunkSize <= 0) then raise Exception.Create('Invalid span chunk bounds');
  if Offset + ChunkSize > TableSize then ChunkSize := TableSize - Offset;
  if ChunkSize <= 0 then raise Exception.Create('Data chunk lies outside its table');
  Move(Chunk, PChar(@Table)[Offset], ChunkSize);
end;

initialization
  CopyChunk(DATEN.MapImageHeightAndMenuBytes, SizeOf(DATEN.MapImageHeightAndMenuBytes),
    DATEN.ModeBarGeometry, SizeOf(DATEN.ModeBarGeometry), 0);
  CopyChunk(DATEN.PadData1200_00CA_L0000, SizeOf(DATEN.PadData1200_00CA_L0000),
    DATEN.ModeBarGeometry, SizeOf(DATEN.ModeBarGeometry), SizeOf(DATEN.MapImageHeightAndMenuBytes));
end.
