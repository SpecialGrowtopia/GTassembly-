#include "database.inc"

#define database_link_perekam (database_link_recording + 16)
#define database_link_pelaksana (database_link_recording + 24)
#define SIMPUL_busy (SIMPUL_nilai + database_link_statement_busy)
#define SIMPUL_used (SIMPUL_nilai + database_link_statement_used)
#define SQL_TERBANYAK 128
#define KOLOM_TERBANYAK 64
#define TERPOTONG 101
#define KEMBAR 1062

#define ENSURE database_link_ensure
#define RAW database_link_raw
#define BUKA_PERINTAH statement_init_2
#define TUTUP_PERINTAH statement_destroy
#define LOG_STMT statement_log_stmt_error
#define SAMBUNG_DB database_login_mysql_connect
#define GETLINE _ZSt7getlineIcSt11char_traitsIcESaIcEERSt13basic_istreamIT_T0_ES7_RNSt7__cxx1112basic_stringIS4_S5_T1_EES4_
#define BIND_LONG_ASLI BIND_LONG

.macro ULONG reg32
	mov	\reg32, \reg32
.endm

	DATA_TETAP
	.p2align 1
galat_dikenal:
	.short	1020, 1021, 1026, 1030, 1037, 1040, 1041, 1114, 1203, 1205, 1206, 1213, 1226, 1290, 1317, 1836, 1969
	.short	2002, 2003, 2005, 2006, 2013, 2055, 2056, 1053, 1152, 1184, 1154, 1155, 1156, 1158, 1159, 1160, 1161, 1243, 1927
bom:		.asciz	"\357\273\277"
nama_env:	.asciz	"GT_DB_HOST"
		.asciz	"GT_DB_USER"
		.asciz	"GT_DB_PASS"
env_port:	.asciz	"GT_DB_PORT"
env_nama:	.asciz	"GT_DB_NAME"
utf8:		.asciz	"utf8mb4"
mode_ketat:	.asciz	"SET SESSION sql_mode = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION'"
tak_menjawab:	.asciz	"MariaDB sedang tidak menjawab"
beda_jumlah:	.asciz	"jumlah parameter tidak sama dengan tanda tanya di SQL"
belum_diikat:	.asciz	"parameter belum diikat"
putus_tengah:	.asciz	"koneksi putus di tengah transaksi"
berkas_login:	.asciz	"Database/login.txt"
mode_tulis:	.asciz	"w"
innodb:		.asciz	"InnoDB"
RESEP port_berkas
	TEKS	"[db] port di Database/login.txt tidak sah, tetap memakai "
	ANGKA_U32 0
	RESEP_SELESAI
RESEP port_env
	TEKS	"[db] GT_DB_PORT tidak sah, tetap memakai "
	ANGKA_U32 0
	RESEP_SELESAI
RESEP nama_salah
	TEKS	"[db] GT_DB_NAME tidak sah, tetap memakai "
	TEKS_STR 0
	RESEP_SELESAI
RESEP tak_tersambung
	TEKS	"tidak tersambung ke MariaDB. "
	TEKS_STR 0
	RESEP_SELESAI
RESEP tanpa_ikatan
	TEKS	"[db] parameter belum diikat | "
	TEKS_STR 0
	RESEP_SELESAI
RESEP kepanjangan
	TEKS	"[db] hasil lebih panjang dari buffer | "
	TEKS_STR 0
	RESEP_SELESAI
.macro ISI_GALAT
	TEKS	"[db] galat "
	ANGKA_U32 0
	TEKS	": "
	TEKS_STR 1
	TEKS	" | "
	TEKS_STR 2
.endm
RESEP galat
	ISI_GALAT
	RESEP_SELESAI
RESEP galat_berulang
	ISI_GALAT
	TEKS	" (dan "
	ANGKA_U32 3
	TEKS	" galat serupa sebelumnya)"
	RESEP_SELESAI
RESEP isi_login
	TEKS	"host|"
	TEKS_STR 0
	TEKS	"\nport|"
	ANGKA_U32 1
	TEKS	"\nuser|"
	TEKS_STR 2
	TEKS	"\npassword|"
	TEKS_STR 3
	RESEP_SELESAI
RESEP login_gagal
	TEKS	"[db] Database/login.txt tidak bisa dibuat atau dibatasi hak aksesnya"
	RESEP_SELESAI
RESEP buat_db
	TEKS	"CREATE DATABASE IF NOT EXISTS `"
	TEKS_STR 0
	TEKS	"` CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci"
	RESEP_SELESAI
RESEP tanpa_db
	TEKS	"[db] database "
	TEKS_STR 0
	TEKS	" tidak ada dan tidak bisa dibuat: "
	TEKS_STR 1
	RESEP_SELESAI
RESEP gagal_sambung
	TEKS	"[db] gagal tersambung ke MariaDB di "
	TEKS_STR 0
	TEKS	":"
	ANGKA_U32 1
	TEKS	" ("
	ANGKA_I32 2
	TEKS	"/5): "
	ANGKA_U32 3
	TEKS	" "
	TEKS_STR 4
	RESEP_SELESAI
RESEP gagal_main
	TEKS	"[db] gagal membuka koneksi permainan: "
	TEKS_STR 0
	RESEP_SELESAI
RESEP tersambung
	TEKS	"tersambung ke MariaDB di "
	TEKS_STR 0
	TEKS	":"
	ANGKA_U32 1
	RESEP_SELESAI
RESEP periksa_gagal
	TEKS	"[db] gagal memeriksa skema: "
	TEKS_DARI 0
	RESEP_SELESAI
RESEP ubah_gagal
	TEKS	"[db] gagal: "
	TEKS_STR 0
	TEKS	" | "
	TEKS_STR 1
	RESEP_SELESAI
RESEP apa_adanya
	TEKS_DARI 0
	RESEP_SELESAI
RESEP bukan_innodb
	TEKS	"[db] tabel "
	TEKS_DARI 0
	TEKS	" memakai "
	TEKS_DARI 2
	TEKS	", bukan InnoDB: simpanan tidak bisa dibatalkan bila gagal di tengah"
	RESEP_SELESAI
RESEP tambah_kolom
	TEKS	"ALTER TABLE "
	TEKS_DARI 0
	TEKS	" ADD COLUMN "
	TEKS_DARI 2
	TEKS	" "
	TEKS_DARI 4
	RESEP_SELESAI
RESEP ubah_kolom
	TEKS	"ALTER TABLE "
	TEKS_DARI 0
	TEKS	" MODIFY COLUMN "
	TEKS_DARI 2
	TEKS	" "
	TEKS_DARI 4
	RESEP_SELESAI
RESEP melebarkan
	TEKS	"[db] melebarkan "
	TEKS_DARI 0
	TEKS	"."
	TEKS_DARI 2
	TEKS	" menjadi "
	TEKS_DARI 4
	RESEP_SELESAI
RESEP tetap_sempit
	TEKS	"[db] data yang lebih panjang dari kolom lama tetap tidak bisa disimpan"
	RESEP_SELESAI
RESEP tambah_unik
	TEKS	"ALTER TABLE "
	TEKS_DARI 0
	TEKS	" ADD UNIQUE INDEX ("
	TEKS_DARI 2
	TEKS	")"
	RESEP_SELESAI
RESEP tambah_indeks
	TEKS	"ALTER TABLE "
	TEKS_DARI 0
	TEKS	" ADD INDEX ("
	TEKS_DARI 2
	TEKS	")"
	RESEP_SELESAI
RESEP harus_unik
	TEKS	"[db] "
	TEKS_DARI 0
	TEKS	"."
	TEKS_DARI 2
	TEKS	" harus unik. perbaiki baris yang kembar dulu, lalu nyalakan server lagi"
	RESEP_SELESAI
	.text
SQL sql_mulai, "START TRANSACTION"
SQL sql_simpan, "COMMIT"
SQL sql_batal, "ROLLBACK"
SQL sql_tabel, "SELECT table_name, engine FROM information_schema.tables WHERE table_schema = DATABASE()"
SQL sql_kolom, "SELECT table_name, column_name, character_maximum_length FROM information_schema.columns WHERE table_schema = DATABASE()"
SQL sql_indeks, "SELECT table_name, index_name, non_unique, seq_in_index, column_name FROM information_schema.statistics WHERE table_schema = DATABASE()"

	DATA_TETAP
.macro TABEL nama, isi:vararg
	.asciz	"\nama"
	.short	.Ltb\@ - .Lta\@
.Lta\@:	.ascii	"CREATE TABLE \nama ("
	.ascii	\isi
	.ascii	") ENGINE=InnoDB DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci"
