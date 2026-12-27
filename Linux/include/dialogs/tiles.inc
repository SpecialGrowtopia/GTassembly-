TEXT dlg_tile, "set_default_color|`o\nadd_label_with_icon|big|`w\001``|left|\002|\nembed_data|tilex|\003\nembed_data|tiley|\004\n"
TEXT dlg_tile_edit, "set_default_color|`o\nadd_label_with_icon|big|`wEdit \001``|left|\002|\nembed_data|tilex|\003\nembed_data|tiley|\004\n"

TEXT dlg_door, "add_popup_name|DoorEdit|\nadd_text_input|door_name|Label|\001|100|\nadd_text_input|door_target|Destination|\002|24|\nadd_smalltext|Enter a Destination in this format: `2WORLDNAME:ID``|left|\nadd_smalltext|Leave `2WORLDNAME`` blank (:ID) to go to the door with `2ID`` in the `2Current World``.|left|\nadd_text_input|door_id|ID|\003|11|\nadd_smalltext|Set a unique `2ID`` to target this door as a Destination from another!|left|\nadd_checkbox|checkbox_locked|Is open to public|\004|\nend_dialog|door_edit|Cancel|OK|\n"

TEXT dlg_door_pass, "add_popup_name|DoorEdit|\nadd_text_input|door_name|Label|\001|100|\nadd_text_input|door_target|Destination|\002|24|\nadd_smalltext|Enter a Destination in this format: `2WORLDNAME:ID``|left|\nadd_smalltext|Leave `2WORLDNAME`` blank (:ID) to go to the door with `2ID`` in the `2Current World``.|left|\nadd_text_input|door_id|ID|\003|11|\nadd_smalltext|Set a unique `2ID`` to target this door as a Destination from another!|left|\nadd_text_input|pass|Password|\004|24|\nend_dialog|door_edit|Cancel|OK|\n"

TEXT dlg_door_ask, "add_textbox|The door requires a password.|left|\nadd_text_input|pass|Password||24|\nend_dialog|door_pass|Cancel|OK|\n"

TEXT dlg_sign, "add_popup_name|SignEdit|\nadd_textbox|What would you like to write on this sign?|left|\nadd_text_input|sign_text||\001|128|\nend_dialog|sign_edit|Cancel|OK|\n"

TEXT dlg_gateway, "add_checkbox|checkbox_public|Is open to public|\001|\nend_dialog|gateway_edit|Cancel|OK|\n"

TEXT dlg_blast, "set_default_color|`o\nadd_label_with_icon|big|`w\001``|left|\002|\nadd_textbox|Name the world you want to make. Only letters and numbers fit, 24 at most, and nobody may have used the name before.|left|\nadd_text_input|name|World name||24|\nembed_data|id|\002\nend_dialog|create_blast|Cancel|Make it|\n"
