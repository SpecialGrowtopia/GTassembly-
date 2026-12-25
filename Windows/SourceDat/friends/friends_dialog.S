#include "actions.inc"

#define SHOW show_friends_dialog
#define TEMAN 64
#define MINTA 88
#define ABAI 112
#define ISI 136
.macro AMBIL_DAFTAR f, letak
	lea	A1, [rsp + \letak]
	mov	A2d, [rbp + player_user_id]
	PANGGIL	\f
.endm
.macro DAFTAR_ISI letak, resep, kosong, online
	mov	r15d, \online
	lea	A3, [rip + \kosong]
	lea	A2, [rip + \resep]
	lea	A1, [rsp + \letak]
	call	daftar
.endm
MASUK SHOW, 168, r12, r13, r14, r15
	movzx	r13d, A2b
	call	d_pemain
	jz	9f
	AMBIL_DAFTAR social_get_friends, TEMAN
	AMBIL_DAFTAR social_get_pending_requests, MINTA
	xorps	xmm0, xmm0
	movups	[rsp + ABAI], xmm0
	test	r13d, r13d
	jz	1f
	AMBIL_DAFTAR social_get_ignored, ABAI
1:	lea	r12, [rsp + ISI]
	lea	rax, [r12 + STR_lokal]
	mov	[r12], rax
	mov	qword ptr [r12 + STR_panjang], 0
	mov	[T(2)], r12
	mov	rax, [rsp + TEMAN + VEC_akhir]
	sub	rax, [rsp + TEMAN]
	xor	edx, edx
	mov	ecx, social_social_entry_UKURAN
	div	rcx
	mov	[T(1)], rax
	mov	r15d, 1
	lea	A3, [rip + .Ltak_online]
	lea	A2, [rip + .Lonline]
	lea	rax, [rip + .Lonline_semua]
	test	r13d, r13d
	cmovnz	A2, rax
	lea	A1, [rsp + TEMAN]
	call	daftar
	mov	[T(0)], rax
	mov	rax, [rsp + MINTA]
	cmp	rax, [rsp + MINTA + VEC_akhir]
	je	2f
	lea	A2, [rip + .Ljudul_minta]
	call	tambah
	DAFTAR_ISI MINTA, .Lminta, .Ltak_online, 0
2:	test	r13d, r13d
	jz	3f
	lea	A2, [rip + .Ljudul_offline]
	call	tambah
	DAFTAR_ISI TEMAN, .Loffline, .Ltak_offline, 2
	lea	A2, [rip + .Ljudul_abai]
	call	tambah
	DAFTAR_ISI ABAI, .Labai, .Ltak_abai, 0
3:	KIRIM	.Lteman
	HAPUS	ISI
	lea	r12, [rsp + TEMAN]
	mov	r13d, 3
4:	mov	A1, r12
	mov	A2d, social_social_entry_UKURAN
	mov	A3d, social_social_entry_account_name
	call	d_hapus_daftar
	add	r12, 24
	dec	r13d
	jnz	4b
KELUAR SHOW, 168, r12, r13, r14, r15
LOKAL tambah
	PROLOG_SELESAI
	mov	A1, r12
	lea	A3, [T(0)]
	jmp	t_susun
AKHIR tambah
#define LOKASI 64
LOKAL daftar
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r13
	SIMPAN	r14
	RUANG	104
	PROLOG_SELESAI
	mov	r13, [A1]
	mov	r14, [A1 + VEC_akhir]
	mov	rbx, A2
	mov	[T(3)], A3
	xor	ebp, ebp
1:	cmp	r13, r14
	je	4f
	mov	A1d, [r13 + social_social_entry_uid]
	mov	[T(0)], A1d
	lea	rax, [r13 + social_social_entry_account_name]
	mov	[T(1)], rax
	add	r13, social_social_entry_UKURAN
	test	r15d, r15d
	jz	2f
	PANGGIL	social_find_online_player_by_uid
	cmp	rax, 1
	sbb	ecx, ecx
	add	ecx, r15d
	cmp	ecx, 1
	jne	1b
	cmp	r15d, 1
	jne	2f
	mov	A2, rax
	lea	A1, [rsp + LOKASI]
	mov	[T(2)], A1
	PANGGIL	social_location_of
