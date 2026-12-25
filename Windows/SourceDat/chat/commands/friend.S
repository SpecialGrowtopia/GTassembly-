#include "actions.inc"

#define SUB 80
#define TARGET 96
#define NAMA 112
#define DAFTAR_TEMAN 144
#define NAMA_WORLD 168
#define UKURAN 200
MASUK command_friend_cmd, UKURAN, r12, r13
	call	d_pemain
	jz	9f
	call	d_argumen
	call	d_kata
	mov	[rsp + SUB], rcx
	mov	[rsp + SUB + 8], r8
	mov	r12, r8
	call	d_kata
	mov	[rsp + TARGET], rcx
	mov	[rsp + TARGET + 8], r8
	test	r12, r12
	jz	.Lcara_pakai
	JATAH	J_SOCIAL
	jz	9f
	mov	rax, [rsp + SUB]
	mov	rdx, r12
	KUNCI	r11, "list"
	call	d_sama_nocase
	je	.Ldaftar
	mov	rax, [rsp + TARGET]
	mov	rdx, [rsp + TARGET + 8]
	test	rdx, rdx
	jz	.Lcara_pakai
	lea	rcx, [rsp + NAMA]
	call	d_target
	mov	r12d, eax
	test	eax, eax
	jz	.Lhapus
	lea	rax, [rsp + NAMA]
	mov	[T(0)], rax
	mov	rax, [rsp + SUB]
	mov	rdx, [rsp + SUB + 8]
	mov	r13, [rbx + ENetEvent_peer]
	lea	r11, [rip + .Lpilihan]
	jmp	d_pilih_nocase
.Ladd:	JATAH	J_REQUEST
	jz	.Lhapus
	mov	A1, r13
	mov	A2d, r12d
	lea	A3, [rsp + NAMA]
	PANGGIL	social_request_friend
	jmp	.Lhapus
.Laccept:
	mov	A1, r13
	mov	A2d, r12d
	lea	A3, [rsp + NAMA]
	PANGGIL	social_accept_request
	test	al, al
	jnz	.Lhapus
.Ltak_ada_permintaan:
	lea	A2, [rip + .Ltak_diminta]
	jmp	.Lkabari
.Ldecline:
	mov	A1d, [rbp + player_user_id]
	mov	A2d, r12d
	PANGGIL	social_has_pending_request
	test	al, al
	jz	.Ltak_ada_permintaan
	call	.Lputuskan
	test	al, al
	jz	.Ltak_ada_permintaan
	lea	A2, [rip + .Lditolak]
	jmp	.Lkabari
.Lremove:
	call	.Lputuskan
	test	al, al
	lea	A2, [rip + .Lbukan_teman]
	lea	rcx, [rip + .Ldihapus]
	cmovnz	A2, rcx
	jmp	.Lkabari
.Lsalah:
	lea	A2, [rip + .Lcara]
.Lkabari:
	call	d_kirim
.Lhapus:
	HAPUS	NAMA
	jmp	9f
.Lcara_pakai:
	KIRIM	.Lcara
	jmp	9f

.Ldaftar:
	lea	A1, [rsp + DAFTAR_TEMAN]
	mov	A2d, [rbp + player_user_id]
	PANGGIL	social_get_friends
	call	.Lmulai_daftar
	jne	1f
	KIRIM	.Lbelum_ada
	jmp	4f
1:	mov	A1d, [r12 + social_social_entry_uid]
	PANGGIL	social_find_online_player_by_uid
	mov	[T(2)], r12
	add	qword ptr [T(2)], social_social_entry_account_name
	test	rax, rax
	jz	2f
	inc	r13d
	mov	A2, rax
	lea	A1, [rsp + NAMA_WORLD]
	mov	[T(3)], A1
	PANGGIL	social_location_of
	lea	A2, [rip + .Lonline]
	call	.Ltambah
	HAPUS	NAMA_WORLD
	jmp	3f
2:	lea	A2, [rip + .Loffline]
	call	.Ltambah
3:	call	.Lberikut
	jne	1b
	mov	[T(2)], r13
	KIRIM	.Lteman
4:	call	friend_selesai

	lea	A1, [rsp + DAFTAR_TEMAN]
	mov	A2d, [rbp + player_user_id]
	PANGGIL	social_get_pending_requests
	call	.Lmulai_daftar
	je	6f
