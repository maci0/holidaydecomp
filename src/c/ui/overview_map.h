/* overview_map.h: routines of UEMAP2.PAS the C calls. */
#ifndef OVERVIEW_MAP_H
#define OVERVIEW_MAP_H

#include "types.h"
#include "vcl.h"

#define LAYER_ATLAS_BOUNDS_BYTES 48 /* PressedLayerAtlasBounds */
/* UEMAP2.TOverviewWindowView. */
typedef struct TOverviewWindowView {
    TFormFields Form;
    TControlFields *HeadingImage, *ReliefToggleImage, *VerticalScrollImage, *MenuImage, *MapImage; /* TImage */
    uint8_t *ScrollTimers[2]; /* vertical, horizontal TTimer */
    int8_t SelectedLayerControl, LayerIndex;
    uint8_t PressedControl;
    int MapImageWidth, MapImageHeight;
    uint8_t ReliefEnabled;
    uint16_t SavedOnlyFirstWord, SavedOnlySecondWord;
    uint8_t SavedOnlyByte, DraggingVerticalThumb, ScrollUpPressed, ScrollDownPressed;
    void *PressedLayerAtlasBounds;
    TCaption *HeadingCaption;
    int MapScrollPixelX, MapScrollPixelY;
    TPoint HeadingDragOffset, HeadingDragCursor;
    int HorizontalThumbGrabX;
    uint16_t VerticalThumbGrabY;
    int VerticalScrollMaximum, VerticalScrollMinimum, VerticalScrollValue;
    int HorizontalScrollMaximum, HorizontalScrollMinimum, HorizontalScrollValue;
    int PanAnchorX, PanAnchorY;
    uint16_t SavedOnlyTailWord;
    void *MapTileAtlas, *ViewportOutlineBitmap, *LargeHeadingBitmap, *SmallHeadingBitmap; /* TBitmap */
    void *LargePressedHeadingBitmap, *SmallPressedHeadingBitmap, *SlopeToggleBitmap, *ReliefToggleBitmap;
    void *PressedSlopeToggleBitmap, *PressedReliefToggleBitmap, *LargeMenuBitmap, *SmallMenuBitmap;
    void *PressedMenuAtlas, *LargeVerticalScrollBitmap, *SmallVerticalScrollBitmap;
    TRect (*LayoutControlBounds)[22]; /* TOverviewLayoutBounds: [2][22] */
    uint8_t HeadingDoubleClick;
    int8_t LayoutIndex;
} TOverviewWindowView;

extern uint16_t ProjectOverviewPixelX(uint16_t CellX, uint16_t CellY, TOverviewWindowView *Window);
extern uint16_t ProjectOverviewPixelY(uint16_t CellX, uint16_t CellY, TOverviewWindowView *Window);
extern void RedrawOverviewPixelRect(uint8_t LayerMask, uint16_t LeftPixel, uint16_t TopPixel, uint16_t RightPixel,
                                    uint16_t BottomPixel, uint8_t ExpandLayerBounds, TOverviewWindowView *Window);

extern uint16_t GetOwnershipReliefAtlasY(uint16_t CellX, uint16_t CellY);
extern uint16_t GetOwnershipSlopeAtlasY(uint16_t CellX, uint16_t CellY);
extern uint16_t GetTerrainReliefAtlasY(uint16_t CellX, uint16_t CellY);
extern uint16_t GetStructureReliefAtlasY(uint16_t CellX, uint16_t CellY);
extern uint16_t GetStructureSlopeAtlasY(uint16_t CellX, uint16_t CellY);
extern uint16_t GetStructureClassesAtlasY(uint16_t CellX, uint16_t CellY);
extern void BlitOverviewTiles(uint16_t Left, uint16_t Top, uint16_t Right, uint16_t Bottom, TAtlasCoordinate AtlasX,
                              TAtlasCoordinate AtlasY, void *Window);
#ifdef HD
/* STRING RESULT */ extern void HDOverviewOutline(TRect *Result, TOverviewWindowView *Window);
extern void CenterMainMapFromOverview(int X, int Y, TOverviewWindowView *Window);
#endif
extern void DrawOverviewViewportOutline(TOverviewWindowView *Window);
extern void EraseOverviewViewportOutline(TOverviewWindowView *Window);
extern void RefreshOverviewCoarseValueArea(uint16_t FirstCellX, uint16_t FirstCellY, uint16_t LastCellX,
                                           uint16_t LastCellY, TOverviewWindowView *Window);
extern void RefreshOverviewRouteArea(uint16_t FirstCellX, uint16_t FirstCellY, uint16_t LastCellX, uint16_t LastCellY,
                                     TOverviewWindowView *Window);
extern void RefreshOverviewRemovalArea(uint16_t FirstCellX, uint16_t FirstCellY, uint16_t LastCellX, uint16_t LastCellY,
                                       TOverviewWindowView *Window);
extern void RefreshOverviewPlacementArea(uint16_t FirstCellX, uint16_t FirstCellY, uint16_t LastCellX,
                                         uint16_t LastCellY, TOverviewWindowView *Window);
extern void RefreshOverviewChangedArea(uint16_t FirstCellX, uint16_t FirstCellY, uint16_t LastCellX, uint16_t LastCellY,
                                       TOverviewWindowView *Window);
extern void RefreshOverviewLayers1To4Area(uint16_t FirstCellX, uint16_t FirstCellY, uint16_t LastCellX,
                                          uint16_t LastCellY, TOverviewWindowView *Window);
