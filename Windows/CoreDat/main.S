#include "macros.inc"
#include "offsets/main.inc"

#define INFO 1
#define WARN 2
#define ERROR 3

#define TUNGGU_RAMAI 25
#define TUNGGU_SEPI 250
#define MAKS_ACARA 256
#define MAKS_ACARA_US 25000
#define LAMBAT_US 50000

#define SAMBUNG 1
#define PUTUS 2
#define TERIMA 3

#define J_jenis 0
#define J_player 4
#define J_panjang 8
#define J_isi 12
#define J_UKURAN 48

#define T_f 0
#define T_nama 8
#define T_jarak 16
#define T_pada 24
#define T_UKURAN 32

.macro SUSUN resep
	lea	A1, [rip + \resep]
	call	tambah
.endm
.macro CATAT tingkat, resep
	SUSUN	\resep
	mov	A1d, \tingkat
	call	tulis
.endm
.macro TEMPAT k, nilai:vararg
	mov	[rip + tempat + 8 * \k], \nilai
.endm

	.data
	.p2align 3
baris:		.quad	baris + STR_lokal, 0, 0, 0
saringan:	.quad	saringan + STR_lokal, 0, 0, 0
berkas_items:	.quad	berkas_items + STR_lokal, 23
		.asciz	"Graphic-Cache/items.dat"
	.p2align 3
tugas:	.quad	t_simpan, n_simpan, 50, 0
	.quad	t_antre, n_antre, 50, 0
	.quad	t_metrik, n_metrik, 0, 0
tugas_akhir:	.quad	tugas + T_UKURAN
berikut:	.quad	-1

	.bss
	.p2align 4
jejak:		.skip	J_UKURAN
terberat:	.skip	J_UKURAN
tempat:		.skip	96
acara:		.skip	E_UKURAN
tulis_lalu:	.skip	24
game_lalu:	.skip	16
tugas_us:	.quad	0
tugas_nama:	.quad	0
lambat_pada:	.quad	0
rusak_pada:	.quad	0
lambat_lewat:	.long	0

RESEP n_simpan
	.asciz	"autosave"
n_antre:	.asciz	"antrean db"
n_metrik:	.asciz	"metrik"
n_game:		.ascii	"thread game"
n_penulis:	.ascii	"penulis"
galat:		.asciz	"galat"
RESEP r_data
	TEKS	"Https/server_data.php tidak bisa dipakai"
	.byte	0
RESEP r_https
	TEKS	"HTTPS tidak bisa disiapkan"
	.byte	0
RESEP r_enet
	TEKS	"ENet tidak bisa disiapkan"
	.byte	0
RESEP r_port
	TEKS	"port UDP "
	ANGKA_U16 0
	TEKS	" tidak bisa dibuka. mungkin server lain masih jalan; tutup dulu, atau ganti port di Https/server_data.php"
	.byte	0
RESEP r_setel
	TEKS	"ENet tidak bisa disetel"
	.byte	0
RESEP r_pustaka
	TEKS	"pustaka MariaDB tidak bisa disiapkan"
	.byte	0
RESEP r_db
	TEKS	"database tidak bisa dipakai. pastikan MariaDB jalan dan isi Database/login.txt benar"
	.byte	0
RESEP r_items
	TEKS	"Graphic-Cache/items.dat tidak ada atau rusak"
	.byte	0
RESEP r_siap_galat
	TEKS	"gagal saat menyiapkan server: "
	TEKS_DARI 0
	.byte	0
RESEP r_batal
	TEKS	"server tidak jadi dinyalakan"
	.byte	0
RESEP r_siap
	TEKS	"server siap di "
	TEKS_STR 0
	TEKS	":"
	ANGKA_U16 1
	TEKS	" (UDP)"
	.byte	0
RESEP r_soket
	TEKS	"ENet gagal dilayani, soket UDP bermasalah"
	.byte	0
RESEP r_sambung
	TEKS	"connect peer "
	ANGKA_U16 0
	.byte	0
RESEP r_putus
	TEKS	"disconnect peer "
	ANGKA_U16 0
	.byte	0
RESEP r_paket
	TEKS	"gamePacket "
	ANGKA_U8 1
	TEKS	" dari peer "
	ANGKA_U16 0
	.byte	0
RESEP r_teks
	TEKS	"teks \""
	TEKS_STR 1
	TEKS	"\" ("
	ANGKA_U32 2
	TEKS	" byte) dari peer "
	ANGKA_U16 0
	.byte	0
