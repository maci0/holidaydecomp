/* AUKTION.PAS: C routines. */
#include "rtl.h"
#include "vcl.h"
#include "win16.h"
#include "data.h"
#include "render/graphics.h"
#include "game/sound.h"
#include "game/world_objects.h"
#include "ui/finance_menu.h"
#include "ui/main_window.h"
#include "game/game_data.h"
#include "ui/news_tv.h"
#include "ui/info_box.h"
#include "game/construction.h"
#include "ui/auction.h"

#define AUCTION_KNOPF (*(TObject *)&AuctionForm->knopfimage)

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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00050221 */
#define DRAW_SPRITE(Left, Top, Width, Height, SourceX, SourceY)                                                        \
    BitBlt(AuctionImageDC, Left, Top, Width, Height, AuctionAnimationBitmapDC, SourceX, SourceY, SRCCOPY)
/* ARM CALLS */
void NEAR DrawAuctionAnimationFrame(void)
{
    AuctionAnimationBitmapDC = TCanvas__GetHandle(TBitmap__GetCanvas(AuctionAnimationBitmap));
    AuctionImageDC = TCanvas__GetHandle(TImage__GetCanvas(AuctionForm->AuktionsImage));
    if (LONG_LESS(GetTickCount(), AuctionTickStamp + 800))
        DRAW_SPRITE(240, 77, 20, 18, 0, 0);
    else
        DRAW_SPRITE(240, 77, 20, 18, Random(7) * 20, 0);
    if (Random(20) == 1)
        DRAW_SPRITE(237, 53, 24, 8, (Random(4) + 1) * 24, 18);
    else
        DRAW_SPRITE(237, 53, 24, 8, 0, 18);
    if (Random(20) == 1)
        DRAW_SPRITE(234, 37, 32, 15, (Random(4) + 1) * 32, 26);
    else
        DRAW_SPRITE(234, 37, 32, 15, 0, 26);
    if (AuctionStageSpriteAnimating == 1) {
        DRAW_SPRITE(194, 124, 54, 34, AuctionStageSpritePositions[AuctionStageSpriteFrame].X,
                    AuctionStageSpritePositions[AuctionStageSpriteFrame].Y);
        AuctionStageSpriteFrame++;
        if (AuctionStageSpriteFrame == 5)
            PlaySoundEffect(20);
        if (AuctionStageSpriteFrame == 7) {
            AuctionStageSpriteFrame = 0;
            AuctionStageSpriteAnimating = 0;
        }
    } else
        DRAW_SPRITE(194, 124, 54, 34, AuctionStageSpritePositions[0].X, AuctionStageSpritePositions[0].Y);
    if (AuctionSideSpriteAnimating == 1) {
        DRAW_SPRITE(282, 149, 52, 30, AuctionSideSpritePositions[AuctionSideSpriteFrame].X,
                    AuctionSideSpritePositions[AuctionSideSpriteFrame].Y);
        AuctionSideSpriteFrame++;
        if (AuctionSideSpriteFrame == 4) {
            AuctionSideSpriteFrame = 0;
            AuctionSideSpriteAnimating = 0;
        }
    } else
        DRAW_SPRITE(282, 149, 52, 30, AuctionSideSpritePositions[0].X, AuctionSideSpritePositions[0].Y);
    TControl__Refresh(AuctionForm->AuktionsImage);
}
#endif
#pragma option -O

