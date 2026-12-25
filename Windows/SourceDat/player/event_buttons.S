#include "actions.inc"

FUNGSI send_event_button_data_set
	PROLOG_SELESAI
	mov	A1, [A1 + ENetEvent_peer]
	lea	A3, [rip + mati]
	lea	rax, [rip + hidup]
	test	A2b, A2b
	cmovnz	A3, rax
	lea	A2, [rip + isi]
	jmp	d_kirim_dengan
AKHIR send_event_button_data_set

DAFTAR isi
	ARG_SV 0
	ARG_I32 2
	ARG_SV 3
RESEP_SELESAI
A_DATA
hidup:	.quad	13, nama + 6, 1, 2f - 1f, 1f
mati:	.quad	19, nama, 0, 3f - 2f, 2f
nama:	.ascii	"ActiveAuctionButton"
1:	.ascii	"{\"active\":true,\"buttonAction\":\"show_auction_ui\",\"buttonState\":0,\"buttonTemplate\":\"BaseEventButton\",\"counter\":0,\"counterMax\":0,\"itemIdIcon\":0,\"name\":\"AuctionButton\",\"notification\":0,\"order\":30,\"rcssClass\":\"auction\",\"text\":\"Find Auction\",\"visibilityFlag\":10}"
2:	.ascii	"{\"active\":false,\"buttonAction\":\"\",\"buttonState\":0,\"buttonTemplate\":\"ActiveAuctionEventButton\",\"counter\":0,\"counterMax\":20,\"itemIdIcon\":0,\"name\":\"ActiveAuctionButton\",\"notification\":0,\"order\":30,\"rcssClass\":\"activeauction\",\"text\":\"\",\"visibilityFlag\":0}"
3:	.text
