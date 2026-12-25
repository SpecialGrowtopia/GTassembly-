#include "tiles.inc"

#define BARIS (product_UKURAN + 8)
#define TOKEN_TAB 5
#if product_btn != 0 || product_description != 96 || product_items != 136
#error product
#endif

	.bss
	.p2align 3
	.globl	product_list
product_list: .zero 24
	.text

#define NOMOR 32
#define ISI 40
#define SEBAB 48
#define PESAN 72
#define KOLOM 104
.macro ALASAN k
	lea	rax, [rip + alasan + \k * 4]
	jmp	.Ltolak
.endm
FUNGSI parse_store
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	264
	PROLOG_SELESAI
	lea	A1, [rip + berkas]
	lea	A2, [rip + mode_r]
	PANGGIL	fopen
	test	rax, rax
	jz	9f
	mov	r14, rax
	mov	A1, rax
	xor	A2d, A2d
	mov	A3d, 2
	PANGGIL	fseek
	mov	A1, r14
	PANGGIL	ftell
	xor	r13d, r13d
	test	eax, eax
	cmovns	r13d, eax
	mov	A1, r14
	xor	A2d, A2d
	xor	A3d, A3d
	PANGGIL	fseek
	lea	A1, [r13 + 1]
	PANGGIL	OPERATOR_NEW
	mov	[rsp + ISI], rax
	mov	r12, rax
	mov	A1, rax
	mov	A2d, 1
	mov	A3, r13
	mov	A4, r14
	PANGGIL	fread
	lea	r13, [r12 + rax]
	mov	A1, r14
	PANGGIL	fclose

	xor	eax, eax
	mov	rcx, r12
	jmp	2f
1:	cmp	byte ptr [rcx], 10
	lea	rcx, [rcx + 1]
	jne	2f
	inc	eax
2:	cmp	rcx, r13
	jne	1b
	inc	eax
	imul	A2d, eax, BARIS
	LETAK	r15, product_list
	mov	A1, r15
	mov	rbp, [r15]
	call	t_ruang
	mov	[r15 + VEC_akhir], rax
	mov	rbx, rax
	mov	r10, [r15]
	mov	r11, r10
	sub	r11, rbp
	mov	r9, rax
	sub	r9, r10
	jmp	4f
3:	mov	ecx, 4 * STR_UKURAN
5:	mov	rax, [r10 + 8 + rcx - STR_UKURAN]
	sub	rax, rbp
	cmp	rax, r9
	jae	6f
	add	[r10 + 8 + rcx - STR_UKURAN], r11
6:	sub	ecx, STR_UKURAN
	jnz	5b
	add	r10, BARIS
4:	cmp	r10, rbx
	jne	3b
	mov	dword ptr [rsp + NOMOR], 0

.Lbaris:
	cmp	r12, r13
	je	.Ltamat
	inc	dword ptr [rsp + NOMOR]
	mov	A1, r12
	mov	A2d, 10
	mov	A3, r13
	sub	A3, r12
	PANGGIL	memchr
	mov	r10, r12
	mov	r11, r13
	mov	r12, r13
	test	rax, rax
	jz	1f
	mov	r11, rax
	lea	r12, [rax + 1]
1:	cmp	r10, r11
	je	.Lbaris
	cmp	byte ptr [r11 - 1], 13
	jne	1f
	dec	r11
	cmp	r10, r11
	je	.Lbaris
1:	cmp	byte ptr [r10], '#'
	je	.Lbaris

	xor	ebp, ebp
	lea	r9, [rsp + KOLOM]
2:	mov	[r9 + SV_teks], r10
	mov	rax, r10
3:	cmp	byte ptr [rax], '|'
	je	4f
	inc	rax
	cmp	rax, r11
	jne	3b
4:	mov	rcx, rax
	sub	rcx, r10
	mov	[r9 + SV_panjang], rcx
	add	r9, 16
	inc	ebp
	lea	r10, [rax + 1]
	cmp	ebp, 9
	je	5f
	cmp	r10, r11
	jb	2b
