#include "actions.inc"

FUNGSI action_drop
	PROLOG_SELESAI
	lea	r10, [rip + .Ltanya]
	lea	r11, [rip + .Ltidak_boleh]
	mov	r9d, 0x80
	jmp	d_tanya
AKHIR action_drop
DAFTAR .Ltidak_boleh
	ARG_TETAP "OnTextOverlay"
	ARG_TETAP "You can't drop that."
RESEP_SELESAI
DIALOG .Ltanya
	TEKS D_WARNA, "add_label_with_icon|big|`wDrop "
	TEKS_BERSIH_SV 2
	TEKS "``|left|"
	ANGKA_I32 0
	TEKS "|\nadd_textbox|How many to drop?|left|\nadd_text_input|count||"
	ANGKA_I32 1
	TEKS "|5|\nembed_data|itemID|"
	ANGKA_I32 0
	TEKS "\nend_dialog|drop_item|Cancel|OK|\n"
RESEP_SELESAI
