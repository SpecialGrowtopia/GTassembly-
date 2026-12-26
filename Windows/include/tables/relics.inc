TABLE relics, 2
.short 1694, RELIC_ROPE
.short 1696, RELIC_KEY
.short 1698, RELIC_IDOL
.short 1700, RELIC_BANANA
.short 1702, RELIC_TORCH
.short 4716, RELIC_PINEAPPLE
.short 4738, RELIC_GOBLET
relics_end:
ENDTABLE
TABLE veils, 2
.short RELIC_KEY, 4698
.short RELIC_PLACED, 4710
.short RELIC_PAID, 4744
.short RELIC_LIT, 4706
.short RELIC_FED, 4712
veils_end:
ENDTABLE
quest_none: .zero QUEST_SIZE
story_codes: .ascii "RKIBTPG"
story_sizes: .byte 100, 60, WORLD_NAME
story_words: .ascii "Line\0\0\0\0Button\0\0Leads to"
story_none: .zero STORY_ROWS + 1
