#include "tiles.inc"

FUNGSI b_geser
	PROLOG_SELESAI
	movzx	ecx, r9b
1:	mov	eax, [r11 + rcx - 4]
	mov	[r10 + rcx - 4], eax
	sub	ecx, 4
	jnz	1b
	mov	ecx, r9d
	shr	ecx, 16
	jz	3f
	shl	ecx, 5
2:	lea	rax, [r11 + rcx - STR_UKURAN + STR_lokal]
	cmp	[r10 + rcx - STR_UKURAN], rax
	lea	rax, [r10 + rcx - STR_UKURAN + STR_lokal]
	jne	4f
	mov	[r10 + rcx - STR_UKURAN], rax
4:	sub	ecx, STR_UKURAN
	jnz	2b
3:	ret
AKHIR b_geser

LOKAL hancur
	SIMPAN	rbx
	SIMPAN	rbp
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	ebp, A2d
	shr	ebp, 16
	jz	2f
1:	mov	A1, rbx
	add	rbx, STR_UKURAN
	call	t_hapus
	dec	ebp
	jnz	1b
2:	KELUAR	40, 2
AKHIR hancur

LOKAL tile_entri
	PROLOG_SELESAI
	mov	ecx, r9d
	shr	ecx, 8
	movzx	ecx, cl
	movq	xmm0, qword ptr [rax + rcx]
	jmp	b_tile_of
AKHIR tile_entri

FUNGSI b_data
	SIMPAN	rbx
	RUANG	48
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r8d, A3d
	mov	rax, [rbx + daftar_values]
	cmp	rax, [rbx + daftar_values + VEC_akhir]
	je	2f
	cmp	A2d, TILE
	jae	2f
	cmp	byte ptr [rbx + daftar_stale], 0
	jne	3f
1:	mov	r10, [rbx + daftar_at]
	mov	r11d, A2d
	movzx	r11d, word ptr [r10 + r11 * 2]
	dec	r11d
	js	2f
	movzx	r8d, r8b
	imul	r11d, r8d
	add	rax, r11
	jmp	9f
2:	xor	eax, eax
9:	KELUAR	48, 1

3:	mov	[rsp + 32], A2d
	mov	[rsp + 36], r8d
	mov	rax, [rbx + daftar_at]
	test	rax, rax
	jnz	4f
	mov	A1d, TILE * 2
	PANGGIL	OPERATOR_NEW
	lea	rcx, [rax + TILE * 2]
	mov	[rbx + daftar_at], rax
	mov	[rbx + daftar_at + VEC_ujung], rcx
4:	lea	rcx, [rax + TILE * 2]
	mov	[rbx + daftar_at + VEC_akhir], rcx
	mov	r8, rax
	pxor	xmm0, xmm0
5:	movups	[rax], xmm0
	add	rax, 16
	cmp	rax, rcx
	jne	5b
	mov	byte ptr [rbx + daftar_stale], 0
	mov	byte ptr [rbx + daftar_unique], 1
	mov	r10, [rbx + daftar_values]
	mov	r9d, [rsp + 36]
	xor	r11d, r11d
6:	inc	r11d
	mov	rax, r10
	call	tile_entri
	js	7f
	cmp	word ptr [r8 + rax * 2], 0
	jne	7f
	mov	[r8 + rax * 2], r11w
	jmp	8f
7:	mov	byte ptr [rbx + daftar_unique], 0
8:	movzx	eax, r9b
	add	r10, rax
	cmp	r10, [rbx + daftar_values + VEC_akhir]
	jne	6b
	mov	rax, [rbx + daftar_values]
	mov	A2d, [rsp + 32]
	mov	r8d, r9d
	jmp	1b
AKHIR b_data

FUNGSI b_saring
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r13, A2
	mov	r12d, A3d
	mov	r14, A4
	mov	byte ptr [rbx + daftar_stale], 1
	mov	rbp, [rbx + daftar_values]
	mov	r15, rbp
	jmp	4f
1:	mov	rax, rbp
	mov	r9d, r12d
	call	tile_entri
	call	r13
	jne	2f
	mov	A1, rbp
	mov	A2d, r12d
	call	hancur
	jmp	3f
2:	mov	r10, r15
	mov	r11, rbp
	mov	r9d, r12d
	movzx	eax, r12b
	add	r15, rax
	cmp	r10, r11
	je	3f
	call	b_geser
3:	movzx	eax, r12b
	add	rbp, rax
4:	cmp	rbp, [rbx + daftar_values + VEC_akhir]
	jne	1b
	mov	[rbx + daftar_values + VEC_akhir], r15
	PULANG	40, 6
AKHIR b_saring

FUNGSI b_bersih
	PROLOG_SELESAI
	mov	A3d, A2d
	lea	A2, [rip + 1f]
	jmp	b_saring
1:	cmp	eax, eax
	ret
AKHIR b_bersih

FUNGSI b_buang
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	ebp, A2d
	mov	r12d, A3d
	call	b_data
	test	rax, rax
	jz	9f
	cmp	byte ptr [rbx + daftar_unique], 0
	je	3f
	mov	r13, rax
	mov	rcx, [rbx + daftar_at]
	movzx	eax, word ptr [rcx + rbp * 2]
	mov	word ptr [rcx + rbp * 2], 0
	mov	ebp, eax
	mov	A1, r13
	mov	A2d, r12d
	call	hancur
	movzx	eax, r12b
	mov	r11, [rbx + daftar_values + VEC_akhir]
	sub	r11, rax
	mov	[rbx + daftar_values + VEC_akhir], r11
	cmp	r11, r13
	je	2f
	mov	r10, r13
	mov	r9d, r12d
	call	b_geser
	mov	rax, r13
	call	tile_entri
	mov	rcx, [rbx + daftar_at]
	mov	[rcx + rax * 2], bp
