TEXT dlg_player, "embed_data|netID|\001\nadd_popup_name|WrenchMenu|\nset_default_color|`o\nadd_player_info|\002|\003|\004|\005|\n"
TEXT dlg_player_end, "add_quick_exit|\nend_dialog|popup|Close||\n"

TEXT dlg_self_accept, "add_button|acceptlock|`2Accept access to \001``|noflags|0|0|\n"
TEXT dlg_self_menu, "add_button|renew_pvp_license|Battle License|noflags|0|0|\nset_custom_spacing|x:5;y:10|\n"
TEXT dlg_self_tile, "add_custom_button|\001|image:interface/large/gui_wrench_\002.rttex;image_size:400,260;width:0.19;|\n"
TEXT dlg_self_tiles_first, "open_personlize_profile|personalize_profile\nset_online_status|online_status_1green\nbillboard_edit|edit_billboard\nwardrobe_customization|wardrobe\nseed_diary_customization|seed_diary\nnotebook_edit|notebook\ngoals|goals_quests\nbonus|daily_bonus_active\nmy_worlds|my_worlds\nalist|achievements\n"
TEXT dlg_self_awards, "add_custom_label|(\001/\002)|target:alist;top:0.72;left:0.5;size:small|\n"
TEXT dlg_self_tiles_last, "emojis|growmojis\nmarvelous_missions|marvelous_missions\ntitle_edit|title\ntrade_scan|trades\npets|battle_pets\nwrench_customization|customization\nopen_worldlock_storage|auction\n"
TEXT dlg_self_facts, "add_custom_break|\nset_custom_spacing|x:0;y:0|\nadd_spacer|small|\nadd_textbox|Current world: `w\001`` (`w\002``, `w\003``)|left|\nadd_textbox|You have `w\005`` backpack slots, `w\004`` in use.|left|\nadd_textbox|Fires Put Out: `w\006``|left|\nadd_textbox|Online for `w\007`` minutes. This account was created `w\010`` days ago.|left|\n"
TEXT dlg_self_effect, "add_smalltext|Active: `2\001``|left|\n"

TEXT dlg_other, "add_label_with_icon|big|`w\001`` (level \002)|left|18|\nadd_spacer|small|\nadd_button|trade|Trade|noflags|0|0|\nadd_button|sendpm|Send Message|noflags|0|0|\nadd_button|friend_add|Add as Friend|noflags|0|0|\nadd_button|show_clothes|Show Clothes|noflags|0|0|\nadd_button|ignore_player|\003|noflags|0|0|\nadd_button|report_player|Report Player|noflags|0|0|\n"
TEXT dlg_other_ignore, "Ignore Player"
TEXT dlg_other_unignore, "Unignore Player"

TEXT dlg_clothes, "set_default_color|`o\nadd_label_with_icon|big|`w\001``'s Clothes|left|32|\nadd_spacer|small|\n"
TEXT dlg_clothes_item, "add_label_with_icon|small|\001|left|\002|\n"
TEXT dlg_clothes_none, "add_textbox|Nothing special today.|left|\n"
TEXT dlg_clothes_end, "add_quick_exit|\nend_dialog|show_clothes|Close||\n"

TEXT dlg_message, "set_default_color|`o\nadd_label|big|`wMessage to \001``|left|\nembed_data|user|\002\nadd_text_input|text|||120|\nend_dialog|sendpm_dialog|Cancel|Send|\n"

TEXT dlg_megaphone, "set_default_color|`o\nadd_label_with_icon|big|`wMegaphone``|left|2480|\nadd_textbox|Enter a message to broadcast to every player online! This will use up 1 Megaphone.|left|\nadd_text_input|message|||128|\nend_dialog|megaphone|Cancel|Broadcast|\n"

TEXT dlg_billboard, "set_default_color|`o\nadd_label_with_icon|big|`wYour Billboard``|left|8282|\nadd_smalltext|Others see it above your head.|left|\n"
TEXT dlg_billboard_item, "add_label_with_icon|small|Now showing: `w\001``|left|\002|\n"
TEXT dlg_billboard_form, "add_item_picker|billboard_item|Choose an item|What is your billboard about?|\nadd_checkbox|billboard_toggle|Show my billboard|\001|\nadd_checkbox|billboard_buying_toggle|I am buying, not selling|\002|\nadd_text_input|setprice|Price|\003|5|\nadd_checkbox|chk_peritem|World Locks for each item|\004|\nadd_checkbox|chk_perlock|Items for each World Lock|\005|\nend_dialog|billboard_edit|Cancel|Save|\n"