RESEP r_acara_galat
	TEKS	" gagal: "
	TEKS_DARI 0
	TEKS	"; peer diputus"
	.byte	0
RESEP r_tugas_galat
	TEKS	"tugas "
	TEKS_DARI 0
	TEKS	" gagal: "
	TEKS_DARI 2
	.byte	0
RESEP r_loop_galat
	TEKS	"loop utama berhenti: "
	TEKS_DARI 0
	.byte	0
RESEP r_lambat
	TEKS	"putaran lambat "
	ANGKA_I64 0
	TEKS	" ms"
	.byte	0
RESEP r_lambat_acara
	TEKS	"; "
	ANGKA_U32 1
	TEKS	" event "
	ANGKA_I64 2
	TEKS	" ms, terlama "
	ANGKA_I64 3
	TEKS	" ms: "
	.byte	0
RESEP r_lambat_tugas
	TEKS	"; tugas terlama "
	ANGKA_I64 0
	TEKS	" ms: "
	TEKS_DARI 1
	.byte	0
RESEP r_lambat_lain
	TEKS	"; "
	ANGKA_U32 0
	TEKS	" putaran lambat lain sejak catatan terakhir"
	.byte	0
RESEP r_db1
	TEKS	"database: "
	.byte	0
RESEP r_db2
	TEKS_DARI 0
	TEKS	" "
	ANGKA_I64 2
	TEKS	" query/menit, rata-rata "
	ANGKA_I64 3
	TEKS	" us, total "
	ANGKA_I64 4
	TEKS	" ms, terlama sejak menyala "
	ANGKA_I64 5
	TEKS	" us; "
	.byte	0
RESEP r_db3
	TEKS	"simpanan "
	ANGKA_I64 0
	TEKS	" digabung "
	ANGKA_I64 1
	TEKS	" gagal "
	ANGKA_I64 2
	TEKS	" antre "
	ANGKA_I64 3
	.byte	0
RESEP r_memori
	TEKS	"memori: world terbuka "
	ANGKA_I64 0
	TEKS	" ("
	ANGKA_I64 1
	TEKS	" KB, "
	ANGKA_I64 2
	TEKS	" pemain), world di cache "
	ANGKA_I64 3
	TEKS	", koneksi "
	ANGKA_I64 4
	.byte	0
RESEP r_mematikan
	TEKS	"mematikan server ("
	TEKS_DARI 0
	TEKS	"): menyimpan "
	ANGKA_I64 2
	TEKS	" world"
	.byte	0
RESEP r_simpan_galat
	TEKS	"sebagian data tidak bisa disiapkan untuk disimpan: "
	TEKS_DARI 0
	.byte	0
RESEP r_bersih_galat
	TEKS	"pembersihan gagal: "
	TEKS_DARI 0
	.byte	0
RESEP r_simpan_selesai
	TEKS	"penyimpanan selesai dalam "
	ANGKA_I64 0
	TEKS	" ms"
	.byte	0
RESEP r_simpan_darurat
	TEKS	"database mati, jadi penyimpanan terakhir ditaruh di simpanan_darurat.bin. nyalakan database lalu server ini: isinya ditulis otomatis. jangan hapus berkasnya"
	.byte	0
RESEP r_simpan_gagal
	TEKS	"penyimpanan terakhir GAGAL, perubahan sejak autosave terakhir mungkin hilang. lihat galat database di atas"
	.byte	0
RESEP r_rapi
	TEKS	"server berhenti dengan rapi dalam "
	ANGKA_I64 0
	TEKS	" ms"
	.byte	0
RESEP r_henti
	TEKS	"server berhenti dalam "
	ANGKA_I64 0
	TEKS	" ms"
RESEP_SELESAI

LOKAL tambah
	PROLOG_SELESAI
	mov	A2, A1
	lea	A1, [rip + baris]
	lea	A3, [rip + tempat]
	jmp	t_susun
AKHIR tambah

LOKAL tulis
	PROLOG_SELESAI
	lea	A2, [rip + baris]
	jmp	t_tulis
AKHIR tulis

