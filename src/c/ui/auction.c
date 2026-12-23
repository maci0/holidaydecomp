/* AUKTION.PAS: C routines. */
#include "rtl.h"
#include "vcl.h"
#include "win16.h"
#include "data.h"
#include "render/graphics.h"
#include "game/sound.h"
#include "game/world_objects.h"
#include "ui/finance_menu.h"
#include "ui/news_tv.h"
#include "ui/auction.h"

#ifdef SPLICE
/* ADDRESS: MAIN 0x000501d4 */
/* FRAME 2 */
uint8_t NEAR PointInAuctionRegion(int X, int Y, int8_t RegionIndex)
{
    uint8_t Result;
    Result = PointWithinBounds(X, Y, AuctionRegionBounds[RegionIndex][0], AuctionRegionBounds[RegionIndex][1],
                               AuctionRegionBounds[RegionIndex][2], AuctionRegionBounds[RegionIndex][3]);
    return Result;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000508ac */
/* FRAME 2 */
void ScheduleAuction(int32_t Selector, int32_t Amount)
{
    AuctionAmount0 = Amount;
    AuctionLastBidAmount = AuctionAmount0;
    AuctionSelector = (int)Selector;
    TTimer__SetEnabled(1, AuctionForm->Timer2);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000508e7 */
/* TimedEventTable rows */
#define BUILDING_AUCTION_EVENT 9
#define ACTOR_LIQUIDATION_EVENT 10
/* the news of a sponsored event or sold landmark, and the building it gives */
#define AWARD_AUCTION(News, BuildingKind)                                                                              \
    QueueNewsMessage(News, AuctionBidder, 0, AuctionAmount0, 0, ViewportPosition, 0);                                  \
    DispatchBuildingChoiceForActor(BuildingKind, (uint8_t)AuctionBidder)
/* FRAME 4 */
void NEAR SettleWinningAuctionBid(void)
{
    int32_t ViewportPosition;
    AdjustActorBalance(-AuctionAmount0, (uint8_t)AuctionBidder);
    if (AuctionBidder == 1) {
        AddFinanceAccountValue(0x67, -AuctionAmount0, FinanceMenuFormPtr);
        RefreshFinanceTotalsIfVisible(FinanceMenuFormPtr);
    }
    ViewportPosition = PackedViewportOrigin;
    _AX = AuctionSelector;
    if (_AX == 7) {
        AWARD_AUCTION(NEWS_SURF_CHAMPIONSHIP_SPONSORED, 113);
    } else if (_AX == 85) {
        AWARD_AUCTION(NEWS_MISS_HOLIDAY_SPONSORED, 121);
    } else if (_AX == 10) {
        AWARD_AUCTION(NEWS_STONEHENGE_HANDED_OVER, 30);
    } else if (_AX == 1) {
        AWARD_AUCTION(NEWS_EASTER_STATUES_AUCTIONED, 29);
    } else if (_AX == 6) {
        QueueNewsMessage(NEWS_EARTHQUAKE_OVER, AuctionBidder, 0, AuctionAmount0, 0, ViewportPosition, 0);
    } else if (_AX == 8) {
        AWARD_AUCTION(NEWS_ISLAND_OPEN_SIGNED, 111);
    } else if (_AX == 13) {
        AWARD_AUCTION(NEWS_EIFFEL_TOWER_DISMANTLING, 60);
    } else if (_AX == 16) {
        AWARD_AUCTION(NEWS_STATUE_OF_LIBERTY_SOLD, 35);
    } else if (_AX == 21) {
        QueueNewsMessage(NEWS_RESORT_CHANGED_OWNER, LOW_WORD(TimedEventTable[BUILDING_AUCTION_EVENT].FirstNamePair),
                         AuctionBidder, AuctionAmount0, 0, TimedEventTable[BUILDING_AUCTION_EVENT].PackedPosition, 1);
        SetBuildingFootprintOwner(TimedEventTable[BUILDING_AUCTION_EVENT].PackedPosition, (uint8_t)AuctionBidder);
        AdjustActorBalance(AuctionAmount0, (uint8_t)LOW_WORD(TimedEventTable[BUILDING_AUCTION_EVENT].FirstNamePair));
    } else if (_AX == 22) {
        QueueNewsMessage(NEWS_RESORT_BOUGHT_OUT, LOW_WORD(TimedEventTable[ACTOR_LIQUIDATION_EVENT].FirstNamePair),
                         AuctionBidder, AuctionAmount0, 0, ViewportPosition, 0);
        ReplaceActorOwnershipGridValue((uint8_t)LOW_WORD(TimedEventTable[ACTOR_LIQUIDATION_EVENT].FirstNamePair),
                                       (uint8_t)AuctionBidder);
    } else if (_AX == 60) {
        AWARD_AUCTION(NEWS_BIG_BEN_SOLD, 110);
    } else if (_AX == 51) {
        AWARD_AUCTION(NEWS_SPHINX_SOLD, 108);
    } else if (_AX == 19) {
        AWARD_AUCTION(NEWS_LEANING_TOWER_SOLD, 37);
    } else if (_AX == 57) {
        AWARD_AUCTION(NEWS_BRANDENBURG_GATE_SOLD, 126);
    } else if (_AX == 54) {
        AWARD_AUCTION(NEWS_PYRAMID_SOLD, 125);
    }
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00050c82 */
/* FRAME 10 */
void NEAR ResolveAuctionWithComputerBid(void)
{
    int Attempt;
    int32_t Offer, Bidder;
    if (MaxInt32(
            AuctionAmounts[2],
            MaxInt32(AuctionAmounts[3],
                     MaxInt32(AuctionAmounts[4],
                              MaxInt32(AuctionAmounts[5],
                                       MaxInt32(AuctionAmounts[6], MaxInt32(AuctionAmounts[7], AuctionAmounts[8])))))) >
        AuctionAmounts[0]) {
        for (Attempt = 0;; Attempt++) {
            Offer =
                LONG_SUM(LONG_PRODUCT((int32_t)Random(20), LONG_QUOTIENT(20, AuctionAmounts[0])), AuctionAmounts[0]);
            Bidder = Random(7) + 2;
            if (AuctionAmounts[(int)Bidder] > Offer) {
                Attempt = 100; /* leaves the loop */
                AuctionBidder = (int)Bidder;
                AuctionAmounts[0] = Offer;
                SettleWinningAuctionBid();
            }
            if (Attempt == 100)
                break;
        }
    } else if (AuctionSelector == 22)
        ClearActorOwnedMapObjects((uint8_t)*(uint16_t *)&TimedEventTable[ACTOR_LIQUIDATION_EVENT].FirstNamePair);
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x0005190d */
void TAuktionsform__Timer1Timer(TObject Sender, TAuktionsform *Self)
{
    TTimer__SetEnabled(0, AuctionForm->Timer1);
    if (COMPONENT_TAG(Self->Timer1) == 0)
        CloseAuctionWindow();
    SettleWinningAuctionBid();
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00051940 */
void TAuktionsform__Timer2Timer(TObject Sender, void *Self)
{
    if (NewsSpeechOpen == 0) {
        TTimer__SetEnabled(0, AuctionForm->Timer2);
        BeginAuction((int32_t)AuctionSelector, AuctionAmount0);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00051b77 */
void TAuktionsform__leisteMouseDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, void *Self)
{
    if (PointInAuctionRegion(X, Y, 6)) {
        AuctionPressedRegion = 6;
        AuctionBlitSourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(SharedButtonBitmap1));
        AuctionTransferBlitDC = TCanvas__GetHandle(TImage__GetCanvas(AuctionForm->leiste));
        BitBlt(AuctionTransferBlitDC, 0, 0, 16, 16, AuctionBlitSourceDC, 0, 0, 0x00CC0020L);
        TControl__Refresh(AuctionForm->leiste);
        ResolveAuctionWithComputerBid();
    }
    if (PointInAuctionRegion(X, Y, 5)) {
        AuctionPressedRegion = 5;
        GetCursorPos(&WindowDragOffset);
        WindowDragOffset.X = WindowDragOffset.X - AuctionForm->Form.Left; /* - Left */
        WindowDragOffset.Y = WindowDragOffset.Y - AuctionForm->Form.Top;  /* - Top */
        TForm__SetClientHeight(16, AuctionForm);
        AuctionTitleCollapsed = (Shift & 0x40) != 0;
    }
} /* ssDouble */
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00051c4d */
void TAuktionsform__leisteMouseMove(TObject Sender, uint8_t Shift, int X, int Y, void *Self)
{
    if (AuctionPressedRegion == 5 && (Shift & 8) != 0) { /* ssLeft */
        GetCursorPos(&WindowDragCursor);
        TControl__SetLeft((int)MinInt32((int32_t)((int)DisplayWidth - AuctionForm->Form.Width),
                                        MaxInt32(0, (int32_t)(WindowDragCursor.X - WindowDragOffset.X))),
                          AuctionForm);
        TControl__SetTop((int)MinInt32((int32_t)((int)DisplayHeight - AuctionForm->Form.Height),
                                       MaxInt32(0, (int32_t)(WindowDragCursor.Y - WindowDragOffset.Y))),
                         AuctionForm);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00051ce0 */
/* FRAME 256 */
void TAuktionsform__leisteMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TAuktionsform *Self)
{
    struct {
        uint8_t Temp[256];
    } L;
    if (AuctionPressedRegion == 5 && AuctionTitleCollapsed == 0)
        TForm__SetClientHeight(316, AuctionForm);
    if (PointInAuctionRegion(X, Y, 6) && AuctionPressedRegion == 6 && COMPONENT_TAG(Self->Timer1) == 0)
        CloseAuctionWindow(); /* Timer1.Tag = 0 */
    AuctionTitleStripWorkBitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    PStrLoad(L.Temp, BitmapDirectory);
    PStrCat(L.Temp, CODE_LITERAL(0x1CD3)); /* auktleis.BMP; offset copied from the original */
    TGraphic__LoadFromFile(L.Temp, AuctionTitleStripWorkBitmap);
    AuctionTransferBlitDC = TCanvas__GetHandle(TBitmap__GetCanvas(AuctionTitleStripWorkBitmap));
    AuctionBackgroundCopyDC = TCanvas__GetHandle(TImage__GetCanvas(AuctionForm->leiste));
    BitBlt(AuctionBackgroundCopyDC, 0, 0, 340, 16, AuctionTransferBlitDC, 0, 0, 0x00CC0020L);
    TObject__Free(AuctionTitleStripWorkBitmap);
    DrawBitmapText(*(TObject *)&AuctionForm->leiste, 10, 0, 0, AuctionRegions[5][2] - AuctionRegions[5][0], 0, 1,
                   AuctionTexts[10]);
    TControl__Refresh(AuctionForm->leiste);
    AuctionPressedRegion = 0;
}
#endif

#define AUCTION_KNOPF (*(TObject *)&AuctionForm->knopfimage)
#define AMOUNT_TEXT(V)                                                                                                 \
    (FormatScaledInteger(L.Temp, V), PStrCat(L.Temp, CODE_LITERAL(0x2206)), PStrCat(L.Temp, CurrencyTextPtr),          \
     L.Temp) /* V + ' ' + currency; offset copied from the original */

#ifdef SPLICE
/* ADDRESS: MAIN 0x00052208 */
/* FRAME 256 */
void TAuktionsform__knopfimageMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TAuktionsform *Self)
{
    struct {
        uint8_t Temp[256];
    } L;
    if (GameFeatureFlags_L0002[1] != 0 && AuctionActive == 0) {
        if (PointInAuctionRegion(X, Y, 3) && AuctionPressedRegion == 3) {
            AuctionActive = 1;
            AuctionPanelBitmapDC = TCanvas__GetHandle(TBitmap__GetCanvas(AuctionPanelBitmap));
            AuctionTransferBlitDC = TCanvas__GetHandle(TImage__GetCanvas(AuctionForm->knopfimage));
            BitBlt(AuctionTransferBlitDC, AuctionRegions[2][0], AuctionRegions[2][1], 340, 65, AuctionPanelBitmapDC, 0,
                   0, 0x00CC0020L);
            DrawBitmapText(AUCTION_KNOPF, 10, 46, 8, 128, 0, 1, AuctionTexts[8]);
            DrawBitmapText(AUCTION_KNOPF, 10, 46, 22, 128, 0, 1, AMOUNT_TEXT(AuctionAmount0));
            DrawBitmapText(AUCTION_KNOPF, 10, 200, 6, 100, 0, 1,
                           AMOUNT_TEXT((_AX = LOW_WORD(AuctionAmount0), _DX = HIGH_WORD(AuctionAmount0), _CX = 20,
                                        _BX = 0, SysLongDiv())));
            DrawBitmapText(AUCTION_KNOPF, 10, 200, 17, 100, 0, 1, AuctionTexts[2]);
            DrawBitmapText(AUCTION_KNOPF, 10, 200, 35, 100, 0, 1, AuctionTexts[0]);
            DrawBitmapText(AUCTION_KNOPF, 10, 200, 46, 100, 0, 1, AuctionTexts[1]);
            TControl__Refresh(AuctionForm->knopfimage);
        }
    } else if (PointInAuctionRegion(X, Y, 3) && AuctionPressedRegion == 3)
        RaiseAuctionBid(1);
    if (PointInAuctionRegion(X, Y, 4) && AuctionPressedRegion == 4 && COMPONENT_TAG(Self->Timer1) == 0)
        CloseAuctionWindow(); /* Timer1.Tag = 0 */
    AuctionPressedRegion = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00052449 */
/* FRAME 770 */
void LoadAuctionTextResources(void)
{
    struct {
        uint8_t Path[256];
        TText DataFile;
        uint8_t Line[256], UnusedByte;
        int8_t CaptionIndex;
    } L;
    AuctionTexts = GetMem(12 * sizeof(TAuctionText));
    AssignText(L.DataFile,
               (PStrLoad(L.Path, TextDirectory), PStrCat(L.Path, CODE_LITERAL(0x243D)), L.Path)); /* auktion.txt */
    ResetText(L.DataFile);
    for (L.CaptionIndex = 0;; L.CaptionIndex++) {
        READ_LINE(L.DataFile, L.Line);
        PStrStore(L.Line, AuctionTexts[L.CaptionIndex], 30);
        if (L.CaptionIndex == 11)
            break;
    }
    CloseText(L.DataFile);
    AuctionStageSpriteAnimating = 0;
    AuctionSideSpriteAnimating = 0;
    AuctionStageSpriteFrame = 0;
    AuctionSideSpriteFrame = 0;
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000524f1 */
void FreeAuctionTextResources(void)
{
    FreeMem((TObject)AuctionTexts, 0x174);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00052506 */
void ReadAuctionState(void *StateFile)
{
    BlockRead(StateFile, &AuctionBidder, 2, 0);
    BlockRead(StateFile, &AuctionAmount0, 4, 0);
    BlockRead(StateFile, &AuctionBidderSeat, 2, 0);
    BlockRead(StateFile, &AuctionSelector, 2, 0);
    BlockRead(StateFile, &AuctionSavedOnlyByte, 1, 0);
    BlockRead(StateFile, &AuctionPressedRegion, 1, 0);
    BlockRead(StateFile, &AuctionTitleCollapsed, 1, 0);
    BlockRead(StateFile, &AuctionLastBidAmount, 4, 0);
    BlockRead(StateFile, &AuctionPhase, 2, 0);
    BlockRead(StateFile, &AuctionTicks, 4, 0);
    BlockRead(StateFile, &AuctionLimit, 4, 0);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000525f4 */
void WriteAuctionState(void *StateFile)
{
    BlockWrite(StateFile, &AuctionBidder, 2, 0);
    BlockWrite(StateFile, &AuctionAmount0, 4, 0);
    BlockWrite(StateFile, &AuctionBidderSeat, 2, 0);
    BlockWrite(StateFile, &AuctionSelector, 2, 0);
    BlockWrite(StateFile, &AuctionSavedOnlyByte, 1, 0);
    BlockWrite(StateFile, &AuctionPressedRegion, 1, 0);
    BlockWrite(StateFile, &AuctionTitleCollapsed, 1, 0);
    BlockWrite(StateFile, &AuctionLastBidAmount, 4, 0);
    BlockWrite(StateFile, &AuctionPhase, 2, 0);
    BlockWrite(StateFile, &AuctionTicks, 4, 0);
    BlockWrite(StateFile, &AuctionLimit, 4, 0);
}
#endif
