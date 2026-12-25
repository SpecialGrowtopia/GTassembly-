#include "database.inc"

#define TERBANYAK 1024
#define EMBER 1024
#define DETIK 1000000000
#define TUTUP database_link_close
#define STORE rescue_store
#define OFFLINE save_queue_offline

#define E_next 0
#define E_prev 8
#define E_rantai 16
#define E_sari 24
#define E_kunci 32
#define E_kerja 64
#define E_pengurus 80
#define E_pelaksana 88
#define E_kalah 96
#define E_gagal 100
#define E_aman 101
#define E_UKURAN 104

	.data
	.p2align 3
kunci:		.quad	-1
bangun:		.quad	-1
bergerak:	.quad	-1
antrean:	.quad	antrean, antrean
banyak:		.quad	0
berjalan:	.quad	0
banyak_jalan:	.quad	0
rusak:		.quad	0
jumlah:		.quad	0, 0, 0
batas_akhir:	.quad	0
pekerja:	.quad	0
ditahan:	.long	0
penunggu:	.long	0
aktif:		.byte	0
berhenti:	.byte	0
periksa:	.byte	0
berkas_ada:	.byte	0
hilang:		.byte	0
telantar:	.byte	0
tak_terjangkau:	.byte	0
	.p2align 3
koneksi:
	KONEKSI_AWAL koneksi
	.lcomm	ember, EMBER * 8

	DATA_TETAP
RESEP belum_tersambung
	TEKS	"[db] koneksi penulis belum tersambung, dicoba lagi: "
	TEKS_STR 0
	RESEP_SELESAI
RESEP dilewati
	TEKS	"[db] simpanan \""
	TEKS_STR 0
	TEKS	"\" gagal dan dilewati: "
	TEKS_STR 1
	RESEP_SELESAI
RESEP dilewati_saja
	TEKS	"[db] simpanan \""
	TEKS_STR 0
	TEKS	"\" gagal dan dilewati: ditolak oleh pekerjaannya"
	RESEP_SELESAI
RESEP ditaruh
	TEKS	"[db] database tidak menjawab: "
	ANGKA_I64 0
	TEKS	" simpanan ditaruh di simpanan_darurat.bin, penulisan ke database tetap dicoba"
	RESEP_SELESAI
RESEP menjawab_lagi
	TEKS	"[db] database menjawab lagi sesudah "
	ANGKA_I64 0
	TEKS	" detik, "
	ANGKA_I64 1
	TEKS	" simpanan yang tertahan ditulis sekarang"
	RESEP_SELESAI
RESEP tidak_tersimpan
	TEKS	"[db] simpanan \""
	TEKS_STR 0
	TEKS	"\" TIDAK tersimpan: "
	TEKS_STR 1
	RESEP_SELESAI
RESEP ada_di_berkas
	TEKS	"[db] "
	ANGKA_I64 0
	TEKS	" simpanan belum tertulis di database: "
	TEKS_STR 1
	TEKS	". isinya ada di simpanan_darurat.bin dan ditulis saat server menyala lagi"
	RESEP_SELESAI
RESEP tak_bisa_dihubungi
	TEKS	"[db] database tidak bisa dihubungi, "
	ANGKA_I64 0
	TEKS	" simpanan ditahan di memori dan terus dicoba: "
	TEKS_STR 1
	RESEP_SELESAI
RESEP diulang
	TEKS	"[db] "
	ANGKA_I64 0
	TEKS	" simpanan diulang: "
	TEKS_STR 1
	RESEP_SELESAI
RESEP sempat_ditulis
	TEKS	"[db] semua simpanan sempat ditulis ke database, simpanan_darurat.bin dihapus"
	RESEP_SELESAI
RESEP penuh
	TEKS	"[db] antrean simpanan penuh, permainan menunggu database"
	RESEP_SELESAI
RESEP tertahan
	TEKS	"[db] simpanan \""
	TEKS_STR 0
	TEKS	"\" masih tertahan karena database tidak menjawab"
	RESEP_SELESAI
RESEP belum_selesai
	TEKS	"[db] simpanan \""
	TEKS_STR 0
	TEKS	"\" belum selesai dalam 5 detik"
	RESEP_SELESAI
RESEP kuras_lama
	TEKS	"[db] "
	ANGKA_I64 0
	TEKS	" simpanan belum selesai dalam 30 detik"
	RESEP_SELESAI
	.text
SQL sql_titik, "SAVEPOINT pekerjaan"
SQL sql_mundur, "ROLLBACK TO SAVEPOINT pekerjaan"

