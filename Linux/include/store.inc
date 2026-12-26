.equ PROFILE_VERSION, 1
.equ BAG_VERSION, 1
.equ WORLD_VERSION, 1
.equ STACK_MAX, 200
.equ BAG_HARD_LIMIT, 4096
.equ GEM_ITEM, 112

.equ CHANGE_SLOTS, 0x10000
.equ CHANGE_VAULT, 0x10001

.equ LAYOUT, 1
.equ LEVEL_MAX, 125
.equ SKIN_DEFAULT, 0x96ace1ff

.equ PURSE_SHORT, 1
.equ PURSE_FULL, 2
.equ PURSE_CROWDED, 3

.equ OPEN_MISSING, 1
.equ OPEN_DAMAGED, 2
.equ OPEN_DOWN, 3
.equ OPEN_BUSY, 4

STRUCT BUF
F data, 8
F used, 8
F room, 8
ENDS

STRUCT KEEP
F next, 8
F pack, 8
F batch, 8
F changed, 1
F code, 7
F shelf, 8
F present, 8
F until, 8
F free, 8
F key, 32
ENDS

STRUCT PURSE
F gems, 8
F vault, 8
F slots
F used
F items, 0
ENDS

.equ RECENT_WORLDS, 6

.equ SLOTS_WORN, 10
.equ FAVORITES, 20

STRUCT PROFILE
F skin
F hair
F clothes, SLOTS_WORN*2
F favorites, FAVORITES*2
F muted_until, 8
F fires
F billboard_item, 2
F billboard_price, 2
F billboard_flags, 1
F options, 1
F rewarded, 2
F chests
F recent, RECENT_WORLDS*WORLD_NAME
F spare
ENDS

STRUCT ACCOUNT
F keep, KEEP_SIZE
F role, 1
F name_size, 1
F level, 2
F xp
F born, 8
F gift, 8
F room
F spare
F bonds, BUF_SIZE
F worlds, BUF_SIZE
F name, 80
PARTS ACCOUNT
F full, -at & 7
F profile, PROFILE_SIZE
F purse, PURSE_SIZE
ENDS
.equ ACCOUNT_id, ACCOUNT_keep + KEEP_key + 4

STRUCT WORLDHEAD
F flags
F last_drop
F tempo, 2
F timer, 2
F entry_level, 1
F weather, 1
F weather_tile, 2
F lock_tile, 2
F spare, 2
ENDS

.equ WORLD_PUBLIC, 1
.equ WORLD_NO_MUSIC, 2
.equ WORLD_HIDDEN_MUSIC, 4

.equ WORLD_WIDE, 100
.equ WORLD_HIGH, 60
.equ WORLD_TILES, WORLD_WIDE * WORLD_HIGH
.equ WORLD_DROPS, 400
.equ WORLD_PLANES, 7
.equ NOTES_MOST, 0xE0000
.equ NOTES_ROOM, NOTES_MOST + 0x400

STRUCT TILE
F front, 2
F back, 2
F lock, 2
F flags, 2
ENDS

STRUCT PLACE
F keep, KEEP_SIZE
F owned_at, 8
F owner
F drop_count
F notes, BUF_SIZE
F head, WORLDHEAD_SIZE
F spare
F tiles, WORLD_TILES*8
F stamps, WORLD_TILES*4
F values, WORLD_TILES*2
F drops, WORLD_DROPS*16
ENDS
.equ PLACE_name_size, PLACE_keep + KEEP_key
.equ PLACE_name, PLACE_keep + KEEP_key + 4

STRUCT WORLDFILE
F version, 1
F wide, 1
F high, 1
F planes, 1
F head_size, 2
F drops, 2
F plane_size
F note_size
F body, 0
ENDS

.equ BILLBOARD_SHOWN, 1
.equ BILLBOARD_BUYING, 2
.equ BILLBOARD_PER_LOCK, 4

.equ NOTE_PERSON, 0
.equ NOTE_DOOR, 1
.equ NOTE_SIGN, 2
.equ NOTE_LOCK, 3

STRUCT NOTE
F tile, 2
F size, 2
F kind, 1
F spare, 3
F body, 0
ENDS

STRUCT PERSONNOTE, NOTE_SIZE
F uid
ENDS

STRUCT DOORNOTE, NOTE_SIZE
F label, 1
F target, 1
F id, 1
F texts, 0
ENDS

.equ LOCK_SKIP_EMPTY, 1
.equ LOCK_ONLY_EMPTY, 2
.equ LOCK_BUILDING_ONLY, 4
.equ LOCK_RESTRICTED, 8

STRUCT LOCKNOTE, NOTE_SIZE
F owner
F flags
ENDS

STRUCT RECORD
F query
F size
F owner, 8
F body, 0
ENDS

STRUCT BATCH
F number, 8
F size, 8
F body, 0
ENDS

.macro TOUCH object
cmp byte ptr [\object + KEEP_changed], 0
jne .Ltouched\@
push rdi
mov rdi, \object
call keep_touch
pop rdi
.Ltouched\@:
.endm

.set QUERIES, 0
.macro QUERY name, in, out, text:vararg
.equ SQL_\name, QUERIES
.set QUERIES, QUERIES + 1
.ifdef QUERY_TEXTS
.asciz "\in"
.asciz "\out"
.asciz \text
.endif
.endm

.equ SQL_LOST, 1
.equ SQL_LATER, 2
.equ SQL_NEVER, 3
.equ SQL_REPLACED, 4