.Ltb\@:	.byte	0
.endm
skema_tabel:
	TABEL	peer, "uid INT AUTO_INCREMENT PRIMARY KEY,growid VARCHAR(18) UNIQUE,password VARCHAR(255),created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,inventory MEDIUMBLOB,gems BIGINT DEFAULT 0,wl_storage INT DEFAULT 0,level INT DEFAULT 1,xp INT DEFAULT 0,skin_color INT UNSIGNED DEFAULT 2527912447"
	TABEL	world, "name VARCHAR(24) NOT NULL PRIMARY KEY,owner INT DEFAULT 0,blocks MEDIUMBLOB,objects MEDIUMBLOB,is_public TINYINT DEFAULT 0,lock_state TINYINT UNSIGNED DEFAULT 0,minimum_entry_level INT DEFAULT 1,tempo INT DEFAULT 100,world_timer INT DEFAULT 0,access_list MEDIUMBLOB,access_offers MEDIUMBLOB,tile_locks MEDIUMBLOB,weather INT DEFAULT 0,extras MEDIUMBLOB"
	TABEL	friend_relation, "uid_a INT NOT NULL,uid_b INT NOT NULL,status TINYINT NOT NULL DEFAULT 0,requester_uid INT NOT NULL,created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,PRIMARY KEY (uid_a, uid_b),KEY uid_b (uid_b)"
	TABEL	peer_ignore, "uid INT NOT NULL,target_uid INT NOT NULL,created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,PRIMARY KEY (uid, target_uid)"
	TABEL	server_session, "id TINYINT NOT NULL PRIMARY KEY,token CHAR(32) NOT NULL"
	.byte	0

.macro KOLOM batas, tabel, nama, isi:vararg
	.long	\batas
	.asciz	"\tabel"
	.asciz	"\nama"
	.asciz	\isi
.endm
#define PANJANG_BLOB 16777215
skema_kolom:
	KOLOM	255, peer, password, "VARCHAR(255)"
	KOLOM	PANJANG_BLOB, peer, inventory, "MEDIUMBLOB"
	KOLOM	0, peer, gems, "BIGINT DEFAULT 0"
	KOLOM	0, peer, level, "INT DEFAULT 1"
	KOLOM	0, peer, xp, "INT DEFAULT 0"
	KOLOM	0, peer, wl_storage, "INT DEFAULT 0"
	KOLOM	0, peer, skin_color, "INT UNSIGNED DEFAULT 2527912447"
	KOLOM	PANJANG_BLOB, world, blocks, "MEDIUMBLOB"
	KOLOM	PANJANG_BLOB, world, objects, "MEDIUMBLOB"
	KOLOM	0, world, is_public, "TINYINT DEFAULT 0"
	KOLOM	0, world, lock_state, "TINYINT UNSIGNED DEFAULT 0"
	KOLOM	0, world, minimum_entry_level, "INT DEFAULT 1"
	KOLOM	0, world, tempo, "INT DEFAULT 100"
	KOLOM	0, world, world_timer, "INT DEFAULT 0"
	KOLOM	PANJANG_BLOB, world, access_list, "MEDIUMBLOB"
	KOLOM	PANJANG_BLOB, world, access_offers, "MEDIUMBLOB"
	KOLOM	PANJANG_BLOB, world, tile_locks, "MEDIUMBLOB"
	KOLOM	0, world, weather, "INT DEFAULT 0"
	KOLOM	PANJANG_BLOB, world, extras, "MEDIUMBLOB"
	.long	-1

skema_indeks:
	.byte	1
	.asciz	"peer"
	.asciz	"growid"
	.byte	1
	.asciz	"world"
	.asciz	"name"
	.byte	0
	.asciz	"friend_relation"
	.asciz	"uid_b"
	.byte	-1

	.p2align 3
ikatan_kosong:
	.rept	KOLOM_TERBANYAK
	.space	BIND_buffer_type, 0
	.long	BIND_STRING
	.space	BIND_UKURAN - BIND_buffer_type - 4, 0
	.endr

	.data
	.p2align 3
	.globl	database_now
database_now:
	STR_AWAL "127.0.0.1"
	STR_AWAL "root"
	STR_AWAL ""
	STR_AWAL "gtassembly"
	.long	3306, 5, 1, 3, 8, 0
	.quad	koneksi
koneksi:
	KONEKSI_AWAL koneksi
penyiapan:
	KONEKSI_AWAL penyiapan
	.text

FUNGSI JENIS_GALAT
	PROLOG_SELESAI
	xor	eax, eax
	test	A1d, A1d
	jz	3f
	lea	r11, [rip + galat_dikenal]
	mov	r10d, 36
1:	movzx	eax, word ptr [r11 + r10 * 2 - 2]
	cmp	eax, A1d
	je	2f
	dec	r10d
	jnz	1b
2:	mov	eax, PUTUS
	cmp	r10d, 18
	adc	eax, 0
	cmp	r10d, 1
	adc	eax, 0
3:	ret
AKHIR JENIS_GALAT

LOKAL baca_port
	RUANG	56
	PROLOG_SELESAI
	xor	eax, eax
1:	sub	A2, 1
	jb	2f
	movzx	r10d, byte ptr [A1]
	inc	A1
	sub	r10d, '0'
	cmp	r10d, 9
	ja	3f
	lea	eax, [rax + rax * 4]
	lea	eax, [r10 + rax * 2]
	cmp	eax, 0xffff
	jbe	1b
3:	mov	eax, [A3]
	mov	[rsp + 32], rax
	mov	A1, A4
	lea	A2, [rsp + 32]
	call	a_cetak
	jmp	4f
2:	test	eax, eax
	jz	3b
	mov	[A3], eax
4:	LEPAS	56
	ret
AKHIR baca_port

LOKAL pangkas
	PROLOG_SELESAI
	movabs	rcx, 0x100002600
	jmp	2f
1:	inc	r10
2:	cmp	r10, r11
	je	5f
	movzx	eax, byte ptr [r10]
	cmp	al, 32
	ja	4f
	bt	rcx, rax
	jc	1b
	jmp	4f
3:	dec	r11
4:	movzx	eax, byte ptr [r11 - 1]
	cmp	al, 32
	ja	5f
	bt	rcx, rax
	jc	3b
5:	ret
AKHIR pangkas

FUNGSI database_config_parse
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	88
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	STR_KOSONG rsp + 32
	mov	ebp, 1
.Lpa_lagi:
	mov	A1, r12
	lea	A2, [rsp + 32]
	mov	A3d, '\n'
	PANGGIL	GETLINE
	mov	rcx, [rax]
	mov	rcx, [rcx - 24]
	test	dword ptr [rax + rcx + 32], 5
	jnz	.Lpa_selesai
	mov	r13, [rsp + 32]
	mov	r14, [rsp + 32 + STR_panjang]
	add	r14, r13
	mov	eax, [r13]
	and	eax, 0xffffff
	cmp	eax, [rip + bom]
	jne	1f
	lea	rax, [r13 + 3]
	test	ebp, ebp
	cmovnz	r13, rax
1:	xor	ebp, ebp
	mov	r15, r13
	jmp	2f
1:	cmp	byte ptr [r15], '|'
	je	3f
	inc	r15
2:	cmp	r15, r14
	jne	1b
	jmp	.Lpa_lagi
3:	mov	r10, r13
	mov	r11, r15
	call	pangkas
	mov	r13, r10
	mov	rbp, r11
	sub	rbp, r10
	lea	r10, [r15 + 1]
	mov	r11, r14
	call	pangkas
	mov	A2, r10
	mov	A3, r11
	sub	A3, r10
	mov	eax, [r13]
	cmp	rbp, 8
	je	4f
	test	A3, A3
	jz	6f
	cmp	rbp, 4
	jne	6f
	mov	A1, rbx
	cmp	eax, 0x74736f68
	je	5f
	add	A1, database_config_user
	cmp	eax, 0x72657375
	je	5f
	cmp	eax, 0x74726f70
	jne	6f
	mov	A1, A2
	mov	A2, A3
	lea	A3, [rbx + database_config_port]
	lea	A4, [rip + port_berkas]
	call	baca_port
	jmp	6f
4:	movabs	rax, 0x64726f7773736170
	lea	A1, [rbx + database_config_passwd]
	cmp	[r13], rax
	je	5f
	movabs	rax, 0x6573616261746164
	cmp	[r13], rax
	jne	6f
	test	A3, A3
	jz	6f
	mov	byte ptr [A2 + A3], 0
	mov	A1, A2
	call	isi_nama
	jmp	6f
5:	PANGGIL	STRING_ISI_TEKS
6:	xor	ebp, ebp
	jmp	.Lpa_lagi
.Lpa_selesai:
	lea	A1, [rsp + 32]
	call	t_hapus
	LEPAS	88
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR database_config_parse

FUNGSI database_config_parse_env
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	48
	PROLOG_SELESAI
	mov	rbx, A1
	lea	r12, [rip + nama_env]
	mov	r13, A1
1:	mov	A1, r12
	call	ambil_env
	jz	2f
	mov	A1, r13
	mov	A2, rax
	PANGGIL	STRING_ISI_C
