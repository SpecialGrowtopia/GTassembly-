#include "database.inc"

#define LEAVE online_leave_world
#define CLOSE close_world
#define TERHUBUNG 5
#define DUNIA_TERAKHIR (player_recent_worlds + 6 * STR_UKURAN)

#define K_world 32
#define K_index 40
#define K_last 48
#define K_seen 56

	.data
	.p2align 3
	.globl	world_table, world_store_now
world_table:	.quad	world_table + PETA_satu, 1, 0, 0, 0x3f800000, 0, 0
	.quad	0, 0, 0
world_store_now:
	.quad	world_store_take
	.quad	world_store_put
versi:	.long	1
PETA by_uid
PETA by_account_name

	DATA_TETAP
sudah_terbuka:	.asciz	"world sudah terbuka"
gagal_dibuka:	.asciz	"World ini sedang tidak bisa dibuka. Coba lagi sebentar."
tidak_dikenal:	.asciz	"kegagalan tidak dikenal"
saat_keluar:	.ascii	"simpan saat keluar world"
saat_keluar_:
RESEP r_nama
	TEKS	"world "
	TEKS_STR 0
	TEKS	" tidak ditemukan lewat namanya"
	RESEP_SELESAI
RESEP r_visitors
	TEKS	"visitors "
	TEKS_STR 0
	TEKS	" tidak cocok"
	RESEP_SELESAI
RESEP r_urutan
	TEKS	"anggota "
	TEKS_STR 0
	TEKS	" tidak urut atau ganda"
	RESEP_SELESAI
RESEP r_anggota
	TEKS	"anggota "
	TEKS_STR 0
	TEKS	" tidak mengaku di sana"
	RESEP_SELESAI
RESEP r_netid
	TEKS	"netid "
	ANGKA_I32 0
	TEKS	" tidak cocok dengan world"
	RESEP_SELESAI
RESEP r_terakhir
	TEKS	"recent_worlds tidak menunjuk world sekarang"
	RESEP_SELESAI
RESEP r_uid
	TEKS	"uid "
	ANGKA_I32 0
	TEKS	" salah peer"
	RESEP_SELESAI
RESEP r_account_name
	TEKS	"growid "
	TEKS_STR 0
	TEKS	" salah peer"
	RESEP_SELESAI
RESEP r_dalam
	ANGKA_I64 0
	TEKS	" peer di world, "
	ANGKA_I64 1
	TEKS	" terdaftar"
	RESEP_SELESAI
RESEP r_uids
	ANGKA_I64 0
	TEKS	" uid online, "
	ANGKA_I64 1
	TEKS	" terdaftar"
	RESEP_SELESAI
RESEP r_account_names
	ANGKA_I64 0
	TEKS	" growid online, "
	ANGKA_I64 1
	TEKS	" terdaftar"
	RESEP_SELESAI

.macro BUKA_SV
	mov	rdx, [rcx]
	mov	rcx, [rcx + 8]
.endm

FUNGSI find_world
	PROLOG_SELESAI
	mov	A3, A2
	mov	A2, A1
	lea	A1, [rip + world_table]
	jmp	open_worlds_find
AKHIR find_world

FUNGSI open_worlds_find
	SIMPAN	rbx
	RUANG	48
	PROLOG_SELESAI
	mov	rbx, A1
	mov	rax, [rdx]
	mov	rdx, [rdx + 8]
	mov	[rsp + 32], rdx
	mov	[rsp + 40], rax
	lea	A1, [rsp + 32]
	call	c_sari
	mov	A1, rbx
	mov	A2, rax
	lea	A3, [rsp + 32]
	call	c_peta_cari
	test	rax, rax
	jz	1f
	mov	rax, [rax + SIMPUL_nilai]
1:	LEPAS	48
	PULIH	rbx
	ret
AKHIR open_worlds_find

FUNGSI open_worlds_add
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	mov	r13, [A2]
	lea	A1, [rbx + open_worlds_order]
	mov	A2d, 8
	call	t_ruang
	sub	qword ptr [rbx + open_worlds_order + VEC_akhir], 8
	lea	A1, [r13 + world_name]
	call	c_sari
	mov	A1, rbx
	mov	A2, rax
	lea	A3, [r13 + world_name]
	call	c_peta_tambah
	cmp	qword ptr [rax + SIMPUL_nilai], 0
	jne	1f
	mov	[rax + SIMPUL_nilai], r13
	mov	qword ptr [r12], 0
	mov	rax, [rbx + open_worlds_order + VEC_akhir]
	mov	[rax], r13
	add	qword ptr [rbx + open_worlds_order + VEC_akhir], 8
	mov	rax, r13
	INGAT
	LEPAS	32
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
	LANJUT
