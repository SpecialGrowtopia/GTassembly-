.macro PART_login struct
.ifc \struct,PLAYER
F country
F replaced
.endif
.ifc \struct,ACCOUNT
F banned_until, 8
F ban_reason, BAN_REASON
F marked
.endif
.endm