2:	add	r12, 11
	add	r13, STR_UKURAN
	lea	rax, [rip + env_port]
	cmp	r12, rax
	jne	1b
	mov	A1, r12
	call	ambil_env
	jz	3f
	mov	r12, rax
	mov	A1, rax
	PANGGIL	strlen
	mov	A1, r12
	mov	A2, rax
	lea	A3, [rbx + database_config_port]
	lea	A4, [rip + port_env]
	call	baca_port
3:	lea	A1, [rip + env_nama]
	call	ambil_env
	jz	9f
	mov	A1, rax
	call	isi_nama
9:	LEPAS	48
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR database_config_parse_env

LOKAL isi_nama
	RUANG	56
	PROLOG_SELESAI
	mov	A2, A1
	mov	r10, A1
1:	movzx	eax, byte ptr [r10]
	inc	r10
	test	eax, eax
	jz	3f
	lea	r11d, [rax - '0']
	cmp	r11d, 10
	jb	1b
	cmp	eax, '_'
	je	1b
	or	eax, 32
	sub	eax, 'a'
	cmp	eax, 26
	jb	1b
2:	lea	rax, [rbx + database_config_schema]
	mov	[rsp + 32], rax
	lea	A1, [rip + nama_salah]
	lea	A2, [rsp + 32]
	call	a_cetak
	jmp	9f
3:	sub	r10, A2
	cmp	r10, 65
	ja	2b
	lea	A1, [rbx + database_config_schema]
	lea	A3, [r10 - 1]
	PANGGIL	STRING_ISI_TEKS
9:	LEPAS	56
	ret
AKHIR isi_nama

LOKAL ambil_env
	RUANG	40
	PROLOG_SELESAI
	PANGGIL	getenv
	LEPAS	40
	test	rax, rax
	jz	1f
	cmp	byte ptr [rax], 0
1:	ret
AKHIR ambil_env

FUNGSI RAW
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	rax, [A1 + database_link_handle]
	test	rax, rax
	jnz	1f
	xor	A1d, A1d
	PANGGIL	mysql_init
	mov	[rbx + database_link_handle], rax
	test	rax, rax
	jz	2f
1:	INGAT
	LEPAS	32
	PULIH	rbx
	ret
	LANJUT
2:	PANGGIL	_ZSt17__throw_bad_allocv
	nop
AKHIR RAW

LOKAL mulai_sibuk
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	PANGGIL	STEADY_NOW
	mov	r12, rax
	mov	ecx, 1000
	cqo
	idiv	rcx
	mov	[rbx + database_link_busy_since], rax
	mov	rax, r12
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
AKHIR mulai_sibuk

FUNGSI database_link_waiting
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, [A1 + database_link_busy_since]
	xor	eax, eax
	test	rbx, rbx
	jz	1f
	PANGGIL	STEADY_NOW
	imul	rbx, rbx, 1000
	sub	rax, rbx
	mov	ecx, 1000000
	cqo
	idiv	rcx
1:	LEPAS	32
	PULIH	rbx
	ret
AKHIR database_link_waiting

FUNGSI database_link_snapshot
	PROLOG_SELESAI
	mov	rax, A1
	mov	r10, [A2 + database_link_queries]
	mov	[rax], r10
	mov	r10, [A2 + database_link_micros_total]
	mov	[rax + 8], r10
	mov	r10, [A2 + database_link_micros_max]
	mov	[rax + 16], r10
	ret
AKHIR database_link_snapshot

LOKAL catat_galat
	PROLOG_SELESAI
	mov	[A1 + database_link_code], A2d
	add	A1, database_link_text
	mov	A2, A3
	LOMPAT	STRING_ISI_C
AKHIR catat_galat

LOKAL galat_koneksi
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	A1, [A1 + database_link_handle]
	PANGGIL	mysql_errno
	mov	[rbx + database_link_code], eax
	mov	A1, [rbx + database_link_handle]
	PANGGIL	mysql_error
	lea	A1, [rbx + database_link_text]
	mov	A2, rax
	LEPAS	32
	PULIH	rbx
	LOMPAT	STRING_ISI_C
AKHIR galat_koneksi

LOKAL apa_putus
	PROLOG_SELESAI
	mov	A1d, [A1 + database_link_code]
	call	JENIS_GALAT
	cmp	eax, PUTUS
	ret
AKHIR apa_putus

LOKAL kabari
	PROLOG_SELESAI
	mov	rax, [A1 + database_link_watched + database_link_watcher_trouble]
	test	rax, rax
	jz	1f
	jmp	rax
1:	ret
AKHIR kabari

LOKAL hitung_waktu
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	PANGGIL	STEADY_NOW
	mov	[rbx + database_link_last_use], rax
	sub	rax, r12
	mov	ecx, 1000
	cqo
	idiv	rcx
	inc	qword ptr [rbx + database_link_queries]
	add	[rbx + database_link_micros_total], rax
	cmp	rax, [rbx + database_link_micros_max]
	jbe	1f
	mov	[rbx + database_link_micros_max], rax
1:	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
AKHIR hitung_waktu

LOKAL buang_koneksi
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	byte ptr [A1 + database_link_connected], 0
	inc	qword ptr [A1 + database_link_generation]
	mov	A1, [A1 + database_link_handle]
	test	A1, A1
	jz	1f
	PANGGIL	mysql_close
	mov	qword ptr [rbx + database_link_handle], 0
1:	mov	r12, [rbx + database_link_statements + PETA_awal]
	jmp	3f
2:	cmp	byte ptr [r12 + SIMPUL_busy], 0
	mov	A1, [r12 + SIMPUL_nilai]
	mov	r12, [r12]
	jne	3f
	PANGGIL	mysql_stmt_close
3:	test	r12, r12
	jnz	2b
	lea	A1, [rbx + database_link_statements]
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	jmp	c_peta_kosong
AKHIR buang_koneksi

FUNGSI database_link_close
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	call	buang_koneksi
	mov	byte ptr [rbx + database_link_configured], 0
	mov	byte ptr [rbx + database_link_in_transaction], 0
	LEPAS	32
	PULIH	rbx
	ret
AKHIR database_link_close

FUNGSI_JAGA OPEN
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	88
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	movzx	r13d, A3b
	call	mulai_sibuk
	mov	A1, rbx
	call	buang_koneksi
	mov	byte ptr [rbx + database_link_in_transaction], 0
	mov	r14d, database_config_schema
1:	lea	A1, [rbx + r14]
	lea	A2, [r12 + r14]
.Lo1:	PANGGIL	STRING_ASSIGN
	sub	r14d, STR_UKURAN
	jae	1b
	movups	xmm0, [r12 + database_config_port]
	mov	eax, [r12 + database_config_retry_limit]
	movups	[rbx + database_config_port], xmm0
	mov	[rbx + database_config_retry_limit], eax
	mov	byte ptr [rbx + database_link_configured], 1
	mov	A1, rbx
	call	RAW
	mov	r14, rax
	.macro	OPSI nomor, isi:vararg
	mov	A1, r14
	mov	A2d, \nomor
	lea	A3, [\isi]
	PANGGIL	mysql_options
	.endm
	OPSI	OPSI_SAMBUNG, rbx + database_config_connect_timeout
	OPSI	OPSI_BACA, rbx + database_config_io_timeout
	OPSI	OPSI_TULIS, rbx + database_config_io_timeout
	OPSI	OPSI_CHARSET, rip + utf8
	OPSI	OPSI_AWAL, rip + mode_ketat
	mov	r10, [rbx + database_config_host]
	mov	rax, [rbx + database_config_host + STR_panjang]
	mov	ecx, [r10]
	test	rax, rax
	jz	2f
	cmp	ecx, 0x2e373231
	je	2f
	cmp	ecx, 0x00313a3a
	je	2f
	cmp	rax, 9
	jne	3f
	movabs	rcx, 0x736f686c61636f6c
	cmp	[r10], rcx
	jne	3f
	cmp	byte ptr [r10 + 8], 't'
	jne	3f
2:	mov	byte ptr [rsp + 64], 0
	OPSI	OPSI_TLS, rsp + 64
	OPSI	OPSI_SERTIFIKAT, rsp + 64
3:	xor	eax, eax
	test	r13d, r13d
	cmovnz	rax, [rbx + database_config_schema]
	mov	r10d, [rbx + database_config_port]
	mov	[rsp + 32], rax
	mov	[rsp + 40], r10
	mov	qword ptr [rsp + 48], 0
	mov	qword ptr [rsp + 56], 0
	mov	A1, r14
	mov	A2, [rbx + database_config_host]
	mov	A3, [rbx + database_config_user]
	mov	A4, [rbx + database_config_passwd]
	PANGGIL	mysql_real_connect
	xor	r13d, r13d
	mov	A1, rbx
	test	rax, rax
	jnz	4f
	call	galat_koneksi
	mov	A1, rbx
	call	buang_koneksi
	jmp	5f