LOKAL uraikan
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	eax, [rbx + J_player]
	TEMPAT	0, rax
	lea	A1, [rip + r_sambung]
	mov	eax, [rbx + J_jenis]
	cmp	eax, SAMBUNG
	je	4f
	lea	A1, [rip + r_putus]
	cmp	eax, PUTUS
	je	4f
	mov	eax, [rbx + J_panjang]
	cmp	eax, 8
	jb	1f
	cmp	dword ptr [rbx + J_isi], 4
	jne	1f
	movzx	eax, byte ptr [rbx + J_isi + 4]
	TEMPAT	1, rax
	lea	A1, [rip + r_paket]
	jmp	4f
1:	TEMPAT	2, rax
	sub	eax, 4
	mov	ecx, 0
	cmovb	eax, ecx
	mov	ecx, 31
	cmp	eax, ecx
	cmova	eax, ecx
	lea	A2, [rbx + J_isi + 4]
	xor	A3d, A3d
2:	cmp	A3d, eax
	je	3f
	cmp	byte ptr [A2 + A3], 0
	je	3f
	cmp	byte ptr [A2 + A3], 10
	je	3f
	inc	A3d
	jmp	2b
3:	lea	A1, [rip + saringan]
	mov	A4d, 40
	call	t_saring
	TEMPAT	1, rax
	lea	A1, [rip + r_teks]
4:	call	tambah
	LEPAS	32
	PULIH	rbx
	ret
AKHIR uraikan

LOKAL t_simpan
	RUANG	40
	PROLOG_SELESAI
	PANGGIL	ticks
	mov	A1d, eax
	PANGGIL	autosave_tick
	LEPAS	40
	ret
AKHIR t_simpan

LOKAL t_antre
	RUANG	(40 + save_queue_stats_UKURAN + 8)
	PROLOG_SELESAI
	lea	A1, [rsp + 32]
	PANGGIL	save_queue_snapshot
	LETAK	A1, metrics_db_queue
	mov	A2, [rsp + 32 + save_queue_stats_queued]
	PANGGIL	metrics_histogram_record
	LEPAS	(40 + save_queue_stats_UKURAN + 8)
	ret
AKHIR t_antre

LOKAL db_baris
	RUANG	40
	PROLOG_SELESAI
	mov	r8, [rbx]
	mov	r9, [rbx + 8]
	mov	rax, r8
	sub	rax, [rdi]
	mov	[rdi], r8
	mov	r8, rax
	mov	rax, r9
	sub	rax, [rdi + 8]
	mov	[rdi + 8], r9
	mov	r9, rax
	xor	edx, edx
	test	r8, r8
	jz	1f
	div	r8
	jmp	2f
1:	xor	eax, eax
2:	TEMPAT	3, rax
	mov	rax, r9
	mov	ecx, 1000
	xor	edx, edx
	div	rcx
	TEMPAT	4, rax
	mov	rax, [rbx + 16]
	TEMPAT	5, rax
	mov	rcx, r13
	sub	rcx, [rip + tulis_lalu + 16]
	jbe	3f
	cmp	qword ptr [rip + tulis_lalu + 16], 0
	je	3f
	imul	rax, r8, 60000
	xor	edx, edx
	div	rcx
	mov	r8, rax
3:	TEMPAT	2, r8
	SUSUN	r_db2
	LEPAS	40
	ret
AKHIR db_baris

#define M_db 32
#define M_teks (M_db + 64)
#define M_UKURAN (M_teks + 40)
LOKAL t_metrik
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN_SIDI
	RUANG	M_UKURAN
	PROLOG_SELESAI
	PANGGIL	now_ms
	mov	r13, rax
	lea	A1, [rsp + M_teks]
	PANGGIL	metrics_report
	mov	A1d, INFO
	lea	A2, [rsp + M_teks]
	call	t_tulis
	lea	A1, [rsp + M_teks]
	call	t_hapus

	SUSUN	r_db1
	lea	A1, [rsp + M_db]
	LETAK	rax, database_now
	mov	A2, [rax + database_login_conn]
	PANGGIL	database_link_snapshot
	lea	rax, [rip + n_game]
	TEMPAT	1, rax
	mov	eax, 11
	TEMPAT	0, rax
	lea	rbx, [rsp + M_db]
	lea	rdi, [rip + game_lalu]
	call	db_baris
	lea	A1, [rsp + M_db]
	PANGGIL	save_queue_snapshot
	lea	rax, [rip + n_penulis]
	TEMPAT	1, rax
	mov	eax, 7
	TEMPAT	0, rax
	lea	rbx, [rsp + M_db + save_queue_stats_queries]
	lea	rdi, [rip + tulis_lalu]
	call	db_baris
	mov	[rip + tulis_lalu + 16], r13
	movups	xmm0, [rsp + M_db]
	movups	[rip + tempat], xmm0
	mov	rax, [rsp + M_db + save_queue_stats_failed]
	TEMPAT	2, rax
	mov	rax, [rsp + M_db + save_queue_stats_queued]
	TEMPAT	3, rax
	CATAT	INFO, r_db3

	LETAK	rax, world_table
	mov	rbx, [rax + open_worlds_order]
	mov	rbp, [rax + open_worlds_order + VEC_akhir]
	mov	rax, rbp
	sub	rax, rbx
	shr	rax, 3
	TEMPAT	0, rax
	xor	r12d, r12d
	xor	r13d, r13d
	jmp	2f
