.set right_count, 0
.irp right, ANY, MENU, HIDE, STAFF, KICK, BAN, BAN_LONG, UNBAN, MUTE, MUTE_LONG, UNMUTE, NUKE, RENAME, RAISE, ITEMS, LOCKS, FAR
.equ CAN_\right, right_count
.set right_count, right_count + 1
.endr

.macro CAN_ADD first, rest:vararg
.set rights, rights | 1 << CAN_\first
.ifnb \rest
CAN_ADD \rest
.endif
.endm

.macro ROLE name, tag, hide, auto, instant, list:vararg
.equ ROLE_\name, role_count
.set role_count, role_count + 1
.endm
.set role_count, 0
#include "tables/roles.inc"
.purgem ROLE

.equ NO_LIMIT, 0x7fffffff
.equ BAN_SHORT_HOURS, 168

STRUCT ROLEROW
F rights
F hide
F auto
F instant
F tag
F word
ENDS
