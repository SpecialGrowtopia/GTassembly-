#include "macros.inc"
#include "offsets/database.inc"

#define PEER_recent_akhir (player_recent_worlds + 5 * STR_UKURAN)
#define ConsoleMessage send_console_message
#define SEND_VARLIST send_variant_list
#define STEADY_NOW _ZNSt6chrono3_V212steady_clock3nowEv
#define PRINT print_line

.macro DATA_TETAP
	.section .rdata, "dr"
.endm

.macro DATA_ALAMAT
	.section .rdata, "dr"
	.p2align 3
.endm

#define VIEW_STRING 2
#define VIEW_INT32 9
.macro VAR nama
	DATA_TETAP
\nama:	.long	0
.endm
.macro V_TEKS isi:vararg
	.byte	VIEW_STRING, .Lve\@ - .Lva\@
.Lva\@:
	.ascii	\isi
.Lve\@:
.endm
.macro V_STR k
	.byte	0x10 | VIEW_STRING, \k
.endm
.macro V_ANGKA k
	.byte	0x10 | VIEW_INT32, \k
.endm
.macro V_SELESAI
	.byte	0, 0
	.text
.endm

.macro STR_KOSONG letak:vararg
	lea	rax, [\letak + STR_lokal]
	mov	[\letak], rax
	mov	qword ptr [\letak + STR_panjang], 0
	mov	byte ptr [\letak + STR_lokal], 0
.endm

#define C_TANPA_TANDA 64
#define C_VEKTOR 128
#define C_TEKS 129
#define C_TEKS_KELUAR 130
.macro IKAT jenis, letak
	.byte	\jenis
	.short	\letak
.endm
.macro IKAT_PANJANG letak
	IKAT	1, \letak
.endm
#define IKAT_SELESAI .byte 0

#define RUANG_BIND(n) (32+((n)*BIND_UKURAN+15)/16*16+8)

.macro SQL nama, isi:vararg
	DATA_TETAP
\nama\()_t:
	.ascii	\isi
\nama\()_u:
	.byte	0
	DATA_ALAMAT
\nama:	.quad	\nama\()_t, \nama\()_u - \nama\()_t, \nama\()_u - \nama\()_t, 0
	.text
.endm

#define PETA_ember 0
#define PETA_banyak_ember 8
#define PETA_awal 16
#define PETA_isi 24
#define PETA_satu 48
#define SIMPUL_kunci 8
#define SIMPUL_nilai 40
#define SIMPUL_sari 64
#define SIMPUL_UKURAN 72
.macro PETA nama
	.data
	.p2align 3
\nama:	.quad	\nama + PETA_satu, 1, 0, 0, 0x3f800000, 0, 0
	.text
.endm

#define STRING_RESIZE SZ(_ZNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEE6resizeE,c)
#define STRING_ISI_C _ZNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEE6assignEPKc
#define STRING_ISI_TEKS SZ(_ZNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEE6assignEPKc,)
#define STRING_ASSIGN _ZNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEE9_M_assignERKS4_
#define NANOSLEEP nanosleep64
#define C_HASH _ZSt11_Hash_bytesPKvyy
#define FETCH_BLOB statement_fetch_blob
#define DB_EXECUTE database_link_execute
#define WAIT_KEY save_queue_wait_key
#define SUBMIT save_queue_submit

#define KERJA_sql 0
#define KERJA_ikat 8
#define KERJA_isi 16
#define OPEN database_link_open
#define QUERY database_link_query
#define JENIS_GALAT classify_db_error
#define PUTUS 1
#define ULANGI 2
#define PERMANEN 3

.macro STR_AWAL isi
	.quad	.Lsa\@, .Lsc\@ - .Lsa\@
.Lsa\@:	.ascii	"\isi"
.Lsc\@:	.space	16 - (.Lsc\@ - .Lsa\@), 0
.endm
.macro KE letak
	.space	\letak - (. - .Lkoneksi_awal), 0
.endm
.macro KONEKSI_AWAL nama
	.set	.Lkoneksi_awal, \nama
	STR_AWAL "127.0.0.1"
	STR_AWAL "root"
	STR_AWAL ""
	STR_AWAL "gtassembly"
	.long	3306, 5, 1, 3, 8
	KE	database_link_statements
	.quad	\nama + database_link_statements + PETA_satu, 1, 0, 0, 0x3f800000, 0, 0
	KE	database_link_retry_delay
	.quad	1
	KE	database_link_text
	STR_AWAL ""
	STR_AWAL ""
	KE	database_link_UKURAN
.endm
