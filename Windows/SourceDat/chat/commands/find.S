#include "actions.inc"

FUNGSI command_find
	PROLOG_SELESAI
	mov	rax, [A1 + ENetEvent_peer]
	mov	rax, [rax + ENetPeer_data]
	cmp	byte ptr [rax + player_role], DEVELOPER
	jb	unknown_command
	lea	A2, [rip + .Lcari]
	jmp	d_balas
AKHIR command_find

DIALOG .Lcari
	TEKS "set_default_color|`o\nadd_text_input|n|Search: ||26|\nadd_searchable_item_list||sourceType:allItems;listType:iconWithCustomLabel;resultLimit:30|n|\nadd_quick_exit|\nend_dialog|find_item|||"
RESEP_SELESAI