5:	cmp	ebp, 8
	jae	1f
	ALASAN	0
1:	xor	ecx, ecx
	mov	r8d, 1
	mov	r9d, TOKEN_TAB
	call	kolom
	jnc	1f
	ALASAN	1
1:	mov	[rbx], ax
	cmp	qword ptr [rsp + KOLOM + 1 * 16], 0
	je	2f
	cmp	qword ptr [rsp + KOLOM + 5 * 16], 0
	je	2f
	cmp	qword ptr [rsp + KOLOM + 6 * 16], 0
	jne	3f
2:	ALASAN	2
3:	xor	r8d, r8d
	mov	rcx, -200
	cmp	eax, TOKEN_TAB
	cmove	r8, rcx
	mov	r9d, 0x7fffffff
	mov	ecx, 7
	call	kolom
	jnc	1f
	ALASAN	3
1:	mov	[rbx + (8 + product_cost)], eax
	pxor	xmm0, xmm0
	movups	[rbx + (8 + product_items)], xmm0
	mov	qword ptr [rbx + (8 + product_items) + VEC_ujung], 0
	cmp	ebp, 8
	je	.Lpasang

	mov	r14, [rsp + KOLOM + 8 * 16 + SV_teks]
	mov	r15, [rsp + KOLOM + 8 * 16 + SV_panjang]
	add	r15, r14
1:	cmp	r14, r15
	je	.Lpasang
	mov	ecx, ','
	mov	r11, r15
	mov	rax, r14
	call	batas
	mov	rbp, rax
	mov	r11, rax
	mov	ecx, ':'
	mov	rax, r14
	call	batas
	mov	r10, r14
	mov	r14, rax
	mov	r11, rax
	LETAK	rcx, item_table
	mov	r9, [rcx + VEC_akhir]
	sub	r9, [rcx]
	shr	r9, 6
	dec	r9
	mov	ecx, 0x7fff
	cmp	r9, rcx
	cmova	r9, rcx
	mov	r8d, 1
	call	bilangan
	jc	3f
	mov	[rsp + PESAN], eax
	cmp	r14, rbp
	je	3f
	mov	r11, rbp
	lea	rax, [r14 + 1]
	mov	r10, rax
	mov	ecx, ':'
	call	batas
	mov	r11, rax
	mov	r8d, 1
	mov	r9d, 200
	call	bilangan
	jc	3f
	mov	[rsp + PESAN + 2], ax
	lea	A1, [rbx + (8 + product_items)]
	mov	A2d, 4
	call	t_ruang
	mov	ecx, [rsp + PESAN]
	mov	[rax], ecx
	mov	r14, rbp
	cmp	r14, r15
	je	.Lpasang
	inc	r14
	jmp	1b
3:	mov	A1, [rbx + (8 + product_items)]
	PANGGIL	OPERATOR_DELETE
	ALASAN	4

.Lpasang:
	mov	rax, [rsp + KOLOM + 5 * 16 + SV_teks]
	mov	al, [rax]
	mov	[rbx + (8 + product_tex1)], al
	mov	rax, [rsp + KOLOM + 6 * 16 + SV_teks]
	mov	al, [rax]
	mov	[rbx + (8 + product_tex2)], al
	lea	r14, [rsp + KOLOM + 16]
	lea	rbp, [rbx + 8]
	add	rbx, BARIS
1:	mov	A1, rbp
	mov	A2, [r14 + SV_teks]
	mov	A3, [r14 + SV_panjang]
	call	t_buat
	add	r14, 16
	add	rbp, STR_UKURAN
	lea	rax, [rbx - BARIS + (8 + product_tex1)]
	cmp	rbp, rax
	jne	1b
	LETAK	rax, product_list
	mov	[rax + VEC_akhir], rbx
	jmp	.Lbaris

