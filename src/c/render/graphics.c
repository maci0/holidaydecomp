/* GFX.PAS: spliced routines. */
#include "rtl.h"
#include "vcl.h"
#include "win16.h"
#include "data.h"
#include "game/accounting.h"
#include "game/animation.h"
#include "ui/auction.h"
#include "game/construction.h"
#include "ui/build_menu.h"
#include "render/map_render.h"
#include "game/game_data.h"
#include "ui/file_menu.h"
#include "game/map_queries.h"
#include "ui/end_menu.h"
#include "ui/finance_menu.h"
#include "ui/help.h"
#include "ui/high_scores.h"
#include "ui/info_box.h"
#include "ui/compass.h"
#include "game/map.h"
#include "ui/news_tv.h"
#include "ui/sabotage.h"
#include "ui/main_window.h"
#include "game/sound.h"
#include "game/state_io.h"
#include "ui/overview_map.h"
#include "ui/progress.h"
#include "game/world_objects.h"
#include "render/graphics.h"

/* The effect radius: a sixth of the scale's distance from 100 percent, 1 to half of CoarseMapEffectExtent. */
#define COARSE_EFFECT_RADIUS(Kind)                                                                                     \
    MaxInt32(1, MinInt32((int)((uint16_t)CoarseMapEffectExtent >> 1),                                                  \
                         __abs__(PlacementRules[Kind].CoarseMapScalePercent - 100) / 6))

