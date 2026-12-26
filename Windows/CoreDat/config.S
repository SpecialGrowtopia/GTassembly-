#include "core.inc"

STRUCT ROW
F size, 1
F seen, 1
F offset, 2
F reader
F hint
F low
F high
F name, 0
ENDS

.macro ROWS prefix
.macro OPTION name, kind, low, high, value:vararg
1: .byte 2f - 1b, 0
.short \prefix\()_\name
.long option_\kind - .
.ifdef hint_\kind
.long hint_\kind - .
.else
.long hint_text - .
.endif
.long \low, \high
.asciz "\name"
.asciz "" \value
2:
.endm
.endm

.equ CLIENT_client, CLIENT_version
.equ CLIENT_like, 0
.equ CLIENT_button, CLIENT_buttons

CONST
hint_number: .asciz "Use a number from \001 to \002."
hint_text: .asciz "Use \001 to \002 characters."
hint_name: .asciz "Use \001 to \002 letters, digits or _."
hint_rank: .asciz "Use everyone, vip, super_vip, staff, daily_staff, high_mod, high_staff, developer or off."
hint_level: .asciz "Use debug, info, warn or error."
hint_types: .asciz "Use numbers from \001 to \002 with commas."
hint_client: .asciz "Use a version like 5.62."
hint_like: .asciz "Use a version from a line above."
setting_rows:
ROWS SET
#include "tables/settings.inc"
.byte 0
.purgem OPTION
client_rows:
ROWS CLIENT
#include "tables/clients.inc"
.byte 0
ranks: .asciz "everyone", "vip", "super_vip", "staff", "daily_staff", "high_mod", "high_staff", "developer", "off", ""
levels: .asciz "debug", "info", "warn", "error", ""
setting_file: .asciz "settings.txt"
client_file: .asciz "Graphic-Cache/clients.txt"
row_line: .asciz "\001|\002\n"

FN settings_open, rbx
AT rbx, setting_rows
AT rax, settings
mov [rip + config_base], rax
1: call row_default
call row_next
jnz 1b
AT rdi, setting_file
AT rsi, setting_rows
call config_read
jnc 2f
cmp eax, 1
stc
je 3f
AT rdi, setting_file
xor esi, esi
C access
test eax, eax
jnz 8f
LOG error, file_missing, at setting_file
stc
RET
8: call settings_write
jc 3f
2: AT rbx, setting_rows
4: AT rdi, line_text
mov dword ptr [rdi], '_' << 16 | 'T' << 8 | 'G'
lea rsi, [rbx + ROW_name]
add rdi, 3
5: lodsb
stosb
test al, al
jnz 5b
AT rdi, line_text
C getenv
test rax, rax
jz 6f
mov rsi, rax
call row_read
jc 7f
6: call row_next
jnz 4b
and qword ptr [rip + config_base], 0
3: RET
7: lea rax, [rbx + ROW_name]
LOG error, config_environment, str rax
call row_hint
stc
RET
END

FN row_next
movzx eax, byte ptr [rbx]
add rbx, rax
cmp byte ptr [rbx], 0
RET
END

FN row_hint
movsxd rsi, dword ptr [rbx + ROW_hint]
lea rsi, [rbx + rsi + ROW_hint]
LOG error, , num [rbx+ROW_low], num [rbx+ROW_high]
RET
END

FN row_default
lea rsi, [rbx + ROW_name]
1: lodsb
test al, al
jnz 1b
GO row_read
END

FN row_read
movzx edi, word ptr [rbx + ROW_offset]
mov rdx, [rip + config_base]
add rdi, rdx
test rdx, rdx
mov rdx, rbx
jnz 1f
AT rax, client_rows
cmp rbx, rax
stc
jne 2f
1: lea rcx, [rbx + ROW_reader]
FOLLOW rcx
GO rax
2: RET
END

FN settings_write, rbx, r12
AT rbx, setting_rows
AT r12, out
1: lea rax, [rbx + ROW_name]
mov rcx, rax
2: inc rcx
cmp byte ptr [rcx - 1], 0
jne 2b
mov rdi, r12
lea r8, [r12 + LINE_SIZE]
FILL row_line, str rax, str rcx
mov r12, rdi
call row_next
jnz 1b
AT rdi, setting_file
AT rsi, out
mov rdx, r12
sub rdx, rsi
call file_save
jc 3f
LOG info, config_created, at setting_file
clc
3: RET
END

