#include "enet/macros.inc"

FUNGSI enet_range_coder_create
	PROLOG_SELESAI
	mov	A1d, 65536
	LOMPAT	enet_malloc
AKHIR enet_range_coder_create

FUNGSI enet_range_coder_destroy
	PROLOG_SELESAI
	test	A1, A1
	jz	1f
	LOMPAT	enet_free
1:	ret
AKHIR enet_range_coder_destroy

FUNGSI enet_host_compress_with_range_coder
	SIMPAN	rbx
	RUANG	64
	PROLOG_SELESAI
	mov	rbx, A1
	PANGGIL	enet_range_coder_create
	test	rax, rax
	jz	8f
	mov	[rsp + 32 + KOMPRESOR_context], rax
	LETAK	rax, enet_range_coder_compress
	mov	[rsp + 32 + KOMPRESOR_compress], rax
	LETAK	rax, enet_range_coder_decompress
	mov	[rsp + 32 + KOMPRESOR_decompress], rax
	LETAK	rax, enet_range_coder_destroy
	mov	[rsp + 32 + KOMPRESOR_destroy], rax
	mov	A1, rbx
	lea	A2, [rsp + 32]
	PANGGIL	enet_host_compress
	xor	eax, eax
9:	LEPAS	64
	PULIH	rbx
	ret
8:	or	eax, -1
	jmp	9b
AKHIR enet_host_compress_with_range_coder

#define COUNT 1
#define UNDER 2
#define LEFT 4
#define RIGHT 6
#define SYMBOLS 8
#define ESCAPES 10
#define TOTAL 12
#define PARENT 14

#define AKAR_ISI2 0x0000010100010000
#define KOLAM_PENUH (16 * (4096 - 2))

.macro BUAT_SIMBOL tambah
	mov	r10, rbp
	movzx	ecx, cl
	or	ecx, (\tambah << 8) | (\tambah << 16)
	mov	[rbp], rcx
	mov	qword ptr [rbp + 8], 0
	add	rbp, 16
.endm

.macro BAGI_DUA konteks, minimum
	xor	eax, eax
	movzx	edx, word ptr [\konteks + SYMBOLS]
	test	edx, edx
	jz	77f
	shl	edx, 4
	lea	r11, [\konteks + rdx]
	call	skala
77:	movzx	edx, word ptr [\konteks + ESCAPES]
	mov	ecx, edx
	shr	ecx, 1
	sub	edx, ecx
	mov	[\konteks + ESCAPES], dx
	lea	eax, [rax + rdx + 256 * \minimum]
	mov	[\konteks + TOTAL], ax
.endm

	.text
	.p2align 4
	.seh_proc	skala
skala:
	RUANG	24
	PROLOG_SELESAI
	mov	[rsp + 8], r9
	xor	r9d, r9d
1:	movzx	edx, byte ptr [r11 + COUNT]
	mov	ecx, edx
	shr	ecx, 1
	sub	edx, ecx
	mov	[r11 + COUNT], dl
	mov	[r11 + UNDER], dx
	movzx	ecx, word ptr [r11 + LEFT]
	test	ecx, ecx
	jz	2f
	mov	[rsp], r11
	shl	ecx, 4
	add	r11, rcx
	call	skala
	mov	r11, [rsp]
	add	[r11 + UNDER], ax
2:	add	r9w, [r11 + UNDER]
	movzx	ecx, word ptr [r11 + RIGHT]
	test	ecx, ecx
	jz	3f
	shl	ecx, 4
	add	r11, rcx
	jmp	1b
3:	movzx	eax, r9w
	mov	r9, [rsp + 8]
	LEPAS	24
	ret
	.seh_endproc

#define kode r14d
#define L_KELUAR_UJUNG	[rsp + 32]
#define L_KELUAR_AWAL	[rsp + 40]
#define L_ORDE		[rsp + 48]
#define L_DASAR		[rsp + 52]
#define L_RAMAL		[rsp + 56]

.macro RAPIKAN
	jmp	72f
	.p2align 4
