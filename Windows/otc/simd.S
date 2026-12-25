#include "packets.inc"

#define KOSONG r9
#define KOSONGd r9d

.macro LIPAT v, k
	movdqa	xmm5, \v
	pclmulqdq	xmm5, \k, 0x00
	pclmulqdq	\v, \k, 0x11
	pxor	\v, xmm5
.endm

FUNGSI simd_crc32_enet
	PROLOG_SELESAI
	mov	r10, A1
	mov	r11, A2
	mov	eax, -1
	test	r11, r11
	jz	.Lcrc_selesai
.Lcrc_buffer:
	mov	rcx, [r10 + BUF_dataLength]
	mov	r8, [r10 + BUF_data]
	add	r10, 16
	xor	r9d, r9d
	cmp	rcx, 16
	jb	.Lcrc_pendek
	movd	xmm0, eax
	movdqu	xmm1, [r8]
	pxor	xmm0, xmm1
	add	r8, 16
	sub	rcx, 16 + 48
	jb	.Lcrc_16
	movdqu	xmm1, [r8]
	movdqu	xmm2, [r8 + 16]
	movdqu	xmm3, [r8 + 32]
	add	r8, 48
	movdqa	xmm4, [rip + lipat_512]
	sub	rcx, 64
	jb	2f
1:	.irp k, 0, 1, 2, 3
	LIPAT	xmm\k, xmm4
	movdqu	xmm5, [r8 + \k * 16]
	pxor	xmm\k, xmm5
	.endr
	add	r8, 64
	sub	rcx, 64
	jae	1b
2:	movdqa	xmm4, [rip + lipat_128]
	.irp k, 1, 2, 3
	LIPAT	xmm0, xmm4
	pxor	xmm0, xmm\k
	.endr
	add	rcx, 64 - 48
.Lcrc_16:
	movdqa	xmm4, [rip + lipat_128]
	add	rcx, 48 - 16
	js	2f
1:	LIPAT	xmm0, xmm4
	movdqu	xmm5, [r8]
	pxor	xmm0, xmm5
	add	r8, 16
	sub	rcx, 16
	jae	1b
2:	add	rcx, 16
	jz	.Lcrc_128
	lea	rdx, [rip + geser_byte]
	movdqa	xmm1, xmm0
	movdqa	xmm5, xmm0
	movdqu	xmm0, [rdx + rcx + 16]
	movdqu	xmm2, [rdx + rcx]
	movdqu	xmm3, [r8 + rcx - 16]
	pshufb	xmm1, xmm0
	pblendvb	xmm1, xmm3, xmm0
	pshufb	xmm5, xmm2
	movdqa	xmm0, xmm5
	pclmulqdq	xmm5, xmm4, 0x00
	pclmulqdq	xmm0, xmm4, 0x11
	pxor	xmm0, xmm5
	pxor	xmm0, xmm1
.Lcrc_128:
	movdqa	xmm1, xmm0
	psrldq	xmm1, 8
.Lcrc_96:
	pclmulqdq	xmm0, xmmword ptr [rip + lipat_64], 0x00
	pxor	xmm0, xmm1
.Lcrc_64:
	movdqa	xmm1, xmm0
	movdqa	xmm2, [rip + barrett]
	pclmulqdq	xmm1, xmm2, 0x00
	pclmulqdq	xmm1, xmm2, 0x10
	pxor	xmm0, xmm1
	pextrd	eax, xmm0, 2
	xor	eax, r9d
.Lcrc_berikut:
	dec	r11
	jnz	.Lcrc_buffer
.Lcrc_selesai:
	not	eax
	bswap	eax
	ret
.Lcrc_pendek:
	cmp	ecx, 8
	jbe	1f
	mov	rdx, [r8 + rcx - 8]
	mov	r8, [r8]
	xor	r8, rax
	lea	ecx, [rcx * 8 - 64]
	shr	rax, cl
	xor	rdx, rax
	neg	ecx
	shl	r8, cl
	movq	xmm0, r8
	movq	xmm1, rdx
	jmp	.Lcrc_96
1:	cmp	ecx, 4
	jb	2f
	mov	edx, [r8 + rcx - 4]
	mov	r8d, [r8]
	lea	ecx, [rcx * 8 - 32]
	shl	rdx, cl
	or	rdx, r8
	xor	rdx, rax
	neg	ecx
	add	ecx, 32
	shl	rdx, cl
	movq	xmm0, rdx
	jmp	.Lcrc_64
2:	sub	ecx, 1
	jb	.Lcrc_berikut
	movzx	edx, byte ptr [r8 + rcx]
	jz	3f
	movzx	r8d, word ptr [r8]
	shl	ecx, 3
	shl	edx, cl
	or	edx, r8d
3:	xor	edx, eax
	mov	r9d, eax
	shr	r9d, cl
	shr	r9d, 8
	neg	ecx
	add	ecx, 56
	shl	rdx, cl
	movq	xmm0, rdx
	jmp	.Lcrc_64
AKHIR simd_crc32_enet

.macro BALIK
	movdqa	xmm2, [rip + batas_huruf]
	movdqa	xmm3, xmm0
	paddb	xmm3, xmm1
	pcmpgtb	xmm2, xmm3
	pand	xmm2, [rip + bit_huruf]
	pxor	xmm0, xmm2
.endm

.macro UBAH nama, awal, skalar
FUNGSI \nama
	PROLOG_SELESAI
	mov	eax, (0x80 - \awal) * 0x01010101
	.if \skalar
	lea	r8, [A1 + A2]
	jmp	ubah_huruf_satu
	.else
	jmp	ubah_huruf
	.endif
AKHIR \nama
.endm

	.section .rdata, "dr"
	.p2align 4

lipat_512:	.quad	0x653d982200000000, 0xcad38e8f00000000
lipat_128:	.quad	0x65673b4600000000, 0x9ba54c6f00000000
lipat_64:	.quad	0xccaa009e, 0
barrett:	.quad	0xb4e5b025f7011641, 0x1db710641
bit_huruf:	.fill	16, 1, 0x20
batas_huruf:	.fill	16, 1, -128 + 26
geser_a:	.fill	16, 1, 0x80 - 0x61
delapan:	.fill	8, 2, 8
geser_byte:	.fill	16, 1, 255
	.byte	0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15
	.fill	16, 1, 255

rapatkan:
	.set	topeng, 0
	.rept	256
	.set	tile, 0
	.set	isi, 0
	.irp	jalur, 0, 5, 1, 6, 2, 7, 3, 4
	.if	(topeng >> \jalur & 1) == 0
	.byte	tile
	.set	isi, isi + 1
	.endif
	.set	tile, tile + 1
	.endr
	.if	isi < 8
	.skip	8 - isi
	.endif
	.set	topeng, topeng + 1
	.endr
	.text