1:	mov	A1, [rbx]
	add	r13, [A1 + world_members + VEC_akhir]
	sub	r13, [A1 + world_members]
	PANGGIL	memory_of
	add	r12, rax
	add	rbx, 8
2:	cmp	rbx, rbp
	jne	1b
	shr	r12, 10
	shr	r13, 3
	TEMPAT	1, r12
	TEMPAT	2, r13
	PANGGIL	world_store_size
	TEMPAT	3, rax
	LETAK	rax, net_host
	mov	rax, [rax]
	mov	rax, [rax + H_connected]
	TEMPAT	4, rax
	CATAT	INFO, r_memori
	LEPAS	M_UKURAN
	PULIH_SIDI
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR t_metrik

LOKAL siapkan
	SIMPAN	rbx
	RUANG	80
	PROLOG_SELESAI
	LETAK	rbx, server_info_now
	mov	A1, rbx
	PANGGIL	server_info_init
	lea	rcx, [rip + r_data]
	test	al, al
	jz	.Lsiap_gagal
	call	https_open
	lea	rcx, [rip + r_https]
	test	al, al
	jz	.Lsiap_gagal
	PANGGIL	enet_initialize
	lea	rcx, [rip + r_enet]
	test	eax, eax
	jnz	.Lsiap_gagal
	PANGGIL	net_load_settings
	xorps	xmm0, xmm0
	movups	[rsp + 48], xmm0
	movups	[rsp + 48 + AL_UKURAN - 16], xmm0
	mov	dword ptr [rsp + 48 + AL_type], IPV4
	movzx	ebx, word ptr [rbx + server_info_port]
	mov	[rsp + 48 + AL_port], bx
	mov	A1d, IPV4
	lea	A2, [rsp + 48]
	LETAK	rax, net_settings_now
	mov	A3d, [rax + net_settings_max_players]
	add	A3d, 4
	mov	A4d, 2
	xor	eax, eax
	ARG5Q	rax
	ARG6Q	rax
	PANGGIL	enet_host_create
	LETAK	rdx, net_host
	mov	[rdx], rax
	TEMPAT	0, rbx
	lea	rcx, [rip + r_port]
	test	rax, rax
	jz	.Lsiap_gagal
	mov	byte ptr [rax + H_paket_baru], 1
	LETAK	rcx, simd_crc32_enet
	mov	[rax + H_checksum], rcx
	mov	A1, rax
	PANGGIL	net_configure_host
	lea	rcx, [rip + r_setel]
	test	al, al
	jz	.Lsiap_gagal
	xor	A1d, A1d
	xor	A2d, A2d
	xor	A3d, A3d
	PANGGIL	mysql_server_init
	lea	rcx, [rip + r_pustaka]
	test	eax, eax
	jnz	.Lsiap_gagal
	LETAK	rbx, database_now
	mov	A1, rbx
	PANGGIL	database_login_load_login
	mov	A1, rbx
	PANGGIL	database_login_mysql_connect
	lea	rcx, [rip + r_db]
	test	al, al
	jz	.Lsiap_gagal
	lea	A1, [rip + berkas_items]
	PANGGIL	decode_items_dat
	LETAK	rax, item_table
	lea	rcx, [rip + r_items]
	mov	rdx, [rax]
	cmp	rdx, [rax + VEC_akhir]
	je	.Lsiap_gagal
	PANGGIL	parse_store
	PANGGIL	check_for_holiday
	PANGGIL	save_queue_start
	xor	ecx, ecx
.Lsiap_gagal:
	mov	rax, rcx
	LEPAS	80
	PULIH	rbx
	ret
