.equ FOES, 32
.equ HAVES, 32

.macro PART_dungeon struct
.ifc \struct,PLAYER
F dg
F dg_lives
F dg_hp
F dg_max
F dg_bonus
F dg_crit
F dg_wound
F dg_vamp
F dg_reap
F dg_boom
F dg_ward
F dg_aura
F dg_arm
F dg_souls
F dg_got
F dg_deaths
F dg_dealt
F dg_rooms
F dg_buys
F dg_ready
F dg_ends
F dg_ward_at
F dg_aura_at
F dg_swing
F dg_have, HAVES
.endif
.ifc \struct,LIVE
F dg_room
F dg_state
F dg_until
F dg_party
F dg_rooms
F dg_boss
F dg_special
F dg_left
F dg_lead
F dg_aim, 8
F dg_sick, FOES
.endif
.endm
