.equ DAY, 86400
.equ WORM_NAME, 16
.equ PORT, 5530
.equ PORT_XP, 5325

STRUCT BEAST
F fed
F wet
F ill
F born
F silk
F tint
F item, 2
F dead, 1
F size, 1
F name, WORM_NAME + 4
ENDS
.set BEAST_exp, BEAST_born

.equ DEAD_ILL, 1
.equ DEAD_NEGLECT, 2
.equ DEAD_THIRST, 3
.equ DEAD_HUNGER, 4
.equ DEAD_AGE, 5