#ifdef SPLICE
/* ADDRESS: MAIN 0x00050476 */
void CloseAuctionWindow(void)
{
    COMPONENT_TAG(AuctionForm->Timer1) = 1;
    TTimer__SetEnabled(0, AuctionForm->Timer3);
    TForm__SetClientWidth(0, AuctionForm);
    TForm__SetClientHeight(0, AuctionForm);
    TControl__SetWidth(0, AuctionForm->AuktionsImage);
    TControl__SetHeight(0, AuctionForm->AuktionsImage);
    TControl__SetWidth(0, AuctionForm->knopfimage);
    TControl__SetHeight(0, AuctionForm->knopfimage);
    TControl__SetWidth(0, AuctionForm->leiste);
    TControl__SetHeight(0, AuctionForm->leiste);
    TControl__SetVisible(0, AuctionForm->AuktionsImage);
    TControl__SetVisible(0, AuctionForm->leiste);
    TControl__SetVisible(0, AuctionForm->knopfimage);
    TForm__SetVisible(0, AuctionForm);
    TForm__Show(MainScreenFormPtr);
    TObject__Free(AuctionBackgroundBitmap);
    TObject__Free(AuctionWorkBitmap);
    TObject__Free(AuctionAnimationBitmap);
    ResumeMainAnimationTimer();
    RestoreWindowEnabledStates();
}
#endif

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000505a3 */
#define PRICE_TEXT(V)                                                                                                  \
    (FormatScaledInteger(L.Temp, V), PStrCat(L.Temp, CODE_LITERAL(0x5A1)), PStrCat(L.Temp, CurrencyTextPtr), L.Temp)
/* FRAME 256 */
void NEAR DrawAuctionBidPanel(int Bidder)
{
    struct {
        uint8_t Temp[256];
    } L;
    if (TIMER_ENABLED(AuctionForm->Timer1) != 0)
        return;
    AuctionPanelBitmapDC = TCanvas__GetHandle(TBitmap__GetCanvas(AuctionPanelBitmap));
    AuctionTransferBlitDC = TCanvas__GetHandle(TImage__GetCanvas(AuctionForm->knopfimage));
    BitBlt(AuctionTransferBlitDC, AuctionRegions[2][0], AuctionRegions[2][1], 340, 65, AuctionPanelBitmapDC, 0, 0,
           SRCCOPY);
    DrawBitmapText(AUCTION_KNOPF, 10, 200, 35, 100, 0, 1, AuctionTexts[0]);
    DrawBitmapText(AUCTION_KNOPF, 10, 200, 46, 100, 0, 1, AuctionTexts[1]);
    if (GameFeatureFlags_L0002[1] != 0 && AuctionActive == 0) {
        DrawBitmapText(AUCTION_KNOPF, 10, 200, 6, 100, 0, 1, AuctionTexts[0]);
        DrawBitmapText(AUCTION_KNOPF, 10, 200, 17, 100, 0, 1, AuctionTexts[11]);
    } else {
        DrawBitmapText(AUCTION_KNOPF, 10, 200, 6, 100, 0, 1, PRICE_TEXT(AuctionAmount0 / 20));
        DrawBitmapText(AUCTION_KNOPF, 10, 200, 17, 100, 0, 1, AuctionTexts[2]);
        DrawBitmapText(AUCTION_KNOPF, 10, 46, 8, 128, 0, 1, AuctionTexts[3]);
        DrawBitmapText(AUCTION_KNOPF, 10, 46, 20, 128, 0, 1, PRICE_TEXT(AuctionAmount0));
        DrawBitmapText(AUCTION_KNOPF, 10, 46, 32, 128, 0, 1,
                       (PStrLoad(L.Temp, AuctionTexts[4]), PStrCat(L.Temp, CODE_LITERAL(0x5A1)), /* a space */
                        PStrCat(L.Temp, TileOwnerDisplayNames[Bidder]), L.Temp));
        _AX = AuctionPhase;
        if (_AX == 1)
            DrawBitmapText(AUCTION_KNOPF, 10, 46, 44, 128, 0, 1, AuctionTexts[5]);
        else if (_AX == 2)
            DrawBitmapText(AUCTION_KNOPF, 10, 46, 44, 128, 0, 1, AuctionTexts[6]);
        else if (_AX == 3)
            DrawBitmapText(AUCTION_KNOPF, 10, 46, 44, 128, 0, 1, AuctionTexts[7]);
    }
    TControl__Refresh(AuctionForm->knopfimage);
}
#undef PRICE_TEXT
#endif
#pragma option -O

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
    } else if (AuctionSelector == AUCTION_LIQUIDATION)
        ClearActorOwnedMapObjects((uint8_t)*(uint16_t *)&TimedEventTable[ACTOR_LIQUIDATION_EVENT].FirstNamePair);
}
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00050dde */
#define BUILDING_SALE_AUCTION 21
/* copies the picture just loaded into an image of the window, and frees it */
#define SHOW_WORK_BITMAP(Image, Left, Top, Width, Height)                                                              \
    AuctionWorkBitmapDC = TCanvas__GetHandle(TBitmap__GetCanvas(AuctionWorkBitmap));                                   \
    AuctionBackgroundCopyDC = TCanvas__GetHandle(TImage__GetCanvas(Image));                                            \
    BitBlt(AuctionBackgroundCopyDC, Left, Top, Width, Height, AuctionWorkBitmapDC, 0, 0, SRCCOPY);                     \
    TObject__Free(AuctionWorkBitmap)
