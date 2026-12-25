#include "tiles.inc"

#define PINTU_MASUK 9

.macro PISAH
	BAGI100	ecx
	imul	edx, ecx, 100
	sub	eax, edx
.endm

FUNGSI collision_ignores_walls
	PROLOG_SELESAI
	mov	eax, [A1 + player_state]
	and	eax, 1
	or	al, [A1 + player_role]
	setnz	al
	ret
AKHIR collision_ignores_walls

FUNGSI collision_tile_of
	PROLOG_SELESAI
	movq	xmm0, qword ptr [A1]
.Lbadan:
	addps	xmm0, [rip + badan]
	mulps	xmm0, [rip + per32]
	cvttps2dq xmm0, xmm0
	packssdw xmm0, xmm0
	pxor	xmm1, xmm1
	pmaxsw	xmm0, xmm1
	pminsw	xmm0, [rip + tepi]
	pmaddwd	xmm0, [rip + bobot]
	movd	eax, xmm0
	ret
AKHIR collision_tile_of

LOKAL jarak
	PROLOG_SELESAI
	mov	r8d, ecx
	PISAH
	xchg	r8d, eax
	mov	r9d, ecx
	PISAH
	sub	eax, r8d
	mov	edx, eax
	neg	edx
	cmovs	edx, eax
	sub	ecx, r9d
	mov	eax, ecx
	neg	eax
	cmovs	eax, ecx
	ret
AKHIR jarak

LOKAL boleh_masuk
	RUANG	40
	PROLOG_SELESAI
	mov	eax, edx
	PISAH
	cvtsi2ss xmm0, eax
	cvtsi2ss xmm1, ecx
	unpcklps xmm0, xmm1
	movq	qword ptr [rsp + 32], xmm0
	mov	A1, rbx
	mov	A2d, [rbp + player_user_id]
	lea	A3, [rsp + 32]
	movzx	A4d, byte ptr [rbp + player_role]
	PANGGIL	world_can_place
	movzx	eax, al
	LEPAS	40
	ret
AKHIR boleh_masuk

LOKAL buka
	PROLOG_SELESAI
	lea	r8, [rax + rax * 4]
	add	r8, r8
	add	r8, [rbx + world_blocks]
	cmp	r8, [rbx + world_blocks + VEC_akhir]
	jae	2f
	mov	edx, eax
	movsx	rax, word ptr [r8 + tile_fg]
	test	eax, eax
	jz	1f
	ITEM_SINI
	movzx	ecx, byte ptr [rax + item_type]
	cmp	ecx, PINTU_MASUK
	je	3f
	cmp	byte ptr [rax + item_collision], 1
	jne	1f
	mov	eax, ecx
	shr	eax, 5
	lea	rdx, [rip + tembus]
	mov	edx, [rdx + rax * 4]
	xor	eax, eax
	bt	edx, ecx
	setc	al
	ret
3:	cmp	byte ptr [r8 + tile_state + 2], 0
	jns	boleh_masuk
1:	mov	eax, 1
	ret
2:	xor	eax, eax
	ret
AKHIR buka

FUNGSI collision_open
	SIMPAN	rbx
	SIMPAN	rbp
	RUANG	8
	PROLOG_SELESAI
	mov	rbx, A1
	mov	rbp, A2
	mov	eax, A3d
	call	buka
	KELUAR	8, 2
AKHIR collision_open

FUNGSI collision_connected
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	56
	PROLOG_SELESAI
	AMBIL5D	r14d, 104
	AMBIL6D	r15d, 104
	mov	rbx, A1
	mov	rbp, A2
	mov	r12d, A3d
	mov	r13d, A4d
	cmp	r12d, r13d
	je	.Lya
	mov	rax, [rbx + world_blocks + VEC_akhir]
	sub	rax, [rbx + world_blocks]
	cmp	rax, TILE * tile_UKURAN
	jb	.Ltidak
	cmp	r12d, TILE
	jae	.Ltidak
	cmp	r13d, TILE
	jae	.Ltidak
	mov	eax, r12d
	mov	ecx, r13d
	call	jarak
	add	edx, eax
	cmp	edx, r14d
	jg	.Ltidak
	mov	[rsp + 32], edx
	test	r15b, r15b
	jnz	1f
	mov	A1, rbx
	mov	A2, rbp
	mov	A3d, r13d
	call	collision_open
	test	eax, eax
	jz	.Ltidak
