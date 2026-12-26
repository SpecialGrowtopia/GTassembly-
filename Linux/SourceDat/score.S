#include "core.inc"
#include "sql.inc"

ROOM score_now, SPANS*4

FN score_tick
sub rsp, 32
mov rdi, rsp
call local_time
movzx r8d, word ptr [rsp]
movzx ecx, word ptr [rsp + 2]
movzx r9d, word ptr [rsp + 6]
add rsp, 32
mov r11d, r8d
imul r10d, r8d, 12
add r10d, ecx
cmp ecx, 3
jae 1f
add ecx, 12
dec r8d
1: imul eax, r8d, 365
add r9d, eax
mov eax, r8d
shr eax, 2
add r9d, eax
mov eax, r8d
xor edx, edx
mov esi, 100
div esi
sub r9d, eax
shr eax, 2
add r9d, eax
imul eax, ecx, 153
sub eax, 457
xor edx, edx
mov esi, 5
div esi
lea eax, [rax + r9 + 1]
xor edx, edx
mov esi, 7
div esi
AT rcx, score_now
cmp [rcx], eax
jne 2f
cmp [rcx + 4], r10d
je 3f
2: mov [rcx], eax
mov [rcx + 4], r10d
mov [rcx + 8], r11d
EACH qword ptr [rip + online]
mov rdi, [r15 + PLAYER_account]
call score_roll
ENDEACH
3: RET
END

FN score_roll
add rdi, ACCOUNT_profile + PROFILE_score
AT rsi, score_now
xor ecx, ecx
1: mov eax, [rsi + rcx * 4]
cmp eax, [rdi + rcx * 4 + PROFILE_score_span - PROFILE_score]
je 2f
mov [rdi + rcx * 4 + PROFILE_score_span - PROFILE_score], eax
.irp what, SCORE_XP, SCORE_BLOCKS, SCORE_GEMS
mov rax, [rdi + \what * 8]
mov [rdi + rcx * 8 + \what * SPANS * 8 + PROFILE_score_base - PROFILE_score], rax
.endr
2: inc ecx
cmp ecx, SPANS - 1
jb 1b
RET
END

FN score_known
movzx ecx, word ptr [rdi + ACCOUNT_level]
mov edx, [rdi + ACCOUNT_xp]
1: dec ecx
jz 2f
mov eax, ecx
call level_need
add rdx, rax
jmp 1b
2: mov [rdi + ACCOUNT_profile + PROFILE_score + SCORE_XP * 8], rdx
RET
END

FN score_pack
mov rdi, rbx
mov esi, SQL_score_save
mov edx, (SPANS + BOARDS) * 8
call record_begin
jc 3f
mov rdi, rax
mov eax, [rbx + ACCOUNT_id]
stosq
lea rsi, [rbx + ACCOUNT_profile + PROFILE_score_span]
mov ecx, SPANS - 1
1: lodsd
stosq
loop 1b
lea rsi, [rbx + ACCOUNT_profile + PROFILE_score_base]
2: mov eax, ecx
shr eax, 2
mov rax, [rbx + rax * 8 + ACCOUNT_profile + PROFILE_score]
sub rax, [rsi + rcx * 8]
stosq
inc ecx
cmp ecx, BOARDS
jb 2b
call record_end
clc
3: RET
END

FN comma_put
push rdi
sub rsp, 32
lea rsi, [rsp + 31]
mov byte ptr [rsi], 0
mov ecx, 10
mov r8d, 4
1: dec r8d
jnz 2f
mov r8d, 3
dec rsi
mov byte ptr [rsi], ','
2: xor edx, edx
div rcx
add dl, '0'
dec rsi
mov [rsi], dl
test rax, rax
jnz 1b
3: lodsb
stosb
test al, al
jnz 3b
add rsp, 32
pop rax
RET
END