#define PRICE_TEXT(Amount)                                                                                             \
    (FormatScaledInteger(Temp, Amount), PStrCat(Temp, CODE_LITERAL(0xDCF)), PStrCat(Temp, CurrencyTextPtr), Temp)
/* FRAME 256 */
void NEAR BeginAuction(int32_t Selector, int32_t Amount)
{
    uint8_t Temp[256];
    InitializeAuctionBidLimits(Amount);
    if (Selector == BUILDING_SALE_AUCTION && TimedEventTable[BUILDING_AUCTION_EVENT].FirstNamePair == PLAYER)
        ResolveAuctionWithComputerBid();
    else {
        COMPONENT_TAG(AuctionForm->Timer1) = 0;
        TControl__SetTop((int)(DisplayHeight - 235) / 2, AuctionForm);
        TControl__SetLeft((int)(DisplayWidth - 340) / 2, AuctionForm);
        TForm__SetClientWidth(340, AuctionForm);
        TForm__SetClientHeight(316, AuctionForm);
        TControl__SetTop(16, AuctionForm->AuktionsImage);
        TControl__SetLeft(0, AuctionForm->AuktionsImage);
        TControl__SetTop(251, AuctionForm->knopfimage);
        TControl__SetLeft(0, AuctionForm->knopfimage);
        TControl__SetTop(0, AuctionForm->leiste);
        TControl__SetLeft(0, AuctionForm->leiste);
        TControl__SetWidth(340, AuctionForm->AuktionsImage);
        TControl__SetHeight(235, AuctionForm->AuktionsImage);
        TControl__SetWidth(340, AuctionForm->knopfimage);
        TControl__SetHeight(65, AuctionForm->knopfimage);
        TControl__SetWidth(340, AuctionForm->leiste);
        TControl__SetHeight(16, AuctionForm->leiste);
        CREATE_BITMAP(AuctionWorkBitmap);
        LOAD_BITMAP(Temp, CODE_LITERAL(0x0D9B), AuctionWorkBitmap); /* auktbild.BMP */
        SHOW_WORK_BITMAP(AuctionForm->AuktionsImage, 0, 0, 340, 235);
        CREATE_BITMAP(AuctionWorkBitmap);
        LOAD_BITMAP(Temp, CODE_LITERAL(0x0DA8), AuctionWorkBitmap); /* auktleis.BMP */
        SHOW_WORK_BITMAP(AuctionForm->leiste, 0, 0, 340, 16);
        DrawBitmapText(*(TObject *)&AuctionForm->leiste, 10, 0, 1, AuctionRegions[5][2] - AuctionRegions[5][0], 0, 1,
                       AuctionTexts[10]);
        CREATE_BITMAP(AuctionWorkBitmap);
        LOAD_BITMAP(Temp, CODE_LITERAL(0x0DB5), AuctionWorkBitmap); /* auktfens.BMP */
        SHOW_WORK_BITMAP(AuctionForm->knopfimage, 0, 0, 340, 65);
        CREATE_BITMAP(AuctionAnimationBitmap);
        LOAD_BITMAP(Temp, CODE_LITERAL(0x0DC2), AuctionAnimationBitmap); /* auktanim.BMP */
        CREATE_BITMAP(AuctionWorkBitmap);
        LOAD_BITMAP(Temp, NewsMediaNames[(int)Selector].Image, AuctionWorkBitmap);
        SHOW_WORK_BITMAP(AuctionForm->AuktionsImage, 54, 42, 125, 125);
        DrawBitmapText(AUCTION_KNOPF, 10, 46, 8, 128, 0, 1, AuctionTexts[8]);
        DrawBitmapText(AUCTION_KNOPF, 10, 46, 22, 128, 0, 1, PRICE_TEXT(AuctionAmount0));
        if (GameFeatureFlags[3] != 0) {
            DrawBitmapText(AUCTION_KNOPF, 10, 200, 6, 100, 0, 1, AuctionTexts[0]);
            DrawBitmapText(AUCTION_KNOPF, 10, 200, 17, 100, 0, 1, AuctionTexts[11]);
            AuctionActive = 0;
        } else {
            DrawBitmapText(AUCTION_KNOPF, 10, 200, 6, 100, 0, 1, PRICE_TEXT(AuctionAmount0 / 20));
            DrawBitmapText(AUCTION_KNOPF, 10, 200, 17, 100, 0, 1, AuctionTexts[2]);
            AuctionActive = 1;
        }
        DrawBitmapText(AUCTION_KNOPF, 10, 200, 35, 100, 0, 1, AuctionTexts[0]);
        DrawBitmapText(AUCTION_KNOPF, 10, 200, 46, 100, 0, 1, AuctionTexts[1]);
        HideInfoBox(InfoBoxFormPtr);
        CloseNewsMonitor();
        TControl__SetEnabled(1, AuctionForm->AuktionsImage);
        TControl__SetEnabled(1, AuctionForm->knopfimage);
        TControl__SetEnabled(1, AuctionForm->leiste);
        TControl__SetEnabled(1, AuctionForm);
        TControl__SetVisible(1, AuctionForm->AuktionsImage);
        TControl__SetVisible(1, AuctionForm->knopfimage);
        TControl__SetVisible(1, AuctionForm->leiste);
        TForm__SetVisible(1, AuctionForm);
        TForm__Show(AuctionForm);
        TControl__Refresh(AuctionForm->AuktionsImage);
        TControl__Refresh(AuctionForm->knopfimage);
        TControl__Refresh(AuctionForm->leiste);
        CREATE_BITMAP(AuctionBackgroundBitmap);
        LOAD_BITMAP(Temp, CODE_LITERAL(0x0D9B), AuctionBackgroundBitmap); /* auktbild.BMP */
        AuctionBackgroundCopyDC = TCanvas__GetHandle(TBitmap__GetCanvas(AuctionBackgroundBitmap));
        CREATE_BITMAP(AuctionWorkBitmap);
        LOAD_BITMAP(Temp, CODE_LITERAL(0x0DD1), AuctionWorkBitmap); /* aukthand.BMP */
        AuctionWorkBitmapDC = TCanvas__GetHandle(TBitmap__GetCanvas(AuctionWorkBitmap));
        CREATE_BITMAP(AuctionPanelBitmap);
        LOAD_BITMAP(Temp, CODE_LITERAL(0x0DB5), AuctionPanelBitmap); /* auktfens.BMP */
        AuctionBidderSeat = 1;
        AuctionBidder = 0;
        AuctionPhase = 255;
        PauseMainAnimationTimer();
        SaveAndDisableOtherWindows(0);
        AuctionPressedRegion = 0;
        TTimer__SetEnabled(1, AuctionForm->Timer3);
        AuctionLimit = 0;
        AuctionTicks = 0;
        AuctionTickStamp = 0;
    }
}
#undef SHOW_WORK_BITMAP
#undef PRICE_TEXT
#endif
#pragma option -O

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000515ef */
#define SEAT_LEFT (AuctionBidderSeat * 40 - 20)
#define OPEN_BIDDER_CANVASES()                                                                                         \
    AuctionWorkBitmapDC = TCanvas__GetHandle(TBitmap__GetCanvas(AuctionWorkBitmap));                                   \
    AuctionBackgroundCopyDC = TCanvas__GetHandle(TBitmap__GetCanvas(AuctionBackgroundBitmap));                         \
    AuctionImageDC = TCanvas__GetHandle(TImage__GetCanvas(AuctionForm->AuktionsImage))