4:	inc	r13d
	mov	[rbx + database_link_connected], r13b
	mov	[rbx + database_link_retry_delay], r13
	PANGGIL	STEADY_NOW
	mov	[rbx + database_link_last_use], rax
	mov	A1, rbx
	call	c_galat_bersih
	mov	rax, [rbx + database_link_refusal]
	mov	qword ptr [rbx + database_link_refusal + STR_panjang], 0
	mov	byte ptr [rax], 0
.Lo2:
5:	mov	qword ptr [rbx + database_link_busy_since], 0
	mov	eax, r13d
	INGAT
	LEPAS	88
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
	LANJUT
.Lo3:	mov	qword ptr [rbx + database_link_busy_since], 0
	mov	A1, rax
	PANGGIL	_Unwind_Resume
	nop
.Lo4:
TABEL_JAGA OPEN
	LEWAT	OPEN, OPEN, .Lo1
	JAGA	OPEN, .Lo1, .Lo2, .Lo3
	LEWAT	OPEN, .Lo2, .Lo4
TABEL_SELESAI OPEN

FUNGSI ENSURE
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	48
	PROLOG_SELESAI
	mov	rbx, A1
	mov	rax, [A1 + database_link_watched + database_link_watcher_offline]
	test	rax, rax
	jz	1f
	cmp	byte ptr [A1 + database_link_in_transaction], 0
	jne	1f
	call	rax
	test	al, al
	jz	1f
	cmp	byte ptr [rbx + database_link_connected], 0
	je	2f
	mov	A1, rbx
	call	buang_koneksi
2:	mov	qword ptr [rbx + database_link_retry_at], 0
	mov	A1, rbx
	mov	A2d, 2006
	lea	A3, [rip + tak_menjawab]
	call	catat_galat
	jmp	7f
1:	PANGGIL	STEADY_NOW
	mov	r12, rax
	cmp	byte ptr [rbx + database_link_connected], 0
	je	3f
	cmp	byte ptr [rbx + database_link_in_transaction], 0
	jne	8f
	sub	rax, [rbx + database_link_last_use]
	movabs	rcx, 5000000000
	cmp	rax, rcx
	jl	8f
	mov	[rbx + database_link_last_use], r12
	mov	A1, rbx
	call	mulai_sibuk
	mov	A1, [rbx + database_link_handle]
	PANGGIL	mysql_ping
	test	eax, eax
	jz	4f
	mov	A1, rbx
	call	buang_koneksi
	mov	A1, rbx
	call	kabari
	mov	qword ptr [rbx + database_link_busy_since], 0
3:	cmp	byte ptr [rbx + database_link_configured], 0
	je	6f
	cmp	byte ptr [rbx + database_link_in_transaction], 0
	jne	6f
	cmp	r12, [rbx + database_link_retry_at]
	jl	6f
	mov	r13d, [rbx + database_config_connect_timeout]
	mov	eax, [rbx + database_config_reconnect_timeout]
	mov	[rbx + database_config_connect_timeout], eax
	mov	A1, rbx
	mov	A2, rbx
	mov	A3d, 1
	call	OPEN
	mov	[rbx + database_config_connect_timeout], r13d
	test	eax, eax
	jnz	8f
	lea	A1, [rbx + database_link_refusal]
	lea	A2, [rbx + database_link_text]
	PANGGIL	STRING_ASSIGN
	PANGGIL	STEADY_NOW
	mov	rcx, [rbx + database_link_retry_delay]
	imul	rdx, rcx, 1000000000
	add	rax, rdx
	mov	[rbx + database_link_retry_at], rax
	add	rcx, rcx
	mov	eax, [rbx + database_config_retry_limit]
	cmp	rcx, rax
	cmovg	rcx, rax
	mov	[rbx + database_link_retry_delay], rcx
	mov	A1, rbx
	call	kabari
6:	mov	A1, rbx
	call	c_galat_bersih
	mov	dword ptr [rbx + database_link_code], 2006
	lea	rax, [rbx + database_link_refusal]
	mov	[rsp + 32], rax
	lea	A1, [rbx + database_link_text]
	lea	A2, [rip + tak_tersambung]
	lea	A3, [rsp + 32]
	call	t_susun
7:	xor	eax, eax
	jmp	9f
4:	mov	qword ptr [rbx + database_link_busy_since], 0
8:	mov	eax, 1
9:	LEPAS	48
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR ENSURE

FUNGSI_JAGA QUERY
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	mov	eax, 1
	cmp	qword ptr [A1 + database_link_perekam], 0
	jne	3f
.Lq1:	call	ENSURE
	test	al, al
	jz	3f
	mov	A1, rbx
	call	mulai_sibuk
	mov	r13, rax
	mov	A1, [rbx + database_link_handle]
	mov	A2, [r12]
	mov	A3, [r12 + STR_panjang]
	PANGGIL	mysql_real_query
	test	eax, eax
	jnz	1f
	mov	A1, [rbx + database_link_handle]
	PANGGIL	mysql_store_result
	test	rax, rax
	jz	1f
	mov	A1, rax
	PANGGIL	mysql_free_result
1:	mov	A1, rbx
	mov	A2, r13
	call	hitung_waktu
	mov	A1, rbx
	call	galat_koneksi
	xor	r12d, r12d
	cmp	[rbx + database_link_code], r12d
	sete	r12b
	je	2f
	mov	A1, rbx
	call	apa_putus
	jne	2f
	mov	A1, rbx
	call	buang_koneksi
.Lq2:
2:	mov	qword ptr [rbx + database_link_busy_since], 0
	mov	eax, r12d
3:	INGAT
	LEPAS	32
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
	LANJUT
.Lq3:	mov	qword ptr [rbx + database_link_busy_since], 0
	mov	A1, rax
	PANGGIL	_Unwind_Resume
	nop
.Lq4:
TABEL_JAGA QUERY
	LEWAT	QUERY, QUERY, .Lq1
	JAGA	QUERY, .Lq1, .Lq2, .Lq3
	LEWAT	QUERY, .Lq2, .Lq4
TABEL_SELESAI QUERY

FUNGSI_JAGA DB_EXECUTE
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	200
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r13, A3
	mov	r14, A4
	mov	r12d, 1
	cmp	qword ptr [A1 + database_link_perekam], 0
	je	1f
	mov	[rsp + 176], A3
	mov	[rsp + 184], A4
	lea	A3, [rsp + 176]
	lea	A4, [rsp + 184]
	add	A1, database_link_recording
	call	[rbx + database_link_pelaksana]
	jmp	4f
1:	mov	A3, A2
	mov	A2, A1
	lea	A1, [rsp + 32]
	call	BUKA_PERINTAH
.Le1:	dec	r12d
	cmp	byte ptr [rsp + 32 + statement_prepared], r12b
	je	3f
	mov	A1, [rsp + 32]
	PANGGIL	mysql_stmt_param_count
	ULONG	eax
	cmp	rax, r14
	jne	2f
	test	r14, r14
	jz	5f
	lea	A1, [rsp + 32]
	mov	A2, r13
	call	statement_bind_param
	test	al, al
	jz	3f
5:	lea	A1, [rsp + 32]
	call	statement_execute
	test	al, al
	jz	3f
	mov	A1, [rsp + 32]
	PANGGIL	mysql_stmt_affected_rows
	mov	[rbx + database_link_affected], rax
	inc	r12d
	jmp	3f
2:	mov	A1, rbx
	mov	A2d, 2031
	lea	A3, [rip + beda_jumlah]
	call	catat_galat
	nop
.Le2:
3:	lea	A1, [rsp + 32]
	call	TUTUP_PERINTAH
4:	mov	eax, r12d
	INGAT
	LEPAS	200
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
	LANJUT
.Le3:	mov	r12, rax
	lea	A1, [rsp + 32]
	call	TUTUP_PERINTAH
	mov	A1, r12
	PANGGIL	_Unwind_Resume
	nop
.Le4:
TABEL_JAGA DB_EXECUTE
	LEWAT	DB_EXECUTE, DB_EXECUTE, .Le1
	JAGA	DB_EXECUTE, .Le1, .Le2, .Le3
	LEWAT	DB_EXECUTE, .Le2, .Le4
TABEL_SELESAI DB_EXECUTE

FUNGSI database_link_begin
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	byte ptr [A1 + database_link_in_transaction], 0
	lea	A2, [rip + sql_mulai]
	call	QUERY
	mov	[rbx + database_link_in_transaction], al
	LEPAS	32
	PULIH	rbx
	ret
AKHIR database_link_begin

FUNGSI database_link_commit
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	cmp	byte ptr [A1 + database_link_connected], 0
	je	1f
	lea	A2, [rip + sql_simpan]
	call	QUERY
	test	al, al
	jnz	2f
	cmp	byte ptr [rbx + database_link_connected], 0
	jne	3f
1:	mov	A1, rbx
	mov	A2d, 2013
	lea	A3, [rip + putus_tengah]
	call	catat_galat
	xor	eax, eax
	jmp	3f