AKHIR siapkan

FUNGSI_JAGA main
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	SIMPAN_SIDI
	RUANG	56
	PROLOG_SELESAI
	call	__main
	or	A1, -1
	mov	A2d, 64 << 20
	mov	A3d, 1024 << 20
	mov	A4d, 9
	PANGGIL_DLL SetProcessWorkingSetSizeEx
	PANGGIL	logger_start
	PANGGIL	stop_signal_install
.Ls0:
	call	siapkan
	test	rax, rax
	jnz	.Lbatal
.Ls1:
	call	https_start
	LETAK	rax, server_info_now
	TEMPAT	0, rax
	movzx	eax, word ptr [rax + server_info_port]
	TEMPAT	1, rax
	CATAT	INFO, r_siap
	PANGGIL	metrics_enabled
	test	al, al
	jz	1f
	PANGGIL	metrics_interval_ms
	mov	[rip + tugas + 2 * T_UKURAN + T_jarak], rax
	lea	rax, [rip + tugas_akhir]
	mov	[rip + tugas_akhir], rax
1:	PANGGIL	now_ms
	lea	rcx, [rip + tugas]
2:	mov	rdx, [rcx + T_jarak]
	add	rdx, rax
	mov	[rcx + T_pada], rdx
	cmp	rdx, [rip + berikut]
	cmovae	rdx, [rip + berikut]
	mov	[rip + berikut], rdx
	add	rcx, T_UKURAN
	cmp	rcx, [rip + tugas_akhir]
	jne	2b

.Lputar:
	PANGGIL	stop_signal_requested
	test	al, al
	jnz	.Lhenti
	LETAK	rax, net_host
	mov	rbx, [rax]
	mov	ebp, TUNGGU_SEPI
	mov	eax, TUNGGU_RAMAI
	cmp	qword ptr [rbx + H_connected], 0
	cmovne	ebp, eax
	PANGGIL	now_ms
	mov	A3, [rip + berikut]
	sub	A3, rax
	mov	eax, 0
	cmovb	A3, rax
	cmp	A3, rbp
	cmova	A3, rbp
	mov	A1, rbx
	lea	A2, [rip + acara]
	PANGGIL	net_service
	mov	ebx, eax
	PANGGIL	now_us
	mov	r12, rax
	xor	edx, edx
	mov	ecx, 1000
	div	rcx
	mov	r13, rax
	xor	r14d, r14d
	xor	r15d, r15d
	xor	ebp, ebp
	test	ebx, ebx
	jz	.Lsepi
	js	.Lrusak

.Lacara:
	mov	eax, [rip + acara + E_type]
	mov	rcx, [rip + acara + E_player]
	movzx	ecx, word ptr [rcx + P_id]
	xor	edx, edx
	lea	rdi, [rip + jejak]
	mov	[rdi + J_jenis], eax
	mov	[rdi + J_player], ecx
	mov	[rdi + J_panjang], edx
	cmp	eax, TERIMA
	jne	2f
	mov	rax, [rip + acara + E_packet]
	mov	rsi, [rax + PKT_data]
	mov	ecx, [rax + PKT_panjang]
	mov	[rdi + J_panjang], ecx
	cmp	ecx, 36
	jb	1f
	movups	xmm0, [rsi]
	movups	xmm1, [rsi + 16]
	mov	eax, [rsi + 32]
	movups	[rdi + J_isi], xmm0
	movups	[rdi + J_isi + 16], xmm1
	mov	[rdi + J_isi + 32], eax
	jmp	2f
1:	add	rdi, J_isi
	rep	movsb
2:	PANGGIL	now_us
	mov	rbx, rax
	mov	eax, [rip + acara + E_type]
	LETAK	r10, event_table
	lea	A1, [rip + acara]
.La0:	call	[r10 + rax * 8]
	nop
.La1:	PANGGIL	now_us
	sub	rax, rbx
	mov	rbx, rax
	LETAK	A1, metrics_event_us
	mov	A2, rax
	PANGGIL	metrics_histogram_record
	inc	r14d
	add	r15, rbx
	cmp	rbx, rbp
	jb	1f
	mov	rbp, rbx
	movaps	xmm0, [rip + jejak]
	movaps	xmm1, [rip + jejak + 16]
	movaps	xmm2, [rip + jejak + 32]
	movaps	[rip + terberat], xmm0
	movaps	[rip + terberat + 16], xmm1
	movaps	[rip + terberat + 32], xmm2
