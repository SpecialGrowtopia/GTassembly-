#include "actions.inc"

#define MAX_FAV 20
MASUK action_favourite_item, 48, r12
	PEMAIN_DAN_ITEM
	mov	eax, [rbp + player_netid]
	mov	[T(0)], eax
	movzx	r12d, word ptr [r12 + item_id]
	mov	r10, [rbp + player_fav]
	mov	r11, [rbp + player_fav + VEC_akhir]
1:	cmp	r10, r11
	je	3f
	movsx	eax, word ptr [r10]
	add	r10, 2
	cmp	eax, r12d
	jne	1b
	xor	eax, eax
	call	kabar
	mov	rcx, [rbp + player_fav + VEC_akhir]
	mov	r10, [rbp + player_fav]
4:	add	r10, 2
	movsx	eax, word ptr [r10 - 2]
	cmp	eax, r12d
	jne	4b
2:	cmp	r10, rcx
	je	2f
	movzx	eax, word ptr [r10]
	mov	[r10 - 2], ax
	add	r10, 2
	jmp	2b
2:	sub	qword ptr [rbp + player_fav + VEC_akhir], 2
	jmp	9f
3:	mov	A1, rbp
	mov	A2d, r12d
	call	check_owned
	test	eax, eax
	jz	9f
	mov	rax, [rbp + player_fav + VEC_akhir]
	sub	rax, [rbp + player_fav]
	cmp	rax, 2 * MAX_FAV
	jb	5f
	KIRIM	.Lpenuh
	KIRIM	.Lpenuh_konsol
	jmp	9f
5:	mov	eax, 1
	call	kabar
	lea	A1, [rbp + player_fav]
	mov	A2d, 2
	call	t_ruang
	mov	[rax], r12w
KELUAR action_favourite_item, 48, r12
LOKAL kabar
	RUANG	56
	PROLOG_SELESAI
	mov	[T(0)], r12d
	mov	[T(1)], eax
	KIRIM	.Lfav
	LEPAS	56
	ret
AKHIR kabar
DAFTAR .Lfav
	ARG_TETAP "OnFavItemUpdated"
	ARG_I32 0
	ARG_I32 1
RESEP_SELESAI
#define PENUH "You cannot favorite any more items. Remove some from your list and try again."
DAFTAR .Lpenuh
	ARG_TETAP "OnTalkBubble"
	ARG_I32 0
	ARG_TETAP PENUH
	ARG_TETAP_U32 0
	ARG_TETAP_U32 1
RESEP_SELESAI
KONSOL .Lpenuh_konsol
	TEKS PENUH
RESEP_SELESAI
