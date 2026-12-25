#include "actions.inc"

LOKAL pakaian
	PROLOG_SELESAI
	call	warna_kulit
	mov	[8 + T(7)], eax
	mov	eax, [rbx + player_netid]
	mov	[8 + T(0)], rax
	movups	xmm0, [rbx + player_clothing]
	movups	xmm1, [rbx + player_clothing + 12]
	movups	xmm2, [rbx + player_clothing + 24]
	movss	xmm3, [rbx + player_clothing + 36]
	movups	[8 + T(1)], xmm0
	movups	[8 + T(3)], xmm1
	movups	[8 + T(5)], xmm2
	movups	[8 + T(8)], xmm3
	lea	A2, [rip + isi_pakaian]
	ret
AKHIR pakaian

LOKAL warna_kulit
	PROLOG_SELESAI
	mov	eax, [rbx + player_skin_color]
	mov	ecx, -140
	test	byte ptr [rbx + player_state], 1
	cmovnz	eax, ecx
	ret
AKHIR warna_kulit

LOKAL wujud
	PROLOG_SELESAI
	mov	rax, A1
	movups	xmm0, [rip + wujud_tetap]
	movups	xmm1, [rip + wujud_tetap + 16]
	movups	xmm2, [rip + wujud_tetap + 32]
	movups	xmm3, [rip + wujud_tetap + 44]
	movups	[rax], xmm0
	movups	[rax + 16], xmm1
	movups	[rax + 32], xmm2
	movups	[rax + 44], xmm3
	movzx	ecx, byte ptr [rbx + player_punch_effect]
	mov	[rax + move_packet_type + 1], cl
	mov	ecx, [rbx + player_netid]
	mov	[rax + move_packet_netid], ecx
	mov	ecx, [rbx + player_state]
	mov	[rax + move_packet_id], ecx
	mov	ecx, [rbx + player_hair_color]
	cvtsi2ss	xmm0, rcx
	movss	[rax + move_packet_punch], xmm0
	ret
AKHIR wujud

FUNGSI send_set_clothing
	SIMPAN	rbx
	SIMPAN	rbp
	RUANG	120
	PROLOG_SELESAI
	mov	rbp, A1
	mov	rbx, [A1 + ENetPeer_data]
	call	pakaian
	call	kirim_atau_siar
	lea	A1, [T(0)]
	call	wujud
	mov	A1, rbp
	mov	A2, rax
	call	send_move_packet
	LEPAS	120
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR send_set_clothing

LOKAL kirim_atau_siar
	PROLOG_SELESAI
	mov	A1, rbp
	cmp	qword ptr [rbx + player_dunia + STR_panjang], 0
	je	d_kirim_ke
	lea	A1, [rbx + player_dunia]
	jmp	d_siar
AKHIR kirim_atau_siar

FUNGSI send_set_clothing_2
	SIMPAN	rbx
	SIMPAN	rbp
	RUANG	120
	PROLOG_SELESAI
	mov	rbp, A1
	mov	rbx, A2
	call	pakaian
	mov	A1, rbp
	call	d_kirim_ke
	lea	A1, [T(0)]
	call	wujud
	mov	A1, rax
	mov	A2d, 1
	call	a_paket
	mov	A1, rbp
	mov	A2, rax
	LEPAS	120
	PULIH	rbp
	PULIH	rbx
	jmp	a_kirim
AKHIR send_set_clothing_2

FUNGSI send_change_skin
	SIMPAN	rbx
	SIMPAN	rbp
	RUANG	56
	PROLOG_SELESAI
	mov	rbp, A1
	mov	rbx, [A1 + ENetPeer_data]
	call	warna_kulit
	mov	[T(1)], eax
	mov	eax, [rbx + player_netid]
	mov	[T(0)], rax
	lea	A2, [rip + isi_kulit]
	call	kirim_atau_siar
	LEPAS	56
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR send_change_skin

DAFTAR isi_pakaian
	ARG_TETAP "OnSetClothing"
	ARG_VEC3 1
	ARG_VEC3 3
	ARG_VEC3 5
	ARG_U32 7
	ARG_VEC3 8
	DARI_NETID 0
RESEP_SELESAI
DAFTAR isi_kulit
	ARG_TETAP "OnChangeSkin"
	ARG_U32 1
	DARI_NETID 0
	.byte	0
	.p2align 2
wujud_tetap:
	.long	4, 0x80800014
	.long	0, 0, 0
	.float	125
	.long	0
	.float	1200, 200, 250, 1000
	.long	0, 0, 0, 0
	.text
