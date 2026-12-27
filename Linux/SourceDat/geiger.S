#include "core.inc"
#include "feats.inc"

.equ GEIGER, 2204
.equ GEIGER_DEAD, 2286
.equ GEIGER_FULL, 1800
.equ GEIGER_STILL, 5
.equ RADIATION, 2206
.equ COCOA, 3240
.equ CHARGER_TIME, 3600

CONST
pings: .short 16, 1, 56, 2, 225, 3, 900, 4
ping_colors: .ascii "`4\0\0`9\0\0`2\0\0`3\0\0"

FN geiger_spot
mov rax, [r15 + PLAYER_account]
mov edi, [rax + ACCOUNT_id]
mov eax, [rip + now_s]
xor edx, edx
mov ecx, 3600
div ecx
shl rax, 32
or rax, rdi
xor rax, [r14 + PLACE_name]
xor rax, [r14 + PLACE_name + 8]
movabs rdx, 0xE7037ED1A0B428DB
mul rdx
xor rax, rdx
mov eax, eax
mov ecx, [r14 + PLACE_count]
imul rax, rcx
shr rax, 32
RET
END

FN geiger_tick, rbx, rbp
EACH qword ptr [rip + online]
call hand_item
cmp eax, GEIGER_DEAD
jne 1f
call geiger_charge
jmp 9f
1: cmp eax, GEIGER
je 6f
cmp eax, 2558
jne 9f
cmp dword ptr [rip + holiday], 32
jne 9f
6: test r14, r14
jz 9f
mov edi, GEIGER
call buff_has
jnc 9f
call stand_tile
mov ebx, eax
mov ebp, ecx
mov r8d, edx
call geiger_spot
xor edx, edx
div dword ptr [r14 + PLACE_wide]
sub edx, ebp
imul edx, edx
sub eax, r8d
imul eax, eax
lea ebp, [rax + rdx]
cmp ebp, 2
ja 3f
cmp [r15 + PLAYER_geiger_tile], ebx
mov [r15 + PLAYER_geiger_tile], ebx
je 2f
and dword ptr [r15 + PLAYER_geiger_for], 0
2: inc dword ptr [r15 + PLAYER_geiger_for]
cmp dword ptr [r15 + PLAYER_geiger_for], GEIGER_STILL
jb 3f
and dword ptr [r15 + PLAYER_geiger_for], 0
call hand_item
cmp eax, 2558
jne 7f
call basket_found
jmp 9f
7: call geiger_found
jmp 9f
3: AT rbx, pings
mov ecx, 4
4: movzx eax, word ptr [rbx]
cmp ebp, eax
jbe 5f
add rbx, 4
dec ecx
jnz 4b
jmp 9f
5: mov eax, [rip + now_s]
xor edx, edx
movzx edi, word ptr [rbx + 2]
div edi
test edx, edx
jnz 9f
AT rdx, ping_colors
lea rdx, [rdx + rcx * 4 - 4]
BUBBLE geiger_ping, str rdx
9: ENDEACH
RET
END

FN geiger_found
FEAT F_GEIGER
mov edi, GEIGER
or esi, -1
call row_put
mov edi, GEIGER_DEAD
mov esi, 1
call row_put
mov edi, RADIATION
call pull
call row_put
call rows_trade
jc 1f
mov edi, GEIGER
call buff_give
mov edi, GEIGER_DEAD
GO clothes_use
1: RET
END

FN geiger_charge, rbx
mov rbx, [r15 + PLAYER_account]
mov eax, [rbx + STAT_charge]
inc eax
mov [rbx + STAT_charge], eax
mov edi, 5934
call guild_brew
sbb ecx, ecx
and ecx, GEIGER_FULL / 4
add ecx, GEIGER_FULL * 3 / 4
cmp eax, ecx
jae 1f
xor edx, edx
mov ecx, 60
div ecx
test edx, edx
jnz 2f
TOUCH rbx
2: RET
1: call geiger_ready
jc 2b
and dword ptr [rbx + STAT_charge], 0
TOUCH rbx
mov edi, GEIGER
GO clothes_use
END

FN geiger_ready
mov edi, GEIGER_DEAD
or esi, -1
call row_put
mov edi, GEIGER
mov esi, 1
call row_put
GO rows_trade
END

FN use_cocoa
mov esi, GEIGER_DEAD
call bag_count
jnc 1f
GO use_food
1: mov edi, COCOA
or esi, -1
call row_put
call geiger_ready
stc
RET
END

FN feed_charger
AT rsi, charger_only
cmp r12d, GEIGER_DEAD
jne 7f
call tile_mine
cmc
jnc 9f
AT rsi, charger_used
cmp word ptr [r14 + rbx * 2 + PLACE_values], 0
jne 8f
mov edi, r12d
or esi, -1
call bag_change
jc 6f
mov word ptr [r14 + rbx * 2 + PLACE_values], 1
mov eax, [rip + now_s]
mov [r14 + rbx * 4 + PLACE_stamps], eax
TOUCH r14
mov edi, ebx
call tile_send
BUBBLE charger_on
FX plugged
6: clc
9: RET
7: GO feed_refuse
8: GO feed_no
END

FN charger_hit
cmp word ptr [r14 + rbx * 2 + PLACE_values], 0
je 9f
mov eax, [rip + now_s]
sub eax, [r14 + rbx * 4 + PLACE_stamps]
cmp eax, CHARGER_TIME
jae 1f
AT rsi, charger_wait
test edx, edx
jnz 8f
call charger_empty
mov edi, GEIGER_DEAD
mov esi, 1
mov edx, ebx
GO drop_tile
1: mov edi, GEIGER
mov esi, 1
call bag_change
AT rsi, charger_full
jc 8f
call charger_empty
mov edi, GEIGER
mov esi, 1
mov edx, ebx
call fly_mine
BUBBLE charger_got
FX charged
9: RET
8: GO feed_no
END

FN charger_empty
and word ptr [r14 + rbx * 2 + PLACE_values], 0
TOUCH r14
mov edi, ebx
GO tile_send
END
