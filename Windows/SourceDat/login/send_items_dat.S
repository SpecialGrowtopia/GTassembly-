#include "actions.inc"

#define PAKET net_make_static_packet
MASUK action_refresh_item_data, 56
	JAGA_PEMAIN
	cmp	byte ptr [rbp + player_items_sent], 0
	jne	9f
	mov	byte ptr [rbp + player_items_sent], 1
	KIRIM	.Ltunggu
	lea	rbp, [rip + paket_items]
	cmp	qword ptr [rbp], 0
	jne	1f
	LETAK	rax, items_message
	mov	rdx, [rax + VEC_akhir]
	mov	rax, [rax]
	sub	rdx, rax
	mov	A1, rbp
	mov	[rsp + 32], rax
	mov	[rsp + 40], rdx
	lea	rdx, [rsp + 32]
	PANGGIL	PAKET
1:	mov	A1, rbp
	mov	A2, [rbx + ENetEvent_peer]
	xor	A3d, A3d
	PANGGIL	net_packet_send
	mov	A1, [rbx + ENetEvent_peer]
	PANGGIL	net_widen_window
KELUAR action_refresh_item_data, 56
	.bss
	.p2align 3
paket_items:
	.zero	8
	.text
KONSOL .Ltunggu
	TEKS "One moment, updating item data..."
RESEP_SELESAI
