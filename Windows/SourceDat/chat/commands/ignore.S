#include "actions.inc"

#define NAMA 56
MASUK command_ignore, 88, r12, r13
	xor	ebp, ebp
	jmp	.Lmulai
AKHIR command_ignore
MASUK command_unignore, 88, r12, r13
	mov	ebp, 1
.Lmulai:
	mov	r12, [rbx + ENetEvent_peer]
	mov	r12, [r12 + ENetPeer_data]
	test	r12, r12
	jz	9f
	cmp	byte ptr [r12 + player_logged_in], 0
	je	9f
	call	d_argumen
	call	d_kata
	mov	[rsp + NAMA], rcx
	mov	[rsp + NAMA + 8], r8
	lea	A2, [rip + .Lcara_ignore]
	lea	rax, [rip + .Lcara_unignore]
	test	ebp, ebp
	cmovnz	A2, rax
	test	r8, r8
	jz	.Lkirim_saja
	JATAH	J_SOCIAL
	jz	9f
	mov	rax, [rsp + NAMA]
	mov	rdx, [rsp + NAMA + 8]
	lea	rcx, [rsp + NAMA]
	call	d_target
	mov	r13d, eax
	test	eax, eax
	jz	8f
	lea	rax, [rsp + NAMA]
	mov	[T(0)], rax
	mov	A1d, [r12 + player_user_id]
	mov	A2d, r13d
	test	ebp, ebp
	jz	1f
	PANGGIL	social_remove_ignore
	test	al, al
	lea	A2, [rip + .Lbukan]
	lea	rcx, [rip + .Llepas]
	jmp	4f
1:	lea	rax, [rip + .Lsendiri]
	cmp	A1d, A2d
	je	3f
	PANGGIL	social_is_ignoring
	test	al, al
	lea	rax, [rip + .Lsudah]
	jnz	3f
	mov	A1d, [r12 + player_user_id]
	mov	A2d, r13d
	PANGGIL	social_set_ignore
	test	al, al
	lea	A2, [rip + .Lgagal]
	lea	rcx, [rip + .Ldiabaikan]
	jmp	4f
3:	mov	A2, rax
	jmp	5f
4:	cmovnz	A2, rcx
5:	call	d_kirim
8:	HAPUS	NAMA
	jmp	9f
.Lkirim_saja:
	call	d_kirim
KELUAR command_unignore, 88, r12, r13

KONSOL .Lcara_ignore
	TEKS "`6>> Usage: /ignore <name>``"
RESEP_SELESAI
KONSOL .Lcara_unignore
	TEKS "`6>> Usage: /unignore <name>``"
RESEP_SELESAI
KONSOL .Lsendiri
	TEKS "`6>> You cannot ignore yourself.``"
RESEP_SELESAI
.macro KABAR nama, isi
KONSOL \nama
	TEKS "\isi"
	TEKS_STR 0
	TEKS "``.``"
RESEP_SELESAI
.endm
	KABAR	.Lsudah, "`6>> You are already ignoring `$"
	KABAR	.Ldiabaikan, "`6>> You are now ignoring `$"
	KABAR	.Lgagal, "`6>> Unable to ignore `$"
	KABAR	.Llepas, "`6>> You are no longer ignoring `$"
	KABAR	.Lbukan, "`6>> You are not ignoring `$"