.Ltolak:
	movzx	ecx, word ptr [rax]
	movzx	eax, word ptr [rax + 2]
	mov	[rsp + SEBAB + 8], rax
	lea	rax, [rip + alasan]
	add	rax, rcx
	mov	[rsp + SEBAB + 16], rax
	mov	eax, [rsp + NOMOR]
	mov	[rsp + SEBAB], rax
	lea	A1, [rsp + PESAN]
	lea	A2, [rip + dilewati]
	lea	A3, [rsp + SEBAB]
	call	t_susun_baru
	mov	ecx, 1
	PANGGIL_DLL __acrt_iob_func
	mov	rdx, rax
	mov	rcx, [rsp + PESAN]
	call	print_line
	lea	A1, [rsp + PESAN]
	call	t_hapus
	jmp	.Lbaris
.Ltamat:
	mov	A1, [rsp + ISI]
	PANGGIL	OPERATOR_DELETE
9:	PULANG	264, 6
AKHIR parse_store
LOKAL batas
	PROLOG_SELESAI
	jmp	2f
1:	cmp	[rax], cl
	je	3f
	inc	rax
2:	cmp	rax, r11
	jne	1b
3:	ret
AKHIR batas
LOKAL kolom
	PROLOG_SELESAI
	shl	ecx, 4
	mov	r10, [rsp + 8 + KOLOM + rcx + SV_teks]
	mov	r11, [rsp + 8 + KOLOM + rcx + SV_panjang]
	add	r11, r10
	jmp	bilangan
AKHIR kolom
LOKAL bilangan
	PROLOG_SELESAI
1:	cmp	r10, r11
	je	8f
	movzx	ecx, byte ptr [r10]
	call	spasi
	jne	2f
	inc	r10
	jmp	1b
2:	movzx	ecx, byte ptr [r11 - 1]
	call	spasi
	jne	3f
	dec	r11
	jmp	2b
3:	xor	edx, edx
	cmp	byte ptr [r10], '+'
	jne	4f
	inc	r10
	jmp	5f
4:	cmp	byte ptr [r10], '-'
	jne	5f
	inc	r10
	dec	rdx
5:	xor	eax, eax
	cmp	r10, r11
	je	8f
6:	movzx	ecx, byte ptr [r10]
	sub	ecx, '0'
	cmp	ecx, 9
	ja	8f
	lea	rax, [rax + rax * 4]
	lea	rax, [rcx + rax * 2]
	mov	rcx, rax
	shr	rcx, 40
	jnz	8f
	inc	r10
	cmp	r10, r11
	jne	6b
	xor	rax, rdx
	sub	rax, rdx
	cmp	rax, r8
	jl	8f
	cmp	r9, rax
	jl	8f
	clc
	ret
8:	stc
	ret
AKHIR bilangan
LOKAL spasi
	PROLOG_SELESAI
	cmp	ecx, ' '
	je	1f
	lea	eax, [rcx - 9]
	cmp	eax, 5
	sbb	eax, eax
	inc	eax
1:	ret
AKHIR spasi
	DATA_TETAP
	.p2align 1
.macro SEBAB_KE k
	.word	.Lsa\k - alasan, .Lsb\k - .Lsa\k
.endm
alasan:	SEBAB_KE 0
	SEBAB_KE 1
	SEBAB_KE 2
	SEBAB_KE 3
	SEBAB_KE 4
.Lsa0:	.ascii	"kurang dari 8 kolom"
.Lsb0:
.Lsa1:	.ascii	"tab harus 1 sampai 5"
.Lsb1:
.Lsa2:	.ascii	"btn dan texture tidak boleh kosong"
.Lsb2:
.Lsa3:	.ascii	"harga tidak sah"
.Lsb3:
.Lsa4:	.ascii	"id atau jumlah item tidak sah"
.Lsb4:
berkas:	.asciz	"Graphic-Cache/store.txt"
mode_r:	.asciz	"r"
	.text
RESEP dilewati
	TEKS	"Graphic-Cache/store.txt baris "
	ANGKA_I32 0
	TEKS	" dilewati: "
	TEKS_DARI 1
RESEP_SELESAI
