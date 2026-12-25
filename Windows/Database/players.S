#include "database.inc"

#define ROW_uid 0
#define ROW_level 4
#define ROW_xp 8
#define ROW_skin 12
#define ROW_created 16
#define ROW_gems 24
#define ROW_wl 32
#define ROW_id 36
#define ROW_panjang 40
#define ROW_angka 64
#define ROW_account_name 64
#define ROW_password 96
#define ROW_inventory 128
#define ROW_mana 152
#define ROW_jenis 160
#define ROW_a 168
#define ROW_b 176
#define ROW_UKURAN 192

#define TIDAK_ADA 1
#define PASSWORD_SALAH 2
#define SUDAH_ADA 3
#define GALAT 4
#define ER_DUP_ENTRY 1062
#define PALING_BESAR (6 + 32767 * 4)

#define SIMPAN_SEMUA player_save_all
#define PILIH_SEMUA player_load_all

SQL sql_uid, "SELECT uid, growid, password, UNIX_TIMESTAMP(created_at), gems, wl_storage, level, xp, skin_color, inventory FROM peer WHERE uid = ? LIMIT 1"
SQL sql_account_name, "SELECT uid, growid, password, UNIX_TIMESTAMP(created_at), gems, wl_storage, level, xp, skin_color, inventory FROM peer WHERE growid = ? LIMIT 1"
SQL sql_daftar, "INSERT INTO peer (growid, password, inventory) VALUES (?, ?, ?)"
SQL sql_simpan, "UPDATE peer SET inventory = ?, gems = ?, level = ?, xp = ?, wl_storage = ?, skin_color = ? WHERE uid = ?"
SQL peer, "peer"
SQL uid, "uid"
SQL growid, "growid"

	DATA_TETAP
ikat_baris:
	IKAT	BIND_LONG, ROW_uid
	IKAT	C_TEKS_KELUAR, ROW_account_name
	IKAT_PANJANG	ROW_panjang
	IKAT	C_TEKS_KELUAR, ROW_password
	IKAT_PANJANG	(ROW_panjang+8)
	IKAT	BIND_LONGLONG, ROW_created
	IKAT	BIND_LONGLONG, ROW_gems
	IKAT	BIND_LONG, ROW_wl
	IKAT	BIND_LONG, ROW_level
	IKAT	BIND_LONG, ROW_xp
	IKAT	(BIND_LONG+C_TANPA_TANDA), ROW_skin
	IKAT	C_VEKTOR, ROW_inventory
	IKAT_PANJANG	(ROW_panjang+16)
	IKAT_SELESAI

#define SAVE_inventory 16
#define SAVE_gems 32
#define SAVE_level 40
#define SAVE_xp 44
#define SAVE_wl 48
#define SAVE_skin 52
#define SAVE_uid 56
#define SAVE_isi 60
	DATA_TETAP
ikat_simpan:
	IKAT	C_VEKTOR, SAVE_inventory
	IKAT	BIND_LONGLONG, SAVE_gems
	IKAT	BIND_LONG, SAVE_level
	IKAT	BIND_LONG, SAVE_xp
	IKAT	BIND_LONG, SAVE_wl
	IKAT	(BIND_LONG+C_TANPA_TANDA), SAVE_skin
	IKAT	BIND_LONG, SAVE_uid
	IKAT_SELESAI

#define KOLOM_sql 16
#define KOLOM_teks 48
#define KOLOM_angka 80
#define KOLOM_uid 88
#define KOLOM_UKURAN 96
.macro IKAT_KOLOM nama, jenis, letak
	DATA_TETAP
\nama:	IKAT	\jenis, \letak
	IKAT	BIND_LONG, KOLOM_uid
	IKAT_SELESAI
.endm
IKAT_KOLOM ikat_i, BIND_LONG, KOLOM_angka
IKAT_KOLOM ikat_j, (BIND_LONG+C_TANPA_TANDA), KOLOM_angka
IKAT_KOLOM ikat_x, BIND_LONGLONG, KOLOM_angka
IKAT_KOLOM ikat_f, BIND_FLOAT, KOLOM_angka
IKAT_KOLOM ikat_s, C_TEKS, KOLOM_teks
	DATA_ALAMAT
