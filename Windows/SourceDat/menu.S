#include "core.inc"

.equ HALLOWEEN, 8
.equ OWNED_MOST, 200
.equ COLOR_POPULAR, 851378175
.equ COLOR_OWNED, 2027684095
.equ COLOR_RECENT, 4290007295

CONST
halloween_button: .asciz "HalloweenButton"

FN on_enter_game, rbx
call buzz_arrive
mov rbx, [r15 + PLAYER_name]
call friends_arrive
TELL login_welcome, at server_name, str rbx, num rax
xor eax, eax
xchg eax, [r15 + PLAYER_replaced]
test eax, eax
jz 1f
TELL login_replaced
1: mov eax, [rip + holiday]
test eax, eax
jz 2f
push rax
mov rsi, [rip + season_words]
TELL
pop rax
cmp eax, HALLOWEEN
jne 2f
TELL holiday_halloween_button
SAY me, event_button, at halloween_button, big 1
2: call bag_send
call guild_load
call favorites_send
call gems_send
SAY me, vouchers, big 0
SAY me, has_name, big 1, str rbx, at nothing
sub rsp, 16
mov rdi, rsp
call local_time
movzx ecx, word ptr [rsp + 2]
movzx eax, word ptr [rsp + 6]
add rsp, 16
SAY me, today, big rcx, big rax, big 0, big 0
SAY me, pricing
call menu_send
call crash_find
mov rbx, rax
test rax, rax
jnz 4f
call news_greet
4: mov eax, 0x16
call out_begin
call post_me
call client_of
mov rax, [rax + CLIENT_flags_menu]
cmp byte ptr [rax], 0
je 3f
SAY me, features, str rax
3: test rbx, rbx
jz 5f
mov rdi, rbx
GO logs_go
5: RET
END

FN menu_send, rbx, rbp, r13
call page_begin
SHOW menu_head, at menu_popular, at menu_world_of_the_day
sub rsp, BUSY_MOST * 8
mov rdi, rsp
call worlds_busy
mov ebp, eax
xor ebx, ebx
1: cmp ebx, ebp
jae 2f
mov rsi, [rsp + rbx * 8]
add rsi, PLACE_name
mov edi, COLOR_POPULAR
call menu_row
inc ebx
jmp 1b
2: add rsp, BUSY_MOST * 8
mov rbx, [r15 + PLAYER_account]
cmp qword ptr [rbx + ACCOUNT_worlds + BUF_used], 0
je 3f
SHOW menu_title, at menu_owned
mov r13d, OWNED_MOST
AT rdi, menu_land
call land_each
3: add rbx, ACCOUNT_profile + PROFILE_recent
cmp byte ptr [rbx], 0
je 5f
SHOW menu_title, at menu_recent
mov ebp, RECENT_WORLDS
4: cmp byte ptr [rbx], 0
je 5f
mov rsi, rbx
AT rdi, land_text
mov ecx, WORLD_NAME
rep movsb
mov [rdi], cl
AT rsi, land_text
mov edi, COLOR_RECENT
call menu_row
add rbx, WORLD_NAME
dec ebp
jnz 4b
5: SAY me, menu, at page, big 1
popcnt rax, [rip + online]
TELL login_players_online, num rax
RET
END

FN menu_land
mov edi, COLOR_OWNED
call menu_row
sub r13d, 1
cmp r13d, 1
RET
END

FN menu_row, rbx, rbp
mov rbx, rsi
mov ebp, edi
call place_key
call shelf_find
mov ecx, 0
jc 1f
mov rdi, [rax + KEEP_present]
call open_count
mov ecx, eax
1: SHOW menu_world, str rbx, num rcx, big rbp
RET
END
