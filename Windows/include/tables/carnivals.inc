games:
GAME K_SHOOT, 60, 184, 0, 0, 0, 1890, 1894, 1892, plan_shoot, booth_shooting
GAME K_SHOOT, 60, 184, 0, 0, 0, 1886, 1896, 1934, plan_shoot, booth_shooting
GAME K_TOUCH, 60, 177, '=', 0, 4, 1884, 1880, 1936, plan_climb, booth_growganoth
GAME K_TOUCH, 60, 177, '=', 0, 4, 1878, 1930, 1940, plan_climb, booth_growganoth
GAME K_TOUCH, 60, 177, 'm', 0, 0, 1882, 1872, 1942, plan_maze, booth_mirror
GAME K_CARDS, 60, 183, 0, 0, 0, 1888, 1928, 1944, plan_cards, booth_concentration
GAME K_CARDS, 60, 183, 0, 0, 0, 1914, 1906, 1938, plan_cards, booth_concentration
GAME K_LIVE, 40, 183, '.', 2568, 24, 2568, 2570, 2572, plan_bounce, booth_brutal
GAME K_TOUCH, 30, 176, 0, 0, 0, 2238, 2220, 2216, plan_race, booth_death
GAME K_LIVE, 40, 113, 'p', 7182, 3, 7178, 7176, 7136, plan_creep, booth_spiky
.equ games_count, (. - games) / GAME_SIZE
ring_tasks:
RING F_FRUIT, 1000, 4000, task_fruit
RING F_PLANT, 1000, 4000, task_plant
RING F_BREAK, 500, 2000, task_break
RING F_SMASH, 1000, 4000, task_smash
RING F_DUEL, 5, 20, task_duel
RING F_XP, 2000, 8000, task_xp
RING F_SURGERY, 3, 10, task_surgery
RING F_FAIR, 3, 10, task_fair
RING F_PROVIDER, 30, 100, task_provider
RING F_TOKEN, 1, 3, task_token
RING F_VILLAIN, 3, 10, task_villain
RING F_CRYSTAL, 5, 20, task_crystal
RING F_GEIGER, 1, 3, task_geiger
RING F_FISH, 50, 200, task_fish
RING F_TRAINER, 1, 3, task_trainer
RING F_BOSS, 1, 2, task_boss
RING GIVE_GEMS, 1000, 10000, task_give
RING GIVE_LOCKS, 1, 10, task_give
RING GIVE_ITEM, 50, 200, task_give
.equ ring_tasks_count, (. - ring_tasks) / RING_SIZE
TABLE rings, 1
.short 1932, 1904, 1986, 1874, 1876, 1996, 2970, 3174, 6028, 6846, 8962, 11094
ENDTABLE
TABLE ring_goods, 1
.short 2, 10, 4, 14, 442, 16, 20, 100, 12, 102, 6 + 162, 104
ENDTABLE
TABLE fair_mystery, 1
.short 2980, 3010, 3158, 3802, 8842, 10064, 12290
ENDTABLE
glyphs:
.short '=', 1222
.short 'e', 1226
.short 'B', 1908
.short 'c', 1916
.short 'm', 1926
.short 'L', 4
.short 's', 162
.short 'p', 7180
.short 'k', 2568
.short 0, 0
plan_shoot:
.ascii "................"
.ascii "................"
.ascii "................"
.ascii "................"
.ascii "................"
.ascii "................"
.ascii "................"
.ascii "................"
.ascii "................"
.ascii "................"
.ascii "................"
.ascii "................"
plan_climb:
.ascii "................"
.ascii "..B............."
.ascii "..===..........."
.ascii "......e........."
.ascii "......===......."
.ascii ".........e......"
.ascii "..........===..."
.ascii ".........e......"
.ascii "......===......."
.ascii ".....e.........."
.ascii "..===..........."
.ascii "................"
plan_maze:
.ascii "....m..m..m..m.."
.ascii "....m..m..m..m.."
.ascii "....m..m..m..m.."
.ascii "....m..m..m..m.."
.ascii "....m..m..m..m.."
.ascii "....m..m..m..m.."
.ascii "....m..m..m..m.."
.ascii "....m..m..m..m.."
.ascii "....m..m..m..m.."
.ascii "....m..m..m..m.."
.ascii "....m..m..m..m.."
.ascii "....m..m..m..m.B"
plan_cards:
.ascii "................"
.ascii "................"
.ascii "................"
.ascii "................"
.ascii "................"
.ascii "................"
.ascii "................"
.ascii "................"
.ascii "....c.c.c.c....."
.ascii "................"
.ascii "....c.c.c.c....."
.ascii "................"
plan_bounce:
.ascii "................"
.ascii "................"
.ascii "................"
.ascii "................"
.ascii "................"
.ascii "................"
.ascii "................"
.ascii "................"
.ascii "................"
.ascii "................"
.ascii "................"
.ascii "................"
plan_race:
.ascii "................"
.ascii "................"
.ascii "................"
.ascii "................"
.ascii "................"
.ascii "................"
.ascii "B..............."
.ascii "==s==L==s==L==.."
.ascii "................"
.ascii "..............=="
.ascii "................"
.ascii "..s..L..ss..s..."
plan_creep:
.ascii "................"
.ascii "................"
.ascii "................"
.ascii "................"
.ascii "................"
.ascii "................"
.ascii "................"
.ascii "................"
.ascii "pppppppppppppppp"
.ascii "................"
.ascii "................"
.ascii "kkkkkkkkkkkkkkkk"
booth_shooting: .asciz "Shooting Gallery"
booth_growganoth: .asciz "Growganoth Gulch"
booth_mirror: .asciz "Mirror Maze"
booth_concentration: .asciz "Concentration"
booth_brutal: .asciz "Brutal Bounce"
booth_death: .asciz "Death Race 5000"
booth_spiky: .asciz "Spiky Survivor"
task_fruit: .asciz "Pick fruit worth this much rarity"
task_plant: .asciz "Plant trees worth this much rarity"
task_break: .asciz "Smash this many blocks"
task_smash: .asciz "Smash blocks worth this much rarity"
task_duel: .asciz "Win this many fights"
task_xp: .asciz "Earn this much XP"
task_surgery: .asciz "Save this many patients"
task_fair: .asciz "Win this many carnival games"
task_provider: .asciz "Collect from this many providers"
task_token: .asciz "Earn this many Growtokens"
task_villain: .asciz "Beat this many villains"
task_crystal: .asciz "Shatter this many humming crystals"
task_geiger: .asciz "Find this many radioactive things"
task_fish: .asciz "Catch this many pounds of fish"
task_trainer: .asciz "Finish training this many fish"
task_boss: .asciz "Banish this many boss ghosts"
task_give: .asciz ""
