.equ F_DUEL, 1
.equ F_BREAK, 2
.equ F_PLANT, 3
.equ F_TOKEN, 4
.equ F_XP, 5
.equ F_SMASH, 6
.equ F_SURGERY, 7
.equ F_PROVIDER, 8
.equ F_FRUIT, 9
.equ F_VILLAIN, 10
.equ F_GEIGER, 11
.equ F_FISH, 12
.equ F_STAR, 13
.equ F_CHEMSYNTH, 14
.equ F_TRAINER, 15
.equ F_CRYSTAL, 16
.equ F_BOSS, 17
.equ F_RUN, 18
.equ F_GROW, 19
.equ F_COOK, 20
.equ F_GHOST, 21
.equ F_FOSSIL, 22
.equ F_WEIGHT, 23
.equ F_SHARDS, 24
.equ F_DISH, 25
.equ F_FAIR, 26
.equ F_WOLF, 27
.equ F_MAP, 28

.macro FEAT kind, amount=1, about=0
mov edx, \about
mov esi, \amount
mov edi, \kind
call feat
.endm
