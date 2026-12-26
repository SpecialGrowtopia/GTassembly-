parks:
PARK park_mountain, RULE_PARK, 0, mountain_make
PARK park_maw, RULE_MAW, 9, maw_make
PARK park_beach, 7, 4, bouncer_make
PARK park_growch, 4, 12, growch_make
PARK park_war, 6, 33, war_make
PARK park_fair, 5, 0, fair_make
.equ parks_count, (. - parks) / 12
park_mountain: .asciz "LEGENDARYMOUNTAIN"
park_maw: .asciz "GROWGANOTH"
park_beach: .asciz "BEACHPARTYGAME"
park_growch: .asciz "GROWCH"
park_war: .asciz "BALLOONWARZ"
park_fair: .asciz "CARNIVAL"
.balign 2
climb_maw: .short 1222, 1226, 4, FLAME, 1, 22, 1
