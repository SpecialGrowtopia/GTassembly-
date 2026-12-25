#include "actions.inc"

FUNGSI unknown_command
	PROLOG_SELESAI
	lea	A2, [rip + tak_dikenal]
	jmp	d_balas
AKHIR unknown_command

FUNGSI world_owned_by
	SIMPAN	rbx
	RUANG	80
	PROLOG_SELESAI
	mov	rbx, A1
	mov	A1, A3
	PANGGIL	world_tile_owner_id
	mov	A2d, eax
	lea	A1, [T(2)]
	PANGGIL	username_of
	mov	[T(1)], rax
	mov	rax, [rbx + ENetEvent_peer]
	mov	rax, [rax + ENetPeer_data]
	mov	eax, [rax + player_netid]
	mov	[T(0)], eax
	KIRIM	milik
	lea	A1, [T(2)]
	call	t_hapus
	LEPAS	80
	PULIH	rbx
	ret
AKHIR world_owned_by

DAFTAR milik
	ARG_TETAP "OnTalkBubble"
	ARG_I32 0
	ARG_SUSUN pemilik
	ARG_TETAP_U32 0
	ARG_TETAP_U32 1
RESEP_SELESAI
RESEP pemilik
	TEKS "`wThat area is owned by "
	TEKS_STR 1
RESEP_SELESAI

PESAN tak_dikenal
	TEKS "action|log\nmsg|`4Unknown command.`` Enter `$/?`` for a list of valid commands."
RESEP_SELESAI
