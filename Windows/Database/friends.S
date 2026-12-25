#include "macros.inc"
#include "offsets/friends.inc"

#define TEMAN 0
#define MASUK 1
#define KELUAR 2
#define ABAI 3

#define TERKIRIM 0
#define JADI_TEMAN 1
#define SUDAH_TEMAN 2
#define SUDAH_MINTA 3
#define DIABAIKAN 4
#define PENUH 5
#define DIA_PENUH 6
#define TIDAK_SAH 7

#define B_uid 8
#define B_n 12
#define B_ISI 28

#define EMBER 64
#define MAKS_NAMA 1024
#define MAKS_PESAN 256

#define EXECUTE database_link_execute
#define HSTMT statement_init
#define CARI_UID online_find_uid
#define CARI_NAMA online_find_account_name
#define KONSOL send_console_message

.macro IKATAN isi, jenis, besar=0, panjang=0
	.quad	\panjang
	.skip	BIND_buffer - 8
	.quad	\isi
	.skip	BIND_buffer_length - BIND_buffer - 8
	.long	\besar
	.skip	BIND_buffer_type - BIND_buffer_length - 4
	.long	\jenis
	.skip	BIND_UKURAN - BIND_buffer_type - 4
.endm
.macro SAH gagal
	mov	ebx, A1d
	mov	ebp, A2d
	xor	eax, eax
	test	ebx, ebx
	jle	\gagal
	test	ebp, ebp
	jle	\gagal
	cmp	ebx, ebp
	je	\gagal
.endm
.macro PASANG
	mov	eax, ebx
	mov	ecx, ebp
	cmp	eax, ecx
	cmovg	eax, ebp
	cmovg	ecx, ebx
	mov	[rip + p], eax
	mov	[rip + p + 4], ecx
.endm
.macro UBAH sql, n
	lea	A1, [rip + \sql]
	mov	A2d, \n
	mov	A3d, ebx
	mov	A4d, ebp
	call	ubah
.endm
.macro KABAR peer, resep
	mov	A1, \peer
	lea	A2, [rip + \resep]
	call	kabar
.endm

	.data
	.p2align 3
ikat_angka:	IKATAN	p, BIND_LONG
		IKATAN	p + 4, BIND_LONG
		IKATAN	p + 8, BIND_LONG
ikat_teks:	IKATAN	0, BIND_STRING
ikat_uid:	IKATAN	h_uid, BIND_LONG
ikat_nama:	IKATAN	h_nama, BIND_STRING, MAKS_NAMA, h_panjang
		IKATAN	h_jenis, BIND_LONG
	KALIMAT	k_buku, "SELECT r.uid, p.growid, r.jenis FROM (SELECT uid_b AS uid, IF(status = 1, 0, IF(requester_uid = uid_a, 2, 1)) AS jenis, IF(status = 1, 0, UNIX_TIMESTAMP(created_at)) AS waktu FROM friend_relation WHERE uid_a = ? AND status IN (0, 1) UNION ALL SELECT uid_a, IF(status = 1, 0, IF(requester_uid = uid_b, 2, 1)), IF(status = 1, 0, UNIX_TIMESTAMP(created_at)) FROM friend_relation WHERE uid_b = ? AND status IN (0, 1) UNION ALL SELECT target_uid, 3, 0 FROM peer_ignore WHERE uid = ?) r JOIN peer p ON p.uid = r.uid ORDER BY r.jenis, r.waktu, p.growid"
	KALIMAT	k_nama, "SELECT growid FROM peer WHERE uid = ? LIMIT 1"
	KALIMAT	k_uid, "SELECT uid FROM peer WHERE growid = ? LIMIT 1"
	KALIMAT	k_minta, "INSERT INTO friend_relation (uid_a, uid_b, status, requester_uid) VALUES (?, ?, 0, ?)"
	KALIMAT	k_terima, "UPDATE friend_relation SET status = 1 WHERE uid_a = ? AND uid_b = ? AND status = 0 AND requester_uid = ?"
	KALIMAT	k_putus, "DELETE FROM friend_relation WHERE uid_a = ? AND uid_b = ?"
	KALIMAT	k_abai, "INSERT IGNORE INTO peer_ignore (uid, target_uid) VALUES (?, ?)"
	KALIMAT	k_lepas, "DELETE FROM peer_ignore WHERE uid = ? AND target_uid = ?"
