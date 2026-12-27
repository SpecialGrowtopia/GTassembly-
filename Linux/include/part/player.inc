.equ OP_ROOM, 120
.equ PANEL_TURN, 1
.equ PANEL_READY, 2
.equ PANEL_OPEN, 4
.equ PANEL_OPEN_BIT, 2
.equ ICON_AWAY, 2
.equ STATUS_GHOST, 1
.equ STATUS_JUMP, 2
.equ STATUS_HIDDEN, 4
.equ STATUS_BARE, 8 | 16 | 32
.equ PERK_HIDE, 0
.equ PERK_AUTO, 1
.equ PERK_INSTANT, 2
.equ AUTO_EVERY, 200
.equ STATUS_TAPED, 8192
.equ FACING_LEFT, 0x10
.equ HEALTH_MOST, 10
.equ FIX_FIRST, 1000
.equ FIX_EVERY, 500

.equ STATUS_STAR, 32768
.equ STATUS_HORNS, 64
.equ STATUS_HALO, 128
.equ STATUS_FROZEN, 2048
.equ STATUS_ZOMBIE, 65536
.equ STATUS_SHADOW, 262144

.equ MOD_JUMP, STATUS_JUMP
.equ MOD_HAND, 1
.equ MOD_BUILD, 4
.equ MOD_HARD, 8
.equ MOD_FAST, 16
.equ MOD_HIGH, 32
.equ MOD_FALL, 64
.equ MOD_SWIM, 128
.equ MOD_PUSH, 256
.equ MOD_COOL, 512
.equ MOD_SLOW, 1024
.equ MOD_REAP, 2048
.equ MOD_MUTE, 4096
.equ MOD_SAFE, 8192
.equ MOD_STAR, STATUS_STAR

.equ BOON_XP, 0
.equ BOON_BLOCK, 1
.equ BOON_GEM, 2
.equ BOON_GROW, 3
.equ BOON_MACHINE, 4
.equ BOON_CROP, 5
.equ BOON_FUEL, 6
.equ BOON_LUCK, 7

.macro PART_player struct
.ifc \struct,PLAYER
F status
F punch
F health
F icon
F facing
F panel
F moved, 8
F said, 8
F turned, 8
F fixed, 8
F step, 64
F auto_at, 8
F auto_tile
F auto_busy
F boons, 8
F mods
F tone
F reaped
F opened
F magnet
F planting
F race
F teacher
F race_end, 8
F guild
F guild_grade
F guild_buff
F guild_until
F guild_level
F guild_members
F guild_xp
F guild_mascot
F guild_name, 28
F guild_by
F guard_at
F pet_by
F side, 8
F star_left, 4
F star_sector, 1
F star_step, 1
F star_event, 2
F fish_place, 8
F fish_at, 8
F fish_end, 8
F fish_rod, 8
F fish_tile
F fish_bait
F fish_stand
F geiger_tile
F geiger_for
F still_pad
F card_at, 8
F op, OP_ROOM
F quest_has
F quest_lives
F quest_tile
F quest_spare
F quest_start, 8
F quest_end, 8
F quest_lit, 8
F quest_fed, 8
F quest_race, 8
F quest_slots, 8
F play_end, 8
F worn, 20
F outfits
F flips
F shape
.endif
.endm
