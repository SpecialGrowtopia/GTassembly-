#include "actions.inc"

FUNGSI action_trade_remove_item
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	A1, A2
	mov	A2d, 3
	call	d_bidang
	mov	r8d, 1
	mov	r9d, 0x7fff
	call	d_angka_chat
	jne	1f
	mov	A2d, ecx
	mov	A1, [rbx + ENetEvent_peer]
	PANGGIL	trade_remove_offer
1:	LEPAS	32
	PULIH	rbx
	ret
AKHIR action_trade_remove_item