1:	mov	ebx, 1
	cmp	r14d, MAKS_ACARA
	jae	.Llayani_login
	cmp	r15, MAKS_ACARA_US
	jae	.Llayani_login
	LETAK	rax, net_host
	mov	A1, [rax]
	lea	A2, [rip + acara]
	xor	A3d, A3d
	PANGGIL	net_service
	test	eax, eax
	jg	.Lacara
	jz	.Lsepi
.Lrusak:
	mov	rax, [rip + rusak_pada]
	test	rax, rax
	jz	1f
	mov	rcx, r13
	sub	rcx, rax
	cmp	rcx, 1000
	jb	2f
1:	mov	[rip + rusak_pada], r13
	CATAT	ERROR, r_soket
2:	mov	A1d, 10
	call	t_tidur
.Lsepi:
	xor	ebx, ebx
.Llayani_login:
	call	auth_poll
	xor	eax, eax
	mov	[rip + tugas_nama], rax
	cmp	r13, [rip + berikut]
	setae	al
	mov	[rsp + 32], eax
	or	eax, ebx
	jz	1f
	test	r14d, r14d
	jz	1f
	LETAK	rax, net_host
	mov	A1, [rax]
	PANGGIL	enet_host_flush
1:	cmp	dword ptr [rsp + 32], 0
	je	.Lputar_ukur

	or	rbx, -1
	lea	rax, [rip + tugas]
.Ltugas:
	mov	[rsp + 40], rax
	cmp	r13, [rax + T_pada]
	jb	2f
	PANGGIL	now_us
	mov	[rsp + 48], rax
	mov	rax, [rsp + 40]
.Lt0:	call	[rax + T_f]
	nop
.Lt1:	PANGGIL	now_us
	sub	rax, [rsp + 48]
	mov	rdx, rax
	mov	rax, [rsp + 40]
	mov	rcx, [rax + T_nama]
	cmp	qword ptr [rip + tugas_nama], 0
	je	1f
	cmp	rdx, [rip + tugas_us]
	jbe	3f
1:	mov	[rip + tugas_nama], rcx
	mov	[rip + tugas_us], rdx
3:	mov	rcx, [rax + T_jarak]
	add	rcx, r13
	mov	[rax + T_pada], rcx
2:	cmp	rbx, [rax + T_pada]
	cmova	rbx, [rax + T_pada]
	add	rax, T_UKURAN
	cmp	rax, [rip + tugas_akhir]
	jne	.Ltugas
	mov	[rip + berikut], rbx

.Lputar_ukur:
	mov	eax, r14d
	or	rax, [rip + tugas_nama]
	jz	.Lputar
	PANGGIL	now_us
	sub	rax, r12
	mov	rbx, rax
	test	r14d, r14d
	jnz	1f
	cmp	rax, 1000
	jb	.Lputar
1:	LETAK	A1, metrics_loop_us
	mov	A2, rax
	PANGGIL	metrics_histogram_record
	cmp	rbx, LAMBAT_US
	jbe	.Lputar

	LETAK	rax, metrics_slow_rounds
	lock inc qword ptr [rax]
	mov	rax, [rip + lambat_pada]
	test	rax, rax
	jz	1f
	mov	rcx, r13
	sub	rcx, rax
	cmp	rcx, 1000
	jae	1f
	inc	dword ptr [rip + lambat_lewat]
	jmp	.Lputar
1:	mov	[rip + lambat_pada], r13
	mov	esi, 1000
	mov	rax, rbx
	xor	edx, edx
	div	rsi
	TEMPAT	0, rax
	SUSUN	r_lambat
	test	r14d, r14d
	jz	2f
	TEMPAT	1, r14
	mov	esi, 1000
	mov	rax, r15
	xor	edx, edx
	div	rsi
	TEMPAT	2, rax
	mov	rax, rbp
	xor	edx, edx
	div	rsi
	TEMPAT	3, rax
	SUSUN	r_lambat_acara
	lea	A1, [rip + terberat]
	call	uraikan
2:	mov	A1, [rip + tugas_nama]
	test	A1, A1
	jz	3f
	lea	A2, [rip + tempat + 8]
	call	t_c
	mov	esi, 1000
	mov	rax, [rip + tugas_us]
	xor	edx, edx
	div	rsi
	TEMPAT	0, rax
	SUSUN	r_lambat_tugas
