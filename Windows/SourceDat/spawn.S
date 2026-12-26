#include "core.inc"

.equ EMOTICONS, 201560520

.macro EMOTICON name, code
.ascii "(\name)|"
.byte 0xC0 | (\code) >> 6, 0x80 | ((\code) & 0x3F)
.ascii "|1&"
.endm

CONST
emoticon_text:
#include "tables/emoticons.inc"
.byte 0

FN one_of
mov ecx, [rdi + PLAYER_index]
xor edi, edi
bts rdi, rcx
RET
END

FN spawn_enter, rbx, rbp
SAY me, emoticons, big EMOTICONS, at emoticon_text
mov edi, [r15 + PLAYER_spawn]
call spot_of
mov [r15 + PLAYER_place_x], rax
xor eax, eax
mov [r15 + PLAYER_facing], eax
mov [r15 + PLAYER_icon], eax
mov [r15 + PLAYER_moved], rax
mov dword ptr [r15 + PLAYER_health], HEALTH_MOST
mov rax, [rip + now_ms]
add rax, FIX_FIRST - FIX_EVERY
mov [r15 + PLAYER_fixed], rax
call spawn_text
LINE spawn_mine, str rax
SAY me, spawn, big -1, str rax
mov eax, [r15 + PLAYER_netid]
SAY me, set_pos, big rax, big [r15+PLAYER_place_x]
mov rdi, r15
call one_of
mov rbp, rdi
call look_show
mov rbx, r15
EACH qword ptr [r14 + LIVE_present]
call spawn_text
SAY_TO rbx, spawn, big -1, str rax
mov rdi, rbp
call look_show
mov rdi, rbp
call board_show
ENDEACH
mov ecx, [r15 + PLAYER_index]
bts [r14 + LIVE_present], rcx
call spawn_text
SAY others, spawn, big -1, str rax
mov rdi, [r14 + LIVE_present]
xor rdi, rbp
mov rbx, rdi
call look_show
call name_look
popcnt rcx, rbx
LINE world_player_entered, str rax, num rcx
SAY others, console, str rax, big 0
mov ecx, [r15 + PLAYER_netid]
SAY others, bubble, big rcx, at line_text, big 1
mov rdi, [r14 + LIVE_present]
call board_show
popcnt rax, [r14 + LIVE_present]
popcnt rcx, [rip + online]
lea rdx, [r14 + PLACE_name]
TELL world_entered, str rdx, num rax, num rcx
lea rdx, [r14 + PLACE_name]
LINE world_welcome, str rdx
SAY me, overlay, str rax
call owner_tell
call country_send
call client_of
mov rax, [rax + CLIENT_flags_world]
cmp byte ptr [rax], 0
je 1f
SAY me, features, str rax
1: mov rbp, r15
EACH rbx
mov ecx, [r15 + PLAYER_netid]
SAY_TO rbp, name_bubble, big rcx, str [r15+PLAYER_name], big 1
ENDEACH
RET
END

FN owner_tell, rbx
movzx ebx, word ptr [r14 + PLACE_head + WORLDHEAD_lock_tile]
test ebx, ebx
jz 1f
mov edi, ebx
call lock_owner_name
push rax
mov edi, ebx
call lock_place_of
pop rcx
cmp eax, RANK_ACCESS
jb 2f
je 3f
TELL world_owned_by_you
1: RET
2: TELL world_owned_by, str rcx
RET
3: TELL world_owned_with_access, str rcx
RET
END

FN spawn_text
call name_look
mov rsi, rax
mov rdx, [r15 + PLAYER_account]
xor ecx, ecx
xor edi, edi
cmp byte ptr [rdx + ACCOUNT_role], ROLE_STAFF
setae cl
cmp byte ptr [rdx + ACCOUNT_role], ROLE_DEVELOPER
setae dil
cvttss2si r8d, [r15 + PLAYER_place_x]
cvttss2si r9d, [r15 + PLAYER_place_y]
mov eax, [r15 + PLAYER_netid]
lea r10, [r15 + PLAYER_country]
LINE spawn_form, num rax, num [rdx+ACCOUNT_id], num r8, num r9, str rsi, str r10, num rcx, num rdi
RET
END

FN board_show
mov rcx, [r15 + PLAYER_account]
test byte ptr [rcx + ACCOUNT_profile + PROFILE_billboard_flags], BILLBOARD_SHOWN
jz 1f
GO board_send
1: RET
END

FN board_send, rbx
mov rbx, rdi
mov rcx, [r15 + PLAYER_account]
movzx eax, byte ptr [rcx + ACCOUNT_profile + PROFILE_billboard_flags]
mov ecx, eax
and ecx, 1
shr eax, 1
and eax, 1
LINE billboard_form, num rcx, num rax
mov rcx, [r15 + PLAYER_account]
add rcx, ACCOUNT_profile
movzx edx, byte ptr [rcx + PROFILE_billboard_flags]
shr edx, 2
and edx, 1
xor edx, 1
movzx eax, word ptr [rcx + PROFILE_billboard_price]
movzx ecx, word ptr [rcx + PROFILE_billboard_item]
mov r8d, [r15 + PLAYER_netid]
SAY_SET rbx, billboard, big r8, big rcx, at line_text, big rax, big rdx
RET
END
