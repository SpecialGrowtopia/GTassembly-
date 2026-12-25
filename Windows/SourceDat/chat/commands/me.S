#include "actions.inc"

#define PESANKU 56
MASUK command_me, 88
	call	d_argumen
	lea	rcx, [rsp + PESANKU]
	mov	r8d, 256
	call	d_bersih
	cmp	qword ptr [rsp + PESANKU + STR_panjang], 0
	je	1f
	mov	A1, [rbx + ENetEvent_peer]
	mov	rbp, [A1 + ENetPeer_data]
	mov	eax, [rbp + player_netid]
	test	eax, eax
	jz	2f
	mov	[T(0)], rax
	lea	rax, [rbp + player_display_account_name]
	mov	[T(1)], rax
	lea	A2, [rsp + PESANKU]
	mov	[T(2)], A2
	PANGGIL	duct_tape_muffle
	lea	A1, [rbp + player_dunia]
	lea	A2, [rip + .Lgelembung]
	call	d_siar
	lea	A1, [rbp + player_dunia]
	lea	A2, [rip + .Lkonsol]
	call	d_siar
	jmp	2f
1:	KIRIM	.Lcara
2:	HAPUS	PESANKU
KELUAR command_me, 88

KONSOL .Lcara
	TEKS "`6>> Usage: /me <message>``"
RESEP_SELESAI
DAFTAR .Lgelembung
	ARG_TETAP "OnTalkBubble"
	ARG_I32 0
	ARG_SUSUN .Lucapan
	ARG_TETAP_U32 0
RESEP_SELESAI
RESEP .Lucapan
	TEKS "player_chat= `6<"
	TEKS_STR 1
	TEKS " `#"
	TEKS_STR 2
	TEKS "```6>``"
RESEP_SELESAI
KONSOL .Lkonsol
	TEKS "CP:0_PL:0_OID:__CT:[W]_ `6<"
	TEKS_STR 1
	TEKS " `#"
	TEKS_STR 2
	TEKS "```6>``"
RESEP_SELESAI