2:	inc	ebp
	mov	A2, rbx
	call	.Lbaris
	cmp	r15d, 1
	jne	1b
	HAPUS	LOKASI
	jmp	1b
4:	test	ebp, ebp
	mov	A2, [T(3)]
	jnz	5f
	call	.Lbaris
5:	mov	eax, ebp
	LEPAS	104
	PULIH	r14
	PULIH	r13
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR daftar
LOKAL baris
.Lbaris:
	PROLOG_SELESAI
	mov	A1, r12
	lea	A3, [8 + T(0)]
	jmp	t_susun
AKHIR baris

.macro TOMBOL_UID id, nama
	TEKS "add_button|\id\()_"
	ANGKA_I32 0
	TEKS "|\nama "
	TEKS_STR 1
	TEKS "|noflags|0|0|\n"
.endm
.macro ONLINE
	TEKS "add_textbox|`w"
	TEKS_STR 1
	TEKS "`` (`2in "
	TEKS_STR 2
	TEKS "``)|left|\n"
.endm
.macro POTONG nama, isi:vararg
RESEP \nama
	TEKS \isi
RESEP_SELESAI
.endm
RESEP .Lonline
	ONLINE
RESEP_SELESAI
RESEP .Lonline_semua
	ONLINE
	TOMBOL_UID "remove", "Remove"
RESEP_SELESAI
RESEP .Lminta
	TEKS "add_textbox|`w"
	TEKS_STR 1
	TEKS "`` wants to be your friend.|left|\n"
	TOMBOL_UID "accept", "Accept"
	TOMBOL_UID "decline", "Decline"
RESEP_SELESAI
RESEP .Loffline
	TEKS "add_textbox|`o"
	TEKS_STR 1
	TEKS "`` (offline)|left|\n"
	TOMBOL_UID "remove", "Remove"
RESEP_SELESAI
RESEP .Labai
	TEKS "add_textbox|`4"
	TEKS_STR 1
	TEKS "`` (ignored)|left|\n"
	TOMBOL_UID "unignore", "Unignore"
RESEP_SELESAI
POTONG .Ltak_online, "add_textbox|`oNone of your friends are currently online.``|left|\n"
POTONG .Ltak_offline, "add_textbox|`oNo offline friends.``|left|\n"
POTONG .Ltak_abai, "add_textbox|`oNo ignored players.``|left|\n"
POTONG .Ljudul_minta, D_SPASI, "add_textbox|`wPending Friend Requests:``|left|\n"
POTONG .Ljudul_offline, D_SPASI, "add_textbox|`wOffline Friends:``|left|\n"
POTONG .Ljudul_abai, D_SPASI, "add_textbox|`wIgnored Players:``|left|\n"
DIALOG .Lteman
	TEKS D_WARNA, "add_label_with_icon|big|"
	ANGKA_I32 0
	TEKS " of "
	ANGKA_I64 1
	TEKS " `wFriends Online``|left|1366|\n", D_SPASI
	TEKS_STR 2
	TEKS D_SPASI, D_SPASI
	TOMBOL "friend_all", "Show offline and ignored too"
	TOMBOL "all_friends", "Edit Friends"
	TOMBOL "friends_options", "Friend Options"
	TOMBOL "back", "Back"
	TOMBOL "", "Close"
	TEKS "end_dialog|friends|||\n", D_KELUAR
RESEP_SELESAI

#define NAMA 48
.macro PASANGAN f
	mov	A1d, [rbp + player_user_id]
	mov	A2d, r12d
	PANGGIL	\f
	test	al, al
.endm
.macro KABARI resep
	call	nama
	KIRIM	\resep
	HAPUS	NAMA
