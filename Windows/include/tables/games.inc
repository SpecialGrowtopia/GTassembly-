.macro RULE least, most, usual, label
.short \least, \most, \usual, 0
.asciz "\label"
.balign 32
.endm
.macro SWITCH label
.asciz "\label"
.balign 32
.endm

.balign 32
rules:
RULE 0, 4, 2, "Teams, 0 for none"
RULE 0, 100, 0, "Lives, 0 for endless"
RULE 0, 9999, 300, "Seconds, 0 for endless"
RULE 0, 9999, 0, "Score to win, 0 off"
RULE 0, 100, 1, "Smallest team size"
RULE 0, 100, 0, "Biggest team, 0 off"
RULE -99, 99, 1, "Points: kill"
RULE -99, 99, 5, "Points: last one"
RULE -99, 99, 1, "Points: own goal"
RULE -99, 99, 5, "Points: flag"
RULE -99, 99, 1, "Points: smash"
RULE -99, 99, 0, "Points: dying"
RULE 0, 20, 5, "Hits to kill, 0 off"
RULE 0, 100, 3, "Hits to smash, 0 off"
.equ rules_rows, (. - rules) / 32
switches:
SWITCH "Respawn after scoring"
SWITCH "Reset after any score"
SWITCH "World owner plays"
SWITCH "Late joins"
SWITCH "Smash enemy blocks"
SWITCH "Smash own blocks"
.equ switches_rows, (. - switches) / 32
.equ SWITCHES_USUAL, OWNER_PLAYS | LATE_JOINS | SMASH_ENEMY
.balign 8
team_names:
.asciz "`8Grey``"
.balign 32
.asciz "`4Red Rabbits``"
.balign 32
.asciz "`1Blue Bombers``"
.balign 32
.asciz "`9Yellow Yaks``"
.balign 32
.asciz "`5Purple Penguins``"
.balign 32
