TEXT dlg_lock, "add_popup_name|LockEdit|\nadd_label|small|`wAccess list:``|left|\nadd_spacer|small|\n"
TEXT dlg_lock_nobody, "add_textbox|Currently, you're the only one with access.|left|\n"
TEXT dlg_lock_person, "add_checkbox|LockAdmin#\001|\002|1|\n"
TEXT dlg_lock_invite, "add_spacer|small|\nadd_player_picker|NewAdminNetID|`wAdd``|\nadd_spacer|small|\n"

TEXT dlg_lock_world, "add_checkbox|WorldPublic|Allow anyone to Build and Break|\001|\nadd_checkbox|NoMusic|Disable Custom Music Blocks|\004|\nadd_text_input|Tempo|Music BPM|\006|3|\nadd_checkbox|InvisibleMusic|Make Custom Music Blocks invisible|\005|\nadd_spacer|small|\nadd_text_input|EntryLevel|World Level|\002|3|\nadd_smalltext|Set minimum world entry level.|left|\nadd_text_input|WorldTimer|World Timer|\003|3|\nadd_smalltext|Minutes a visitor may stay. 0 means no limit.|left|\nadd_button|worldkey|`wGet World Key``|noflags|0|0|\nend_dialog|lock_edit|Cancel|OK|\n"

TEXT dlg_lock_builder, "add_checkbox|BuildingOnly|Only Allow Building!|\001|\nadd_smalltext|Leave unchecked to only allow Breaking!|left|\nadd_checkbox|RestrictAdmins|Admins Are Limited|\002|\nadd_smalltext|Admins may only build or only break too.|left|\n"
TEXT dlg_lock_area, "add_checkbox|AreaPublic|Allow anyone to Build and Break|\001|\nadd_checkbox|IgnoreEmptyAir|Ignore empty air|\002|\nadd_checkbox|AirOnly|Only lock empty air|\003|\nadd_button|Reapply|`wRe-apply lock``|noflags|0|0|\nend_dialog|lock_edit|Cancel|OK|\n"

TEXT dlg_lock_leave, "add_textbox|This lock is owned by `w\001``, but I have access on it.|left|\nadd_textbox|Remove my access? Only the owner can give it back.|left|\nend_dialog|remove_self_access|Cancel|Remove My Access|\n"
