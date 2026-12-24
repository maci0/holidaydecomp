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
#define EVENT_POINT(Entry) (*(int32_t *)&(Entry).EventX)
#define PREVIOUS_VIEWPORT(Entry) (*(int32_t *)&(Entry).PreviousViewportX)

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

/* MONITOR.TSharedMonitorMediaName: file names, string[12]. */
typedef struct TNewsMediaName {
    uint8_t Image[13], Video[13], Sound[13];
} TNewsMediaName;

/* MAP news message kinds: the QueueNewsMessage argument */
#define NEWS_EASTER_STATUES_AUCTIONED 2
#define NEWS_KILLER_SHARKS_SIGHTED 4
#define NEWS_OIL_SPILL 5
#define NEWS_EARTHQUAKE 6
#define NEWS_STONEHENGE_HANDED_OVER 11
#define NEWS_EIFFEL_TOWER_DISMANTLING 14
#define NEWS_STATUE_OF_LIBERTY_SOLD 17
#define NEWS_LEANING_TOWER_SOLD 20
#define NEWS_GAS_EXPLOSION 23
#define NEWS_CONSTRUCTION_STRIKE 24
#define NEWS_RESORT_OWNER_CRITICIZED 25
#define NEWS_PIRANHA_SABOTAGE_THWARTED 27
#define NEWS_SABOTEUR_LEFT_ISLAND 28
#define NEWS_BOMB_ATTACK_THWARTED 29
#define NEWS_BRIBERY_UNCOVERED 30
#define NEWS_HOTELIER_SUSPECTED 31
#define NEWS_HOTELIER_BEHIND_SABOTAGE 32
#define NEWS_POOL_ACCIDENTS 33
#define NEWS_SURF_CHAMPIONSHIP_SPONSORED 37
#define NEWS_EARTHQUAKE_OVER 39
#define NEWS_ISLAND_OPEN_SIGNED 40
#define NEWS_RESORT_CHANGED_OWNER 41
#define NEWS_RESORT_BOUGHT_OUT 42
#define NEWS_STORM_SURGE 43
#define NEWS_STENCH_ATTACK 47
#define NEWS_RAT_PLAGUE 48
#define NEWS_SPHINX_SOLD 52
#define NEWS_PYRAMID_SOLD 55
#define NEWS_BRANDENBURG_GATE_SOLD 58
#define NEWS_BIG_BEN_SOLD 61
#define NEWS_STINK_BOMBS_SOLVED 62
#define NEWS_SABOTEUR_ARRESTED 63
#define NEWS_RUNWAY_SOAP_REMOVED 64
#define NEWS_ROAD_SABOTAGE_THWARTED 65
#define NEWS_PLANE_CRASH 66
#define NEWS_MISS_HOLIDAY_SPONSORED 86
#define NEWS_SURF_CHAMPIONSHIP_RUNNING 87
#define NEWS_TENNIS_EVENT_CROWDS 88
#define NEWS_MISS_HOLIDAY_CONTEST_RUNNING 89
extern void QueueNewsMessage(uint16_t MessageKind, uint16_t FirstNameIndex, uint16_t SecondNameIndex,
                             int32_t FirstAmount, int32_t SecondAmount, int32_t EventPoint, uint8_t CenterOnEvent);
extern void CloseNewsMonitor(void);
extern void UpdateNewsMonitorPlayback(void);
extern void ShowNewsEntry(uint16_t NewsIndex);
extern void TFernseher__FormKeyDown(TObject Sender, uint16_t *Key, uint8_t Shift, void *Self);
extern void NEAR DrawNewsEntry(uint16_t NewsIndex);
extern void HandleMonitorImageMouseDown(int X, int Y);
extern void HandleMonitorImageMouseUp(int X, int Y);
extern void HandleMonitorTitleMouseDown(int X, int Y);
extern void HandleMonitorTitleMouseUp(int X, int Y);
extern void LoadNewsMonitorResources(void);
extern void FreeNewsMonitorResources(void);
extern void InitializeSessionOptions(void);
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

extern void LoadSavedGame(uint8_t *FileName);
extern void SaveTerrainMapToFile(uint8_t *FileName);
extern void ReadNewsMonitorState(void *StateFile);
extern void WriteNewsMonitorState(void *StateFile);
extern void LoadSabotageText(void);

/* STRING RESULT */ extern void NEAR FormatNewsMessage(uint8_t *Result, uint16_t NewsIndex);
#endif
