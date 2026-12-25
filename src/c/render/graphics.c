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
#include "render/hd_view.h"

/* The effect radius: a sixth of the scale's distance from 100 percent, 1 to half of CoarseMapEffectExtent. */
#define COARSE_EFFECT_RADIUS(Kind)                                                                                     \
    MaxInt32(1, MinInt32((int)((uint16_t)CoarseMapEffectExtent >> 1),                                                  \
                         __abs__(PlacementRules[Kind].CoarseMapScalePercent - 100) / 6))

#ifdef SPLICE
/* ADDRESS: MAIN 0x0006000d */
void *TCalendarState__Initialize(uint16_t Vmt, TCalendarTextView *Self)
{
    uint8_t MonthIndex;
    TText MonthFile;
    uint8_t MonthName[256], Path[256];
    if (ObjectInit(8)) {
        Self->MonthNames = GetMem(12 * 16);
        AssignText(MonthFile, (PStrLoad(Path, TextDirectory), PStrCat(Path, CODE_LITERAL(2)), Path)); /* Monate.txt */
        ResetText(MonthFile);
        for (MonthIndex = 1; MonthIndex <= 12; MonthIndex++) {
            if (Eof(MonthFile) == 0) {
                READ_LINE(MonthFile, MonthName);
                PStrStore(MonthName, Self->MonthNames + MonthIndex * 16 - 16, 15);
            } else
                Halt(0);
        }
        CloseText(MonthFile);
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
    if ((_SI = Calendar->Month, _CX = 4, CalendarMonthLengths[Calendar->Year % _CX][_SI - 1]) < Calendar->Day) {
        Calendar->Day = 1;
        Calendar->Month++;
        if (Calendar->Month > 12) {
            Calendar->Year++;
            Calendar->Month = 1;
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060148 */
/* STRING RESULT */
void FormatCalendarDate(uint8_t *Result, TCalendarTextView *Calendar)
{
    uint8_t Suffix[4], Text[256], YearText[256];
    /* . */
    switch (LocaleMode) {
        case 1:
        case 2:
            switch (Calendar->Day) {
                case 1:
                case 21:
                case 31:
                    PStrStore(CODE_LITERAL(0x138), Suffix, 3); /* st */
                    break;
                case 2:
                case 22:
                    PStrStore(CODE_LITERAL(0x13B), Suffix, 3); /* nd */
                    break;
                case 3:
                case 23:
                    PStrStore(CODE_LITERAL(0x13E), Suffix, 3); /* rd */
                    break;
                default:
                    PStrStore(CODE_LITERAL(0x141), Suffix, 3); /* th */
                    break;
            }
            break;
        case 0:
            PStrStore(CODE_LITERAL(0x144), Suffix, 3);
            break;
        case 3:
            Suffix[0] = 0;
            break;
    }
    PStrStore((IntToStr(Text, (uint32_t)Calendar->Day), PStrCat(Text, Suffix), PStrCat(Text, CODE_LITERAL(0x146)),
               PStrCat(Text, Calendar->MonthNames + Calendar->Month * 16 - 16), PStrCat(Text, CODE_LITERAL(0x146)),
               PStrCat(Text, (IntToStr(YearText, Calendar->Year), YearText)), Text),
              Result, 255);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060263 */
#define MONTH_WRAP_BIAS 0x1D4BF /* keeps the month non-negative before % 12 */
/* STRING RESULT */
void GetEarlierCalendarMonthName(uint8_t *Result, int32_t MonthsBefore, TCalendarTextView *Calendar)
{
    if (((Calendar->Year - 1996) * 12 + Calendar->Month) > MonthsBefore)
        PStrStore((*(TMonthName **)&Calendar
                        ->MonthNames)[((int32_t)Calendar->Month + MONTH_WRAP_BIAS - MonthsBefore) % 12 + 1 - 1],
                  Result, 255);
    else
        PStrStore(Calendar->MonthNames, Result, 255);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000602ef */
/* STRING RESULT */
void FormatEarlierCalendarYear(uint8_t *Result, int32_t YearsBefore, TCalendarTextView *Calendar)
{
    uint8_t Temp[256];
    IntToStr(Temp, MaxInt32(1996, Calendar->Year - YearsBefore));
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
void FormatCalendarYear(uint8_t *Result, TCalendarTextView *Calendar)
{
    uint8_t Temp[256];
    IntToStr(Temp, Calendar->Year);
    PStrStore(Temp, Result, 255);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060382 */
uint8_t GetCalendarDay(TCalendarTextView *Calendar)
{
    return Calendar->Day;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060397 */
uint8_t GetCalendarMonth(TCalendarTextView *Calendar)
{
    return Calendar->Month;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000603ac */
uint16_t GetCalendarYear(TCalendarTextView *Calendar)
{
    return Calendar->Year;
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

#ifdef SPLICE
/* ADDRESS: MAIN 0x000604e3 */
#define TERRAIN_BASE TerrainBaseKindMap[ScanX][ScanY]
#define TERRAIN_SLOPE TerrainSlopeKindMap[ScanX][ScanY]
#define STRUCTURE StructureTileKindMap[ScanX][ScanY]
#define LAST_PLACED_X (Footprints[BuildingKind].Width + OriginX - 1)
#define LAST_PLACED_Y (Footprints[BuildingKind].Height + OriginY - 1)
#define REQUIRE(Layer, Kind, Status)                                                                                   \
    if (Layer != (Kind))                                                                                               \
    ResultCode = Status
#define LEVEL_SLOPE 16
uint16_t ValidateTilePlacement(int OriginX, int OriginY, uint8_t BuildingKind, uint8_t Actor, int32_t *Cost)
{
    uint16_t Result;
    int ScanY, ScanX;
    uint8_t BaseHeight;
    uint16_t ResultCode;
    ResultCode = 0;
    if (OriginX < 0 || OriginY < 0 || LAST_PLACED_X > LAST_MAP_TILE || LAST_PLACED_Y > LAST_MAP_TILE) {
        ResultCode = STATUS_OUTSIDE_MAP;
        goto Done;
    }
    *Cost = BuildingPrices[BuildingKind].BasePrice;
    if (GetActorBalance(Actor) < *Cost)
        if (Actor == ACTIVE_COMPANY) {
            ResultCode = STATUS_PLAYER_CANNOT_AFFORD;
            goto Done;
        }
    BaseHeight = GetMaxCellHeight(OriginX, OriginY);
    for (ScanY = OriginY; LAST_PLACED_Y >= ScanY && ResultCode == 0; ScanY++) {
        for (ScanX = OriginX; LAST_PLACED_X >= ScanX && ResultCode == 0; ScanX++) {
            if (GetMinCellHeight(ScanX, ScanY) < GetMaxCellHeight(ScanX, ScanY))
                if (PlacementRules[BuildingKind].TerrainPlacementRule == 2 && BuildingKind != PALM_TREE_TILE_KIND) {
                    *Cost = *Cost + UnevenGroundCost;
                    if (GetActorBalance(Actor) < *Cost)
                        if (Actor == ACTIVE_COMPANY)
                            ResultCode = STATUS_PLAYER_CANNOT_AFFORD;
                }
            if (ResultCode == 0) {
                if (TERRAIN_BASE >= FIRST_ROAD_TERRAIN && TERRAIN_BASE < FIRST_RIVER_BRIDGE_TERRAIN)
                    ResultCode = STATUS_ROAD_IN_WAY;
                else if (TERRAIN_BASE >= FIRST_RIVER_BRIDGE_TERRAIN && TERRAIN_BASE <= LAST_RIVER_BRIDGE_TERRAIN)
                    ResultCode = STATUS_BRIDGE_IN_WAY;
                else if (TERRAIN_BASE > LAST_RIVER_BRIDGE_TERRAIN)
                    ResultCode = STATUS_RIVER_IN_WAY;
                else if (STRUCTURE != 255 && STRUCTURE != PALM_TREE_TILE_KIND) {
                    ResultCode = STATUS_BUILDING_IN_WAY;
                    BlockedTileX = ScanX;
                    BlockedTileY = ScanY;
                } else if (GetMaxCellHeight(ScanX, ScanY) != BaseHeight)
                    ResultCode = STATUS_TERRAIN_TOO_UNEVEN;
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
                                ResultCode = STATUS_WATER_NOT_BUILDABLE;
                            break;
                        case 3:
                            REQUIRE(TERRAIN_BASE, WATER_TERRAIN, STATUS_SHORE_ONLY);
                            break;
                        case 4:
                            if (ScanX == OriginX) {
                                REQUIRE(TERRAIN_BASE, SAND_TERRAIN, STATUS_SAND_ONLY);
                            } else
                                REQUIRE(TERRAIN_BASE, WATER_TERRAIN, STATUS_SHORE_ONLY);
                            break;
                        case 5:
                            if (ScanY == OriginY) {
                                REQUIRE(TERRAIN_BASE, WATER_TERRAIN, STATUS_SHORE_ONLY);
                            } else
                                REQUIRE(TERRAIN_BASE, SAND_TERRAIN, STATUS_SAND_ONLY);
                            break;
                        case 6:
                            if (ScanX == OriginX) {
                                REQUIRE(TERRAIN_BASE, WATER_TERRAIN, STATUS_SHORE_ONLY);
                            } else
                                REQUIRE(TERRAIN_BASE, SAND_TERRAIN, STATUS_SAND_ONLY);
                            break;
                        case 7:
                            if (ScanY == OriginY) {
                                REQUIRE(TERRAIN_BASE, SAND_TERRAIN, STATUS_SAND_ONLY);
                            } else
                                REQUIRE(TERRAIN_BASE, WATER_TERRAIN, STATUS_SHORE_ONLY);
                            break;
                    }
            }
            if (ResultCode == 0)
                switch (PlacementRules[BuildingKind].SlopePlacementRule) {
                    case 0:
                        REQUIRE(TERRAIN_SLOPE, LEVEL_SLOPE, STATUS_LEVEL_GROUND_REQUIRED);
                        break;
                    case 1:
                        if (TERRAIN_SLOPE >= 8 && TERRAIN_SLOPE <= 11)
                            ResultCode = STATUS_TERRAIN_TOO_STEEP;
                        break;
                    case 2:
                        /* The first test never holds, but Delphi loads the column for it. */
                        if (MAP_CELL(TerrainSlopeKindMap, ScanX, ScanY) < 0U || TERRAIN_SLOPE > 3)
                            ResultCode = STATUS_CANNOT_BUILD_HERE;
                        break;
                    case 4:
                        if (ScanX == OriginX) {
                            REQUIRE(TERRAIN_SLOPE, LEVEL_SLOPE, STATUS_LEVEL_GROUND_REQUIRED);
                        } else
                            REQUIRE(TERRAIN_SLOPE, 0, STATUS_CANNOT_BUILD_HERE);
                        break;
                    case 5:
                        if (ScanY == OriginY) {
                            REQUIRE(TERRAIN_SLOPE, 1, STATUS_CANNOT_BUILD_HERE);
                        } else
                            REQUIRE(TERRAIN_SLOPE, LEVEL_SLOPE, STATUS_LEVEL_GROUND_REQUIRED);
                        break;
                    case 6:
                        if (ScanX == OriginX) {
                            REQUIRE(TERRAIN_SLOPE, 2, STATUS_CANNOT_BUILD_HERE);
                        } else
                            REQUIRE(TERRAIN_SLOPE, LEVEL_SLOPE, STATUS_LEVEL_GROUND_REQUIRED);
                        break;
                    case 7:
                        if (ScanY == OriginY) {
                            REQUIRE(TERRAIN_SLOPE, LEVEL_SLOPE, STATUS_LEVEL_GROUND_REQUIRED);
                        } else
                            REQUIRE(TERRAIN_SLOPE, 3, STATUS_CANNOT_BUILD_HERE);
                        break;
                    case 8:
                        if (STRUCTURE == PALM_TREE_TILE_KIND)
                            ResultCode = STATUS_PALM_ALREADY_HERE;
                        break;
                }
        }
    }
Done:
    Result = ResultCode;
    return Result;
}
#undef TERRAIN_BASE
#undef TERRAIN_SLOPE
#undef STRUCTURE
#undef REQUIRE
#endif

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
uint8_t AppendByteBufferEntry(uint8_t **Buffer, uint8_t Value)
{
    if (**Buffer < 254) {
        (**Buffer)++;
        (*Buffer)[**Buffer] = Value;
        return **Buffer;
    }
    return 255;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060b3d */
uint8_t GetByteBufferEntry(uint8_t **Buffer, uint8_t Index)
{
    if (GetByteBufferCount(Buffer) >= Index && Index > 0)
        return (*Buffer)[Index];
    return 255;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060b76 */
uint8_t RemoveByteBufferEntry(uint8_t **Buffer, uint8_t Index)
{
    uint8_t Result, Cursor, Last;
    if (GetByteBufferCount(Buffer) >= Index && Index > 0) {
        Result = (*Buffer)[Index];
        Last = GetByteBufferCount(Buffer) - 1;
        for (Cursor = Index; Cursor <= Last; Cursor++) {
            (*Buffer)[Cursor] = (*Buffer)[Cursor + 1];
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
    return **Buffer;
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
    FreeMem(*Buffer, 0x100);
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
uint8_t AppendCoordinateQueueEntry(TCoordinateQueue *Queue, uint16_t TileY, uint16_t TileX, uint8_t Value)
{
    if (IsValidPackedMapPoint(MAKE_LONG(TileX, TileY)) != 0) {
        uint8_t Index = AppendByteBufferEntry(&Queue->Values, Value);
        if (Index != 255 && AppendByteBufferEntry(&Queue->XCoordinates, TileX) == Index &&
            AppendByteBufferEntry(&Queue->YCoordinates, TileY) == Index)
            return Index;
        return 255;
    }
    return 255;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060d20 */
uint8_t GetCoordinateQueueEntry(TCoordinateQueue *Queue, uint8_t Index, TMapPoint *Point)
{
    Point->X = GetByteBufferEntry(&Queue->XCoordinates, Index);
    Point->Y = GetByteBufferEntry(&Queue->YCoordinates, Index);
    return GetByteBufferEntry(&Queue->Values, Index);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060d71 */
uint8_t RemoveCoordinateQueueEntry(TCoordinateQueue *Queue, uint8_t Index)
{
    uint8_t EntryValue;
    EntryValue = RemoveByteBufferEntry(&Queue->Values, Index);
    if (EntryValue != 255 && RemoveByteBufferEntry(&Queue->YCoordinates, Index) != 255 &&
        RemoveByteBufferEntry(&Queue->XCoordinates, Index) != 255)
        return EntryValue;
    return 255;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060dcb */
uint8_t GetCoordinateQueueCount(TCoordinateQueue *Queue)
{
    uint8_t Count;
    Count = GetByteBufferCount(&Queue->Values);
    if (GetByteBufferCount(&Queue->XCoordinates) == Count && GetByteBufferCount(&Queue->YCoordinates) == Count)
        return Count;
    return 255;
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
int32_t ClampNonNegative(int32_t Value)
{
    if (Value > 0)
        return Value;
    return 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060f19 */
int32_t MaxInt32(int32_t Left, int32_t Right)
{
    if (Left > Right)
        return Left;
    return Right;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060f8d */
int32_t SquareInt32(int32_t Value)
{
    return Value * Value;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060f53 */
int32_t MinInt32(int32_t Left, int32_t Right)
{
    if (Left < Right)
        return Left;
    return Right;
}
#endif

#define CANVAS_HANDLE(Bitmap) TCanvas__GetHandle(TBitmap__GetCanvas(Bitmap))

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060fb2 */
int32_t AbsDifference32(int32_t Left, int32_t Right)
{
    return LONG_ABS(Left - Right);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00060fdd */
/* STRING RESULT */
void FormatGroupedNumberString(uint8_t *Result, uint8_t *NumberArg)
{
    uint8_t Number[256];
    int SeparatorIndex, SignLength;
    uint8_t GroupSep, Temp[256];
    StrParam(Number, NumberArg);
    switch (LocaleMode) {
        case 0:
            GroupSep = '.';
            break;
        case 3:
            GroupSep = '_';
            break;
        default:
            GroupSep = ',';
            break;
    }
    SeparatorIndex = Number[0] - 2;
    if (Number[1] == '-')
        SignLength = 1;
    else
        SignLength = 0;
    while (SignLength + 2 <= SeparatorIndex) {
        SysInsert((SysCharStr(Temp, GroupSep), Temp), Number, 255, SeparatorIndex);
        SeparatorIndex = SeparatorIndex - 3;
    }
    PStrStore(Number, Result, 255);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0006108b */
/* STRING RESULT */
void NEAR FormatHundredthsString(uint8_t *Result, uint8_t *NumberArg)
{
    uint8_t Number[256];
    int SeparatorIndex, SignLength;
    uint8_t DecimalSep, GroupSep, Temp[256];
    StrParam(Number, NumberArg);
    switch (LocaleMode) {
        case 0:
            DecimalSep = ',';
            GroupSep = '.';
            break;
        case 3:
            DecimalSep = '.';
            GroupSep = '_';
            break;
        default:
            DecimalSep = '.';
            GroupSep = ',';
            break;
    }
    if (Number[1] == '-')
        SignLength = 1;
    else
        SignLength = 0;
    while (Number[0] - SignLength < 3) {
        SysInsert(CODE_LITERAL(0x1089), Number, 255, SignLength + 1); /* 0 */
    }
    SeparatorIndex = Number[0] - 1;
    SysInsert((SysCharStr(Temp, DecimalSep), Temp), Number, 255, SeparatorIndex);
    SeparatorIndex = SeparatorIndex - 5;
    while (SignLength + 2 <= SeparatorIndex) {
        SysInsert((SysCharStr(Temp, GroupSep), Temp), Number, 255, SeparatorIndex);
        SeparatorIndex = SeparatorIndex - 3;
    }
    PStrStore(Number, Result, 255);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000611a0 */
#define MAX_LONG 0x7FFFFFFFL
#define APPEND_GROUPED(Joined, Grouped, Number)                                                                        \
    PStrStore(                                                                                                         \
        (PStrLoad(Joined, Sign), PStrCat(Joined, (FormatGroupedNumberString(Grouped, Number), Grouped)), Joined),      \
        Result, 255)
/* STRING RESULT */
void FormatScaledInteger(uint8_t *Result, int32_t Value)
{
    int32_t Cents;
    uint8_t Sign[2];
    uint8_t Number[256], Temp2[256], Temp3[256], Joined4[256];
    if (Value < 0)
        PStrStore(CODE_LITERAL(0x119C), Sign, 1); /* '-' */
    else
        Sign[0] = 0;
    Value = LONG_ABS(Value);
    if (MAX_LONG / CurrencyFactor > Value) {
        APPEND_GROUPED(Temp3, Temp2, (IntToStr(Number, Value * CurrencyFactor), Number));
    } else { /* the product would overflow: scale the cents and the rest apart */
        Cents = Value % 100 * CurrencyFactor;
        Value = Value / 100 * CurrencyFactor + Cents / 100;
        Cents = Cents % 100;
        if (Value == 0) {
            APPEND_GROUPED(Temp3, Temp2, (IntToStr(Number, Cents), Number));
        } else if (Cents < 10) {
            APPEND_GROUPED(Joined4, Temp3,
                           (IntToStr(Number, Value), PStrCat(Number, CODE_LITERAL(0x119E)), /* '0' */
                            PStrCat(Number, (IntToStr(Temp2, Cents), Temp2)), Number));
        } else {
            APPEND_GROUPED(Joined4, Temp3,
                           (IntToStr(Number, Value), PStrCat(Number, (IntToStr(Temp2, Cents), Temp2)), Number));
        }
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000613da */
/* STRING RESULT */
void FormatScaledHundredths(uint8_t *Result, int32_t Value)
{
    uint8_t Number[256], Formatted[256];
    FormatHundredthsString(Formatted, (IntToStr(Number, Value * CurrencyFactor), Number));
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
uint8_t PointWithinBounds(int X, int Y, int MinX, int MinY, int MaxX, int MaxY)
{
    if (X >= MinX && X <= MaxX && Y >= MinY && Y <= MaxY)
        return 1;
    return 0;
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
    CellOffset =
        TileVisualVariantMap[LOW_INT(Position)][HIGH_INT(Position)] % TileRenderDefinitionsPtr[Kind].VariantSpan;
    Width = FOOTPRINT_WIDTH(Kind);
    Point->X = LOW_INT(Position) - CellOffset % Width;
    Point->Y = HIGH_INT(Position) - CellOffset / Width;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000615d2 */
uint8_t NEAR IsRegionTileEligible(uint16_t RegionId, uint16_t TileX, uint16_t TileY)
{
    uint8_t Eligible;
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
    return Eligible;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000616a2 */
uint8_t GetRegionRoadOrBridgeFlag(uint16_t RegionId, int TileX, int TileY)
{
    uint8_t RoadOrBridgeFlag;
    RoadOrBridgeFlag = 0;
    /* 0x0A..0x3A: FirstRoadTerrainKind..LastRiverBridgeTerrainKind */
    if (IsValidMapPoint(TileX, TileY) && GetRegionIdAtCell(TileX, TileY) == RegionId &&
        TerrainBaseKindMap[TileX][TileY] >= 0x0A && TerrainBaseKindMap[TileX][TileY] <= 0x3A)
        RoadOrBridgeFlag = 1;
    return RoadOrBridgeFlag;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00061706 */
uint16_t FindEligibleRegionTileDistance(int FirstX, int FirstY, int LastX, int LastY)
{
    uint16_t Result;
    int RegionId, ScanX, ScanY, Distance;
    uint8_t Found;
    int LastScan;
    RegionId = GetRegionIdAtCell(FirstX, FirstY);
    Found = 0;
    Distance = 1;
    while (Found == 0 && Distance < 5) {
        LastScan = LastX + Distance;
        for (ScanX = FirstX - Distance; ScanX <= LastScan; ScanX++) {
            if (IsRegionTileEligible(RegionId, ScanX, FirstY - Distance)) {
                Found = 1;
                Result = Distance;
            }
            if (IsRegionTileEligible(RegionId, ScanX, LastY + Distance)) {
                Found = 1;
                Result = Distance;
            }
        }
        LastScan = LastY + Distance - 1;
        for (ScanY = FirstY - Distance + 1; ScanY <= LastScan; ScanY++) {
            if (IsRegionTileEligible(RegionId, FirstX - Distance, ScanY)) {
                Found = 1;
                Result = Distance;
            }
            if (IsRegionTileEligible(RegionId, LastX + Distance, ScanY)) {
                Found = 1;
                Result = Distance;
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
uint8_t GetCoarseMapValue(int X, int Y)
{
    if (X >= 0 && X <= 250 && Y >= 0 && Y <= 250)
        return CoarseMapValues[X / 2][Y / 2];
    return 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0006185d */
#define COARSE_VALUE CoarseMapValues[CoarseX][CoarseY]
/* scales the coarse map values around a tile, by ScalePercent at its centre and by less with the distance from it */
void ScaleCoarseMapDiamondAndRedraw(int TileX, int TileY, int32_t ScalePercent, int32_t Radius, uint8_t ReverseScale)
{
    int32_t CenterX, CenterY, CoarseX, CoarseY, CellPercent, Distance, Unused, LastCoarseX, LastCoarseY;
    (void)Unused;
    if (ScalePercent == 100)
        return;
    CenterX = TileX / 2;
    CenterY = TileY / 2;
    LastCoarseX = MinInt32(LAST_HALF_TILE, CenterX + Radius);
    for (CoarseX = MaxInt32(0, CenterX - Radius); CoarseX <= LastCoarseX; CoarseX++) {
        LastCoarseY = MinInt32(LAST_HALF_TILE, CenterY + Radius);
        for (CoarseY = MaxInt32(0, CenterY - Radius); CoarseY <= LastCoarseY; CoarseY++) {
            Distance = LONG_ABS(CenterX - CoarseX) + LONG_ABS(CenterY - CoarseY);
            CellPercent = (ScalePercent - 100) * MaxInt32(0, Radius + 1 - Distance) / (Radius + 1) + 100;
            if (ReverseScale != 0)
                CellPercent = (CellPercent / 2 + 10000) / CellPercent;
            COARSE_VALUE = MaxInt32(2, MinInt32(255, ((uint32_t)COARSE_VALUE * CellPercent + 50) / 100));
        }
    }
    RefreshOverviewCoarseValueArea(MaxInt32(0, TileX - Radius), MaxInt32(0, TileY - Radius),
                                   MinInt32(LAST_MAP_TILE, TileX + Radius), MinInt32(LAST_MAP_TILE, TileY + Radius),
                                   OverviewMapFormPtr);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00061ae9 */
void NEAR ScaleCoarseMapDiamond(int TileX, int TileY, int32_t ScalePercent, int32_t Radius, uint8_t ReverseScale)
{
    int32_t CenterX, CenterY, CoarseX, CoarseY, CellPercent, Distance, Unused, LastCoarseX, LastCoarseY;
    (void)Unused;
    if (ScalePercent == 100)
        return;
    CenterX = TileX / 2;
    CenterY = TileY / 2;
    LastCoarseX = MinInt32(LAST_HALF_TILE, CenterX + Radius);
    for (CoarseX = MaxInt32(0, CenterX - Radius); CoarseX <= LastCoarseX; CoarseX++) {
        LastCoarseY = MinInt32(LAST_HALF_TILE, CenterY + Radius);
        for (CoarseY = MaxInt32(0, CenterY - Radius); CoarseY <= LastCoarseY; CoarseY++) {
            Distance = LONG_ABS(CenterX - CoarseX) + LONG_ABS(CenterY - CoarseY);
            CellPercent = (ScalePercent - 100) * MaxInt32(0, Radius + 1 - Distance) / (Radius + 1) + 100;
            if (ReverseScale != 0)
                CellPercent = (CellPercent / 2 + 10000) / CellPercent;
            COARSE_VALUE = MaxInt32(2, MinInt32(255, ((uint32_t)COARSE_VALUE * CellPercent + 50) / 100));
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

#define REGION_AT(Col, Row) TileRegionIdHalfMap[(Col) / 2][Row]

#ifdef SPLICE
/* ADDRESS: MAIN 0x00061e62 */
uint16_t GetRegionIdAtCell(int TileX, int TileY)
{
    uint16_t Result;
    if (TileX < 0 || TileX > LAST_MAP_TILE || TileY < 0 || TileY > LAST_MAP_TILE)
        Result = 0;
    else if (REGION_AT(TileX, TileY) > 0)
        Result = REGION_AT(TileX, TileY);
    else {
        switch (TerrainSlopeKindMap[TileX][TileY]) {
            case 0:
                Result = REGION_AT(TileX - 1, TileY);
                break;
            case 1:
                Result = REGION_AT(TileX, TileY + 1);
                break;
            case 2:
                Result = REGION_AT(TileX + 1, TileY);
                break;
            case 3:
                Result = REGION_AT(TileX, TileY - 1);
                break;
            default:
                Result = 0;
                break;
        }
    }
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00061f93 */
uint8_t IsValidMapPoint(int X, int Y)
{
    if (X < 0 || X > 250 || Y < 0 || Y > 250)
        return 0;
    return 1;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00061fc2 */
uint8_t IsValidPackedMapPoint(int32_t Position)
{
    return IsValidMapPoint(LOW_WORD(Position), HIGH_WORD(Position));
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00061fdb */
/* a vertex height as a LongInt argument; the tile's corners are its own vertex, its left, upper and upper left one */
#define VERTEX_HEIGHT(X, Y) ((uint16_t)TerrainHeightMap[X][Y])
uint8_t GetMaxCellHeight(int TileX, int TileY)
{
    if (TileX <= 0 || TileX >= 250 || TileY <= 0 || TileY >= 250)
        return 0;
    return MaxInt32(VERTEX_HEIGHT(TileX, TileY),
                    MaxInt32(VERTEX_HEIGHT(TileX - 1, TileY),
                             MaxInt32(VERTEX_HEIGHT(TileX, TileY - 1), VERTEX_HEIGHT(TileX - 1, TileY - 1))));
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0006208d */
uint8_t GetMinCellHeight(int TileX, int TileY)
{
    if (TileX <= 0 || TileX >= 250 || TileY <= 0 || TileY >= 250)
        return 0;
    return MinInt32(VERTEX_HEIGHT(TileX, TileY),
                    MinInt32(VERTEX_HEIGHT(TileX - 1, TileY),
                             MinInt32(VERTEX_HEIGHT(TileX, TileY - 1), VERTEX_HEIGHT(TileX - 1, TileY - 1))));
}
#endif

#ifdef HD
#define INFO_STRIP_HEIGHT 18
#define STRIP_HEIGHT(Image) 16
#else
#define STRIP_HEIGHT(Image) (Image)->Control.Height
#define INFO_STRIP_HEIGHT STRIP_HEIGHT(MainScreenFormPtr->InfoImage)
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0006213f */
void RestoreInfoImageStrip(uint16_t Left, uint16_t Width)
{
    uint16_t DestinationDC, SourceDC;
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(InfoStripBackgroundBitmap));
    DestinationDC = TCanvas__GetHandle(IMAGE_CANVAS(MainScreenFormPtr->InfoImage));
    BitBlt(DestinationDC, Left, 0, Width, INFO_STRIP_HEIGHT, SourceDC, Left, 0, SRCCOPY);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000621a8 */
void RestoreStatusImageStrip(uint16_t Left, uint16_t Width)
{
    uint16_t DestinationDC, SourceDC;
    SourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(StatusStripBackgroundBitmap));
    DestinationDC = TCanvas__GetHandle(IMAGE_CANVAS(MainScreenFormPtr->Statusimage));
    BitBlt(DestinationDC, Left, 0, Width, STRIP_HEIGHT(MainScreenFormPtr->Statusimage), SourceDC, Left, 0, SRCCOPY);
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
        DrawBitmapText(MainScreenFormPtr->InfoImage, 11, 4, 1, 120, 1, 2, S);
    else
        DrawBitmapText(MainScreenFormPtr->InfoImage, 10, 4, 1, 120, 1, 2, S);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0006228d */
void DrawRightInfoText(uint8_t *SArg)
{
    uint8_t S[256];
#ifdef HD
    TImageFields *Strip;
    int StripWidth;
#endif
    StrParam(S, SArg);
#ifdef HD
    Strip = MainScreenFormPtr->InfoImage;
    StripWidth = TPicture__GetWidth(Strip->Picture) / BitmapScale(Strip);
    RestoreInfoImageStrip(StripWidth - 240, 240);
    DrawBitmapText(Strip, 10, StripWidth - 190, 1, 182, 1, 2, S);
#else
    RestoreInfoImageStrip(400, 640);
    DrawBitmapText(MainScreenFormPtr->InfoImage, 10, 450, 1, 182, 1, 2, S);
#endif
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000622de */
void DrawStatusText(uint8_t *SArg)
{
    uint8_t S[256];
    StrParam(S, SArg);
    RestoreStatusImageStrip(0, 220);
    DrawBitmapText(MainScreenFormPtr->Statusimage, 11, 2, 0, 200, 1, 1, S);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0006232d */
void ShowStatusMessage(uint16_t MessageIndex)
{
    StatusMessageTicks = 20;
    DrawStatusText(StatusMessagesPtr[MessageIndex - 1]);
    PlaySoundEffect(12);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0006235a */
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
            PStrCat(Temp, StatusMessagesPtr[30 - 1]);
            DrawStatusText(Temp);
            PlaySoundEffect(12);
        }
    } else
        ShowStatusMessage(STATUS_BUILDING_IN_WAY);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000623d3 */
#define GLYPH (Text[CharacterIndex])
#define GLYPH_ADVANCE FontGlyphAdvanceBytes[GLYPH]
#define LINE Lines[LineIndex]
#define MAXIMUM_TEXT_LINES 10
#define GLYPH_WIDTH 12
#define GLYPH_HEIGHT 14
#define UNUSED_WIDTH (Width - WidthOrCursorX)
#define UNUSED_WIDTH_WITHOUT_GLYPH (UNUSED_WIDTH - GLYPH_ADVANCE)
/* the line's start for text centred (1), right (2) or left aligned in the width left over */
#define ALIGN_LINE(CentredSpace, RightSpace)                                                                           \
    switch (TextAlignment) {                                                                                           \
        case 1:                                                                                                        \
            LINE.OffsetX = (CentredSpace) / 2;                                                                         \
            break;                                                                                                     \
        case 2:                                                                                                        \
            LINE.OffsetX = RightSpace;                                                                                 \
            break;                                                                                                     \
        default:                                                                                                       \
            LINE.OffsetX = 0;                                                                                          \
            break;                                                                                                     \
    }
#ifdef HD
#define HAS_LINE_LEFT LineIndex != MAXIMUM_TEXT_LINES - 1 &&
#else
#define HAS_LINE_LEFT
#endif
void DrawBitmapText(TObject Image, uint16_t FontIndex, int Left, int Top, int Width, uint8_t RefreshAfterDraw,
                    uint16_t TextAlignment, void *TextArg)
{
    uint8_t Text[256];
    uint16_t TargetCanvas;
    int CharacterIndex, BreakOrLineIndex, WidthOrCursorX, LineIndex, SavedWidthOrLineCount;
#ifdef HD
    uint8_t Advance, Glyph;
    TTextRender Render;
#endif
    struct {
        int EndIndex, OffsetX;
    } Lines[MAXIMUM_TEXT_LINES];
    uint8_t NoWordBreak, FitsFirstLine;
    int LastLine, LastCharacter;
    StrParam(Text, TextArg);
    if (Text[0] > 0) {
        TargetCanvas = TCanvas__GetHandle(IMAGE_CANVAS(REFERENCE(Image)));
        FontCanvasHandle = TCanvas__GetHandle(TBitmap__GetCanvas(FontBitmap));
        for (CharacterIndex = 0; CharacterIndex <= MAXIMUM_TEXT_LINES - 1; CharacterIndex++) {
            Lines[CharacterIndex].EndIndex = 0;
            Lines[CharacterIndex].OffsetX = 0;
        }
        CharacterIndex = 1;
        BreakOrLineIndex = 1;
        LineIndex = 0;
        WidthOrCursorX = 0;
        SavedWidthOrLineCount = 0;
        Lines[0].EndIndex = 0;
        Lines[1].EndIndex = 1;
        Lines[0].OffsetX = 0;
        Lines[1].OffsetX = 0;
        NoWordBreak = 1;
        if (Text[0] > 1) {
            while (HAS_LINE_LEFT Text[0] > CharacterIndex) {
                while (GLYPH_ADVANCE + WidthOrCursorX <= Width && Text[0] > CharacterIndex) {
                    if (GLYPH == ' ') {
                        BreakOrLineIndex = CharacterIndex;
                        SavedWidthOrLineCount = WidthOrCursorX;
                        NoWordBreak = 0;
                    }
                    WidthOrCursorX = GLYPH_ADVANCE + WidthOrCursorX;
                    CharacterIndex++;
                }
                if (Text[0] <= CharacterIndex && LineIndex == 0)
                    FitsFirstLine = 1;
                else
                    FitsFirstLine = 0;
                if (Text[0] > BreakOrLineIndex && GLYPH != ' ' && Text[0] > CharacterIndex &&
                    GLYPH_ADVANCE + WidthOrCursorX > Width) {
                    CharacterIndex = BreakOrLineIndex;
                    WidthOrCursorX = SavedWidthOrLineCount;
                    if (NoWordBreak == 1)
                        CharacterIndex = Text[0];
                    LineIndex++;
                    LINE.EndIndex = CharacterIndex;
                    ALIGN_LINE(UNUSED_WIDTH, UNUSED_WIDTH)
                } else {
                    if (NoWordBreak != 0)
                        CharacterIndex = Text[0];
                    LineIndex++;
                    LINE.EndIndex = CharacterIndex;
                    if (NoWordBreak != 0) {
                        ALIGN_LINE(UNUSED_WIDTH_WITHOUT_GLYPH, UNUSED_WIDTH_WITHOUT_GLYPH)
                    } else if (FitsFirstLine != 0) {
                        ALIGN_LINE(UNUSED_WIDTH_WITHOUT_GLYPH, UNUSED_WIDTH_WITHOUT_GLYPH)
                    } else {
                        ALIGN_LINE(UNUSED_WIDTH, UNUSED_WIDTH_WITHOUT_GLYPH)
                    }
                }
                WidthOrCursorX = 0;
            }
            SavedWidthOrLineCount = LineIndex;
        } else {
#ifdef HD
            SavedWidthOrLineCount = 1;
#endif
            LineIndex = 1;
            ALIGN_LINE(Width - FontGlyphAdvanceBytes[Text[1]], Width - FontGlyphAdvanceBytes[Text[1]])
        }
#ifdef HD
        BeginTextRender(&Render, TargetCanvas, FontCanvasHandle, BitmapScale(Image), FontIndex);
        TRY
        {
            LastLine = SavedWidthOrLineCount;
            for (LineIndex = 1; LineIndex <= LastLine; LineIndex++) {
                WidthOrCursorX = Left + LINE.OffsetX;
                LastCharacter = LINE.EndIndex;
                for (CharacterIndex = Lines[LineIndex - 1].EndIndex + 1; CharacterIndex <= LastCharacter;
                     CharacterIndex++) {
                    Glyph = FontGlyphColumnBytes[GLYPH];
                    Advance = GLYPH_ADVANCE;
                    RenderGlyph(&Render, WidthOrCursorX, Top, Advance, Glyph, GLYPH);
                    WidthOrCursorX += Advance;
                }
                Top += GLYPH_HEIGHT;
            }
        }
        FINALLY
        {
            EndTextRender(&Render);
        }
        END_FINALLY
#else
        LineIndex = 1;
        WidthOrCursorX = Left + LINE.OffsetX;
        LastLine = SavedWidthOrLineCount;
        for (BreakOrLineIndex = 0; BreakOrLineIndex <= LastLine; BreakOrLineIndex++) {
            LastCharacter = LINE.EndIndex;
            for (CharacterIndex = Lines[LineIndex - 1].EndIndex + 1; CharacterIndex <= LastCharacter;
                 CharacterIndex++) {
                BitBlt(TargetCanvas, WidthOrCursorX, Top, GLYPH_WIDTH, GLYPH_HEIGHT, FontCanvasHandle,
                       FontGlyphColumnBytes[GLYPH] * GLYPH_WIDTH, 0, SRCAND);
                BitBlt(TargetCanvas, WidthOrCursorX, Top, GLYPH_WIDTH, GLYPH_HEIGHT, FontCanvasHandle,
                       FontGlyphColumnBytes[GLYPH] * GLYPH_WIDTH, FontIndex * GLYPH_HEIGHT, SRCINVERT);
                WidthOrCursorX = GLYPH_ADVANCE + WidthOrCursorX;
            }
            LineIndex++;
            Top = Top + GLYPH_HEIGHT;
            WidthOrCursorX = Left + LINE.OffsetX;
        }
#endif
        if (RefreshAfterDraw != 0)
            TControl__Refresh(REFERENCE(Image));
    }
}
#undef GLYPH
#undef LINE
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00062972 */
void NEAR LoadFontMetrics(void)
{
    int LineIndex, GlyphInLine;
    TText MetricsFile;
    uint8_t MetricLine[256], Temp[256];
    AssignText(MetricsFile,
               (PStrLoad(Temp, GameDataDirectory), PStrCat(Temp, CODE_LITERAL(0x2958)), Temp)); /* fontdat1.dat */
    ResetText(MetricsFile);
    for (LineIndex = 0; LineIndex <= 31; LineIndex++) {
        if (Eof(MetricsFile) == 0)
            READ_LINE(MetricsFile, MetricLine);
        else
            Halt(0);
        for (GlyphInLine = 0; GlyphInLine <= 7; GlyphInLine++) {
            FontGlyphColumnBytes[LineIndex * 8 + GlyphInLine] = StrToInt((SysCopy(Temp, MetricLine, 1, 5), Temp));
            SysDelete(MetricLine, 1, 5);
        }
    }
    CloseText(MetricsFile);
    AssignText(MetricsFile,
               (PStrLoad(Temp, GameDataDirectory), PStrCat(Temp, CODE_LITERAL(0x2965)), Temp)); /* fontdat2.dat */
    ResetText(MetricsFile);
    for (LineIndex = 0; LineIndex <= 31; LineIndex++) {
        if (Eof(MetricsFile) == 0)
            READ_LINE(MetricsFile, MetricLine);
        else
            Halt(0);
        for (GlyphInLine = 0; GlyphInLine <= 7; GlyphInLine++) {
            FontGlyphAdvanceBytes[LineIndex * 8 + GlyphInLine] = StrToInt((SysCopy(Temp, MetricLine, 1, 5), Temp));
            SysDelete(MetricLine, 1, 5);
        }
    }
    CloseText(MetricsFile);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00062b19 */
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
#ifdef HD
    LoadOutlineInks(TCanvas__GetHandle(TBitmap__GetCanvas(FontBitmap)), FontGlyphColumnBytes['H']);
#endif
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00062b7e */
void ReleaseFontResources(void)
{
#ifdef HD
    ReleaseOutlineFonts();
#endif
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
    char Pad2[10];
    int Col;
    int Row;
    (void)Pad2;
    ViewportOriginX = 20;
    ViewportOriginY = 20;
    SavedMapPointBits.X = 20;
    SavedMapPointBits.Y = 20;
    for (Row = 0; Row <= 60; Row++) {
        for (Col = 0; Col <= 10; Col++) {
            IsometricGrid[Col][Row].X = (Row + 1) / 2 + Col;
            IsometricGrid[Col][Row].Y = -Col + Row / 2;
        }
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
    FreeMem(TerrainHeightMap, 0xF619);
    FreeMem(TerrainSlopeKindMap, 0xF619);
    FreeMem(TerrainBaseKindMap, 0xF619);
    FreeMem(StructureTileKindMap, 0xF619);
    FreeMem(TileVisualVariantMap, 0xF619);
    FreeMem(TileOwnerIdMap, 0xF619);
    FreeMem(TileRatingMap, 0xF619);
    FreeMem(TileRegionIdHalfMap, 0xF714);
    FreeMem(CoarseMapValues, 0x3E04);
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
    FreeMem(TileRenderDefinitionsPtr, 0x7F0);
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
    FreeMem(StatusMessagesPtr, 0x1F00);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x0006307a */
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
    FreeMem(GameCalendar, 10); /* SizeOf(TCalendarState) */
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
#ifdef HD
    TObject__Free(StatusStripBackgroundBitmap);
    TObject__Free(GroundAnimation2Bitmap);
#endif
    ReleaseGameResources();
}
#endif
