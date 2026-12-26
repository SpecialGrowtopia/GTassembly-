.macro PART_blast struct
.ifc \struct,PLAYER
.endif
.ifc \struct,LIVE
F rule
F ends
.endif
.endm
