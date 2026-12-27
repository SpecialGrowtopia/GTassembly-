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
.equ KIND_WIDE, 0x1F
.equ KIND_SWITCH, 0x20
.equ KIND_OPEN, 0x40
.equ KIND_LATER, 0x80

.equ WORLD_LOCK, 242
.equ DIAMOND_LOCK, 1796
.equ BLUE_LOCK, 7188

.equ IS_DOOR, 0x02
.equ IS_LOCK, 0x03
.equ IS_GEM, 0x04
.equ IS_USED, 0x08
.equ IS_PART, 0x25
.equ IS_GATE, 0x09
.equ IS_SIGN, 0x0A
.equ IS_MAIN_DOOR, 0x0D
.equ IS_STRONG, 0x0F
.equ IS_BACK, 0x12
.equ IS_SEED, 0x13
.equ IS_CLOTHES, 0x14
.equ IS_FISH, 0x40
.equ IS_TOKEN, 0x73
.equ IS_PORTAL, 0x1A
.equ IS_CHECKPOINT, 0x1B
.equ IS_MACHINE, 0x26
.equ IS_WEATHER, 0x29
.equ IS_VENDING, 0x3E
.equ IS_SUNGATE, 0x2B
.equ IS_FRIEND_GATE, 0x8E
.equ IS_VIP, 0x54
.equ IS_BOOTH, 0x37
.equ IS_REMOTE, 0x70
.equ IS_ANCES, 0x6B
.equ SLOT_ANCES, 9
.equ WORLD_KEY, 1424
.equ OLD_CALENDAR, 5318
.equ PASS_DOOR, 762
.equ PROTOSTAR, 12048
.equ DOOR_PASS, 24
.equ DATA_BEDROCK, 3760
.equ DATA_HULL, 6546

.equ RANK_NONE, 0
.equ RANK_PUBLIC, 1
.equ RANK_ACCESS, 2
.equ RANK_OWNER, 3

.equ JAM_SIGNAL, 1
.equ JAM_PUNCH, 2
.equ JAM_ZOMBIE, 4
.equ JAM_PINE, 8
.equ JAM_DROPS, 16
.equ JAM_BALLOON, 32
.equ JAM_LAMP, 64
.equ JAM_BOT, 128
.equ JAM_ALWAYS, 0xFF00
.equ JAM_TRAP, 0x100
.equ JAM_AUTO, 0x200
.equ JAM_BID, 0x400
.equ JAM_SUN, 0x800
.equ JAM_STEP, 0x2000
.equ JAM_ENGINE, 0x4000
.equ JAM_CHARM, 0x1000
.equ JAM_MAGNET, 0x8000
.equ JAM_XENO, 3
.equ JAM_HEART, 5
.equ JAM_CAMERA, 6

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
F trod
F burnt
F spare_world
F puff_tile
F puff_at
.endif
.ifc \struct,LIVE
F hits, WORLD_TILES * 4
F jams
F give
F deny
F dry
F cams
F hearts
F jam_left
F jam_next
.endif
.endm

