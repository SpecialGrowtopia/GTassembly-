#include "base.inc"
#include "job.inc"
#include "say.inc"
#include "enet/structs.inc"
#include "settings.inc"

.equ SLOTS, 64
.equ PACKET_LIMIT, 0x10000
.equ PEER_READY, 5
.equ WAITING_LIMIT, 0x40000
.equ TEXT_LIMIT, 8192
.equ OUT_SIZE, 0x300000
.equ LINE_SIZE, 16384
.equ ITEM_FILE_LIMIT, 33554372
.equ CLIENTS, 16
.equ PACKET_BLOCK, 48
.equ PACKET_TYPES, 0x2F
.equ WORLD_NAME, 24

.equ ON_NEW, 1
.equ ON_WAIT, 2
.equ ON_MENU, 4
.equ ON_WORLD, 8
.equ ON_REFUSED, 16
.equ ON_IN, ON_MENU | ON_WORLD
.equ ON_ANY, ON_NEW | ON_WAIT | ON_IN

.equ NEED_TILE, 1
.equ NEED_SPOT, 2

.macro RATE name, burst, every
.set RATE_\name, rate_count
.set rate_count, rate_count + 1
.endm
.set rate_count, 0
#include "tables/rates.inc"
.purgem RATE

.macro QUOTA name, burst, every
.set QUOTA_\name, quota_count
.set quota_count, quota_count + 1
.endm
.set quota_count, 0
#include "tables/quotas.inc"
.purgem QUOTA

#include "role.inc"

#include "part/login.inc"
#include "part/trade.inc"
#include "part/dialog.inc"
#include "part/chat.inc"
#include "part/shop.inc"
#include "part/world.inc"
#include "part/player.inc"
#include "part/crash.inc"
#include "part/watch.inc"
#include "part/haunt.inc"
#include "part/trek.inc"
#include "part/blast.inc"
#include "part/dungeon.inc"
#include "part/game.inc"

.macro PARTS struct
.irp part, login, trade, dialog, chat, shop, world, player, crash, watch, haunt, trek, blast, dungeon, game
PART_\part \struct
.endr
.endm

#include "store.inc"

STRUCT PLAYER
F index
F serial
F state
F client
F netid
F address
F name, 8
F account, 8
F world, 8
F place_x
F place_y
F speed_x
F speed_y
F tile_x
F tile_y
F since, 8
F second, 8
F heard
F floods
F got_items
F spare
F rates, 16 * 8
PARTS PLAYER
F full, -(at - 0) & 7
ENDS

STRUCT LIVE
F place, PLACE_SIZE
F next_netid
F hash
PARTS LIVE
ENDS
.equ LIVE_present, PLACE_keep + KEEP_present

STRUCT ITEM
F name
F about
F heal
F grow
F rarity, 2
F parent_a, 2
F parent_b, 2
F traits, 1
F class, 1
F kind, 1
F stuff, 1
F solid, 1
F tough, 1
F wear, 1
F stack, 1
F mods, 2
ENDS
.equ ITEM_SHIFT, 5
.if ITEM_SIZE != 1 << ITEM_SHIFT
.error "ITEM_SIZE"
.endif

STRUCT CLIENT
F version, 8
F protocol, 8
F accept, 8
F cache_host, 8
F cache_path, 8
F blocked, 8
F features, 8
F flags_menu, 8
F flags_world, 8
F map_version, 8
F map_value, 8
F gem_bits, 8
F buttons, 8
F unsized, 32
ENDS

STRUCT HEAD, -60
F message
F type, 1
F extra, 1
F less, 1
F more, 1
F netid
F uid
F flags
F amount
F id
F x
F y
F speed_x
F speed_y
F other
F tile_x
F tile_y
F length
ENDS

.equ FLAG_DATA, 8
.equ ITEM_PACKETS, 1 << 0x03 | 1 << 0x05 | 1 << 0x0D | 1 << 0x0E

.macro ITEM_AT register
shl \register, ITEM_SHIFT
add \register, [rip + items]
.endm

.macro ITEM_NAME register
ITEM_AT \register
movsxd \register, dword ptr [\register + ITEM_name]
add \register, [rip + names]
.endm

.macro ITEM_ABOUT register
ITEM_AT \register
movsxd \register, dword ptr [\register + ITEM_about]
add \register, [rip + names]
.endm

.macro EACH players:vararg
push r14
push r15
push \players
.Leach\@:
bsf rcx, [rsp]
jz .Lended\@
btr qword ptr [rsp], rcx
call player_at
.macro ENDEACH
jmp .Leach\@
.Lended\@:
pop rcx
pop r15
pop r14
.purgem ENDEACH
.endm
.endm
