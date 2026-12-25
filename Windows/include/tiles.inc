#include "macros.inc"
#include "offsets/tiles.inc"

#if item_UKURAN != 64 || tile_UKURAN != 10 || tile_state != 4 || slot_UKURAN != 4 || object_UKURAN != 16
#error susunan item, block, slot, atau object berubah
#endif
#define TILE 6000
#define GEMBOK 3
#define AREA 0x02

.macro PULANG n, k
	INGAT
	LEPAS	(\n)
	PULANG_SATU \k, 6, r15
	PULANG_SATU \k, 5, r14
	PULANG_SATU \k, 4, r13
	PULANG_SATU \k, 3, r12
	PULANG_SATU \k, 2, rbp
	PULANG_SATU \k, 1, rbx
	ret
	LANJUT
.endm
.macro PULANG_SATU k, i, r
	.if	\k >= \i
.Lpulih\i:
	PULIH	\r
	.endif
.endm
.macro KELUAR n, k
	INGAT
	LEPAS	(\n)
	jmp	.Lpulih\k
	LANJUT
.endm

.macro BULATKAN r, alamat
	movq	xmm0, qword ptr [\alamat]
	cvttps2dq xmm0, xmm0
	movq	\r, xmm0
.endm

.macro BAGI100 y
	imul	\y, eax, 5243
	shr	\y, 19
.endm

.macro ITEM_SINI
	LETAK	rcx, item_table
	shl	rax, 6
	add	rax, [rcx]
	jc	.Lkosong\@
	cmp	rax, [rcx + VEC_akhir]
	jb	.Lada\@
.Lkosong\@:
	LETAK	rax, empty_item
.Lada\@:
.endm
.macro DATA_TETAP
	.section .rdata, "dr"
.endm
.macro DATA_ALAMAT
	.section .rdata$alamat, "dr"
	.p2align 3
.endm

.macro VAR nama, delay=0
	DATA_TETAP
\nama:	.long	\delay
.endm
.macro VAR_SELESAI
	.byte	0, 0
	.text
.endm
.macro V_TEKS isi:vararg
	.byte	VIEW_STRING, .Lvb\@ - .Lva\@
.Lva\@:	.ascii	\isi
.Lvb\@:
.endm
.macro V_STR k
	.byte	0x10 | VIEW_STRING, \k
.endm
.macro V_SV k
	.byte	0x20 | VIEW_STRING, \k
.endm
.macro V_DARI tipe, k
	.byte	0x10 | \tipe, \k
.endm
.macro V_TETAP tipe, nilai
	.byte	\tipe, 0
	.long	\nilai
.endm

.macro PENANGAN baru, nama
	SAMA_DENGAN \nama, \baru
.endm

.macro ARG3_POS v
	mov	r8, \v
.endm
#define SESUDAH_POS r9
#define RECENT_TERAKHIR (player_recent_worlds + 5 * STR_UKURAN)

.macro PAKET_BARU alamat:vararg
	pxor	xmm0, xmm0
	movups	[\alamat], xmm0
	movups	[\alamat + 16], xmm0
	movups	[\alamat + 32], xmm0
	movups	[\alamat + move_packet_UKURAN - 16], xmm0
	mov	dword ptr [\alamat], 4
.endm

#define b_send_tile_update send_tile_update
#define b_tile_apply_damage tile_apply_damage
#define b_remove_fire remove_fire
#define b_broadcast_tile_update broadcast_tile_update

.macro KATA isi:vararg
	DATA_TETAP
.Lka\@:	.ascii	\isi
.Lkb\@:
	.text
	lea	A2, [rip + .Lka\@]
	mov	A3d, offset .Lkb\@ - .Lka\@
.endm

#define J_TEKS JENIS(STR_UKURAN, 0, 1)

#define JENIS(ukuran, pos, teks) ((ukuran) | (pos) << 8 | (teks) << 16)
#define J_PINTU JENIS(door_UKURAN, door_pos, 3)
#define J_PAPAN JENIS(sign_UKURAN, sign_pos, 1)
#define J_POHON JENIS(tree_UKURAN, tree_pos, 0)
#define J_ACAK JENIS(random_block_UKURAN, random_block_pos, 0)
#define J_PENYEDIA JENIS(provider_UKURAN, provider_pos, 0)
#if door_label != 0 || door_dest != 32 || door_id != 64 || sign_label != 0
#error letak std::string di door atau sign berubah
#endif
