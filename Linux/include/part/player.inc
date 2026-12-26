.equ STATUS_GHOST, 1
.equ STATUS_JUMP, 2
.equ STATUS_TAPED, 8192
.equ FACING_LEFT, 0x10
.equ HEALTH_MOST, 10
.equ FIX_FIRST, 1000
.equ FIX_EVERY, 500

.macro PART_player struct
.ifc \struct,PLAYER
F status
F punch
F health
F icon
F facing
F spare_player
F moved, 8
F said, 8
F turned, 8
F fixed, 8
F step, 64
.endif
.endm
