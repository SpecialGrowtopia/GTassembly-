#include "tiles.inc"

FUNGSI b_set_icon_state
	SIMPAN	rbx
	SIMPAN	rbp
	RUANG	120
	PROLOG_SELESAI
	mov	rbp, [A1 + ENetEvent_peer]
	mov	rbx, [rbp + ENetPeer_data]
	mov	ecx, [rbx + player_netid]
	test	ecx, ecx
	jz	9f
	movss	xmm1, dword ptr [A2 + move_packet_punch]
	cvttss2si eax, xmm1
	cmp	eax, 2
	ja	9f
	cvtsi2ss xmm2, eax
	ucomiss	xmm1, xmm2
	jne	9f
	cmp	[rbx + player_icon], al
	je	9f
	mov	[rbx + player_icon], al
	PAKET_BARU rsp + 48
	mov	dword ptr [rsp + 48 + move_packet_type], 0x12
	mov	[rsp + 48 + move_packet_netid], ecx
	movss	dword ptr [rsp + 48 + move_packet_punch], xmm2
	lea	A1, [rsp + 32]
	lea	A2, [rsp + 48]
	mov	A3d, 1
	PANGGIL	net_make_packet
	lea	A1, [rbx + RECENT_TERAKHIR]
	lea	A2, [rsp + 32]
	mov	A3, rbp
	xor	A4d, A4d
	PANGGIL	net_broadcast_world
	lea	A1, [rsp + 32]
	PANGGIL	net_packet_destroy
9:	PULANG	120, 2
AKHIR b_set_icon_state
