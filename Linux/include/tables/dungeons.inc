foes:
FOE foe_breath, 200, 5, 7, 0, 30, STILL
FOE foe_viper, 200, 12, 19, 60, 25, CHASE
FOE foe_mimic, 200, 50, 9, 90, 40, CHASE
FOE foe_axebeak, 400, 20, 14, 110, 35, CHASE
FOE foe_shark, 400, 20, 6, 80, 40, CHASE
FOE foe_wind, 400, 20, 4, 50, 30, SHOOT
FOE foe_blade, 500, 12, 18, 100, 45, CHASE
FOE foe_gazer, 500, 25, 12, 50, 40, SHOOT
FOE foe_slime, 800, 20, 1, 45, 30, CHASE
FOE foe_sword, 1000, 20, 15, 70, 60, CHASE
.equ FIRST_BOSS, 10
.equ B_CHUNK, 10
FOE boss_chunk, 20000, 0, 11, 45, 70, CHASE
.equ B_GAZER, 11
FOE boss_gazer, 20000, 0, 12, 60, 60, SHOOT
.equ B_GOLEM, 12
FOE boss_golem, 20000, 0, 7, 40, 80, CHASE
.equ B_DIAMOND, 13
FOE boss_diamond, 20000, 0, 16, 50, 80, CHASE
.equ B_AXEBEAK, 14
FOE boss_axebeak, 20000, 0, 14, 120, 60, CHASE
.equ B_BALL, 15
FOE boss_ball, 20000, 0, 4, 0, 50, SHOOT

.balign 4
leagues:
LINK league_bronze
LINK league_silver
LINK league_gold
LINK league_ruby
LINK league_emerald
LINK league_sapphire

arms:
ARM 50, 80, 0, 0, 0, 0
ARM 75, 80, 0, 0, 0, 0
ARM 110, 90, 0, 0, 0, 0
ARM 160, 100, 0, 0, 0, 0
ARM 40, 240, 1, 0, 0, 0
ARM 65, 240, 1, 0, 0, 0
ARM 100, 260, 1, 0, 0, 0
ARM 220, 90, 0, 0, 0, BLOOD
ARM 45, 240, 1, 0, 0, TOXIC
ARM 100, 80, 0, 30, 50, 0

TABLE powers, 5
POWER 15058, 15, hp, 50, 99
POWER 15034, 30, max, 50, 15
POWER 15040, 60, bonus, 5, 15
POWER 15046, 60, wound, 10, 10
POWER 15052, 60, crit, 2, 10
POWER 15060, 30, hp, 200, 99
POWER 15036, 100, max, 200, 10
POWER 15042, 120, bonus, 15, 10
POWER 15048, 100, wound, 20, 5
POWER 15054, 100, crit, 5, 5
POWER 15062, 60, hp, 500, 99
POWER 15038, 200, max, 500, 5
POWER 15044, 200, bonus, 40, 5
POWER 15050, 200, wound, 100, 1
POWER 15056, 200, crit, 10, 1
POWER 15028, 500, boom, 1, 1
POWER 15068, 500, aura, 1, 1
POWER 15030, 500, ward, 1, 1
POWER 15026, 500, lives, 1, 3
POWER 15750, 100, bonus, 100, 1
POWER 15756, 60, reap, 1, 10
POWER 15032, 200, vamp, 1, 5
POWER 15748, 100, arm, 1, 1
POWER 15758, 200, arm, 2, 1
POWER 15794, 500, arm, 3, 1
POWER 15064, 100, arm, 4, 1
POWER 15746, 200, arm, 5, 1
POWER 15760, 500, arm, 6, 1
POWER 15752, 200, arm, 7, 1
POWER 15754, 200, arm, 8, 1
POWER 15762, 500, arm, 9, 1
ENDTABLE

foe_breath: .asciz "Dragon's Breath"
foe_viper: .asciz "Viper"
foe_mimic: .asciz "Mimic Chest"
foe_axebeak: .asciz "Axebeak"
foe_shark: .asciz "Terra-Shark"
foe_wind: .asciz "Wind Guardian"
foe_blade: .asciz "Blade of Revolt"
foe_gazer: .asciz "Shriekgazer"
foe_slime: .asciz "Jelatinous Slime"
foe_sword: .asciz "Swordsman"
boss_chunk: .asciz "Jelatinous Chunk"
boss_gazer: .asciz "Dreadgazer"
boss_golem: .asciz "Ice Golem"
boss_diamond: .asciz "Diamond Destructo"
boss_axebeak: .asciz "Dual Axebeak"
boss_ball: .asciz "Magic Crystal Ball"
league_bronze: .asciz "Bronze"
league_silver: .asciz "Silver"
league_gold: .asciz "Gold"
league_ruby: .asciz "Ruby"
league_emerald: .asciz "Emerald"
league_sapphire: .asciz "Sapphire"