70:	mov	r15d, r13d
	neg	r15d
	and	r15d, 0xffff
71:	shl	kode, 8
	cmp	rsi, rdi
	jae	73f
	movzx	edx, byte ptr [rsi]
	inc	rsi
	or	kode, edx
73:	shl	r15d, 8
	shl	r13d, 8
72:	lea	edx, [r13 + r15]
	xor	edx, r13d
	cmp	edx, 0xffffff
	jbe	71b
	cmp	r15d, 0xffff
	jbe	70b
.endm

.macro BACA_KODE
	mov	eax, r15d
	xor	edx, edx
	div	r9d
	mov	r15d, eax
	mov	eax, kode
	sub	eax, r13d
	xor	edx, edx
	div	r15d
	movzx	eax, ax
.endm

FUNGSI enet_range_coder_decompress
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	rsi
	SIMPAN	rdi
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	72
	PROLOG_SELESAI
	mov	r10, [rsp + 72 + 64 + 40]
	mov	rbx, rcx
	mov	rsi, rdx
	mov	rdi, r8
	mov	r12, r9
	xor	eax, eax
	test	rbx, rbx
	jz	.Lbuka_selesai
	test	rdi, rdi
	jz	.Lbuka_selesai
	add	r10, r12
	add	rdi, rsi
	mov	L_KELUAR_UJUNG, r10
	mov	L_KELUAR_AWAL, r12
	xor	r13d, r13d
	xor	kode, kode
	or	r15d, -1
	mov	ecx, 4
1:	shl	kode, 8
	cmp	rsi, rdi
	jae	2f
	movzx	edx, byte ptr [rsi]
	inc	rsi
	or	kode, edx
2:	dec	ecx
	jnz	1b
.Lbuka_akar:
	mov	qword ptr [rbx], 0
	mov	rax, AKAR_ISI2
	mov	[rbx + 8], rax
	lea	rbp, [rbx + 16]
	mov	word ptr L_RAMAL, 0
	mov	dword ptr L_ORDE, 0

.Lbuka_byte:
	movzx	r8d, word ptr L_RAMAL
	shl	r8d, 4
	add	r8, rbx
	cmp	r8, rbx
	jne	.Lbuka_konteks

.Lbuka_dari_akar:
	movzx	r9d, word ptr [rbx + TOTAL]
	movzx	ecx, word ptr [rbx + ESCAPES]
	BACA_KODE
	cmp	eax, ecx
	jb	.Lbuka_habis
	sub	eax, ecx
	xor	r11d, r11d
	movzx	r9d, word ptr [rbx + SYMBOLS]
	test	r9d, r9d
	jnz	1f
	mov	r11d, eax
	mov	ecx, eax
	BUAT_SIMBOL 3
	mov	rdx, r10
	sub	rdx, rbx
	shr	edx, 4
	mov	[rbx + SYMBOLS], dx
	mov	ecx, 1
	jmp	.Lakar_ketemu
1:	shl	r9d, 4
	add	r9, rbx
	.p2align 4
.Lakar_cari:
	movzx	edx, word ptr [r9 + UNDER]
	movzx	ecx, byte ptr [r9]
	add	edx, r11d
	lea	edx, [rdx + rcx + 1]
	movzx	edx, dx
	cmp	eax, edx
	jae	.Lakar_kanan
	movzx	ecx, byte ptr [r9 + COUNT]
	inc	ecx
	sub	edx, ecx
	cmp	eax, edx
	jge	.Lakar_tepat
	add	word ptr [r9 + UNDER], 3
	movzx	ecx, word ptr [r9 + LEFT]
	test	ecx, ecx
	jz	.Lakar_buat_kiri
	shl	ecx, 4
	add	r9, rcx
	jmp	.Lakar_cari
	.p2align 4
.Lakar_kanan:
	add	r11w, [r9 + UNDER]
	movzx	r11d, r11w
	movzx	ecx, word ptr [r9 + RIGHT]
	test	ecx, ecx
	jz	.Lakar_buat_kanan
	shl	ecx, 4
	add	r9, rcx
	jmp	.Lakar_cari
