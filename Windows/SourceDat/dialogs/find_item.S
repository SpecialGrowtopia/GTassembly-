#include "actions.inc"

#define STACK_MAX 200
MASUK find_item, 32, r12
	mov	r12, A2
	JAGA_PEMAIN
	cmp	byte ptr [rbp + player_role], DEVELOPER
	jb	9f
	ISIAN	r12, "buttonClicked"
1:	dec	rdx
	js	9f
	inc	rax
	cmp	byte ptr [rax - 1], '_'
	jne	1b
	mov	rcx, rdx
	xor	edx, edx
2:	cmp	rdx, rcx
	je	3f
	cmp	byte ptr [rax + rdx], '_'
	je	3f
	inc	rdx
	jmp	2b
3:	call	d_item
	jz	9f
	cmp	byte ptr [rax + item_type], WRENCH
	jbe	9f
	movzx	r12d, word ptr [rax + item_id]
	mov	A1, rbp
	mov	A2d, r12d
	call	check_owned
	test	eax, eax
	jnz	4f
	mov	A1, rbp
	call	check_free_slots
	test	eax, eax
	jnz	4f
	KIRIM	.Lpenuh
	jmp	9f
4:	mov	A1, rbx
	lea	A2d, [r12 + (STACK_MAX << 16)]
	PANGGIL	UBAH_TAS
KELUAR find_item, 32, r12
DAFTAR .Lpenuh
	ARG_TETAP "OnTextOverlay"
	ARG_TETAP "Your backpack is full."
RESEP_SELESAI
