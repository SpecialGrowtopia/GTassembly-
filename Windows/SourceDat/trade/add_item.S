#include "actions.inc"

MASUK action_trade_add_item, 64, r12
	mov	r12, A2
	mov	rbp, [rbx + ENetEvent_peer]
	mov	rbp, [rbp + ENetPeer_data]
	mov	A1d, [rbp + player_user_id]
	PANGGIL	trade_is_trading
	test	al, al
	jz	9f
	mov	A1, r12
	mov	A2d, 3
	call	d_bidang
	mov	r8d, 1
	mov	r9d, 0x7fff
	call	d_angka_chat
	mov	r12d, ecx
	mov	A1d, ecx
	PANGGIL	trade_is_tradeable
	test	al, al
	jz	9f
	mov	eax, r12d
	call	a_item
	mov	[T(0)], rax
	movzx	eax, word ptr [rax + item_id]
	mov	[T(1)], eax
	mov	r10, [rbp + player_slots]
1:	cmp	r10, [rbp + player_slots + VEC_akhir]
	je	9f
	add	r10, 4
	movsx	ecx, word ptr [r10 - 4]
	cmp	ecx, eax
	jne	1b
	movsx	ecx, word ptr [r10 - 2]
	test	ecx, ecx
	jle	1b
	mov	[T(2)], ecx
	KIRIM	.Ltanya
KELUAR action_trade_add_item, 64, r12
DIALOG .Ltanya
	TEKS D_WARNA, "add_label_with_icon|big|`2Trade`` `w"
	TEKS_BERSIH_SV 0
	TEKS "``|left|"
	ANGKA_I32 1
	TEKS "|\nadd_textbox|`2Trade how many?``|left|\nadd_text_input|count||"
	ANGKA_I32 2
	TEKS "|5|\nembed_data|itemID|"
	ANGKA_I32 1
	TEKS "\nend_dialog|trade_item|Cancel|OK|\n"
RESEP_SELESAI