2:	mov	byte ptr [rbx + database_link_in_transaction], 0
3:	LEPAS	32
	PULIH	rbx
	ret
AKHIR database_link_commit

FUNGSI database_link_rollback
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12d, 1
	cmp	byte ptr [A1 + database_link_connected], 0
	je	1f
	lea	A2, [rip + sql_batal]
	call	QUERY
	movzx	r12d, al
	test	al, al
	jnz	1f
	mov	A1, rbx
	call	buang_koneksi
1:	mov	byte ptr [rbx + database_link_in_transaction], 0
	mov	eax, r12d
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
AKHIR database_link_rollback

FUNGSI statement_init
	PROLOG_SELESAI
	mov	A3, A2
	mov	A2, [rip + database_now + database_login_conn]
	jmp	BUKA_PERINTAH
AKHIR statement_init
SAMA_DENGAN statement_init_base, statement_init

FUNGSI BUKA_PERINTAH
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	pxor	xmm0, xmm0
	.irp	v, 0, 48, 64, 80, 96, 112, 128
	movups	[A1 + \v], xmm0
	.endr
	mov	[A1 + statement_conn], A2
	add	A1, statement_query
	mov	A2, [A3]
	mov	A3, [A3 + STR_panjang]
	call	t_buat
	mov	A1, rbx
	LEPAS	32
	PULIH	rbx
	jmp	siapkan
AKHIR BUKA_PERINTAH
SAMA_DENGAN statement_init_base_2, BUKA_PERINTAH

FUNGSI TUTUP_PERINTAH
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	call	lepas_perintah
	.irp	v, statement_params, statement_results, statement_truncated
	mov	A1, [rbx + \v]
	PANGGIL	OPERATOR_DELETE
	.endr
	lea	A1, [rbx + statement_query]
	LEPAS	32
	PULIH	rbx
	jmp	t_hapus
AKHIR TUTUP_PERINTAH
SAMA_DENGAN statement_destroy_base, TUTUP_PERINTAH

FUNGSI_JAGA siapkan, 0
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, [A1 + statement_conn]
	xor	r15d, r15d
	add	A1, statement_query
.Ls1:	call	c_sari
	mov	r13, rax
.Lsi_ulang:
	mov	A1, r12
	call	ENSURE
	movzx	r14d, al
	mov	rax, [r12 + database_link_generation]
	mov	[rbx + statement_generation], rax
	lea	A1, [r12 + database_link_statements]
	mov	A2, r13
	lea	A3, [rbx + statement_query]
	call	c_peta_cari
	mov	rbp, rax
	test	r14d, r14d
	jz	1f
	test	rax, rax
	jz	1f
	cmp	byte ptr [rax + SIMPUL_busy], 0
	jne	1f
	mov	rcx, [rax + SIMPUL_nilai]
	mov	[rbx + statement_pStmt], rcx
	jmp	.Lsi_pakai
1:	mov	A1, r12
	call	RAW
	mov	A1, rax
	PANGGIL	mysql_stmt_init
	mov	[rbx + statement_pStmt], rax
	test	rax, rax
	jz	.Lsi_habis
	mov	A1, r12
	call	mulai_sibuk
	mov	A1, [rbx + statement_pStmt]
	mov	A2, [rbx + statement_query]
	mov	A3, [rbx + statement_query + STR_panjang]
	PANGGIL	mysql_stmt_prepare
	test	eax, eax
	jnz	.Lsi_galat
	test	rbp, rbp
	jnz	.Lsi_siap
	cmp	qword ptr [r12 + database_link_statements + PETA_isi], SQL_TERBANYAK
	jb	5f
	mov	r10, [r12 + database_link_statements + PETA_awal]
2:	cmp	byte ptr [r10 + SIMPUL_busy], 0
	jne	4f
	test	rbp, rbp
	jz	3f
	mov	rax, [r10 + SIMPUL_used]
	cmp	rax, [rbp + SIMPUL_used]
	jae	4f
3:	mov	rbp, r10
4:	mov	r10, [r10]
	test	r10, r10
	jnz	2b
	test	rbp, rbp
	jz	5f
	mov	A1, [rbp + SIMPUL_nilai]
	PANGGIL	mysql_stmt_close
	lea	A1, [r12 + database_link_statements]
	mov	A2, rbp
	call	c_peta_buang
5:	lea	A1, [r12 + database_link_statements]
	mov	A2, r13
	lea	A3, [rbx + statement_query]
	call	c_peta_tambah
	mov	rcx, [rbx + statement_pStmt]
	mov	[rax + SIMPUL_nilai], rcx
.Lsi_pakai:
	mov	byte ptr [rax + SIMPUL_busy], 1
	mov	rcx, [r12 + database_link_tick]
	inc	rcx
	mov	[r12 + database_link_tick], rcx
	mov	[rax + SIMPUL_used], rcx
	add	rax, SIMPUL_nilai
	mov	[rbx + statement_cached], rax
.Lsi_siap:
	mov	eax, 1
	mov	[rbx + statement_prepared], al
	jmp	.Lsi_selesai
.Lsi_galat:
	mov	A1, rbx
	test	r14d, r14d
	jnz	1f
	call	statement_log_conn_error
	jmp	.Lsi_gagal
1:	call	LOG_STMT
	mov	A1, r12
	call	apa_putus
	jne	.Lsi_gagal
	mov	A1, r12
	call	buang_koneksi
	cmp	byte ptr [r12 + database_link_in_transaction], 0
	jne	.Lsi_gagal
	xor	r15d, 1
	jz	.Lsi_gagal
	mov	A1, rbx
	call	lepas_perintah
	mov	qword ptr [r12 + database_link_busy_since], 0
	jmp	.Lsi_ulang
.Lsi_habis:
	PANGGIL	_ZSt17__throw_bad_allocv
	nop
.Ls2:
.Lsi_gagal:
	xor	eax, eax
.Lsi_selesai:
	mov	qword ptr [r12 + database_link_busy_since], 0
	INGAT
	LEPAS	40
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
	LANJUT
.Ls3:	mov	qword ptr [r12 + database_link_busy_since], 0
	mov	A1, rax
	PANGGIL	_Unwind_Resume
	nop
.Ls4:
TABEL_JAGA siapkan
	LEWAT	siapkan, siapkan, .Ls1
	JAGA	siapkan, .Ls1, .Ls2, .Ls3
	LEWAT	siapkan, .Ls2, .Ls4
TABEL_SELESAI siapkan

LOKAL lepas_perintah
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	A1, [rbx + statement_pStmt]
	test	A1, A1
	jz	5f
	mov	r12, [rbx + statement_conn]
	mov	r13, [rbx + statement_cached]
	test	r13, r13
	jz	3f
	mov	rax, [rbx + statement_generation]
	cmp	rax, [r12 + database_link_generation]
	jne	3f
	PANGGIL	mysql_stmt_free_result
	test	al, al
	jnz	2f
	mov	A1, [rbx + statement_pStmt]
	PANGGIL	mysql_stmt_field_count
	cmp	eax, KOLOM_TERBANYAK
	ja	2f
	test	eax, eax
	jz	1f
	mov	A1, [rbx + statement_pStmt]
	lea	A2, [rip + ikatan_kosong]
	PANGGIL	mysql_stmt_bind_result
1:	mov	byte ptr [r13 + database_link_statement_busy], 0
	jmp	4f
2:	lea	A1, [r12 + database_link_statements]
	lea	A2, [r13 - SIMPUL_nilai]
	call	c_peta_buang
	mov	A1, [rbx + statement_pStmt]
3:	PANGGIL	mysql_stmt_close
4:	xor	eax, eax
	mov	[rbx + statement_pStmt], rax
	mov	[rbx + statement_cached], rax
	mov	[rbx + statement_prepared], al
5:	LEPAS	32
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR lepas_perintah

LOKAL salin_ikatan
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	mov	r13d, A3d
	imul	r13, r13, BIND_UKURAN
	mov	A2, r13
	call	c_cadang
	lea	rcx, [rax + r13]
	mov	[rbx + VEC_akhir], rcx
	mov	A3, r13
	mov	A2, r12
	mov	A1, rax
	PANGGIL	memcpy
	LEPAS	32
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR salin_ikatan

FUNGSI statement_bind_param
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	xor	eax, eax
	cmp	[A1 + statement_prepared], al
	je	ikatan_keluar
	mov	A1, [A1]
	PANGGIL	mysql_stmt_param_count
	lea	A1, [rbx + statement_params]
	mov	A2, r12
	mov	A3d, eax
	call	salin_ikatan
	mov	A1, [rbx]
	mov	A2, r12
	PANGGIL	mysql_stmt_bind_param
	jmp	ikatan_selesai
AKHIR statement_bind_param

