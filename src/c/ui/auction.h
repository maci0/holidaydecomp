/* auction.h: routines of AUKTION.PAS the C calls. */
#ifndef AUCTION_H
#define AUCTION_H

#include "types.h"
#include "vcl.h"

/* AUKTION.TAuktionsform. */
typedef struct TAuktionsform {
    TFormFields Form;
    TFormFields *AuktionsImage;     /* TImage */
    void *Timer1, *Timer2, *Timer3; /* TTimer */
    void *leiste, *knopfimage;      /* TImage */
} TAuktionsform;

extern void CloseAuctionWindow(void);
extern void NEAR SettleWinningAuctionBid(void);
extern void NEAR ResolveAuctionWithComputerBid(void);
extern void NEAR BeginAuction(int32_t Selector, int32_t Amount);
extern void NEAR RaiseAuctionBid(int Step);
extern void NEAR DrawAuctionBidPanel(int Bidder);
extern void NEAR DrawAuctionAnimationFrame(void);
extern void LoadAuctionTextResources(void);
extern void FreeAuctionTextResources(void);
extern void ReadAuctionState(void *StateFile);
extern void WriteAuctionState(void *StateFile);
extern void ScheduleAuction(int32_t Selector, int32_t Amount);

#endif