pasangan_kolom:
	.quad	buang_kolom, c_jalankan_kerja

RESEP kunci_pemain
	TEKS	"peer:"
	ANGKA_I32 0
RESEP_SELESAI
RESEP kunci_kolom
	TEKS	"peer:"
	ANGKA_I32 0
	TEKS	":"
	TEKS_STR 1
RESEP_SELESAI
RESEP ubah_kolom
	TEKS	"UPDATE peer SET "
	TEKS_STR 1
	TEKS	" = ? WHERE uid = ?"
RESEP_SELESAI
RESEP pilih_kolom
	TEKS	"SELECT "
	TEKS_STR 0
	TEKS	"("
	TEKS_STR 1
	TEKS	") FROM peer WHERE "
	TEKS_STR 2
	TEKS	" = ? LIMIT 1"
RESEP_SELESAI
RESEP dipotong
	TEKS	"[db] inventory uid "
	ANGKA_I32 0
	TEKS	" berisi "
	ANGKA_I64 1
	TEKS	" byte, dipotong"
RESEP_SELESAI

	DATA_TETAP
	.byte	0, 0
bekal_awal:
	.long	16
	.short	3
isi_awal:
	.short	18, 1, 32, 1, 9640, 1
bekal_akhir:
	DATA_ALAMAT
tas_awal:
	.quad	bekal_awal, bekal_akhir
	.text

PETA nama_dikenal

LOKAL ingat_nama
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	ebx, A1d
	mov	r12, A2
	test	ebx, ebx
	jle	2f
	cmp	qword ptr [r12 + STR_panjang], 0
	je	2f
	lea	A1, [rip + nama_dikenal]
	cmp	qword ptr [A1 + PETA_isi], 4096
	jb	1f
	call	c_peta_kosong
1:	lea	A1, [rip + nama_dikenal]
	mov	A2d, ebx
	xor	A3d, A3d
	call	c_peta_tambah
	lea	A1, [rax + SIMPUL_kunci]
	mov	A2, r12
	PANGGIL	STRING_ASSIGN
2:	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
AKHIR ingat_nama

LOKAL cari_nama
	RUANG	40
	PROLOG_SELESAI
	mov	A2d, A1d
	lea	A1, [rip + nama_dikenal]
	xor	A3d, A3d
	call	c_peta_cari
	lea	rcx, [rax + SIMPUL_kunci]
	test	rax, rax
	cmovnz	rax, rcx
	LEPAS	40
	ret
AKHIR cari_nama

LOKAL isi_baris
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	RUANG_BIND(12)
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	pxor	xmm0, xmm0
	mov	eax, [r12 + ROW_id]
	movups	[r12], xmm0
	movups	[r12 + 16], xmm0
	movups	[r12 + 32], xmm0
	movups	[r12 + 48], xmm0
	mov	[r12 + ROW_id], eax
	mov	rax, [r12 + ROW_inventory + VEC_awal]
	mov	[r12 + ROW_inventory + VEC_akhir], rax
	lea	A1, [rsp + 32]
	mov	A2, [r12 + ROW_mana]
	mov	A3d, [r12 + ROW_jenis]
	call	c_ikat_satu
	lea	A1, [rsp + 32 + BIND_UKURAN]
	lea	A2, [rip + ikat_baris]
	mov	A3, r12
	call	c_ikat
	mov	A1, rbx
	lea	A2, [rsp + 32]
	lea	A3, [rsp + 32 + BIND_UKURAN]
	call	c_jalan
	test	al, al
	jz	9f
	mov	A1, rbx
	PANGGIL	statement_fetch
	test	al, al
	jnz	1f
	mov	A1, [rbx + statement_pStmt]
	PANGGIL	mysql_stmt_errno
	test	eax, eax
	mov	eax, TIDAK_ADA
	jz	8f
9:	mov	eax, GALAT
8:	INGAT
	LEPAS	RUANG_BIND(12)
	PULIH	r12
	PULIH	rbx
	ret
	LANJUT
