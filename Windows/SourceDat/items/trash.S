#include "actions.inc"

FUNGSI action_trash
	PROLOG_SELESAI
	lea	r10, [rip + .Ltanya]
	lea	r11, [rip + .Ltidak_boleh]
	xor	r9d, r9d
	jmp	d_tanya
AKHIR action_trash
DAFTAR .Ltidak_boleh
	ARG_TETAP "OnTextOverlay"
	ARG_TETAP "You'd be sorry if you lost that!"
RESEP_SELESAI
DIALOG .Ltanya
	TEKS D_WARNA, "add_label_with_icon|big|`4Recycle`` `w"
	TEKS_BERSIH_SV 2
	TEKS "``|left|"
	ANGKA_I32 0
	TEKS "|\nadd_textbox|How many to `4destroy``? (you have "
	ANGKA_I32 1
	TEKS ")|left|\nadd_text_input|count||0|5|\nembed_data|itemID|"
	ANGKA_I32 0
	TEKS "\nend_dialog|trash_item|Cancel|OK|\n"
RESEP_SELESAI