LOKAL tutup_kunci
	PROLOG_SELESAI
	lea	A1, [rip + kunci]
	LOMPAT	pthread_mutex_lock
AKHIR tutup_kunci
LOKAL buka_kunci
	PROLOG_SELESAI
	lea	A1, [rip + kunci]
	LOMPAT	pthread_mutex_unlock
AKHIR buka_kunci
LOKAL bangunkan
	PROLOG_SELESAI
	lea	A1, [rip + bangun]
	LOMPAT	pthread_cond_signal
AKHIR bangunkan
LOKAL kabarkan
	PROLOG_SELESAI
	lea	A1, [rip + bergerak]
	LOMPAT	pthread_cond_broadcast
AKHIR kabarkan

LOKAL hapus_entri
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	call	buang_kerja
	lea	A1, [rbx + E_kunci]
	call	t_hapus
	mov	A1, rbx
	LEPAS	32
	PULIH	rbx
	LOMPAT	OPERATOR_DELETE
AKHIR hapus_entri

LOKAL buang_kerja
	PROLOG_SELESAI
	mov	rax, [A1 + E_pengurus]
	test	rax, rax
	jz	1f
	mov	qword ptr [A1 + E_pengurus], 0
	add	A1, E_kerja
	mov	A2, A1
	mov	A3d, 3
	jmp	rax
1:	ret
AKHIR buang_kerja

LOKAL hapus_daftar
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	jmp	2f
1:	mov	A1, rbx
	mov	rbx, [rbx]
	call	hapus_entri
2:	test	rbx, rbx
	jnz	1b
	LEPAS	32
	PULIH	rbx
	ret
AKHIR hapus_daftar

LOKAL sekelompok
	RUANG	40
	PROLOG_SELESAI
	mov	A3, [A2 + STR_panjang]
	mov	rax, [A1 + STR_panjang]
	mov	A1, [A1]
	cmp	rax, A3
	jb	8f
	je	1f
	cmp	byte ptr [A1 + A3], ':'
	jne	8f
1:	mov	A2, [A2]
	PANGGIL	memcmp
	test	eax, eax
	sete	al
	movzx	eax, al
	jmp	9f
8:	xor	eax, eax
9:	LEPAS	40
	ret
AKHIR sekelompok

LOKAL tidak_menunggu
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	40
	PROLOG_SELESAI
	mov	r12, A1
	mov	r13, [A1 + STR_panjang]
	mov	rax, [A1]
	movzx	r14d, byte ptr [rax + r13 - 1]
	lea	rbx, [rip + antrean]
1:	mov	rbx, [rbx]
	lea	rax, [rip + antrean]
	cmp	rbx, rax
	jne	2f
	mov	rbx, [rip + berjalan]
2:	test	rbx, rbx
	jz	7f
3:	cmp	[rbx + E_kunci + STR_panjang], r13
	jb	1b
	mov	rcx, [rbx + E_kunci]
	test	r13, r13
	jz	4f
	cmp	[rcx + r13 - 1], r14b
	jne	1b
4:	lea	A1, [rbx + E_kunci]
	mov	A2, r12
	call	sekelompok
	test	eax, eax
	jz	1b
	xor	eax, eax
	jmp	8f
7:	mov	eax, 1
8:	LEPAS	40
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR tidak_menunggu
LOKAL ada_tempat
	PROLOG_SELESAI
	xor	eax, eax
	cmp	qword ptr [rip + banyak], TERBANYAK
	setb	al
	ret
AKHIR ada_tempat

LOKAL tunggu_sampai
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	64
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	mov	eax, A3d
	imul	r13, rax, 1000000
	mov	A1, A2
	call	rbx
	test	eax, eax
	jnz	3f
	inc	dword ptr [rip + penunggu]
	call	bangunkan
	PANGGIL	STEADY_NOW
	add	r13, rax
1:	mov	A1, r12
	call	rbx
	test	eax, eax
	jnz	2f
	PANGGIL	STEADY_NOW
	mov	[rsp + 48], rax
	PANGGIL	_ZNSt6chrono3_V212system_clock3nowEv
	add	rax, r13
	sub	rax, [rsp + 48]
	xor	edx, edx
	mov	ecx, DETIK
	div	rcx
	mov	[rsp + 32], rax
	mov	[rsp + 40], rdx
	lea	A1, [rip + bergerak]
	lea	A2, [rip + kunci]
	lea	A3, [rsp + 32]
	PANGGIL	pthread_cond_timedwait64
	PANGGIL	STEADY_NOW
	cmp	rax, r13
	jl	1b
	mov	A1, r12
	call	rbx
2:	dec	dword ptr [rip + penunggu]
3:	LEPAS	64
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR tunggu_sampai