1:	lea	A1, [r12 + ROW_account_name]
	mov	A2, [r12 + ROW_panjang]
	xor	A3d, A3d
	PANGGIL	STRING_RESIZE
	lea	A1, [r12 + ROW_password]
	mov	A2, [r12 + ROW_panjang + 8]
	xor	A3d, A3d
	PANGGIL	STRING_RESIZE
	mov	eax, PALING_BESAR
	cmp	[r12 + ROW_panjang + 16], rax
	jbe	2f
	mov	eax, [r12 + ROW_uid]
	mov	[r12 + ROW_panjang], rax
	mov	rax, [r12 + ROW_panjang + 16]
	mov	[r12 + ROW_panjang + 8], rax
	lea	A1, [rip + dipotong]
	lea	A2, [r12 + ROW_panjang]
	call	a_cetak
	mov	qword ptr [r12 + ROW_panjang + 16], PALING_BESAR
2:	mov	A3, [r12 + ROW_panjang + 16]
	test	A3, A3
	jz	3f
	mov	A1, rbx
	mov	A2d, 9
	lea	A4, [r12 + ROW_inventory]
	PANGGIL	FETCH_BLOB
	test	al, al
	jz	9b
3:	mov	A1d, [r12 + ROW_uid]
	lea	A2, [r12 + ROW_account_name]
	call	ingat_nama
	xor	eax, eax
	jmp	8b
AKHIR isi_baris

LOKAL baca
	PROLOG_SELESAI
	mov	[A1 + ROW_mana], A3
	mov	[A1 + ROW_jenis], A4d
	mov	A3, A1
	mov	A1, A2
	lea	A2, [rip + isi_baris]
	jmp	c_tanya
AKHIR baca

LOKAL baca_uid
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A2
	mov	[A2 + ROW_id], A1d
	mov	eax, TIDAK_ADA
	test	A1d, A1d
	jle	1f
	lea	A1, [rip + kunci_pemain]
	add	A2, ROW_id
	call	c_tunggu
	test	eax, eax
	mov	eax, GALAT
	je	1f
	mov	A1, rbx
	lea	A2, [rip + sql_uid]
	lea	A3, [rbx + ROW_id]
	mov	A4d, BIND_LONG
	call	baca
1:	LEPAS	32
	PULIH	rbx
	ret
AKHIR baca_uid

LOKAL baca_nama
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A2
	mov	r12, A1
	mov	eax, TIDAK_ADA
	cmp	qword ptr [r12 + STR_panjang], 0
	je	1f
	lea	A1, [rip + peer]
	PANGGIL	save_queue_pending
	movzx	r13d, al
	mov	A1, rbx
	lea	A2, [rip + sql_account_name]
	mov	A3, r12
	mov	A4d, C_TEKS
	call	baca
	test	eax, eax
	jnz	1f
	test	r13d, r13d
	jz	1f
	mov	A1d, [rbx + ROW_uid]
	mov	A2, rbx
	call	baca_uid
1:	LEPAS	32
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR baca_nama

FUNGSI_JAGA dengan_baris, 0
	SIMPAN	rbx
	RUANG	(32+ROW_UKURAN)
	PROLOG_SELESAI
	mov	[rsp + 32 + ROW_a], A2
	mov	[rsp + 32 + ROW_b], A3
	lea	A2, [rsp + 32]
	STR_KOSONG A2 + ROW_account_name
	STR_KOSONG A2 + ROW_password
	pxor	xmm0, xmm0
	movups	[A2 + ROW_inventory], xmm0
	mov	qword ptr [A2 + ROW_inventory + VEC_ujung], 0
.Lr1:	call	r10
	nop
.Lr2:	movzx	ebx, al
	lea	A1, [rsp + 32]
	call	buang_baris
	mov	eax, ebx
	INGAT
	LEPAS	(32+ROW_UKURAN)
	PULIH	rbx
	ret
	LANJUT
.Lr3:	mov	rbx, rax
	lea	A1, [rsp + 32]
	call	buang_baris
	mov	A1, rbx
	PANGGIL	_Unwind_Resume
	nop
.Lr4:
TABEL_JAGA dengan_baris
	LEWAT	dengan_baris, dengan_baris, .Lr1
	JAGA	dengan_baris, .Lr1, .Lr2, .Lr3
	LEWAT	dengan_baris, .Lr2, .Lr4
