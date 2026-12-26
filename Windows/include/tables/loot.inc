.equ CHEST_BONUS_EVERY, 100
.equ CHEST_BONUS_ITEM, 9350
.equ FIRE_BONUS_EVERY, 100
.equ FIRE_BONUS_ITEM, 3090

TABLE loot, 5
loot_atm:
.short 1, 112, 1, 99, 0
loot_chicken:
.short 1, 874, 1, 1, 0
loot_cow:
.short 1, 868, 1, 1, 0
loot_coffee:
.short 1, 1634, 1, 1, 0
loot_sheep:
.short 1, 3890, 1, 1, 0
loot_tea:
.short 1, 5114, 1, 1, 0
loot_well:
.short 1, 822, 1, 1, 0
loot_science:
.short 16, 918, 1, 1, 0
.short 8, 920, 1, 1, 0
.short 6, 924, 1, 1, 0
.short 4, 916, 1, 1, 0
.short 1, 914, 1, 1, 0
loot_chest:
.short 99, 1458, 1, 1, 1
.short 20, 362, 1, 1, 0
.short 8, 366, 1, 1, 0
.short 8, 1470, 1, 1, 0
.short 20, 2384, 1, 1, 0
.short 4, 2396, 1, 1, 0
.short 10, 2388, 1, 1, 0
.short 10, 2390, 1, 1, 0
.short 10, 3396, 1, 1, 0
.short 2, 3404, 10, 10, 0
.short 4, 3406, 1, 1, 0
.short 2, 3408, 10, 10, 0
.short 1, 388, 1, 1, 0
ENDTABLE

TABLE loot_machines, 2
.short 866, (loot_cow - loot) / 10
.short 872, (loot_chicken - loot) / 10
.short 928, (loot_science - loot) / 10
.short 1008, (loot_atm - loot) / 10
.short 1632, (loot_coffee - loot) / 10
.short 2798, (loot_well - loot) / 10
.short 3888, (loot_sheep - loot) / 10
.short 5116, (loot_tea - loot) / 10
ENDTABLE

TABLE loot_chests, 2
.short 392, (loot_chest - loot) / 10
.short 3402, (loot_chest - loot) / 10
.short 9350, (loot_chest - loot) / 10
ENDTABLE