FUNGSI_JAGA coba_tulis, 0
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	88
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	mov	r13d, A3d
	STR_KOSONG rsp + 48
	call	database_link_begin
	test	al, al
	jz	.Lct_ulangi
	jmp	.Lct_berikut
.Lct_satu:
	cmp	byte ptr [r12 + E_gagal], 0
	jne	.Lct_lewat
	test	r13d, r13d
	jz	1f
	mov	A1, rbx
	lea	A2, [rip + sql_titik]
	call	QUERY
	test	al, al
	jz	.Lct_ulangi
1:	mov	A1, rbx
	call	c_galat_bersih
	cmp	qword ptr [r12 + E_pengurus], 0
	je	7f
	lea	A1, [r12 + E_kerja]
	mov	A2, rbx
.Lc1:	call	[r12 + E_pelaksana]
	test	al, al
	jnz	.Lct_lewat
	lea	r14, [rbx + database_link_text]
	jmp	.Lct_gagal
7:	PANGGIL	_ZSt25__throw_bad_function_callv
	nop
.Lc2:
.Lct_gagal:
	mov	A1d, [rbx + database_link_code]
	call	JENIS_GALAT
	cmp	eax, ULANGI
	je	.Lct_selesai
	cmp	eax, PUTUS
	jne	2f
	inc	dword ptr [r12 + E_kalah]
	cmp	dword ptr [r12 + E_kalah], 20
	jl	.Lct_selesai
2:	mov	eax, PERMANEN
	test	r13d, r13d
	jz	.Lct_selesai
	mov	byte ptr [r12 + E_gagal], 1
	lea	rax, [r12 + E_kunci]
	mov	[rsp + 32], rax
	mov	[rsp + 40], r14
	lea	A1, [rip + dilewati]
	lea	rax, [rip + dilewati_saja]
	cmp	qword ptr [r14 + STR_panjang], 0
	cmove	A1, rax
	lea	A2, [rsp + 32]
	call	a_cetak
	mov	A1, rbx
	lea	A2, [rip + sql_mundur]
	call	QUERY
	test	al, al
	jz	.Lct_ulangi
.Lct_lewat:
	mov	r12, [r12]
.Lct_berikut:
	test	r12, r12
	jnz	.Lct_satu
	mov	A1, rbx
	call	database_link_commit
	movzx	ecx, al
	xor	eax, eax
	test	ecx, ecx
	jnz	.Lct_selesai
.Lct_ulangi:
	mov	A1d, [rbx + database_link_code]
	call	JENIS_GALAT
	mov	ecx, ULANGI
	cmp	eax, PUTUS
	cmovne	eax, ecx
.Lct_selesai:
	mov	r12d, eax
	lea	A1, [rsp + 48]
	call	t_hapus
	mov	eax, r12d
	INGAT
	LEPAS	88
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
	LANJUT
.Lc3:	mov	A1, rax
	PANGGIL	__cxa_begin_catch
	mov	A1, rax
	mov	rax, [rax]
	call	[rax + 16]
	lea	r14, [rsp + 48]
	mov	A1, r14
	mov	A2, rax
	PANGGIL	STRING_ISI_C
	PANGGIL	__cxa_end_catch
	mov	A1, rbx
	call	c_galat_bersih
	jmp	.Lct_gagal
.Lc4:
TABEL_JAGA coba_tulis
	LEWAT	coba_tulis, coba_tulis, .Lc1
	JAGA	coba_tulis, .Lc1, .Lc2, .Lc3, 1
	LEWAT	coba_tulis, .Lc2, .Lc4
TABEL_SELESAI coba_tulis, _ZTISt9exception

LOKAL boleh_diselamatkan
	PROLOG_SELESAI
	cmp	byte ptr [rbx + E_gagal], 0
	jne	1f
	mov	rax, [rbx + E_kunci]
	mov	ecx, [rax]
	cmp	ecx, 0x72656570
	je	2f
	cmp	ecx, 0x6c726f77
	jne	1f
	cmp	word ptr [rax + 4], 0x3a64
1:	ret
2:	cmp	byte ptr [rax + 4], ':'
	ret
AKHIR boleh_diselamatkan

