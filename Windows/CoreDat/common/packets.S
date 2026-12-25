#include "packets.inc"

FUNGSI a_salin
	PROLOG_SELESAI
	cmp	rcx, 16
	jb	3f
	cmp	rcx, 512
	jae	6f
	mov	rdx, rdi
	add	rdi, rcx
	movups	xmm1, [rsi + rcx - 16]
	sub	rcx, 16
	jbe	2f
1:	movups	xmm0, [rsi]
	add	rsi, 16
	movups	[rdx], xmm0
	add	rdx, 16
	sub	rcx, 16
	ja	1b
2:	movups	[rdi - 16], xmm1
	ret
3:	cmp	ecx, 8
	jb	4f
	mov	rax, [rsi]
	mov	rdx, [rsi + rcx - 8]
	mov	[rdi], rax
	mov	[rdi + rcx - 8], rdx
	add	rdi, rcx
	ret
4:	cmp	ecx, 4
	jb	6f
	mov	eax, [rsi]
	mov	edx, [rsi + rcx - 4]
	mov	[rdi], eax
	mov	[rdi + rcx - 4], edx
	add	rdi, rcx
	ret
5:	movzx	eax, byte ptr [rsi]
	inc	rsi
	mov	[rdi], al
	inc	rdi
	dec	ecx
6:	cmp	ecx, 3
	ja	7f
	test	ecx, ecx
	jnz	5b
	ret
7:	rep	movsb
	ret
AKHIR a_salin

FUNGSI a_sama
	RUANG	40
	PROLOG_SELESAI
	mov	eax, 1
	mov	A3, [A1 + STR_panjang]
	cmp	A3, [A2 + STR_panjang]
	jne	1f
	mov	A1, [A1]
	mov	A2, [A2]
	PANGGIL	memcmp
1:	LEPAS	40
	test	eax, eax
	ret
AKHIR a_sama

FUNGSI a_cetak
	RUANG	72
	PROLOG_SELESAI
	mov	A3, A2
	mov	A2, A1
	lea	A1, [rsp + 32]
	call	t_susun_baru
	mov	A1, rax
	call	a_cetak_teks
	LEPAS	72
	ret
AKHIR a_cetak

FUNGSI a_cetak_teks
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	ecx, 1
	call	__acrt_iob_func
	mov	rdx, rax
	mov	A1, [rbx]
	PANGGIL	PRINT
	mov	A1, rbx
	LEPAS	32
	PULIH	rbx
	jmp	t_hapus
AKHIR a_cetak_teks

FUNGSI a_item
	PROLOG_SELESAI
	LETAK	rcx, item_table
	mov	rdx, [rcx + VEC_akhir]
	mov	rcx, [rcx]
	sub	rdx, rcx
	shr	rdx, 6
	cmp	rax, rdx
	jae	1f
	shl	rax, 6
	add	rax, rcx
	ret
1:	LETAK	rax, empty_item
	ret
AKHIR a_item

FUNGSI a_tile
	PROLOG_SELESAI
	movsd	xmm0, [r8]
	cvttps2dq	xmm1, xmm0
	cvtdq2ps	xmm2, xmm1
	cmpneqps	xmm2, xmm0
	movmskps	eax, xmm2
	test	eax, eax
	jnz	1f
	movq	rax, xmm1
	mov	r8, rax
	shr	r8, 32
	cmp	eax, 100
	jae	1f
	cmp	r8d, 60
	jae	1f
	imul	r8d, r8d, 100
	add	eax, r8d
	ret
1:	mov	eax, -1
	ret
AKHIR a_tile

FUNGSI a_cari
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	ebp, A2d
	mov	r12d, A3d
	mov	r13d, A4d
	mov	rax, [rbx + VEC_awal]
	cmp	rax, [rbx + VEC_akhir]
	je	8f
	cmp	ebp, WORLD_TILES
	jae	8f
	cmp	byte ptr [rbx + tile_list_stale], 0
	jne	2f
1:	mov	rax, [rbx + tile_list_at]
	movzx	eax, word ptr [rax + rbp * 2]
	test	eax, eax
	jz	9f
	dec	eax
	imul	rax, r12
	add	rax, [rbx]
	jmp	9f
2:	mov	r14, [rbx + tile_list_at]
	mov	rax, [rbx + tile_list_at + VEC_ujung]
	sub	rax, r14
	cmp	rax, WORLD_TILES * 2
	jae	3f
	mov	A1d, WORLD_TILES * 2
	PANGGIL	OPERATOR_NEW
	mov	r14, rax
	mov	[rbx + tile_list_at], rax
	add	rax, WORLD_TILES * 2
	mov	[rbx + tile_list_at + VEC_ujung], rax
3:	mov	word ptr [rbx + tile_list_stale], 0x100
	lea	rax, [r14 + WORLD_TILES * 2]
	mov	[rbx + tile_list_at + VEC_akhir], rax
	mov	A1, r14
	xor	A2d, A2d
	mov	A3d, WORLD_TILES * 2
	PANGGIL	memset
	mov	r9, [rbx]
	add	r9, r13
	xor	ecx, ecx
4:	inc	ecx
	mov	r8, r9
	call	a_tile
	add	r9, r12
	test	eax, eax
	js	5f
	cmp	word ptr [r14 + rax * 2], 0
	jne	5f
	mov	[r14 + rax * 2], cx
	jmp	6f
5:	mov	byte ptr [rbx + tile_list_unique], 0
6:	mov	rax, r9
	sub	rax, r13
	cmp	rax, [rbx + VEC_akhir]
	jne	4b
	jmp	1b
8:	xor	eax, eax
9:	LEPAS	32
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR a_cari
