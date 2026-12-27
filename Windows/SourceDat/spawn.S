#include "core.inc"

FN one_of
mov ecx, [rdi + PLAYER_index]
xor edi, edi
bts rdi, rcx
RET
END

FN spawn_enter, rbx, rbp
call emotes_send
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
mov rdi, rbp
call emblem_show
mov rdi, rbp
call traits_show
call panel_hello
mov rbx, r15
EACH qword ptr [r14 + LIVE_present]
mov rdi, rbx
call seen_by
jc 2f
mov rdi, rbp
call spawn_show
2: ENDEACH
mov ecx, [r15 + PLAYER_index]
bts [r14 + LIVE_present], rcx
call witnesses
xor rax, rbp
mov rdi, rax
call spawn_show
mov rdi, rbp
call board_show
call name_look
push rax
mov rdi, [r14 + LIVE_present]
xor rdi, rbp
call open_count
mov ecx, eax
pop rax
LINE world_player_entered, str rax, num rcx
SAY peers, console, str rax, big 0
mov ecx, [r15 + PLAYER_netid]
SAY peers, bubble, big rcx, at line_text, big 1
mov rdi, [r14 + LIVE_present]
call open_count
popcnt rcx, [rip + online]
push rax
push rcx
call place_tags
mov rdx, rax
pop rcx
pop rax
TELL world_entered, str rdx, num rax, num rcx
call owner_tell
call country_send
call client_of
mov rax, [rax + CLIENT_flags_world]
cmp byte ptr [rax], 0
je 1f
SAY me, features, str rax
1: mov rbp, r15
EACH qword ptr [r14 + LIVE_present]
cmp r15, rbp
je 2f
mov rdi, rbp
call seen_by
jc 2f
mov ecx, [r15 + PLAYER_netid]
SAY_TO rbp, name_bubble, big rcx, str [r15+PLAYER_name], big 1
2: ENDEACH
RET
END

FN spawn_show, rbx
mov rbx, rdi
call spawn_text
SAY_SET rbx, spawn, big -1, str rax
mov rdi, rbx
call look_show
mov rdi, rbx
call emblem_show
mov rdi, rbx
call traits_show
mov rdi, rbx
call board_show
cmp r14, [r15 + PLAYER_fish_place]
jne 1f
mov esi, [r15 + PLAYER_fish_tile]
mov eax, 0x1F
call out_begin
call head_mine
mov rsi, rbx
GO post
1: RET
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
cmp byte ptr [rdx + ACCOUNT_role], ROLE_regular_mod
setae cl
cmp byte ptr [rdx + ACCOUNT_role], ROLE_developer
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
