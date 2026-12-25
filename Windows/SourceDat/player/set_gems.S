#include "actions.inc"

FUNGSI send_set_bux
	SIMPAN	rbx
	RUANG	64
	PROLOG_SELESAI
	mov	rbx, [A1 + ENetEvent_peer]
	mov	r10, [rbx + ENetPeer_data]
	xor	ecx, ecx
	mov	rax, [r10 + player_gems]
	test	rax, rax
	cmovs	rax, rcx
	mov	[r10 + player_gems], rax
	movss	xmm0, [r10 + player_game_version]
	comiss	xmm0, [rip + versi_vec3]
	jb	1f
	mov	[T(0)], rax
	xor	A1d, A1d
	call	_time64
	cqo
	mov	ecx, 86400
	idiv	rcx
	xorps	xmm0, xmm0
	cvtsi2ss xmm0, edx
	movups	[T(1)], xmm0
	lea	A2, [rip + baru]
	jmp	2f
1:	mov	ecx, 0x7fffffff
	cmp	rax, rcx
	cmovg	rax, rcx
	mov	[T(0)], rax
	lea	A2, [rip + lama]
2:	mov	A1, rbx
	call	d_kirim_ke
	LEPAS	64
	PULIH	rbx
	ret
AKHIR send_set_bux

DAFTAR baru
	ARG_TETAP "OnSetBux"
	ARG_I64 0
	ARG_TETAP_I32 1
	ARG_TETAP_I32 0
	ARG_VEC3 1
RESEP_SELESAI
DAFTAR lama
	ARG_TETAP "OnSetBux"
	ARG_I32 0
	ARG_TETAP_I32 1
	ARG_TETAP_I32 1
	.byte	0
	.p2align 2
versi_vec3:	.float	5.61
	.text