daftar_uid:	.quad	daftar_uid + STR_lokal, 0, 0, 0
daftar_nama:	.quad	daftar_nama + STR_lokal, 0, 0, 0

	.bss
	.p2align 4
n:		.skip	16
kosong:		.skip	B_ISI
p:		.skip	12
ember:		.skip	EMBER * 8
sisa:		.quad	0
tempat:		.skip	16
per:		.skip	statement_UKURAN
h_panjang:	.quad	0
h_uid:		.long	0
h_jenis:	.long	0
h_n:		.long	0
h_nama:		.skip	MAKS_NAMA
pesan:		.skip	MAKS_PESAN

RESEP r_kirim
	TEKS	"`6>> Friend request sent to `$"
	TEKS_STR 0
	TEKS	"``.``"
	.byte	0
RESEP r_minta
	TEKS	"`5>> `$"
	TEKS_STR 0
	TEKS	"`` sent you a friend request! Open your Social Portal or type `/friend accept "
	TEKS_STR 0
	TEKS	"`.``"
	.byte	0
RESEP r_jadi
	TEKS	"`2>> You and `$"
	TEKS_STR 0
	TEKS	"`` are now friends!``"
	.byte	0
RESEP r_sudah
	TEKS	"`6>> You are already friends with `$"
	TEKS_STR 0
	TEKS	"``.``"
	.byte	0
RESEP r_tunggu
	TEKS	"`6>> You already sent a friend request to `$"
	TEKS_STR 0
	TEKS	"``.``"
	.byte	0
RESEP r_tolak
	TEKS	"`6>> Unable to send a friend request to `$"
	TEKS_STR 0
	TEKS	"``.``"
	.byte	0
RESEP r_penuh
	TEKS	"`6>> Your friends list or your list of sent requests is full.``"
	.byte	0
RESEP r_batal
	TEKS	"`6>> Unable to send friend request.``"
	.byte	0
RESEP r_diri
	TEKS	"`6>> You cannot add yourself as a friend.``"
	.byte	0
RESEP r_terima
	TEKS	"`2>> You are now friends with `$"
	TEKS_STR 0
	TEKS	"``!``"
	.byte	0
RESEP r_diterima
	TEKS	"`2>> `$"
	TEKS_STR 0
	TEKS	"`` accepted your friend request!``"
	.byte	0
RESEP r_teman_penuh
	TEKS	"`6>> Your friends list is full.``"
	.byte	0
RESEP r_dia_penuh
	TEKS	"`6>> The friends list of `$"
	TEKS_STR 0
	TEKS	"`` is full.``"
	.byte	0
RESEP r_sendiri
	TEKS	"`6>> You can't send a private message to yourself.``"
	.byte	0
RESEP r_diabaikan
	TEKS	"`6>> `4SYSTEM``: Sorry! This player is ignoring you.``"
	.byte	0
RESEP r_mengabaikan
	TEKS	"`6>> You are ignoring `$"
	TEKS_STR 0
	TEKS	"``. Unignore them to send a message.``"
	.byte	0
RESEP r_ke
	TEKS	"CT:[MSG]_ `6>> (Sent to `$"
	TEKS_STR 0
	TEKS	"``)`` `$"
	TEKS_STR 1
	TEKS	"``"
	.byte	0
RESEP r_dari
	TEKS	"CT:[MSG]_ `6>> from (`$"
	TEKS_STR 0
	TEKS	"``)`` `$"
	TEKS_STR 1
	TEKS	"``"
	.byte	0
n_menu:	.ascii	"world menu"
	.p2align 2
jawaban:
	.long	r_kirim - jawaban, r_minta - jawaban
	.long	r_jadi - jawaban, r_jadi - jawaban
	.long	r_sudah - jawaban, 0
	.long	r_tunggu - jawaban, 0
	.long	r_tolak - jawaban, 0
	.long	r_penuh - jawaban, 0
	.long	r_tolak - jawaban, 0
	.long	r_batal - jawaban, 0
	.long	r_diri - jawaban, 0
	.text

