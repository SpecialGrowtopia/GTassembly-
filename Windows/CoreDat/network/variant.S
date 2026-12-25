#include "packets.inc"

RESEP a_ukuran
	.globl	a_ukuran
	.byte	0, 4, 0, 8, 12, 4, 0, 0, 0, 4, 8
	.text

FUNGSI variant_list_size
	PROLOG_SELESAI
	mov	eax, 1
	jmp	2f
1:	mov	r8d, [A1 + VariantView_mSize]
	lea	r9d, [r8 + 4]
	cmp	dword ptr [A1 + VariantView_mType], TIPE_TEKS
	cmove	r8d, r9d
	lea	r9, [r8 + 2]
	test	r8d, r8d
	cmovz	r9, r8
	add	rax, r9
	add	A1, VariantView_UKURAN
2:	sub	A2, 1
	jae	1b
	ret
AKHIR variant_list_size

FUNGSI variant_list_write
	SIMPAN_SIDI
	PROLOG_SELESAI
	mov	r9, A3
	lea	r8, [A2 - VariantView_UKURAN]
	mov	r10, A1
	lea	rdi, [r10 + 1]
	mov	byte ptr [r10], 0
	or	r11d, -1
	jmp	4f
1:	mov	eax, [r8 + VariantView_mType]
	mov	ecx, [r8 + VariantView_mSize]
	lea	rsi, [r8 + VariantView_mValue]
	lea	rdx, [rdi + 2]
	cmp	eax, TIPE_TEKS
	jne	2f
	mov	[rdx], ecx
	add	rdx, 4
	mov	rsi, [rsi]
	jmp	3f
2:	test	ecx, ecx
	jz	4f
3:	mov	[rdi], r11b
	mov	[rdi + 1], al
	mov	rdi, rdx
	inc	byte ptr [r10]
	call	a_salin
4:	add	r8, VariantView_UKURAN
	inc	r11d
	dec	r9
	jns	1b
	PULIH_SIDI
	ret
AKHIR variant_list_write

FUNGSI send_variant_list
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	rcx, [rdx]
	mov	rdx, [rdx + 8]
	call	a_variant_list
.Lkirim:
	mov	A1, rbx
	mov	A2, rax
	LEPAS	32
	PULIH	rbx
	jmp	a_kirim
AKHIR send_variant_list