2:	mov	eax, 1
9:	KELUAR	40, 4
3:	mov	A1, rbx
	lea	A2, [rip + 4f]
	mov	A3d, r12d
	mov	A4d, ebp
	call	b_saring
	jmp	2b
4:	cmp	eax, r14d
	ret
AKHIR b_buang

FUNGSI b_tambah
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	48
	PROLOG_SELESAI
	mov	rbx, A1
	mov	rbp, A2
	mov	r12d, A3d
	movzx	r14d, r12b
	mov	r13, [rbx + daftar_values + VEC_akhir]
	mov	rcx, r13
	sub	rcx, [rbx + daftar_values]
	imul	eax, r14d, 0xffff
	cmp	rcx, rax
	jae	8f
	cmp	r13, [rbx + daftar_values + VEC_ujung]
	jne	3f
	lea	rax, [rcx + rcx]
	test	rax, rax
	cmovz	rax, r14
	mov	[rsp + 32], rax
	mov	A1, rax
	PANGGIL	OPERATOR_NEW
	mov	r13, rax
	mov	rcx, [rsp + 32]
	add	rcx, rax
	mov	[rsp + 32], rcx
	mov	[rsp + 40], rax
	mov	r11, [rbx + daftar_values]
	jmp	2f
1:	mov	r10, r13
	mov	r9d, r12d
	call	b_geser
	add	r11, r14
	add	r13, r14
2:	cmp	r11, [rbx + daftar_values + VEC_akhir]
	jne	1b
	mov	A1, [rbx + daftar_values]
	PANGGIL	OPERATOR_DELETE
	mov	rax, [rsp + 40]
	mov	rcx, [rsp + 32]
	mov	[rbx + daftar_values], rax
	mov	[rbx + daftar_values + VEC_ujung], rcx
3:	mov	r10, r13
	mov	r11, rbp
	mov	r9d, r12d
	call	b_geser
	lea	rax, [r13 + r14]
	mov	[rbx + daftar_values + VEC_akhir], rax
	mov	r8, [rbx + daftar_at]
	cmp	r8, [rbx + daftar_at + VEC_akhir]
	sete	al
	or	[rbx + daftar_stale], al
	jnz	9f
	mov	rax, r13
	call	tile_entri
	js	4f
	lea	r8, [r8 + rax * 2]
	cmp	word ptr [r8], 0
	jne	4f
	mov	rax, r13
	sub	rax, [rbx + daftar_values]
	xor	edx, edx
	div	r14d
	inc	eax
	mov	[r8], ax
	jmp	9f
4:	mov	byte ptr [rbx + daftar_unique], 0
9:	mov	rax, r13
	KELUAR	48, 5
8:	lea	A1, [rip + terlalu_banyak]
	PANGGIL	_ZSt20__throw_length_errorPKc
	ud2
AKHIR b_tambah

FUNGSI b_taruh
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	rbp, A2
	mov	r12d, A3d
	mov	rax, A2
	mov	r9d, r12d
	call	tile_entri
	js	8f
	mov	r13d, eax
	mov	A1, rbx
	mov	A2d, eax
	mov	A3d, r12d
	call	b_data
	test	rax, rax
	jz	1f
	cmp	byte ptr [rbx + daftar_unique], 0
	je	1f
	mov	r13, rax
	mov	A1, rax
	mov	A2d, r12d
	call	hancur
	mov	r10, r13
	mov	r11, rbp
	mov	r9d, r12d
	call	b_geser
	mov	rax, r13
	jmp	9f
1:	mov	A1, rbx
	mov	A2d, r13d
	mov	A3d, r12d
	call	b_buang
	mov	A1, rbx
	mov	A2, rbp
	mov	A3d, r12d
	call	b_tambah
9:	KELUAR	40, 4
8:	lea	A1, [rip + di_luar]
	PANGGIL	_ZSt20__throw_out_of_rangePKc
	ud2
AKHIR b_taruh

FUNGSI b_pindah
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	RUANG	152
	PROLOG_SELESAI
	mov	rbx, A1
	mov	ebp, A2d
	mov	r13, [A3]
	mov	r12d, A4d
	movq	xmm0, r13
	call	b_tile_of
	js	8f
	mov	A1, rbx
	mov	A2d, ebp
	mov	A3d, r12d
	call	b_data
	test	rax, rax
	jz	9f
	lea	r10, [rsp + 40]
	mov	r11, rax
	mov	r9d, r12d
	call	b_geser
	mov	ecx, r12d
	shr	ecx, 16
	jz	2f
1:	lea	rax, [r11 + STR_lokal]
	mov	[r11], rax
	add	r11, STR_UKURAN
	dec	ecx
	jnz	1b
2:	mov	A1, rbx
	mov	A2d, ebp
	mov	A3d, r12d
	call	b_buang
	mov	eax, r12d
	movzx	eax, ah
	mov	[rsp + 40 + rax], r13
	mov	A1, rbx
	lea	A2, [rsp + 40]
	mov	A3d, r12d
	call	b_taruh
	mov	eax, 1
	jmp	9f
8:	xor	eax, eax
9:	KELUAR	152, 4
AKHIR b_pindah

	DATA_TETAP
terlalu_banyak: .asciz "terlalu banyak data tile"
di_luar: .asciz	"data tile di luar world"
	.text
