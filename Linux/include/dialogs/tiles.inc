TEXT dlg_tile, "set_default_color|`o\nadd_label_with_icon|big|`w\001``|left|\002|\nembed_data|tilex|\003\nembed_data|tiley|\004\n"

TEXT dlg_door, "add_popup_name|DoorEdit|\nadd_text_input|door_name|Name on the door|\001|100|\nadd_text_input|door_target|Leads to|\002|24|\nadd_smalltext|Use `wWORLD``, `wWORLD:ID`` for a certain door there, or `w:ID`` for a door in this world. An empty box leads nowhere.|left|\nadd_text_input|door_id|ID of this door|\003|11|\nadd_checkbox|checkbox_locked|Everyone may walk through|\004|\nend_dialog|door_edit|Cancel|Save|\n"

TEXT dlg_sign, "add_popup_name|SignEdit|\nadd_textbox|What should people read here?|left|\nadd_text_input|sign_text||\001|128|\nend_dialog|sign_edit|Cancel|Save|\n"

TEXT dlg_gateway, "add_checkbox|checkbox_public|Everyone may walk through|\001|\nend_dialog|gateway_edit|Cancel|Save|\n"

TEXT dlg_vending, "add_textbox|This machine has nothing for sale. Selling through machines is not possible yet.|left|\nend_dialog|vending||Close|\n"

TEXT dlg_blast, "set_default_color|`o\nadd_label_with_icon|big|`w\001``|left|\002|\nadd_textbox|Name the world you want to make. Only letters and numbers fit, 24 at most, and nobody may have used the name before.|left|\nadd_text_input|name|World name||24|\nembed_data|id|\002\nend_dialog|create_blast|Cancel|Make it|\n"
