.equ GHOSTS, 32
.equ GHOST_ROOM, 32

.macro PART_haunt struct
.ifc \struct,PLAYER
F beam, 16
F beam_way, 8
F beam_at, 8
F ghost_at, 8
F mind_at, 8
F chose_at, 8
F gesture_at, 8
F gesture
F chosen
.endif
.ifc \struct,LIVE
F ghosts, GHOSTS * GHOST_ROOM
F boss_by, 8
F boss_core, 8
F boss_life
F haunts
F haunt_s
F nodes
F field, 16
.endif
.endm
