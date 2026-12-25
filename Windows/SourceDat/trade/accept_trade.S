#include "actions.inc"

MASUK action_trade_accept, 40
	ISIAN	A2, "status"
	test	rdx, rdx
	setz	bpl
	jz	1f
	call	d_rapi_chat
	call	d_int
	test	ecx, ecx
	setnz	bpl
1:	movzx	A2d, bpl
	mov	A1, [rbx + ENetEvent_peer]
	PANGGIL	trade_accept
KELUAR action_trade_accept, 40