3:	xor	eax, eax
	xchg	eax, [rip + lambat_lewat]
	test	eax, eax
	jz	4f
	TEMPAT	0, rax
	SUSUN	r_lambat_lain
4:	mov	A1d, WARN
	call	tulis
	jmp	.Lputar

.Lhenti:
	xor	ebx, ebx
.Lp1:
	call	matikan
	xor	eax, 1
	or	ebx, eax
	mov	A1d, 2000
	PANGGIL	logger_stop
	test	al, al
	jnz	.Lkeluar
	mov	A1d, ebx
	PANGGIL	_Exit
.Lkeluar:
	mov	eax, ebx
	INGAT
	LEPAS	56
	PULIH_SIDI
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
	LANJUT

.Lg_siap:
	lea	A2, [rip + tempat]
	call	t_tangkap
	lea	rax, [rip + r_siap_galat]
.Lbatal:
	mov	A1, rax
	call	tambah
	mov	A1d, ERROR
	call	tulis
	CATAT	ERROR, r_batal
	mov	A1d, 2000
	PANGGIL	logger_stop
	mov	ebx, 1
	jmp	.Lkeluar

.Lg_putar:
	lea	A2, [rip + tempat]
	call	t_tangkap
	and	qword ptr [rip + baris + STR_panjang], 0
	CATAT	ERROR, r_loop_galat
	PANGGIL	__cxa_end_catch
	mov	ebx, 1
	jmp	.Lp1

.Lg0:
.Lg_acara:
	lea	A2, [rip + tempat + 32]
	call	t_tangkap
	LETAK	rax, metrics_event_errors
	lock inc qword ptr [rax]
	and	qword ptr [rip + baris + STR_panjang], 0
	lea	A1, [rip + jejak]
	call	uraikan
	movups	xmm0, [rip + tempat + 32]
	movups	[rip + tempat], xmm0
	CATAT	ERROR, r_acara_galat
	cmp	dword ptr [rip + jejak + J_jenis], PUTUS
	je	1f
	mov	A1, [rip + acara + E_player]
	PANGGIL	action_kick
1:	PANGGIL	__cxa_end_catch
	jmp	.La1

.Lg_tugas:
	lea	A2, [rip + tempat + 16]
	call	t_tangkap
	and	qword ptr [rip + baris + STR_panjang], 0
	mov	rax, [rsp + 40]
	mov	A1, [rax + T_nama]
	lea	A2, [rip + tempat]
	call	t_c
	CATAT	ERROR, r_tugas_galat
	PANGGIL	__cxa_end_catch
	jmp	.Lt1
.Lg1:
TABEL_JAGA main
	LEWAT	main, main, .Ls0
	JAGA	main, .Ls0, .Ls1, .Lg_siap, 1
	LEWAT	main, .Ls1, .Lputar
	JAGA	main, .Lputar, .La0, .Lg_putar, 1
	JAGA	main, .La0, .La1, .Lg_acara, 1
	JAGA	main, .La1, .Lt0, .Lg_putar, 1
	JAGA	main, .Lt0, .Lt1, .Lg_tugas, 1
	JAGA	main, .Lt1, .Lp1, .Lg_putar, 1
	LEWAT	main, .Lp1, .Lg0
	JAGA	main, .Lg0, .Lg1, .Lg_putar, 1
TABEL_SELESAI main, _ZTISt9exception

#define H_db 32
#define H_UKURAN (H_db + save_queue_stats_UKURAN + 16)

FUNGSI_JAGA matikan, 0
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	H_UKURAN
	PROLOG_SELESAI
	PANGGIL	now_ms
	mov	r12, rax
	PANGGIL	stop_signal_requested
	lea	A1, [rip + galat]
	test	al, al
	jz	1f
	PANGGIL	stop_signal_reason
	mov	A1, rax
1:	lea	A2, [rip + tempat]
	call	t_c
	LETAK	rax, world_table
	mov	rcx, [rax + open_worlds_order + VEC_akhir]
	sub	rcx, [rax + open_worlds_order]
	shr	rcx, 3
	TEMPAT	2, rcx
	CATAT	INFO, r_mematikan
	call	https_request_stop
	LETAK	rax, net_host
	mov	rbx, [rax]
	and	qword ptr [rbx + H_duplicate], 0
	lea	A1, [rsp + H_db]
	PANGGIL	save_queue_snapshot
	mov	r13, [rsp + H_db + save_queue_stats_failed]
	xor	ebp, ebp
	mov	A1d, 1
