#include "tiles.inc"

FUNGSI find_move_packet
	PROLOG_SELESAI
	movzx	eax, A1b
	mov	ecx, 1
	cmp	eax, 0x1a
	cmova	eax, ecx
	lea	eax, [rax + rax * 2]
	lea	rcx, [rip + daftar]
	lea	rax, [rcx + rax * 8]
	ret
AKHIR find_move_packet

.macro PAKET nomor, nama, fungsi, perlu, jatah, tile=0
	.org	daftar + \nomor * packet_entry_UKURAN
	.quad	.Lnama\@, \fungsi
	.byte	\perlu, \jatah, \tile, 0, 0, 0, 0, 0
	DATA_TETAP
.Lnama\@: .asciz "\nama"
	DATA_ALAMAT
.endm

#define ANY 0
#define LOGGED_IN 2
#define WORLD 4
#define GENERAL 0
#define MOVE 6
#define UBIN 7
#define PICKUP 8
	DATA_ALAMAT
daftar:
	PAKET	0x00, movement, b_movement, WORLD, MOVE
	PAKET	0x03, tile_change, change_tile, WORLD, UBIN, 1
	PAKET	0x07, tile_activate, b_tile_activate, WORLD, GENERAL, 1
	PAKET	0x0a, item_activate, b_item_activate, WORLD, GENERAL
	PAKET	0x0b, item_activate_object, b_item_activate_object, WORLD, PICKUP
	PAKET	0x12, set_icon_state, b_set_icon_state, WORLD, GENERAL
	PAKET	0x15, ping_reply, answer_ping, LOGGED_IN, GENERAL
	PAKET	0x1a, disconnect, b_disconnect, ANY, GENERAL
	.text
