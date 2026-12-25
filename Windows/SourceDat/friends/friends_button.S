#include "actions.inc"

FUNGSI action_friends
	PROLOG_SELESAI
	lea	A2, [rip + .Lportal]
	jmp	d_balas
AKHIR action_friends
DIALOG .Lportal
	TEKS D_WARNA, "add_label_with_icon|big| `wSocial Portal`` |left|1366|\n", D_SPASI
	TOMBOL "showfriend", "`wShow Friends``"
	TOMBOL "communityhub", "`wCommunity Hub``"
	TOMBOL "show_apprentices", "`wShow Apprentices``"
	TOMBOL "showguild", "`wCreate Guild``"
	TOMBOL "trade_history", "`wTrade History``"
	TEKS D_KELUAR, "end_dialog|socialportal||OK|\n"
RESEP_SELESAI
