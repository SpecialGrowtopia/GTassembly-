#include "actions.inc"

FUNGSI send_name_changed
	RUANG	56
	PROLOG_SELESAI
	mov	A1, [A1 + ENetEvent_peer]
	mov	rax, [A1 + ENetPeer_data]
	mov	r8d, [rax + player_netid]
	add	rax, player_display_account_name
	mov	[T(0)], r8
	mov	[T(1)], rax
	lea	A2, [rip + isi]
	call	d_kirim_ke
	LEPAS	56
	ret
AKHIR send_name_changed

DAFTAR isi
	ARG_TETAP "OnNameChanged"
	ARG_STR 1
	DARI_NETID 0
RESEP_SELESAI