FUNGSI statement_bind_result
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	xor	eax, eax
	cmp	[A1 + statement_prepared], al
	je	ikatan_keluar
	mov	A1, [A1]
	PANGGIL	mysql_stmt_field_count
	lea	A1, [rbx + statement_results]
	mov	A2, r12
	mov	A3d, eax
	mov	r12d, eax
	call	salin_ikatan
	lea	A1, [rbx + statement_truncated]
	mov	A2, r12
	call	c_cadang
	lea	rcx, [rax + r12]
	mov	[rbx + statement_truncated + VEC_akhir], rcx
	mov	r10, [rbx + statement_results]
	jmp	2f
1:	mov	byte ptr [rax], 0
	cmp	qword ptr [r10 + BIND_error], 0
	jne	4f
	mov	[r10 + BIND_error], rax
4:	inc	rax
	add	r10, BIND_UKURAN
2:	cmp	rax, rcx
	jne	1b
	mov	A1, [rbx]
	mov	A2, [rbx + statement_results]
	PANGGIL	mysql_stmt_bind_result
ikatan_selesai:
	test	al, al
	mov	eax, 1
	jz	ikatan_keluar
	mov	A1, rbx
	call	LOG_STMT
	xor	eax, eax
ikatan_keluar:
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
AKHIR statement_bind_result

FUNGSI statement_execute
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, [A1 + statement_conn]
	cmp	byte ptr [A1 + statement_prepared], 0
	je	8f
	mov	A1, [A1]
	PANGGIL	mysql_stmt_param_count
	ULONG	eax
	imul	rax, rax, BIND_UKURAN
	add	rax, [rbx + statement_params]
	cmp	rax, [rbx + statement_params + VEC_akhir]
	jne	7f
1:	mov	A1, r12
	call	mulai_sibuk
	mov	r13, rax
	mov	A1, [rbx]
	PANGGIL	mysql_stmt_execute
	mov	r14d, eax
	mov	qword ptr [r12 + database_link_busy_since], 0
	mov	A1, r12
	mov	A2, r13
	call	hitung_waktu
	test	r14d, r14d
	jz	6f
	mov	A1, rbx
	call	LOG_STMT
	mov	A1, r12
	call	apa_putus
	jne	8f
	mov	A1, [rbx]
	PANGGIL	mysql_stmt_field_count
	mov	r13d, eax
	mov	A1, r12
	call	buang_koneksi
	mov	A1, r12
	call	kabari
	mov	r14, [rbx + statement_results]
	mov	rax, [rbx + statement_results + VEC_akhir]
	sub	rax, r14
	mov	r14, rax
	jnz	2f
	test	r13d, r13d
	jnz	8f
2:	mov	al, [rbx + statement_retried]
	or	al, [r12 + database_link_in_transaction]
	jnz	8f
	mov	byte ptr [rbx + statement_retried], 1
	mov	A1, rbx
	call	lepas_perintah
	mov	A1, rbx
	call	siapkan
	test	eax, eax
	jz	8f
	mov	A2, [rbx + statement_params]
	cmp	A2, [rbx + statement_params + VEC_akhir]
	je	3f
	mov	A1, [rbx]
	PANGGIL	mysql_stmt_bind_param
	test	al, al
	jnz	8f
3:	test	r14, r14
	jz	1b
	mov	A1, [rbx]
	mov	A2, [rbx + statement_results]
	PANGGIL	mysql_stmt_bind_result
	test	al, al
	jz	1b
	jmp	8f
7:	mov	A1, r12
	mov	A2d, 2031
	lea	A3, [rip + belum_diikat]
	call	catat_galat
	lea	A1, [rip + tanpa_ikatan]
	call	cetak_perintah
8:	xor	eax, eax
	jmp	9f
6:	mov	A1, r12
	call	c_galat_bersih
	mov	eax, 1
9:	LEPAS	40
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR statement_execute

LOKAL cetak_perintah
	RUANG	56
	PROLOG_SELESAI
	lea	rax, [rbx + statement_query]
	mov	[rsp + 32], rax
	lea	A2, [rsp + 32]
	call	a_cetak
	LEPAS	56
	ret
AKHIR cetak_perintah

FUNGSI statement_fetch
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	xor	r12d, r12d
	cmp	[A1 + statement_prepared], r12b
	je	5f
	mov	A1, [A1]
	PANGGIL	mysql_stmt_fetch
	test	eax, eax
	jz	4f
	cmp	eax, TERPOTONG
	je	1f
	cmp	eax, 1
	jne	5f
	mov	A1, rbx
	call	LOG_STMT
	jmp	5f
1:	mov	r10, [rbx + statement_results]
	mov	r11, [rbx + statement_results + VEC_akhir]
	cmp	r10, r11
	je	3f
2:	mov	rax, [r10 + BIND_error]
	cmp	byte ptr [rax], 0
	je	6f
	cmp	dword ptr [r10 + BIND_buffer_length], 0
	jne	3f
	mov	eax, [r10 + BIND_buffer_type]
	cmp	eax, BIND_BLOB
	je	6f
	cmp	eax, BIND_STRING
	jne	3f
6:	add	r10, BIND_UKURAN
	cmp	r10, r11
	jne	2b
4:	inc	r12d
	jmp	5f
3:	lea	A1, [rip + kepanjangan]
	call	cetak_perintah
5:	mov	eax, r12d
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
AKHIR statement_fetch

LOKAL ubah_ukuran
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rax, [A1]
	add	rax, A2
	mov	rbx, rax
	sub	rbx, [A1 + VEC_akhir]
	jbe	1f
	mov	A2, rbx
	call	t_ruang
	mov	A1, rax
	xor	A2d, A2d
	mov	A3, rbx
	PANGGIL	memset
	jmp	2f
1:	mov	[A1 + VEC_akhir], rax
2:	LEPAS	32
	PULIH	rbx
	ret
AKHIR ubah_ukuran

FUNGSI FETCH_BLOB
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	RUANG_BIND(2)
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12d, A2d
	mov	r14, A4
	mov	r13, A3
	ULONG	r13d
	mov	A1, A4
	mov	A2, r13
	call	ubah_ukuran
	test	r13, r13
	jz	1f
	lea	A1, [rsp + 32]
	mov	A2, r14
	mov	A3d, C_VEKTOR
	call	c_ikat_satu
	lea	rcx, [rsp + 32 + BIND_UKURAN]
	mov	qword ptr [rcx], 0
	mov	[rax + BIND_length], rcx
	mov	A2, rax
	mov	A1, [rbx]
	mov	A3d, r12d
	xor	A4d, A4d
	PANGGIL	mysql_stmt_fetch_column
	test	eax, eax
	jz	1f
	mov	A1, rbx
	call	LOG_STMT
	xor	eax, eax
	jmp	2f
1:	mov	eax, 1
2:	LEPAS	RUANG_BIND(2)
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR FETCH_BLOB

FUNGSI LOG_STMT
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, [A1 + statement_conn]
	mov	A1, [A1]
	PANGGIL	mysql_stmt_errno
	mov	[r12 + database_link_code], eax
	mov	A1, [rbx]
	PANGGIL	mysql_stmt_error
	lea	A1, [r12 + database_link_text]
	mov	A2, rax
	PANGGIL	STRING_ISI_C
	mov	A1, rbx
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	jmp	statement_log_conn_error
AKHIR LOG_STMT

FUNGSI statement_log_conn_error
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	72
	PROLOG_SELESAI
	mov	rbx, [A1 + statement_conn]
	add	A1, statement_query
	mov	[rsp + 48], A1
	mov	eax, [rbx + database_link_code]
	cmp	eax, KEMBAR
	je	9f
	mov	[rsp + 32], rax
	lea	rax, [rbx + database_link_text]
	mov	[rsp + 40], rax
	lea	r12, [rip + galat]
	mov	A1, rbx
	call	apa_putus
	jne	2f
	PANGGIL	STEADY_NOW
	mov	rcx, rax
	sub	rcx, [rbx + database_link_outage_logged]
	movabs	rdx, 10000000000
	cmp	rcx, rdx
	jl	8f
	mov	[rbx + database_link_outage_logged], rax
	mov	eax, [rbx + database_link_outage_hidden]
	mov	[rsp + 56], rax
	mov	dword ptr [rbx + database_link_outage_hidden], 0
	lea	rcx, [rip + galat_berulang]
	test	eax, eax
	cmovnz	r12, rcx
2:	mov	A1, r12
	lea	A2, [rsp + 32]
	call	a_cetak
	jmp	9f
8:	inc	dword ptr [rbx + database_link_outage_hidden]
9:	LEPAS	72
	PULIH	r12
	PULIH	rbx
	ret
AKHIR statement_log_conn_error

.macro PEMBUAT_IKATAN jenis, nama, lain:vararg
FUNGSI \nama
	PROLOG_SELESAI
	mov	A3d, \jenis
	jmp	c_ikat_satu
AKHIR \nama
	.ifnb \lain
	SAMA_DENGAN \lain, \nama
	.endif
.endm