.endm
MASUK friends_dialog, 88, r12, r13
	mov	r12, A2
	call	d_pemain
	jz	9f
	ISIAN	r12, "buttonClicked"
	mov	r12, rax
	mov	r13, rdx
	xor	edx, edx
1:	cmp	rdx, r13
	je	2f
	inc	rdx
	cmp	byte ptr [rax + rdx - 1], '_'
	jne	1b
2:	lea	r11, [rip + .Lawalan]
	jmp	d_pilih
.Laccept:
	call	nomor
	jz	9f
	PASANGAN social_has_pending_request
	jz	3f
	call	nama
	mov	A1, [rbx + ENetEvent_peer]
	mov	A2d, r12d
	lea	A3, [rsp + NAMA]
	PANGGIL	social_accept_request
	HAPUS	NAMA
	jmp	3f
.Ldecline:
	call	nomor
	jz	9f
	PASANGAN social_has_pending_request
	jz	3f
	PASANGAN social_decline_or_remove_friend
	jz	3f
	KABARI	.Lditolak
3:	xor	r13d, r13d
	jmp	8f
.Lremove:
	call	nomor
	jz	9f
	PASANGAN social_decline_or_remove_friend
	jz	.Lsemua
	KABARI	.Ldihapus
	jmp	.Lsemua
.Lunignore:
	call	nomor
	jz	9f
	PASANGAN social_remove_ignore
	jz	.Lsemua
	KABARI	.Llepas
.Lsemua:
	mov	r13d, 1
8:	mov	A1, rbx
	mov	A2d, r13d
	call	SHOW
	jmp	9f
.Lutuh:	mov	rdx, r13
	lea	r11, [rip + .Ltombol]
	jmp	d_pilih
.Lopsi:	mov	A1, rbx
	PANGGIL	missing_feature_reply
	jmp	9f
.Lback:	mov	A1, rbx
	KOSONG	A2
	PANGGIL	action_friends
.Llain:
KELUAR friends_dialog, 88, r12, r13
LOKAL nomor
	RUANG	40
	PROLOG_SELESAI
	lea	rax, [r12 + rdx]
	sub	r13, rdx
	mov	rdx, r13
	call	d_nomor
	mov	r12d, ecx
	test	ecx, ecx
	jz	1f
	JATAH	J_SOCIAL
1:	LEPAS_ZF 40
	ret
AKHIR nomor
LOKAL nama
	RUANG	40
	PROLOG_SELESAI
	lea	A1, [rsp + 48 + NAMA]
	mov	[48 + T(0)], A1
	mov	A2d, r12d
	PANGGIL	social_resolve_account_name_by_uid
	cmp	qword ptr [rsp + 48 + NAMA + STR_panjang], 0
	jne	1f
	mov	rax, [rsp + 48 + NAMA]
	mov	dword ptr [rax], 'P' | 'l' << 8 | 'a' << 16 | 'y' << 24
	mov	dword ptr [rax + 4], 'e' | 'r' << 8
	mov	byte ptr [rsp + 48 + NAMA + STR_panjang], 6
1:	LEPAS	40
	ret
AKHIR nama
TABEL .Lawalan
	CABANG .Laccept, "accept_"
	CABANG .Ldecline, "decline_"
	CABANG .Lremove, "remove_"
	CABANG .Lunignore, "unignore_"
	CABANG .Lutuh, ""
.Ltombol:
	CABANG .Lsemua, "friend_all"
	CABANG .Lsemua, "all_friends"
	CABANG .Lopsi, "friends_options"
	CABANG .Lback, "back"
	CABANG .Llain, ""
TABEL_TUTUP
.macro KABAR label, awal, akhir
KONSOL \label
	TEKS "`6>> \awal `$"
	TEKS_STR 0
	TEKS "``\akhir``"
RESEP_SELESAI
.endm
	KABAR	.Lditolak, "Declined friend request from", "."
	KABAR	.Ldihapus, "Removed", " from your friends list."
	KABAR	.Llepas, "You are no longer ignoring", "."