LOKAL jalankan
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A2
	mov	r12, A3
	mov	A2, A1
	lea	A1, [rip + per]
	PANGGIL	HSTMT
	and	qword ptr [rip + h_panjang], 0
	lea	A1, [rip + per]
	mov	A2, rbx
	mov	A3, r12
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	jmp	t_tanya
AKHIR jalankan

LOKAL baris
	PROLOG_SELESAI
	and	qword ptr [rip + h_panjang], 0
	lea	A1, [rip + per]
	LOMPAT	statement_fetch
AKHIR baris

LOKAL tutup
	PROLOG_SELESAI
	lea	A1, [rip + per]
	LOMPAT	statement_destroy
AKHIR tutup

LOKAL muat
	SIMPAN	rbx
	SIMPAN	rbp
	RUANG	40
	PROLOG_SELESAI
	mov	ebx, A1d
	mov	[rip + p], ebx
	mov	[rip + p + 4], ebx
	mov	[rip + p + 8], ebx
	xor	eax, eax
	mov	[rip + daftar_uid + STR_panjang], rax
	mov	[rip + daftar_nama + STR_panjang], rax
	mov	[rip + n], rax
	mov	[rip + n + 8], rax
	lea	A1, [rip + k_buku]
	lea	A2, [rip + ikat_angka]
	lea	A3, [rip + ikat_uid]
	call	jalankan
	dec	eax
	js	8f
1:	jz	5f
	mov	eax, [rip + h_jenis]
	lea	rcx, [rip + n]
	inc	dword ptr [rcx + rax * 4]
	lea	A1, [rip + daftar_uid]
	lea	A2, [rip + h_uid]
	mov	A3d, 4
	PANGGIL	STRING_APPEND
	lea	r8, [rip + h_nama]
	mov	r9d, [rip + h_panjang]
	mov	ecx, MAKS_NAMA
	cmp	r9d, ecx
	cmova	r9d, ecx
	add	r9, r8
	mov	r10, r8
	xor	eax, eax
2:	cmp	r8, r9
	je	4f
	movzx	ecx, byte ptr [r8]
	inc	r8
	cmp	ecx, 0x20
	jb	2b
	cmp	ecx, 0x7f
	je	2b
	cmp	ecx, '|'
	je	2b
	cmp	ecx, '`'
	je	2b
	mov	[r10 + rax], cl
	inc	eax
	jmp	2b
4:	mov	[rip + h_n], eax
	lea	A1, [rip + daftar_nama]
	lea	A2, [rip + h_n]
	lea	A3, [rax + 4]
	PANGGIL	STRING_APPEND
	call	baris
	test	al, al
	jmp	1b
5:	mov	A1, [rip + per + statement_pStmt]
	PANGGIL	mysql_stmt_errno
	test	eax, eax
	jnz	8f
	mov	rbp, [rip + daftar_uid + STR_panjang]
	mov	rax, [rip + daftar_nama + STR_panjang]
	lea	A1, [rbp + rax + B_ISI + 16]
	PANGGIL	OPERATOR_NEW
	mov	[rax + B_uid], ebx
	mov	rbx, rax
	movaps	xmm0, [rip + n]
	movups	[rbx + B_n], xmm0
	lea	A1, [rbx + B_ISI]
	mov	A2, [rip + daftar_uid]
	mov	A3, rbp
	PANGGIL	memcpy
	lea	A1, [rbx + rbp + B_ISI]
	mov	A2, [rip + daftar_nama]
	mov	A3, [rip + daftar_nama + STR_panjang]
	PANGGIL	memcpy
	jmp	9f
8:	xor	ebx, ebx
9:	call	tutup
	mov	rax, rbx
	LEPAS	40
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR muat

LOKAL cabut
	PROLOG_SELESAI
	mov	r9d, A1d
	mov	eax, r9d
	and	eax, EMBER - 1
	lea	r8, [rip + ember]
	lea	r8, [r8 + rax * 8]
