#include "actions.inc"

#define PRUNE_AT 512
#define FORGET_MS 600000
#define C_UTANG 4
#define C_DILIHAT 32
#define C_UKURAN 36

FUNGSI limits_allow
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	RUANG	56
	PROLOG_SELESAI
	mov	r12, A1
	movzx	ebx, A2b
	mov	rbp, [A1 + ENetPeer_data]
	mov	eax, 1
	cmp	byte ptr [rbp + player_role], MODERATOR
	jae	9f
	PANGGIL	enet_time_get
	mov	r13d, eax
	mov	ebp, [rbp + player_user_id]
	mov	r8, [rip + .Lcatatan]
	mov	r9, [rip + .Lcatatan + VEC_akhir]
	mov	rdx, r9
	sub	rdx, r8
	mov	rax, r8
1:	cmp	rax, r9
	je	2f
	cmp	[rax], ebp
	je	6f
	add	rax, C_UKURAN
	jmp	1b
2:	cmp	rdx, PRUNE_AT * C_UKURAN
	jb	5f
3:	cmp	r8, r9
	je	4f
	mov	eax, r13d
	sub	eax, [r8 + C_DILIHAT]
	cmp	eax, FORGET_MS
	lea	r8, [r8 + C_UKURAN]
	jb	3b
	sub	r8, C_UKURAN
	sub	r9, C_UKURAN
	movups	xmm0, [r9]
	movups	xmm1, [r9 + 16]
	mov	eax, [r9 + C_DILIHAT]
	movups	[r8], xmm0
	movups	[r8 + 16], xmm1
	mov	[r8 + C_DILIHAT], eax
	jmp	3b
4:	mov	[rip + .Lcatatan + VEC_akhir], r9
5:	lea	A1, [rip + .Lcatatan]
	mov	A2d, C_UKURAN
	call	t_ruang
	xorps	xmm0, xmm0
	movups	[rax], xmm0
	movups	[rax + 16], xmm0
	mov	[rax], ebp
	mov	[rax + C_DILIHAT], r13d

6:	mov	edx, r13d
	xchg	edx, [rax + C_DILIHAT]
	sub	r13d, edx
	mov	ecx, 7
	xor	r9d, r9d
7:	mov	edx, [rax + rcx * 4]
	sub	edx, r13d
	cmovb	edx, r9d
	mov	[rax + rcx * 4], edx
	dec	ecx
	jnz	7b
	lea	r10, [rip + .Ljatah]
	mov	r8d, [r10 + rbx * 8]
	mov	r9d, [r10 + rbx * 8 + 4]
	add	r8d, [rax + rbx * 4 + C_UTANG]
	cmp	r8d, r9d
	ja	8f
	mov	[rax + rbx * 4 + C_UTANG], r8d
	mov	eax, 1
	jmp	9f
8:	lea	eax, [r8 + 999]
	sub	eax, r9d
	xor	edx, edx
	mov	ecx, 1000
	div	ecx
	mov	[T(0)], rax
	xor	edx, edx
	cmp	eax, 1
	setne	dl
	mov	[T(1)], rdx
	lea	rax, [rip + .Ls]
	mov	[T(2)], rax
	KIRIM_KE r12, .Ltunggu
	xor	eax, eax
9:	LEPAS	56
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR limits_allow

KONSOL .Ltunggu
	TEKS "`6>> Please wait "
	ANGKA_U32 0
	TEKS " second"
	TEKS_DARI 1
	TEKS " before doing that again.``"
RESEP_SELESAI
	.section TETAP
	.p2align 3
.macro KUOTA beruntun, ms
	.long	\ms, \beruntun * \ms
.endm
.Ljatah:
	KUOTA	2, 30000
	KUOTA	4, 4000
	KUOTA	5, 2000
	KUOTA	6, 1000
	KUOTA	10, 1000
	KUOTA	5, 10000
	KUOTA	5, 5000
.Ls:	.ascii	"s"
	.bss
	.p2align 3
.Lcatatan:
	.zero	24
	.text
