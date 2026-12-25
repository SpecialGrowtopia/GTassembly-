#include "actions.inc"

FUNGSI send_action
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	RUANG	56
	PROLOG_SELESAI
	mov	r12, [rdx]
	mov	rbp, [rdx + 8]
	mov	rax, [A1 + ENetEvent_peer]
	mov	r13, [rax + ENetPeer_data]
	mov	eax, [r13 + player_netid]
	test	eax, eax
	jz	4f
	mov	[rsp + 32], rax
	lea	rbx, [rip + slang]
1:	movzx	A3d, byte ptr [rbx]
	test	A3d, A3d
	jz	3f
	cmp	A3, r12
	jne	2f
	mov	A1, rbp
	lea	A2, [rbx + 1]
	PANGGIL	memcmp
	test	eax, eax
	jnz	2f
	movzx	r12d, byte ptr [rbx + 9]
	lea	rbp, [rbx + 10]
	jmp	3f
2:	add	rbx, 14
	jmp	1b
3:	mov	[rsp + 40], r12
	mov	[rsp + 48], rbp
	lea	A1, [r13 + player_dunia]
	lea	A2, [rip + isi]
	call	d_siar
4:	LEPAS	56
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR send_action

DAFTAR isi
	ARG_TETAP "OnAction"
	ARG_SUSUN tingkah
	DARI_NETID 0
RESEP_SELESAI
RESEP tingkah
	TEKS "/"
	TEKS_DARI 1
	.byte	0
slang:	.ascii	"\010facepalm\002fp\0\0"
	.ascii	"\005shrug\0\0\0\003idk\0"
	.ascii	"\010foldarms\004fold"
	.ascii	"\002fa\0\0\0\0\0\0\004fold"
	.ascii	"\010stubborn\004fold"
	.byte	0
	.text