.Lakar_buat_kanan:
	movzx	ecx, byte ptr [r9]
	lea	ecx, [rcx + rax + 1]
	sub	ecx, edx
	mov	r11d, eax
	BUAT_SIMBOL 3
	mov	rdx, r10
	sub	rdx, r9
	shr	rdx, 4
	mov	[r9 + RIGHT], dx
	mov	ecx, 1
	jmp	.Lakar_ketemu
.Lakar_buat_kiri:
	movzx	ecx, byte ptr [r9]
	add	ecx, eax
	sub	ecx, edx
	mov	r11d, eax
	BUAT_SIMBOL 3
	mov	rdx, r10
	sub	rdx, r9
	shr	rdx, 4
	mov	[r9 + LEFT], dx
	mov	ecx, 1
	jmp	.Lakar_ketemu
.Lakar_tepat:
	movzx	r11d, dx
	add	word ptr [r9 + UNDER], 3
	add	byte ptr [r9 + COUNT], 3
	mov	r10, r9
.Lakar_ketemu:
	mov	rax, r10
	sub	rax, rbx
	shr	eax, 4
	mov	L_DASAR, eax
	movzx	r9d, byte ptr [r10]
	movzx	eax, word ptr [rbx + ESCAPES]
	add	eax, r11d
	imul	eax, r15d
	add	r13d, eax
	imul	r15d, ecx
	RAPIKAN
	movzx	eax, word ptr [rbx + TOTAL]
	add	eax, 3
	mov	[rbx + TOTAL], ax
	cmp	ecx, 0xfa
	ja	1f
	cmp	ax, 0xff00
	jbe	.Lbuka_tambal
1:	BAGI_DUA rbx, 1
	jmp	.Lbuka_tambal

	.p2align 4
.Lbuka_konteks:
	movzx	ecx, word ptr [r8 + ESCAPES]
	movzx	r9d, word ptr [r8 + TOTAL]
	test	ecx, ecx
	jz	.Lbuka_naik
	cmp	ecx, r9d
	jae	.Lbuka_naik
	BACA_KODE
	cmp	eax, ecx
	jae	.Lkonteks_punya
	imul	r15d, ecx
	RAPIKAN
.Lbuka_naik:
	movzx	r8d, word ptr [r8 + PARENT]
	shl	r8d, 4
	add	r8, rbx
	cmp	r8, rbx
	jne	.Lbuka_konteks
	jmp	.Lbuka_dari_akar

.Lkonteks_punya:
	sub	eax, ecx
	xor	r11d, r11d
	mov	r9, r8
	movzx	ecx, word ptr [r8 + SYMBOLS]
	.p2align 4
.Lkonteks_cari:
	test	ecx, ecx
	jz	.Lbuka_gagal
	shl	ecx, 4
	add	r9, rcx
	movzx	edx, word ptr [r9 + UNDER]
	add	edx, r11d
	movzx	edx, dx
	cmp	eax, edx
	jb	1f
	mov	r11d, edx
	movzx	ecx, word ptr [r9 + RIGHT]
	jmp	.Lkonteks_cari
1:	movzx	ecx, byte ptr [r9 + COUNT]
	sub	edx, ecx
	cmp	eax, edx
	jge	2f
	add	word ptr [r9 + UNDER], 2
	movzx	ecx, word ptr [r9 + LEFT]
	jmp	.Lkonteks_cari
2:	movzx	r11d, dx
	add	word ptr [r9 + UNDER], 2
	add	byte ptr [r9 + COUNT], 2
	mov	rax, r9
	sub	rax, rbx
	shr	eax, 4
	mov	L_DASAR, eax
	movzx	r9d, byte ptr [r9]
	movzx	eax, word ptr [r8 + ESCAPES]
	add	eax, r11d
	imul	eax, r15d
	add	r13d, eax
	imul	r15d, ecx
	RAPIKAN
	movzx	eax, word ptr [r8 + TOTAL]
	add	eax, 2
	mov	[r8 + TOTAL], ax
	cmp	ecx, 0xfb
	ja	3f
	cmp	ax, 0xff00
	jbe	.Lbuka_tambal
