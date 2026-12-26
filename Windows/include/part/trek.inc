.macro PART_trek struct
.ifc \struct,PLAYER
F trek
F trek_ends
F trek_got
F trek_load
F souls
F wells, 12
F sigil
F goblin
F goblin_asked
F wet
F dry
F shield
F streak
F refill
F game
F game_ends
F game_points
F game_card
F game_back
F joy
.endif
.ifc \struct,LIVE
F mood
F mood_rest
F locke
F joy
.endif
.endm