FN config_read, rbx, rbp, r12, r13, r14, r15
mov r13, rdi
mov r12, rsi
xor r14d, r14d
xor r15d, r15d
call file_load
jc 9f
mov rbp, rax
mov eax, [rbp]
and eax, 0xffffff
cmp eax, 0xbfbbef
jne 1f
add rbp, 3
1: inc r14d
mov rsi, rbp
xor ecx, ecx
2: mov al, [rbp]
inc rbp
cmp al, '|'
jne 3f
test rcx, rcx
jnz 2b
mov byte ptr [rbp - 1], 0
mov rcx, rbp
jmp 2b
3: test al, al
jz 4f
cmp al, 10
jne 2b
mov byte ptr [rbp - 1], 0
lea rdx, [rbp - 2]
cmp rdx, rsi
jb 4f
cmp byte ptr [rdx], 13
jne 4f
mov byte ptr [rbp - 2], 0
4: push rax
test rcx, rcx
jz 7f
push rcx
push rsi
mov rbx, r12
5: mov rdi, [rsp]
lea rsi, [rbx + ROW_name]
call text_same
je 6f
call row_next
jnz 5b
pop rcx
pop rax
LOG warn, config_unknown, str r13, num r14, str rcx
jmp 8f
6: pop rax
pop rsi
call row_read
jnc 8f
lea rax, [rbx + ROW_name]
LOG error, config_bad, str r13, num r14, str rax
call row_hint
inc r15d
jmp 8f
7: cmp byte ptr [rsi], 0
je 8f
cmp byte ptr [rsi], '#'
je 8f
LOG error, config_shape, str r13, num r14
inc r15d
8: pop rax
test al, al
jnz 1b
xor eax, eax
cmp eax, r15d
setne al
RET
9: mov eax, 2
stc
RET
END

FN option_text
mov [rdi], rsi
1: lodsb
test al, al
jnz 1b
sub rsi, [rdi]
dec rsi
mov eax, esi
sub eax, [rdx + ROW_low]
mov ecx, [rdx + ROW_high]
sub ecx, [rdx + ROW_low]
cmp ecx, eax
RET
END

FN option_accept, rbx, rbp
mov rbx, rdi
mov rbp, rsi
call option_text
jc 1f
lea rdi, [rsi + 16]
push rsi
C malloc
pop rcx
cmp rax, 1
jb 1f
mov [rbx], rax
mov [rax], cl
lea rdi, [rax + 1]
mov rsi, rbp
rep movsb
movabs rax, 0x7474747475
mov [rdi], rax
clc
1: RET
END

FN option_name
mov rcx, rsi
1: mov al, [rcx]
inc rcx
test al, al
jz 2f
cmp al, '_'
je 1b
mov r8d, eax
sub al, '0'
cmp al, 10
jb 1b
mov eax, r8d
or al, 32
sub al, 'a'
cmp al, 26
jb 1b
stc
RET
2: GO option_text
END

FN option_number, rdi, rdx
call number_read
jc 1f
mov rdi, [rsp + 8]
mov rdx, [rsp]
movsxd rcx, dword ptr [rdx + ROW_low]
cmp rax, rcx
jl 2f
mov ecx, [rdx + ROW_high]
cmp rcx, rax
jl 2f
mov [rdi], rax
clc
1: RET
2: stc
RET
END

FN option_rank
AT rcx, ranks
GO option_word
END
FN option_level
AT rcx, levels
GO option_word
END

FN option_word, rbx, rbp
mov rbx, rdi
mov rbp, rsi
mov rsi, rcx
xor edx, edx
1: mov rdi, rbp
mov r8, rsi
call text_same
je 3f
mov rsi, r8
2: lodsb
test al, al
jnz 2b
inc edx
cmp byte ptr [rsi], 0
jne 1b
stc
RET
3: mov [rbx], rdx
clc
RET
END

FN option_pattern
mov rcx, rsi
mov r8, rsi
1: mov al, [r8]
inc r8
cmp al, '\\'
jne 2f
mov al, [r8]
inc r8
sub al, '0'
cmp al, 9
jae 3f
2: mov [rcx], al
inc rcx
cmp byte ptr [r8 - 1], 0
jne 1b
GO option_text
3: stc
RET
END

FN option_types
pxor xmm0, xmm0
movdqu [rdi], xmm0
movdqu [rdi + 16], xmm0
1: xor eax, eax
xor edx, edx
2: mov dl, [rsi]
inc rsi
sub edx, '0'
cmp edx, 9
ja 3f
lea eax, [rax + rax * 4]
lea eax, [rdx + rax * 2]
xor edx, edx
jmp 2b
3: cmp eax, 255
ja 4f
bts dword ptr [rdi], eax
cmp dl, ',' - '0'
je 1b
cmp dl, -'0'
jne 4f
clc
RET
4: stc
RET
END

FN version_read
xor eax, eax
xor edx, edx
mov ecx, 10000
xor r8d, r8d
1: mov dl, [rsi]
inc rsi
cmp dl, '.'
je 3f
sub edx, '0'
cmp edx, 9
ja 4f
test r8d, r8d
jnz 2f
lea eax, [rax + rax * 4]
lea eax, [rdx + rax * 2]
cmp eax, 1000
jae 5f
jmp 1b
2: push rax
mov eax, ecx
mov ecx, edx
xor edx, edx
mov r9d, 10
div r9d
mov edx, ecx
mov ecx, eax
imul edx, eax
pop rax
add eax, edx
xor edx, edx
jmp 1b
3: test r8d, r8d
jnz 4f
inc r8d
imul eax, eax, 10000
jmp 1b
4: test r8d, r8d
jnz 6f
imul eax, eax, 10000
6: test eax, eax
jz 5f
RET
5: xor eax, eax
RET
END

