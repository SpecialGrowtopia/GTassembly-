foes:
FOE foe_breath, 200, 5, 16, 30, STILL, 0, 0, 192, 192, 500
FOE foe_viper, 200, 12, 8, 25, WALK, 25, 70, 150, 100, 500
FOE foe_mimic, 200, 50, 16, 40, WALK, 0, 500, 128, 64, 250
FOE foe_axebeak, 400, 20, 30, 35, WALK, 100, 100, 128, 0, 0
FOE foe_shark, 400, 20, 12, 40, WALK, 100, 250, 192, 0, 0
FOE foe_wind, 400, 20, 16, 30, FLY, 50, 100, 250, 200, 500
FOE foe_blade, 500, 12, 16, 45, FLY, 0, 200, 250, 40, 250
FOE foe_gazer, 500, 25, 16, 40, FLY, 50, 100, 250, 200, 500
FOE foe_slime, 800, 20, 16, 30, WALK, 10, 80, 128, 32, 250
FOE foe_sword, 1000, 20, 16, 60, WALK, 50, 100, 128, 48, 250
.equ FIRST_BOSS, 10
.equ B_CHUNK, 10
FOE boss_chunk, 20000, 0, 50, 70, WALK, 70, 70, 510, 300, 2000
FOE boss_gazer, 20000, 0, 50, 60, FLY, 80, 80, 510, 300, 650
.equ B_DIAMOND, 12
FOE boss_diamond, 20000, 0, 50, 80, FLY, 80, 80, 510, 300, 650
FOE boss_axebeak, 20000, 0, 50, 60, WALK, 125, 125, 510, 300, 1000
.equ B_BALL, 14
FOE boss_ball, 20000, 0, 50, 50, FLY, 50, 100, 300, 0, 0

.balign 4
leagues:
LINK league_bronze
LINK league_silver
LINK league_gold
LINK league_ruby
LINK league_emerald
LINK league_sapphire
badges:
LINK badge_bronze
LINK badge_silver
LINK badge_gold
LINK badge_ruby
LINK badge_emerald
LINK badge_sapphire

arms:
ARM 50, 112, 0, 0, 0, 0
ARM 75, 112, 0, 0, 0, 0
ARM 110, 120, 0, 0, 0, 0
ARM 160, 128, 0, 0, 0, 0
ARM 40, 240, 1, 0, 0, 0
ARM 65, 240, 1, 0, 0, 0
ARM 100, 260, 1, 0, 0, 0
ARM 220, 120, 0, 0, 0, BLOOD
ARM 45, 240, 1, 0, 0, TOXIC
ARM 100, 112, 0, 30, 50, 0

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
boss_diamond: .asciz "Diamond Destructo"
boss_axebeak: .asciz "Dual Axebeak"
boss_ball: .asciz "Magic Crystal Ball"
league_bronze: .asciz "Bronze"
league_silver: .asciz "Silver"
league_gold: .asciz "Gold"
league_ruby: .asciz "Ruby"
league_emerald: .asciz "Emerald"
league_sapphire: .asciz "Sapphire"
