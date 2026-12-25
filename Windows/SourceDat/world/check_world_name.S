#include "actions.inc"

#define NAMA 48
MASUK action_validate_world, 88
	ISIAN	A2, "name"
	mov	rbp, rax
	lea	rcx, [rsp + NAMA]
	mov	[T(0)], rcx
	mov	[T(1)], rdx
	mov	r8d, 24
	call	d_bersih
	mov	rax, rbp
	mov	rdx, [T(1)]
	or	ebp, -1
	cmp	rdx, 24
	ja	1f
	call	d_alnum
	lea	ebp, [rax - 1]
1:	lea	rax, [rsp + NAMA]
	mov	[T(0)], rax
	mov	[T(1)], ebp
	KIRIM	.Ljawab
	HAPUS	NAMA
KELUAR action_validate_world, 88
PESAN .Ljawab
	TEKS "world_name|"
	TEKS_STR 0
	TEKS "\naction|world_validated\navailable|"
	HURUF 1
RESEP_SELESAI
