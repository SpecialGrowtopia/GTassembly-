#include "actions.inc"

MASUK trade_item, 32, r12
	mov	r12, A2
	ISIAN	r12, "itemID"
	mov	r8d, 1
	mov	r9d, 0x7fff
	call	d_angka_chat
	jne	9f
	mov	ebp, ecx
	ISIAN	r12, "count"
	mov	r8d, 1
	mov	r9d, 200
	call	d_angka_chat
	jne	9f
	mov	A3d, ecx
	mov	A2d, ebp
	mov	A1, [rbx + ENetEvent_peer]
	PANGGIL	trade_add_offer
KELUAR trade_item, 32, r12

MASUK trade_confirm_2, 40
	ISIAN	A2, "buttonClicked"
	KUNCI	r11, "cancel"
	call	d_sama
	mov	A1, [rbx + ENetEvent_peer]
	je	1f
	PANGGIL	trade_confirm
	jmp	9f
1:	KOSONG	A2
	PANGGIL	CANCEL_TRADE
KELUAR trade_confirm_2, 40
