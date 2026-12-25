#include "actions.inc"

#define LOGGED_IN 2
#define WORLD 4
LOKAL read_only
	PROLOG_SELESAI
	ret
AKHIR read_only
MASUK_LOKAL vending, 40
	mov	rbp, A2
	ISIAN	rbp, "buttonClicked"
	test	rdx, rdx
	jnz	1f
	ISIAN	rbp, "stockitem"
	test	rdx, rdx
	jz	9f
1:	mov	A1, rbx
	PANGGIL	missing_feature_reply
KELUAR vending, 40

.macro ENTRI kunci, f, need
	SIMPUL	"\kunci"
	.quad	\f, \need
	SIMPUL_SELESAI
.endm
PETA dialog_table, 23, 23, 16
	ENTRI	"popup", popup, WORLD
	ENTRI	"sendpm_dialog", send_message_dialog, LOGGED_IN
	ENTRI	"drop_item", drop_item, WORLD
	ENTRI	"trash_item", trash_item, WORLD
	ENTRI	"find_item", find_item, WORLD
	ENTRI	"trade_item", trade_item, WORLD
	ENTRI	"trade_confirm", trade_confirm_2, WORLD
	ENTRI	"gateway_edit", gateway_edit, WORLD
	ENTRI	"door_edit", gateway_edit, WORLD
	ENTRI	"sign_edit", gateway_edit, WORLD
	ENTRI	"billboard_edit", billboard_edit, WORLD
	ENTRI	"lock_edit", lock_edit, WORLD
	ENTRI	"remove_self_access", remove_self_access, WORLD
	ENTRI	"create_blast", create_world_blast, WORLD
	ENTRI	"socialportal", social_portal, LOGGED_IN
	ENTRI	"friends", friends_dialog, LOGGED_IN
	ENTRI	"megaphone", megaphone, WORLD
	ENTRI	"worlds_list", worlds_list, LOGGED_IN
	ENTRI	"vending", vending, WORLD
	.irp	k, "continue", "gazette", "show_clothes", "unfavorite_items_dialog"
	ENTRI	"\k", read_only, LOGGED_IN
	.endr
PETA_SELESAI dialog_table