1:	cmp	dword ptr [rsp + 32], 1
	je	.Lya

	inc	dword ptr [rip + putaran]
	jnz	1f
	lea	A1, [rip + dilihat]
	xor	A2d, A2d
	mov	A3d, TILE * 4
	PANGGIL	memset
	inc	dword ptr [rip + putaran]
1:	mov	[rsp + 36], r13d
	mov	[rsp + 40], r14d
	lea	r13, [rip + antrean]
	lea	rcx, [rip + dilihat]
	mov	eax, [rip + putaran]
	mov	[rcx + r12 * 4], eax
	mov	[r13], r12w
	lea	r12, [r13 + 2]
.Llangkah:
	dec	dword ptr [rsp + 40]
	js	.Ltidak
	mov	[rsp + 48], r12
	cmp	r13, r12
	je	.Ltidak
.Lubin:
	movzx	r15d, word ptr [r13]
	add	r13, 2
	mov	eax, r15d
	PISAH
	mov	[rsp + 32], eax
	xor	r14d, r14d
.Larah:
	lea	rcx, [rip + arah]
	movsx	eax, byte ptr [rcx + r14 * 2]
	add	eax, r15d
	cmp	eax, TILE
	jae	1f
	movzx	ecx, byte ptr [rcx + r14 * 2 + 1]
	cmp	ecx, [rsp + 32]
	je	1f
	lea	rcx, [rip + dilihat]
	mov	edx, [rip + putaran]
	cmp	[rcx + rax * 4], edx
	je	1f
	cmp	eax, [rsp + 36]
	je	.Lya
	mov	[rcx + rax * 4], edx
	mov	[r12], ax
	call	buka
	lea	r12, [r12 + rax * 2]
1:	inc	r14d
	cmp	r14d, 4
	jne	.Larah
	cmp	r13, [rsp + 48]
	jne	.Lubin
	jmp	.Llangkah
.Ltidak:
	xor	eax, eax
	jmp	1f
.Lya:	mov	eax, 1
1:	PULANG	56, 6
AKHIR collision_connected

FUNGSI collision_at_hand
	RUANG	56
	PROLOG_SELESAI
	mov	eax, [A2 + player_state]
	and	eax, 1
	or	al, [A2 + player_role]
	jnz	1f
	mov	r10, A1
	mov	r11, A2
	movq	xmm0, qword ptr [A3]
	call	b_tile_of
	js	2f
	mov	[rsp + 52], eax
	movq	xmm0, qword ptr [r11 + player_pos]
	call	.Lbadan
	mov	[rsp + 48], eax
	mov	ecx, [rsp + 52]
	call	jarak
	cmp	eax, 4
	ja	2f
	cmp	edx, 4
	ja	2f
	mov	A1, r10
	mov	A2, r11
	mov	A3d, [rsp + 48]
	mov	A4d, [rsp + 52]
	ARG5	10
	ARG6	1
	call	collision_connected
	jmp	3f
1:	mov	eax, 1
	jmp	3f
2:	xor	eax, eax
3:	LEPAS	56
	ret
AKHIR collision_at_hand

	DATA_TETAP
	.p2align 4
badan:	.float	10, 15, 0, 0
per32:	.float	0.03125, 0.03125, 0.03125, 0.03125
tepi:	.short	99, 59, 99, 59, 99, 59, 99, 59
bobot:	.short	1, 100, 1, 100, 1, 100, 1, 100

tembus:	.long	1 << 0x0c | 1 << 0x12 | 1 << 0x1f, 1 << 0x00 | 1 << 0x1c, 0, 1 << 0x1f, 1 << 0 | 1 << 7 | 1 << 8, 0, 0, 0
arah:	.byte	-1, 0, 1, 99, -100, 255, 100, 255
	.bss
	.p2align 4
dilihat: .skip	TILE * 4
antrean: .skip	TILE * 2 + 2
putaran: .skip	4
	.text
