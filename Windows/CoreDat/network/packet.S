#include "packets.inc"

	.section .bss, "bw"
	.globl	net_host
	.p2align 3
net_host:	.zero	8
	.text

FUNGSI close_all_players
	SIMPAN	rbx
	SIMPAN	rbp
	RUANG	40
	PROLOG_SELESAI
	mov	rax, [rip + net_host]
	mov	rbx, [rax + HOST_peers]
	mov	rbp, [rax + HOST_peerCount]
	jmp	2f
1:	cmp	dword ptr [rbx + PEER_state], PEER_TERSAMBUNG
	jne	3f
	mov	A1, rbx
	xor	A2d, A2d
	PANGGIL	enet_peer_disconnect
3:	add	rbx, PEER_UKURAN
2:	sub	rbp, 1
	jae	1b
	mov	A1, [rip + net_host]
	LEPAS	40
	PULIH	rbp
	PULIH	rbx
	LOMPAT	enet_host_flush
AKHIR close_all_players

.macro SALIN_GAMEPACKET ubah_punch
	movups	xmm0, [A2]
	movups	xmm1, [A2 + 16]
	movups	xmm2, [A2 + 32]
	movq	xmm3, qword ptr [A2 + move_packet_punch]
	\ubah_punch	xmm3, xmm3
	mov	r8d, [A2 + move_packet_size]
	movups	[A1], xmm0
	movups	[A1 + 16], xmm1
	movups	[A1 + 32], xmm2
	movlps	[A1 + move_packet_punch], xmm3
	mov	[A1 + move_packet_size], r8d
.endm

FUNGSI make_move_packet
	PROLOG_SELESAI
	SALIN_GAMEPACKET cvtdq2ps
	mov	dword ptr [A1], 4
	mov	rax, A1
	ret
AKHIR make_move_packet

FUNGSI write_state
	PROLOG_SELESAI
	SALIN_GAMEPACKET cvttps2dq
	ret
AKHIR write_state

FUNGSI a_tulis_pesan
	SIMPAN_SIDI
	PROLOG_SELESAI
	mov	r8, A2
	mov	rdi, A1
	mov	eax, [r8 + text_packet_packet_create]
	stosd
	mov	rsi, [r8 + text_packet_message]
	mov	rcx, [r8 + text_packet_message + STR_panjang]
	call	a_salin
	mov	al, [r8 + text_packet_terminator]
	mov	[rdi], al
	PULIH_SIDI
	ret
AKHIR a_tulis_pesan

FUNGSI a_kepala
	PROLOG_SELESAI
	xorps	xmm0, xmm0
	movups	[A1], xmm0
	movups	[A1 + 16], xmm0
	movups	[A1 + 32], xmm0
	movups	[A1 + 44], xmm0
	mov	dword ptr [A1], 4
	mov	[A1 + move_packet_type], A2d
	mov	[A1 + move_packet_netid], A3d
	mov	dword ptr [A1 + move_packet_state], 8
	ret
AKHIR a_kepala

FUNGSI send_inventory_state
	SIMPAN	rbx
	SIMPAN_SIDI
	RUANG	64
	PROLOG_SELESAI
	mov	rbx, [A1 + EVENT_peer]
	lea	A1, [rsp + 32]
	mov	A2, [rbx + PEER_data]
	PANGGIL	player_serialize_inventory
	xor	A1d, A1d
	mov	A2, [rsp + 32 + VEC_akhir]
	sub	A2, [rsp + 32]
	add	A2, move_packet_UKURAN + 1
	mov	A3d, 1
	PANGGIL	enet_packet_create
	mov	[rsp + 56], rax
	test	rax, rax
	jz	1f
	mov	A1, [rax + PAKET_data]
	mov	A2d, 9
	mov	rax, [rbx + PEER_data]
	mov	A3d, [rax + player_netid]
	mov	rdi, A1
	call	a_kepala
	add	rdi, move_packet_UKURAN
	mov	al, 1
	stosb
	mov	rsi, [rsp + 32]
	mov	rcx, [rsp + 32 + VEC_akhir]
	sub	rcx, rsi
	call	a_salin
1:	mov	A1, [rsp + 32]
	PANGGIL	OPERATOR_DELETE
	mov	A1, rbx
	mov	A2, [rsp + 56]
	LEPAS	64
	PULIH_SIDI
	PULIH	rbx
	jmp	a_kirim
AKHIR send_inventory_state