1:	lea	A1, [rip + sudah_terbuka]
	PANGGIL	_ZSt19__throw_logic_errorPKc
	nop
AKHIR open_worlds_add

FUNGSI open_worlds_remove
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	32
	PROLOG_SELESAI
	mov	r13, A1
	mov	rbx, A2
	mov	r12, A3
	mov	qword ptr [A1], 0
	lea	A1, [A3 + world_name]
	call	c_sari
	mov	A1, rbx
	mov	A2, rax
	lea	A3, [r12 + world_name]
	call	c_peta_cari
	test	rax, rax
	jz	3f
	cmp	[rax + SIMPUL_nilai], r12
	jne	3f
	mov	[r13], r12
	mov	A1, rbx
	mov	A2, rax
	call	c_peta_buang
	lea	A1, [rbx + open_worlds_order]
	mov	A2, r12
	call	cabut
3:	mov	rax, r13
	LEPAS	32
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR open_worlds_remove

LOKAL cabut
	PROLOG_SELESAI
	mov	r10, [A1]
	mov	r11, [A1 + VEC_akhir]
	mov	rax, r10
1:	cmp	rax, r11
	je	4f
	add	rax, 8
	cmp	[rax - 8], A2
	jne	1b
	jmp	3f
2:	mov	A2, [rax]
	mov	[rax - 8], A2
	add	rax, 8
3:	cmp	rax, r11
	jne	2b
	sub	r11, 8
	mov	[A1 + VEC_akhir], r11
4:	mov	rax, r11
	sub	rax, r10
	shr	rax, 3
	ret
AKHIR cabut

FUNGSI_JAGA open_world
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	48
	PROLOG_SELESAI
	mov	r12, A1
	mov	r13, A2
	test	A2, A2
	jz	1f
	mov	byte ptr [A2], 0
1:	call	c_cari_world
	test	rax, rax
	jnz	.Low_selesai
	lea	A1, [rsp + 32]
	mov	A2, r12
	call	[rip + world_store_now + world_store_hooks_take]
	mov	rbx, [rsp + 32]
	test	rbx, rbx
	jnz	3f
	mov	A1d, world_UKURAN
	PANGGIL	OPERATOR_NEW
	mov	rbx, rax
	mov	A1, rax
	mov	A2, r12
.Low1:	PANGGIL	world_init_2
.Low2:	mov	[rsp + 32], rbx
	test	r13, r13
	jz	3f
	mov	A1, rbx
	PANGGIL	world_never_stored
	mov	[r13], al
3:	cmp	qword ptr [rbx + world_name + STR_panjang], 0
	je	.Low_gagal
	mov	rax, [rbx + world_blocks]
	cmp	rax, [rbx + world_blocks + VEC_akhir]
	je	.Low_gagal
	lea	A1, [rbx + world_name]
	mov	A2, r12
	PANGGIL	STRING_ASSIGN
	mov	rax, [rbx + world_members]
	mov	[rbx + world_members + VEC_akhir], rax
	xor	eax, eax
	mov	[rbx + world_visitors], eax
	mov	[rbx + world_netid_counter], eax
	lea	A1, [rip + world_table]
	lea	A2, [rsp + 32]
	call	open_worlds_add
	nop
.Low_selesai:
	INGAT
	LEPAS	48
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
	LANJUT
.Low_gagal:
	lea	A1, [rip + gagal_dibuka]
	PANGGIL	_ZSt21__throw_runtime_errorPKc
	nop
.Low3:	mov	r12, rax
	mov	A1, rbx
	PANGGIL	OPERATOR_DELETE
	jmp	5f
.Low4:	mov	r12, rax
	mov	A1, [rsp + 32]
	call	c_hapus_dunia
5:	mov	A1, r12
	PANGGIL	_Unwind_Resume
	nop
.Low5:
TABEL_JAGA open_world
	LEWAT	open_world, open_world, .Low1
	JAGA	open_world, .Low1, .Low2, .Low3
	JAGA	open_world, .Low2, .Low3, .Low4
	LEWAT	open_world, .Low3, .Low5
TABEL_SELESAI open_world

