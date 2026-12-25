#include "actions.inc"

#define NOBODY 256
#define BARIS 28

FUNGSI command_access_level
	SIMPAN	rbp
	RUANG	32
	PROLOG_SELESAI
	mov	ebp, edx
	AMBIL_SV1
	lea	r11, [rip + .Ltingkat]
	jmp	d_pilih_nocase
.Lsemua:
	xor	ebp, ebp
	jmp	1f
.Lmod:	mov	ebp, MODERATOR
	jmp	1f
.Ldev:	mov	ebp, DEVELOPER
	jmp	1f
.Lmati:	mov	ebp, NOBODY
1:	mov	eax, ebp
	LEPAS	32
	PULIH	rbp
	ret
AKHIR command_access_level
TABEL .Ltingkat
	CABANG	.Lsemua, "all"
	CABANG	.Lmod, "mod"
	CABANG	.Ldev, "dev"
	CABANG	.Lmati, "off"
	CABANG	1b, ""
TABEL_TUTUP

FUNGSI command_allowed
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	RUANG	152
	PROLOG_SELESAI
	mov	rbx, A1
	AMBIL_SV2
	mov	r12, rax
	mov	r13, rdx
	lea	rbp, [rip + .Laturan]
	cmp	byte ptr [rip + .Lselesai], 0
	jne	4f
1:	lea	A1, [rbp + 8]
	PANGGIL	getenv
	test	rax, rax
	jz	3f
	cmp	byte ptr [rax], 0
	je	3f
	mov	[rsp + 48], rax
	mov	A1, rax
	PANGGIL	strlen
	mov	rdx, rax
	mov	rax, [rsp + 48]
	KE_SV1	32
	mov	edx, -1
	call	command_access_level
	test	eax, eax
	js	2f
	mov	[rbp + 24], eax
	jmp	3f
2:	lea	A1, [rsp + 48]
	lea	A2, [rbp + 8]
	PANGGIL	strcpy
	lea	A1, [rsp + 48]
	lea	A2, [rip + .Lsalah]
	PANGGIL	strcat
	mov	A1, rax
	CETAK
3:	add	rbp, BARIS
	lea	rax, [rip + .Laturan_ujung]
	cmp	rbp, rax
	jne	1b
	mov	byte ptr [rip + .Lselesai], 1
	lea	rbp, [rip + .Laturan]

4:	mov	r8, [rbx + ENetEvent_peer]
	mov	r8, [r8 + ENetPeer_data]
	movzx	r8d, byte ptr [r8 + player_role]
	mov	r11, rbp
	mov	rax, r12
	mov	rdx, r13
	lea	r9, [rip + .Laturan_ujung]
5:	call	d_sama
	jne	6f
	cmp	r8d, [r11 + 24]
	jl	6f
	mov	eax, 1
	jmp	7f
6:	add	r11, BARIS
	cmp	r11, r9
	jne	5b
	mov	A1, rbx
	PANGGIL	unknown_command
	xor	eax, eax
7:	LEPAS	152
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR command_allowed

.macro ATURAN nama, variabel, role
.Lat\@:	.byte	.Latu\@ - .Lat\@ - 1
	.ascii	"\nama"
.Latu\@:
	.fill	8 - (.Latu\@ - .Lat\@), 1, 0
.Lav\@:	.asciz	"\variabel"
	.org	.Lav\@ + 16
	.long	\role
.endm
	.data
	.p2align 2
.Laturan:
	ATURAN	ghost, GT_CMD_GHOST, MODERATOR
	ATURAN	punch, GT_CMD_PUNCH, 0
	ATURAN	skin, GT_CMD_SKIN, 0
	ATURAN	weather, GT_CMD_WEATHER, 0
	ATURAN	warp, GT_CMD_WARP, 0
	ATURAN	sb, GT_CMD_SB, 0
.Laturan_ujung:
	.bss
.Lselesai:
	.zero	1
	.section TETAP
.Lsalah:
	.asciz	" harus berisi all, mod, dev, atau off; memakai bawaan"
	.text
