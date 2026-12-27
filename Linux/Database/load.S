#include "core.inc"
#include "sql.inc"

FN ask_new, rbx, rbp, r12
mov ebp, esi
mov r12, rdx
add edi, ASK_SIZE - JOB_data
call job_new
jc 1f
mov rbx, rax
mov [rbx + ASK_queries], ebp
mov [rbx + JOB_done], r12
AT rax, ask_work
mov [rbx + JOB_work], rax
mov rax, rbx
1: RET
END

FN ask_send, rbx
mov rbx, rdi
AT rsi, data_inbox
call job_post
jnc 1f
mov rdi, rbx
call job_free
stc
1: RET
END


FN account_open, rbx, rbp
mov rbp, rdi
cmp dword ptr [rbp + ASK_rows], 1
mov eax, OPEN_MISSING
jb 1f
mov rdi, [rbp + ASK_answers + BUF_data]
call account_unpack
mov rbx, rax
mov eax, OPEN_DAMAGED
jc 1f
AT rax, account_free
mov [rbx + ACCOUNT_keep + KEEP_free], rax
lea rsi, [rbp + ASK_answers + 2 * BUF_SIZE]
lea rdi, [rbx + ACCOUNT_bonds]
mov ecx, 2 * BUF_SIZE / 8
xor eax, eax
2: xchg rax, [rsi]
stosq
xor eax, eax
add rsi, 8
dec ecx
jnz 2b
mov rdi, rbx
mov rsi, [rbp + ASK_answers + BUF_SIZE + BUF_data]
mov edx, [rbp + ASK_rows + 4]
call gifts_give
mov rdi, rbx
call profile_check
mov rax, rbx
clc
1: RET
END

FN profile_check, rbx, rbp
mov rbx, rdi
mov ebp, SLOTS_WORN + FAVORITES
1: movzx esi, word ptr [rbx + rbp * 2 + ACCOUNT_profile + PROFILE_clothes - 2]
cmp esi, [rip + item_count]
jae 2f
cmp ebp, SLOTS_WORN
ja 3f
lea rdi, [rbx + ACCOUNT_purse]
call purse_find
jc 2f
mov eax, esi
ITEM_AT rax
movzx ecx, byte ptr [rax + ITEM_wear]
lea edx, [rbp - 1]
cmp ecx, edx
je 3f
cmp ecx, SLOTS_WORN
jae 2f
mov [rbx + rcx * 2 + ACCOUNT_profile + PROFILE_clothes], si
2: and word ptr [rbx + rbp * 2 + ACCOUNT_profile + PROFILE_clothes - 2], 0
3: dec ebp
jnz 1b
movzx eax, word ptr [rbx + ACCOUNT_profile + PROFILE_billboard_item]
cmp eax, [rip + item_count]
jb 4f
and word ptr [rbx + ACCOUNT_profile + PROFILE_billboard_item], 0
4: RET
END

FN account_free, rbx
mov rbx, rdi
lea rdi, [rbx + ACCOUNT_bonds]
call buf_free
lea rdi, [rbx + ACCOUNT_worlds]
call buf_free
mov rdi, rbx
C free
RET
END

FN gifts_give, rbx, rbp, r12
mov rbx, rdi
mov r12, rsi
mov ebp, edx
sub rsp, 8
1: dec ebp
js 4f
mov rax, [r12]
cmp rax, [rbx + ACCOUNT_gift]
jle 3f
mov esi, [r12 + 8]
test esi, esi
jz 2f
cmp esi, [rip + item_count]
jae 2f
lea rdi, [rbx + ACCOUNT_purse]
mov rax, [rdi + PURSE_gems]
cmp esi, GEM_ITEM
je 5f
call purse_count
mov esi, [r12 + 8]
5: neg rax
movsxd rdx, dword ptr [r12 + 16]
cmp rdx, rax
cmovl rdx, rax
mov [rsp], esi
mov [rsp + 4], edx
mov rsi, rsp
mov edx, 1
AT rcx, purse_first
call purse_try
jc 4f
lea rdi, [rbx + ACCOUNT_purse]
AT rsi, purse_first
call purse_take
2: mov rax, [r12]
mov [rbx + ACCOUNT_gift], rax
TOUCH rbx
call keep_now
3: add r12, 24
jmp 1b
4: add rsp, 8
RET
END

FN place_open, rbx, rbp
mov rbp, rdi
mov edi, 1
mov esi, LIVE_SIZE
C calloc
mov rbx, rax
cmp rax, 1
mov eax, OPEN_DOWN
jb 2f
AT rax, place_pack
mov [rbx + PLACE_keep + KEEP_pack], rax
AT rax, place_free
mov [rbx + PLACE_keep + KEEP_free], rax
mov byte ptr [rbx + PLACE_keep + KEEP_code], OPEN_MISSING
cmp dword ptr [rbp + ASK_rows], 0
je 1f
mov byte ptr [rbx + PLACE_keep + KEEP_code], 0
mov rsi, [rbp + ASK_answers + BUF_data]
lodsq
mov [rbx + PLACE_owner], eax
lodsq
mov [rbx + PLACE_owned_at], rax
lodsd
mov edx, eax
mov rdi, rbx
call place_unpack
jc 3f
1: mov rax, rbx
2: RET
3: mov rdi, rbx
call place_free
mov eax, OPEN_DAMAGED
stc
RET
END

FN place_free, rbx
mov rbx, rdi
lea rdi, [rbx + PLACE_notes]
call buf_free
mov rdi, rbx
C free
RET
END
