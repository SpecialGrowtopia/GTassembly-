#include "packets.inc"
#include "offsets/actions.inc"

#define T(k) rsp + 32 + (k) * 8

#define WRENCH 1
#define LOCK 3
#define CONNECTED 5
#define MODERATOR 1
#define DEVELOPER 2

#define D_HASH _ZSt11_Hash_bytesPKvyy

#define J_BROADCAST 0
#define J_WARP 1
#define J_MESSAGE 2
#define J_LOOK 3
#define J_SOCIAL 4
#define J_REQUEST 5
#define J_TRADE 6

#define TETAP .rdata, "dr"

.set d_umum, 1
.macro MASUK_LOKAL nama, ruang, a, b, c, d
	.set	d_umum, 0
	MASUK	\nama, \ruang, \a, \b, \c, \d
	.set	d_umum, 1
.endm
.macro MASUK nama, ruang, a, b, c, d
	FUNGSI	\nama, d_umum
	SIMPAN	rbx
	SIMPAN	rbp
	.irp r, \a, \b, \c, \d
	.ifnb \r
	SIMPAN	\r
	.endif
	.endr
	RUANG	\ruang
	PROLOG_SELESAI
	mov	rbx, A1
.endm
.macro KELUAR nama, ruang, a, b, c, d
9:	LEPAS	\ruang
	.irp r, \d, \c, \b, \a
	.ifnb \r
	PULIH	\r
	.endif
	.endr
	PULIH	rbp
	PULIH	rbx
	ret
	AKHIR	\nama
.endm
.macro JAGA_PEMAIN
	call	d_penjaga
	jz	9f
.endm
.macro KELUAR_KE nama, ruang, f, a, b, c, d
	LEPAS	\ruang
	.irp r, \d, \c, \b, \a
	.ifnb \r
	PULIH	\r
	.endif
	.endr
	PULIH	rbp
	PULIH	rbx
	LOMPAT	\f
.endm

.macro AMBIL_SV2
	mov	rax, [rdx + SV_teks]
	mov	rdx, [rdx + SV_panjang]
.endm
.macro AMBIL_SV1
	mov	rax, [rcx + SV_teks]
	mov	rdx, [rcx + SV_panjang]
.endm
.macro AMBIL_STR r, letak=0
	mov	rdx, [\r + \letak + STR_panjang]
	mov	rax, [\r + \letak]
.endm

.macro KE_SV1 letak
	mov	[rsp + \letak], rdx
	mov	[rsp + \letak + 8], rax
	lea	rcx, [rsp + \letak]
.endm
.macro KE_SV2 letak
	mov	[rsp + \letak], rdx
	mov	[rsp + \letak + 8], rax
	lea	rdx, [rsp + \letak]
.endm
.macro KE_SV3 letak
	mov	[rsp + \letak], rdx
	mov	[rsp + \letak + 8], rax
	lea	r8, [rsp + \letak]
.endm

.macro LEPAS_ZF n
	lea	rsp, [rsp + \n]
.endm
.macro HAPUS letak
	lea	A1, [rsp + \letak]
	call	t_hapus
.endm

#define player_dunia (player_recent_worlds + 5 * STR_UKURAN)
#define BUY action_buy
#define QUIT_TO_EXIT action_leave_world_to_menu
#define JOIN_REQUEST action_join_world
#define CANCEL_TRADE trade_cancel
#define UBAH_TAS change_backpack
#define SV_NAMA(depan, ...) depan##St17basic_string_viewIcSt11char_traitsIcEE##__VA_ARGS__
#define STR_NAMA(depan, ...) depan##NSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEEE##__VA_ARGS__
.macro JATAH apa
	mov	A2d, \apa
	call	d_jatah
.endm
.macro BOLEH nama
	KUNCI	r11, "\nama"
	call	d_boleh
.endm
.macro BOLEH_ARGUMEN nama
	KUNCI	r11, "\nama"
	call	d_boleh_argumen
.endm
.macro CETAK
	mov	[rsp + 32], rcx
	mov	ecx, 1
	call	__acrt_iob_func
	mov	rdx, rax
	mov	rcx, [rsp + 32]
	call	print_line
.endm

.macro KUNCI r, isi
	lea	\r, [rip + 77f]
	.section TETAP
77:	.byte	79f - 78f
78:	.ascii	"\isi"
79:	.text
.endm
.macro ISIAN pipa, kunci
	.ifc \pipa, r12
	KUNCI	A2, "\kunci"
	call	d_isian_r12
	.else
	.ifc \pipa, r13
	KUNCI	A2, "\kunci"
	call	d_isian_r13
	.else
	mov	A1, \pipa
	KUNCI	A2, "\kunci"
	call	d_isian
	.endif
	.endif
.endm
.macro TANDA pipa, kunci
	.ifc \pipa, r13
	KUNCI	A2, "\kunci"
	call	d_tanda_r13
	.else
	ISIAN	\pipa, "\kunci"
	call	d_tanda
	.endif
.endm
.macro COBA f, konteks, tangkap
	lea	A3, [rip + \tangkap]
	mov	A2, \konteks
	lea	A1, [rip + \f]
	call	d_coba
