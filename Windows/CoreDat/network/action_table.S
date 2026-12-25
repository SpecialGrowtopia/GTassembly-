#include "actions.inc"

#define ANY 0
#define BEFORE_LOGIN 1
#define LOGGED_IN 2
#define MENU 3
#define WORLD 4
#define GENERAL 0
#define LOGIN 1
#define ITEMS 2
#define DIALOG_ 3
#define CHAT 4
#define JOIN 5

LOKAL join_world
	PROLOG_SELESAI
	KOSONG	A3
	LOMPAT	JOIN_REQUEST
AKHIR join_world
LOKAL leave_world_to_menu
	PROLOG_SELESAI
	xor	A3d, A3d
	LOMPAT	QUIT_TO_EXIT
AKHIR leave_world_to_menu
LOKAL buy
	PROLOG_SELESAI
	lea	r8, [rip + d_kosong + STR_panjang]
	LOMPAT	BUY
AKHIR buy

.macro ENTRI kunci, f, need, rate=GENERAL, fields=2, size=1024, busy=0
	SIMPUL	"\kunci"
	.quad	\f
	.byte	\need, \rate, \fields, 0
	.short	\size, 0
	.quad	\busy
	SIMPUL_SELESAI
.endm
.macro ENTRI_AKSI kunci, sisa:vararg
	ENTRI	"action|\kunci", \sisa
.endm
PETA action_table, 51, 53, 24
	ENTRI	"protocol", action_protocol, BEFORE_LOGIN, LOGIN, 2, 4096
	ENTRI	"tankIDName", action_login_player, BEFORE_LOGIN, LOGIN, 2, 4096
	ENTRI_AKSI "refresh_item_data", action_refresh_item_data, LOGGED_IN, ITEMS
	ENTRI_AKSI "enter_game", action_enter_game, MENU, LOGIN
	ENTRI_AKSI "dialog_return", action_dialog_reply, LOGGED_IN, DIALOG_, 2, 8192
	ENTRI_AKSI "friends", action_friends, LOGGED_IN
	ENTRI_AKSI "join_request", join_world, LOGGED_IN, JOIN, 2, 1024, action_join_busy
	ENTRI_AKSI "validate_world", action_validate_world, LOGGED_IN
	ENTRI_AKSI "quit_to_exit", leave_world_to_menu, WORLD
	ENTRI_AKSI "respawn", action_respawn, WORLD
	ENTRI_AKSI "respawn_spike", action_respawn_spike, WORLD
	ENTRI_AKSI "setSkin", action_set_skin, WORLD
	ENTRI_AKSI "input", action_input, WORLD, CHAT
	ENTRI_AKSI "drop", action_drop, WORLD, GENERAL, 5
	ENTRI_AKSI "info", action_info, LOGGED_IN
	ENTRI_AKSI "trash", action_trash, WORLD, GENERAL, 5
	ENTRI_AKSI "wrench", action_wrench, WORLD
	ENTRI_AKSI "trade_started", action_trade_started, WORLD
	ENTRI_AKSI "trade_accept", action_trade_accept, WORLD
	ENTRI_AKSI "trade_cancel", action_trade_cancel, WORLD
	ENTRI_AKSI "mod_trade", action_trade_add_item, WORLD
	ENTRI_AKSI "rem_trade", action_trade_remove_item, WORLD
	ENTRI_AKSI "itemfavourite", action_favourite_item, LOGGED_IN, GENERAL, 5
	ENTRI_AKSI "inventoryfavuitrigger", action_open_favourites, LOGGED_IN
	ENTRI_AKSI "store", action_store, LOGGED_IN, GENERAL, 4
	ENTRI_AKSI "storenavigate", action_navigate_store, LOGGED_IN
	ENTRI_AKSI "buy", buy, LOGGED_IN
	ENTRI_AKSI "worldlock_storage_getpage", action_worldlock_storage_page, LOGGED_IN
	ENTRI_AKSI "worldlock_storage_modify_amount", action_worldlock_storage_change_amount, LOGGED_IN
	.irp	k, "eventmenu", "dailychallengemenu", "openPiggyBank", "showdungeonsui", "show_mailbox_ui", "show_auction_ui", "show_bingo_ui", "winterrallymenu", "leaderboardBtnClicked", "euphoriaBtnClicked", "openLnySparksPopup"
	ENTRI_AKSI "\k", missing_feature_action, LOGGED_IN
	.endr
	.irp	k, "ShowValentinesQuestDialog", "showegseeventui", "openStPatrickPiggyBank", "dailyrewardmenu", "show_fruit_mixer_dialog", "claimprogressbar", "battlepasspopup", "showscrollspurchaseui", "showdungeonpasspurchaseui", "showredeemcodewindow"
	ENTRI_AKSI "\k", missing_feature_action, LOGGED_IN
	.endr
	ENTRI_AKSI "quit", action_quit, ANY
PETA_SELESAI action_table