extern void RedrawOverviewMapCellRect(uint8_t Layers, uint16_t FirstCellX, uint16_t FirstCellY, uint16_t LastCellX,
                                      uint16_t LastCellY, uint8_t Expand, void *Window);
extern void DrawOverviewPixels(uint16_t LeftPixel, uint16_t TopPixel, uint16_t RightPixel, uint16_t BottomPixel,
                               TOverviewWindowView *Window);
extern void RedrawOverviewPixelsWithOutline(uint8_t Layers, uint16_t LeftPixel, uint16_t TopPixel, uint16_t RightPixel,
                                            uint16_t BottomPixel, uint8_t ExpandLayerBounds, uint8_t EraseOldOutline,
                                            TOverviewWindowView *Window);
extern void DrawOverviewPixelsForActiveLayer(uint8_t Layers, uint16_t LeftPixel, uint16_t TopPixel, uint16_t RightPixel,
                                             uint16_t BottomPixel, uint8_t ExpandLayerBounds, void *Window);
extern void PanOverviewMap(int DeltaX, int DeltaY, TOverviewWindowView *Window);
extern void SetOverviewVerticalThumb(uint16_t Value, TOverviewWindowView *Window);
extern int32_t GetOverviewVerticalThumbY(TOverviewWindowView *Window);
extern int32_t OverviewVerticalThumbYToScrollValue(int32_t ThumbY, TOverviewWindowView *Window);
extern void DrawOverviewVerticalThumb(TOverviewWindowView *Window);
extern void EraseOverviewVerticalThumb(TOverviewWindowView *Window);
/* REF ARGS */ extern void StepOverviewVerticalScroll(int ScrollDelta, TOverviewWindowView *Window);
extern void SetOverviewHorizontalThumb(int Value, TOverviewWindowView *Window);
extern int32_t GetOverviewHorizontalThumbX(TOverviewWindowView *Window);
extern void DrawOverviewHorizontalThumb(TOverviewWindowView *Window);
extern void EraseOverviewHorizontalThumb(TOverviewWindowView *Window);
/* REF ARGS */ extern void StepOverviewHorizontalScroll(int ScrollDelta, TOverviewWindowView *Window);
extern void SelectOverviewLayer(int8_t ControlIndex, TOverviewWindowView *Window);
extern void RestoreOverviewControlBitmap(void *Image, int8_t ControlIndex, void *Bitmap, TOverviewWindowView *Window);
extern void LayoutOverviewControls(TOverviewWindowView *Window);
extern void DrawOverviewCloseCaption(TOverviewWindowView *Window);
extern void ResizeOverviewForLayout(TOverviewWindowView *Window);
extern void CloseOverviewWindow(TOverviewWindowView *Window);
/* REF ARGS */ extern void ActivateOverviewWindow(TOverviewWindowView *Window);
extern void InitializeOverviewWindow(TOverviewWindowView *Window);
extern void ReleaseOverviewWindowAssets(TOverviewWindowView *Window);
extern uint16_t GetCoarseValuesAtlasX(uint16_t CellX, uint16_t CellY);
extern uint16_t GetCoarseValuesAtlasY(uint16_t CellX, uint16_t CellY);
extern uint16_t GetOwnershipReliefAtlasX(uint16_t CellX, uint16_t CellY);
extern uint16_t GetOwnershipSlopeAtlasX(uint16_t CellX, uint16_t CellY);
extern uint16_t GetStructureClassesAtlasX(uint16_t CellX, uint16_t CellY);
extern uint16_t GetStructureReliefAtlasX(uint16_t CellX, uint16_t CellY);
extern uint16_t GetStructureSlopeAtlasX(uint16_t CellX, uint16_t CellY);
extern uint16_t GetTerrainReliefAtlasX(uint16_t CellX, uint16_t CellY);
extern uint16_t GetTerrainSlopeAtlasX(uint16_t CellX, uint16_t CellY);
extern uint16_t GetTerrainSlopeAtlasY(uint16_t CellX, uint16_t CellY);
extern uint16_t GetTileRatingAtlasX(uint16_t CellX, uint16_t CellY);
extern uint16_t GetTileRatingAtlasY(uint16_t CellX, uint16_t CellY);
extern void OverviewPixelsToMapCell(int PixelX, int PixelY, int *CellX, int *CellY, int *PixelRemainderX,
                                    int *PixelRemainderY, TOverviewWindowView *Window);
extern void RefreshOverviewTileRatingArea(uint16_t FirstCellX, uint16_t FirstCellY, uint16_t LastCellX,
                                          uint16_t LastCellY, TOverviewWindowView *Window);
extern void RefreshOverviewMapArea(uint16_t FirstCellX, uint16_t FirstCellY, uint16_t LastCellX, uint16_t LastCellY,
                                   TOverviewWindowView *Window);
extern void ReadOverviewWindowState(void *Stream, struct TOverviewWindowView *Window);
extern void WriteOverviewWindowState(void *Stream, struct TOverviewWindowView *Window);
extern void ResetOverviewToLargeLayout(TOverviewWindowView *Window);
extern int32_t OverviewHorizontalThumbXToScrollValue(int32_t ThumbX, TOverviewWindowView *Window);

extern void StartOverviewVerticalScroll(int Direction, TObject UnusedWindow);
extern uint8_t HitTestOverviewControl(uint16_t PixelX, uint16_t PixelY, int8_t ControlIndex,
                                      TOverviewWindowView *Window);

#endif