3:	BAGI_DUA r8, 0

.Lbuka_tambal:
	movzx	eax, word ptr L_RAMAL
	shl	eax, 4
	add	rax, rbx
	lea	rdx, L_RAMAL
	cmp	rax, r8
	je	.Ltambal_selesai
	mov	[rsp + 64], r8
.Ltambal:
	mov	r8, rax
	mov	r11, rdx
	mov	r10, r8
	lea	rdx, [r8 + SYMBOLS]
	movzx	ecx, word ptr [rdx]
	.p2align 4
.Ltambal_cari:
	test	ecx, ecx
	jz	.Ltambal_buat
	shl	ecx, 4
	add	r10, rcx
	movzx	eax, byte ptr [r10]
	cmp	r9d, eax
	je	.Ltambal_ada
	jb	1f
	lea	rdx, [r10 + RIGHT]
	movzx	ecx, word ptr [rdx]
	jmp	.Ltambal_cari
1:	add	word ptr [r10 + UNDER], 2
	lea	rdx, [r10 + LEFT]
	movzx	ecx, word ptr [rdx]
	jmp	.Ltambal_cari
.Ltambal_buat:
	mov	rax, r10
	mov	ecx, r9d
	BUAT_SIMBOL 2
	mov	rcx, r10
	sub	rcx, rax
	shr	rcx, 4
	mov	[rdx], cx
	add	word ptr [r8 + ESCAPES], 5
	add	word ptr [r8 + TOTAL], 5
	xor	ecx, ecx
	jmp	2f
.Ltambal_ada:
	movzx	ecx, byte ptr [r10 + COUNT]
	add	word ptr [r10 + UNDER], 2
	add	byte ptr [r10 + COUNT], 2
2:	mov	rax, r10
	sub	rax, rbx
	shr	eax, 4
	mov	[r11], ax
	movzx	eax, word ptr [r8 + TOTAL]
	add	eax, 2
	mov	[r8 + TOTAL], ax
	cmp	ecx, 0xfb
	ja	3f
	cmp	ax, 0xff00
	jbe	4f
3:	BAGI_DUA r8, 0
4:	lea	rdx, [r10 + PARENT]
	movzx	eax, word ptr [r8 + PARENT]
	shl	eax, 4
	add	rax, rbx
	cmp	rax, [rsp + 64]
	jne	.Ltambal
.Ltambal_selesai:
	mov	eax, L_DASAR
	mov	[rdx], ax

	cmp	r12, L_KELUAR_UJUNG
	jae	.Lbuka_gagal
	mov	[r12], r9b
	inc	r12
	cmp	dword ptr L_ORDE, 2
	jae	1f
	inc	dword ptr L_ORDE
	jmp	2f
1:	movzx	eax, word ptr L_RAMAL
	shl	eax, 4
	movzx	eax, word ptr [rbx + rax + PARENT]
	mov	L_RAMAL, ax
2:	mov	rax, rbp
	sub	rax, rbx
	cmp	rax, KOLAM_PENUH
	jb	.Lbuka_byte
	jmp	.Lbuka_akar

.Lbuka_habis:
	mov	rax, r12
	sub	rax, L_KELUAR_AWAL
.Lbuka_selesai:
	INGAT
	LEPAS	72
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rdi
	PULIH	rsi
	PULIH	rbp
	PULIH	rbx
	ret
	LANJUT
.Lbuka_gagal:
	xor	eax, eax
	jmp	.Lbuka_selesai
AKHIR enet_range_coder_decompress

#define K_AWAL		[rsp + 32]
#define K_BUFFER	[rsp + 40]
#define K_SISA		[rsp + 48]
#define K_ORDE		[rsp + 56]
#define K_RAMAL		[rsp + 60]

