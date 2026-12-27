#include "core.inc"
#include "sql.inc"

.equ ASK_ACCOUNT, (SQL_account_load + 1) | (SQL_gift_load + 1) << 8 | (SQL_bond_load + 1) << 16 | (SQL_world_list + 1) << 24
.equ ASK_PLACE, SQL_world_load + 1
.equ SHELF_LINGER, 10000
.equ SHELF_SPARE, 64

ROOM shelf, 8, 8
ROOM shelf_key, 32

FN account_want
call shelf_blank
mov [rip + shelf_key + 4], edi
GO shelf_want
END

FN place_key
call shelf_blank
AT rdi, shelf_key + 4
mov ecx, WORLD_NAME
1: lodsb
test al, al
jz 2f
stosb
inc dword ptr [rip + shelf_key]
loop 1b
2: RET
END

FN place_want
call place_key
GO shelf_want
END

FN shelf_blank
pxor xmm0, xmm0
movdqa [rip + shelf_key], xmm0
movdqa [rip + shelf_key + 16], xmm0
RET
END

FN shelf_load
movdqu xmm0, [rsi]
movdqa [rip + shelf_key], xmm0
movdqu xmm0, [rsi + 16]
movdqa [rip + shelf_key + 16], xmm0
RET
END

FN shelf_find
movdqa xmm0, [rip + shelf_key]
movdqa xmm1, [rip + shelf_key + 16]
AT rax, shelf - KEEP_shelf
1: mov rax, [rax + KEEP_shelf]
cmp rax, 1
jb 2f
movdqu xmm2, [rax + KEEP_key]
movdqu xmm3, [rax + KEEP_key + 16]
pcmpeqb xmm2, xmm0
pcmpeqb xmm3, xmm1
pand xmm2, xmm3
pmovmskb ecx, xmm2
cmp ecx, 0xffff
jne 1b
2: RET
END

FN shelf_add
mov rax, [rip + shelf]
mov [rdi + KEEP_shelf], rax
mov [rip + shelf], rdi
movdqa xmm0, [rip + shelf_key]
movdqu [rdi + KEEP_key], xmm0
movdqa xmm0, [rip + shelf_key + 16]
movdqu [rdi + KEEP_key + 16], xmm0
RET
END

FN shelf_remove
AT rax, shelf
1: mov rcx, [rax]
cmp rcx, rdi
lea rcx, [rcx + KEEP_shelf]
cmovne rax, rcx
jne 1b
mov rcx, [rdi + KEEP_shelf]
mov [rax], rcx
C free
RET
END

FN shelf_fetch, rbx, rbp
call shelf_find
jnc 5f
mov edi, 1
mov esi, KEEP_SIZE
C calloc
mov rbx, rax
test rax, rax
jz 4f
mov rdi, rax
call shelf_add
mov ebp, [rip + shelf_key]
lea edi, [rbp + 4]
mov esi, ASK_PLACE
mov ecx, 8
mov eax, ASK_ACCOUNT
test ebp, ebp
cmovz edi, ecx
cmovz esi, eax
mov ebp, edi
AT rdx, shelf_land
call ask_new
jc 3f
mov [rax + JOB_note], rbx
lea rdi, [rax + ASK_args]
AT rsi, shelf_key
lea rdx, [rsi + 4]
cmp dword ptr [rsi], 0
cmovz rsi, rdx
mov ecx, ebp
rep movsb
mov rdi, rax
call ask_send
jc 3f
mov rax, rbx
RET
3: mov rdi, rbx
call shelf_remove
4: stc
5: RET
END

FN shelf_want
call shelf_forget
call shelf_fetch
mov rdi, rax
jc 3f
cmp qword ptr [rdi + KEEP_pack], 0
jne 2f
mov ecx, [r15 + PLAYER_index]
bts qword ptr [rdi + KEEP_present], rcx
RET
2: movzx esi, byte ptr [rdi + KEEP_code]
jmp 4f
3: xor edi, edi
mov esi, OPEN_BUSY
4: cmp dword ptr [rip + shelf_key], 0
jne 5f
GO account_ready
5: GO world_ready
END