TABEL_SELESAI dengan_baris

LOKAL buang_baris
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	A2, [A1 + ROW_password + STR_panjang]
	mov	A1, [A1 + ROW_password]
	PANGGIL	OPENSSL_cleanse
	lea	A1, [rbx + ROW_password]
	call	t_hapus
	lea	A1, [rbx + ROW_account_name]
	call	t_hapus
	mov	A1, [rbx + ROW_inventory]
	LEPAS	32
	PULIH	rbx
	LOMPAT	OPERATOR_DELETE
AKHIR buang_baris

LOKAL terapkan
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	mov	eax, [A2 + ROW_uid]
	cmp	[A1 + player_db_uid], eax
	je	1f
	mov	byte ptr [A1 + player_logged_in], 0
1:	mov	[A1 + player_db_uid], eax
	mov	[A1 + player_user_id], eax
	add	A1, player_account_name
	add	A2, ROW_account_name
	PANGGIL	STRING_ASSIGN
	mov	rax, [r12 + ROW_created]
	mov	[rbx + player_created_at], rax
	mov	rax, [r12 + ROW_gems]
	mov	[rbx + player_gems], rax
	mov	eax, [r12 + ROW_wl]
	mov	[rbx + player_wl_storage], eax
	mov	eax, [r12 + ROW_skin]
	test	eax, eax
	cmovz	eax, [rbx + player_skin_color]
	mov	[rbx + player_skin_color], eax
	mov	byte ptr [rbx + player_dirty], 0
	xor	r8d, r8d
	mov	eax, [r12 + ROW_level]
	test	eax, eax
	cmovs	eax, r8d
	mov	edx, 65535
	cmp	eax, edx
	cmova	eax, edx
	mov	[rbx + player_level], eax
	mov	eax, [r12 + ROW_xp]
	test	eax, eax
	cmovs	eax, r8d
	mov	[rbx + player_level + 4], eax

	mov	r13, [r12 + ROW_inventory]
	mov	rcx, [r12 + ROW_inventory + VEC_akhir]
	sub	rcx, r13
	xor	eax, eax
	xor	r14d, r14d
	cmp	rcx, 4
	jb	2f
	mov	eax, [r13]
	cmp	rcx, 6
	jb	2f
	test	eax, eax
	cmovs	eax, r8d
	mov	edx, 4096
	cmp	eax, edx
	cmova	eax, edx
	movsx	r14d, word ptr [r13 + 4]
	test	r14d, r14d
	cmovs	r14d, r8d
	sub	rcx, 6
	shr	rcx, 2
	cmp	r14, rcx
	cmova	r14, rcx
2:	mov	[rbx + player_slot_size], eax
	lea	A1, [rbx + player_slots]
	lea	A2, [r14 * 4]
	call	c_cadang
	lea	r13, [r13 + r14 * 4 + 6]
	neg	r14
	jz	5f
	mov	r8d, 200
3:	mov	edx, [r13 + r14 * 4]
	mov	ecx, edx
	sar	ecx, 16
	js	4f
	movsx	r9d, dx
	test	r9d, r9d
	jle	4f
	cmp	ecx, r8d
	cmova	ecx, r8d
	shl	ecx, 16
	or	ecx, r9d
	mov	[rax], ecx
	add	rax, 4
4:	inc	r14
	jnz	3b
5:	mov	[rbx + player_slots + VEC_akhir], rax
	mov	ecx, [rbx + player_slot_size]
	cmp	rax, [rbx + player_slots]
	setne	al
	test	ecx, ecx
	setg	dl
	test	al, dl
	jnz	8f
	mov	eax, 16
	test	ecx, ecx
	cmovle	ecx, eax
	mov	[rbx + player_slot_size], ecx
	mov	rax, [rbx + player_slots]
	cmp	rax, [rbx + player_slots + VEC_akhir]
	jne	7f
	lea	A1, [rbx + player_slots]
	mov	A2d, 12
	call	c_cadang
	mov	rcx, [rip + isi_awal]
	mov	[rax], rcx
	mov	ecx, [rip + isi_awal + 8]
	mov	[rax + 8], ecx
	add	rax, 12
	mov	[rbx + player_slots + VEC_akhir], rax
