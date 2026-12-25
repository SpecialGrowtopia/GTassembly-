#include "packets.inc"

FUNGSI on_connect
	SIMPAN	rbx
	RUANG	80
	PROLOG_SELESAI
	mov	rbx, [A1 + EVENT_peer]
	mov	A1, rbx
	call	net_prepare_player
	LETAK	rax, net_host
	mov	rax, [rax]
	mov	ecx, [rip + net_settings_now + net_settings_max_players]
	mov	[rsp + 32], rcx
	cmp	[rax + HOST_connectedPeers], rcx
	lea	A2, [rip + penuh]
	ja	2f
	lea	A1, [rbx + PEER_address]
	call	net_is_loopback
	test	al, al
	jnz	1f
	mov	A1, rbx
	call	net_connections_from
	mov	ecx, [rip + net_settings_now + net_settings_max_per_ip]
	cmp	rax, rcx
	lea	A2, [rip + terlalu_banyak]
	ja	2f
1:	lea	A1, [rip + halo]
	mov	A2d, 4
	mov	A3d, 1
	PANGGIL	enet_packet_create
	mov	A1, rbx
	mov	A2, rax
	call	a_kirim
	call	a_player_baru
	mov	[rbx + PEER_data], rax
	INGAT
	LEPAS	80
	PULIH	rbx
	ret
	LANJUT
2:	lea	A1, [rsp + 40]
	lea	A3, [rsp + 32]
	call	t_susun_baru
	mov	A1, rbx
	mov	A2, rax
	call	auth_refuse
	lea	A1, [rsp + 40]
	call	t_hapus
	call	a_player_baru
	mov	byte ptr [rax + player_displaced], 1
	mov	[rbx + PEER_data], rax
	mov	A1, rbx
	xor	A2d, A2d
	LEPAS	80
	PULIH	rbx
	LOMPAT	enet_peer_disconnect_later
AKHIR on_connect

FUNGSI a_player_baru
	RUANG	40
	PROLOG_SELESAI
	mov	A1d, player_UKURAN
	PANGGIL	OPERATOR_NEW
	mov	A1, rax
	xor	A2d, A2d
	mov	A3d, player_UKURAN
	PANGGIL	memset
	lea	rdx, [rip + letak_teks]
	mov	ecx, 9
1:	movzx	r8d, byte ptr [rdx + rcx - 1]
	lea	r8, [rax + r8 * 8]
	lea	r9, [r8 + STR_lokal]
	mov	[r8], r9
	dec	ecx
	jnz	1b
	mov	dword ptr [rax + player_skin_color], 2527912447
	mov	dword ptr [rax + player_hair_color], 0x00ffffff
	mov	dword ptr [rax + player_billboard + Billboard_price], 1
	mov	word ptr [rax + player_pain_hp], 10
	mov	dword ptr [rax + player_slot_size], 16
	mov	word ptr [rax + player_level], 1
	LEPAS	40
	ret
AKHIR a_player_baru

RESEP halo
	.byte	1, 0, 0, 0
letak_teks:
	.byte	player_account_name / 8, player_display_account_name / 8, player_country / 8
	.irp	k, 0, 1, 2, 3, 4, 5
	.byte	(player_recent_worlds + \k * STR_UKURAN) / 8
	.endr
penuh:
	TEKS	"`4SERVER OVERLOADED`` : Sorry, our servers are currently at max capacity with "
	ANGKA_U32	0
	TEKS	" online, please try later. We are working to improve this!"
	.byte	0
terlalu_banyak:
	TEKS	"`4Too many accounts are logged on from this IP. ``Log off one account before playing please."
RESEP_SELESAI
