DEED give, give, deed_goods, ITEMS, ITEM, ME, 1
DEED giveitems, giveitems, deed_goods, ITEMS, ITEM, PLAYER, 1
ALIAS giveitem, giveitems, deed_goods, ITEMS, ITEM, PLAYER, 1
ALIAS items, giveitems, deed_goods, ITEMS, ITEM, PLAYER, 1
DEED takeitems, takeitems, deed_goods, ITEMS, ITEM, PLAYER, -1
PRESS setitems, value, deed_goods, ITEMS, ITEM, PLAYER, 0
DEED givegems, givegems, deed_gems, ITEMS, COUNT, PLAYER, 1
PRESS takegems, value, deed_gems, ITEMS, COUNT, PLAYER, -1
PRESS setgems, value, deed_gems, ITEMS, COUNT, PLAYER, 0
PRESS level, value, deed_level, ITEMS, COUNT, PLAYER
PRESS wear, value, deed_wear, ITEMS, ITEM, PLAYER
DEED ban, ban, deed_ban, BAN, HOURS, PLAYER, BAN_NEVER, OTHERS
DEED unban, unban, deed_ban, UNBAN, NOTHING, PLAYER, 0, OTHERS
DEED mute, mute, deed_mute, MUTE, HOURS, PLAYER, MUTE_USUAL, OTHERS
DEED unmute, unmute, deed_mute, UNMUTE, NOTHING, PLAYER, 0, OTHERS
DEED kick, kick, deed_kick, KICK, NOTHING, PLAYER, 0, OTHERS
DEED nuke, nuke, deed_nuke, NUKE, HOURS, HERE, 1
DEED unnuke, unnuke, deed_nuke, NUKE, NOTHING, WORLD, 0
DEED role, role, deed_role, RAISE, ROLE, PLAYER, 0, OTHERS
DEED setname, setname, deed_name, RENAME, TEXT, PLAYER
DEED fakename, fakename, deed_alias, RENAME, TEXT, PLAYER, 0
DEED title, settitle, deed_alias, RENAME, TEXT, PLAYER, 1
DEED panel, panel, deed_panel, STAFF, HOURS, PLAYER, 0, LOOK
DEED logs, logs, deed_logs, STAFF, NOTHING, PLAYER
PRESS save, value, deed_save, STAFF, FORM, PLAYER