7:	mov	A1, rbx
	call	SIMPAN_SEMUA
8:	LEPAS	40
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR terapkan

LOKAL pulihkan
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	A1d, [rbx + player_db_uid]
	mov	[rbx + player_user_id], A1d
	call	cari_nama
	lea	A1, [rbx + player_account_name]
	mov	A2, rax
	test	rax, rax
	jz	1f
	PANGGIL	STRING_ASSIGN
	jmp	2f
1:	mov	[A1 + STR_panjang], rax
	mov	A1, [A1]
	mov	[A1], al
2:	xor	eax, eax
	LEPAS	32
	PULIH	rbx
	ret
AKHIR pulihkan

LOKAL simpan_sesi
	PROLOG_SELESAI
	cmp	byte ptr [A1 + player_logged_in], 0
	jne	SIMPAN_SEMUA
	ret
AKHIR simpan_sesi

LOKAL tuntaskan
	RUANG	40
	PROLOG_SELESAI
	mov	[A1 + player_db_status], A3b
	test	A3b, A3b
	jnz	1f
	call	terapkan
	mov	eax, 1
	INGAT
	LEPAS	40
	ret
	LANJUT
1:	LEPAS	40
	jmp	pulihkan
AKHIR tuntaskan

LOKAL kerja_pilih
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	cmp	byte ptr [A2 + ROW_a], 0
	je	1f
	mov	A1d, [A1 + player_user_id]
	call	baca_uid
	jmp	2f
1:	add	A1, player_account_name
	call	baca_nama
2:	mov	r13d, eax
	test	eax, eax
	jnz	3f
	mov	A1, rbx
	mov	A2, r12
	call	terapkan
3:	mov	eax, r13d
	LEPAS	32
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR kerja_pilih

FUNGSI PILIH_SEMUA
	PROLOG_SELESAI
	lea	r10, [rip + kerja_pilih]
	jmp	dengan_baris
AKHIR PILIH_SEMUA

FUNGSI player_load_by_uid
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12d, A2d
	call	simpan_sesi
	mov	[rbx + player_user_id], r12d
	mov	A1, rbx
	mov	A2d, 1
	call	PILIH_SEMUA
	mov	[rbx + player_db_status], al
	test	al, al
	mov	eax, 1
	jz	1f
	mov	A1, rbx
	call	pulihkan
1:	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
AKHIR player_load_by_uid

LOKAL masukkan
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	RUANG_BIND(3)
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	lea	A1, [rsp + 32]
	mov	A2, [r12 + ROW_a]
	mov	A3d, C_TEKS
	call	c_ikat_satu
	lea	A1, [rsp + 32 + BIND_UKURAN]
	mov	A2, [r12 + ROW_b]
	mov	A3d, C_TEKS
	call	c_ikat_satu
	lea	A1, [rsp + 32 + 2 * BIND_UKURAN]
	lea	A2, [rip + tas_awal]
	mov	A3d, C_VEKTOR
	call	c_ikat_satu
	mov	A1, rbx
	lea	A2, [rsp + 32]
	xor	A3d, A3d
	call	c_jalan
	mov	A1, [rbx + statement_pStmt]
	test	al, al
	jz	1f
	PANGGIL	mysql_stmt_insert_id
	mov	[r12 + ROW_id], eax
	mov	A1, r12
	lea	A2, [rip + sql_uid]
	lea	A3, [r12 + ROW_id]
	mov	A4d, BIND_LONG
	call	baca
	jmp	2f
1:	PANGGIL	mysql_stmt_errno
	cmp	eax, ER_DUP_ENTRY
	mov	eax, GALAT
	jne	2f

	cmp	byte ptr [rbx + statement_retried], 1
	mov	eax, SUDAH_ADA
	jne	2f
	mov	A1, r12
	lea	A2, [rip + sql_account_name]
	mov	A3, [r12 + ROW_a]
	mov	A4d, C_TEKS
	call	baca
	test	eax, eax
	mov	eax, SUDAH_ADA
	jnz	2f
	lea	A1, [r12 + ROW_password]
	mov	A2, [r12 + ROW_b]
	call	a_sama
	mov	ecx, SUDAH_ADA
	cmovne	eax, ecx