/* the bidder's sign at L.SpriteY for 25 ms */
#define DRAW_BIDDER_SIGN()                                                                                             \
    OPEN_BIDDER_CANVASES();                                                                                            \
    BitBlt(AuctionImageDC, SEAT_LEFT, 167, 24, 68, AuctionBackgroundCopyDC, SEAT_LEFT, 167, SRCCOPY);                  \
    BitBlt(AuctionImageDC, SEAT_LEFT, L.SpriteY, 24, 68, AuctionWorkBitmapDC, 0, 0, SRCAND);                           \
    BitBlt(AuctionImageDC, SEAT_LEFT, L.SpriteY, 24, 68, AuctionWorkBitmapDC, AuctionBidderSeat * 24, 0, SRCINVERT);   \
    TControl__Refresh(AuctionForm->AuktionsImage);                                                                     \
    do {                                                                                                               \
    } while (LONG_AT_MOST(GetTickCount(), L.Stamp + 25) == 0);                                                         \
    L.Stamp = GetTickCount()
/* FRAME 6 */
void NEAR RaiseAuctionBid(int Bidder)
{
    struct {
        int SpriteY;
        int32_t Stamp;
    } L;
    TTimer__SetEnabled(0, AuctionForm->Timer3);
    AuctionBidderSeat = OwnerPaletteIndices[Bidder];
    AuctionPhase = 0;
    AuctionAmount0 = AuctionAmount0 / 20 + AuctionAmount0;
    AuctionLastBidAmount = AuctionAmount0;
    AuctionBidder = Bidder;
    DrawAuctionBidPanel(Bidder);
    OPEN_BIDDER_CANVASES();
    L.Stamp = GetTickCount();
    L.SpriteY = 235;
    for (;;) {
        if (L.SpriteY <= 167)
            break;
        DRAW_BIDDER_SIGN();
        L.SpriteY = L.SpriteY - 4;
    }
    L.SpriteY = 167;
    for (;;) {
        if (L.SpriteY >= 238)
            break;
        DRAW_BIDDER_SIGN();
        L.SpriteY = L.SpriteY + 4;
    }
    DrawAuctionBidPanel(Bidder);
    TTimer__SetEnabled(1, AuctionForm->Timer3);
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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00051973 */
/* FRAME 264 */
void TAuktionsform__Timer3Timer(TObject Sender, void *Self)
{
    struct {
        uint8_t Temp[256];
        int32_t UnusedFrameLong, Bidder;
    } L;
    if (AuctionActive != 0) {
        AuctionTicks++;
        if (AuctionPhase != 255 && LONG_LESS(AuctionTicks, AuctionLimit + 10)) {
            if (Random(20) == 1) {
                AuctionPhase++;
                AuctionTickStamp = GetTickCount();
                _AX = AuctionPhase;
                if (_AX == 1)
                    PlaySoundEffect(26);
                else if (_AX == 2)
                    PlaySoundEffect(27);
                else if (_AX == 3)
                    PlaySoundEffect(28);
                AuctionStageSpriteAnimating = 1;
                DrawAuctionBidPanel(AuctionBidder);
                AuctionLimit = 0;
                AuctionTicks = 0;
                if (AuctionPhase == 3) {
                    AuctionPanelBitmapDC = TCanvas__GetHandle(TBitmap__GetCanvas(AuctionPanelBitmap));
                    AuctionTransferBlitDC = TCanvas__GetHandle(TImage__GetCanvas(AuctionForm->knopfimage));
                    BitBlt(AuctionTransferBlitDC, AuctionRegions[2][0], AuctionRegions[2][1], 340, 65,
                           AuctionPanelBitmapDC, 0, 0, SRCCOPY);
                    DrawBitmapText(*(TObject *)&AuctionForm->knopfimage, 10, 46, 10, 128, 1, 1,
                                   (PStrLoad(L.Temp, TileOwnerDisplayNames[AuctionBidder]),
                                    PStrCat(L.Temp, CODE_LITERAL(0x1971)), /* a space */
                                    PStrCat(L.Temp, AuctionTexts[9]), L.Temp));
                    TTimer__SetEnabled(1, AuctionForm->Timer1);
                }
            }
            if (Random(15) == 1 && AuctionStageSpriteAnimating == 0)
                AuctionSideSpriteAnimating = 1;
        }
        if (TIMER_ENABLED(AuctionForm->Timer1) == 0) {
            L.Bidder = (uint16_t)(Random(7) + 2);
            if ((int32_t)AuctionBidder != L.Bidder && AuctionPressedRegion == 0 && Random(30) == 1 &&
                AuctionAmounts[(int)L.Bidder] > AuctionAmount0)
                RaiseAuctionBid((int)L.Bidder);
        }
        if (((TFormFields *)AuctionForm->AuktionsImage)->Visible == 1)
            DrawAuctionAnimationFrame();
    }
}
#endif
#pragma option -O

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

#define AMOUNT_TEXT(V)                                                                                                 \
    (FormatScaledInteger(L.Temp, V), PStrCat(L.Temp, CODE_LITERAL(0x2206)), PStrCat(L.Temp, CurrencyTextPtr),          \
     L.Temp) /* V + ' ' + currency; offset copied from the original */

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x00051e23 */
#define DRAW_PRESSED_BUTTON(Region)                                                                                    \
    AuctionPressedRegion = Region;                                                                                     \
    AuctionButtonStripWorkBitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);                                         \
    PStrLoad(L.Temp, BitmapDirectory);                                                                                 \
    PStrCat(L.Temp, CODE_LITERAL(0x1E14)); /* auktknop.BMP */                                                          \
    TGraphic__LoadFromFile(L.Temp, AuctionButtonStripWorkBitmap);                                                      \
    AuctionBlitSourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(AuctionButtonStripWorkBitmap));                        \
    AuctionTransferBlitDC = TCanvas__GetHandle(TImage__GetCanvas(AuctionForm->knopfimage));                            \
    BitBlt(AuctionTransferBlitDC, AuctionRegions[Region][0], AuctionRegions[Region][1], 102, 26, AuctionBlitSourceDC,  \
           0, 0, SRCCOPY);                                                                                             \
    TObject__Free(AuctionButtonStripWorkBitmap)