#ifdef SPLICE
/* ADDRESS: MAIN 0x0006000d */
/* FRAME 770 */
void *TCalendarState__Initialize(uint16_t Vmt, TCalendarTextView *Self)
{
    struct {
        uint8_t Path[256], MonthName[256];
        TText MonthFile;
        uint8_t Unused, MonthIndex;
    } L;
    if (ObjectInit(8)) {
        Self->MonthNames = GetMem(12 * 16);
        AssignText(L.MonthFile,
                   (PStrLoad(L.Path, TextDirectory), PStrCat(L.Path, CODE_LITERAL(2)), L.Path)); /* Monate.txt */
        ResetText(L.MonthFile);
        for (L.MonthIndex = 1;; L.MonthIndex++) {
            if (Eof(L.MonthFile) == 0) {
                READ_LINE(L.MonthFile, L.MonthName);
                PStrStore(L.MonthName, Self->MonthNames + L.MonthIndex * 16 - 16, 15);
            } else
                Halt(0);
            if (L.MonthIndex == 12)
                break;
        }
        CloseText(L.MonthFile);
        Self->Day = 1;
        Self->Month = 1;
        Self->Year = 1996;
    }
    return Self;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000600eb */
void AdvanceCalendarDay(TCalendarTextView *Calendar)
{
    Calendar->Day++;
    if ((_SI = Calendar->Month, _CX = 4, (CalendarMonthLengths[Calendar->Year % _CX] - 1)[_SI]) < Calendar->Day) {
        Calendar->Day = 1;
        Calendar->Month++;
        if (Calendar->Month > 12) {
            Calendar->Year++;
            Calendar->Month = 1;
        }
    }
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00060148 */
/* FRAME 516 */
/* STRING RESULT */
void FormatCalendarDate(uint8_t *Result, TCalendarTextView *Calendar)
{
    struct {
        uint8_t YearText[256], Text[256], Suffix[4];
    } L;
    _AL = LocaleMode;
    if (_AL == 1 || _AL == 2) {
        _AL = Calendar->Day;
        if (_AL == 1 || _AL == 21 || _AL == 31)
            PStrStore(CODE_LITERAL(0x138), L.Suffix, 3); /* st */
        else if (_AL == 2 || _AL == 22)
            PStrStore(CODE_LITERAL(0x13B), L.Suffix, 3); /* nd */
        else if (_AL == 3 || _AL == 23)
            PStrStore(CODE_LITERAL(0x13E), L.Suffix, 3); /* rd */
        else
            PStrStore(CODE_LITERAL(0x141), L.Suffix, 3); /* th */
    } else if (_AL == 0)
        PStrStore(CODE_LITERAL(0x144), L.Suffix, 3); /* . */
    else if (_AL == 3)
        L.Suffix[0] = 0;
    PStrStore((IntToStr(L.Text, (uint32_t)Calendar->Day), PStrCat(L.Text, L.Suffix),
               PStrCat(L.Text, CODE_LITERAL(0x146)), PStrCat(L.Text, Calendar->MonthNames + Calendar->Month * 16 - 16),
               PStrCat(L.Text, CODE_LITERAL(0x146)),
               PStrCat(L.Text, (IntToStr(L.YearText, (uint32_t)Calendar->Year), L.YearText)), L.Text),
              Result, 255);
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060263 */
#define MONTH_WRAP_BIAS 0x1D4BF /* keeps the month non-negative before % 12 */
/* STRING RESULT */
void GetEarlierCalendarMonthName(uint8_t *Result, int32_t MonthsBefore, TCalendarTextView *Calendar)
{
    if (WORD_RIGHT_FIRST(_DX, (Calendar->Year - 1996) * 12, +, Calendar->Month) > MonthsBefore)
        PStrStore((*(TMonthName **)&Calendar->MonthNames -
                   1)[LONG_SUM(1, ((int32_t)(uint16_t)Calendar->Month + MONTH_WRAP_BIAS - MonthsBefore) % 12)],
                  Result, 255);
    else
        PStrStore(Calendar->MonthNames, Result, 255);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000602ef */
/* STRING RESULT */
/* FRAME 256 */
void FormatEarlierCalendarYear(uint8_t *Result, int32_t YearsBefore, TCalendarTextView *Calendar)
{
    uint8_t Temp[256];
    IntToStr(Temp, MaxInt32(1996, (int32_t)Calendar->Year - YearsBefore));
    PStrStore(Temp, Result, 255);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0006032c */
/* STRING RESULT */
void GetCalendarMonthName(uint8_t *Result, TCalendarTextView *Calendar)
{
    PStrStore(Calendar->MonthNames + Calendar->Month * 16 - 16, Result, 255);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060357 */
/* STRING RESULT */
/* FRAME 256 */
void FormatCalendarYear(uint8_t *Result, TCalendarTextView *Calendar)
{
    uint8_t Temp[256];
    IntToStr(Temp, (int32_t)Calendar->Year);
    PStrStore(Temp, Result, 255);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060382 */
uint8_t GetCalendarDay(TCalendarTextView *Calendar)
{
    uint8_t Result;
    Result = Calendar->Day;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060397 */
uint8_t GetCalendarMonth(TCalendarTextView *Calendar)
{
    uint8_t Result;
    Result = Calendar->Month;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000603ac */
uint16_t GetCalendarYear(TCalendarTextView *Calendar)
{
    uint16_t Result;
    Result = Calendar->Year;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000603c1 */
void WriteCalendarDate(void *Stream, TCalendarTextView *Calendar)
{
    BlockWrite(Stream, &Calendar->Day, 1, 0);
    BlockWrite(Stream, &Calendar->Month, 1, 0);
    BlockWrite(Stream, &Calendar->Year, 2, 0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060413 */
void ReadCalendarDate(void *Stream, TCalendarTextView *Calendar)
{
    BlockRead(Stream, &Calendar->Day, 1, 0);
    BlockRead(Stream, &Calendar->Month, 1, 0);
    BlockRead(Stream, &Calendar->Year, 2, 0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060465 */
/* STRING RESULT */
void GetMappedCategoryName(uint8_t *Result, uint8_t ClassID)
{
    if (ClassID >= 2 && ClassID != 7 && ClassID <= 11) {
        if (ClassID <= 10)
            PStrStore(InfoBoxCategoryNames[ClassSlotIndices[ClassID]], Result, 255);
        else
            PStrStore(InfoBoxCategoryNames[7], Result, 255);
    }
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000604e3 */
#define TERRAIN_BASE MAP_CELL(TerrainBaseKindMap, L.ScanX, L.ScanY)
#define TERRAIN_SLOPE MAP_CELL(TerrainSlopeKindMap, L.ScanX, L.ScanY)
#define STRUCTURE MAP_CELL(StructureTileKindMap, L.ScanX, L.ScanY)
#define LAST_PLACED_X (UNFOLDED(Footprints[BuildingKind].Width + OriginX) - 1)
#define LAST_PLACED_Y (UNFOLDED(Footprints[BuildingKind].Height + OriginY) - 1)
#define REQUIRE(Layer, Kind, Status)                                                                                   \
    if (Layer != (Kind))                                                                                               \
    L.ResultCode = Status
#define LEVEL_SLOPE 16
/* FRAME 10 */
uint16_t ValidateTilePlacement(int OriginX, int OriginY, uint8_t BuildingKind, uint8_t Actor, int32_t *Cost)
{
    struct {
        uint16_t ResultCode;
        uint8_t Unused, BaseHeight;
        int ScanX, ScanY;
        uint16_t Result;
    } L;
    L.ResultCode = 0;
    if (OriginX < 0 || OriginY < 0 || LAST_PLACED_X > LAST_MAP_TILE || LAST_PLACED_Y > LAST_MAP_TILE) {
        L.ResultCode = STATUS_OUTSIDE_MAP;
        goto Done;
    }
    *Cost = BuildingPrices[BuildingKind].BasePrice;
    if (GetActorBalance(Actor) < *Cost)
        if (Actor == ACTIVE_COMPANY) {
            L.ResultCode = STATUS_PLAYER_CANNOT_AFFORD;
            goto Done;
        }
    L.BaseHeight = GetMaxCellHeight(OriginX, OriginY);
    for (L.ScanY = OriginY;; L.ScanY++) {
        if (LAST_PLACED_Y < L.ScanY || L.ResultCode != 0)
            break;
        for (L.ScanX = OriginX;; L.ScanX++) {
            if (LAST_PLACED_X < L.ScanX || L.ResultCode != 0)
                break;
            if (GetMinCellHeight(L.ScanX, L.ScanY) < GetMaxCellHeight(L.ScanX, L.ScanY))
                if (PlacementRules[BuildingKind].TerrainPlacementRule == 2 && BuildingKind != PALM_TREE_TILE_KIND) {
                    *Cost = *Cost + UnevenGroundCost;
                    if (GetActorBalance(Actor) < *Cost)
                        if (Actor == ACTIVE_COMPANY)
                            L.ResultCode = STATUS_PLAYER_CANNOT_AFFORD;
                }
            if (L.ResultCode == 0) {
                if (TERRAIN_BASE >= FIRST_ROAD_TERRAIN && TERRAIN_BASE < FIRST_RIVER_BRIDGE_TERRAIN)
                    L.ResultCode = STATUS_ROAD_IN_WAY;
                else if (TERRAIN_BASE >= FIRST_RIVER_BRIDGE_TERRAIN && TERRAIN_BASE <= LAST_RIVER_BRIDGE_TERRAIN)
                    L.ResultCode = STATUS_BRIDGE_IN_WAY;
                else if (TERRAIN_BASE > LAST_RIVER_BRIDGE_TERRAIN)
                    L.ResultCode = STATUS_RIVER_IN_WAY;
                else if (STRUCTURE != 255 && STRUCTURE != PALM_TREE_TILE_KIND) {
                    L.ResultCode = STATUS_BUILDING_IN_WAY;
                    BlockedTileX = L.ScanX;
                    BlockedTileY = L.ScanY;
                } else if (GetMaxCellHeight(L.ScanX, L.ScanY) != L.BaseHeight)
                    L.ResultCode = STATUS_TERRAIN_TOO_UNEVEN;
                else
                    switch (PlacementRules[BuildingKind].TerrainPlacementRule) {
                        case 0:
                            REQUIRE(TERRAIN_BASE, SAND_TERRAIN, STATUS_SAND_ONLY);
                            break;
                        case 1:
                            REQUIRE(TERRAIN_BASE, GRASS_TERRAIN, STATUS_GRASS_ONLY);
                            break;
                        case 2:
                            if (TERRAIN_BASE == WATER_TERRAIN)
                                L.ResultCode = STATUS_WATER_NOT_BUILDABLE;
                            break;
                        case 3:
                            REQUIRE(TERRAIN_BASE, WATER_TERRAIN, STATUS_SHORE_ONLY);
                            break;
                        case 4:
                            if (L.ScanX == OriginX) {
                                REQUIRE(TERRAIN_BASE, SAND_TERRAIN, STATUS_SAND_ONLY);
                            } else
                                REQUIRE(TERRAIN_BASE, WATER_TERRAIN, STATUS_SHORE_ONLY);
                            break;
                        case 5:
                            if (L.ScanY == OriginY) {
                                REQUIRE(TERRAIN_BASE, WATER_TERRAIN, STATUS_SHORE_ONLY);
                            } else
                                REQUIRE(TERRAIN_BASE, SAND_TERRAIN, STATUS_SAND_ONLY);
                            break;
                        case 6:
                            if (L.ScanX == OriginX) {
                                REQUIRE(TERRAIN_BASE, WATER_TERRAIN, STATUS_SHORE_ONLY);
                            } else
                                REQUIRE(TERRAIN_BASE, SAND_TERRAIN, STATUS_SAND_ONLY);
                            break;
                        case 7:
                            if (L.ScanY == OriginY) {
                                REQUIRE(TERRAIN_BASE, SAND_TERRAIN, STATUS_SAND_ONLY);
                            } else
                                REQUIRE(TERRAIN_BASE, WATER_TERRAIN, STATUS_SHORE_ONLY);
                            break;
                    }
            }
            if (L.ResultCode == 0)
                switch (PlacementRules[BuildingKind].SlopePlacementRule) {
                    case 0:
                        REQUIRE(TERRAIN_SLOPE, LEVEL_SLOPE, STATUS_LEVEL_GROUND_REQUIRED);
                        break;
                    case 1:
                        if (TERRAIN_SLOPE >= 8 && TERRAIN_SLOPE <= 11)
                            L.ResultCode = STATUS_TERRAIN_TOO_STEEP;
                        break;
                    case 2:
                        if (TERRAIN_SLOPE < 0U || TERRAIN_SLOPE > 3)
                            L.ResultCode = STATUS_CANNOT_BUILD_HERE;
                        break;
                    case 4:
                        if (L.ScanX == OriginX) {
                            REQUIRE(TERRAIN_SLOPE, LEVEL_SLOPE, STATUS_LEVEL_GROUND_REQUIRED);
                        } else
                            REQUIRE(TERRAIN_SLOPE, 0, STATUS_CANNOT_BUILD_HERE);
                        break;
                    case 5:
                        if (L.ScanY == OriginY) {
                            REQUIRE(TERRAIN_SLOPE, 1, STATUS_CANNOT_BUILD_HERE);
                        } else
                            REQUIRE(TERRAIN_SLOPE, LEVEL_SLOPE, STATUS_LEVEL_GROUND_REQUIRED);
                        break;
                    case 6:
                        if (L.ScanX == OriginX) {
                            REQUIRE(TERRAIN_SLOPE, 2, STATUS_CANNOT_BUILD_HERE);
                        } else
                            REQUIRE(TERRAIN_SLOPE, LEVEL_SLOPE, STATUS_LEVEL_GROUND_REQUIRED);
                        break;
                    case 7:
                        if (L.ScanY == OriginY) {
                            REQUIRE(TERRAIN_SLOPE, LEVEL_SLOPE, STATUS_LEVEL_GROUND_REQUIRED);
                        } else
                            REQUIRE(TERRAIN_SLOPE, 3, STATUS_CANNOT_BUILD_HERE);
                        break;
                    case 8:
                        if (STRUCTURE == PALM_TREE_TILE_KIND)
                            L.ResultCode = STATUS_PALM_ALREADY_HERE;
                        break;
                }
        }
    }
Done:
    L.Result = L.ResultCode;
    return L.Result;
}
#undef TERRAIN_BASE
#undef TERRAIN_SLOPE
#undef STRUCTURE
#undef REQUIRE
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060ad2 */
void InitializeByteBuffer(uint8_t **Buffer)
{
    *Buffer = GetMem(0x100);
    **Buffer = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060af2 */
/* FRAME 2 */
uint8_t AppendByteBufferEntry(uint8_t **Buffer, uint8_t Value)
{
    uint8_t Result;
    if (**Buffer < 254) {
        (**Buffer)++;
        _DL = Value;
        (*Buffer)[**Buffer] = _DL;
        Result = **Buffer;
    } else {
        Result = 255;
    }
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060b3d */
/* FRAME 2 */
uint8_t GetByteBufferEntry(uint8_t **Buffer, uint8_t Index)
{
    uint8_t Result;
    if (GetByteBufferCount(Buffer) >= Index && Index > 0)
        Result = (*Buffer)[Index];
    else
        Result = 255;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060b76 */
/* FRAME 4 */
uint8_t RemoveByteBufferEntry(uint8_t **Buffer, uint8_t Index)
{
    uint8_t Result, Cursor, Last;
    if (GetByteBufferCount(Buffer) >= Index && Index > 0) {
        Result = (*Buffer)[Index];
        _AX = (uint16_t)GetByteBufferCount(Buffer);
        Last = UNFOLDED(_AX - 1);
        _AL = Index;
        if (_AL <= Last) {
            for (Cursor = _AL;; Cursor++) {
                _DL = (*Buffer)[UNFOLDED(Cursor + 1)];
                (*Buffer)[Cursor] = _DL;
                if (Cursor == Last)
                    break;
            }
        }
        (**Buffer)--;
    } else
        Result = 255;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060c01 */
uint8_t GetByteBufferCount(uint8_t **Buffer)
{
    uint8_t Result;
    Result = **Buffer;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060c18 */
void ClearByteBuffer(uint8_t **Buffer)
{
    **Buffer = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060c29 */
void ReleaseByteBuffer(uint8_t **Buffer)
{
    FreeMem((TObject)*Buffer, 0x100);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060c42 */
void WriteByteBuffer(void *Stream, uint8_t **Buffer)
{
    BlockWrite(Stream, *Buffer, 256, 0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060c62 */
void ReadByteBuffer(void *Stream, uint8_t **Buffer)
{
    BlockRead(Stream, *Buffer, 256, 0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060c82 */
void InitializeCoordinateQueue(TCoordinateQueue *Queue)
{
    InitializeByteBuffer(&Queue->Values);
    InitializeByteBuffer(&Queue->XCoordinates);
    InitializeByteBuffer(&Queue->YCoordinates);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060caf */
/* FRAME 2 */
uint8_t AppendCoordinateQueueEntry(TCoordinateQueue *Queue, uint16_t TileY, uint16_t TileX, uint8_t Value)
{
    uint8_t Result;
    if (IsValidPackedMapPoint(MAKE_LONG(TileX, TileY)) != 0) {
        uint8_t Index = AppendByteBufferEntry(&Queue->Values, Value);
        if (Index != 255 && AppendByteBufferEntry(&Queue->XCoordinates, (uint8_t)TileX) == Index &&
            AppendByteBufferEntry(&Queue->YCoordinates, (uint8_t)TileY) == Index)
            Result = Index;
        else
            Result = 255;
    } else {
        Result = 255;
    }
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060d20 */
/* FRAME 2 */
uint8_t GetCoordinateQueueEntry(TCoordinateQueue *Queue, uint8_t Index, TMapPoint *Point)
{
    uint8_t Result;
    Point->X = GetByteBufferEntry(&Queue->XCoordinates, Index);
    Point->Y = GetByteBufferEntry(&Queue->YCoordinates, Index);
    Result = GetByteBufferEntry(&Queue->Values, Index);
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060d71 */
/* FRAME 2 */
uint8_t RemoveCoordinateQueueEntry(TCoordinateQueue *Queue, uint8_t Index)
{
    uint8_t Result;
    uint8_t EntryValue;
    EntryValue = RemoveByteBufferEntry(&Queue->Values, Index);
    if (EntryValue != 255 && RemoveByteBufferEntry(&Queue->YCoordinates, Index) != 255 &&
        RemoveByteBufferEntry(&Queue->XCoordinates, Index) != 255)
        Result = EntryValue;
    else
        Result = 255;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060dcb */
/* FRAME 2 */
uint8_t GetCoordinateQueueCount(TCoordinateQueue *Queue)
{
    uint8_t Result;
    uint8_t Count;
    Count = GetByteBufferCount(&Queue->Values);
    if (GetByteBufferCount(&Queue->XCoordinates) == Count && GetByteBufferCount(&Queue->YCoordinates) == Count)
        Result = Count;
    else
        Result = 255;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060e15 */
void ClearCoordinateQueue(TCoordinateQueue *Queue)
{
    ClearByteBuffer(&Queue->Values);
    ClearByteBuffer(&Queue->XCoordinates);
    ClearByteBuffer(&Queue->YCoordinates);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060e42 */
void ReleaseCoordinateQueue(TCoordinateQueue *Queue)
{
    ReleaseByteBuffer(&Queue->Values);
    ReleaseByteBuffer(&Queue->XCoordinates);
    ReleaseByteBuffer(&Queue->YCoordinates);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060e6f */
void WriteCoordinateQueue(void *StateFile, TCoordinateQueue *Queue)
{
    WriteByteBuffer(StateFile, &Queue->Values);
    WriteByteBuffer(StateFile, &Queue->XCoordinates);
    WriteByteBuffer(StateFile, &Queue->YCoordinates);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060eab */
void ReadCoordinateQueue(void *StateFile, TCoordinateQueue *Queue)
{
    ReadByteBuffer(StateFile, &Queue->Values);
    ReadByteBuffer(StateFile, &Queue->XCoordinates);
    ReadByteBuffer(StateFile, &Queue->YCoordinates);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060ee7 */
/* FRAME 4 */
int32_t ClampNonNegative(int32_t Value)
{
    int32_t Result;
    if (Value <= 0)
        goto f;
    Result = Value;
    goto e;
f:
    Result = 0;
e:
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060f19 */
/* FRAME 4 */
int32_t MaxInt32(int32_t Left, int32_t Right)
{
    int32_t Result;
    if (Left <= Right)
        goto f;
    Result = Left;
    goto e;
f:
    Result = Right;
e:
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060f8d */
/* FRAME 4 */
int32_t SquareInt32(int32_t Value)
{
    int32_t Result;
    Result = Value * Value;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060f53 */
/* FRAME 4 */
int32_t MinInt32(int32_t Left, int32_t Right)
{
    int32_t Result;
    if (Left < Right)
        Result = Left;
    else
        Result = Right;
    return Result;
}
#endif

#define CANVAS_HANDLE(Bitmap) TCanvas__GetHandle(TBitmap__GetCanvas(Bitmap))

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060fb2 */
/* FRAME 4 */
int32_t AbsDifference32(int32_t Left, int32_t Right)
{
    int32_t Result;
    Result = LONG_ABS(Left - Right);
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060fdd */
/* FRAME 518 */
/* STRING RESULT */
void FormatGroupedNumberString(uint8_t *Result, uint8_t *NumberArg)
{
    struct {
        uint8_t Temp[256], UnusedByte, GroupSep;
        int SignLength, SeparatorIndex;
        uint8_t Number[256];
    } L;
    StrParam(L.Number, NumberArg);
    _AL = LocaleMode;
    if (_AL == 0)
        L.GroupSep = '.';
    else if (_AL == 3)
        L.GroupSep = '_';
    else
        L.GroupSep = ',';
    L.SeparatorIndex = L.Number[0] - 2;
    if (L.Number[1] == '-')
        L.SignLength = 1;
    else
        L.SignLength = 0;
    for (;;) {
        if (L.SignLength + 2 > L.SeparatorIndex)
            break;
        SysInsert((SysCharStr(L.Temp, L.GroupSep), L.Temp), L.Number, 255, L.SeparatorIndex);
        L.SeparatorIndex = L.SeparatorIndex - 3;
    }
    PStrStore(L.Number, Result, 255);
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x0006108b */
/* FRAME 518 */
/* STRING RESULT */
void NEAR FormatHundredthsString(uint8_t *Result, uint8_t *NumberArg)
{
    struct {
        uint8_t Temp[256], GroupSep, DecimalSep;
        int SignLength, SeparatorIndex;
        uint8_t Number[256];
    } L;
    StrParam(L.Number, NumberArg);
    _AL = LocaleMode;
    if (_AL == 0) {
        L.DecimalSep = ',';
        L.GroupSep = '.';
    } else if (_AL == 3) {
        L.DecimalSep = '.';
        L.GroupSep = '_';
    } else {
        L.DecimalSep = '.';
        L.GroupSep = ',';
    }
    if (L.Number[1] == '-')
        L.SignLength = 1;
    else
        L.SignLength = 0;
    for (;;) {
        if (L.Number[0] - L.SignLength >= 3)
            break;
        SysInsert(CODE_LITERAL(0x1089), L.Number, 255, L.SignLength + 1); /* 0 */
    }
    L.SeparatorIndex = L.Number[0] - 1;
    SysInsert((SysCharStr(L.Temp, L.DecimalSep), L.Temp), L.Number, 255, L.SeparatorIndex);
    L.SeparatorIndex = L.SeparatorIndex - 5;
    for (;;) {
        if (L.SignLength + 2 > L.SeparatorIndex)
            break;
        SysInsert((SysCharStr(L.Temp, L.GroupSep), L.Temp), L.Number, 255, L.SeparatorIndex);
        L.SeparatorIndex = L.SeparatorIndex - 3;
    }
    PStrStore(L.Number, Result, 255);
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x000611a0 */
#define MAX_LONG 0x7FFFFFFFL
#define APPEND_GROUPED(Joined, Grouped, Number)                                                                        \
    PStrStore(                                                                                                         \
        (PStrLoad(Joined, L.Sign), PStrCat(Joined, (FormatGroupedNumberString(Grouped, Number), Grouped)), Joined),    \
        Result, 255)
/* FRAME 1030 */
/* STRING RESULT */
void FormatScaledInteger(uint8_t *Result, int32_t Value)
{
    struct {
        uint8_t Joined4[256], Temp3[256], Temp2[256], Number[256];
        uint8_t Sign[2];
        int32_t Cents;
    } L;
    if (Value < 0)
        PStrStore(CODE_LITERAL(0x119C), L.Sign, 1); /* '-' */
    else
        L.Sign[0] = 0;
    Value = LONG_ABS(Value);
    if (LONG_GREATER(Value, LONG_QUOTIENT(CurrencyFactor, MAX_LONG))) {
        APPEND_GROUPED(L.Temp3, L.Temp2, (IntToStr(L.Number, LONG_PRODUCT(CurrencyFactor, Value)), L.Number));
        ARM_ENDS();
    } else { /* the product would overflow: scale the cents and the rest apart */
        L.Cents = LONG_PRODUCT(CurrencyFactor, Value % 100);
        Value = LONG_SUM(L.Cents / 100, LONG_PRODUCT(CurrencyFactor, Value / 100));
        L.Cents = L.Cents % 100;
        if (Value == 0) {
            APPEND_GROUPED(L.Temp3, L.Temp2, (IntToStr(L.Number, L.Cents), L.Number));
            ARM_ENDS();
        } else if (L.Cents < 10) {
            APPEND_GROUPED(L.Joined4, L.Temp3,
                           (IntToStr(L.Number, Value), PStrCat(L.Number, CODE_LITERAL(0x119E)), /* '0' */
                            PStrCat(L.Number, (IntToStr(L.Temp2, L.Cents), L.Temp2)), L.Number));
            ARM_ENDS();
        } else {
            APPEND_GROUPED(
                L.Joined4, L.Temp3,
                (IntToStr(L.Number, Value), PStrCat(L.Number, (IntToStr(L.Temp2, L.Cents), L.Temp2)), L.Number));
            ARM_ENDS();
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000613da */
/* FRAME 512 */
/* STRING RESULT */
void FormatScaledHundredths(uint8_t *Result, int32_t Value)
{
    uint8_t Number[256], Formatted[256];
    FormatHundredthsString(Formatted, (IntToStr(Number, LONG_PRODUCT(CurrencyFactor, Value)), Number));
    PStrStore(Formatted, Result, 255);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00061418 */
void CacheBitmapCanvasHandles(void)
{
    PalmAtlasDC = CANVAS_HANDLE(PalmAtlasBitmap);
    HouseAtlasDC = CANVAS_HANDLE(BuildingAtlas1Bitmap);
    Building6Canvas = CANVAS_HANDLE(BuildingAtlas6Bitmap);
    GroundAnimation2Canvas = CANVAS_HANDLE(GroundAnimation2Bitmap);
    Building5Canvas = CANVAS_HANDLE(BuildingAtlas5Bitmap);
    AutoCanvas = CANVAS_HANDLE(AutoBitmap);
    GroundAtlasDC = CANVAS_HANDLE(GroundAtlasBitmap);
    Building9Canvas = CANVAS_HANDLE(BuildingAtlas9Bitmap);
    GroundAnimationCanvas = CANVAS_HANDLE(GroundAnimationBitmap);
    FlightCanvas = CANVAS_HANDLE(AircraftAtlasBitmap);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00061517 */
/* FRAME 2 */
uint8_t PointWithinBounds(int X, int Y, int MinX, int MinY, int MaxX, int MaxY)
{
    uint8_t Result;
    if (X >= MinX && X <= MaxX && Y >= MinY && Y <= MaxY)
        Result = 1;
    else
        Result = 0;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0006154c */
#define FOOTPRINT_WIDTH(Kind) (*(int *)&TileRenderDefinitionsPtr[Kind].FootprintWidth)
/* FRAME 8 */
void NormalizeMapPoint(int32_t Position, TPoint *Point)
{ /* the footprint origin of the tile at Position; Delphi evaluates right operands first */
    int CellOffset;
    uint16_t Kind;
    int Width;
    Kind = StructureTileKindMap[LOW_INT(Position)][HIGH_INT(Position)];
    CellOffset = (_CX = TileRenderDefinitionsPtr[Kind].VariantSpan,
                  TileVisualVariantMap[LOW_INT(Position)][HIGH_INT(Position)]) %
                 (int)_CX;
    Width = FOOTPRINT_WIDTH(Kind);
    Point->X = (_DX = CellOffset % Width, LOW_INT(Position)) - (int)_DX;
    Point->Y = (_DX = CellOffset / Width, HIGH_INT(Position)) - (int)_DX;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000615d2 */
/* FRAME 2 */
uint8_t NEAR IsRegionTileEligible(uint16_t RegionId, uint16_t TileX, uint16_t TileY)
{
    uint8_t Result, Eligible;
    Eligible = 0;
    if (IsValidMapPoint(TileX, TileY) && GetRegionIdAtCell(TileX, TileY) == RegionId) {
        /* FirstRoadTerrainKind..LastRiverBridgeTerrainKind */
        if (TerrainBaseKindMap[TileX][TileY] >= 10 && TerrainBaseKindMap[TileX][TileY] <= 58)
            Eligible = 1;
        else if (StructureTileKindMap[TileX][TileY] <= 127 &&
                 (PlacementRules[StructureTileKindMap[TileX][TileY]].ClassID == 9 ||
                  PlacementRules[StructureTileKindMap[TileX][TileY]].ClassID == 10))
            Eligible = 1;
    }
    Result = Eligible;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000616a2 */
uint8_t GetRegionRoadOrBridgeFlag(uint16_t RegionId, int TileX, int TileY)
{
    uint8_t Result, RoadOrBridgeFlag;
    RoadOrBridgeFlag = 0;
    /* 0x0A..0x3A: FirstRoadTerrainKind..LastRiverBridgeTerrainKind */
    if (IsValidMapPoint(TileX, TileY) && GetRegionIdAtCell(TileX, TileY) == RegionId &&
        TerrainBaseKindMap[TileX][TileY] >= 0x0A && TerrainBaseKindMap[TileX][TileY] <= 0x3A)
        RoadOrBridgeFlag = 1;
    Result = RoadOrBridgeFlag;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00061706 */
/* FRAME 14 */
uint16_t FindEligibleRegionTileDistance(int FirstX, int FirstY, int LastX, int LastY)
{
    uint16_t Result;
    int RegionId, ScanX, ScanY, Distance;
    uint8_t Found;
    int LastScan;
    RegionId = GetRegionIdAtCell(FirstX, FirstY);
    Found = 0;
    Distance = 1;
    for (;;) {
        if (Found != 0 || Distance >= 5)
            break;
        LastScan = LastX + Distance;
        ScanX = FirstX - Distance;
        if (ScanX <= LastScan) {
            for (;; ScanX++) {
                if (IsRegionTileEligible(RegionId, ScanX, FirstY - Distance)) {
                    Found = 1;
                    Result = Distance;
                }
                if (IsRegionTileEligible(RegionId, ScanX, LastY + Distance)) {
                    Found = 1;
                    Result = Distance;
                }
                if (ScanX == LastScan)
                    break;
            }
        }
        LastScan = LastY + Distance - 1;
        ScanY = FirstY - Distance + 1;
        if (ScanY <= LastScan) {
            for (;; ScanY++) {
                if (IsRegionTileEligible(RegionId, FirstX - Distance, ScanY)) {
                    Found = 1;
                    Result = Distance;
                }
                if (IsRegionTileEligible(RegionId, LastX + Distance, ScanY)) {
                    Found = 1;
                    Result = Distance;
                }
                if (ScanY == LastScan)
                    break;
            }
        }
        Distance++;
    }
    if (Found == 0)
        Result = 0xFFFF;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0006180d */
/* FRAME 2 */
uint8_t GetCoarseMapValue(int X, int Y)
{
    uint8_t Result;
    if (X >= 0 && X <= 250 && Y >= 0 && Y <= 250)
        Result = CoarseMapValues[X / 2][Y / 2];
    else
        Result = 0;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0006185d */
#define COARSE_VALUE MAP_CELL(CoarseMapValues, (int)L.CoarseX, (int)L.CoarseY)
/* scales the coarse map values around a tile, by ScalePercent at its centre and by less with the distance from it */
/* FRAME 36 */
void ScaleCoarseMapDiamondAndRedraw(int TileX, int TileY, int32_t ScalePercent, int32_t Radius, uint8_t ReverseScale)
{
    struct {
        int32_t LastCoarseY, LastCoarseX, Unused, Distance, CellPercent, CoarseY, CoarseX, CenterY, CenterX;
    } L;
    if (ScalePercent == 100)
        return;
    L.CenterX = TileX / 2;
    L.CenterY = TileY / 2;
    L.LastCoarseX = MinInt32(LAST_HALF_TILE, L.CenterX + Radius);
    L.CoarseX = MaxInt32(0, L.CenterX - Radius);
    if (L.CoarseX <= L.LastCoarseX) {
        for (;; L.CoarseX++) {
            L.LastCoarseY = MinInt32(LAST_HALF_TILE, L.CenterY + Radius);
            L.CoarseY = MaxInt32(0, L.CenterY - Radius);
            if (L.CoarseY <= L.LastCoarseY) {
                for (;; L.CoarseY++) {
                    L.Distance = LONG_SUM(LONG_ABS(L.CenterY - L.CoarseY), LONG_ABS(L.CenterX - L.CoarseX));
                    L.CellPercent = LONG_QUOTIENT(Radius + 1, LONG_PRODUCT(MaxInt32(0, Radius + 1 - L.Distance),
                                                                           ScalePercent - 100)) +
                                    100;
                    if (ReverseScale != 0)
                        L.CellPercent = (L.CellPercent / 2 + 10000) / L.CellPercent;
                    _CL = (uint8_t)MaxInt32(
                        2, MinInt32(255, (LONG_PRODUCT(L.CellPercent, (uint32_t)COARSE_VALUE) + 50) / 100));
                    COARSE_VALUE = _CL;
                    if (L.CoarseY == L.LastCoarseY)
                        break;
                }
            }
            if (L.CoarseX == L.LastCoarseX)
                break;
        }
    }
    RefreshOverviewCoarseValueArea((uint16_t)MaxInt32(0, (int32_t)TileX - Radius),
                                   (uint16_t)MaxInt32(0, (int32_t)TileY - Radius),
                                   (uint16_t)MinInt32(LAST_MAP_TILE, (int32_t)TileX + Radius),
                                   (uint16_t)MinInt32(LAST_MAP_TILE, (int32_t)TileY + Radius), OverviewMapFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00061ae9 */
/* FRAME 36 */
void NEAR ScaleCoarseMapDiamond(int TileX, int TileY, int32_t ScalePercent, int32_t Radius, uint8_t ReverseScale)
{
    struct {
        int32_t LastCoarseY, LastCoarseX, Unused, Distance, CellPercent, CoarseY, CoarseX, CenterY, CenterX;
    } L;
    if (ScalePercent == 100)
        return;
    L.CenterX = TileX / 2;
    L.CenterY = TileY / 2;
    L.LastCoarseX = MinInt32(LAST_HALF_TILE, L.CenterX + Radius);
    L.CoarseX = MaxInt32(0, L.CenterX - Radius);
    if (L.CoarseX <= L.LastCoarseX) {
        for (;; L.CoarseX++) {
            L.LastCoarseY = MinInt32(LAST_HALF_TILE, L.CenterY + Radius);
            L.CoarseY = MaxInt32(0, L.CenterY - Radius);
            if (L.CoarseY <= L.LastCoarseY) {
                for (;; L.CoarseY++) {
                    L.Distance = LONG_SUM(LONG_ABS(L.CenterY - L.CoarseY), LONG_ABS(L.CenterX - L.CoarseX));
                    L.CellPercent = LONG_QUOTIENT(Radius + 1, LONG_PRODUCT(MaxInt32(0, Radius + 1 - L.Distance),
                                                                           ScalePercent - 100)) +
                                    100;
                    if (ReverseScale != 0)
                        L.CellPercent = (L.CellPercent / 2 + 10000) / L.CellPercent;
                    _CL = (uint8_t)MaxInt32(
                        2, MinInt32(255, (LONG_PRODUCT(L.CellPercent, (uint32_t)COARSE_VALUE) + 50) / 100));
                    COARSE_VALUE = _CL;
                    if (L.CoarseY == L.LastCoarseY)
                        break;
                }
            }
            if (L.CoarseX == L.LastCoarseX)
                break;
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00061d10 */
void ApplyTileCoarseMapEffect(int TileX, int TileY, uint8_t BuildingKind, uint8_t ReverseScale)
{
    ScaleCoarseMapDiamond(Footprints[BuildingKind].Width / 2 + TileX, Footprints[BuildingKind].Height / 2 + TileY,
                          PlacementRules[BuildingKind].CoarseMapScalePercent, COARSE_EFFECT_RADIUS(BuildingKind),
                          ReverseScale);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00061daa */
void ScaleCoarseMapAtPoint(int TileX, int TileY, int32_t ScalePercent)
{
    ScaleCoarseMapDiamond(TileX, TileY, ScalePercent, 3, 0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00061dc6 */
void ApplyTileCoarseMapEffectAndRedraw(int TileX, int TileY, uint8_t BuildingKind, uint8_t ReverseScale)
{
    ScaleCoarseMapDiamondAndRedraw(
        Footprints[BuildingKind].Width / 2 + TileX, Footprints[BuildingKind].Height / 2 + TileY,
        PlacementRules[BuildingKind].CoarseMapScalePercent, COARSE_EFFECT_RADIUS(BuildingKind), ReverseScale);
}
#endif

/* TileRegionIdHalfMap[Col / 2][Row], the row's offset formed first */
#ifdef __BORLANDC__
#define REGION_AT(Col, Row) (_SI = (Row) << 1, *(uint16_t *)((uint8_t *)TileRegionIdHalfMap[(Col) / 2] + _SI))
#else
#define REGION_AT(Col, Row) (TileRegionIdHalfMap[(Col) / 2][Row])
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00061e62 */
/* FRAME 2 */
uint16_t GetRegionIdAtCell(int TileX, int TileY)
{
    uint16_t Result;
    if (TileX < 0 || TileX > LAST_MAP_TILE || TileY < 0 || TileY > LAST_MAP_TILE)
        Result = 0;
    else if (REGION_AT(TileX, TileY) > 0)
        Result = REGION_AT(TileX, TileY);
    else {
        _AL = TerrainSlopeKindMap[TileX][TileY];
        if (_AL == 0)
            Result = REGION_AT(TileX - 1, TileY);
        else if (_AL == 1)
            Result = REGION_AT(TileX, TileY + 1);
        else if (_AL == 2)
            Result = REGION_AT(TileX + 1, TileY);
        else if (_AL == 3)
            Result = REGION_AT(TileX, TileY - 1);
        else
            Result = 0;
    }
    return Result;
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00061f93 */
uint8_t IsValidMapPoint(int X, int Y)
{
    uint8_t Result;
    if (X < 0 || X > 250 || Y < 0 || Y > 250)
        Result = 0;
    else
        Result = 1;
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00061fc2 */
uint8_t IsValidPackedMapPoint(int32_t Position)
{
    uint8_t Result;
    Result = IsValidMapPoint(LOW_WORD(Position), HIGH_WORD(Position));
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00061fdb */
/* a vertex height as a LongInt argument; the tile's corners are its own vertex, its left, upper and upper left one */
#define VERTEX_HEIGHT(X, Y) ((uint16_t)TerrainHeightMap[X][Y])
/* FRAME 2 */
uint8_t GetMaxCellHeight(int TileX, int TileY)
{
    uint8_t Result;
    if (TileX <= 0 || TileX >= 250 || TileY <= 0 || TileY >= 250)
        Result = 0;
    else
        Result = MaxInt32(VERTEX_HEIGHT(TileX, TileY),
                          MaxInt32(VERTEX_HEIGHT(TileX - 1, TileY),
                                   MaxInt32(VERTEX_HEIGHT(TileX, TileY - 1), VERTEX_HEIGHT(TileX - 1, TileY - 1))));
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0006208d */
/* FRAME 2 */
uint8_t GetMinCellHeight(int TileX, int TileY)
{
    uint8_t Result;
    if (TileX <= 0 || TileX >= 250 || TileY <= 0 || TileY >= 250)
        Result = 0;
    else
        Result = MinInt32(VERTEX_HEIGHT(TileX, TileY),
                          MinInt32(VERTEX_HEIGHT(TileX - 1, TileY),
                                   MinInt32(VERTEX_HEIGHT(TileX, TileY - 1), VERTEX_HEIGHT(TileX - 1, TileY - 1))));
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0006213f */
/* FRAME 4 */
void RestoreInfoImageStrip(uint16_t Left, uint16_t Width)
{
    uint16_t DestinationDC, SourceDC;
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(InfoStripBackgroundBitmap));
    DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(MainScreenFormPtr->InfoImage));
    BitBlt(DestinationDC, Left, 0, Width, MainScreenFormPtr->InfoImage->Control.Height, SourceDC, Left, 0, 0x00CC0020L);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000621a8 */
/* FRAME 4 */
void RestoreStatusImageStrip(uint16_t Left, uint16_t Width)
{
    uint16_t DestinationDC, SourceDC;
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(StatusStripBackgroundBitmap));
    DestinationDC = TCanvas__GetHandle(TImage__GetCanvas(MainScreenFormPtr->Statusimage));
    BitBlt(DestinationDC, Left, 0, Width, MainScreenFormPtr->Statusimage->Control.Height, SourceDC, Left, 0,
           0x00CC0020L);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00062211 */
void DrawSignedInfoText(uint8_t *SArg)
{
    uint8_t S[256];
    StrParam(S, SArg);
    RestoreInfoImageStrip(0, 152);
    if (S[1] == 0x2D)
        DrawBitmapText(*(TObject *)&MainScreenFormPtr->InfoImage, 11, 4, 1, 120, 1, 2, S);
    else
        DrawBitmapText(*(TObject *)&MainScreenFormPtr->InfoImage, 10, 4, 1, 120, 1, 2, S);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0006228d */
void DrawRightInfoText(uint8_t *SArg)
{
    uint8_t S[256];
    StrParam(S, SArg);
    RestoreInfoImageStrip(400, 640);
    DrawBitmapText(*(TObject *)&MainScreenFormPtr->InfoImage, 10, 450, 1, 182, 1, 2, S);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000622de */
void DrawStatusText(uint8_t *SArg)
{
    uint8_t S[256];
    StrParam(S, SArg);
    RestoreStatusImageStrip(0, 220);
    DrawBitmapText(*(TObject *)&MainScreenFormPtr->Statusimage, 11, 2, 0, 200, 1, 1, S);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0006232d */
void ShowStatusMessage(uint16_t MessageIndex)
{
    StatusMessageTicks = 20;
    DrawStatusText((StatusMessagesPtr - 1)[MessageIndex]);
    PlaySoundEffect(12);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0006235a */
/* FRAME 258 */
void ShowTileStatusMessage(uint16_t TileY, uint16_t TileX)
{
    uint8_t Kind;
    uint8_t Temp[256];
    Kind = StructureTileKindMap[TileX][TileY];
    if (Kind < 127) {
        if (Kind != 12) { /* a palm tree */
            StatusMessageTicks = 20;
            PStrLoad(Temp, BuildingShortNames[Kind]);
            PStrCat(Temp, CODE_LITERAL(0x2358)); /* a space */
            PStrCat(Temp, (StatusMessagesPtr - 1)[30]);
            DrawStatusText(Temp);
            PlaySoundEffect(12);
        }
    } else
        ShowStatusMessage(1);
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000623d3 */
#define GLYPH (L.Text[L.CharacterIndex])
#define GLYPH_ADVANCE FontGlyphAdvanceBytes[GLYPH]
#define LINE L.Lines[L.LineIndex]
#define MAXIMUM_TEXT_LINES 10
#define GLYPH_WIDTH 12
#define GLYPH_HEIGHT 14
#define UNUSED_WIDTH (Width - L.WidthOrCursorX)
#define UNUSED_WIDTH_WITHOUT_GLYPH RIGHT_FIRST(_DX, UNUSED_WIDTH, -, GLYPH_ADVANCE)
/* the line's start for text centred (1), right (2) or left aligned in the width left over */
#define ALIGN_LINE(CentredSpace, RightSpace)                                                                           \
    _AX = TextAlignment;                                                                                               \
    if (_AX == 1)                                                                                                      \
        LINE.OffsetX = (CentredSpace) / 2;                                                                             \
    else if (_AX == 2)                                                                                                 \
        LINE.OffsetX = RightSpace;                                                                                     \
    else                                                                                                               \
        LINE.OffsetX = 0;
/* FRAME 314 */
void DrawBitmapText(TObject Image, uint16_t FontIndex, int Left, int Top, int Width, uint8_t RefreshAfterDraw,
                    uint16_t TextAlignment, void *TextArg)
{
    struct {
        int LastCharacter, LastLine;
        uint8_t FitsFirstLine, NoWordBreak;
        struct {
            int EndIndex, OffsetX;
        } Lines[MAXIMUM_TEXT_LINES];
        int SavedWidthOrLineCount, LineIndex, WidthOrCursorX, BreakOrLineIndex, CharacterIndex;
        uint16_t TargetCanvas;
        uint8_t Text[256];
    } L;
    StrParam(L.Text, TextArg);
    if (L.Text[0] > 0) {
        L.TargetCanvas = TCanvas__GetHandle(TImage__GetCanvas(REFERENCE(Image)));
        FontCanvasHandle = TCanvas__GetHandle(TBitmap__GetCanvas(FontBitmap));
        for (L.CharacterIndex = 0;; L.CharacterIndex++) {
            L.Lines[L.CharacterIndex].EndIndex = 0;
            L.Lines[L.CharacterIndex].OffsetX = 0;
            if (L.CharacterIndex == MAXIMUM_TEXT_LINES - 1)
                break;
        }
        L.CharacterIndex = 1;
        L.BreakOrLineIndex = 1;
        L.LineIndex = 0;
        L.WidthOrCursorX = 0;
        L.SavedWidthOrLineCount = 0;
        L.Lines[0].EndIndex = 0;
        L.Lines[1].EndIndex = 1;
        L.Lines[0].OffsetX = 0;
        L.Lines[1].OffsetX = 0;
        L.NoWordBreak = 1;
        if (L.Text[0] > 1) {
            for (;;) {
                if (L.Text[0] <= L.CharacterIndex)
                    break;
                for (;;) {
                    if (GLYPH_ADVANCE + L.WidthOrCursorX > Width || L.Text[0] <= L.CharacterIndex)
                        break;
                    if (GLYPH == ' ') {
                        L.BreakOrLineIndex = L.CharacterIndex;
                        L.SavedWidthOrLineCount = L.WidthOrCursorX;
                        L.NoWordBreak = 0;
                    }
                    L.WidthOrCursorX = GLYPH_ADVANCE + L.WidthOrCursorX;
                    L.CharacterIndex++;
                }
                if (L.Text[0] <= L.CharacterIndex && L.LineIndex == 0)
                    L.FitsFirstLine = 1;
                else
                    L.FitsFirstLine = 0;
                if (L.Text[0] > L.BreakOrLineIndex && GLYPH != ' ' && L.Text[0] > L.CharacterIndex &&
                    GLYPH_ADVANCE + L.WidthOrCursorX > Width) {
                    L.CharacterIndex = L.BreakOrLineIndex;
                    L.WidthOrCursorX = L.SavedWidthOrLineCount;
                    if (L.NoWordBreak == 1)
                        L.CharacterIndex = L.Text[0];
                    L.LineIndex++;
                    LINE.EndIndex = L.CharacterIndex;
                    ALIGN_LINE(UNUSED_WIDTH, UNUSED_WIDTH)
                } else {
                    if (L.NoWordBreak != 0)
                        L.CharacterIndex = L.Text[0];
                    L.LineIndex++;
                    LINE.EndIndex = L.CharacterIndex;
                    if (L.NoWordBreak != 0) {
                        ALIGN_LINE(UNUSED_WIDTH_WITHOUT_GLYPH, UNUSED_WIDTH_WITHOUT_GLYPH)
                    } else if (L.FitsFirstLine != 0) {
                        ALIGN_LINE(UNUSED_WIDTH_WITHOUT_GLYPH, UNUSED_WIDTH_WITHOUT_GLYPH)
                    } else {
                        ALIGN_LINE(UNUSED_WIDTH, UNUSED_WIDTH_WITHOUT_GLYPH)
                    }
                }
                L.WidthOrCursorX = 0;
            }
            L.SavedWidthOrLineCount = L.LineIndex;
        } else {
            L.LineIndex = 1;
            ALIGN_LINE(RIGHT_FIRST(_DX, Width, -, FontGlyphAdvanceBytes[L.Text[1]]),
                       RIGHT_FIRST(_DX, Width, -, FontGlyphAdvanceBytes[L.Text[1]]))
        }
        L.LineIndex = 1;
        L.WidthOrCursorX = Left + LINE.OffsetX;
        L.LastLine = L.SavedWidthOrLineCount;
        L.BreakOrLineIndex = 0;
        if (L.BreakOrLineIndex <= L.LastLine)
            for (;; L.BreakOrLineIndex++) {
                L.LastCharacter = LINE.EndIndex;
                L.CharacterIndex = L.Lines[UNFOLDED(L.LineIndex - 1)].EndIndex + 1;
                if (L.CharacterIndex <= L.LastCharacter)
                    for (;; L.CharacterIndex++) {
                        BitBlt(L.TargetCanvas, L.WidthOrCursorX, Top, GLYPH_WIDTH, GLYPH_HEIGHT, FontCanvasHandle,
                               FontGlyphColumnBytes[GLYPH] * GLYPH_WIDTH, 0, SRCAND);
                        BitBlt(L.TargetCanvas, L.WidthOrCursorX, Top, GLYPH_WIDTH, GLYPH_HEIGHT, FontCanvasHandle,
                               FontGlyphColumnBytes[GLYPH] * GLYPH_WIDTH, FontIndex * GLYPH_HEIGHT, SRCINVERT);
                        L.WidthOrCursorX = GLYPH_ADVANCE + L.WidthOrCursorX;
                        if (L.CharacterIndex == L.LastCharacter)
                            break;
                    }
                L.LineIndex++;
                Top = Top + GLYPH_HEIGHT;
                L.WidthOrCursorX = Left + LINE.OffsetX;
                if (L.BreakOrLineIndex == L.LastLine)
                    break;
            }
        if (RefreshAfterDraw != 0)
            TControl__Refresh(REFERENCE(Image));
    }
}
#undef GLYPH
#undef LINE
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00062972 */
/* FRAME 772 */
void NEAR LoadFontMetrics(void)
{
    struct {
        uint8_t Temp[256], MetricLine[256];
        TText MetricsFile;
        int GlyphInLine, LineIndex;
    } L;
    AssignText(L.MetricsFile,
               (PStrLoad(L.Temp, GameDataDirectory), PStrCat(L.Temp, CODE_LITERAL(0x2958)), L.Temp)); /* fontdat1.dat */
    ResetText(L.MetricsFile);
    for (L.LineIndex = 0;; L.LineIndex++) {
        if (Eof(L.MetricsFile) == 0)
            READ_LINE(L.MetricsFile, L.MetricLine);
        else
            Halt(0);
        for (L.GlyphInLine = 0;; L.GlyphInLine++) {
            _DL = (uint8_t)StrToInt((SysCopy(L.Temp, L.MetricLine, 1, 5), L.Temp));
            FontGlyphColumnBytes[UNFOLDED(L.LineIndex * 8 + L.GlyphInLine)] = _DL;
            SysDelete(L.MetricLine, 1, 5);
            if (L.GlyphInLine == 7)
                break;
        }
        if (L.LineIndex == 31)
            break;
    }
    CloseText(L.MetricsFile);
    AssignText(L.MetricsFile,
               (PStrLoad(L.Temp, GameDataDirectory), PStrCat(L.Temp, CODE_LITERAL(0x2965)), L.Temp)); /* fontdat2.dat */
    ResetText(L.MetricsFile);
    for (L.LineIndex = 0;; L.LineIndex++) {
        if (Eof(L.MetricsFile) == 0)
            READ_LINE(L.MetricsFile, L.MetricLine);
        else
            Halt(0);
        for (L.GlyphInLine = 0;; L.GlyphInLine++) {
            _DL = (uint8_t)StrToInt((SysCopy(L.Temp, L.MetricLine, 1, 5), L.Temp));
            FontGlyphAdvanceBytes[UNFOLDED(L.LineIndex * 8 + L.GlyphInLine)] = _DL;
            SysDelete(L.MetricLine, 1, 5);
            if (L.GlyphInLine == 7)
                break;
        }
        if (L.LineIndex == 31)
            break;
    }
    CloseText(L.MetricsFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00062b19 */
/* FRAME 256 */
void InitializeFontResources(void)
{
    uint8_t Temp[256];
    FontBitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    PStrLoad(Temp, BitmapDirectory);
    PStrCat(Temp, CODE_LITERAL(0x2B10)); /* font.BMP; offset copied from the original */
    TGraphic__LoadFromFile(Temp, FontBitmap);
    *(void *NEAR *)&FontGlyphAdvances = GetMem(0x100); /* SizeOf(TGlyphByteTable) */
    *(void *NEAR *)&FontGlyphColumns = GetMem(0x100);
    LoadFontMetrics();
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00062b7e */
void ReleaseFontResources(void)
{
    TObject__Free(FontBitmap);
    FreeMem(FontGlyphAdvances, 0x100);
    FreeMem(FontGlyphColumns, 0x100);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00062bae */
void WriteGameCalendar(void *Stream)
{
    WriteCalendarDate(Stream, GameCalendar);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00062bc5 */
void ReadGameCalendar(void *Stream)
{
    ReadCalendarDate(Stream, GameCalendar);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00062bdc */
/* FRAME 24 */
void NEAR InitializeIsometricCoordinateGrid(void)
{
    struct {
        char Pad1[10];
        int Row;
        int Col;
        char Pad2[10];
    } L; /* Delphi frame: Row [bp-0xe], Col [bp-0xc] */
    ViewportOriginX = 20;
    ViewportOriginY = 20;
    SavedMapPointBits.X = 20;
    SavedMapPointBits.Y = 20;
    for (L.Row = 0;; L.Row++) {
        for (L.Col = 0;; L.Col++) {
            _DX = (L.Row + 1) / 2 + L.Col;
            IsometricGrid[L.Col][L.Row].X = _DX;
            _DX = L.Row / 2;
            _AX = -L.Col;
            _AX += _DX;
            _DX = _AX;
            IsometricGrid[L.Col][L.Row].Y = _DX;
            if (L.Col == 10)
                break;
        }
        if (L.Row == 60)
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00062c5f */
#define ALLOCATE(Layer, Size) *(void *NEAR *)&Layer = GetMem(Size)
void NEAR AllocateMapLayers(void)
{
    ALLOCATE(TerrainHeightMap, 0xF619);
    ALLOCATE(TerrainSlopeKindMap, 0xF619);
    ALLOCATE(TerrainBaseKindMap, 0xF619);
    ALLOCATE(StructureTileKindMap, 0xF619);
    ALLOCATE(TileVisualVariantMap, 0xF619);
    ALLOCATE(TileOwnerIdMap, 0xF619);
    ALLOCATE(TileRatingMap, 0xF619);
    ALLOCATE(TileRegionIdHalfMap, 0xF714);
    ALLOCATE(CoarseMapValues, 0x3E04);
} /* TerrainGridBytes, RegionIdGridBytes, CoarseMapBytes */
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00062ceb */
void NEAR ReleaseMapLayers(void)
{
    FreeMem(*(TObject NEAR *)&TerrainHeightMap, 0xF619);
    FreeMem(*(TObject NEAR *)&TerrainSlopeKindMap, 0xF619);
    FreeMem(*(TObject NEAR *)&TerrainBaseKindMap, 0xF619);
    FreeMem(*(TObject NEAR *)&StructureTileKindMap, 0xF619);
    FreeMem(*(TObject NEAR *)&TileVisualVariantMap, 0xF619);
    FreeMem(*(TObject NEAR *)&TileOwnerIdMap, 0xF619);
    FreeMem(*(TObject NEAR *)&TileRatingMap, 0xF619);
    FreeMem(*(TObject NEAR *)&TileRegionIdHalfMap, 0xF714);
    FreeMem(*(TObject NEAR *)&CoarseMapValues, 0x3E04);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00062d80 */
#define ALLOCATE_TABLE(Table, Size) *(void *NEAR *)&Table = GetMem(Size)
void NEAR AllocateGameDataTables(void)
{
    ALLOCATE_TABLE(BuildingPositionsPtr, 0x3F18);
    ALLOCATE_TABLE(TileRenderDefinitionsPtr, 0x7F0);
    ALLOCATE_TABLE(GroundPositionsPtr, 0x69C);
    ALLOCATE_TABLE(GroundNumberTablePtr, 0x17C);
    ALLOCATE_TABLE(GraphicPositionsPtr, 0x63C);
    ALLOCATE_TABLE(RoadPositionsPtr, 0x21C);
    ALLOCATE_TABLE(RiverPositionsPtr, 0x1E0);
    ALLOCATE_TABLE(BuildingPricesPtr, 0x7F0);
    ALLOCATE_TABLE(BuildingAttributesPtr, 0x9EC);
    ALLOCATE_TABLE(StatusMessagesPtr, 0x1F00);
    ALLOCATE_TABLE(BuildingShortNamesPtr, 0x7F00);
    ALLOCATE_TABLE(BuildingLongNamesPtr, 0x7F00);
    ALLOCATE_TABLE(BuildingCategoryNamesPtr, 0x800);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00062e48 */
void NEAR LoadGameDataTables(void)
{
    LoadBuildingPositions();
    LoadBuildingNumbers();
    LoadGroundPositions();
    LoadGroundNumbers();
    LoadGraphicPositions();
    LoadRoadPositions();
    LoadRiverPositions();
    LoadBuildingPrices();
    LoadBuildingData();
    LoadErrorMessages();
    LoadBuildingNames();
    LoadBuildingCategoryNames();
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00062e89 */
void NEAR InitializeGameDataTables(void)
{
    AllocateGameDataTables();
    LoadGameDataTables();
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00062e94 */
void NEAR ReleaseGameDataTables(void)
{
    FreeMem(BuildingPositionsPtr, 0x3F18);
    FreeMem(*(TObject NEAR *)&TileRenderDefinitionsPtr, 0x7F0);
    FreeMem(GroundPositionsPtr, 0x69C);
    FreeMem(GroundNumberTablePtr, 0x17C);
    FreeMem(GraphicPositionsPtr, 0x63C);
    FreeMem(RoadPositionsPtr, 0x21C);
    FreeMem(RiverPositionsPtr, 0x1E0);
    FreeMem(BuildingShortNamesPtr, 0x7F00);
    FreeMem(BuildingLongNamesPtr, 0x7F00);
    FreeMem(BuildingCategoryNamesPtr, 0x800);
    FreeMem(BuildingPricesPtr, 0x7F0);
    FreeMem(BuildingAttributesPtr, 0x9EC);
    FreeMem(*(TObject NEAR *)&StatusMessagesPtr, 0x1F00);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0006307a */
/* FRAME 256 */
void NEAR LoadGameBitmaps(void)
{
    uint8_t Temp[256];
    SceneBackgroundBitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    AutoBitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    InfoStripBackgroundBitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    StatusStripBackgroundBitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    DisabledButtonBitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    ButtonBitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    VerticalTrackBitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    HorizontalTrackBitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    ThumbBitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    UpPressedBitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    DownPressedBitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    LeftScrollPressedBitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    RightScrollPressedBitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    GroundAnimationBitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    GroundAnimation2Bitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    PalmAtlasBitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    AircraftAtlasBitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    GroundAtlasBitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    BuildingAtlas1Bitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    BuildingAtlas6Bitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    BuildingAtlas5Bitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    BuildingAtlas9Bitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    UpdateProgressPercent(9, MapWorkspacePointers[15]); /* TerrainProgressSlot */
    PStrLoad(Temp, BitmapDirectory);
    PStrCat(Temp, CODE_LITERAL(0x2F69)); /* second.bmp */
    TGraphic__LoadFromFile(Temp, SceneBackgroundBitmap);
    UpdateProgressPercent(11, MapWorkspacePointers[15]); /* TerrainProgressSlot */
    PStrLoad(Temp, BitmapDirectory);
    PStrCat(Temp, CODE_LITERAL(0x2F74)); /* auto.bmp */
    TGraphic__LoadFromFile(Temp, AutoBitmap);
    UpdateProgressPercent(13, MapWorkspacePointers[15]); /* TerrainProgressSlot */
    PStrLoad(Temp, BitmapDirectory);
    PStrCat(Temp, CODE_LITERAL(0x2F7D)); /* statusle.bmp */
    TGraphic__LoadFromFile(Temp, InfoStripBackgroundBitmap);
    UpdateProgressPercent(15, MapWorkspacePointers[15]); /* TerrainProgressSlot */
    PStrLoad(Temp, BitmapDirectory);
    PStrCat(Temp, CODE_LITERAL(0x2F8A)); /* infolei.bmp */
    TGraphic__LoadFromFile(Temp, StatusStripBackgroundBitmap);
    UpdateProgressPercent(16, MapWorkspacePointers[15]); /* TerrainProgressSlot */
    PStrLoad(Temp, BitmapDirectory);
    PStrCat(Temp, CODE_LITERAL(0x2F96)); /* buttoff.bmp */
    TGraphic__LoadFromFile(Temp, DisabledButtonBitmap);
    UpdateProgressPercent(18, MapWorkspacePointers[15]); /* TerrainProgressSlot */
    PStrLoad(Temp, BitmapDirectory);
    PStrCat(Temp, CODE_LITERAL(0x2FA2)); /* button.bmp */
    TGraphic__LoadFromFile(Temp, ButtonBitmap);
    PStrLoad(Temp, BitmapDirectory);
    PStrCat(Temp, CODE_LITERAL(0x2FAD)); /* scronosu.BMP */
    TGraphic__LoadFromFile(Temp, VerticalTrackBitmap);
    UpdateProgressPercent(20, MapWorkspacePointers[15]); /* TerrainProgressSlot */
    PStrLoad(Temp, BitmapDirectory);
    PStrCat(Temp, CODE_LITERAL(0x2FBA)); /* scroweos.BMP */
    TGraphic__LoadFromFile(Temp, HorizontalTrackBitmap);
    UpdateProgressPercent(22, MapWorkspacePointers[15]); /* TerrainProgressSlot */
    PStrLoad(Temp, BitmapDirectory);
    PStrCat(Temp, CODE_LITERAL(0x2FC7)); /* scroll1.BMP */
    TGraphic__LoadFromFile(Temp, ThumbBitmap);
    UpdateProgressPercent(24, MapWorkspacePointers[15]); /* TerrainProgressSlot */
    PStrLoad(Temp, BitmapDirectory);
    PStrCat(Temp, CODE_LITERAL(0x2FD3)); /* scrbutno.BMP */
    TGraphic__LoadFromFile(Temp, UpPressedBitmap);
    UpdateProgressPercent(25, MapWorkspacePointers[15]); /* TerrainProgressSlot */
    PStrLoad(Temp, BitmapDirectory);
    PStrCat(Temp, CODE_LITERAL(0x2FE0)); /* scrbutsu.BMP */
    TGraphic__LoadFromFile(Temp, DownPressedBitmap);
    UpdateProgressPercent(26, MapWorkspacePointers[15]); /* TerrainProgressSlot */
    PStrLoad(Temp, BitmapDirectory);
    PStrCat(Temp, CODE_LITERAL(0x2FED)); /* scrbutwe.BMP */
    TGraphic__LoadFromFile(Temp, LeftScrollPressedBitmap);
    UpdateProgressPercent(27, MapWorkspacePointers[15]); /* TerrainProgressSlot */
    PStrLoad(Temp, BitmapDirectory);
    PStrCat(Temp, CODE_LITERAL(0x2FFA)); /* scrbutos.BMP */
    TGraphic__LoadFromFile(Temp, RightScrollPressedBitmap);
    UpdateProgressPercent(28, MapWorkspacePointers[15]); /* TerrainProgressSlot */
    PStrLoad(Temp, BitmapDirectory);
    PStrCat(Temp, CODE_LITERAL(0x3007)); /* groundan.BMP */
    TGraphic__LoadFromFile(Temp, GroundAnimationBitmap);
    UpdateProgressPercent(30, MapWorkspacePointers[15]); /* TerrainProgressSlot */
    PStrLoad(Temp, BitmapDirectory);
    PStrCat(Temp, CODE_LITERAL(0x3014)); /* granim2.BMP */
    TGraphic__LoadFromFile(Temp, GroundAnimation2Bitmap);
    UpdateProgressPercent(33, MapWorkspacePointers[15]); /* TerrainProgressSlot */
    PStrLoad(Temp, BitmapDirectory);
    PStrCat(Temp, CODE_LITERAL(0x3020)); /* gfxPalm2.BMP */
    TGraphic__LoadFromFile(Temp, PalmAtlasBitmap);
    UpdateProgressPercent(35, MapWorkspacePointers[15]); /* TerrainProgressSlot */
    PStrLoad(Temp, BitmapDirectory);
    PStrCat(Temp, CODE_LITERAL(0x302D)); /* gfxflug.BMP */
    TGraphic__LoadFromFile(Temp, AircraftAtlasBitmap);
    UpdateProgressPercent(37, MapWorkspacePointers[15]); /* TerrainProgressSlot */
    PStrLoad(Temp, BitmapDirectory);
    PStrCat(Temp, CODE_LITERAL(0x3039)); /* gfxgroun.BMP */
    TGraphic__LoadFromFile(Temp, GroundAtlasBitmap);
    UpdateProgressPercent(40, MapWorkspacePointers[15]); /* TerrainProgressSlot */
    PStrLoad(Temp, BitmapDirectory);
    PStrCat(Temp, CODE_LITERAL(0x3046)); /* gfxhaus1.BMP */
    TGraphic__LoadFromFile(Temp, BuildingAtlas1Bitmap);
    UpdateProgressPercent(42, MapWorkspacePointers[15]); /* TerrainProgressSlot */
    PStrLoad(Temp, BitmapDirectory);
    PStrCat(Temp, CODE_LITERAL(0x3053)); /* gfxhaus6.BMP */
    TGraphic__LoadFromFile(Temp, BuildingAtlas6Bitmap);
    UpdateProgressPercent(45, MapWorkspacePointers[15]); /* TerrainProgressSlot */
    PStrLoad(Temp, BitmapDirectory);
    PStrCat(Temp, CODE_LITERAL(0x3060)); /* gfxhaus5.BMP */
    TGraphic__LoadFromFile(Temp, BuildingAtlas5Bitmap);
    UpdateProgressPercent(47, MapWorkspacePointers[15]); /* TerrainProgressSlot */
    PStrLoad(Temp, BitmapDirectory);
    PStrCat(Temp, CODE_LITERAL(0x306D)); /* gfxhaus9.BMP */
    TGraphic__LoadFromFile(Temp, BuildingAtlas9Bitmap);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000636e5 */
#define PROGRESS(Percent) UpdateProgressPercent(Percent, MapWorkspacePointers[15]) /* TerrainProgressSlot */
void NEAR InitializeGameSubsystems(void)
{
    TScreen__SetCursor(-13, Screen); /* crNoDrop */
    ActiveMapToolMode = 22;
    ResetModeButtonStates();
    _AX = (unsigned)TCalendarState_VMT;
    GameCalendar = TCalendarState__Initialize(_AX, 0); /* New(PNativeCalendarState, Initialize) */
    PROGRESS(55);
    InitializeAccountingTables();
    PROGRESS(57);
    InitializeAnimationSubsystem();
    PROGRESS(60);
    InitializeBuildState();
    PROGRESS(62);
    LoadSabotageData();
    PROGRESS(65);
    ResetFileMenuState();
    PROGRESS(67);
    InitializeFinanceAndRegionState();
    PROGRESS(70);
    LoadNewsMonitorResources();
    PROGRESS(72);
    LoadAuctionTextResources();
    PROGRESS(75);
    InitializeBuildMenu(BuildMenuFormPtr);
    PROGRESS(77);
    InitializeOverviewWindow(OverviewMapFormPtr);
    PROGRESS(80);
    InitializeInfoBox(InfoBoxFormPtr);
    PROGRESS(82);
    InitializeFinanceWindow(FinanceMenuFormPtr);
    PROGRESS(85);
    AllocateAndLoadTimedEvents();
    PROGRESS(90);
    AllocateAndLoadRenderTables();
    PROGRESS(92);
    AllocateSabotageAndBuildingEventBuffers();
    PROGRESS(94);
    ResetMidiPlaylist();
    PROGRESS(96);
    InitializeContextHintWindow(ContextHintFormPointer);
    PROGRESS(98);
    InitializeHighScoreResources(HighscoreFormPtr);
    PROGRESS(99);
    TKompassform__InitializeCompass(CompassFormPtr);
    TScreen__SetCursor(0, Screen);
} /* crDefault */
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000638a3 */
void InitializeGameResources(void)
{
    Randomize();
    InitializeDummyCloseImage(DummyFormPtr);
    InitializeEconomyAndWindowTable();
    InitializeMapDataGrids();
    AllocateMapLayers();
    InitializeGameDataTables();
    InitializeIsometricCoordinateGrid();
    InitializeFontResources();
    InitializeWaveMixer();
    InitializeCommonTextResources();
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000638da */
void ReleaseGameResources(void)
{
    ReleaseGameDataTables();
    ReleaseMapDataGrids();
    ReleaseMapLayers();
    FreeEconomyModelBuffers();
    GameResourceShutdownHook();
    ReleaseFontResources();
    ShutdownWaveMixer();
    ReleaseCommonTextResources();
    ReleaseDummyCloseImage(DummyFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0006390e */
void GenerateMapWithBusyCursor(void)
{
    TScreen__SetCursor(-13, Screen);
    InitializeMapTerrain();
    TScreen__SetCursor(0, Screen);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00063932 */
void LoadGameResources(void)
{
    UpdateProgressPercent(1, MapWorkspacePointers[15]); /* TerrainProgressSlot */
    LoadGameDataTables();
    UpdateProgressPercent(7, MapWorkspacePointers[15]);
    LoadGameBitmaps();
    UpdateProgressPercent(50, MapWorkspacePointers[15]);
    InitializeGameSubsystems();
    UpdateProgressPercent(100, MapWorkspacePointers[15]);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00063974 */
void ReleaseGameSession(void)
{
    ActorFrameEnabled = 0;
    PauseMainAnimationTimer();
    TForm__Hide(FileMenuStateFormPtr);
    FreeSabotageData();
    ReleaseBuildMenuTables(BuildMenuFormPtr);
    ReleaseRegionAndActorState();
    ReleaseAnimationSubsystem();
    ReleaseBuildState();
    FreeNewsMonitorResources();
    FreeAuctionTextResources();
    ReleaseOverviewWindowAssets(OverviewMapFormPtr);
    FreeInfoBoxResources(InfoBoxFormPtr);
    CloseMidiPlayer();
    ReleaseFinanceWindowResources(FinanceMenuFormPtr);
    FreeAccountingTables();
    FreeTimedEventsTable();
    FreeSabotageBuffer();
    FreeRenderTables();
    ReleaseContextHintBitmap(ContextHintFormPointer);
    ReleaseHighScoreResources(HighscoreFormPtr);
    ReleaseCompassWindowResources(CompassFormPtr);
    FreeMem(*(TObject NEAR *)&GameCalendar, 10); /* SizeOf(TCalendarState) */
    TObject__Free(PalmAtlasBitmap);
    TObject__Free(AircraftAtlasBitmap);
    TObject__Free(GroundAtlasBitmap);
    TObject__Free(BuildingAtlas1Bitmap);
    TObject__Free(BuildingAtlas6Bitmap);
    TObject__Free(BuildingAtlas5Bitmap);
    TObject__Free(BuildingAtlas9Bitmap);
    TObject__Free(UpPressedBitmap);
    TObject__Free(DownPressedBitmap);
    TObject__Free(LeftScrollPressedBitmap);
    TObject__Free(RightScrollPressedBitmap);
    TObject__Free(SceneBackgroundBitmap);
    TObject__Free(InfoStripBackgroundBitmap);
    TObject__Free(DisabledButtonBitmap);
    TObject__Free(ButtonBitmap);
    TObject__Free(VerticalTrackBitmap);
    TObject__Free(HorizontalTrackBitmap);
    TObject__Free(ThumbBitmap);
    TObject__Free(AutoBitmap);
    TObject__Free(GroundAnimationBitmap);
    ReleaseGameResources();
}
#endif