1:	mov	rax, [r8]
	test	rax, rax
	jz	2f
	cmp	[rax + B_uid], r9d
	mov	r10, r8
	mov	r8, rax
	jne	1b
	mov	r9, [rax]
	mov	[r10], r9
2:	ret
AKHIR cabut

LOKAL lupa
	RUANG	40
	PROLOG_SELESAI
	call	cabut
	mov	A1, rax
	LEPAS	40
	LOMPAT	OPERATOR_DELETE
AKHIR lupa

LOKAL sapu
	SIMPAN	rbx
	SIMPAN	rbp
	RUANG	40
	PROLOG_SELESAI
	mov	ebp, EMBER - 1
1:	lea	rbx, [rip + ember]
	lea	rbx, [rbx + rbp * 8]
2:	mov	rax, [rbx]
	test	rax, rax
	jz	4f
	mov	A1d, [rax + B_uid]
	PANGGIL	CARI_UID
	mov	A1, [rbx]
	test	rax, rax
	jz	3f
	mov	rbx, A1
	jmp	2b
3:	mov	rax, [A1]
	mov	[rbx], rax
	PANGGIL	OPERATOR_DELETE
	jmp	2b
4:	dec	ebp
	jns	1b
	LEPAS	40
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR sapu

LOKAL buku
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	RUANG	32
	PROLOG_SELESAI
	mov	ebx, A1d
	test	ebx, ebx
	jle	4f
	PANGGIL	CARI_UID
	mov	rbp, rax
	mov	A1d, ebx
	call	cabut
	mov	r12, rax
	test	rax, rax
	jnz	1f
	mov	A1d, ebx
	call	muat
	mov	r12, rax
	test	rax, rax
	jz	4f
	test	rbp, rbp
	jz	2f
	call	sapu
1:	test	rbp, rbp
	jz	2f
	lea	rcx, [rip + ember]
	and	ebx, EMBER - 1
	mov	rdx, [rcx + rbx * 8]
	mov	[r12], rdx
	mov	[rcx + rbx * 8], r12
	jmp	3f
2:	mov	A1, [rip + sisa]
	mov	[rip + sisa], r12
	PANGGIL	OPERATOR_DELETE
3:	mov	rax, r12
	jmp	5f
4:	lea	rax, [rip + kosong]
5:	LEPAS	32
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR buku

LOKAL tinjau
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	ebx, A2d
	call	buku
	movups	xmm0, [rax + B_n]
	movaps	[rip + n], xmm0
	lea	r8, [rax + B_ISI]
	lea	r9, [rip + n]
	movd	xmm1, ebx
	pshufd	xmm1, xmm1, 0
	xor	eax, eax
	xor	edx, edx
1:	mov	ecx, [r9 + rdx * 4]
	lea	r10, [r8 + rcx * 4]
2:	cmp	r8, r10
	jae	3f
	movups	xmm0, [r8]
	pcmpeqd	xmm0, xmm1
	movmskps ecx, xmm0
	add	r8, 16
	test	ecx, ecx
	jz	2b
	bsf	ecx, ecx
	lea	rcx, [r8 + rcx * 4 - 16]
	cmp	rcx, r10
	jae	3f
	bts	eax, edx
3:	mov	r8, r10
	inc	edx
	cmp	edx, 4
	jne	1b
	LEPAS	32
	PULIH	rbx
	ret
AKHIR tinjau

.macro TERMASUK nama, jenis
FUNGSI \nama
	RUANG	40
	PROLOG_SELESAI
	call	tinjau
	.if \jenis
	shr	eax, \jenis
	.endif
	and	eax, 1
	LEPAS	40
	ret
AKHIR \nama
.endm
	TERMASUK social_has_pending_request, MASUK
	TERMASUK social_is_ignoring, ABAI

LOKAL daftar
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12d, A3d
	mov	A1d, A2d
	call	buku
	mov	rbp, rax
	xor	eax, eax
	mov	[rbx], rax
	mov	[rbx + VEC_akhir], rax
	mov	[rbx + VEC_ujung], rax
	lea	r13, [rbp + B_ISI]
	mov	eax, [rbp + B_n]
	add	eax, [rbp + B_n + 4]
	add	eax, [rbp + B_n + 8]
	add	eax, [rbp + B_n + 12]
	lea	r14, [r13 + rax * 4]
	xor	ecx, ecx
	jmp	3f