2:	LEPAS	RUANG_BIND(3)
	PULIH	r12
	PULIH	rbx
	ret
AKHIR masukkan

LOKAL kerja_daftar
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	call	simpan_sesi
	mov	byte ptr [rbx + player_db_status], GALAT
	mov	A3d, GALAT
	mov	rax, [r12 + ROW_a]
	cmp	qword ptr [rax + STR_panjang], 0
	je	3f
	mov	rax, [r12 + ROW_b]
	cmp	qword ptr [rax + STR_panjang], 0
	je	3f

	lea	A1, [rip + sql_daftar]
	lea	A2, [rip + masukkan]
	mov	A3, r12
	call	c_tanya
	mov	A3d, eax
3:	mov	A1, rbx
	mov	A2, r12
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	jmp	tuntaskan
AKHIR kerja_daftar

FUNGSI player_create_account
	PROLOG_SELESAI
	lea	r10, [rip + kerja_daftar]
	jmp	dengan_baris
AKHIR player_create_account

LOKAL salin_tas
	PROLOG_SELESAI
	mov	eax, [A2 + player_slot_size]
	mov	[A1], eax
	mov	A3, [A2 + player_slots + VEC_akhir]
	mov	A2, [A2 + player_slots]
	sub	A3, A2
	mov	rax, A3
	shr	rax, 2
	mov	[A1 + 4], ax
	add	A1, 6
	LOMPAT	memcpy
AKHIR salin_tas

FUNGSI player_serialize_inventory
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	mov	r13, [A2 + player_slots + VEC_akhir]
	sub	r13, [A2 + player_slots]
	add	r13, 6
	mov	A1, r13
	PANGGIL	OPERATOR_NEW
	mov	[rbx], rax
	add	r13, rax
	mov	[rbx + VEC_akhir], r13
	mov	[rbx + VEC_ujung], r13
	mov	A1, rax
	mov	A2, r12
	call	salin_tas
	mov	rax, rbx
	LEPAS	32
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR player_serialize_inventory

FUNGSI SIMPAN_SEMUA
	PROLOG_SELESAI
	cmp	dword ptr [A1 + player_db_uid], 0
	jle	1f
	cmp	byte ptr [A1 + player_displaced], 0
	jne	1f
	mov	A2, A1
	lea	A1, [rip + simpan_pemain]
	jmp	c_bersama
1:	ret
AKHIR SIMPAN_SEMUA

LOKAL simpan_pemain
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	48
	PROLOG_SELESAI
	mov	rbx, A1
	mov	byte ptr [A1 + player_dirty], 0
	mov	r13, [A1 + player_slots + VEC_akhir]
	sub	r13, [A1 + player_slots]
	lea	A1, [r13 + SAVE_isi + 6]
	PANGGIL	OPERATOR_NEW
	mov	r12, rax
	lea	rcx, [rip + sql_simpan]
	mov	[rax + KERJA_sql], rcx
	lea	rcx, [rip + ikat_simpan]
	mov	[rax + KERJA_ikat], rcx
	lea	A1, [rax + SAVE_isi]
	mov	[rax + SAVE_inventory], A1
	lea	r10, [A1 + r13 + 6]
	mov	[rax + SAVE_inventory + VEC_akhir], r10
	mov	A2, rbx
	call	salin_tas
	mov	rax, [rbx + player_gems]
	mov	[r12 + SAVE_gems], rax
	mov	rax, [rbx + player_level]
	mov	[r12 + SAVE_level], rax
	mov	eax, [rbx + player_wl_storage]
	mov	[r12 + SAVE_wl], eax
	mov	eax, [rbx + player_skin_color]
	mov	[r12 + SAVE_skin], eax
	mov	eax, [rbx + player_db_uid]
	mov	[r12 + SAVE_uid], eax
	mov	[rsp + 32], eax
	lea	A1, [rip + kunci_pemain]
	lea	A2, [rsp + 32]
	mov	A3, r12
	lea	A4, [rip + c_pasangan_kerja]
	call	c_serahkan
	mov	A1, rbx
	LEPAS	48
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	LOMPAT	save_world_around
AKHIR simpan_pemain

