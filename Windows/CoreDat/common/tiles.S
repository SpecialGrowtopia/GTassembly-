#include "tiles.inc"

FUNGSI b_item
	PROLOG_SELESAI
	LETAK	rcx, item_table
	shl	rax, 6
	add	rax, [rcx]
	jc	1f
	cmp	rax, [rcx + VEC_akhir]
	jb	2f
1:	LETAK	rax, empty_item
2:	ret
AKHIR b_item

FUNGSI b_petak
	PROLOG_SELESAI
	sub	eax, 202
	ror	eax, 1
	cmp	eax, (4994 - 202) / 2
	je	1f
	cmp	eax, 2
1:	ret
AKHIR b_petak

FUNGSI b_tile_of
	PROLOG_SELESAI
	cvttps2dq xmm1, xmm0
	cvtdq2ps xmm2, xmm1
	cmpneqps xmm2, xmm0
	movmskps eax, xmm2
	test	eax, eax
	jnz	1f
	movq	rax, xmm1
	mov	ecx, eax
	shr	rax, 32
	cmp	ecx, 100
	jae	1f
	cmp	eax, 60
	jae	1f
	imul	eax, eax, 100
	add	eax, ecx
	ret
1:	or	eax, -1
	ret
AKHIR b_tile_of

FUNGSI b_per32
	PROLOG_SELESAI
	mulps	xmm0, [rip + .Lper32]
	cvttps2dq xmm1, xmm0
	cvtdq2ps xmm1, xmm1
	movaps	xmm2, xmm0
	cmpltps	xmm2, xmm1
	andps	xmm2, [rip + .Lsatu]
	subps	xmm1, xmm2
	movaps	xmm2, [rip + .Lbertanda]
	andps	xmm2, xmm0
	movaps	xmm3, xmm0
	xorps	xmm3, xmm2
	cmpltps	xmm3, [rip + .Lbulat]
	orps	xmm1, xmm2
	andps	xmm1, xmm3
	andnps	xmm3, xmm0
	movaps	xmm0, xmm1
	orps	xmm0, xmm3
	ret
AKHIR b_per32
	DATA_TETAP
	.p2align 4
.Lper32: .float	0.03125, 0.03125, 0.03125, 0.03125
.Lsatu:	.float	1, 1, 1, 1
.Lbulat: .float	8388608, 8388608, 8388608, 8388608
.Lbertanda: .long 0x80000000, 0x80000000, 0x80000000, 0x80000000
	DATA_ALAMAT
	.globl	b_kosong
b_kosong: .quad	b_kosong + STR_lokal, 0, 0, 0
	.text

FUNGSI b_var
	PROLOG_SELESAI
	LETAK	rax, send_variant_list
	jmp	kirim_var
AKHIR b_var

FUNGSI b_var_siar
	PROLOG_SELESAI
	LETAK	rax, net_broadcast_variant_list
	jmp	kirim_var
AKHIR b_var_siar
LOKAL kirim_var
	RUANG	264
	PROLOG_SELESAI
	mov	[rsp + 256], rax
	mov	r10, A2
	mov	r11, A3
	mov	[rsp + 40], A4d
	mov	eax, [r10]
	mov	[rsp + 44], eax
	add	r10, 4
	lea	r9, [rsp + 64]
1:	movzx	eax, byte ptr [r10]
	movzx	r8d, byte ptr [r10 + 1]
	add	r10, 2
	mov	edx, eax
	and	edx, 15
	jz	8f
	mov	[r9 + VariantView_mType], edx
	cmp	edx, VIEW_STRING
	je	3f
	mov	dword ptr [r9 + VariantView_mSize], 4
	cmp	edx, VIEW_VECTOR2
	jne	2f
	mov	dword ptr [r9 + VariantView_mSize], 8
2:	mov	rdx, [r11 + r8 * 8]
	test	al, 0x10
	jnz	5f
	mov	edx, [r10]
	add	r10, 4
	jmp	5f
3:	test	al, 0x30
	jnz	4f
	mov	rdx, r10
	add	r10, r8
	mov	[r9 + VariantView_mSize], r8d
	jmp	5f
4:	mov	rdx, [r11 + r8 * 8]
	mov	r8, [rdx + STR_panjang]
	mov	rdx, [rdx]
	test	al, 0x20
	jz	6f
	xchg	rdx, r8
6:	mov	[r9 + VariantView_mSize], r8d
5:	mov	[r9 + VariantView_mValue], rdx
	add	r9, VariantView_UKURAN
	jmp	1b
8:	lea	rdx, [rsp + 64]
	sub	r9, rdx
	shr	r9d, 3
	imul	r9d, r9d, -1431655765
	mov	rax, [rsp + 256]
	mov	[rsp + 48], rdx
	mov	[rsp + 56], r9
	lea	rdx, [rsp + 48]
	mov	r8d, [rsp + 40]
	mov	r9d, [rsp + 44]
	mov	qword ptr [rsp + 32], 0
	call	rax
	LEPAS	264
	ret
AKHIR kirim_var

FUNGSI b_teks_kosong
	PROLOG_SELESAI
1:	lea	rax, [r10 + STR_lokal]
	mov	[r10], rax
	mov	qword ptr [r10 + STR_panjang], 0
	mov	byte ptr [rax], 0
	add	r10, STR_UKURAN
	dec	ecx
	jnz	1b
	ret
AKHIR b_teks_kosong

FUNGSI_JAGA b_peserta
	SIMPAN	rbx
	SIMPAN	rbp
	RUANG	120
	PROLOG_SELESAI
	mov	rbx, A2
	mov	rbp, A3
	mov	rax, [rcx]
	mov	rcx, [rcx + STR_panjang]
	mov	[rsp + 96 + SV_teks], rax
	mov	[rsp + 96 + SV_panjang], rcx
	lea	rdx, [rsp + 96]
	lea	A1, [rsp + 32]
	PANGGIL	online_member_cursor_init
.Lpeserta_1:
	lea	A1, [rsp + 32]
	PANGGIL	online_member_cursor_next
	test	rax, rax
	jz	1f
	mov	A1, rax
	mov	A2, rbp
	call	rbx
	jmp	.Lpeserta_1
	nop
.Lpeserta_2:
1:	lea	A1, [rsp + 32]
	call	t_hapus
	INGAT
	LEPAS	120
	PULIH	rbp
	PULIH	rbx
	ret
	LANJUT
.Lpeserta_bersih:
	mov	rbx, rax
	lea	A1, [rsp + 32]
	call	t_hapus
	mov	A1, rbx
	PANGGIL	_Unwind_Resume
	nop
.Lpeserta_akhir:
TABEL_JAGA b_peserta
	LEWAT	b_peserta, b_peserta, .Lpeserta_1
	JAGA	b_peserta, .Lpeserta_1, .Lpeserta_2, .Lpeserta_bersih
	LEWAT	b_peserta, .Lpeserta_2, .Lpeserta_akhir
TABEL_SELESAI b_peserta
