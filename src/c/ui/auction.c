/* AUKTION.PAS: C routines. */
#include "rtl.h"
#include "vcl.h"
#include "win16.h"
#include "data.h"
#include "render/graphics.h"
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
/* ADDRESS: MAIN 0x000524f1 */
void FreeAuctionTextResources(void)
{
    FreeMem((TObject)AuctionTexts, 0x174);
}
#endif