FUNGSI_JAGA CLOSE
	SIMPAN	rbx
	RUANG	48
	PROLOG_SELESAI
	mov	rax, [A1 + world_members]
	cmp	rax, [A1 + world_members + VEC_akhir]
	jne	1f
	mov	A3, A1
	lea	A2, [rip + world_table]
	lea	A1, [rsp + 32]
	call	open_worlds_remove
	inc	dword ptr [rip + versi]
	cmp	qword ptr [rsp + 32], 0
	je	1f
	lea	A1, [rsp + 32]
.Lcw1:	call	[rip + world_store_now + world_store_hooks_put]
.Lcw2:	mov	A1, [rsp + 32]
	call	c_hapus_dunia
1:	INGAT
	LEPAS	48
	PULIH	rbx
	ret
	LANJUT
.Lcw3:	mov	rbx, rax
	mov	A1, [rsp + 32]
	call	c_hapus_dunia
	mov	A1, rbx
	PANGGIL	_Unwind_Resume
	nop
.Lcw4:
TABEL_JAGA CLOSE
	LEWAT	CLOSE, CLOSE, .Lcw1
	JAGA	CLOSE, .Lcw1, .Lcw2, .Lcw3
	LEWAT	CLOSE, .Lcw2, .Lcw4
TABEL_SELESAI CLOSE

FUNGSI close_all_worlds
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	jmp	3f
1:	mov	A1, [rax - 8]
	call	LEAVE
2:	mov	rax, [rbx + world_members + VEC_akhir]
	cmp	rax, [rbx + world_members]
	jne	1b
	mov	A1, rbx
	call	CLOSE
3:	mov	rax, [rip + world_table + open_worlds_order]
	cmp	rax, [rip + world_table + open_worlds_order + VEC_akhir]
	je	4f
	mov	rbx, [rax]
	jmp	2b
4:	LEPAS	32
	PULIH	rbx
	ret
AKHIR close_all_worlds

LOKAL simpul_account_name
	SIMPAN	rbx
	RUANG	64
	PROLOG_SELESAI
	mov	rbx, A3
	mov	A3, A2
	mov	A2, A1
	lea	A1, [rsp + 32]
	call	t_buat
	mov	rax, [rsp + 32]
	mov	rcx, [rsp + 32 + STR_panjang]
	jmp	2f
1:	movzx	edx, byte ptr [rax + rcx]
	sub	edx, 'A'
	cmp	edx, 26
	jae	2f
	or	byte ptr [rax + rcx], 32
2:	dec	rcx
	jns	1b
	lea	A1, [rsp + 32]
	call	c_sari
	lea	A1, [rip + by_account_name]
	mov	A2, rax
	lea	A3, [rsp + 32]
	call	rbx
	mov	rbx, rax
	lea	A1, [rsp + 32]
	call	t_hapus
	mov	rax, rbx
	LEPAS	64
	PULIH	rbx
	ret
AKHIR simpul_account_name

LOKAL cabut_nama
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	lea	A1, [rip + by_uid]
	mov	A2d, [r12 + player_user_id]
	xor	A3d, A3d
	call	c_peta_cari
	test	rax, rax
	jz	1f
	cmp	[rax + SIMPUL_nilai], rbx
	jne	1f
	lea	A1, [rip + by_uid]
	mov	A2, rax
	call	c_peta_buang
1:	mov	A1, [r12 + player_account_name]
	mov	A2, [r12 + player_account_name + STR_panjang]
	lea	A3, [rip + c_peta_cari]
	call	simpul_account_name
	test	rax, rax
	jz	2f
	cmp	[rax + SIMPUL_nilai], rbx
	jne	2f
	lea	A1, [rip + by_account_name]
	mov	A2, rax
	call	c_peta_buang
2:	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
AKHIR cabut_nama

FUNGSI online_login
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, [A1 + ENetPeer_data]
	mov	byte ptr [r12 + player_logged_in], 1
	mov	A2d, [r12 + player_user_id]
	test	A2d, A2d
	jle	1f
	lea	A1, [rip + by_uid]
	xor	A3d, A3d
	call	c_peta_tambah
	mov	[rax + SIMPUL_nilai], rbx
1:	mov	A2, [r12 + player_account_name + STR_panjang]
	test	A2, A2
	jz	2f
	mov	A1, [r12 + player_account_name]
	lea	A3, [rip + c_peta_tambah]
	call	simpul_account_name
	mov	[rax + SIMPUL_nilai], rbx
2:	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
AKHIR online_login

