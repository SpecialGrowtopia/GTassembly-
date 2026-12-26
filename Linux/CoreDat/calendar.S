#include "core.inc"

.equ HOLIDAY_DAYS, 8

STRUCT DAY
F number, 1
F month, 1
F day, 1
F spare, 1
F greeting
F banner
F theme, 20
ENDS

.macro HOLIDAY number, month, day, greeting, banner, theme:vararg
1: .byte \number, \month, \day, 0
LINK \greeting
LINK \banner
.asciz \theme
.org 1b + DAY_SIZE
.endm

CONST
.balign 4
holidays:
#include "tables/holidays.inc"
banner_plain: .asciz "interface/large/news_banner.rttex"
banner_valentine: .asciz "interface/large/gui_valentine_banner.rttex"
banner_split: .asciz "interface/large/news_banner_split.rttex"

ROOM holiday, 4, 4
ROOM holiday_theme, 8, 8
ROOM season_words, 8, 8
ROOM season_image, 8, 8

FN holiday_check, rbx
sub rsp, 16
mov rdi, rsp
call local_time
mov edx, [rip + settings + SET_holiday]
AT rbx, holidays - DAY_SIZE
1: add rbx, DAY_SIZE
movzx eax, byte ptr [rbx + DAY_number]
test eax, eax
jz 3f
test edx, edx
jz 2f
cmp eax, edx
jne 1b
jmp 3f
2: mov cl, [rbx + DAY_month]
cmp cl, [rsp + 2]
jne 1b
mov cl, [rsp + 6]
sub cl, [rbx + DAY_day]
cmp cl, HOLIDAY_DAYS
jae 1b
3: mov [rip + holiday], eax
lea rax, [rbx + DAY_theme]
mov [rip + holiday_theme], rax
add rbx, DAY_greeting
FOLLOW rbx
mov [rip + season_words], rax
add rbx, DAY_banner - DAY_greeting
FOLLOW rbx
mov [rip + season_image], rax
add rsp, 16
clc
RET
END