.macro KELUARKAN
	jmp	82f
	.p2align 4
80:	mov	r15d, r13d
	neg	r15d
	and	r15d, 0xffff
81:	cmp	r12, r14
	jae	.Lkompres_gagal
	mov	edx, r13d
	shr	edx, 24
	mov	[r12], dl
	inc	r12
	shl	r15d, 8
	shl	r13d, 8
82:	lea	edx, [r13 + r15]
	xor	edx, r13d
	cmp	edx, 0xffffff
	jbe	81b
	cmp	r15d, 0xffff
	jbe	80b
.endm

.macro KUNJUNGI tambah, minimum
	mov	r10, r8
	lea	rdx, [r8 + SYMBOLS]
	movzx	ecx, word ptr [rdx]
	.p2align 4
90:	test	ecx, ecx
	jz	92f
	shl	ecx, 4
	add	r10, rcx
	movzx	eax, byte ptr [r10]
	cmp	r9d, eax
	je	93f
	jb	91f
	add	r11w, [r10 + UNDER]
	lea	rdx, [r10 + RIGHT]
	movzx	ecx, word ptr [rdx]
	jmp	90b
91:	add	word ptr [r10 + UNDER], \tambah
	lea	rdx, [r10 + LEFT]
	movzx	ecx, word ptr [rdx]
	jmp	90b
92:	mov	rax, r10
	mov	ecx, r9d
	BUAT_SIMBOL \tambah
	mov	rcx, r10
	sub	rcx, rax
	shr	rcx, 4
	mov	[rdx], cx
	mov	ecx, \minimum
	jmp	94f
93:	movzx	ecx, byte ptr [r10 + COUNT]
	add	r11w, [r10 + UNDER]
	sub	r11w, cx
	add	word ptr [r10 + UNDER], \tambah
	add	byte ptr [r10 + COUNT], \tambah
	add	ecx, \minimum
94:	movzx	r11d, r11w
.endm

FUNGSI enet_range_coder_compress
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	rsi
	SIMPAN	rdi
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	72
	PROLOG_SELESAI
	mov	r12, [rsp + 72 + 64 + 40]
	mov	r14, [rsp + 72 + 64 + 48]
	mov	rbx, rcx
	mov	r10, rdx
	mov	r11, r8
	mov	rcx, r9
	xor	eax, eax
	test	rbx, rbx
	jz	.Lkompres_selesai
	test	r11, r11
	jz	.Lkompres_selesai
	test	rcx, rcx
	jz	.Lkompres_selesai
	mov	K_AWAL, r12
	mov	K_BUFFER, r10
	mov	K_SISA, r11
	add	r14, r12
	xor	esi, esi
	xor	edi, edi
	xor	r13d, r13d
	or	r15d, -1
.Lkompres_akar:
	mov	qword ptr [rbx], 0
	mov	rax, AKAR_ISI2
	mov	[rbx + 8], rax
	lea	rbp, [rbx + 16]
	mov	dword ptr K_ORDE, 0
	mov	word ptr K_RAMAL, 0

.Lkompres_byte:
	cmp	rsi, rdi
	jae	.Lkompres_buffer
.Lkompres_ambil:
	movzx	r9d, byte ptr [rsi]
	inc	rsi
	lea	rax, K_RAMAL
	mov	[rsp + 64], rax
	movzx	r8d, word ptr K_RAMAL
	shl	r8d, 4
	add	r8, rbx
	cmp	r8, rbx
	je	.Lkompres_dari_akar
	.p2align 4
