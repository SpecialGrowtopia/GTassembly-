.equ DOOR_ID, 11
.equ GOAL_SIZE, WORLD_NAME + DOOR_ID + 5
.equ OFFERS, 16
.equ FRESH, 10
.equ BUSY_MOST, 10

.equ FIST, 18
.equ WRENCH, 32
.equ MAIN_DOOR, 6
.equ BEDROCK, 8
.equ BUILDER_LOCK, 4994

.equ TILE_EXTRA, 0x0001
.equ TILE_LOCKED, 0x0002
.equ TILE_MIXED, 0x000C
.equ TILE_TREE, 0x0010
.equ TILE_CLOSED, 0x0010
.equ TILE_FLIPPED, 0x0020
.equ TILE_ON, 0x0040
.equ TILE_PUBLIC, 0x0080
.equ TILE_WET, 0x0400
.equ TILE_GLUED, 0x0800
.equ TILE_FIRE, 0x1000
.equ TILE_PAINT, 0xE000
.equ TILE_STAYS, TILE_LOCKED | TILE_WET | TILE_GLUED | TILE_FIRE

.equ KIND_NUMBER, 0x1F
.equ KIND_SWITCH, 0x20
.equ KIND_OPEN, 0x40
.equ KIND_LATER, 0x80

.equ IS_DOOR, 0x02
.equ IS_LOCK, 0x03
.equ IS_GEM, 0x04
.equ IS_USED, 0x08
.equ IS_GATE, 0x09
.equ IS_SIGN, 0x0A
.equ IS_MAIN_DOOR, 0x0D
.equ IS_STRONG, 0x0F
.equ IS_BACK, 0x12
.equ IS_SEED, 0x13
.equ IS_CLOTHES, 0x14
.equ IS_PORTAL, 0x1A
.equ IS_CHECKPOINT, 0x1B
.equ IS_MACHINE, 0x26
.equ IS_WEATHER, 0x29
.equ IS_VENDING, 0x3E
.equ IS_ANCES, 0x6B

.equ RANK_NONE, 0
.equ RANK_PUBLIC, 1
.equ RANK_ACCESS, 2
.equ RANK_OWNER, 3

.equ TO_BUILD, 0
.equ TO_BREAK, 1

.macro PART_world struct
.ifc \struct,PLAYER
F spawn
F offer_count
F offers, OFFERS * 2
F goal, GOAL_SIZE
F fresh, FRESH * 4
F fresh_at
F entered
F blast
F spare_world
.endif
.ifc \struct,LIVE
F hits, WORLD_TILES * 4
.endif
.endm

