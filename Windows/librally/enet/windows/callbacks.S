#include "enet/macros.inc"

FUNGSI enet_linked_version
	PROLOG_SELESAI
	mov	eax, 0x10312
	ret
AKHIR enet_linked_version

FUNGSI enet_initialize_with_callbacks
	PROLOG_SELESAI
	cmp	A1d, 0x10300
	jb	9f
	mov	r10, [A2]
	mov	r11, [A2 + 8]
	test	r10, r10
	jz	1f
	test	r11, r11
	jz	9f
	mov	[rip + cb_malloc], r10
	mov	[rip + cb_free], r11
	jmp	2f
1:	test	r11, r11
	jnz	9f
2:	mov	r10, [A2 + 16]
	test	r10, r10
	jz	3f
	mov	[rip + cb_habis], r10
3:	LOMPAT	enet_initialize
9:	or	eax, -1
	ret
AKHIR enet_initialize_with_callbacks

FUNGSI enet_malloc
	RUANG	40
	PROLOG_SELESAI
	call	[rip + cb_malloc]
	test	rax, rax
	jz	1f
	INGAT
	LEPAS	40
	ret
	LANJUT
1:	call	[rip + cb_habis]
	xor	eax, eax
	LEPAS	40
	ret
AKHIR enet_malloc

FUNGSI enet_free
	PROLOG_SELESAI
	jmp	[rip + cb_free]
AKHIR enet_free

	.data
	.p2align 3
cb_malloc:
	.quad	malloc
cb_free:
	.quad	free
cb_habis:
	.quad	abort
