#include "enet/macros.inc"

FUNGSI enet_list_clear
	PROLOG_SELESAI
	mov	[A1], A1
	mov	[A1 + 8], A1
	ret
AKHIR enet_list_clear

FUNGSI enet_list_insert
	PROLOG_SELESAI
	mov	rax, A2
	mov	r10, [A1 + 8]
	mov	[rax], A1
	mov	[rax + 8], r10
	mov	[r10], rax
	mov	[A1 + 8], rax
	ret
AKHIR enet_list_insert

FUNGSI enet_list_remove
	PROLOG_SELESAI
	mov	rax, A1
	mov	r10, [rax]
	mov	r11, [rax + 8]
	mov	[r11], r10
	mov	[r10 + 8], r11
	ret
AKHIR enet_list_remove

FUNGSI enet_list_move
	PROLOG_SELESAI
	mov	rax, A2
	mov	r10, [rax + 8]
	mov	r11, [A3]
	mov	[r10], r11
	mov	[r11 + 8], r10
	mov	r10, [A1 + 8]
	mov	[rax + 8], r10
	mov	[A3], A1
	mov	[r10], rax
	mov	[A1 + 8], A3
	ret
AKHIR enet_list_move

FUNGSI enet_list_size
	PROLOG_SELESAI
	xor	eax, eax
	mov	r10, [A1]
	cmp	r10, A1
	je	2f
1:	inc	rax
	mov	r10, [r10]
	cmp	r10, A1
	jne	1b
2:	ret
AKHIR enet_list_size