LOKAL selamatkan
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	64
	PROLOG_SELESAI
	mov	r12, A1
	xor	eax, eax
	mov	[rsp + 32], rax
	mov	[rsp + 40], rax
	mov	[rsp + 48], rax
	call	tutup_kunci
	cmp	byte ptr [rip + berhenti], 0
	je	9f
	cmp	byte ptr [rip + berkas_ada], 0
	jne	9f
	mov	rbx, r12
	call	kumpulkan
	mov	rbx, [rip + antrean]
	call	kumpulkan
	mov	rax, [rsp + 40]
	sub	rax, [rsp + 32]
	jz	9f
	shr	rax, 3
	mov	r13, rax
	lea	A1, [rsp + 32]
	PANGGIL	STORE
	test	rax, rax
	jz	8f
	mov	byte ptr [rip + berkas_ada], 1
	mov	rax, [rsp + 32]
1:	mov	rcx, [rax]
	add	rax, 8
	mov	byte ptr [rcx - E_kerja + E_aman], 1
	cmp	rax, [rsp + 40]
	jne	1b
	mov	[rsp + 56], r13
	lea	A1, [rip + ditaruh]
	lea	A2, [rsp + 56]
	call	a_cetak
8:	mov	A1, [rsp + 32]
	PANGGIL	OPERATOR_DELETE
9:	call	buka_kunci
	LEPAS	64
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR selamatkan

LOKAL kumpulkan
	SIMPAN	r12
	RUANG	32
	PROLOG_SELESAI
	lea	r12, [rip + antrean]
	jmp	3f
1:	call	boleh_diselamatkan
	jne	2f
	lea	A1, [rsp + 48 + 32]
	mov	A2d, 8
	call	t_ruang
	lea	rcx, [rbx + E_kerja]
	mov	[rax], rcx
2:	mov	rbx, [rbx]
3:	test	rbx, rbx
	jz	4f
	cmp	rbx, r12
	jne	1b
4:	LEPAS	32
	PULIH	r12
	ret
AKHIR kumpulkan

LOKAL panjang_daftar
	PROLOG_SELESAI
	xor	eax, eax
	jmp	2f
1:	inc	rax
	mov	A1, [A1]
2:	test	A1, A1
	jnz	1b
	ret
AKHIR panjang_daftar

LOKAL tulis_semua
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	120
	PROLOG_SELESAI
#define TS_tempat 32
#define TS_alasan 48
#define TS_batas 80
#define TS_mulai 88
#define TS_dicatat 96
#define TS_jeda 104
#define TS_penulis 112
	mov	rbx, A1
	mov	r12, A2
	mov	[rsp + TS_batas], A3
	STR_KOSONG rsp + TS_alasan
	lea	rax, [rip + koneksi]
	xor	ebp, ebp
	cmp	rbx, rax
	sete	bpl
	xor	r13d, r13d
	mov	[rsp + TS_dicatat], r13
	mov	dword ptr [rsp + TS_jeda], 5000000
	PANGGIL	STEADY_NOW
	mov	[rsp + TS_mulai], rax
.Lts_lagi:
	mov	A1, rbx
	mov	A2, r12
	mov	A3d, r13d
	call	coba_tulis
	mov	r14d, eax
	cmp	eax, PUTUS
	je	1f
	test	ebp, ebp
	jz	1f
	xor	eax, eax
	xchg	[rip + tak_terjangkau], al
	test	al, al
	jz	1f
	PANGGIL	STEADY_NOW
	sub	rax, [rsp + TS_mulai]
	mov	ecx, DETIK
	cqo
	idiv	rcx
	mov	[rsp + TS_tempat], rax
	mov	A1, r12
	call	panjang_daftar
	mov	[rsp + TS_tempat + 8], rax
	lea	A1, [rip + menjawab_lagi]
	lea	A2, [rsp + TS_tempat]
	call	a_cetak
1:	test	r14d, r14d
	jz	.Lts_selesai
	lea	A1, [rsp + TS_alasan]
	lea	A2, [rbx + database_link_text]
	PANGGIL	STRING_ASSIGN
	mov	A1, rbx
	call	database_link_rollback
	cmp	r14d, PERMANEN
	jne	2f
	mov	r13d, 1
	jmp	.Lts_lagi
2:	test	ebp, ebp
	jz	4f
	cmp	r14d, PUTUS
	jne	3f
	mov	al, 1
	xchg	[rip + tak_terjangkau], al
	test	al, al
	jnz	3f
	call	kabarkan
3:	mov	A1, r12
	call	selamatkan
	call	tutup_kunci
	movzx	r15d, byte ptr [rip + berhenti]
	test	r12, r12
	jz	5f
	PANGGIL	STEADY_NOW
	cmp	rax, [rip + batas_akhir]
	setg	al
	and	r15b, al
5:	call	buka_kunci
	test	r15d, r15d
	jnz	.Lts_menyerah
	jmp	6f
