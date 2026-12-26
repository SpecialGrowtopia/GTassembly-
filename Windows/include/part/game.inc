.macro PART_game struct
.ifc \struct,PLAYER
F squad
F tally
F spares
F hurts
F foe
F flag
F downed, 8
F show
F show_vote
F show_told
F spare_show
.endif
.ifc \struct,LIVE
F game
F sides
F game_end, 8
F tallies, 5 * 4
F lens
F lens_end
F lens_look
F show_step
F show_end
F show_theme
F show_spot
F show_cast, 5 * 4
.endif
.endm