FUNGSI bind_size
	PROLOG_SELESAI
	mov	r10d, [A1 + BIND_buffer_type]
	mov	eax, 4
	cmp	r10d, BIND_LONG
	je	1f
	cmp	r10d, BIND_FLOAT
	je	1f
	add	eax, eax
	cmp	r10d, BIND_LONGLONG
	je	1f
	mov	eax, [A1 + BIND_buffer_length]
1:	ret
AKHIR bind_size

FUNGSI database_login_disconnect
	PROLOG_SELESAI
	mov	A1, [A1 + database_login_conn]
	jmp	database_link_close
AKHIR database_login_disconnect

#define LL_BERKAS 72
#define LL_RUANG ((LL_BERKAS+IFSTREAM_UKURAN+15)/16*16)
FUNGSI database_login_load_login
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	LL_RUANG
	PROLOG_SELESAI
	mov	rbx, A1
	lea	A1, [rsp + LL_BERKAS]
	lea	A2, [rip + berkas_login]
	mov	A3d, 8
	PANGGIL	_ZNSt14basic_ifstreamIcSt11char_traitsIcEEC1EPKcSt13_Ios_Openmode
	lea	A1, [rsp + LL_BERKAS]
	PANGGIL	_ZNKSt14basic_ifstreamIcSt11char_traitsIcEE7is_openEv
	movzx	r12d, al
	test	al, al
	jz	1f
	mov	A1, rbx
	lea	A2, [rsp + LL_BERKAS]
	call	database_config_parse
1:	lea	A1, [rsp + LL_BERKAS]
	PANGGIL	_ZNSt14basic_ifstreamIcSt11char_traitsIcEED1Ev
	test	r12d, r12d
	jnz	9f
	lea	A1, [rip + nama_env + 11]
	PANGGIL	getenv
	test	rax, rax
	jnz	9f
	lea	A1, [rip + nama_env]
	PANGGIL	getenv
	test	rax, rax
	jnz	9f
	mov	[rsp + 64], rbx
	mov	eax, [rbx + database_config_port]
	mov	[rsp + 72], rax
	lea	rax, [rbx + database_config_user]
	mov	[rsp + 80], rax
	lea	rax, [rbx + database_config_passwd]
	mov	[rsp + 88], rax
	lea	A1, [rsp + 32]
	lea	A2, [rip + isi_login]
	lea	A3, [rsp + 64]
	call	t_susun_baru
	lea	A1, [rip + berkas_login]
	lea	A2, [rip + mode_tulis]
	PANGGIL	fopen
	mov	r13, rax
	test	rax, rax
	jz	2f
	mov	A1, [rsp + 32]
	mov	A2, rax
	PANGGIL	fputs
	mov	r12d, eax
	mov	A1, r13
	PANGGIL	fclose
	or	r12d, eax
	lea	A1, [rip + berkas_login]
	mov	A2d, 0600
	PANGGIL	chmod
	or	r12d, eax
	jns	3f
2:	lea	A1, [rip + login_gagal]
	xor	A2d, A2d
	call	a_cetak
3:	lea	A1, [rsp + 32]
	call	t_hapus
9:	mov	A1, rbx
	LEPAS	LL_RUANG
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	jmp	database_config_parse_env
AKHIR database_login_load_login

#define SD_tempat 32
#define SD_sql 80
#define SD_konf 112
#define SD_RUANG ((SD_konf+database_config_UKURAN+15)/16*16)
FUNGSI_JAGA SAMBUNG_DB
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	SD_RUANG
	PROLOG_SELESAI
	mov	rbx, A1
	mov	eax, database_config_UKURAN - 8
1:	mov	rcx, [rbx + rax]
	mov	[rsp + SD_konf + rax], rcx
	sub	eax, 8
	jns	1b
	mov	dword ptr [rsp + SD_konf + database_config_io_timeout], 600
	mov	r12d, 1
	xor	r13d, r13d
.Lm1:
.Lsd_lagi:
	mov	A3d, 1
	call	buka_sementara
	test	eax, eax
	jnz	.Lsd_terbuka
	mov	eax, [rip + penyiapan + database_link_code]
	cmp	eax, 1049
	jne	3f
	test	r13d, r13d
	jnz	3f
	inc	r13d
	xor	A3d, A3d
	call	buka_sementara
	test	eax, eax
	jz	2f
	lea	rax, [rbx + database_config_schema]
	mov	[rsp + SD_tempat], rax
	lea	A1, [rsp + SD_sql]
	lea	A2, [rip + buat_db]
	lea	A3, [rsp + SD_tempat]
	call	t_susun_baru
	lea	A1, [rip + penyiapan]
	lea	A2, [rsp + SD_sql]
	call	QUERY
	mov	[rsp + SD_tempat], eax
	lea	A1, [rsp + SD_sql]
	call	t_hapus
	cmp	byte ptr [rsp + SD_tempat], 0
	jne	.Lsd_lagi
2:	lea	rax, [rbx + database_config_schema]
	mov	[rsp + SD_tempat], rax
	lea	rax, [rip + penyiapan + database_link_text]
	mov	[rsp + SD_tempat + 8], rax
	lea	A1, [rip + tanpa_db]
	jmp	.Lsd_gagal
3:	mov	[rsp + SD_tempat], rbx
	mov	[rsp + SD_tempat + 24], rax
	mov	eax, [rbx + database_config_port]
	mov	[rsp + SD_tempat + 8], rax
	mov	[rsp + SD_tempat + 16], r12
	lea	rax, [rip + penyiapan + database_link_text]
	mov	[rsp + SD_tempat + 32], rax
	lea	A1, [rip + gagal_sambung]
	lea	A2, [rsp + SD_tempat]
	call	a_cetak
	mov	A1d, [rsp + SD_tempat + 24]
	call	JENIS_GALAT
	cmp	eax, PERMANEN
	je	.Lsd_tolak
	inc	r12d
	cmp	r12d, 6
	je	.Lsd_tolak
	mov	qword ptr [rsp + SD_tempat], 1
	mov	qword ptr [rsp + SD_tempat + 8], 0
4:	lea	A1, [rsp + SD_tempat]
	mov	A2, A1
	PANGGIL	NANOSLEEP
	test	eax, eax
	jnz	4b
	jmp	.Lsd_lagi

.Lsd_terbuka:
	lea	A1, [rip + penyiapan]
	call	periksa_skema
	test	eax, eax
	jz	.Lsd_tolak
	lea	A1, [rip + penyiapan]
	PANGGIL	rescue_resume
	test	al, al
	jz	.Lsd_tolak
	call	tutup_penyiapan
	mov	A1, [rbx + database_login_conn]
	mov	A2, rbx
	mov	A3d, 1
	call	OPEN
	mov	r12d, eax
	mov	[rsp + SD_tempat], rbx
	mov	eax, [rbx + database_config_port]
	mov	[rsp + SD_tempat + 8], rax
	lea	A1, [rip + tersambung]
	test	r12d, r12d
	jnz	.Lsd_kabar
	mov	rax, [rbx + database_login_conn]
	add	rax, database_link_text
	mov	[rsp + SD_tempat], rax
	lea	A1, [rip + gagal_main]
.Lsd_gagal:
	xor	r12d, r12d
.Lsd_kabar:
	lea	A2, [rsp + SD_tempat]
	call	a_cetak
	jmp	5f
.Lsd_tolak:
	xor	r12d, r12d
.Lm2:
5:	call	tutup_penyiapan
	mov	eax, r12d
	INGAT
	LEPAS	SD_RUANG
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
	LANJUT
.Lm3:	mov	rbx, rax
	call	tutup_penyiapan
	mov	A1, rbx
	PANGGIL	_Unwind_Resume
	nop
.Lm4:
TABEL_JAGA SAMBUNG_DB
	LEWAT	SAMBUNG_DB, SAMBUNG_DB, .Lm1
	JAGA	SAMBUNG_DB, .Lm1, .Lm2, .Lm3
	LEWAT	SAMBUNG_DB, .Lm2, .Lm4
TABEL_SELESAI SAMBUNG_DB

LOKAL buka_sementara
	PROLOG_SELESAI
	lea	A1, [rip + penyiapan]
	lea	A2, [rsp + 8 + SD_konf]
	jmp	OPEN
AKHIR buka_sementara

LOKAL tutup_penyiapan
	PROLOG_SELESAI
	lea	A1, [rip + penyiapan]
	xor	eax, eax
	mov	[A1 + database_link_retry_at], rax
	mov	[A1 + database_link_outage_logged], rax
	mov	[A1 + database_link_outage_hidden], eax
	jmp	database_link_close
AKHIR tutup_penyiapan

#define PS_tempat 32
#define PS_baris 80
#define PS_sql 112
#define PS_kabar 144
LOKAL skema_baca
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	48
	PROLOG_SELESAI
	mov	rbp, A2
	lea	r12, [rsp + 96 + PS_baris]
	mov	rax, [r12]
	mov	qword ptr [r12 + STR_panjang], 0
	mov	byte ptr [rax], 0
	mov	A1, rbx
	call	RAW
	mov	A1, rax
	mov	A2, [rbp]
	PANGGIL	mysql_query
	test	eax, eax
	jnz	8f
	mov	A1, [rbx + database_link_handle]
	PANGGIL	mysql_store_result
	mov	rbp, rax
	test	rax, rax
	jz	8f
	mov	A1, rax
	PANGGIL	mysql_num_fields
	mov	r13d, eax