1:	mov	eax, [r14]
	lea	r14, [r14 + rax + 4]
	add	r13, 4
2:	sub	edx, 1
	jae	1b
	inc	ecx
3:	mov	edx, [rbp + B_n + rcx * 4]
	cmp	ecx, r12d
	jne	2b
	mov	ebp, edx
	test	ebp, ebp
	jz	5f
	imul	r12d, ebp, S_UKURAN
	mov	A1d, r12d
	PANGGIL	OPERATOR_NEW
	mov	[rbx], rax
	add	r12, rax
	mov	[rbx + VEC_ujung], r12
	mov	r12, rax
4:	mov	eax, [r13]
	add	r13, 4
	mov	[r12], eax
	mov	eax, [r14]
	lea	A1, [r12 + S_account_name]
	lea	A2, [r14 + 4]
	mov	A3d, eax
	lea	r14, [r14 + rax + 4]
	cmp	eax, 15
	ja	6f
	movups	xmm0, [A2]
	lea	r10, [A1 + STR_lokal]
	mov	[A1], r10
	mov	[A1 + STR_panjang], rax
	movups	[r10], xmm0
	mov	byte ptr [r10 + rax], 0
7:	add	r12, S_UKURAN
	mov	[rbx + VEC_akhir], r12
	dec	ebp
	jnz	4b
5:	mov	rax, rbx
	INGAT
	LEPAS	32
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
	LANJUT
6:	call	t_buat
	jmp	7b
AKHIR daftar

.macro DAFTAR nama, jenis
FUNGSI \nama
	PROLOG_SELESAI
	mov	A3d, \jenis
	jmp	daftar
AKHIR \nama
.endm
	DAFTAR	social_get_friends, TEMAN
	DAFTAR	social_get_pending_requests, MASUK
	DAFTAR	social_get_ignored, ABAI

FUNGSI social_find_online_player_by_uid
	PROLOG_SELESAI
	LOMPAT	CARI_UID
AKHIR social_find_online_player_by_uid

LOKAL nama_uid
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	ebx, A1d
	xor	edx, edx
	test	ebx, ebx
	jle	3f
	PANGGIL	CARI_UID
	test	rax, rax
	jz	1f
	mov	rax, [rax + P_data]
	mov	rdx, [rax + player_account_name + STR_panjang]
	mov	rax, [rax + player_account_name]
	jmp	3f
1:	mov	[rip + p], ebx
	lea	A1, [rip + k_nama]
	lea	A2, [rip + ikat_angka]
	lea	A3, [rip + ikat_nama]
	call	jalankan
	shr	eax, 1
	neg	eax
	mov	ebx, eax
	call	tutup
	mov	edx, [rip + h_panjang]
	mov	eax, MAKS_NAMA
	cmp	edx, eax
	cmova	edx, eax
	and	edx, ebx
	lea	rax, [rip + h_nama]
3:	LEPAS	32
	PULIH	rbx
	ret
AKHIR nama_uid

FUNGSI social_resolve_account_name_by_uid
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	A1d, A2d
	call	nama_uid
	mov	A3, rdx
	mov	A2, rax
	mov	A1, rbx
	call	t_buat
	mov	rax, rbx
	LEPAS	32
	PULIH	rbx
	ret
AKHIR social_resolve_account_name_by_uid

FUNGSI social_resolve_uid_by_account_name
	SIMPAN	rbx
	RUANG	48
	PROLOG_SELESAI
	mov	rbx, A1
	xor	eax, eax
	cmp	[rbx + STR_panjang], rax
	je	3f
	movups	xmm0, [rbx]
	shufps	xmm0, xmm0, 0x4e
	movaps	[rsp + 32], xmm0
	lea	rcx, [rsp + 32]
	PANGGIL	CARI_NAMA
	test	rax, rax
	jz	1f
	mov	rax, [rax + P_data]
	mov	eax, [rax + player_user_id]
	test	eax, eax
	jg	3f
