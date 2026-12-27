.equ PASSING, 0
.equ LASTING, 1 << 16
.equ HIDDEN, 2 << 16
.equ BUZZ_WATCH, 5956
.equ DEVICE_SIZE, 32

.macro CHEAT name, points, most
.set CHEAT_\name, cheat_count
.set cheat_count, cheat_count + 1
.endm
.set cheat_count, 0
#include "tables/cheats.inc"
.purgem CHEAT

.macro PART_watch struct
.ifc \struct,PLAYER
F doubt, 8
F doubt_told, 8
F run_at, 8
F loft_at, 8
F riches, 8
F rich_gems, 8
F run
F loft_y
F rich_known
F spare_watch
F device, DEVICE_SIZE
.endif
.endm
