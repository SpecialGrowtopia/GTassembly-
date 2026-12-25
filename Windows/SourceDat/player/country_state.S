#include "actions.inc"

FUNGSI send_country_state
	RUANG	72
	PROLOG_SELESAI
	mov	A1, [A1 + ENetEvent_peer]
	mov	r10, [A1 + ENetPeer_data]
	mov	r8d, [r10 + player_netid]
	mov	[T(0)], r8
	xor	eax, eax
	cmp	dword ptr [r10 + player_level], 125
	sete	al
	lea	eax, [rax + rax * 8]
	mov	[T(2)], rax
	lea	rax, [rip + tertinggi]
	mov	[T(3)], rax
	add	r10, player_country
	mov	[T(1)], r10
	lea	A2, [rip + isi]
	call	d_kirim_ke
	LEPAS	72
	ret
AKHIR send_country_state

DAFTAR isi
	ARG_TETAP "OnCountryState"
	ARG_SUSUN negara
	DARI_NETID 0
RESEP_SELESAI
RESEP negara
	TEKS_STR 1
	TEKS_DARI 2
	.byte	0
tertinggi:
	.ascii	"|maxLevel"
	.text
