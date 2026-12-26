TEXT dlg_lock, "add_popup_name|LockEdit|\nadd_textbox|Owner: `w\001``|left|\nadd_label|small|`wWho else can build``|left|\n"
TEXT dlg_lock_nobody, "add_smalltext|Nobody so far.|left|\n"
TEXT dlg_lock_person, "add_checkbox|LockAdmin#\001|\002|1|\n"
TEXT dlg_lock_invite, "add_player_picker|NewAdminNetID|`wTrust a player``|\nadd_spacer|small|\n"

TEXT dlg_lock_world, "add_checkbox|WorldPublic|Everyone can build and break|\001|\nadd_text_input|EntryLevel|Lowest level to enter|\002|3|\nadd_text_input|WorldTimer|Minutes a visitor may stay, 0 for no limit|\003|3|\nadd_checkbox|SetAsHome|This is my home world (not ready yet)|0|\nadd_spacer|small|\nadd_checkbox|NoMusic|Turn the music off|\004|\nadd_checkbox|InvisibleMusic|Hide music blocks from others|\005|\nadd_text_input|Tempo|Music speed|\006|3|\nadd_button|worldkey|Get a World Key|noflags|0|0|\nend_dialog|lock_edit|Cancel|Save|\n"

TEXT dlg_lock_builder, "add_checkbox|BuildingOnly|Visitors may only place. When off, they may only break|\001|\nadd_checkbox|RestrictAdmins|The same rule for trusted players|\002|\n"
TEXT dlg_lock_area, "add_checkbox|AreaPublic|Everyone can use this area|\001|\nadd_checkbox|IgnoreEmptyAir|Skip empty tiles|\002|\nadd_checkbox|AirOnly|Take empty tiles only|\003|\nadd_button|Reapply|Measure the area again|noflags|0|0|\nend_dialog|lock_edit|Cancel|Save|\n"

TEXT dlg_lock_leave, "add_textbox|`w\001`` owns this lock and lets you build here.|left|\nadd_textbox|Do you want to give that up? Only the owner can let you back in.|left|\nend_dialog|remove_self_access|Keep it|Give it up|\n"