.endm
.macro CATAT_GAGAL label, nama
	LOKAL	\label
	PROLOG_SELESAI
	lea	rcx, [rip + 77f]
	LOMPAT	log_failure
	AKHIR	\label
	.section TETAP
	.p2align 3
77:	.quad	79f - 78f, 78f
78:	.ascii	"\nama"
79:	.text
.endm
.macro CATAT_BELUM jenis
	.section TETAP
	.p2align 3
77:	.quad	79f - 78f, 78f
78:	.ascii	"\jenis"
79:	.text
	mov	[rsp + 32], rdx
	mov	[rsp + 40], rax
	lea	rdx, [rsp + 32]
	lea	rcx, [rip + 77b]
	PANGGIL	missing_feature_note
.endm

.macro TABEL nama
	.section TETAP
\nama:
.endm
.macro CABANG label, isi
	.byte	79f - 78f
78:	.ascii	"\isi"
79:	.long	\label - .
.endm
.macro TABEL_TUTUP
	.text
.endm

.macro KOSONG r
	lea	\r, [rip + d_kosong]
.endm
.macro PAMIT
	mov	A1, rbx
	call	d_pamit
.endm

#define D_WARNA "set_default_color|`o\n"
#define D_SPASI "add_spacer|small|\n"
#define D_KELUAR "add_quick_exit|\n"
#define PNG ".rttex;image_size:400,260;width:0.19;|\n"
.macro TOMBOL id, nama
	TEKS	"add_button|\id|\nama|noflags|0|0|\n"
.endm
.macro PETAK_DIALOG letak
	mov	r13, A2
	JAGA_PEMAIN
	mov	r12, [rbp + player_current_world]
	test	r12, r12
	jz	9f
	lea	A1, [rsp + \letak]
	mov	A2, r13
	mov	A3, rbp
	mov	A4, r12
	call	check_tile_from
	cmp	byte ptr [rsp + \letak + check_dialog_tile_UKURAN], 0
	je	9f
.endm
.macro PEMAIN_DAN_ITEM
	mov	r12, A2
	JAGA_PEMAIN
	mov	A1, r12
	mov	A2d, 4
	call	d_bidang
	call	d_item
	jz	9f
	mov	r12, rax
.endm

.macro KONSOL nama
	RESEP	\nama
	.byte	0
.endm

.macro PESAN nama
	RESEP	\nama
	.byte	1
.endm
.macro DAFTAR nama
	RESEP	\nama
	.byte	2
.endm
.macro DIALOG nama
	RESEP	\nama
	.byte	3
.endm
.macro ARG_TETAP isi:vararg
	.byte	11, .Late\@ - .Lata\@
.Lata\@:
	.ascii	\isi
.Late\@:
.endm
.macro ARG_SUSUN r
	.byte	12, 0
	.long	\r - .
.endm
.macro ARG_STR k
	.byte	2, \k
.endm
.macro ARG_SV k
	.byte	13, \k
.endm
.macro ARG_VEC2 k
	.byte	3, \k
.endm
.macro ARG_VEC3 k
	.byte	4, \k
.endm
.macro ARG_U32 k
	.byte	5, \k
.endm
.macro ARG_I32 k
	.byte	9, \k
.endm
.macro ARG_I64 k
	.byte	10, \k
.endm
.macro ARG_TETAP_U32 v
	.byte	0x85, \v
.endm
.macro ARG_TETAP_I32 v
	.byte	0x89, \v
.endm
.macro DARI_NETID k
	.byte	14, \k
.endm
.macro TUNDA ms
	.byte	15, (\ms) / 20
.endm
.macro KIRIM skrip
	lea	A2, [rip + \skrip]
	call	d_kirim
.endm
.macro KIRIM_DENGAN pemain, skrip, tempat
	mov	A3, \tempat
	lea	A2, [rip + \skrip]
	mov	A1, \pemain
	call	d_kirim_dengan
.endm
.macro KIRIM_KE pemain, skrip
	mov	A1, \pemain
	lea	A2, [rip + \skrip]
	call	d_kirim_ke
.endm

.macro PETA nama, banyak, ember, isi
	.data
	.globl	\nama
	.p2align 3
\nama:	.quad	ember_\nama, \ember, 0, \banyak
	.long	0x3f800000, 0
	.quad	\ember, 0
	.bss
	.p2align 3
ember_\nama:
	.zero	\ember * 8
	.data
simpul_\nama:
	.set	.Lisi_\nama, \isi
.endm
.macro SIMPUL kunci
	.quad	0, 78f - 77f, 77f
	.section TETAP
77:	.ascii	"\kunci"
78:	.data
.endm
.macro SIMPUL_SELESAI
	.quad	0
.endm
.macro PETA_SELESAI nama
	LOKAL	mulai_\nama
	PROLOG_SELESAI
	lea	A1, [rip + \nama]
	lea	A2, [rip + simpul_\nama]
	mov	A3d, .Lisi_\nama + 32
	jmp	d_peta
	AKHIR	mulai_\nama
	SAAT_MULAI mulai_\nama
.endm
.macro SAAT_MULAI f
	.section .ctors, "w"
	.p2align 3
	.quad	\f
	.text
.endm