1:	mov	rax, [rbx]
	mov	[rip + ikat_teks + BIND_buffer], rax
	mov	eax, [rbx + STR_panjang]
	mov	[rip + ikat_teks + BIND_buffer_length], eax
	lea	A1, [rip + k_uid]
	lea	A2, [rip + ikat_teks]
	lea	A3, [rip + ikat_uid]
	call	jalankan
	shr	eax, 1
	neg	eax
	mov	ebx, eax
	call	tutup
	mov	eax, [rip + h_uid]
	and	eax, ebx
3:	LEPAS	48
	PULIH	rbx
	ret
AKHIR social_resolve_uid_by_account_name

LOKAL ubah
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	RUANG	32
	PROLOG_SELESAI
	mov	ebx, A3d
	mov	ebp, A4d
	mov	r10, A1
	mov	r11d, A2d
	LETAK	rax, database_now
	mov	r12, [rax + database_login_conn]
	mov	A1, r12
	mov	A2, r10
	lea	A3, [rip + ikat_angka]
	mov	A4d, r11d
	PANGGIL	EXECUTE
	movzx	eax, al
	cmp	qword ptr [r12 + database_link_affected], 0
	cmove	eax, [rip + kosong]
	mov	r12d, eax
	mov	A1d, ebx
	call	lupa
	mov	A1d, ebp
	call	lupa
	mov	eax, r12d
	LEPAS	32
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR ubah

FUNGSI social_send_friend_request
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	RUANG	40
	PROLOG_SELESAI
	SAH	7f
	call	tinjau
	mov	r12d, eax
	mov	r13, [rip + n]
	cmp	dword ptr [rip + n + 4 * KELUAR], MAKS_TUNGGU
	jae	1f
	cmp	r13d, MAKS_TEMAN
1:	setae	r13b
	mov	A1d, ebp
	mov	A2d, ebx
	call	tinjau
	or	eax, r12d
	mov	ecx, DIABAIKAN
	test	al, 1 << ABAI
	jnz	8f
	mov	ecx, SUDAH_TEMAN
	test	r12b, 1 << TEMAN
	jnz	8f
	mov	ecx, SUDAH_MINTA
	test	r12b, 1 << KELUAR
	jnz	8f
	mov	A1d, ebx
	mov	A2d, ebp
	test	r12b, 1 << MASUK
	jnz	9f
	mov	ecx, PENUH
	test	r13b, r13b
	jnz	8f
	mov	ecx, DIA_PENUH
	cmp	dword ptr [rip + n + 4 * TEMAN], MAKS_TEMAN
	jae	8f
	cmp	dword ptr [rip + n + 4 * MASUK], MAKS_TUNGGU
	jae	8f
	mov	A1d, ebp
	call	nama_uid
	test	edx, edx
	jz	7f
	PASANG
	mov	[rip + p + 8], ebx
	UBAH	k_minta, 3
	xor	ecx, ecx
	test	eax, eax
	jnz	8f
7:	mov	ecx, TIDAK_SAH
8:	mov	eax, ecx
	INGAT
	LEPAS	40
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
	LANJUT
9:	LEPAS	40
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	LOMPAT	social_accept_friend
AKHIR social_send_friend_request

FUNGSI social_accept_friend
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	RUANG	32
	PROLOG_SELESAI
	mov	ebx, A1d
	mov	ebp, A2d
	mov	r12d, TIDAK_SAH
	call	tinjau
	test	al, 1 << MASUK
	jz	1f
	mov	r12d, PENUH
	cmp	dword ptr [rip + n], MAKS_TEMAN
	jae	1f
	mov	A1d, ebp
	mov	A2d, ebx
	call	tinjau
	mov	r12d, DIA_PENUH
	cmp	dword ptr [rip + n], MAKS_TEMAN
	jae	1f
	PASANG
	mov	[rip + p + 8], ebp
	UBAH	k_terima, 3
	mov	r12d, TIDAK_SAH
	mov	ecx, JADI_TEMAN
	test	eax, eax
	cmovnz	r12d, ecx
1:	mov	eax, r12d
	LEPAS	32
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR social_accept_friend

