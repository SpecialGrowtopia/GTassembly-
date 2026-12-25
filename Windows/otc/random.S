#include "packets.inc"

LOKAL angka_berikut
	PROLOG_SELESAI
	mov	r11, [rip + keadaan]
	movabs	rax, 6364136223846793005
	movabs	r10, 1442695040888963407
	imul	rax, r11
	add	rax, r10
	mov	[rip + keadaan], rax
	mov	rax, r11
	shr	rax, 18
	xor	rax, r11
	shr	r11, 59
	shr	rax, 27
	mov	ecx, r11d
	ror	eax, cl
	ret
AKHIR angka_berikut

FUNGSI random_range
	PROLOG_SELESAI
	mov	eax, A2d
	mov	r8d, A1d
	mov	r9d, eax
	sub	r9d, r8d
	jg	1f
	je	5f
	neg	r9d
1:	call	angka_berikut
	imul	rax, r9
	cmp	eax, r9d
	jae	4f
	mov	rcx, rax
	mov	eax, r9d
	neg	eax
	xor	edx, edx
	div	r9d
	mov	rax, rcx
	jmp	3f
2:	call	angka_berikut
	imul	rax, r9
3:	cmp	eax, edx
	jb	2b
4:	shr	rax, 32
	add	eax, r8d
5:	ret
AKHIR random_range

FUNGSI random_seed
	PROLOG_SELESAI
	movabs	rax, 1442695040888963407
	movabs	r10, 6364136223846793005
	add	A1, rax
	imul	A1, r10
	add	rax, A1
	mov	[rip + keadaan], rax
	ret
AKHIR random_seed

LOKAL benih
	RUANG	40
	PROLOG_SELESAI
	mov	qword ptr [rsp + 32], 0
	lea	rcx, [rsp + 32]
	call	rand_s
	lea	rcx, [rsp + 36]
	call	rand_s
	PANGGIL	_ZNSt6chrono3_V212system_clock3nowEv
	xor	rax, [rsp + 32]
	mov	A1, rax
	LEPAS	40
	jmp	random_seed
AKHIR benih

	.section .ctors, "w"
	.p2align 3
	.quad	benih
	.section .rdata, "dr"
	.p2align 2
per_24_bit:	.long	0x33800000
	.text
	.lcomm	keadaan, 8
