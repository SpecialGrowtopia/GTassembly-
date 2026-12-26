.macro HUNT map, sky, feat, hint, riddle, gives=0, spot=0, day=0, least=0, most=0xFFFF
.short \map, \sky, \spot, \feat, \least, \most, \gives, \day
LINK \hint
LINK \riddle
.endm
.balign 4
hunts:
HUNT 7592, 2, F_SURGERY, hint_dark, riddle_mend
HUNT 7594, 5, F_VILLAIN, hint_dry, riddle_brawl
HUNT 7596, 3, F_GEIGER, hint_wet, riddle_tick
HUNT 7598, 7, F_CHEMSYNTH, hint_mars, riddle_mix
HUNT 7600, 15, F_STAR, hint_space, riddle_star
HUNT 7602, 32, F_TRAINER, hint_wild, riddle_pets
HUNT 8868, 31, F_CRYSTAL, hint_loki, riddle_loki, 8862, 0, 1, 2254, 2264
HUNT 7604, 2, F_SURGERY, hint_tyr, riddle_tyr, 7646, 0, 2, 18, 18
HUNT 7606, 2, F_VILLAIN, hint_odin, riddle_odin, 7648, 0, 3, 11, 12
HUNT 7608, 2, F_RUN, hint_thor, riddle_thor, 7654, 0, 4, 4, 4
HUNT 7610, 2, F_GROW, hint_frigg, riddle_frigg, 7652, 0, 5
HUNT 7612, 42, F_BOSS, hint_first, riddle_first, 7614
HUNT 7614, ANY_SKY, F_SURGERY, hint_second, riddle_second, 7616, 280, 0, 17, 18
HUNT 7616, 44, F_RUN, hint_third, riddle_third, 7618, 0, 0, 5, 8
HUNT 7618, ANY_SKY, F_STAR, hint_fourth, riddle_fourth, 7650, ZOMBIE
.set hunts_rows, (. - hunts) / HUNT_ROW

clues:
.short 2918, 0
LINK clue_1
.short 2920, 0
LINK clue_2
.short 2922, 0
LINK clue_3
.short 2924, 0
LINK clue_4
clues_end:

scroll_words: .asciz "PUT", "A", "LABORATORY", "OVER", "ONE", "LEAF", "BLOCK", "FEED", "IT", "AFRO", "DUNGEON", "DOOR", "SEED", "AND", "THIS", "SCROLL", "PUNCH", "IT", "AT", "MIDNIGHT"
