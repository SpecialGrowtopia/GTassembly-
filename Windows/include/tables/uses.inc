USE 822, use_water
USE 1866, use_glue
USE 3062, use_lighter
USE 3400, use_love
USE 3404, use_food
USE 3406, use_food
USE 1488, use_potion
USE 834, use_fireworks
USE 408, use_tape
USE 1404, use_mover
USE 3822, hair_dye
USE 3824, hair_dye
USE 3826, hair_dye
USE 3478, use_paint
USE 3480, use_paint
USE 3482, use_paint
USE 3484, use_paint
USE 3486, use_paint
USE 3488, use_paint
USE 3490, use_paint
USE 3492, use_paint
USE 2480, use_megaphone
USE 11230, use_loud
USE 11002, use_warp
USE 384, use_valentine
USES use_buff, 10660
USES use_thaw, 5626, 5628, 5630, 5632, 5634, 5636
USES hair_dye, 3828, 3830
USES use_food, 406, 950, 958, 964, 966, 968, 1058, 1094, 1096, 1098, 1208, 1374, 1580, 3228
USES use_food, 3428, 3474, 3546, 3600, 3622, 3816, 3836, 4378, 4422, 4668, 4764, 4982, 4984, 11068
USES use_food, 10988
USE 1406, use_fireworks
USE 5766, use_fireworks
USE 1360, use_present
USE 5402, use_cracker
USE 5404, use_cracker
USE 5256, use_candy
USES use_buff, 126, 1964, 128, 274, 1368, 6314, 764, 782, 196, 540, 1602, 4672, 874, 962, 3742, 4766
USES use_buff, 8378, 8380, 8382, 8384, 8386, 338, 1772, 368, 3728, 712, 960, 1634, 4258, 5262, 12152, 12156
USES use_buff, 5984, 1662, 528, 750, 1056, 1474, 4324, 5452, 4348, 4604, 4594, 4768, 6908, 7058, 676, 2002
USES use_buff, 4592, 4596, 4598, 4600, 6912, 6914
USES use_words, 386, 616, 752, 1050, 388, 614, 4602, 3536, 4410, 4756, 10628, 4666, 13890
USES use_kill, 276, 618
USES use_food, 868, 3740, 4230, 4256, 8520
USES use_spray, 228, 10672, 1778, 1062
USES use_rain, 13574, 12600
USE 2966, use_spatula
USE 6916, use_flan
USE 3064, use_balloon
USE 3102, use_flame
USE 6140, use_snap
.macro EMOTICON name, code, item=0
.if \item
USE \item, use_growmoji
.endif
.endm
#include "tables/emoticons.inc"
.purgem EMOTICON
USE 4132, use_brush
USES use_stone, 6880, 6882, 6884, 6886, 6888, 6890
USE 10270, use_buff
USE 1988, use_buff
USE 10744, use_lamb
USE 1280, use_birth
USE 2580, use_address
USE 3560, use_lock_mover
USE 4366, use_screamer
USE 732, use_ban_wand
USE 278, use_curse_wand
USE 6336, use_growpedia
USE 9266, use_sub
USE 6856, use_sub
USE 6858, use_sub
USE 6860, use_sub
USE 8186, use_sub
USE 6862, use_sub
USE 8188, use_sub
USE 7786, use_mentor
USE 7190, use_guild_name
USE 3676, use_whistle
USE 3684, use_whistle
USE 5934, use_guild_potion
USE 5936, use_guild_potion
USE 5938, use_guild_potion
USE 5940, use_guild_potion
USE 5942, use_guild_potion
USES use_bait, 2914, 3012, 3014, 3016, 3018, 3020, 3098, 4246, 4248, 3218, 3432, 5526, 5528
USES use_hole, 5522, 5524
USE 10218, use_buff
USE 2306, use_party
USE 5664, use_card
USE 3240, use_cocoa
USES use_buff, 2734, 4752
USES use_crime, 2380, 2382
USES use_rogue, 2556, 2730, 3868, 4736
USE 8500, use_check
USES use_vial, 8538, 8540, 8542, 8544, 8546, 8548
USES use_ghost, 3722, 6080
USES use_jar, 3720, 6082
USE 6066, use_begone
USES use_buff, 6090, 6096, 7056
USES use_synth, 4434, 4436, 4438, 4440, 4442
USE 15650, use_lens
USES use_trek, 2992, 4364, 9018, 6010, 8774, 9216, 9220
USE 1220, use_sigil
USE 13994, use_elder
USE 722, use_pinata
USE 7342, use_bell
USE 6054, use_lasso
USE 3204, use_decor
USE 9186, use_seal
USE 10540, use_wand
USES use_buff, 7464, 7466
USE 9456, use_bilby
USES use_splash, 4844, 4846, 4848
USE 4842, use_repellent
USE 10490, use_buff
USES use_fireworks, 9264, 4370
USES use_buff, 6918, 6920, 6922, 6924
USES use_mutant, 8400, 8402, 8404, 8406, 8408, 8410, 8412, 8414
USES use_double, 7078, 9214, 9218
USE 11304, use_royal
USE 11538, use_wish
USE 10858, use_voucher
USE 14730, use_scroll
USES use_shape, 7480, 9140, 9142, 10456, 10620
