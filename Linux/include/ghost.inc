.equ NPC_DELETE, 1
.equ NPC_ADD, 2
.equ NPC_MOVE, 3
.equ NPC_SUCKED, 4
.equ NPC_PLACE, 6
.equ NPC_DIE, 7
.equ NPC_OUCH, 9
.equ MONSTER, 21

STRUCT GHOST
F type, 1
F leaves, 1
F owner, 2
F by
F x
F y
F to_x
F to_y
F speed
F at, 4
ENDS
.if GHOST_SIZE != GHOST_ROOM
.error "ghost"
.endif
