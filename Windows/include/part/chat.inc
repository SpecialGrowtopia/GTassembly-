.equ TALKS, 5

.macro PART_chat struct
.ifc \struct,PLAYER
F talks, TALKS * 8
F greeted
F spare_chat
.endif
.endm