FN option_client, rbx
mov eax, [rip + client_count]
cmp eax, CLIENTS
jae 1f
imul ebx, eax, CLIENT_SIZE
AT rax, clients
add rbx, rax
call version_read
cmp eax, 1
jb 1f
inc dword ptr [rip + client_count]
mov [rbx + CLIENT_version], rax
mov [rip + config_base], rbx
and dword ptr [rip + buttons_size], 0
clc
1: RET
END

FN option_like
call version_read
AT rsi, clients
mov ecx, [rip + client_count]
dec ecx
jle 2f
1: cmp eax, [rsi + CLIENT_version]
je 3f
add rsi, CLIENT_SIZE
dec ecx
jnz 1b
2: stc
RET
3: mov rdi, [rip + config_base]
add rsi, 8
add rdi, 8
mov ecx, CLIENT_SIZE / 8 - 1
rep movsq
clc
RET
END

FN option_button, rbx, rbp, r12, r13
mov rbx, rdi
mov r12, rsi
push rsi
mov rdi, rsp
call option_text
pop rcx
jc 2f
lea r13, [rsi + 1]
mov ebp, [rip + buttons_size]
xor edi, edi
test ebp, ebp
cmovnz rdi, [rbx]
lea rsi, [rbp + r13 + 1]
C realloc
cmp rax, 1
jb 2f
mov [rbx], rax
lea rdi, [rax + rbp]
test ebp, ebp
jz 1f
mov byte ptr [rdi - 1], ','
1: mov rsi, r12
mov ecx, r13d
rep movsb
add ebp, r13d
mov [rip + buttons_size], ebp
clc
2: RET
END

FN clients_open, rbx, rbp, r12
AT rdi, client_file
AT rsi, client_rows
call config_read
jnc 1f
cmp eax, 2
jne 4f
LOG error, file_missing, at client_file
4: stc
RET
1: AT r12, clients
mov ebp, [rip + client_count]
test ebp, ebp
jnz 2f
LOG error, client_none, at client_file
jmp 4b
2: AT rbx, client_rows
3: movzx edi, word ptr [rbx + ROW_offset]
add rdi, r12
cmp qword ptr [rdi], 0
jne 6f
cmp dword ptr [rbx + ROW_low], 1
je 7f
lea rcx, [rbx + ROW_reader]
FOLLOW rcx
AT rcx, option_text
cmp rax, rcx
je 5f
AT rcx, option_button
cmp rax, rcx
jne 6f
5: AT rax, nothing
mov [rdi], rax
6: call row_next
jnz 3b
add r12, CLIENT_SIZE
dec ebp
jnz 2b
clc
RET
7: mov eax, [r12 + CLIENT_version]
call version_split
lea rcx, [rbx + ROW_name]
LOG error, client_incomplete, at client_file, num rax, num rdx, str rcx
stc
RET
END

FN version_split
xor edx, edx
mov ecx, 100
div ecx
xor edx, edx
div ecx
RET
END

FN client_choose, rbx, rbp
mov rbp, rsi
call version_read
AT rsi, clients
mov ecx, [rip + client_count]
xor r8d, r8d
xor r9d, r9d
or r10d, -1
xor r11d, r11d
1: mov edx, [rsi + CLIENT_version]
cmp edx, eax
ja 2f
cmp edx, r9d
jb 3f
mov r9d, edx
mov ebx, r8d
inc r11d
jmp 3f
2: test r11d, r11d
jnz 3f
cmp edx, r10d
jae 3f
mov r10d, edx
mov ebx, r8d
3: add rsi, CLIENT_SIZE
inc r8d
dec ecx
jnz 1b
cmp eax, r9d
je 5f
AT rdx, strangers
xor ecx, ecx
4: cmp [rdx + rcx * 4], eax
je 5f
cmp dword ptr [rdx + rcx * 4], 0
je 6f
inc ecx
cmp ecx, 16
jb 4b
jmp 5f
6: mov [rdx + rcx * 4], eax
imul eax, ebx, CLIENT_SIZE
AT rdx, clients
mov eax, [rdx + rax + CLIENT_version]
call version_split
LOG warn, client_stranger, str rbp, num rax, num rdx
5: mov eax, ebx
RET
END

.globl settings, clients, client_count
ZERO
.balign 16
clients: .zero CLIENTS * CLIENT_SIZE
settings: .zero SET_SIZE
config_base: .quad 0
client_count: .long 0
buttons_size: .long 0
strangers: .zero 64
