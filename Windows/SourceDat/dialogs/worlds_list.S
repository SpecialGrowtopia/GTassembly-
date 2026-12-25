#include "actions.inc"

#define TABS 3
#define TAB_NAMA "myWorldsUiTab_"
#define ISI 56

MASUK show_worlds_list, 104, r12, r13
	mov	r12d, A2d
	mov	rbp, [rbx + ENetEvent_peer]
	mov	rbp, [rbp + ENetPeer_data]
	mov	dword ptr [T(0)], '0' | '0' << 8 | '0' << 16
	mov	byte ptr [T(0) + r12], '1'
	movzx	eax, byte ptr [T(0) + 1]
	mov	[T(1)], eax
	movzx	eax, byte ptr [T(0) + 2]
	mov	[T(2)], eax
	lea	A1, [rsp + ISI]
	lea	A2, [rip + .Lawal]
	lea	A3, [T(0)]
	call	t_susun_baru
	lea	A2, [rip + .Lhome]
	dec	r12d
	jz	3f
	lea	A2, [rip + .Lfavorit]
	jns	3f
	lea	A2, [rip + .Lterkunci]
	call	tambah
	mov	r13, [rbp + player_my_worlds]
1:	cmp	r13, [rbp + player_my_worlds + VEC_akhir]
	je	4f
	cmp	qword ptr [r13 + STR_panjang], 0
	je	2f
	mov	[T(0)], r13
	lea	A2, [rip + .Lworld]
	call	tambah
2:	add	r13, STR_UKURAN
	jmp	1b
3:	call	tambah
4:	lea	rax, [rsp + ISI]
	mov	[T(0)], rax
	KIRIM	.Ldaftar
	HAPUS	ISI
KELUAR show_worlds_list, 104, r12, r13
LOKAL tambah
	PROLOG_SELESAI
	lea	A1, [rsp + 8 + ISI]
	lea	A3, [T(1)]
	jmp	t_susun
AKHIR tambah
.macro TAB k, sesudah:vararg
	TEKS "add_custom_button|", TAB_NAMA, "\k|image:interface/large/btn_tabs2.rttex;image_size:228,92;frame:"
	HURUF \k
	TEKS ",\k;width:0.15;|\n", \sesudah
.endm
RESEP .Lawal
	TEKS D_WARNA, "start_custom_tabs|\n"
	TAB 0, ""
	TAB 1, ""
	TAB 2, "end_custom_tabs|\n"
RESEP_SELESAI
RESEP .Lterkunci
	TEKS "add_label|big|Locked Worlds|left|0|\n", D_SPASI, "add_textbox|Place a World Lock in a world to lock it. Break your World Lock to unlock a world.|left|\n", D_SPASI
RESEP_SELESAI
RESEP .Lworld
	TEKS "add_button|"
	TEKS_STR 0
	TEKS "|"
	TEKS_STR 0
	TEKS "|noflags|0|0|\n"
RESEP_SELESAI
.macro BELUM_ADA nama, judul
RESEP \nama
	TEKS "add_label|big|\judul|left|0|\n", D_SPASI, "add_textbox|Fitur ini belum tersedia di server ini.|left|\n"
RESEP_SELESAI
.endm
BELUM_ADA .Lhome, "Home World"
BELUM_ADA .Lfavorit, "Favorite Worlds"
DIALOG .Ldaftar
	TEKS_STR 0
	TEKS D_SPASI, "end_dialog|worlds_list||Back|\n", D_KELUAR
RESEP_SELESAI

#define NAMA 48
MASUK worlds_list, 80, r12
	mov	rbp, [rbx + ENetEvent_peer]
	mov	rbp, [rbp + ENetPeer_data]
	ISIAN	A2, "buttonClicked"
	test	rdx, rdx
	jz	9f
	mov	[T(0)], rdx
	mov	[T(1)], rax
	mov	r9, rdx
	sub	r9, 14
	jb	1f
	mov	edx, 14
	KUNCI	r11, TAB_NAMA
	call	d_sama
	jne	1f
	add	rax, 14
	mov	rdx, r9
	xor	r8d, r8d
	mov	r9d, TABS - 1
	call	d_angka
	jne	9f
	mov	A2d, ecx
	mov	A1, rbx
	call	show_worlds_list
	jmp	9f
1:	mov	rdx, [T(0)]
	mov	r12, [rbp + player_my_worlds]
2:	cmp	r12, [rbp + player_my_worlds + VEC_akhir]
	je	9f
	mov	r11, r12
	add	r12, STR_UKURAN
	call	d_sama_teks
	jne	2b
	mov	r11, [rbp + player_current_world]
	test	r11, r11
	jz	3f
	call	d_sama_teks
	jne	3f
	KIRIM	.Lsudah
	jmp	9f
3:	JATAH	J_WARP
	jz	9f
	mov	rdx, [T(0)]
	mov	rax, [T(1)]
	lea	rcx, [rsp + NAMA]
	call	d_buat
	mov	A1, rbx
	lea	A2, [rsp + NAMA]
	call	warp_to
	HAPUS	NAMA
KELUAR worlds_list, 80, r12
KONSOL .Lsudah
	TEKS "`oKamu sudah berada di `w"
	TEKS_DARI 0
	TEKS "``.``"
RESEP_SELESAI