FUNGSI online_displace
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	call	LEAVE
	mov	A1, rbx
	mov	rbx, [rbx + ENetPeer_data]
	mov	A2, rbx
	call	cabut_nama
	mov	byte ptr [rbx + player_displaced], 1
	LEPAS	32
	PULIH	rbx
	ret
AKHIR online_displace

FUNGSI online_forget
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	rax, [A1 + ENetPeer_data]
	mov	r12, [rax + player_current_world]
	test	r12, r12
	jz	1f
	call	LEAVE
	mov	A1, r12
	call	CLOSE
1:	mov	A1, rbx
	mov	A2, [rbx + ENetPeer_data]
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	jmp	cabut_nama
AKHIR online_forget

FUNGSI online_enter_world
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	mov	rbp, [A1 + ENetPeer_data]
	call	LEAVE
	lea	A1, [r12 + world_members]
	mov	A2d, 8
	call	t_ruang
	mov	rdx, [r12 + world_members]
1:	cmp	rax, rdx
	je	2f
	mov	rcx, [rax - 8]
	cmp	rcx, rbx
	jb	2f
	mov	[rax], rcx
	sub	rax, 8
	jmp	1b
2:	mov	[rax], rbx
	mov	rax, [r12 + world_members + VEC_akhir]
	sub	rax, rdx
	shr	rax, 3
	mov	[r12 + world_visitors], eax
	inc	dword ptr [rip + versi]
	mov	[rbp + player_current_world], r12
	mov	eax, [r12 + world_netid_counter]
	inc	eax
	mov	[r12 + world_netid_counter], eax
	mov	[rbp + player_netid], eax

	add	r12, world_name
	lea	r13, [rbp + player_recent_worlds]
	add	rbp, DUNIA_TERAKHIR
3:	mov	A1, r13
	mov	A2, r12
	call	a_sama
	lea	r13, [r13 + STR_UKURAN]
	je	5f
	cmp	r13, rbp
	jne	3b
	lea	r13, [rbp - 5 * STR_UKURAN]
	jmp	5f
4:	lea	A1, [r13 - STR_UKURAN]
	mov	A2, r13
	PANGGIL	STRING_ASSIGN
	add	r13, STR_UKURAN
5:	cmp	r13, rbp
	jne	4b
	lea	A1, [rbp - STR_UKURAN]
	mov	A2, r12
	PANGGIL	STRING_ASSIGN
	LEPAS	40
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR online_enter_world

FUNGSI_JAGA simpan_keluar, 0
	RUANG	40
	PROLOG_SELESAI
.Lsk1:	PANGGIL	player_save_all
	nop
.Lsk2:	INGAT
	LEPAS	40
	ret
	LANJUT
.Lsk3:	mov	A1, rax
	PANGGIL	__cxa_begin_catch
	mov	A1, rax
	mov	rax, [rax]
	call	[rax + 16]
	mov	A1, rax
	call	catat_gagal
	PANGGIL	__cxa_end_catch
	nop
	jmp	.Lsk2
.Lsk4:
TABEL_JAGA simpan_keluar
	JAGA	simpan_keluar, simpan_keluar, .Lsk2, .Lsk3, 1
	LEWAT	simpan_keluar, .Lsk2, .Lsk4
TABEL_SELESAI simpan_keluar, _ZTISt9exception

LOKAL catat_gagal
	RUANG	56
	PROLOG_SELESAI
	mov	rdx, rcx
	mov	qword ptr [rsp + 32], saat_keluar_ - saat_keluar
	lea	rax, [rip + saat_keluar]
	mov	[rsp + 40], rax
	lea	rcx, [rsp + 32]
	PANGGIL	log_failure
	LEPAS	56
	ret
AKHIR catat_gagal

FUNGSI_JAGA LEAVE
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	32
	PROLOG_SELESAI
	mov	r12, A1
	mov	rbx, [A1 + ENetPeer_data]
	mov	r13, [rbx + player_current_world]
	test	r13, r13
	jz	1f
	cmp	byte ptr [rbx + player_logged_in], 0
	je	1f
	cmp	byte ptr [rbx + player_displaced], 0
	jne	1f
	cmp	byte ptr [rbx + player_dirty], 0
	je	1f
	mov	A1, rbx
.Llw1:	call	simpan_keluar
	nop
.Llw2:
1:	mov	dword ptr [rbx + player_netid], 0
	test	r13, r13
	jz	2f
	mov	qword ptr [rbx + player_current_world], 0
	lea	A1, [r13 + world_members]
	mov	A2, r12
	call	cabut
	mov	[r13 + world_visitors], eax
	inc	dword ptr [rip + versi]
