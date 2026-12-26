.equ CRASH_ENTER, 0
.equ CRASH_PLACE, 1
.equ CRASH_DIALOG, 2
.equ CRASH_WEAR, 3
.equ CRASH_FAULT, 4
.equ CRASH_SERVER, 5

.macro PART_crash struct
.ifc \struct,PLAYER
F alive, 8
F risk_at, 8
F risk_kind
F risk_code
F risk_tile
F rescues
.endif
.endm