FUNGSI social_decline_or_remove_friend
	SIMPAN	rbx
	SIMPAN	rbp
	RUANG	40
	PROLOG_SELESAI
	SAH	1f
	call	tinjau
	and	eax, 1 << TEMAN | 1 << MASUK | 1 << KELUAR
	jz	1f
	PASANG
	UBAH	k_putus, 2
1:	LEPAS	40
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR social_decline_or_remove_friend

FUNGSI social_set_ignore
	SIMPAN	rbx
	SIMPAN	rbp
	RUANG	40
	PROLOG_SELESAI
	SAH	2f
	call	tinjau
	test	al, 1 << ABAI
	jnz	1f
	cmp	dword ptr [rip + n + 4 * ABAI], MAKS_ABAI
	jae	1f
	mov	A1d, ebp
	call	nama_uid
	test	edx, edx
	jz	1f
	mov	[rip + p], ebx
	mov	[rip + p + 4], ebp
	UBAH	k_abai, 2
	jmp	2f
1:	xor	eax, eax
2:	LEPAS	40
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR social_set_ignore

FUNGSI social_remove_ignore
	SIMPAN	rbx
	SIMPAN	rbp
	RUANG	40
	PROLOG_SELESAI
	mov	ebx, A1d
	mov	ebp, A2d
	call	tinjau
	and	eax, 1 << ABAI
	jz	1f
	mov	[rip + p], ebx
	mov	[rip + p + 4], ebp
	UBAH	k_lepas, 2
1:	LEPAS	40
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR social_remove_ignore

FUNGSI social_location_of
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r9, [A2 + P_data]
	mov	A3, [r9 + player_my_worlds - STR_UKURAN + STR_panjang]
	mov	A2, [r9 + player_my_worlds - STR_UKURAN]
	test	A3, A3
	jz	1f
	cmp	dword ptr [r9 + player_netid], 0
	jne	2f
1:	lea	A2, [rip + n_menu]
	mov	A3d, 10
2:	call	t_buat
	mov	rax, rbx
	LEPAS	32
	PULIH	rbx
	ret
AKHIR social_location_of

LOKAL kabar
	SIMPAN	rbx
	RUANG	64
	PROLOG_SELESAI
	mov	rbx, A1
	lea	A1, [rsp + 32]
	lea	A3, [rip + tempat]
	call	t_susun_baru
	mov	A1, rbx
	lea	A2, [rsp + 32]
	xor	A3d, A3d
	xor	A4d, A4d
	PANGGIL	KONSOL
	lea	A1, [rsp + 32]
	call	t_hapus
	LEPAS	64
	PULIH	rbx
	ret
AKHIR kabar

FUNGSI social_request_friend
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	32
	PROLOG_SELESAI
	mov	r13, A1
	mov	ebp, A2d
	mov	[rip + tempat], A3
	mov	rbx, [A1 + P_data]
	mov	A1d, ebp
	PANGGIL	CARI_UID
	mov	r14, rax
	mov	A1d, [rbx + player_user_id]
	mov	A2d, ebp
	call	social_send_friend_request
	cmp	eax, TIDAK_SAH
	jne	1f
	cmp	ebp, [rbx + player_user_id]
	jne	1f
	inc	eax
1:	lea	r8, [rip + jawaban]
	lea	r12, [r8 + rax * 8]
	movsxd	A2, dword ptr [r12]
	add	A2, r8
	mov	A1, r13
	call	kabar
	movsxd	A2, dword ptr [r12 + 4]
	test	r14, r14
	jz	2f
	test	A2, A2
	jz	2f
	lea	rax, [rip + jawaban]
	add	A2, rax
	lea	rax, [rbx + player_account_name]
	mov	[rip + tempat], rax
	mov	A1, r14
	call	kabar
2:	LEPAS	32
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR social_request_friend

FUNGSI social_accept_request
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	ebp, A2d
	mov	[rip + tempat], A3
	mov	r12, [A1 + P_data]
	mov	A1d, [r12 + player_user_id]
	call	social_accept_friend
	mov	A1, rbx
	cmp	eax, JADI_TEMAN
	je	1f
	lea	A2, [rip + r_teman_penuh]
	cmp	eax, PENUH
	je	2f
	lea	A2, [rip + r_dia_penuh]
	cmp	eax, DIA_PENUH
	je	2f
	xor	eax, eax
	jmp	4f