2:	INGAT
	LEPAS	32
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
	LANJUT
.Llw3:	mov	A1, rax
	PANGGIL	__cxa_begin_catch
	lea	A1, [rip + tidak_dikenal]
	call	catat_gagal
	PANGGIL	__cxa_end_catch
	nop
	jmp	.Llw2
.Llw4:
TABEL_JAGA LEAVE
	LEWAT	LEAVE, LEAVE, .Llw1
	JAGA	LEAVE, .Llw1, .Llw2, .Llw3, 1
	LEWAT	LEAVE, .Llw2, .Llw4
TABEL_SELESAI LEAVE

FUNGSI online_find_session
	PROLOG_SELESAI
	mov	eax, A1d
	mov	r10, [rip + by_uid + PETA_banyak_ember]
	dec	r10
	mov	ecx, eax
	and	rcx, r10
	mov	r11, [rip + by_uid]
	mov	r11, [r11 + rcx * 8]
	test	r11, r11
	jz	2f
1:	mov	r11, [r11]
	test	r11, r11
	jz	2f
	mov	rcx, [r11 + SIMPUL_sari]
	cmp	rcx, rax
	je	3f
	xor	rcx, rax
	test	rcx, r10
	jz	1b
2:	xor	eax, eax
	ret
3:	mov	rax, [r11 + SIMPUL_nilai]
	ret
AKHIR online_find_session

.macro YANG_TERHUBUNG
	test	rax, rax
	jz	1f
	xor	ecx, ecx
	cmp	dword ptr [rax + ENetPeer_state], TERHUBUNG
	cmovne	rax, rcx
1:
.endm
FUNGSI online_find_uid
	RUANG	40
	PROLOG_SELESAI
	call	online_find_session
	YANG_TERHUBUNG
	LEPAS	40
	ret
AKHIR online_find_uid

FUNGSI online_find_account_name
	RUANG	40
	PROLOG_SELESAI
	BUKA_SV
	lea	A3, [rip + c_peta_cari]
	call	simpul_account_name
	test	rax, rax
	jz	2f
	mov	rax, [rax + SIMPUL_nilai]
	YANG_TERHUBUNG
2:	LEPAS	40
	ret
AKHIR online_find_account_name

FUNGSI online_member_cursor_init
	PROLOG_SELESAI
	xor	eax, eax
	mov	[A1 + K_world], rax
	mov	[A1 + K_index], rax
	mov	[A1 + K_last], rax
	mov	[A1 + K_seen], eax
	mov	r8, [rdx]
	mov	rdx, [rdx + 8]
	jmp	t_buat
AKHIR online_member_cursor_init
SAMA_DENGAN online_member_cursor_init_base, online_member_cursor_init

FUNGSI online_member_cursor_next
	PROLOG_SELESAI
	mov	eax, [rip + versi]
	cmp	[A1 + K_seen], eax
	jne	cari_ulang
	mov	r11, [A1 + K_world]
	xor	eax, eax
	test	r11, r11
	jz	3f
	mov	r8, [A1 + K_index]
	mov	r10, [r11 + world_members]
	mov	r11, [r11 + world_members + VEC_akhir]
	lea	r9, [r10 + r8 * 8]
1:	cmp	r9, r11
	jae	2f
	mov	r8, [r9]
	add	r9, 8
	mov	[A1 + K_last], r8
	cmp	dword ptr [r8 + ENetPeer_state], TERHUBUNG
	jne	1b
	mov	rax, r8
2:	sub	r9, r10
	shr	r9, 3
	mov	[A1 + K_index], r9
3:	ret
AKHIR online_member_cursor_next

LOKAL cari_ulang
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	[A1 + K_seen], eax
	call	c_cari_world
	mov	[rbx + K_world], rax
	xor	ecx, ecx
	test	rax, rax
	jz	2f
	mov	r8, [rax + world_members]
	mov	r9, [rax + world_members + VEC_akhir]
	sub	r9, r8
	shr	r9, 3
	mov	rax, [rbx + K_last]
1:	cmp	rcx, r9
	je	2f
	inc	rcx
	cmp	[r8 + rcx * 8 - 8], rax
	jbe	1b
	dec	rcx
2:	mov	[rbx + K_index], rcx
	mov	A1, rbx
	LEPAS	32
	PULIH	rbx
	jmp	online_member_cursor_next
AKHIR cari_ulang
