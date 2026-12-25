#include "actions.inc"

FUNGSI action_open_favourites
	PROLOG_SELESAI
	lea	A2, [rip + .Lfavorit]
	jmp	d_balas
AKHIR action_open_favourites
DIALOG .Lfavorit
	TEKS D_WARNA, "add_label_with_icon|big|`wFavorited Items``|left|13814|\n", D_SPASI
	TEKS "add_textbox|All favorited items are currently in your inventory. They can be unfavorited by tapping on the UNFAV button while having the item selected in your inventory.|left|\n", D_SPASI
	TEKS "end_dialog|unfavorite_items_dialog|Close||\n"
RESEP_SELESAI