#define BID_STEP_TEXT(V)                                                                                               \
    (FormatScaledInteger(L.Temp, V), PStrCat(L.Temp, CODE_LITERAL(0x1E21)), PStrCat(L.Temp, CurrencyTextPtr), L.Temp)
/* FRAME 256 */
void TAuktionsform__knopfimageDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TAuktionsform *Self)
{
    struct {
        uint8_t Temp[256];
    } L;
    if (TIMER_ENABLED(AuctionForm->Timer1) != 0)
        return;
    if (GameFeatureFlags_L0002[1] != 0 && AuctionActive == 0) {
        if (PointInAuctionRegion(X, Y, 3)) {
            DRAW_PRESSED_BUTTON(3);
            DrawBitmapText(AUCTION_KNOPF, 10, 201, 6, 100, 0, 1, AuctionTexts[0]);
            DrawBitmapText(AUCTION_KNOPF, 10, 201, 18, 100, 0, 1, AuctionTexts[11]);
            TControl__Refresh(AuctionForm->knopfimage);
        }
    } else if (PointInAuctionRegion(X, Y, 3)) {
        if (AuctionAmount0 / 20 + AuctionAmount0 <= AuctionAmounts[1]) {
            DRAW_PRESSED_BUTTON(3);
            DrawBitmapText(AUCTION_KNOPF, 10, 201, 6, 100, 0, 1, BID_STEP_TEXT(AuctionAmount0 / 20));
            DrawBitmapText(AUCTION_KNOPF, 10, 201, 18, 100, 0, 1, AuctionTexts[2]);
            TControl__Refresh(AuctionForm->knopfimage);
        } else
            ShowStatusMessage(14); /* StatusPlayerCannotAfford */
    }
    if (PointInAuctionRegion(X, Y, 4)) {
        DRAW_PRESSED_BUTTON(4);
        DrawBitmapText(AUCTION_KNOPF, 10, 201, 35, 100, 0, 1, AuctionTexts[0]);
        DrawBitmapText(AUCTION_KNOPF, 10, 201, 46, 100, 0, 1, AuctionTexts[1]);
        TControl__Refresh(AuctionForm->knopfimage);
        ResolveAuctionWithComputerBid();
    }
}
#endif
#pragma option -O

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