.macro UBAH tipe, daftar
FUNGSI \tipe
	PROLOG_SELESAI
	lea	A4, [rip + \daftar]
	jmp	ubah
AKHIR \tipe
.endm
#define STD_STRING NSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEE

LOKAL buang_kolom
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	cmp	A3d, 3
	jne	1f
	mov	rbx, [A1]
	lea	A1, [rbx + KOLOM_sql]
	call	t_hapus
	lea	A1, [rbx + KOLOM_teks]
	call	t_hapus
	mov	A1, rbx
	PANGGIL	OPERATOR_DELETE
1:	xor	eax, eax
	LEPAS	32
	PULIH	rbx
	ret
AKHIR buang_kolom

#define PILIH player_load_one
FUNGSI PILIH
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	RUANG	104
	PROLOG_SELESAI
	mov	rbx, A1
	mov	rbp, A2
	AMBIL5D	r13d, (104+32)
	movzx	r13d, r13b
	mov	[rsp + 32], A4
	mov	[rsp + 40], A3
	STR_KOSONG A1

	xor	r12d, r12d
	test	r13d, r13d
	jz	1f
	cmp	[A4 + STR_panjang], r12
	jne	1f
	cmp	qword ptr [A3 + STR_panjang], 6
	jne	1f
	mov	rax, [A3]
	cmp	dword ptr [rax], 0x776f7267
	jne	1f
	cmp	word ptr [rax + 4], 0x6469
	jne	1f
	inc	r12d
	mov	A1d, [A2 + player_user_id]
	call	cari_nama
	test	rax, rax
	jz	3f
	mov	A1, rbx
	mov	A2, rax
	PANGGIL	STRING_ASSIGN
	jmp	9f
1:	test	r13d, r13d
	jz	2f
	lea	A1, [rip + kunci_pemain]
	add	A2, player_user_id
	call	c_tunggu
	jmp	3f
2:	lea	A1, [rip + peer]
	PANGGIL	WAIT_KEY
3:	lea	rax, [rip + uid]
	lea	rcx, [rip + growid]
	test	r13d, r13d
	cmovz	rax, rcx
	mov	[rsp + 48], rax
	lea	A1, [rsp + 64]
	lea	A2, [rip + pilih_kolom]
	lea	A3, [rsp + 32]
	call	t_susun_baru
	mov	A1, rbx
	lea	A2, [rsp + 64]
	mov	A3, rbp
	mov	A4d, BIND_LONG
	test	r13d, r13d
	jnz	4f
	add	A3, player_account_name
	mov	A4d, C_TEKS
4:	call	c_satu_teks
	and	r12d, eax
	lea	A1, [rsp + 64]
	call	t_hapus
	test	r12d, r12d
	jz	9f
	mov	A1d, [rbp + player_user_id]
	mov	A2, rbx
	call	ingat_nama
9:	mov	rax, rbx
	LEPAS	104
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR PILIH

LOKAL hapus_deret
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	jmp	2f
1:	mov	A1, rbx
	call	t_hapus
	add	rbx, STR_UKURAN
2:	cmp	rbx, r12
	jne	1b
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
AKHIR hapus_deret

FUNGSI player_destroy
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	call	simpan_sesi
	mov	A1, [rbx + player_my_worlds]
	mov	A2, [rbx + player_my_worlds + VEC_akhir]
	call	hapus_deret
	mov	A1, [rbx + player_my_worlds]
	PANGGIL	OPERATOR_DELETE
	lea	A1, [rbx + player_recent_worlds]
	lea	A2, [rbx + player_recent_worlds + 6 * STR_UKURAN]
	call	hapus_deret
	mov	A1, [rbx + player_fav]
	PANGGIL	OPERATOR_DELETE
	mov	A1, [rbx + player_slots]
	PANGGIL	OPERATOR_DELETE
	lea	A1, [rbx + player_display_account_name]
	lea	A2, [rbx + player_country + STR_UKURAN]
	call	hapus_deret
	lea	A1, [rbx + player_account_name]
	LEPAS	32
	PULIH	rbx
	jmp	t_hapus
AKHIR player_destroy
SAMA_DENGAN player_destroy_base, player_destroy
