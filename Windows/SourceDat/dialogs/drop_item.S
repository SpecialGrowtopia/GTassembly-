#include "actions.inc"

#define CAT_UNTRADEABLE 0x80
#define STACK_MAX 200
#define MAX_WORLD_OBJECTS 400
MASUK drop_item, 56, r12, r13
	call	d_barang
	jz	9f
	mov	r13d, eax
	test	byte ptr [r12 + item_cat], CAT_UNTRADEABLE
	jnz	9f
	movzx	r12d, word ptr [r12 + item_id]
	mov	rax, [rbp + player_current_world]
	mov	[T(2)], rax
	test	rax, rax
	jz	9f
	movzx	eax, byte ptr [rbp + player_facing_left]
	lea	rcx, [rip + .Larah]
	movss	xmm0, [rcx + rax * 4]
	movss	xmm1, [rbp + player_pos]
	addss	xmm0, xmm1
	xorps	xmm2, xmm2
	comiss	xmm2, xmm0
	ja	1f
	comiss	xmm0, [rip + .Llebar]
	jb	2f
1:	movaps	xmm0, xmm1
2:	movss	[T(0)], xmm0
	mov	eax, [rbp + player_pos + 4]
	mov	[T(0) + 4], eax
	call	acak
	mov	[T(1)], eax
	call	acak
	mov	[T(1) + 4], eax
	movq	xmm0, [T(1)]
	cvtdq2ps xmm0, xmm0
	movq	xmm1, [T(0)]
	addps	xmm0, xmm1
	xorps	xmm2, xmm2
	maxps	xmm0, xmm2
	minps	xmm0, [rip + .Lujung]
	movlps	[T(0)], xmm0
	cvttps2dq xmm1, xmm0
	andps	xmm1, [rip + .Lpetak]
	cvtdq2ps xmm1, xmm1
	movaps	xmm2, [rip + .Larah16]
	addps	xmm2, xmm1
	mov	r10, [T(2)]
	mov	r8, [r10 + world_objects]
	mov	r9, [r10 + world_objects + VEC_akhir]
	mov	ecx, r8d
	sub	ecx, r9d
	sar	ecx, 4
	add	ecx, MAX_WORLD_OBJECTS
	mov	eax, 0
	cmovs	ecx, eax
	imul	ecx, ecx, STACK_MAX
3:	cmp	r8, r9
	je	5f
	add	r8, object_UKURAN
	cmp	r12w, [r8 - object_UKURAN + object_id]
	jne	3b
	movzx	eax, word ptr [r8 - object_UKURAN + object_count]
	mov	edx, STACK_MAX
	sub	edx, eax
	jle	3b
	movq	xmm3, qword ptr [r8 - object_UKURAN + object_pos]
	movaps	xmm4, xmm1
	cmpleps	xmm4, xmm3
	cmpltps	xmm3, xmm2
	andps	xmm3, xmm4
	movmskps eax, xmm3
	not	eax
	test	al, 3
	jnz	3b
	add	ecx, edx
	jmp	3b
5:	mov	ebp, r13d
	cmp	ebp, ecx
	cmovg	ebp, ecx
	test	ebp, ebp
	jz	6f
	imul	A2d, ebp, -0x10000
	or	A2d, r12d
	mov	A1, rbx
	PANGGIL	UBAH_TAS
	mov	A2d, ebp
	shl	A2d, 16
	or	A2d, r12d
	mov	A1, rbx
	lea	A3, [T(0)]
	mov	A4, [T(2)]
	PANGGIL	add_object
	cmp	ebp, r13d
	jge	9f
6:	KIRIM	.Lpenuh
KELUAR drop_item, 56, r12, r13
LOKAL acak
	PROLOG_SELESAI
	xor	A1d, A1d
	mov	A2d, 16
	LOMPAT	random_range
AKHIR acak
	.section TETAP
	.p2align 4
.Larah16:
	.float	32, 32, 0, 0
.Lujung:
	.float	3199, 1919, 0, 0
.Lpetak:
	.long	-32, -32, 0, 0
.Larah:	.float	32, -32
.Llebar:
	.float	3200
	.text
KONSOL .Lpenuh
	TEKS "This world has too many dropped items!"
RESEP_SELESAI