4:	LETAK	rax, database_now
	mov	rax, [rax + database_login_conn]
	cmp	byte ptr [rax + database_link_configured], 0
	je	.Lts_menyerah
	PANGGIL	STEADY_NOW
	cmp	rax, [rsp + TS_batas]
	jg	.Lts_menyerah
6:	PANGGIL	STEADY_NOW
	mov	rcx, rax
	sub	rcx, [rsp + TS_dicatat]
	movabs	rdx, 10 * DETIK
	cmp	rcx, rdx
	jle	7f
	mov	[rsp + TS_dicatat], rax
	mov	A1, r12
	call	panjang_daftar
	mov	[rsp + TS_tempat], rax
	lea	rax, [rsp + TS_alasan]
	mov	[rsp + TS_tempat + 8], rax
	lea	A1, [rip + diulang]
	lea	rax, [rip + tak_bisa_dihubungi]
	cmp	r14d, PUTUS
	cmove	A1, rax
	lea	A2, [rsp + TS_tempat]
	call	a_cetak
7:	mov	eax, [rsp + TS_jeda]
	mov	qword ptr [rsp + TS_tempat], 0
	mov	[rsp + TS_tempat + 8], rax
	add	eax, eax
	mov	ecx, 250000000
	cmp	eax, ecx
	cmova	eax, ecx
	mov	[rsp + TS_jeda], eax
8:	lea	A1, [rsp + TS_tempat]
	mov	A2, A1
	PANGGIL	NANOSLEEP
	test	eax, eax
	jnz	8b
	jmp	.Lts_lagi

.Lts_menyerah:
	lea	rax, [rsp + TS_alasan]
	mov	[rsp + TS_tempat + 8], rax
	xor	r15d, r15d
	jmp	3f
1:	cmp	byte ptr [r12 + E_gagal], 0
	jne	2f
	mov	byte ptr [r12 + E_gagal], 1
	inc	r15
	cmp	byte ptr [r12 + E_aman], 0
	jne	2f
	dec	r15
	lea	rax, [r12 + E_kunci]
	mov	[rsp + TS_tempat], rax
	lea	A1, [rip + tidak_tersimpan]
	lea	A2, [rsp + TS_tempat]
	call	a_cetak
2:	mov	r12, [r12]
3:	test	r12, r12
	jnz	1b
	test	r15, r15
	jz	.Lts_selesai
	mov	[rsp + TS_tempat], r15
	lea	A1, [rip + ada_di_berkas]
	lea	A2, [rsp + TS_tempat]
	call	a_cetak
.Lts_selesai:
	lea	A1, [rsp + TS_alasan]
	call	t_hapus
	LEPAS	120
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR tulis_semua

LOKAL ingat_hasil
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	xor	r12d, r12d
	jmp	9f
1:	mov	r13, [rbx]
	lea	r14, [rip + rusak]
2:	mov	rax, [r14]
	test	rax, rax
	jz	3f
	lea	A1, [rax + E_kunci]
	lea	A2, [rbx + E_kunci]
	call	a_sama
	je	3f
	mov	r14, [r14]
	jmp	2b
3:	mov	rax, [r14]
	cmp	byte ptr [rbx + E_gagal], 0
	jne	4f
	test	rax, rax
	jz	6f
	mov	rcx, [rax]
	mov	[r14], rcx
	mov	[rax], r12
	mov	r12, rax
	jmp	6f
4:	inc	qword ptr [rip + jumlah + 16]
	mov	cl, [rip + berhenti]
	or	[rip + hilang], cl
	mov	dl, [rbx + E_aman]
	xor	dl, 1
	and	cl, dl
	or	[rip + telantar], cl
	test	rax, rax
	jnz	6f
	mov	[rbx], rax
	mov	[r14], rbx
	mov	A1, rbx
	call	buang_kerja
	jmp	7f
6:	mov	[rbx], r12
	mov	r12, rbx
7:	mov	rbx, r13
9:	test	rbx, rbx
	jnz	1b
	mov	rax, r12
	LEPAS	40
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR ingat_hasil

LOKAL siap_diambil
	PROLOG_SELESAI
	cmp	byte ptr [rip + berhenti], 0
	jne	1f
	cmp	qword ptr [rip + banyak], 0
	je	2f
	cmp	dword ptr [rip + ditahan], 0
	je	1f
	xor	eax, eax
	cmp	eax, [rip + penunggu]
	ret
1:	stc
	ret
2:	clc
	ret
AKHIR siap_diambil

LOKAL penulis
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	PANGGIL	mysql_thread_init
.Lpn_lagi:
	call	tutup_kunci
	jmp	2f
1:	lea	A1, [rip + bangun]
	lea	A2, [rip + kunci]
	PANGGIL	pthread_cond_wait
