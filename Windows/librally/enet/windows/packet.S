#include "enet/macros.inc"

FUNGSI enet_packet_create
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	r12, A1
	mov	rbx, A2
	mov	[rsp + 32], A3d
	mov	A1d, 48
	PANGGIL	enet_malloc
	test	rax, rax
	jz	9f
	mov	r10d, [rsp + 32]
	xor	r11d, r11d
	mov	[rax], r11
	mov	[rax + 8], r10d
	mov	[rax + 16], r12
	mov	[rax + 24], rbx
	mov	[rax + 32], r11
	mov	[rax + 40], r11
	test	r10b, 4
	jnz	9f
	mov	[rax + 16], r11
	test	rbx, rbx
	jz	9f
	mov	[rsp + 32], rax
	mov	A1, rbx
	PANGGIL	enet_malloc
	test	rax, rax
	jz	8f
	mov	r10, [rsp + 32]
	mov	[r10 + 16], rax
	test	r12, r12
	jz	7f
	mov	A1, rax
	mov	A2, r12
	mov	A3, rbx
	PANGGIL	memcpy
7:	mov	rax, [rsp + 32]
9:	INGAT
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
	LANJUT
8:	mov	A1, [rsp + 32]
	PANGGIL	enet_free
	xor	eax, eax
	jmp	9b
AKHIR enet_packet_create

FUNGSI enet_packet_destroy
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	test	A1, A1
	jz	9f
	mov	rbx, A1
	mov	rax, [rbx + 32]
	test	rax, rax
	jz	1f
	call	rax
1:	test	byte ptr [rbx + 8], 4
	jnz	2f
	mov	A1, [rbx + 16]
	test	A1, A1
	jz	2f
	PANGGIL	enet_free
2:	mov	A1, rbx
	LEPAS	32
	PULIH	rbx
	LOMPAT	enet_free
9:	LEPAS	32
	PULIH	rbx
	ret
AKHIR enet_packet_destroy

FUNGSI enet_packet_resize
	PROLOG_SELESAI
	cmp	[A1 + 24], A2
	jae	1f
	test	byte ptr [A1 + 8], 4
	jz	2f
1:	mov	[A1 + 24], A2
	xor	eax, eax
	ret
2:	jmp	perbesar
AKHIR enet_packet_resize

	.p2align 4
	.seh_proc	perbesar
perbesar:
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	mov	A1, A2
	PANGGIL	enet_malloc
	test	rax, rax
	jz	8f
	mov	r13, rax
	mov	A2, [rbx + 16]
	test	A2, A2
	jz	7f
	mov	A1, rax
	mov	A3, [rbx + 24]
	PANGGIL	memcpy
	mov	A1, [rbx + 16]
	PANGGIL	enet_free
7:	mov	[rbx + 16], r13
	mov	[rbx + 24], r12
	xor	eax, eax
9:	INGAT
	LEPAS	32
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
	LANJUT
8:	or	eax, -1
	jmp	9b
	.seh_endproc

FUNGSI enet_crc32
	SIMPAN	rbx
	SIMPAN	rsi
	SIMPAN	rdi
	PROLOG_SELESAI
	mov	r10, rcx
	mov	r11, rdx
	lea	r9, [rip + tabel]
	or	eax, -1
	test	r11, r11
	jz	9f
1:	mov	rsi, [r10 + BUF_DATA]
	mov	rdi, [r10 + BUF_LEN]
	add	r10, 16
	sub	rdi, 8
	jb	3f
2:	xor	eax, [rsi]
	mov	ebx, [rsi + 4]
	add	rsi, 8
	movzx	ecx, al
	movzx	edx, ah
	shr	eax, 16
	mov	r8d, [r9 + rcx * 4 + 7 * 1024]
	xor	r8d, [r9 + rdx * 4 + 6 * 1024]
	movzx	ecx, al
	movzx	edx, ah
	xor	r8d, [r9 + rcx * 4 + 5 * 1024]
	xor	r8d, [r9 + rdx * 4 + 4 * 1024]
	movzx	ecx, bl
	movzx	edx, bh
	shr	ebx, 16
	xor	r8d, [r9 + rcx * 4 + 3 * 1024]
	xor	r8d, [r9 + rdx * 4 + 2 * 1024]
	movzx	ecx, bl
	movzx	edx, bh
	xor	r8d, [r9 + rcx * 4 + 1024]
	xor	r8d, [r9 + rdx * 4]
	mov	eax, r8d
	sub	rdi, 8
	jae	2b
3:	add	rdi, 8
	jz	5f
4:	movzx	ecx, byte ptr [rsi]
	inc	rsi
	movzx	edx, al
	xor	ecx, edx
	shr	eax, 8
	xor	eax, [r9 + rcx * 4]
	dec	rdi
	jnz	4b
5:	dec	r11
	jnz	1b
9:	not	eax
	bswap	eax
	PULIH	rdi
	PULIH	rsi
	PULIH	rbx
	ret
AKHIR enet_crc32

	.section .rdata,"dr"
	.p2align 6
.macro ISI_TABEL lanjut
	.set	k, 0
	.rept	256
	.set	c, k
	.rept	8 * (\lanjut + 1)
	.set	c, ((c >> 1) & 0x7fffffff) ^ (0xEDB88320 * (c & 1))
	.endr
	.long	c
	.set	k, k + 1
	.endr
.endm
tabel:
	ISI_TABEL 0
	ISI_TABEL 1
	ISI_TABEL 2
	ISI_TABEL 3
	ISI_TABEL 4
	ISI_TABEL 5
	ISI_TABEL 6
	ISI_TABEL 7
