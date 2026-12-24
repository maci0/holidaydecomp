/* graphics.h: routines of GFX.PAS the C calls. */
#ifndef GRAPHICS_H
#define GRAPHICS_H

#include "types.h"

typedef uint8_t TMonthName[16];
/* GFX.TCalendarTextView: the fields of a TCalendarState. */
typedef struct {
    uint8_t *MonthNames; /* 16-byte strings, January first */
    uint8_t Day, Month;
    uint16_t Year;
} TCalendarTextView;

extern void *TCalendarState__Initialize(uint16_t Vmt, TCalendarTextView *Self); /* constructor: VMT offset, nil Self */
/* STRING RESULT */ extern void NEAR FormatHundredthsString(uint8_t *Result, uint8_t *Number);
extern void ApplyTileCoarseMapEffectAndRedraw(int TileX, int TileY, uint8_t BuildingKind, uint8_t ReverseScale);
extern void InitializeCoordinateQueue(TCoordinateQueue *Queue);
extern uint8_t AppendCoordinateQueueEntry(TCoordinateQueue *Queue, uint16_t TileY, uint16_t TileX, uint8_t Value);
extern uint8_t GetCoordinateQueueEntry(TCoordinateQueue *Queue, uint8_t Index, TMapPoint *Point);
extern uint8_t RemoveCoordinateQueueEntry(TCoordinateQueue *Queue, uint8_t Index);
extern uint8_t GetCoordinateQueueCount(TCoordinateQueue *Queue);
extern uint8_t GetCalendarDay(TCalendarTextView *Calendar);
extern uint8_t GetCalendarMonth(TCalendarTextView *Calendar);
extern uint16_t GetCalendarYear(TCalendarTextView *Calendar);
extern void WriteCalendarDate(void *Stream, TCalendarTextView *Calendar);
extern void ReadCalendarDate(void *Stream, TCalendarTextView *Calendar);
extern uint16_t ValidateTilePlacement(int OriginX, int OriginY, uint8_t BuildingKind, uint8_t Actor, int32_t *Cost);
extern uint8_t RemoveByteBufferEntry(uint8_t **Buffer, uint8_t Index);
extern uint8_t GetByteBufferCount(uint8_t **Buffer);
extern void WriteByteBuffer(void *Stream, uint8_t **Buffer);
extern void ReadByteBuffer(void *Stream, uint8_t **Buffer);
extern void WriteCoordinateQueue(void *StateFile, TCoordinateQueue *Queue);
extern void ReadCoordinateQueue(void *StateFile, TCoordinateQueue *Queue);
extern void ClearCoordinateQueue(TCoordinateQueue *Queue);
extern void ReleaseCoordinateQueue(TCoordinateQueue *Queue);
extern void ScaleCoarseMapAtPoint(int TileX, int TileY, int32_t ScalePercent);
extern int32_t ClampNonNegative(int32_t Value);
extern int32_t SquareInt32(int32_t Value);
extern int32_t MaxInt32(int32_t Left, int32_t Right);
extern int32_t MinInt32(int32_t Left, int32_t Right);
/* STRING RESULT */ extern void FormatScaledHundredths(uint8_t *Result, int32_t Value);
/* STRING RESULT */ extern void FormatScaledInteger(uint8_t *Result, int32_t Value); /* GFX */
extern uint8_t PointWithinBounds(int X, int Y, int MinX, int MinY, int MaxX, int MaxY);
extern uint16_t GetRegionIdAtCell(int TileX, int TileY);
extern uint8_t GetRegionRoadOrBridgeFlag(uint16_t RegionId, int TileX, int TileY);
extern uint8_t GetCoarseMapValue(int X, int Y);
extern void NEAR ScaleCoarseMapDiamond(int TileX, int TileY, int32_t ScalePercent, int32_t Radius, uint8_t Backward);
extern void ScaleCoarseMapDiamondAndRedraw(int TileX, int TileY, int32_t ScalePercent, int32_t Radius,
                                           uint8_t Backward);
extern uint8_t IsValidMapPoint(int X, int Y);
extern uint8_t IsValidPackedMapPoint(int32_t Position);
extern int32_t AbsDifference32(int32_t Left, int32_t Right);
extern uint8_t GetMaxCellHeight(int TileX, int TileY);
extern uint8_t GetMinCellHeight(int TileX, int TileY);
extern void RestoreInfoImageStrip(uint16_t Left, uint16_t Width);
extern void RestoreStatusImageStrip(uint16_t Left, uint16_t Width);
/* REF ARGS */ extern void DrawStatusText(uint8_t *Text);
extern void ShowStatusMessage(uint16_t MessageIndex);
extern void ShowTileStatusMessage(uint16_t TileY, uint16_t TileX);
extern void DrawSignedInfoText(uint8_t *SArg);
/* REF ARGS */ extern void DrawBitmapText(TObject Image, uint16_t FontIndex, int Left, int Top, int Width,
                                          uint8_t RefreshAfterDraw, uint16_t TextAlignment, void *Text);
/* STRING RESULT */ extern void GetMappedCategoryName(uint8_t *Result, uint8_t ClassID);
extern void NEAR LoadFontMetrics(void);
extern void InitializeFontResources(void);
extern void ReleaseFontResources(void);
extern void ReleaseGameResources(void);
extern void NEAR LoadGameDataTables(void);
extern void NEAR LoadGameBitmaps(void);
extern void NEAR InitializeGameSubsystems(void);
extern void NEAR AllocateMapLayers(void);
extern void NEAR InitializeGameDataTables(void);
extern void NEAR InitializeIsometricCoordinateGrid(void);
extern void NEAR ReleaseGameDataTables(void);
extern void NEAR ReleaseMapLayers(void);
extern void NEAR AllocateGameDataTables(void);
extern void NormalizeMapPoint(int32_t Position, TPoint *Point);
extern void ApplyTileCoarseMapEffect(int TileX, int TileY, uint8_t BuildingKind, uint8_t ReverseScale);
extern uint8_t NEAR IsRegionTileEligible(uint16_t RegionId, uint16_t TileX, uint16_t TileY);
extern uint16_t FindEligibleRegionTileDistance(int FirstX, int FirstY, int LastX, int LastY);
extern void ReadGameCalendar(void *StateFile);
extern void WriteGameCalendar(void *StateFile);
/* STRING RESULT */ extern void FormatGroupedNumberString(uint8_t *Result, uint8_t *Number);
/* STRING RESULT */ /* REF ARGS 2 */ extern void FormatCalendarDate(uint8_t *Result, TCalendarTextView *Calendar);
/* REF ARGS */ extern void DrawRightInfoText(uint8_t *Text);
extern void ReleaseGameSession(void);
extern void InitializeGameResources(void);

extern void GenerateMapWithBusyCursor(void);
extern void LoadGameResources(void);
extern void CacheBitmapCanvasHandles(void);
extern void AdvanceCalendarDay(TCalendarTextView *Calendar);

#endif
