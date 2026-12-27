ACTION protocol, login_begin, ON_NEW, login, 4096, 2
ACTION tankIDName, login_begin, ON_NEW, login, 4096, 2
ACTION requestedName, login_begin, ON_NEW, login, 4096, 2
ACTION enter_game, on_enter_game, ON_MENU, login, 1024, 2
ACTION quit, player_quit, ON_ANY, free, 1024, 2
ACTION refresh_item_data, items_send, ON_IN, item_file, 1024, 2
ACTION dialog_return, on_dialog, ON_IN, dialog, 8192, 2
ACTION ui_here, on_panel_ready, ON_IN, general, 1024, 2
ACTION ui_closed, on_panel_closed, ON_WORLD, general, 1024, 2

ACTION join_request, on_join_request, ON_IN, free, 1024, 2
ACTION validate_world, on_validate_world, ON_IN, general, 1024, 2
ACTION quit_to_exit, on_quit_to_exit, ON_WORLD, general, 1024, 2
ACTION respawn, on_fell, ON_WORLD, general, 1024, 2
ACTION respawn_spike, on_fell_spike, ON_WORLD, general, 1024, 2
ACTION setSkin, on_set_skin, ON_WORLD, general, 1024, 2

ACTION input, on_chat, ON_WORLD, chat, 1024, 2
ACTION friends, on_social, ON_IN, general, 1024, 2
ACTION wrench, on_wrench, ON_WORLD, general, 1024, 2
ACTION info, on_info, ON_IN, general, 1024, 2
ACTION inventoryfavuitrigger, on_favorite_help, ON_IN, general, 1024, 2

ACTION itemfavourite, on_favorite, ON_IN, general, 1024, 5
ACTION drop, on_drop, ON_WORLD, general, 1024, 5
ACTION trash, on_trash, ON_WORLD, general, 1024, 5

ACTION trade_started, on_trade_start, ON_WORLD, general, 1024, 2
ACTION trade_accept, on_trade_accept, ON_WORLD, general, 1024, 2
ACTION trade_cancel, on_trade_cancel, ON_WORLD, general, 1024, 2
ACTION mod_trade, on_trade_add, ON_WORLD, general, 1024, 2
ACTION rem_trade, on_trade_remove, ON_WORLD, general, 1024, 2

ACTION store, on_store, ON_IN, general, 1024, 4
ACTION storenavigate, on_store_page, ON_IN, general, 1024, 2
ACTION buy, on_buy, ON_IN, general, 1024, 2
ACTION worldlock_storage_getpage, on_vault, ON_IN, general, 1024, 2
ACTION worldlock_storage_modify_amount, on_vault_change, ON_IN, general, 1024, 2

ACTION eventmenu, system_later, ON_IN, general, 1024, 2
ACTION dailychallengemenu, system_later, ON_IN, general, 1024, 2
ACTION openPiggyBank, system_later, ON_IN, general, 1024, 2
ACTION showdungeonsui, dungeon_page, ON_WORLD, general, 1024, 2
ACTION startdungeonbtn, dungeon_new, ON_WORLD, general, 1024, 2
ACTION showdungeoninvitefriends, dungeon_party, ON_WORLD, general, 1024, 2
ACTION purchase_dungeon_scroll, dungeon_sale, ON_WORLD, general, 1024, 2
ACTION purchase_dungeon_pass, dungeon_sale, ON_WORLD, general, 1024, 2
ACTION dungeonleaderboard_getrange, dungeon_board, ON_IN, general, 1024, 2
ACTION show_mailbox_ui, system_later, ON_IN, general, 1024, 2
ACTION show_auction_ui, system_later, ON_IN, general, 1024, 2
ACTION show_bingo_ui, system_later, ON_IN, general, 1024, 2
ACTION winterrallymenu, system_later, ON_IN, general, 1024, 2
ACTION leaderboardBtnClicked, on_top, ON_IN, general, 1024, 2
ACTION euphoriaBtnClicked, system_later, ON_IN, general, 1024, 2
ACTION openLnySparksPopup, system_later, ON_IN, general, 1024, 2
ACTION ShowValentinesQuestDialog, system_later, ON_IN, general, 1024, 2
ACTION showegseeventui, system_later, ON_IN, general, 1024, 2
ACTION openStPatrickPiggyBank, system_later, ON_IN, general, 1024, 2
ACTION dailyrewardmenu, system_later, ON_IN, general, 1024, 2
ACTION show_fruit_mixer_dialog, system_later, ON_IN, general, 1024, 2
ACTION claimprogressbar, system_later, ON_IN, general, 1024, 2
ACTION battlepasspopup, system_later, ON_IN, general, 1024, 2
ACTION showscrollspurchaseui, dungeon_sale, ON_WORLD, general, 1024, 2
ACTION showdungeonpasspurchaseui, dungeon_sale, ON_WORLD, general, 1024, 2
ACTION showredeemcodewindow, system_later, ON_IN, general, 1024, 2