2:	cmp	byte ptr [rip + periksa], 0
	jne	3f
	call	siap_diambil
	jnc	1b
3:	mov	rcx, [rip + banyak]
	test	rcx, rcx
	jnz	4f
	cmp	byte ptr [rip + berhenti], 0
	jne	.Lpn_berhenti
4:	mov	byte ptr [rip + periksa], 0
	xor	ebx, ebx
	test	rcx, rcx
	jz	7f
	call	siap_diambil
	jnc	7f
	mov	[rip + banyak_jalan], rcx
	lea	rax, [rip + antrean]
	mov	rbx, [rax + E_next]
	mov	rcx, [rax + E_prev]
	mov	[rax + E_next], rax
	mov	[rax + E_prev], rax
	mov	qword ptr [rip + banyak], 0
	mov	[rip + berjalan], rbx
	mov	qword ptr [rcx + E_next], 0
	lea	r10, [rip + ember]
	mov	rax, rbx
6:	movzx	ecx, word ptr [rax + E_sari]
	and	ecx, EMBER - 1
	mov	qword ptr [r10 + rcx * 8], 0
	mov	rax, [rax]
	test	rax, rax
	jnz	6b
7:	call	buka_kunci
	call	kabarkan
	lea	A1, [rip + koneksi]
	mov	A2, rbx
	call	tulis_semua
	call	tutup_kunci
	mov	A1, rbx
	call	ingat_hasil
	mov	rbx, rax
	xor	eax, eax
	mov	[rip + berjalan], rax
	mov	[rip + banyak_jalan], rax
	call	buka_kunci
	call	kabarkan
	mov	A1, rbx
	call	hapus_daftar
	jmp	.Lpn_lagi
.Lpn_berhenti:
	cmp	byte ptr [rip + berkas_ada], 0
	je	8f
	cmp	byte ptr [rip + hilang], 0
	jne	8f
	mov	byte ptr [rip + berkas_ada], 0
	PANGGIL	rescue_discard
	lea	A1, [rip + sempat_ditulis]
	xor	A2d, A2d
	call	a_cetak
8:	call	buka_kunci
	mov	byte ptr [rip + tak_terjangkau], 0
	lea	A1, [rip + koneksi]
	call	TUTUP
	PANGGIL	mysql_thread_end
	xor	eax, eax
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
AKHIR penulis

FUNGSI save_queue_start
	SIMPAN	rbx
	RUANG	(database_config_UKURAN+40)
	PROLOG_SELESAI
	cmp	byte ptr [rip + aktif], 0
	jne	9f
	LETAK	rbx, database_now
	mov	eax, database_config_UKURAN - 8
1:	mov	rcx, [rbx + rax]
	mov	[rsp + 32 + rax], rcx
	sub	eax, 8
	jns	1b
	mov	eax, [rsp + 32 + database_config_connect_timeout]
	mov	[rsp + 32 + database_config_reconnect_timeout], eax
	mov	dword ptr [rsp + 32 + database_config_io_timeout], 30
	mov	dword ptr [rsp + 32 + database_config_retry_limit], 1
	lea	A1, [rip + koneksi]
	lea	A2, [rsp + 32]
	mov	A3d, 1
	call	OPEN
	test	al, al
	jnz	2f
	lea	rax, [rip + koneksi + database_link_text]
	mov	[rsp + 32], rax
	lea	A1, [rip + belum_tersambung]
	lea	A2, [rsp + 32]
	call	a_cetak
2:	call	tutup_kunci
	mov	dword ptr [rip + aktif], 1
	mov	word ptr [rip + hilang], 0
	lea	A1, [rip + pekerja]
	xor	A2d, A2d
	lea	A3, [rip + penulis]
	xor	A4d, A4d
	PANGGIL	pthread_create
	mov	[rsp + 32], eax
	call	buka_kunci
	mov	A1d, [rsp + 32]
	test	A1d, A1d
	jnz	8f
	mov	rax, [rbx + database_login_conn]
	lea	rcx, [rip + OFFLINE]
	mov	[rax + database_link_watched + database_link_watcher_offline], rcx
	lea	rcx, [rip + ada_gangguan]
	mov	[rax + database_link_watched + database_link_watcher_trouble], rcx
9:	INGAT
	LEPAS	(database_config_UKURAN+40)
	PULIH	rbx
	ret
	LANJUT
8:	PANGGIL	_ZSt20__throw_system_errori
	nop
AKHIR save_queue_start