FN shelf_lend, rbx
mov rbx, rdi
call shelf_load
call shelf_fetch
mov ecx, OPEN_BUSY
jc 1f
xor ecx, ecx
cmp [rax + KEEP_pack], rcx
je 2f
mov [rax + KEEP_until], rcx
1: mov rdi, rbx
GO shelf_lent
2: mov rcx, [rax + KEEP_next]
mov [rbx + JOB_next], rcx
mov [rax + KEEP_next], rbx
RET
END

FN shelf_lent
mov [rdi + JOB_status], ecx
AT rsi, game_inbox
GO job_post
END

FN shelf_land, rbx, rbp, r12, r13, r14, r15
mov rbx, rdi
mov rbp, [rdi + JOB_note]
lea rsi, [rbp + KEEP_key]
call shelf_load
xor r12d, r12d
mov r13d, OPEN_DOWN
cmp [rdi + JOB_status], r12d
jne 3f
AT rax, account_open
AT rcx, place_open
cmp [rip + shelf_key], r12d
cmovne rax, rcx
call rax
mov r13d, eax
jc 2f
mov r12, rax
mov rdi, rax
call shelf_add
jmp 3f
2: cmp eax, OPEN_DAMAGED
jne 3f
mov edi, [rbp + KEEP_key + 4]
AT rsi, shelf_key + 4
cmp dword ptr [rip + shelf_key], 0
jne 1f
LOG error, account_damaged, num rdi
jmp 3f
1: LOG error, world_damaged, str rsi
3: mov rdi, rbx
call ask_free
4: bsf rcx, [rbp + KEEP_present]
jz 6f
btr [rbp + KEEP_present], rcx
call player_at
mov rdi, r12
mov esi, r13d
test r12, r12
jz 5f
movzx esi, byte ptr [r12 + KEEP_code]
5: AT rax, account_ready
AT rcx, world_ready
cmp dword ptr [rbp + KEEP_key], 0
cmovne rax, rcx
call guarded
jmp 4b
6: mov rbx, [rbp + KEEP_next]
7: mov rdi, rbx
test rbx, rbx
jz 8f
mov rbx, [rbx + JOB_next]
xor ecx, ecx
test r12, r12
cmovz ecx, r13d
call shelf_lent
jmp 7b
8: mov rdi, rbp
GO shelf_remove
END

FN shelf_forget
mov ecx, [r15 + PLAYER_index]
mov rax, [rip + shelf]
1: test rax, rax
jz 3f
cmp qword ptr [rax + KEEP_pack], 0
jne 2f
btr qword ptr [rax + KEEP_present], rcx
2: mov rax, [rax + KEEP_shelf]
jmp 1b
3: RET
END

FN shelf_tidy, rbx, rbp, r12
mov r12d, SHELF_SPARE
AT rbp, shelf
1: mov rbx, [rbp]
test rbx, rbx
jz 9f
cmp qword ptr [rbx + KEEP_pack], 0
je 4f
xor eax, eax
cmp [rbx + KEEP_present], rax
jne 3f
mov rcx, [rip + now_ms]
mov rax, [rbx + KEEP_until]
test rax, rax
jnz 2f
lea rax, [rcx + SHELF_LINGER]
dec r12d
jmp 3f
2: dec r12d
js 5f
cmp rcx, rax
jb 3f
5: mov rdi, rbx
call keep_settled
jc 4f
mov rax, [rbx + KEEP_shelf]
mov [rbp], rax
mov rdi, rbx
call [rbx + KEEP_free]
jmp 1b
3: mov [rbx + KEEP_until], rax
4: lea rbp, [rbx + KEEP_shelf]
jmp 1b
9: RET
END
