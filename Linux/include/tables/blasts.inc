decor_none:
.short 0, 0, 0
decor_beach:
.short 854, 9, 848, 12, 832, 14, 846, 14, 5038, 20, 8252, 25, 0
.short 596, 160, 822, 60, 0
.short 0
decor_desert:
.short 330, 9, 974, 40, 0
.short 0
.short 0
decor_mars:
.short 1138, 8, 0
.short 0
.short 0
decor_sea:
.short 846, 5, 832, 7, 5038, 14, 8252, 18, 1530, 40, 1528, 50, 0
.short 8254, 100, 8256, 120, 822, 60, 0
.short 1522, 150, 1520, 500, 0
decor_jungle:
.short 4782, 5, 854, 10, 1102, 12, 4798, 14, 0
.short 0
.short 0
decor_mono:
.short 0
.short 7382, 200, 0
.short 0
decor_peaks:
.short 7630, 20, 7626, 35, 2226, 25, 0
.short 7628, 70, 822, 80, 0
.short 0
decor_surg:
.short 8564, 12, 0
.short 0
.short 0
decor_candy:
.short 14904, 8, 0
.short 14900, 25, 0
.short 0
decor_fruit:
.short 16204, 8, 13524, 14, 13520, 14, 13516, 14, 2732, 14, 13512, 14, 16202, 20, 0
.short 13522, 60, 13518, 60, 13514, 60, 13526, 60, 13510, 60, 0
.short 0

.balign 4
blasts:
BLAST 830, 1, 442, 10, 850, 14, 8, 0, decor_beach, chests_fill
BLAST 942, 3, 442, 944, 4, 14, 8, 0, decor_desert, desert_make
BLAST 1060, 6, 2, 10, 4, 14, 8, 0, decor_none, farm_make
BLAST 1136, 7, 1132, 1134, 440, 14, 8, 0, decor_mars, blast_done
BLAST 1402, 0, 0, 0, 0, 0, 8, 0, decor_none, blast_done
BLAST 1532, 14, 1536, 850, 1538, 14, 8, 0, decor_sea, blast_done
BLAST 3562, 0, 3564, 3564, 3564, 3556, 8, 0, decor_none, cave_make
BLAST 4774, 32, 1536, 1538, 11210, 434, 8, 0, decor_jungle, jungle_make
BLAST 7380, 43, 7374, 10, 7376, 7378, 7372, 0, decor_mono, blast_done
BLAST 7588, 44, 7620, 7624, 440, 7622, 8, 0, decor_none, peaks_make
BLAST 8556, 45, 8566, 8566, 8566, 14, 8, 0, decor_surg, ward_make
BLAST 8738, 46, 2, 10, 4, 14, 8, 0, decor_none, roots_make
BLAST 14896, 78, 14898, 14898, 14906, 14, 14908, 14902, decor_candy, blast_done
BLAST 16172, 4, 16194, 16200, 16198, 16196, 16206, 0, decor_fruit, blast_done
BLAST 6420, 15, 0, 0, 0, 0, 0, 0, decor_none, ship_make
BLAST 6422, 15, 0, 0, 0, 0, 0, 0, decor_none, ship_make
BLAST 6424, 15, 0, 0, 0, 0, 0, 0, decor_none, ship_make
BLAST 6666, 15, 0, 0, 0, 0, 0, 0, decor_none, ship_make
BLAST PROTOSTAR, 61, 0, 0, 0, 0, 0, 0, decor_none, protostar_make
.set blasts_rows, (. - blasts) / BLAST_ROW