#pragma option -O- /* -O cross-jumps the arm tails */
#ifdef SPLICE
/* ADDRESS: MAIN 0x000526e4 */
#define START_TEXT(V)                                                                                                  \
    (FormatScaledInteger(L.Temp, V), PStrCat(L.Temp, CODE_LITERAL(0x26E2)), PStrCat(L.Temp, CurrencyTextPtr), L.Temp)
/* FRAME 256 */
void TAuktionsform__FormKeyDown(TObject Sender, uint16_t *Key, uint8_t Shift, TAuktionsform *Self)
{
    struct {
        uint8_t Temp[256];
    } L;
    if (Shift == 0 || Shift == SHIFT_KEY) {
        _AX = *Key;
        if (_AX == VK_ESCAPE || _AX == VK_SPACE) {
            CloseAuctionWindow();
            ResolveAuctionWithComputerBid();
        }
#ifndef ENGLISH
        else if (_AX == VK_RETURN) {
            if (GameFeatureFlags_L0002[1] != 0 && AuctionActive == 0) {
                AuctionActive = 1;
                AuctionPanelBitmapDC = TCanvas__GetHandle(TBitmap__GetCanvas(AuctionPanelBitmap));
                AuctionTransferBlitDC = TCanvas__GetHandle(TImage__GetCanvas(AuctionForm->knopfimage));
                BitBlt(AuctionTransferBlitDC, AuctionRegions[2][0], AuctionRegions[2][1], 340, 65, AuctionPanelBitmapDC,
                       0, 0, SRCCOPY);
                DrawBitmapText(AUCTION_KNOPF, 10, 46, 8, 128, 0, 1, AuctionTexts[8]);
                DrawBitmapText(AUCTION_KNOPF, 10, 46, 22, 128, 0, 1, START_TEXT(AuctionAmount0));
                DrawBitmapText(AUCTION_KNOPF, 10, 200, 6, 100, 0, 1, START_TEXT(AuctionAmount0 / 20));
                DrawBitmapText(AUCTION_KNOPF, 10, 200, 17, 100, 0, 1, AuctionTexts[2]);
                DrawBitmapText(AUCTION_KNOPF, 10, 200, 35, 100, 0, 1, AuctionTexts[0]);
                DrawBitmapText(AUCTION_KNOPF, 10, 200, 46, 100, 0, 1, AuctionTexts[1]);
                TControl__Refresh(AuctionForm->knopfimage);
            } else
                RaiseAuctionBid(1);
        }
#endif
    } else if (Shift == ALT_KEY && *Key == VK_F4) {
        CloseAuctionWindow();
        ResolveAuctionWithComputerBid();
    }
}
#endif
#pragma option -O