.Lh0:	PANGGIL	autosave_dirty_state
	inc	ebp
.Lh1:
	PANGGIL	stop_signal_hurry
	mov	r14d, 1500
	mov	ecx, 300
	test	al, al
	cmovnz	r14d, ecx
	xor	A1d, A1d
	PANGGIL	close_all_players
	PANGGIL	now_ms
	add	r14, rax
.Lpamit:
	mov	rcx, [rbx + H_players]
	mov	rdx, [rbx + H_playerCount]
1:	cmp	dword ptr [rcx + P_state], P_PAMIT
	je	2f
	add	rcx, P_UKURAN
	dec	rdx
	jnz	1b
	jmp	.Lh2
2:	PANGGIL	now_ms
	cmp	rax, r14
	jae	.Lh2
	mov	A1, rbx
	lea	A2, [rip + acara]
	mov	A3d, 20
	PANGGIL	enet_host_service
	test	eax, eax
	jle	.Lpamit
	cmp	dword ptr [rip + acara + E_type], TERIMA
	jne	.Lpamit
	mov	A1, [rip + acara + E_packet]
	PANGGIL	enet_packet_destroy
	jmp	.Lpamit

.Lh2:	PANGGIL	close_all_worlds
	mov	r14, [rbx + H_players]
	mov	r15, [rbx + H_playerCount]
1:	mov	rbx, [r14 + P_data]
	test	rbx, rbx
	jz	3f
	test	ebp, ebp
	jz	2f
	mov	byte ptr [rbx + player_logged_in], 0
2:	mov	A1, rbx
	PANGGIL	player_destroy
	mov	A1, rbx
	PANGGIL	OPERATOR_DELETE
	and	qword ptr [r14 + P_data], 0
3:	add	r14, P_UKURAN
	dec	r15
	jnz	1b
.Lh3:
	PANGGIL	save_queue_stop
	lea	A1, [rsp + H_db]
	PANGGIL	save_queue_snapshot
	PANGGIL	now_ms
	sub	rax, r12
	TEMPAT	0, rax
	mov	rax, [rsp + H_db + save_queue_stats_failed]
	sub	rax, r13
	or	rax, [rsp + H_db + save_queue_stats_queued]
	xor	r13d, r13d
	test	ebp, ebp
	jz	2f
	test	rax, rax
	jnz	1f
	inc	r13d
	CATAT	INFO, r_simpan_selesai
	jmp	3f
1:	PANGGIL	save_queue_rescued
	test	al, al
	jz	2f
	CATAT	ERROR, r_simpan_darurat
	jmp	3f
2:	CATAT	ERROR, r_simpan_gagal
3:	call	https_stop
	LETAK	rbx, net_host
	mov	A1, [rbx]
	PANGGIL	enet_host_destroy
	and	qword ptr [rbx], 0
	PANGGIL	enet_deinitialize
	LETAK	A1, database_now
	PANGGIL	database_login_disconnect
	PANGGIL	mysql_server_end
	PANGGIL	now_ms
	sub	rax, r12
	TEMPAT	0, rax
	lea	A1, [rip + r_henti]
	lea	rax, [rip + r_rapi]
	test	r13d, r13d
	cmovnz	A1, rax
	call	tambah
	mov	A1d, INFO
	call	tulis
	mov	eax, r13d
	INGAT
	LEPAS	H_UKURAN
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
	LANJUT
.Lg_simpan:
	lea	A2, [rip + tempat]
	call	t_tangkap
	CATAT	ERROR, r_simpan_galat
	PANGGIL	__cxa_end_catch
	jmp	.Lh1
.Lg_bersih:
	lea	A2, [rip + tempat]
	call	t_tangkap
	CATAT	ERROR, r_bersih_galat
	PANGGIL	__cxa_end_catch
	jmp	.Lh3
.Lh4:
TABEL_JAGA matikan
	LEWAT	matikan, matikan, .Lh0
	JAGA	matikan, .Lh0, .Lh1, .Lg_simpan, 1
	LEWAT	matikan, .Lh1, .Lh2
	JAGA	matikan, .Lh2, .Lh3, .Lg_bersih, 1
	LEWAT	matikan, .Lh3, .Lh4
TABEL_SELESAI matikan, _ZTISt9exception
