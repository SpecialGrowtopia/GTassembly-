dailies:
DAILY doctor, F_SURGERY, 5, 3130, 9068, day_ills
DAILY fish, F_WEIGHT, 1, 3042, 9074
DAILY cards, F_VILLAIN, 50, 3132, 9070, day_foes
DAILY star, F_STAR, 10, 9092, 9082, day_sectors
DAILY wolf, F_WOLF, 1, 3134, 9072
DAILY pets, F_TRAINER, 1, 4254, 9062
DAILY malady, F_SURGERY, 5, 9094, 9084, day_woes
DAILY crystal, F_SHARDS, 1, 3146, 9064
DAILY chef, F_DISH, 1, 4620, 9076
DAILY hunt, F_MAP, 1, 9096, 9086
DAILY geiger, F_GEIGER, 1, 4656, 9080
DAILY synth, F_CHEMSYNTH, 100, 4622, 9078
DAILY ghost, F_BOSS, 100, 9098, 9088
dailies_end:
.equ dailies_rows, (dailies_end - dailies) / DAILY_SIZE

.balign 2
day_tiers:
.short 1, 2, 20
.short 5, 2, 10
.short 10, 1, 5
.short 25, 1, 2
.short 50, 1, 1
.short 0xFFFF, 1, 0
day_solo: .short DAILY_prize, 3142, 3138
day_team: .short DAILY_guild, 9090, 9100
day_ills: .byte 0, 10, 10, 6, 6, 8, 12, 12, 17, 44, 24, 18, 28, 24, 24, 32, 36, 40, 50, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
day_woes: .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 20, 28, 22, 26, 46, 32, 32, 40, 30, 36
day_foes: .byte 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0
day_sectors: .byte 0, 2, 6, 7, 8, 10, 12, 12, 20
shard_worth: .byte 1, 1, 1, 2, 5, 0
