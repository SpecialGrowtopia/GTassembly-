#include "tiles.inc"

#define KE_KIRI 0x10
#define KENA_LAVA 0x40

FUNGSI b_movement
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	RUANG	48
	PROLOG_SELESAI
	mov	rbx, [A1 + ENetEvent_peer]
	test	rbx, rbx
	jz	9f
	mov	rbp, [rbx + ENetPeer_data]
	test	rbp, rbp
	jz	9f
	cmp	dword ptr [rbp + player_netid], 0
	je	9f
	movups	xmm0, [A2 + move_packet_pos]
	movaps	xmm1, [rip + terkecil]
	cmpleps	xmm1, xmm0
	cmpleps	xmm0, [rip + terbesar]
	andps	xmm0, xmm1
	movmskps eax, xmm0
	cmp	eax, 15
	jne	9f
	mov	r12, A2
	mov	[rsp + 32], A1
	mov	A1, rbx
	lea	A2, [r12 + move_packet_pos]
	PANGGIL	net_accept_movement
	test	al, al
	jz	9f
	mov	rax, [r12 + move_packet_pos]
	mov	[rbp + player_pos], rax
	mov	eax, [r12 + move_packet_state]
	test	al, KE_KIRI
	setnz	[rbp + player_facing_left]
	mov	A1, rbx
	PANGGIL	duct_tape_active
	movsx	eax, word ptr [rbp + player_pain_hp]
	test	byte ptr [r12 + move_packet_state], KENA_LAVA
	jz	1f
	sub	eax, 2
	mov	[rbp + player_pain_hp], ax
1:	test	eax, eax
	jg	2f
	mov	A1, [rsp + 32]
	LETAK	A2, b_kosong
	PANGGIL	action_respawn
	mov	word ptr [rbp + player_pain_hp], 10
2:	mov	eax, [rbp + player_netid]
	mov	[r12 + move_packet_netid], eax
	mov	A1, rbx
	mov	A2, r12
	PANGGIL	net_relay_movement
9:	PULANG	48, 3
AKHIR b_movement

	DATA_TETAP
	.p2align 4
terkecil: .float 0, 0
	.long	0xff7fffff, 0xff7fffff
terbesar: .long	0x4547ffff, 0x44efffff, 0x7f7fffff, 0x7f7fffff
	.text
