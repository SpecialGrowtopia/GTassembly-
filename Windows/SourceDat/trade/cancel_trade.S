#include "actions.inc"

FUNGSI action_trade_cancel
	PROLOG_SELESAI
	mov	A1, [A1 + ENetEvent_peer]
	KOSONG	A2
	LOMPAT	CANCEL_TRADE
AKHIR action_trade_cancel