1:	mov	A1, rbp
	PANGGIL	mysql_fetch_row
	mov	r14, rax
	test	rax, rax
	jz	4f
	xor	r15d, r15d
	jmp	3f
2:	mov	r10, [r14 + r15 * 8]
	inc	r15d
	lea	rax, [rip + bom + 3]
	test	r10, r10
	cmovz	r10, rax
	mov	[rsp + 40], r10
	mov	A1, r10
	PANGGIL	strlen
	lea	A3, [rax + 1]
	mov	A2, [rsp + 40]
	mov	A1, r12
	PANGGIL	STRING_APPEND
3:	cmp	r15d, r13d
	jb	2b
	jmp	1b
4:	mov	A1, rbp
	PANGGIL	mysql_free_result
	mov	eax, 1
	jmp	9f
8:	mov	A1, [rbx + database_link_handle]
	PANGGIL	mysql_error
	mov	[rsp + 40], rax
	mov	A1, rax
	PANGGIL	strlen
	mov	[rsp + 32], rax
	lea	A1, [rip + periksa_gagal]
	lea	A2, [rsp + 32]
	call	a_cetak
	xor	eax, eax
9:	LEPAS	48
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	test	eax, eax
	ret
AKHIR skema_baca

LOKAL sel_sama
	PROLOG_SELESAI
	mov	ecx, 1
sel_sama_n:
1:	mov	al, [r10]
	cmp	al, [r11]
	jne	2f
	inc	r10
	inc	r11
	test	al, al
	jnz	1b
	dec	ecx
	jnz	1b
2:	ret
AKHIR sel_sama

LOKAL sel_lewat
	PROLOG_SELESAI
	test	ecx, ecx
	jz	2f
1:	mov	al, [r10]
	inc	r10
	test	al, al
	jnz	1b
	dec	ecx
	jnz	1b
2:	ret
AKHIR sel_lewat

LOKAL sel_tempat
	PROLOG_SELESAI
	mov	r13, [rsp + 8 + PS_baris]
	mov	r14, [rsp + 8 + PS_baris + STR_panjang]
	add	r14, r13
	lea	r11, [rsp + 8 + PS_tempat]
	mov	r15, r12
sel_letak:
1:	mov	[r11 + 8], r15
	or	rax, -1
2:	inc	rax
	cmp	byte ptr [r15 + rax], 0
	jne	2b
	mov	[r11], rax
	lea	r15, [r15 + rax + 1]
	add	r11, 16
	dec	ecx
	jnz	1b
	ret
AKHIR sel_tempat

LOKAL periksa_skema
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	168
	PROLOG_SELESAI
	mov	rbx, A1
	STR_KOSONG rsp + PS_baris
	STR_KOSONG rsp + PS_sql

	lea	A2, [rip + sql_tabel]
	call	skema_baca
	jz	.Lps_gagal
	lea	r12, [rip + skema_tabel]
.Lps_tabel:
	mov	ecx, 1
	call	sel_tempat
	mov	rbp, r15
1:	cmp	r13, r14
	je	3f
	mov	r10, r13
	mov	r11, r12
	call	sel_sama
	je	2f
	mov	r10, r13
	mov	ecx, 2
	call	sel_lewat
	mov	r13, r10
	jmp	1b
2:	mov	r15, r10
	lea	r11, [rip + innodb]
	call	sel_sama
	je	4f
	lea	r11, [rsp + PS_tempat + 16]
	call	sel_letak
	lea	A1, [rip + bukan_innodb]
	lea	A2, [rsp + PS_tempat]
	call	a_cetak
	jmp	4f
3:	movzx	eax, word ptr [rbp]
	mov	[rsp + PS_tempat], rax
	lea	rcx, [rbp + 2]
	mov	[rsp + PS_tempat + 8], rcx
	lea	A2, [rip + apa_adanya]
	call	skema_ubah
	jz	.Lps_gagal
4:	movzx	eax, word ptr [rbp]
	lea	r12, [rbp + rax + 3]
	cmp	byte ptr [r12], 0
	jne	.Lps_tabel

	lea	A2, [rip + sql_kolom]
	call	skema_baca
	jz	.Lps_gagal
	lea	r12, [rip + skema_kolom + 4]
.Lps_kolom:
	mov	ecx, 3
	call	sel_tempat
	lea	rbp, [rip + tambah_kolom]
1:	cmp	r13, r14
	je	3f
	mov	r10, r13
	mov	r11, r12
	mov	ecx, 2
	call	sel_sama_n
	je	2f
	mov	r10, r13
	mov	ecx, 3
	call	sel_lewat
	mov	r13, r10
	jmp	1b
2:	cmp	byte ptr [r10], 0
	je	5f
	mov	A1, r10
	xor	A2d, A2d
	mov	A3d, 10
	PANGGIL	strtoull
	mov	ecx, [r12 - 4]
	cmp	rax, rcx
	jae	5f
	lea	A1, [rip + melebarkan]
	lea	A2, [rsp + PS_tempat]
	call	a_cetak
	lea	rbp, [rip + ubah_kolom]
3:	mov	A2, rbp
	call	skema_ubah
	jnz	5f
	lea	rax, [rip + tambah_kolom]
	cmp	rbp, rax
	je	.Lps_gagal
	lea	A1, [rip + tetap_sempit]
	xor	A2d, A2d
	call	a_cetak
5:	lea	r12, [r15 + 4]
	cmp	dword ptr [r15], -1
	jne	.Lps_kolom

	lea	A2, [rip + sql_indeks]
	call	skema_baca
	jz	.Lps_gagal
	lea	r12, [rip + skema_indeks + 1]
.Lps_indeks:
	mov	ecx, 2
	call	sel_tempat
	jmp	2f
1:	mov	r10, r13
	mov	ecx, 5
	call	sel_lewat
	mov	r13, r10
2:	cmp	r13, r14
	je	6f
	mov	r10, r13
	mov	r11, r12
	call	sel_sama
	jne	1b
	mov	rdx, r11
	inc	ecx
	call	sel_lewat
	mov	r8, r10
	inc	ecx
	call	sel_lewat
	cmp	word ptr [r10], '1'
	jne	1b
	add	r10, 2
	mov	r11, rdx
	call	sel_sama
	jne	1b
	cmp	byte ptr [r12 - 1], 0
	je	9f
	cmp	word ptr [r8], '0'
	jne	1b
	mov	r9, [rsp + PS_baris]
3:	mov	r10, r9
	mov	r11, r13
	mov	ecx, 2
	call	sel_sama_n
	jne	4f
	inc	ecx
	call	sel_lewat
	cmp	word ptr [r10], '2'
	je	1b
4:	mov	r10, r9
	mov	ecx, 5
	call	sel_lewat
	mov	r9, r10
	cmp	r9, r14
	jne	3b
	jmp	9f
6:	lea	A2, [rip + tambah_unik]
	lea	rax, [rip + tambah_indeks]
	cmp	byte ptr [r12 - 1], 0
	cmove	A2, rax
	call	skema_ubah
	jnz	9f
	cmp	byte ptr [r12 - 1], 0
	je	9f
	lea	A1, [rip + harus_unik]
	lea	A2, [rsp + PS_tempat]
	call	a_cetak
.Lps_gagal:
	xor	ebx, ebx
	jmp	.Lps_selesai
9:	lea	r12, [r15 + 1]
	cmp	byte ptr [r15], -1
	jne	.Lps_indeks
	mov	ebx, 1
.Lps_selesai:
	lea	A1, [rsp + PS_baris]
	call	t_hapus
	lea	A1, [rsp + PS_sql]
	call	t_hapus
	mov	eax, ebx
	LEPAS	168
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR periksa_skema

LOKAL skema_ubah
	SIMPAN	rbp
	RUANG	32
	PROLOG_SELESAI
	lea	rbp, [rsp + 48 + PS_sql]
	mov	rax, [rbp]
	mov	qword ptr [rbp + STR_panjang], 0
	mov	byte ptr [rax], 0
	mov	A1, rbp
	lea	A3, [rsp + 48 + PS_tempat]
	call	t_susun
	mov	A1, rbx
	mov	A2, rbp
	call	QUERY
	test	al, al
	jnz	1f
	lea	A2, [rsp + 48 + PS_kabar]
	lea	rax, [rbx + database_link_text]
	mov	[A2], rax
	mov	[A2 + 8], rbp
	lea	A1, [rip + ubah_gagal]
	call	a_cetak
	xor	eax, eax
1:	LEPAS	32
	PULIH	rbp
	test	al, al
	ret
AKHIR skema_ubah