5:	mov	[T(2)], r12
	add	qword ptr [T(2)], social_social_entry_account_name
	lea	A2, [rip + .Lnama]
	call	.Ltambah
	call	.Lberikut
	jne	5b
	KIRIM	.Lmenunggu
6:	call	friend_selesai
KELUAR command_friend_cmd, UKURAN, r12, r13

LOKAL friend_bagian
	PROLOG_SELESAI
.Lputuskan:
	mov	A1d, [rbp + player_user_id]
	mov	A2d, r12d
	LOMPAT	social_decline_or_remove_friend
.Lmulai_daftar:
	lea	rax, [rsp + 8 + NAMA + STR_lokal]
	mov	[rsp + 8 + NAMA], rax
	mov	qword ptr [rsp + 8 + NAMA + STR_panjang], 0
	mov	byte ptr [rax], 0
	lea	rax, [rsp + 8 + NAMA]
	mov	[8 + T(1)], rax
	mov	qword ptr [8 + T(4)], 0
	lea	rax, [rip + .Lpemisah]
	mov	[8 + T(5)], rax
	xor	r13d, r13d
	mov	r12, [rsp + 8 + DAFTAR_TEMAN]
	mov	rax, [rsp + 8 + DAFTAR_TEMAN + VEC_akhir]
	sub	rax, r12
	cqo
	mov	ecx, social_social_entry_UKURAN
	div	rcx
	mov	[8 + T(0)], rax
	test	rax, rax
	ret
.Ltambah:
	lea	A1, [rsp + 8 + NAMA]
	lea	A3, [8 + T(0)]
	jmp	t_susun
.Lberikut:
	add	r12, social_social_entry_UKURAN
	mov	qword ptr [8 + T(4)], 2
	cmp	r12, [rsp + 8 + DAFTAR_TEMAN + VEC_akhir]
	ret
AKHIR friend_bagian
LOKAL friend_selesai
	RUANG	40
	PROLOG_SELESAI
	HAPUS	(48 + NAMA)
	lea	A1, [rsp + 48 + DAFTAR_TEMAN]
	mov	A2d, social_social_entry_UKURAN
	mov	A3d, social_social_entry_account_name
	call	d_hapus_daftar
	LEPAS	40
	ret
AKHIR friend_selesai

TABEL .Lpilihan
	CABANG	.Ladd, "add"
	CABANG	.Laccept, "accept"
	CABANG	.Ldecline, "decline"
	CABANG	.Lremove, "remove"
	CABANG	.Lsalah, ""
TABEL_TUTUP
KONSOL .Lcara
	TEKS "`6>> Usage: /friend <add|accept|decline|remove|list> [name]``"
RESEP_SELESAI
KONSOL .Lbelum_ada
	TEKS "`6>> You have no friends yet. Use `/friend add <name>` to add someone!``"
RESEP_SELESAI
RESEP .Lonline
	TEKS_DARI 4
	TEKS "`2"
	TEKS_STR 2
	TEKS "`` (in "
	TEKS_STR 3
	TEKS ")"
RESEP_SELESAI
RESEP .Loffline
	TEKS_DARI 4
	TEKS "`o"
	TEKS_STR 2
	TEKS "`` (offline)"
RESEP_SELESAI
RESEP .Lnama
	TEKS_DARI 4
	TEKS_STR 2
RESEP_SELESAI
KONSOL .Lteman
	TEKS "`6>> Friends ("
	ANGKA_I32 2
	TEKS " of "
	ANGKA_I64 0
	TEKS " online): ``"
	TEKS_STR 1
RESEP_SELESAI
KONSOL .Lmenunggu
	TEKS "`6>> Pending requests ("
	ANGKA_I64 0
	TEKS "): ``"
	TEKS_STR 1
RESEP_SELESAI
.macro KABAR nama, awal, akhir
KONSOL \nama
	TEKS "\awal"
	TEKS_STR 0
	TEKS "\akhir"
RESEP_SELESAI
.endm
	KABAR	.Ltak_diminta, "`6>> No pending friend request from `$", "``.``"
	KABAR	.Lditolak, "`6>> Declined friend request from `$", "``.``"
	KABAR	.Ldihapus, "`6>> Removed `$", "`` from your friends list.``"
	KABAR	.Lbukan_teman, "`6>> `$", "`` is not on your friends list.``"
	.section TETAP
.Lpemisah:
	.ascii	", "
	.text
