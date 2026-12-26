TABLE quests, 2
.short 2, 200
.short 10, 200
.short 14, 200
.short 4, 100
.short 100, 50
.short 104, 50
.short 188, 30
.short 340, 30
.short 880, 30
.short 422, 40
.short 178, 50
ENDTABLE

.balign 4
tasks:
TASK profile+PROFILE_score+SCORE_BLOCKS*8, 50, 112, 100, task_break
TASK profile+PROFILE_score+SCORE_BLOCKS*8, 1000, 112, 1000, task_break_more
TASK profile+PROFILE_score+SCORE_XP*8, 2000, 1486, 1, task_learn
TASK profile+PROFILE_score+SCORE_GEMS*8, 1000, 242, 1, task_gems
TASK profile+PROFILE_chests, 1, 112, 500, task_chest
.equ tasks_count, (. - tasks) / 16
