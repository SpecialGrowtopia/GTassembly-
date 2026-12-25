#include "actions.inc"

#define MAX_CHAT 255
#define KETIKAN 72
MASUK action_input, 104, r12, r13
	mov	r12, A2
	JAGA_PEMAIN
	ISIAN	r12, "text"
	test	rdx, rdx
	jz	9f
	cmp	byte ptr [rax], 13
	je	9f
	call	d_rapi
	lea	rcx, [rsp + KETIKAN]
	mov	r8d, MAX_CHAT
	call	d_bersih
	AMBIL_STR rax
	call	d_rapi
	test	rdx, rdx
	jz	8f
	cmp	rax, [rsp + KETIKAN]
	jne	1f
	cmp	rdx, [rsp + KETIKAN + STR_panjang]
	je	2f
1:	lea	rcx, [T(1)]
	call	d_buat
	lea	A1, [rsp + KETIKAN]
	lea	A2, [T(1)]
	PANGGIL	_ZNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEE4swapERS4_
	lea	A1, [T(1)]
	call	t_hapus
2:	PANGGIL	ticks
	lea	r8, [rbp + player_messages]
	mov	rcx, [r8 + 24]
	mov	[r8 + rcx * 4], eax
	inc	ecx
	cmp	ecx, 5
	jbe	3f
	movups	xmm0, [r8 + 4]
	mov	edx, [r8 + 20]
	movups	[r8], xmm0
	mov	[r8 + 16], edx
	dec	ecx
3:	mov	[r8 + 24], rcx
	lea	r11, [rsp + KETIKAN]
	mov	[T(0)], r11
	cmp	ecx, 5
	jne	4f
	sub	eax, [r8]
	cmp	eax, 5
	ja	4f
	KIRIM	.Lspam
	jmp	8f
4:	mov	r12, [r11]
	cmp	byte ptr [r12], '/'
	jne	6f
	KIRIM	.Lcatat
	xor	edx, edx
5:	inc	edx
	cmp	edx, [rsp + KETIKAN + STR_panjang]
	je	5f
	cmp	byte ptr [r12 + rdx], ' '
	jne	5b
5:	mov	rax, r12
	LETAK	r9, command_table
	call	d_cari_peta
	mov	A1, rbx
	jz	5f
	mov	r10, [r9]
	mov	rax, r12
	mov	rdx, [rsp + KETIKAN + STR_panjang]
	KE_SV2	32
	call	r10
	jmp	8f
5:	PANGGIL	unknown_command
	jmp	8f
6:	cmp	dword ptr [rbp + player_netid], 0
	je	8f
	mov	A1, [rbx + ENetEvent_peer]
	mov	A2, r11
	call	duct_tape_muffle
	lea	rax, [rbp + player_display_account_name]
	mov	[T(1)], rax
	mov	eax, [rbp + player_netid]
	mov	[T(2)], eax
	lea	A1, [rbp + player_dunia]
	lea	A2, [rip + .Lgelembung]
	call	d_siar
	lea	A1, [rbp + player_dunia]
	lea	A2, [rip + .Lucapan]
	call	d_siar
8:	HAPUS	KETIKAN
KELUAR action_input, 104, r12, r13

KONSOL .Lspam
	TEKS "`6>>`4Spam detected! ``Please wait a bit before typing anything else.  Please note, any form of bot/macro/auto-paste will get all your accounts banned, so don't do it!"
RESEP_SELESAI
PESAN .Lcatat
	TEKS "action|log\nmsg|`6"
	TEKS_STR 0
	TEKS "``"
RESEP_SELESAI
DAFTAR .Lgelembung
	ARG_TETAP "OnTalkBubble"
	ARG_I32 2
	ARG_SUSUN .Lteks
	ARG_TETAP_U32 0
RESEP_SELESAI
RESEP .Lteks
	TEKS "CP:0_PL:0_OID:_player_chat="
	TEKS_STR 0
RESEP_SELESAI
DAFTAR .Lucapan
	ARG_TETAP "OnConsoleMessage"
	ARG_SUSUN .Lteks_konsol
	ARG_I32 2
RESEP_SELESAI
RESEP .Lteks_konsol
	TEKS "CP:0_PL:0_OID:_CT:[W]_ `6<"
	TEKS_STR 1
	TEKS ">`` `$`$"
	TEKS_STR 0
	TEKS "````"
RESEP_SELESAI
