#include "actions.inc"

#define TERBANYAK 10
#define TEMPAT 32
#define ISI 40
#define TUMPUKAN 104

FUNGSI send_request_world_select_menu
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	184
	PROLOG_SELESAI
	mov	rbx, [A1 + ENetEvent_peer]
	mov	r15, [rbx + ENetPeer_data]
	lea	r13, [rsp + TUMPUKAN]
	xor	r12d, r12d
	LETAK	rax, world_table
	mov	rbp, [rax + open_worlds_order]
	mov	r14, [rax + open_worlds_order + VEC_akhir]
	jmp	3f
1:	mov	r11, [rbp]
	add	rbp, 8
	mov	eax, [r11 + world_visitors]
	test	eax, eax
	jle	3f
	cmp	r12d, TERBANYAK
	je	2f
	mov	[r13 + r12 * 8], r11
	inc	r12d
	cmp	r12d, TERBANYAK
	jne	3f
	call	jadi_heap
	jmp	3f
2:	mov	rcx, [r13]
	cmp	eax, [rcx + world_visitors]
	jle	3f
	mov	r10d, TERBANYAK - 1
	call	angkat
	mov	r9, [rbp - 8]
	mov	ecx, TERBANYAK - 1
	call	naik
3:	cmp	rbp, r14
	jne	1b
	cmp	r12d, TERBANYAK
	je	4f
	call	jadi_heap
4:	lea	r10, [r12 - 1]
	jmp	6f
5:	call	angkat
	dec	r10
6:	test	r10, r10
	jg	5b
	lea	r14, [rsp + TEMPAT]
	lea	A1, [r14 + ISI]
	lea	A2, [rip + awal]
	call	t_susun_baru
	mov	dword ptr [r14 + 16], 851378175
	xor	ebp, ebp
	jmp	8f
7:	mov	rax, [r13 + rbp * 8]
	inc	ebp
	mov	[r14], rax
	mov	eax, [rax + world_visitors]
	call	tombol_world
8:	cmp	ebp, r12d
	jb	7b
	mov	r12, [r15 + player_my_worlds]
	mov	rbp, [r15 + player_my_worlds + VEC_akhir]
	lea	r13, [rip + milikku]
	mov	dword ptr [r14 + 16], 2027684095
	call	daftar_world
	lea	r12, [r15 + player_recent_worlds]
	lea	rbp, [r12 + 6 * STR_UKURAN]
	lea	r13, [rip + terbaru]
	mov	dword ptr [r14 + 16], 4290007295
	call	daftar_world
	lea	rax, [r14 + ISI]
	mov	[r14 + 8], rax
	mov	A1, rbx
	lea	A2, [rip + menu]
	call	d_kirim_ke
	LETAK	rax, net_host
	mov	rax, [rax]
	mov	rax, [rax + ENetHost_connectedPeers]
	mov	[r14 + 8], rax
	mov	A1, rbx
	lea	A2, [rip + sapaan]
	call	d_kirim_ke
	lea	A1, [r14 + ISI]
	call	t_hapus
	LEPAS	184
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR send_request_world_select_menu

LOKAL daftar_world
	RUANG	40
	PROLOG_SELESAI
	jmp	3f
1:	sub	rbp, STR_UKURAN
	mov	rax, [rbp + STR_panjang]
	test	rax, rax
	jz	3f
	mov	[r14], rbp
	mov	rdx, [rbp]
	lea	rcx, [r14 + 24]
	mov	[rcx], rax
	mov	[rcx + 8], rdx
	PANGGIL	find_world
	test	rax, rax
	jz	2f
	mov	eax, [rax + world_visitors]
2:	mov	[r14 + 8], eax
	test	r13, r13
	jz	4f
	lea	A1, [r14 + ISI]
	mov	A2, r13
	call	t_susun
	xor	r13d, r13d
4:	mov	eax, [r14 + 8]
	call	tombol_world
3:	cmp	rbp, r12
	jne	1b
	LEPAS	40
	ret
AKHIR daftar_world

LOKAL tombol_world
	PROLOG_SELESAI
	mov	[r14 + 8], eax
	lea	A1, [r14 + ISI]
	lea	A2, [rip + tombol]
	mov	A3, r14
	jmp	t_susun
AKHIR tombol_world

LOKAL jadi_heap
	PROLOG_SELESAI
	lea	r8, [r12 - 2]
	test	r8, r8
	js	2f
	shr	r8, 1
1:	mov	rcx, r8
	mov	r9, [r13 + r8 * 8]
	mov	r10, r12
	call	turun
	dec	r8
	jns	1b
2:	ret
AKHIR jadi_heap

LOKAL angkat
	PROLOG_SELESAI
	mov	r9, [r13 + r10 * 8]
	mov	rax, [r13]
	mov	[r13 + r10 * 8], rax
	xor	ecx, ecx
turun:	mov	r8, rcx
1:	lea	rax, [r10 - 1]
	shr	rax, 1
	lea	rdx, [rcx * 2 + 2]
	cmp	rcx, rax
	jae	2f
	mov	r11, [r13 + rdx * 8]
	mov	eax, [r11 + world_visitors]
	mov	r11, [r13 + rdx * 8 - 8]
	cmp	[r11 + world_visitors], eax
	setl	al
	movzx	eax, al
	sub	rdx, rax
	mov	r11, [r13 + rdx * 8]
	mov	[r13 + rcx * 8], r11
	mov	rcx, rdx
	jmp	1b
2:	cmp	rdx, r10
	jne	naik
	dec	rdx
	mov	r11, [r13 + rdx * 8]
	mov	[r13 + rcx * 8], r11
	mov	rcx, rdx
naik:	cmp	rcx, r8
	jbe	3f
	lea	rax, [rcx - 1]
	shr	rax, 1
	mov	r11, [r13 + rax * 8]
	mov	edx, [r11 + world_visitors]
	cmp	edx, [r9 + world_visitors]
	jle	3f
	mov	[r13 + rcx * 8], r11
	mov	rcx, rax
	jmp	naik
3:	mov	[r13 + rcx * 8], r9
	ret
AKHIR angkat

RESEP awal
	TEKS	"add_filter|\nadd_heading|`9World Terpopuler``<ROW2>|\nadd_floater|wotd_world|Ļ WOTD|0|0.5|3529161471\n"
	.byte	0
milikku:
	TEKS	"add_heading|`2World Milikku``<CR>|\n"
	.byte	0
terbaru:
	TEKS	"add_heading|`!Baru Dikunjungi``<CR>|\n"
	.byte	0
tombol:
	TEKS	"add_floater|"
	TEKS_STR	0
	TEKS	"|"
	ANGKA_I32	1
	TEKS	"|0.5|"
	ANGKA_U32	2
	TEKS	"\n"
RESEP_SELESAI
DAFTAR menu
	ARG_TETAP "OnRequestWorldSelectMenu"
	ARG_STR 1
	ARG_TETAP_I32 1
RESEP_SELESAI
KONSOL sapaan
	TEKS "Mau ke mana hari ini? (`2"
	ANGKA_I64 1
	TEKS "`` pemain online)"
RESEP_SELESAI
