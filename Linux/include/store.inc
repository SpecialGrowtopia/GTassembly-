.equ PROFILE_VERSION, 1
.equ BAG_VERSION, 1
.equ WORLD_VERSION, 1
.equ STACK_MAX, 200
.equ BAG_HARD_LIMIT, 4096
.equ GEM_ITEM, 112

.equ CHANGE_SLOTS, 0x10000
.equ CHANGE_VAULT, 0x10001

.equ LAYOUT, 2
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
.equ BAN_REASON, 64
.equ FOREVER, 1 << 40

.equ SLOTS_WORN, 10
.equ FAVORITES, 20
.equ NAME_SHOWN, 28

.equ SCORE_XP, 0
.equ SCORE_BLOCKS, 1
.equ SCORE_GEMS, 2
.equ SCORES, 3
.equ SPANS, 4
.equ BOARDS, SCORES * SPANS

.equ STATS, 128
.equ BUFF_SLOTS, 8
.equ SUB_TIERS, 7
.equ RING_TASKS, 19
.equ RUNGS, 16
.equ LEGENDS, 9
.equ LEGEND_STEPS, 20
.equ ILLS, 29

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
F used_hide
F used_auto
F used_instant
F used_since, 8
F switches
F fakename, NAME_SHOWN
F title, NAME_SHOWN
F score, SCORES*8
F score_span, SPANS*4
F score_base, SCORES*SPANS*8
F stats, STATS*4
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

.macro STAT name, count=1
.set STAT_\name, stat_at
.set stat_at, stat_at + 4 * (\count)
.endm
.set stat_at, ACCOUNT_profile + PROFILE_stats
#include "tables/stats.inc"
.set stats_half, ACCOUNT_profile + PROFILE_stats + 2 * STATS
.if stat_at > stats_half
.error "stats.inc"
.endif
.set stat_at, stats_half
#include "tables/stats2.inc"
.if stat_at > stats_half + 2 * STATS || PROFILE_SIZE > 1023
.error "stats2.inc"
.endif
.purgem STAT

STRUCT WORLDHEAD
F flags
F last_drop
F tempo, 2
F timer, 2
F entry_level, 1
F weather, 1
F weather_tile, 2
F lock_tile, 2
F visited, 2
F nuked_until, 8
F blast, 2
F spare, 6
ENDS

.equ WORLD_PUBLIC, 1
.equ WORLD_NO_MUSIC, 2
.equ WORLD_HIDDEN_MUSIC, 4

.equ WORLD_WIDE, 250
.equ WORLD_HIGH, 120
.equ WORLD_TILES, WORLD_WIDE * WORLD_HIGH
.equ WORLD_DROPS, 400
.equ WORLD_PLANES, 7
.equ NOTES_MOST, 0xE0000
.equ NOTE_LARGE, 0x600
.equ NOTES_ROOM, NOTES_MOST + NOTE_LARGE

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
F wide
F high
F count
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

.equ NOTE_VEND, 4
.equ NOTE_GOODS, 5
.equ NOTE_SAFE, 6
.equ NOTE_AUTO, 7
.equ NOTE_BID, 8
.equ NOTE_OWED, 9
.equ NOTE_RACE, 10
.equ NOTE_WON, 11
.equ NOTE_CAGE, 12
.equ NOTE_BOT, 13
.equ NOTE_GUILD, 14
.equ NOTE_SONG, 15
.equ NOTE_LETTER, 0x21
.equ NOTE_HEART, 0x2E
.equ NOTE_DRESS, 0x31
.equ NOTE_CAMERA, 0x32
.equ NOTE_ART, 0x4C
.equ NOTE_SKY, 0x86
.equ NOTE_MAGNET, 0x6F

STRUCT VENDNOTE, NOTE_SIZE
F item, 2
F spare, 2
F price
F stock
F earned
ENDS

STRUCT GOODNOTE, NOTE_SIZE
F item, 2
F count, 2
ENDS

STRUCT AUTONOTE, NOTE_SIZE
F item, 2
F on, 2
F gems
F at
ENDS

STRUCT BIDNOTE, NOTE_SIZE
F item, 2
F count, 2
F price
F until
F seller
F bidder
F name, 32
ENDS

STRUCT RACENOTE, NOTE_SIZE
F item, 2
F stock, 2
F each, 2
F spare_race, 2
F seconds
ENDS

STRUCT WONNOTE, NOTE_SIZE
F uid
ENDS

STRUCT GUILDNOTE, NOTE_SIZE
F id
F mascot
F level
ENDS

STRUCT BOTNOTE, NOTE_SIZE
F count, 1
F orders, 23
ENDS

STRUCT LETTERNOTE, NOTE_SIZE
F uid
F at
F item, 2
F count, 2
F length, 2
F text, 0
ENDS

STRUCT SKYNOTE, NOTE_SIZE
F minutes, 2
F count, 2
F items, 20
ENDS

STRUCT DRESSNOTE, NOTE_SIZE
F worn, 20
F text, 0
ENDS

STRUCT MAGNETNOTE, NOTE_SIZE
F item, 2
F count, 2
F most, 2
F flags, 2
ENDS

STRUCT CAGENOTE, NOTE_SIZE
F items, 6
F name, 26
ENDS

STRUCT OWEDNOTE, NOTE_SIZE
F item, 2
F count, 2
F uid
ENDS

STRUCT SAFENOTE, NOTE_SIZE
F pass, 32
F answer, 32
F ask, 0
ENDS

.equ CRIME, 2302
.equ STUFF, 3832
.equ WALLPAPER, 5000
.equ POOL_MOST, 10
.equ SHOTS, 20
.equ SHOT, 32
.equ SHOT_NAME, 10

STRUCT CATCH
F item, 2
F size, 1
F spare, 1
ENDS

STRUCT POOL
F glow, 1
F count, 1
F spare, 2
F fish, POOL_MOST * CATCH_SIZE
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

.macro EARN what, account, amount
add qword ptr [\account + ACCOUNT_profile + PROFILE_score + SCORE_\what * 8], \amount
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