LOKAL ada_gangguan
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	call	tutup_kunci
	mov	bl, [rip + aktif]
	or	[rip + periksa], bl
	call	buka_kunci
	test	bl, bl
	jz	1f
	call	bangunkan
1:	LEPAS	32
	PULIH	rbx
	ret
AKHIR ada_gangguan

FUNGSI OFFLINE
	RUANG	40
	PROLOG_SELESAI
	mov	al, [rip + tak_terjangkau]
	test	al, al
	jnz	1f
	lea	A1, [rip + koneksi]
	call	database_link_waiting
	cmp	rax, 2000
	setg	al
1:	LEPAS	40
	ret
AKHIR OFFLINE

FUNGSI SUBMIT
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	40
	PROLOG_SELESAI
	mov	r12, A1
	mov	r13, A2
	mov	A1d, E_UKURAN
	PANGGIL	OPERATOR_NEW
	mov	rbx, rax
	xor	ecx, ecx
	mov	[rax + E_next], rcx
	mov	[rax + E_kalah], rcx
	movups	xmm0, [r13]
	movups	xmm1, [r13 + 16]
	movups	[rax + E_kerja], xmm0
	movups	[rax + E_pengurus], xmm1
	mov	[r13 + 16], rcx
	mov	r8, [r12 + STR_panjang]
	mov	[rax + E_kunci + STR_panjang], r8
	mov	r10, [r12]
	lea	r11, [r12 + STR_lokal]
	movups	xmm0, [r11]
	movups	[rax + E_kunci + STR_lokal], xmm0
	lea	rdx, [rax + E_kunci + STR_lokal]
	cmp	r10, r11
	cmove	r10, rdx
	mov	[rax + E_kunci], r10
	mov	[r12], r11
	mov	[r12 + STR_panjang], rcx
	mov	[r11], cl
	lea	A1, [rax + E_kunci]
	call	c_sari
	mov	[rbx + E_sari], rax
	and	eax, EMBER - 1
	lea	rcx, [rip + ember]
	lea	r14, [rcx + rax * 8]
	xor	r13d, r13d
	call	tutup_kunci
	inc	qword ptr [rip + jumlah]
	cmp	byte ptr [rip + aktif], 0
	je	.Lsu_langsung
	mov	r12, r14
	jmp	2f
1:	mov	rcx, [rbx + E_sari]
	cmp	rcx, [rax + E_sari]
	jne	3f
	lea	A1, [rax + E_kunci]
	lea	A2, [rbx + E_kunci]
	call	a_sama
	mov	rax, [r12]
	je	4f
3:	lea	r12, [rax + E_rantai]
2:	mov	rax, [r12]
	test	rax, rax
	jnz	1b
	cmp	qword ptr [rip + banyak], TERBANYAK
	jb	6f
	call	OFFLINE
	test	al, al
	jnz	6f
	call	buka_kunci
	lea	A1, [rip + penuh]
	xor	A2d, A2d
	call	a_cetak
	call	tutup_kunci
5:	lea	A1, [rip + ada_tempat]
	mov	A3d, 100
	call	tunggu_sampai
	test	eax, eax
	jnz	6f
	call	OFFLINE
	test	al, al
	jz	5b
	jmp	6f
4:	mov	r13, rax
	mov	rcx, [rax + E_rantai]
	mov	[r12], rcx
	mov	rcx, [rax + E_next]
	mov	rdx, [rax + E_prev]
	mov	[rdx + E_next], rcx
	mov	[rcx + E_prev], rdx
	mov	qword ptr [rax], 0
	dec	qword ptr [rip + banyak]
	inc	qword ptr [rip + jumlah + 8]
6:	mov	rax, [r14]
	mov	[rbx + E_rantai], rax
	mov	[r14], rbx
	lea	rax, [rip + antrean]
	mov	rcx, [rax + E_prev]
	mov	[rbx + E_next], rax
	mov	[rbx + E_prev], rcx
	mov	[rcx + E_next], rbx
	mov	[rax + E_prev], rbx
	inc	qword ptr [rip + banyak]
	call	buka_kunci
	call	bangunkan
	mov	A1, r13
	jmp	9f
.Lsu_langsung:
	call	buka_kunci
	PANGGIL	STEADY_NOW
	movabs	A3, 5 * DETIK
	add	A3, rax
	LETAK	rax, database_now
	mov	A1, [rax + database_login_conn]
	mov	A2, rbx
	call	tulis_semua
	call	tutup_kunci
	mov	A1, rbx
	call	ingat_hasil
	mov	rbx, rax
	call	buka_kunci
	mov	A1, rbx
9:	LEPAS	40
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	jmp	hapus_daftar
AKHIR SUBMIT

