treks:
TREK 2992, 7, 600, 22, 0, trek_wolf, wolf_make, hello_wolf
TREK 4364, 1, 180, 22, 0, trek_halls, halls_make, hello_halls
TREK 9018, 5, 1200, 8, 0, trek_tomb, tomb_make, hello_tomb
.equ TREK_EGG, 3
TREK 6010, 3, 180, 21, EASTER, trek_egg, rescue_make, hello_egg
.equ TREK_BEACH, 4
TREK 12266, 1, 120, 19, 0, trek_beach, beach_make, hello_beach
TREK 13596, 1, 120, 19, 0, trek_shore, beach_make, hello_beach
.equ TREK_CLASH, 6
TREK 8774, 1, 1500, 4, 0, trek_summer, clash_make, hello_clash
TREK 9216, 1, 1500, 11, 0, trek_winter, clash_make, hello_clash
TREK 9220, 1, 1500, 21, 0, trek_spring, clash_make, hello_clash
trek_wolf: .asciz "WOLFWORLD_"
trek_halls: .asciz "VALHOWLA_"
trek_tomb: .asciz "TOMBOFGROWGANOTH_"
trek_egg: .asciz "EGGRESCUE_"
trek_beach: .asciz "BEACHPARTYGAME_"
trek_shore: .asciz "BEACHPRACTICE_"
trek_summer: .asciz "SUMMERFINALE_"
trek_winter: .asciz "WINTERFINALE_"
trek_spring: .asciz "SPRINGFINALE_"
.balign 2
climb_wolf:
CLIMB 1324, 162, 4, 2994, 1, 22, 1
CLIMB 102, 162, 162, 2994, 1, 30, 2
CLIMB 3572, 2008, 4, 2994, 1, 36, 2
CLIMB 1324, 4342, 4342, 2994, 1, 40, 2
CLIMB 9028, 3748, 162, 2994, 1, 44, 2
CLIMB 1324, 2276, 4, 2994, 1, 50, 3
CLIMB 9028, 4342, 4, 2994, 1, 56, 3
climb_halls:
CLIMB 9028, 4342, 4, 4368, 4, 5, 1
climb_clash:
CLIMB 102, 162, 4, 8776, 9, 7, 3
floor_tomb: .short 1236, 9028, 3748, 3556
floor_rescue: .short 514, 102, 5978, 0
halls: .short 2992, 5, 112, 5000, 4380, 1, HALLS_PULL, 0
clash_odds: .short 5, 20, 10, 40, 20, 65, 30, 105, 45, 140, 65, 185, 80, 235, 105, 285, 140, 360
shore: .short 12258, 10, 854, 14, 848, 17, 854, 24, 848, 33, 854, 41, 854, 52, 848, 58, 854, 69, 848, 77, 854, 86, 0
