/* news_tv.h: routines of MONITOR.PAS the C calls. */
#ifndef NEWS_TV_H
#define NEWS_TV_H

#include "types.h"
#include "vcl.h"

/* MONITOR.TNewsQueueEntry (0x11C bytes). */
typedef struct TNewsQueueEntry {
    int32_t Stamp;
    uint16_t FirstNameIndex, SecondNameIndex;
    int32_t FirstAmount, SecondAmount;
    int TemplateCode;
    uint16_t Kind;
    uint8_t DateText[256];
    uint16_t EventX, EventY, PreviousViewportX, PreviousViewportY;
} TNewsQueueEntry;

/* MONITOR.TFernseher. */
typedef struct TFernseher {
    TFormFields Form;
    void *tvimage, *tvleiimage; /* TImage */
    void *MediaPlayer1;         /* TMediaPlayer */
    void *Panel1;               /* TPanel */
    void *MediaPlayer2;         /* TMediaPlayer */
    uint8_t TitleDragging;
    TPoint TitleDragAnchor, TitleDragCursor;
    int TitleExpandedHeight;
    uint8_t TitleCollapsed;
} TFernseher;

extern void CloseNewsMonitor(void);
extern void NEAR DrawNewsEntry(uint16_t NewsIndex);
extern void HandleMonitorImageMouseDown(int X, int Y);
extern void HandleMonitorImageMouseUp(int X, int Y);
extern void HandleMonitorTitleMouseDown(int X, int Y);
extern void HandleMonitorTitleMouseUp(int X, int Y);
extern void LoadNewsMonitorResources(void);
extern void FreeNewsMonitorResources(void);
extern void SaveGameToFile(uint8_t *FileName);
extern void LoadBuildingPositions(void);
extern void LoadBuildingNumbers(void);
extern void LoadGroundPositions(void);
extern void LoadGroundNumbers(void);
extern void LoadGraphicPositions(void);
extern void LoadRoadPositions(void);
extern void LoadRiverPositions(void);
extern void LoadBuildingPrices(void);
extern void LoadBuildingData(void);
extern void LoadBuildingNames(void);
extern void LoadBuildingCategoryNames(void);
extern void LoadErrorMessages(void);
extern void NEAR StopMonitorVideo(void);

#endif
