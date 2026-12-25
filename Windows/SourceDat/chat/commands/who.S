#include "actions.inc"

#define NAMA 48
#define PERTAMA 80
MASUK command_who, 104
	mov	rax, [rbx + ENetEvent_peer]
	mov	rbp, [rax + ENetPeer_data]
	cmp	dword ptr [rbp + player_netid], 0
	jne	1f
	KIRIM	.Ldi_menu
	jmp	9f
1:	mov	[rsp + NAMA - 8], rax
	lea	rax, [rsp + NAMA + STR_lokal]
	mov	[rsp + NAMA], rax
	xor	eax, eax
	mov	[rsp + NAMA + STR_panjang], rax
	mov	[rsp + NAMA + STR_lokal], al
	mov	[rsp + PERTAMA], rax
	add	rbp, player_dunia
	mov	A1, rbp
	lea	A2, [rip + who_satu]
	lea	A3, [rsp + NAMA - 8]
	call	d_tiap
	mov	[T(0)], rbp
	lea	rax, [rsp + NAMA]
	mov	[T(1)], rax
	KIRIM	.Lsiapa
	HAPUS	NAMA
KELUAR command_who, 104

LOKAL who_satu
	SIMPAN	rbx
	SIMPAN	rbp
	RUANG	72
	PROLOG_SELESAI
	mov	rbx, A2
	mov	rbp, [A1 + ENetPeer_data]
	mov	eax, [rbp + player_netid]
	mov	[T(0)], rax
	lea	rax, [rbp + player_display_account_name]
	mov	[T(1)], rax
	mov	A1, [rbx]
	mov	rax, [A1 + ENetPeer_data]
	mov	eax, [rax + player_user_id]
	cmp	[rbp + player_user_id], eax
	je	1f
	lea	A2, [rip + .Lgelembung]
	call	d_kirim_ke
1:	xor	eax, eax
	cmp	[rbx + PERTAMA - NAMA + 8], eax
	setne	al
	add	eax, eax
	mov	[T(2)], rax
	lea	rax, [rip + .Lpemisah]
	mov	[T(3)], rax
	inc	dword ptr [rbx + PERTAMA - NAMA + 8]
	lea	A1, [rbx + 8]
	lea	A2, [rip + .Lnama]
	lea	A3, [T(0)]
	call	t_susun
	LEPAS	72
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR who_satu

KONSOL .Ldi_menu
	TEKS "`6>> You're not in a world right now.``"
RESEP_SELESAI
DAFTAR .Lgelembung
	ARG_TETAP "OnTalkBubble"
	ARG_I32 0
	ARG_STR 1
	ARG_TETAP_U32 1
RESEP_SELESAI
RESEP .Lnama
	TEKS_DARI 2
	TEKS_STR 1
RESEP_SELESAI
PESAN .Lsiapa
	TEKS "action|log\nmsg|`wWho's in `$"
	TEKS_STR 0
	TEKS "``:`` "
	TEKS_STR 1
	TEKS "``"
RESEP_SELESAI
	.section TETAP
.Lpemisah:
	.ascii	", "
	.text
