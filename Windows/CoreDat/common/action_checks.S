#include "actions.inc"

FUNGSI check_player
	PROLOG_SELESAI
	xor	eax, eax
	mov	r10, [A1 + ENetEvent_peer]
	test	r10, r10
	jz	1f
	mov	r10, [r10 + ENetPeer_data]
	test	r10, r10
	jz	1f
	cmp	word ptr [r10 + player_logged_in], 1
	cmove	rax, r10
1:	ret
AKHIR check_player

FUNGSI check_owned
	PROLOG_SELESAI
	mov	r10, [A1 + player_slots]
	mov	r11, [A1 + player_slots + VEC_akhir]
1:	xor	ecx, ecx
	xor	eax, eax
	cmp	r10, r11
	je	2f
	mov	eax, [r10]
	add	r10, 4
	movsx	ecx, ax
	cmp	ecx, A2d
	jne	1b
	xor	ecx, ecx
	sar	eax, 16
	cmovs	eax, ecx
2:	ret
AKHIR check_owned

FUNGSI check_free_slots
	PROLOG_SELESAI
	mov	r10, [A1 + player_slots]
	mov	r11, [A1 + player_slots + VEC_akhir]
	mov	eax, [A1 + player_slot_size]
	xor	ecx, ecx
1:	cmp	r10, r11
	je	2f
	add	r10, 4
	cmp	cx, [r10 - 2]
	setl	cl
	sub	eax, ecx
	xor	ecx, ecx
	jmp	1b
2:	test	eax, eax
	cmovs	eax, ecx
	ret
AKHIR check_free_slots

#define TILE_FROM check_tile_from
MASUK TILE_FROM, 40, r12, r13
	mov	rbp, A2
	mov	r12, A3
	mov	r13, A4
	mov	byte ptr [rbx + check_dialog_tile_UKURAN], 0
	ISIAN	rbp, "tilex"
	xor	r8d, r8d
	mov	r9d, 99
	call	d_angka
	jne	8f
	mov	[T(0)], ecx
	ISIAN	rbp, "tiley"
	xor	r8d, r8d
	mov	r9d, 59
	call	d_angka
	jne	8f
	mov	[T(0) + 4], ecx
	imul	eax, ecx, 100 * tile_UKURAN
	imul	ecx, dword ptr [T(0)], tile_UKURAN
	add	rax, rcx
	add	rax, [r13 + world_blocks]
	cmp	rax, [r13 + world_blocks + VEC_akhir]
	jae	8f
	movq	xmm1, [T(0)]
	cvtdq2ps xmm1, xmm1
	cmp	byte ptr [r12 + player_role], MODERATOR
	jae	1f
	movq	xmm0, [r12 + player_pos]
	mulps	xmm0, [rip + .Lper_32]
	subps	xmm0, xmm1
	andps	xmm0, [rip + .Ltanpa_tanda]
	cmpleps	xmm0, [rip + .Ljangkauan]
	movmskps ecx, xmm0
	not	ecx
	test	cl, 3
	jnz	8f
1:	movlps	[rbx + check_dialog_tile_pos], xmm1
	mov	[rbx + check_dialog_tile_tile], rax
	movsx	rax, word ptr [rax + tile_fg]
	call	a_item
	mov	[rbx + check_dialog_tile_item], rax
	mov	byte ptr [rbx + check_dialog_tile_UKURAN], 1
8:	mov	rax, rbx
KELUAR TILE_FROM, 40, r12, r13

	.section TETAP
	.p2align 4
.Lper_32:
	.float	0.03125, 0.03125, 0, 0
.Ltanpa_tanda:
	.long	0x7fffffff, 0x7fffffff, 0, 0
.Ljangkauan:
	.float	17, 17, 0, 0
	.text