.Lkompres_konteks:
	xor	r11d, r11d
	KUNJUNGI 2, 0
	mov	rax, r10
	sub	rax, rbx
	shr	eax, 4
	mov	rdx, [rsp + 64]
	mov	[rdx], ax
	lea	rax, [r10 + PARENT]
	mov	[rsp + 64], rax
	movzx	r10d, word ptr [r8 + TOTAL]
	test	ecx, ecx
	jz	.Lkompres_baru
	mov	eax, r15d
	xor	edx, edx
	div	r10d
	mov	r15d, eax
	movzx	edx, word ptr [r8 + ESCAPES]
	add	edx, r11d
	imul	edx, eax
	add	r13d, edx
	imul	r15d, ecx
	KELUARKAN
	movzx	eax, word ptr [r8 + TOTAL]
	add	eax, 2
	mov	[r8 + TOTAL], ax
	cmp	ecx, 0xfb
	ja	1f
	cmp	ax, 0xff00
	jbe	.Lkompres_maju
1:	BAGI_DUA r8, 0
	jmp	.Lkompres_maju

.Lkompres_baru:
	movzx	ecx, word ptr [r8 + ESCAPES]
	test	ecx, ecx
	jz	2f
	cmp	ecx, r10d
	jae	2f
	mov	eax, r15d
	xor	edx, edx
	div	r10d
	imul	eax, ecx
	mov	r15d, eax
	KELUARKAN
2:	add	word ptr [r8 + ESCAPES], 5
	movzx	eax, word ptr [r8 + TOTAL]
	add	eax, 7
	mov	[r8 + TOTAL], ax
	cmp	ax, 0xff00
	jbe	3f
	BAGI_DUA r8, 0
3:	movzx	r8d, word ptr [r8 + PARENT]
	shl	r8d, 4
	add	r8, rbx
	cmp	r8, rbx
	jne	.Lkompres_konteks

.Lkompres_dari_akar:
	mov	r11d, r9d
	KUNJUNGI 3, 1
	mov	rax, r10
	sub	rax, rbx
	shr	eax, 4
	mov	rdx, [rsp + 64]
	mov	[rdx], ax
	movzx	r10d, word ptr [rbx + TOTAL]
	mov	eax, r15d
	xor	edx, edx
	div	r10d
	mov	r15d, eax
	movzx	edx, word ptr [rbx + ESCAPES]
	add	edx, r11d
	imul	edx, eax
	add	r13d, edx
	imul	r15d, ecx
	KELUARKAN
	movzx	eax, word ptr [rbx + TOTAL]
	add	eax, 3
	mov	[rbx + TOTAL], ax
	cmp	ecx, 0xfa
	ja	4f
	cmp	ax, 0xff00
	jbe	.Lkompres_maju
4:	BAGI_DUA rbx, 1

.Lkompres_maju:
	cmp	dword ptr K_ORDE, 2
	jae	1f
	inc	dword ptr K_ORDE
	jmp	2f
1:	movzx	eax, word ptr K_RAMAL
	shl	eax, 4
	movzx	eax, word ptr [rbx + rax + PARENT]
	mov	K_RAMAL, ax
2:	mov	rax, rbp
	sub	rax, rbx
	cmp	rax, KOLAM_PENUH
	jb	.Lkompres_byte
	jmp	.Lkompres_akar

.Lkompres_buffer:
	cmp	qword ptr K_SISA, 0
	je	.Lkompres_tutup
	dec	qword ptr K_SISA
	mov	rax, K_BUFFER
	mov	rsi, [rax + BUF_DATA]
	mov	rdi, [rax + BUF_LEN]
	add	rdi, rsi
	add	rax, 16
	mov	K_BUFFER, rax
	cmp	rsi, rdi
	jae	.Lkompres_buffer
	jmp	.Lkompres_ambil

1:	cmp	r12, r14
	jae	.Lkompres_gagal
	mov	edx, r13d
	shr	edx, 24
	mov	[r12], dl
	inc	r12
	shl	r13d, 8
.Lkompres_tutup:
	test	r13d, r13d
	jnz	1b
	mov	rax, r12
	sub	rax, K_AWAL
.Lkompres_selesai:
	INGAT
	LEPAS	72
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rdi
	PULIH	rsi
	PULIH	rbp
	PULIH	rbx
	ret
	LANJUT
.Lkompres_gagal:
	xor	eax, eax
	jmp	.Lkompres_selesai
AKHIR enet_range_coder_compress