FUNGSI save_queue_pending
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	call	tutup_kunci
	mov	A1, rbx
	call	tidak_menunggu
	mov	ebx, eax
	xor	ebx, 1
	call	buka_kunci
	mov	eax, ebx
	LEPAS	32
	PULIH	rbx
	ret
AKHIR save_queue_pending

FUNGSI WAIT_KEY
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	call	tutup_kunci
	PANGGIL	STEADY_NOW
	movabs	r12, 5 * DETIK
	add	r12, rax
1:	lea	A1, [rip + tidak_menunggu]
	mov	A2, rbx
	mov	A3d, 100
	call	tunggu_sampai
	test	eax, eax
	jnz	3f
	call	OFFLINE
	lea	r13, [rip + tertahan]
	test	al, al
	jnz	2f
	PANGGIL	STEADY_NOW
	cmp	rax, r12
	jl	1b
	lea	r13, [rip + belum_selesai]
2:	call	buka_kunci
	mov	[rsp + 32], rbx
	mov	A1, r13
	lea	A2, [rsp + 32]
	call	a_cetak
	xor	eax, eax
	jmp	9f
3:	xor	r13d, r13d
	lea	r12, [rip + rusak]
	jmp	6f
4:	lea	A1, [rax + E_kunci]
	mov	A2, rbx
	call	sekelompok
	mov	rcx, [r12]
	test	eax, eax
	jnz	5f
	mov	r12, rcx
	jmp	6f
5:	mov	rax, [rcx]
	mov	[r12], rax
	mov	[rcx], r13
	mov	r13, rcx
6:	mov	rax, [r12]
	test	rax, rax
	jnz	4b
	call	buka_kunci
	mov	A1, r13
	call	hapus_daftar
	xor	eax, eax
	test	r13, r13
	sete	al
9:	LEPAS	40
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR WAIT_KEY

FUNGSI save_queue_stop
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	eax, 1
	cmp	byte ptr [rip + aktif], 0
	je	1f
	call	tutup_kunci
	mov	byte ptr [rip + berhenti], 1
	PANGGIL	STEADY_NOW
	movabs	rcx, 30 * DETIK
	add	rax, rcx
	mov	[rip + batas_akhir], rax
	call	buka_kunci
	lea	A1, [rip + bangun]
	PANGGIL	pthread_cond_broadcast
	mov	A1, [rip + pekerja]
	xor	A2d, A2d
	PANGGIL	pthread_join
	LETAK	rax, database_now
	mov	rax, [rax + database_login_conn]
	xor	ecx, ecx
	mov	[rax + database_link_watched], rcx
	mov	[rax + database_link_watched + 8], rcx
	call	tutup_kunci
	mov	byte ptr [rip + aktif], 0
	movzx	ebx, byte ptr [rip + hilang]
	xor	ebx, 1
	call	buka_kunci
	mov	eax, ebx
1:	LEPAS	32
	PULIH	rbx
	ret
AKHIR save_queue_stop

FUNGSI save_queue_rescued
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	call	tutup_kunci
	movzx	ebx, byte ptr [rip + telantar]
	xor	ebx, 1
	and	bl, [rip + berkas_ada]
	call	buka_kunci
	mov	eax, ebx
	LEPAS	32
	PULIH	rbx
	ret
AKHIR save_queue_rescued

FUNGSI save_queue_together_init
	RUANG	40
	PROLOG_SELESAI
	call	tutup_kunci
	inc	dword ptr [rip + ditahan]
	LEPAS	40
	jmp	buka_kunci
AKHIR save_queue_together_init
SAMA_DENGAN save_queue_together_init_base, save_queue_together_init
FUNGSI save_queue_together_destroy
	RUANG	40
	PROLOG_SELESAI
	call	tutup_kunci
	dec	dword ptr [rip + ditahan]
	call	buka_kunci
	LEPAS	40
	jmp	bangunkan
AKHIR save_queue_together_destroy
SAMA_DENGAN save_queue_together_destroy_base, save_queue_together_destroy

FUNGSI save_queue_snapshot
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	add	A1, 24
	lea	A2, [rip + koneksi]
	call	database_link_snapshot
	call	tutup_kunci
	mov	rax, [rip + banyak]
	add	rax, [rip + banyak_jalan]
	mov	[rbx + 48], rax
	movups	xmm0, [rip + jumlah]
	movups	[rbx], xmm0
	mov	rax, [rip + jumlah + 16]
	mov	[rbx + 16], rax
	call	buka_kunci
	mov	rax, rbx
	LEPAS	32
	PULIH	rbx
	ret
AKHIR save_queue_snapshot
