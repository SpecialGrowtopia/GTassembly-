#include "core.inc"
#include "feats.inc"
#include "tables/table.inc"

.equ DAY_EVERY, 90000
.equ DAY_RUN, 7200
.equ DAY_ROWS, 2048
.equ DAY_SIZE, 40
.equ DAY_points, 4
.equ DAY_guild, 8
.equ DAY_name, 12
.equ DAY_NAMED, 27
.equ DAILY_SIZE, 20
.equ DAILY_marks, 8
.equ DAILY_feat, 12
.equ DAILY_worth, 14
.equ DAILY_prize, 16
.equ DAILY_guild, 18
.equ TOKEN, 1486
.equ CRYSTAL_SEED, 263

.macro DAILY name, feat, worth, prize, guild, marks=0
LINK day_\name
LINK day_\name\()_how
.ifc \marks,0
.long 0
.else
LINK \marks
.endif
.short \feat, \worth, \prize, \guild
.endm

ROOM day_now, 8
ROOM day_people, 8 + DAY_ROWS*DAY_SIZE
ROOM day_guilds, 8 + DAY_ROWS*DAY_SIZE

CONST
.balign 4
#include "tables/daily.inc"

FN day_row
mov eax, [rip + day_now]
xor edx, edx
mov ecx, dailies_rows
div ecx
imul eax, edx, DAILY_SIZE
AT rcx, dailies
add rax, rcx
RET
END

FN day_find
mov ecx, [rdi]
lea rdx, [rdi + 8]
xor eax, eax
1: cmp eax, ecx
jae 2f
cmp [rdx], esi
je 3f
add rdx, DAY_SIZE
inc eax
jmp 1b
2: stc
3: RET
END

FN day_put, rbx, rbp, r12
mov rbx, rdi
mov ebp, edx
mov r12, rcx
call day_find
jnc 3f
cmp eax, DAY_ROWS
jae 9f
inc dword ptr [rbx]
mov [rdx], esi
and qword ptr [rdx + DAY_points], 0
mov ecx, DAY_NAMED
lea rdi, [rdx + DAY_name]
1: mov al, [r12]
test al, al
jz 2f
stosb
inc r12
dec ecx
jnz 1b
2: mov byte ptr [rdi], 0
3: add [rdx + DAY_points], ebp
mov eax, [r15 + PLAYER_guild]
mov [rdx + DAY_guild], eax
add rbx, 8
4: cmp rdx, rbx
je 9f
mov eax, [rdx + DAY_points]
cmp eax, [rdx + DAY_points - DAY_SIZE]
jbe 9f
movups xmm0, [rdx]
movups xmm1, [rdx + 16]
mov rax, [rdx + 32]
movups xmm2, [rdx - DAY_SIZE]
movups xmm3, [rdx + 16 - DAY_SIZE]
mov rcx, [rdx + 32 - DAY_SIZE]
movups [rdx], xmm2
movups [rdx + 16], xmm3
mov [rdx + 32], rcx
sub rdx, DAY_SIZE
movups [rdx], xmm0
movups [rdx + 16], xmm1
mov [rdx + 32], rax
jmp 4b
9: RET
END

FN day_feat, rbx, rbp, r12
AT rcx, day_now
cmp dword ptr [rcx + 4], 0
je 9f
call day_row
cmp [rax + DAILY_feat], bx
jne 9f
movsxd rcx, dword ptr [rax + DAILY_marks]
test ecx, ecx
jz 1f
add rcx, rax
movzx ecx, byte ptr [rcx + r12 + DAILY_marks]
imul ebp, ecx
1: movzx ecx, word ptr [rax + DAILY_worth]
imul ebp, ecx
test ebp, ebp
jz 9f
mov rbx, [r15 + PLAYER_account]
mov ecx, [rip + day_now]
cmp [rbx + STAT_day], ecx
je 2f
mov [rbx + STAT_day], ecx
and dword ptr [rbx + STAT_day_points], 0
2: add [rbx + STAT_day_points], ebp
TOUCH rbx
AT rdi, day_people
mov esi, [rbx + ACCOUNT_id]
call day_find
mov r12d, ebp
cmovc r12d, [rbx + STAT_day_points]
AT rdi, day_people
mov edx, r12d
mov rcx, [r15 + PLAYER_name]
call day_put
mov esi, [r15 + PLAYER_guild]
test esi, esi
jz 3f
AT rdi, day_guilds
mov edx, r12d
lea rcx, [r15 + PLAYER_guild_name]
call day_put
3: mov ecx, [rbx + STAT_day_points]
TELL day_scored, num rbp, num rcx
9: RET
END

FN day_shards
movzx eax, word ptr [r12]
AT rsi, shard_worth
xor ecx, ecx
1: mov edx, eax
and edx, 7
movzx edi, byte ptr [rsi]
imul edx, edi
add ecx, edx
inc rsi
shr eax, 3
jnz 1b
FEAT F_SHARDS, ecx
RET
END

FN day_dish
imul eax, r12d, 160
imul eax, r12d
xor edx, edx
mov ecx, 10000
div ecx
FEAT F_DISH, eax
RET
END

