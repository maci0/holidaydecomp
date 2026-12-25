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
#include "render/hd_view.h"

#define AUCTION_KNOPF (AuctionForm->knopfimage)

#ifdef SPLICE
/* ADDRESS: MAIN 0x000501d4 */
uint8_t NEAR PointInAuctionRegion(int X, int Y, int8_t RegionIndex)
{
    return PointWithinBounds(X, Y, AuctionRegionBounds[RegionIndex][0], AuctionRegionBounds[RegionIndex][1],
                             AuctionRegionBounds[RegionIndex][2], AuctionRegionBounds[RegionIndex][3]);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00050221 */
#define DRAW_SPRITE(Left, Top, Width, Height, SourceX, SourceY)                                                        \
    BitBlt(AuctionImageDC, Left, Top, Width, Height, AuctionAnimationBitmapDC, SourceX, SourceY, SRCCOPY)
void NEAR DrawAuctionAnimationFrame(void)
{
    AuctionAnimationBitmapDC = TCanvas__GetHandle(TBitmap__GetCanvas(AuctionAnimationBitmap));
    AuctionImageDC = TCanvas__GetHandle(TImage__GetCanvas(AuctionForm->AuktionsImage));
    if (AuctionTickStamp + 800 < GetTickCount())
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

#ifdef SPLICE
/* ADDRESS: MAIN 0x000505a3 */
#define PRICE_TEXT(V)                                                                                                  \
    (FormatScaledInteger(Temp, V), PStrCat(Temp, CODE_LITERAL(0x5A1)), PStrCat(Temp, CurrencyTextPtr), Temp)
void NEAR DrawAuctionBidPanel(int Bidder)
{
    uint8_t Temp[256];
    if (TIMER_ENABLED(AuctionForm->Timer1) != 0)
        return;
    AuctionPanelBitmapDC = TCanvas__GetHandle(TBitmap__GetCanvas(AuctionPanelBitmap));
    AuctionTransferBlitDC = TCanvas__GetHandle(IMAGE_CANVAS(AuctionForm->knopfimage));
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
                       (PStrLoad(Temp, AuctionTexts[4]), PStrCat(Temp, CODE_LITERAL(0x5A1)), /* a space */
                        PStrCat(Temp, TileOwnerDisplayNames[Bidder]), Temp));
        switch (AuctionPhase) {
            case 1:
                DrawBitmapText(AUCTION_KNOPF, 10, 46, 44, 128, 0, 1, AuctionTexts[5]);
                break;
            case 2:
                DrawBitmapText(AUCTION_KNOPF, 10, 46, 44, 128, 0, 1, AuctionTexts[6]);
                break;
            case 3:
                DrawBitmapText(AUCTION_KNOPF, 10, 46, 44, 128, 0, 1, AuctionTexts[7]);
                break;
        }
    }
    TControl__Refresh(AuctionForm->knopfimage);
}
#undef PRICE_TEXT
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x000508ac */
/* FRAME 2 */
void ScheduleAuction(int32_t Selector, int32_t Amount)
{
    AuctionAmount0 = Amount;
    AuctionLastBidAmount = AuctionAmount0;
    AuctionSelector = Selector;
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
    DispatchBuildingChoiceForActor(BuildingKind, AuctionBidder)
void NEAR SettleWinningAuctionBid(void)
{
    int32_t ViewportPosition;
    AdjustActorBalance(-AuctionAmount0, AuctionBidder);
    if (AuctionBidder == 1) {
        AddFinanceAccountValue(0x67, -AuctionAmount0, FinanceMenuFormPtr);
        RefreshFinanceTotalsIfVisible(FinanceMenuFormPtr);
    }
    ViewportPosition = PackedViewportOrigin;
    switch (AuctionSelector) {
        case 7:
            AWARD_AUCTION(NEWS_SURF_CHAMPIONSHIP_SPONSORED, 113);
            break;
        case 85:
            AWARD_AUCTION(NEWS_MISS_HOLIDAY_SPONSORED, 121);
            break;
        case 10:
            AWARD_AUCTION(NEWS_STONEHENGE_HANDED_OVER, 30);
            break;
        case 1:
            AWARD_AUCTION(NEWS_EASTER_STATUES_AUCTIONED, 29);
            break;
        case 6:
            QueueNewsMessage(NEWS_EARTHQUAKE_OVER, AuctionBidder, 0, AuctionAmount0, 0, ViewportPosition, 0);
            break;
        case 8:
            AWARD_AUCTION(NEWS_ISLAND_OPEN_SIGNED, 111);
            break;
        case 13:
            AWARD_AUCTION(NEWS_EIFFEL_TOWER_DISMANTLING, 60);
            break;
        case 16:
            AWARD_AUCTION(NEWS_STATUE_OF_LIBERTY_SOLD, 35);
            break;
        case 21:
            QueueNewsMessage(NEWS_RESORT_CHANGED_OWNER, LOW_WORD(TimedEventTable[BUILDING_AUCTION_EVENT].FirstNamePair),
                             AuctionBidder, AuctionAmount0, 0, TimedEventTable[BUILDING_AUCTION_EVENT].PackedPosition,
                             1);
            SetBuildingFootprintOwner(TimedEventTable[BUILDING_AUCTION_EVENT].PackedPosition, AuctionBidder);
            AdjustActorBalance(AuctionAmount0, LOW_WORD(TimedEventTable[BUILDING_AUCTION_EVENT].FirstNamePair));
            break;
        case 22:
            QueueNewsMessage(NEWS_RESORT_BOUGHT_OUT, LOW_WORD(TimedEventTable[ACTOR_LIQUIDATION_EVENT].FirstNamePair),
                             AuctionBidder, AuctionAmount0, 0, ViewportPosition, 0);
            ReplaceActorOwnershipGridValue(LOW_WORD(TimedEventTable[ACTOR_LIQUIDATION_EVENT].FirstNamePair),
                                           AuctionBidder);
            break;
        case 60:
            AWARD_AUCTION(NEWS_BIG_BEN_SOLD, 110);
            break;
        case 51:
            AWARD_AUCTION(NEWS_SPHINX_SOLD, 108);
            break;
        case 19:
            AWARD_AUCTION(NEWS_LEANING_TOWER_SOLD, 37);
            break;
        case 57:
            AWARD_AUCTION(NEWS_BRANDENBURG_GATE_SOLD, 126);
            break;
        case 54:
            AWARD_AUCTION(NEWS_PYRAMID_SOLD, 125);
            break;
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00050c82 */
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
        for (Attempt = 0; Attempt <= 100; Attempt++) {
            Offer = AuctionAmounts[0] + AuctionAmounts[0] / 20 * Random(20);
            Bidder = Random(7) + 2;
            if (AuctionAmounts[Bidder] > Offer) {
                Attempt = 100; /* leaves the loop */
                AuctionBidder = Bidder;
                AuctionAmounts[0] = Offer;
                SettleWinningAuctionBid();
            }
        }
    } else if (AuctionSelector == AUCTION_LIQUIDATION)
        ClearActorOwnedMapObjects(*(uint16_t *)&TimedEventTable[ACTOR_LIQUIDATION_EVENT].FirstNamePair);
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00050dde */
#define BUILDING_SALE_AUCTION 21
/* copies the picture just loaded into an image of the window, and frees it */
#define SHOW_WORK_BITMAP(Canvas, Left, Top, Width, Height)                                                             \
    AuctionWorkBitmapDC = TCanvas__GetHandle(TBitmap__GetCanvas(AuctionWorkBitmap));                                   \
    AuctionBackgroundCopyDC = TCanvas__GetHandle(Canvas);                                                              \
    BitBlt(AuctionBackgroundCopyDC, Left, Top, Width, Height, AuctionWorkBitmapDC, 0, 0, SRCCOPY);                     \
    TObject__Free(AuctionWorkBitmap)
#define PRICE_TEXT(Amount)                                                                                             \
    (FormatScaledInteger(Shared.Temp, Amount), PStrCat(Shared.Temp, CODE_LITERAL(0xDCF)),                              \
     PStrCat(Shared.Temp, CurrencyTextPtr), Shared.Temp)
void NEAR BeginAuction(int32_t Selector, int32_t Amount)
{
    union { /* the original reuses the string's frame bytes */
        uint8_t Temp[256];
        struct {
            uint8_t Fill[252];
            TAuktionsform *With; /* with AuctionForm */
        } Tail;
    } Shared;
    InitializeAuctionBidLimits(Amount);
    if (Selector == BUILDING_SALE_AUCTION && TimedEventTable[BUILDING_AUCTION_EVENT].FirstNamePair == PLAYER)
        ResolveAuctionWithComputerBid();
    else {
        COMPONENT_TAG(AuctionForm->Timer1) = 0;
        TControl__SetTop((DisplayHeight - 235) / 2, AuctionForm);
        TControl__SetLeft((DisplayWidth - 340) / 2, AuctionForm);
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
#ifdef HD
        Shared.Tail.With = AuctionForm;
        ScaleChild(Shared.Tail.With->AuktionsImage);
        FIT_CHILD(Shared.Tail.With->knopfimage)
        FIT_CHILD(Shared.Tail.With->leiste)
        TControl__SetBounds((int)(TScreen__GetWidth(Screen) - 340 * UIScale) / 2,
                            (int)(TScreen__GetHeight(Screen) - 316 * UIScale) / 2, 340 * UIScale, 316 * UIScale,
                            Shared.Tail.With);
#endif
        CREATE_BITMAP(AuctionWorkBitmap);
        LOAD_BITMAP(Shared.Temp, CODE_LITERAL(0x0D9B), AuctionWorkBitmap); /* auktbild.BMP */
        SHOW_WORK_BITMAP(TImage__GetCanvas(AuctionForm->AuktionsImage), 0, 0, 340, 235);
        CREATE_BITMAP(AuctionWorkBitmap);
        LOAD_BITMAP(Shared.Temp, CODE_LITERAL(0x0DA8), AuctionWorkBitmap); /* auktleis.BMP */
        SHOW_WORK_BITMAP(IMAGE_CANVAS(AuctionForm->leiste), 0, 0, 340, 16);
        DrawBitmapText(AuctionForm->leiste, 10, 0, 1, AuctionRegions[5][2] - AuctionRegions[5][0], 0, 1,
                       AuctionTexts[10]);
        CREATE_BITMAP(AuctionWorkBitmap);
        LOAD_BITMAP(Shared.Temp, CODE_LITERAL(0x0DB5), AuctionWorkBitmap); /* auktfens.BMP */
        SHOW_WORK_BITMAP(IMAGE_CANVAS(AuctionForm->knopfimage), 0, 0, 340, 65);
        CREATE_BITMAP(AuctionAnimationBitmap);
        LOAD_BITMAP(Shared.Temp, CODE_LITERAL(0x0DC2), AuctionAnimationBitmap); /* auktanim.BMP */
        CREATE_BITMAP(AuctionWorkBitmap);
        LOAD_BITMAP(Shared.Temp, NewsMediaNames[Selector].Image, AuctionWorkBitmap);
        SHOW_WORK_BITMAP(TImage__GetCanvas(AuctionForm->AuktionsImage), 54, 42, 125, 125);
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
        LOAD_BITMAP(Shared.Temp, CODE_LITERAL(0x0D9B), AuctionBackgroundBitmap); /* auktbild.BMP */
        AuctionBackgroundCopyDC = TCanvas__GetHandle(TBitmap__GetCanvas(AuctionBackgroundBitmap));
        CREATE_BITMAP(AuctionWorkBitmap);
        LOAD_BITMAP(Shared.Temp, CODE_LITERAL(0x0DD1), AuctionWorkBitmap); /* aukthand.BMP */
        AuctionWorkBitmapDC = TCanvas__GetHandle(TBitmap__GetCanvas(AuctionWorkBitmap));
        CREATE_BITMAP(AuctionPanelBitmap);
        LOAD_BITMAP(Shared.Temp, CODE_LITERAL(0x0DB5), AuctionPanelBitmap); /* auktfens.BMP */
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

#ifdef SPLICE
/* ADDRESS: MAIN 0x000515ef */
#define SEAT_LEFT (AuctionBidderSeat * 40 - 20)
#define OPEN_BIDDER_CANVASES()                                                                                         \
    AuctionWorkBitmapDC = TCanvas__GetHandle(TBitmap__GetCanvas(AuctionWorkBitmap));                                   \
    AuctionBackgroundCopyDC = TCanvas__GetHandle(TBitmap__GetCanvas(AuctionBackgroundBitmap));                         \
    AuctionImageDC = TCanvas__GetHandle(TImage__GetCanvas(AuctionForm->AuktionsImage))
/* the bidder's sign at SpriteY for 25 ms */
#define DRAW_BIDDER_SIGN()                                                                                             \
    OPEN_BIDDER_CANVASES();                                                                                            \
    BitBlt(AuctionImageDC, SEAT_LEFT, 167, 24, 68, AuctionBackgroundCopyDC, SEAT_LEFT, 167, SRCCOPY);                  \
    BitBlt(AuctionImageDC, SEAT_LEFT, SpriteY, 24, 68, AuctionWorkBitmapDC, 0, 0, SRCAND);                             \
    BitBlt(AuctionImageDC, SEAT_LEFT, SpriteY, 24, 68, AuctionWorkBitmapDC, AuctionBidderSeat * 24, 0, SRCINVERT);     \
    TControl__Refresh(AuctionForm->AuktionsImage);                                                                     \
    do {                                                                                                               \
    } while ((Stamp + 25 <= GetTickCount()) == 0);                                                                     \
    Stamp = GetTickCount()
void NEAR RaiseAuctionBid(int Bidder)
{
    int32_t Stamp;
    int SpriteY;
    TTimer__SetEnabled(0, AuctionForm->Timer3);
    AuctionBidderSeat = OwnerPaletteIndices[Bidder];
    AuctionPhase = 0;
    AuctionAmount0 = AuctionAmount0 / 20 + AuctionAmount0;
    AuctionLastBidAmount = AuctionAmount0;
    AuctionBidder = Bidder;
    DrawAuctionBidPanel(Bidder);
    OPEN_BIDDER_CANVASES();
    Stamp = GetTickCount();
    SpriteY = 235;
    while (SpriteY > 167) {
        DRAW_BIDDER_SIGN();
        SpriteY = SpriteY - 4;
    }
    SpriteY = 167;
    while (SpriteY < 238) {
        DRAW_BIDDER_SIGN();
        SpriteY = SpriteY + 4;
    }
    DrawAuctionBidPanel(Bidder);
    TTimer__SetEnabled(1, AuctionForm->Timer3);
}
#endif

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
        BeginAuction(AuctionSelector, AuctionAmount0);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00051973 */
void TAuktionsform__Timer3Timer(TObject Sender, void *Self)
{
    int32_t Bidder, UnusedFrameLong;
    uint8_t Temp[256];
    (void)UnusedFrameLong;
    if (AuctionActive != 0) {
        AuctionTicks++;
        if (AuctionPhase != 255 && AuctionLimit + 10 < AuctionTicks) {
            if (Random(20) == 1) {
                AuctionPhase++;
                AuctionTickStamp = GetTickCount();
                switch (AuctionPhase) {
                    case 1:
                        PlaySoundEffect(26);
                        break;
                    case 2:
                        PlaySoundEffect(27);
                        break;
                    case 3:
                        PlaySoundEffect(28);
                        break;
                }
                AuctionStageSpriteAnimating = 1;
                DrawAuctionBidPanel(AuctionBidder);
                AuctionLimit = 0;
                AuctionTicks = 0;
                if (AuctionPhase == 3) {
                    AuctionPanelBitmapDC = TCanvas__GetHandle(TBitmap__GetCanvas(AuctionPanelBitmap));
                    AuctionTransferBlitDC = TCanvas__GetHandle(IMAGE_CANVAS(AuctionForm->knopfimage));
                    BitBlt(AuctionTransferBlitDC, AuctionRegions[2][0], AuctionRegions[2][1], 340, 65,
                           AuctionPanelBitmapDC, 0, 0, SRCCOPY);
                    DrawBitmapText(AuctionForm->knopfimage, 10, 46, 10, 128, 1, 1,
                                   (PStrLoad(Temp, TileOwnerDisplayNames[AuctionBidder]),
                                    PStrCat(Temp, CODE_LITERAL(0x1971)), /* a space */
                                    PStrCat(Temp, AuctionTexts[9]), Temp));
                    TTimer__SetEnabled(1, AuctionForm->Timer1);
                }
            }
            if (Random(15) == 1 && AuctionStageSpriteAnimating == 0)
                AuctionSideSpriteAnimating = 1;
        }
        if (TIMER_ENABLED(AuctionForm->Timer1) == 0) {
            Bidder = Random(7) + 2;
            if (AuctionBidder != Bidder && AuctionPressedRegion == 0 && Random(30) == 1 &&
                AuctionAmounts[Bidder] > AuctionAmount0)
                RaiseAuctionBid(Bidder);
        }
        if (AuctionForm->AuktionsImage->Visible == 1)
            DrawAuctionAnimationFrame();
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
        AuctionTransferBlitDC = TCanvas__GetHandle(IMAGE_CANVAS(AuctionForm->leiste));
        BitBlt(AuctionTransferBlitDC, 0, 0, 16, 16, AuctionBlitSourceDC, 0, 0, SRCCOPY);
        TControl__Refresh(AuctionForm->leiste);
        ResolveAuctionWithComputerBid();
    }
    if (PointInAuctionRegion(X, Y, 5)) {
        AuctionPressedRegion = 5;
        GetCursorPos(&WindowDragOffset);
        WindowDragOffset.X = WindowDragOffset.X - AuctionForm->Form.Left; /* - Left */
        WindowDragOffset.Y = WindowDragOffset.Y - AuctionForm->Form.Top;  /* - Top */
        TForm__SetClientHeight(COLLAPSED_HEIGHT, AuctionForm);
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
        TControl__SetLeft(
            MinInt32(DisplayWidth - AuctionForm->Form.Width, MaxInt32(0, WindowDragCursor.X - WindowDragOffset.X)),
            AuctionForm);
        TControl__SetTop(
            MinInt32(DisplayHeight - AuctionForm->Form.Height, MaxInt32(0, WindowDragCursor.Y - WindowDragOffset.Y)),
            AuctionForm);
    }
}
#endif

#ifdef SPLICE
/* ADDRESS: MAIN 0x00051ce0 */
void TAuktionsform__leisteMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TAuktionsform *Self)
{
    uint8_t Temp[256];
    if (AuctionPressedRegion == 5 && AuctionTitleCollapsed == 0)
        TForm__SetClientHeight(UI_PIXELS(316), AuctionForm);
    if (PointInAuctionRegion(X, Y, 6) && AuctionPressedRegion == 6 && COMPONENT_TAG(Self->Timer1) == 0)
        CloseAuctionWindow(); /* Timer1.Tag = 0 */
    AuctionTitleStripWorkBitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);
    PStrLoad(Temp, BitmapDirectory);
    PStrCat(Temp, CODE_LITERAL(0x1CD3)); /* auktleis.BMP; offset copied from the original */
    TGraphic__LoadFromFile(Temp, AuctionTitleStripWorkBitmap);
    AuctionTransferBlitDC = TCanvas__GetHandle(TBitmap__GetCanvas(AuctionTitleStripWorkBitmap));
    AuctionBackgroundCopyDC = TCanvas__GetHandle(IMAGE_CANVAS(AuctionForm->leiste));
    BitBlt(AuctionBackgroundCopyDC, 0, 0, 340, 16, AuctionTransferBlitDC, 0, 0, SRCCOPY);
    TObject__Free(AuctionTitleStripWorkBitmap);
    DrawBitmapText(AuctionForm->leiste, 10, 0, 0, AuctionRegions[5][2] - AuctionRegions[5][0], 0, 1, AuctionTexts[10]);
    TControl__Refresh(AuctionForm->leiste);
    AuctionPressedRegion = 0;
}
#endif

#define AMOUNT_TEXT(V)                                                                                                 \
    (FormatScaledInteger(Temp, V), PStrCat(Temp, CODE_LITERAL(0x2206)), PStrCat(Temp, CurrencyTextPtr),                \
     Temp) /* V + ' ' + currency; offset copied from the original */

#ifdef SPLICE
/* ADDRESS: MAIN 0x00051e23 */
#define DRAW_PRESSED_BUTTON(Region)                                                                                    \
    AuctionPressedRegion = Region;                                                                                     \
    AuctionButtonStripWorkBitmap = TBitmap__Create(NEW_INSTANCE, TBitmap_VMT);                                         \
    PStrLoad(Temp, BitmapDirectory);                                                                                   \
    PStrCat(Temp, CODE_LITERAL(0x1E14)); /* auktknop.BMP */                                                            \
    TGraphic__LoadFromFile(Temp, AuctionButtonStripWorkBitmap);                                                        \
    AuctionBlitSourceDC = TCanvas__GetHandle(TBitmap__GetCanvas(AuctionButtonStripWorkBitmap));                        \
    AuctionTransferBlitDC = TCanvas__GetHandle(IMAGE_CANVAS(AuctionForm->knopfimage));                                 \
    BitBlt(AuctionTransferBlitDC, AuctionRegions[Region][0], AuctionRegions[Region][1], 102, 26, AuctionBlitSourceDC,  \
           0, 0, SRCCOPY);                                                                                             \
    TObject__Free(AuctionButtonStripWorkBitmap)
#define BID_STEP_TEXT(V)                                                                                               \
    (FormatScaledInteger(Temp, V), PStrCat(Temp, CODE_LITERAL(0x1E21)), PStrCat(Temp, CurrencyTextPtr), Temp)
void TAuktionsform__knopfimageDown(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TAuktionsform *Self)
{
    uint8_t Temp[256];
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
            ShowStatusMessage(STATUS_PLAYER_CANNOT_AFFORD);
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

#ifdef SPLICE
/* ADDRESS: MAIN 0x00052208 */
void TAuktionsform__knopfimageMouseUp(TObject Sender, uint8_t Button, uint8_t Shift, int X, int Y, TAuktionsform *Self)
{
    uint8_t Temp[256];
    if (GameFeatureFlags_L0002[1] != 0 && AuctionActive == 0) {
        if (PointInAuctionRegion(X, Y, 3) && AuctionPressedRegion == 3) {
            AuctionActive = 1;
            AuctionPanelBitmapDC = TCanvas__GetHandle(TBitmap__GetCanvas(AuctionPanelBitmap));
            AuctionTransferBlitDC = TCanvas__GetHandle(IMAGE_CANVAS(AuctionForm->knopfimage));
            BitBlt(AuctionTransferBlitDC, AuctionRegions[2][0], AuctionRegions[2][1], 340, 65, AuctionPanelBitmapDC, 0,
                   0, SRCCOPY);
            DrawBitmapText(AUCTION_KNOPF, 10, 46, 8, 128, 0, 1, AuctionTexts[8]);
            DrawBitmapText(AUCTION_KNOPF, 10, 46, 22, 128, 0, 1, AMOUNT_TEXT(AuctionAmount0));
            DrawBitmapText(AUCTION_KNOPF, 10, 200, 6, 100, 0, 1, AMOUNT_TEXT(AuctionAmount0 / 20));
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
void LoadAuctionTextResources(void)
{
    int8_t CaptionIndex;
    uint8_t Line[256];
    TText DataFile;
    uint8_t Path[256];
    AuctionTexts = GetMem(12 * sizeof(TAuctionText));
    AssignText(DataFile, (PStrLoad(Path, TextDirectory), PStrCat(Path, CODE_LITERAL(0x243D)), Path)); /* auktion.txt */
    ResetText(DataFile);
    for (CaptionIndex = 0; CaptionIndex <= 11; CaptionIndex++) {
        READ_LINE(DataFile, Line);
        PStrStore(Line, AuctionTexts[CaptionIndex], 30);
    }
    CloseText(DataFile);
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
    FreeMem(AuctionTexts, 0x174);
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

#ifdef SPLICE
/* ADDRESS: MAIN 0x000526e4 */
#define START_TEXT(V)                                                                                                  \
    (FormatScaledInteger(Temp, V), PStrCat(Temp, CODE_LITERAL(0x26E2)), PStrCat(Temp, CurrencyTextPtr), Temp)
/* IF CHAIN */
void TAuktionsform__FormKeyDown(TObject Sender, uint16_t *Key, uint8_t Shift, TAuktionsform *Self)
{
#ifndef ENGLISH
    uint8_t Temp[256];
#endif
    if (Shift == 0 || Shift == SHIFT_KEY) {
        switch (*Key) {
            case VK_ESCAPE:
            case VK_SPACE:
                CloseAuctionWindow();
                ResolveAuctionWithComputerBid();
                break;
#ifndef ENGLISH
            case VK_RETURN:
                if (GameFeatureFlags_L0002[1] != 0 && AuctionActive == 0) {
                    AuctionActive = 1;
                    AuctionPanelBitmapDC = TCanvas__GetHandle(TBitmap__GetCanvas(AuctionPanelBitmap));
                    AuctionTransferBlitDC = TCanvas__GetHandle(TImage__GetCanvas(AuctionForm->knopfimage));
                    BitBlt(AuctionTransferBlitDC, AuctionRegions[2][0], AuctionRegions[2][1], 340, 65,
                           AuctionPanelBitmapDC, 0, 0, SRCCOPY);
                    DrawBitmapText(AUCTION_KNOPF, 10, 46, 8, 128, 0, 1, AuctionTexts[8]);
                    DrawBitmapText(AUCTION_KNOPF, 10, 46, 22, 128, 0, 1, START_TEXT(AuctionAmount0));
                    DrawBitmapText(AUCTION_KNOPF, 10, 200, 6, 100, 0, 1, START_TEXT(AuctionAmount0 / 20));
                    DrawBitmapText(AUCTION_KNOPF, 10, 200, 17, 100, 0, 1, AuctionTexts[2]);
                    DrawBitmapText(AUCTION_KNOPF, 10, 200, 35, 100, 0, 1, AuctionTexts[0]);
                    DrawBitmapText(AUCTION_KNOPF, 10, 200, 46, 100, 0, 1, AuctionTexts[1]);
                    TControl__Refresh(AuctionForm->knopfimage);
                } else
                    RaiseAuctionBid(1);
                break;
#endif
        }
    } else if (Shift == ALT_KEY && *Key == VK_F4) {
        CloseAuctionWindow();
        ResolveAuctionWithComputerBid();
    }
}
#endif