1:	lea	A2, [rip + r_terima]
	call	kabar
	mov	A1d, ebp
	PANGGIL	CARI_UID
	test	rax, rax
	jz	3f
	mov	A1, rax
	lea	rax, [r12 + player_account_name]
	mov	[rip + tempat], rax
	lea	A2, [rip + r_diterima]
2:	call	kabar
3:	mov	eax, 1
4:	LEPAS	32
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR social_accept_request

LOKAL rapikan
	PROLOG_SELESAI
	lea	r9, [A1 + A2]
	mov	r8, A1
	lea	r10, [rip + pesan]
	xor	eax, eax
1:	cmp	r8, r9
	je	3f
	cmp	eax, MAKS_PESAN
	je	3f
	movzx	ecx, byte ptr [r8]
	inc	r8
	cmp	ecx, 0x20
	jb	1b
	cmp	ecx, 0x7f
	je	1b
	cmp	ecx, '|'
	je	1b
	cmp	ecx, '`'
	jne	2f
	cmp	r8, r9
	je	3f
	movzx	edx, byte ptr [r8]
	lea	r11d, [rdx - 0x21]
	cmp	r11d, 0x7f - 0x21
	jae	1b
	cmp	edx, '|'
	je	1b
	cmp	eax, MAKS_PESAN - 2
	ja	3f
	mov	[r10 + rax], cl
	inc	eax
	inc	r8
	mov	ecx, edx
2:	mov	[r10 + rax], cl
	inc	eax
	jmp	1b
3:	ret
AKHIR rapikan

FUNGSI social_send_private_message
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	RUANG	72
	PROLOG_SELESAI
	mov	rbx, [A1 + E_player]
	mov	rbp, A2
	test	rbx, rbx
	jz	8f
	mov	r12, [rbx + P_data]
	test	r12, r12
	jz	8f
	test	rbp, rbp
	jz	8f
	mov	r13, [rbp + P_data]
	test	r13, r13
	jz	8f
	cmp	byte ptr [r12 + player_logged_in], 0
	je	8f
	cmp	byte ptr [r13 + player_logged_in], 0
	je	8f
	mov	rax, [A3]
	mov	A2, [A3 + STR_panjang]
	mov	A1, rax
	call	rapikan
	test	eax, eax
	jz	8f
	mov	[rsp + 32], eax

	mov	A1d, [r13 + player_user_id]
	mov	A2d, [r12 + player_user_id]
	lea	r10, [rip + r_sendiri]
	cmp	A1d, A2d
	je	7f
	call	social_is_ignoring
	lea	r10, [rip + r_diabaikan]
	test	eax, eax
	jnz	7f
	lea	rax, [r13 + player_account_name]
	mov	[rip + tempat], rax
	mov	A1d, [r12 + player_user_id]
	mov	A2d, [r13 + player_user_id]
	call	social_is_ignoring
	lea	r10, [rip + r_mengabaikan]
	test	eax, eax
	jnz	7f

	mov	A1, rbx
	mov	A2d, JATAH_PESAN
	PANGGIL	limits_allow
	test	al, al
	jz	8f
	mov	A3d, [rsp + 32]
	lea	A1, [rsp + 32]
	lea	A2, [rip + pesan]
	call	t_buat
	mov	A1, rbx
	lea	A2, [rsp + 32]
	PANGGIL	duct_tape_muffle
	lea	rax, [rsp + 32]
	mov	[rip + tempat + 8], rax
	KABAR	rbx, r_ke
	lea	rax, [r12 + player_account_name]
	mov	[rip + tempat], rax
	KABAR	rbp, r_dari
	lea	A1, [rsp + 32]
	call	t_hapus
	mov	eax, 1
	jmp	9f
7:	mov	A1, rbx
	mov	A2, r10
	call	kabar
8:	xor	eax, eax
9:	LEPAS	72
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR social_send_private_message