FN day_tick, rbx
mov eax, [rip + now_s]
xor edx, edx
mov ecx, DAY_EVERY
div ecx
AT rbx, day_now
mov [rbx], eax
cmp edx, DAY_RUN
jae 1f
cmp dword ptr [rbx + 4], 0
jne 3f
inc dword ptr [rbx + 4]
and dword ptr [rip + day_people], 0
and dword ptr [rip + day_guilds], 0
call day_row
lea rcx, [rax + 4]
FOLLOW rcx
mov rdx, rax
call day_row
mov rcx, rax
FOLLOW rcx
LINE day_begins, str rax, str rdx
jmp 2f
1: cmp dword ptr [rbx + 4], 0
je 3f
and dword ptr [rbx + 4], 0
AT rbx, day_people
cmp dword ptr [rbx], 0
je 3f
call day_row
mov rcx, rax
FOLLOW rcx
lea rdx, [rbx + 8 + DAY_name]
mov ecx, [rbx + 8 + DAY_points]
LINE day_over, str rax, str rdx, num rcx
2: SAY all, console, str rax, big 0
3: EACH qword ptr [rip + online]
call day_claim
ENDEACH
RET
END

FN day_claim, rbx, rbp, r12, r13
test r14, r14
jz 9f
mov rbx, [r15 + PLAYER_account]
cmp dword ptr [rbx + STAT_day_points], 0
je 9f
mov r13d, 100
xor ebp, ebp
mov eax, [rbx + STAT_day]
AT rcx, day_now
cmp eax, [rcx]
jne 1f
cmp dword ptr [rcx + 4], 0
jne 9f
AT rdi, day_people
mov esi, [rbx + ACCOUNT_id]
call day_find
jc 1f
lea ebp, [rax + 1]
mov r12d, [rdx + DAY_guild]
mov r13d, 1
cmp ebp, 5
jbe 1f
imul eax, ebp, 100
xor edx, edx
div dword ptr [rip + day_people]
cmp eax, 1
adc eax, 0
mov r13d, eax
1: AT rcx, day_tiers - 6
2: add rcx, 6
cmp r13w, [rcx]
ja 2b
push rcx
push rcx
movzx esi, word ptr [rcx + 2]
mov edi, TOKEN
call row_put
pop rcx
pop rcx
movzx ecx, word ptr [rcx + 4]
imul esi, ecx, 1000
test esi, esi
jz 3f
mov edi, GEM_ITEM
call row_put
3: cmp r13d, 1
jne 6f
mov edi, CRYSTAL_SEED
mov esi, 1
call row_put
mov ecx, ebp
AT rdx, day_solo
call day_prizes
test r12d, r12d
jz 6f
AT rdi, day_guilds
mov esi, r12d
call day_find
jc 6f
lea ecx, [rax + 1]
AT rdx, day_team
call day_prizes
6: AT rsi, prize_rows
mov edx, [rip + rows_used]
call bag_plan
jnc 7f
and dword ptr [rip + rows_used], 0
mov eax, [rip + now_s]
xor edx, edx
mov ecx, 60
div ecx
test edx, edx
jnz 9f
TELL day_full
RET
7: and dword ptr [rbx + STAT_day_points], 0
TOUCH rbx
test ebp, ebp
jz 8f
TELL day_ranked, num rbp, num [rip + day_people]
8: call rows_trade
9: RET
END

FN day_prizes, rbx, rbp
mov ebx, ecx
mov rbp, rdx
cmp ebx, 3
ja 1f
call day_row
movzx ecx, word ptr [rbp]
movzx edi, word ptr [rax + rcx]
mov esi, 1
call row_put
1: cmp ebx, 5
ja 2f
movzx edi, word ptr [rbp + 2]
mov esi, 1
call row_put
2: cmp ebx, 1
jne 3f
movzx edi, word ptr [rbp + 4]
mov esi, 1
call row_put
3: RET
END

FN day_page
AT rdi, day_people
GO day_show
END

FN day_team_page
AT rdi, day_guilds
GO day_show
END

FN day_show, rbx, rbp, r12
mov r12, rdi
call day_row
mov rbx, rax
mov eax, [rip + day_now]
mov ecx, DAY_EVERY
mul ecx
mov ecx, eax
cmp dword ptr [rip + day_now + 4], 0
je 1f
add ecx, DAY_RUN
call span
mov rdx, rax
FOLLOW rbx
mov rcx, rax
lea rbx, [rbx + 4]
FOLLOW rbx
SHOW dlg_day_on, str rcx, str rdx, str rax
jmp 2f
1: add ecx, DAY_EVERY
call span
mov rdx, rax
lea rcx, [rbx + DAILY_SIZE]
AT rax, dailies_end
cmp rcx, rax
jb 3f
AT rcx, dailies
3: FOLLOW rcx
mov rcx, rax
FOLLOW rbx
SHOW dlg_day_off, str rcx, str rdx, str rax
2: mov ebp, [r12]
cmp ebp, 5
jbe 4f
mov ebp, 5
4: test ebp, ebp
jnz 5f
SHOW dlg_day_none
jmp 7f
5: xor ebx, ebx
6: imul eax, ebx, DAY_SIZE
lea rdx, [r12 + rax + 8 + DAY_name]
mov ecx, [r12 + rax + 8 + DAY_points]
inc ebx
SHOW dlg_day_rank, num rbx, str rdx, num rcx
cmp ebx, ebp
jb 6b
7: SHOW dlg_day_end
RET
END
