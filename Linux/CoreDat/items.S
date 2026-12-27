#include "core.inc"

.equ SMALLEST_ITEM, 163
.equ SILENT_MOST, 4096
.equ SEND_FRONT, 16 + PACKET_BLOCK + 60
.equ SEND_WINDOW, 0x20000

.set NEWEST, 0
.macro STEP version, kind, value=0
.if \version < NEWEST
.error "STEP: versions must not go down"
.endif
.set NEWEST, \version
.byte \version, STEP_\kind
.ifc \kind,skip
.byte \value, 0
.else
.ifc \value,0
.byte 0, 0
.else
.byte STEP_\kind\()_size, ITEM_\value
.endif
.endif
.endm
.set STEP_skip, 0
.set STEP_byte, 1
.set STEP_word, 2
.set STEP_long, 3
.set STEP_text, 4
.set STEP_id, 5
.set STEP_name, 6
.set STEP_about, 7
.set STEP_sound, 8
.set STEP_tint, 9
.set STEP_byte_size, 1
.set STEP_word_size, 2
.set STEP_long_size, 4
.set STEP_tint_size, 4
.set ITEM_tint, 0

CONST
steps:
#include "tables/itemfile.inc"
.byte 0xff
item_path: .asciz "Graphic-Cache/items.dat"
name_key: .ascii "PBG892FXX982ABC*"
.globl nothing
nothing: .zero 16

FN items_open, rbx, rbp, r12, r13, r14, r15
AT rdi, item_path
call file_load
jnc 1f
LOG error, file_missing, at item_path
stc
RET
1: mov rbx, rax
mov r15, rdx
xor r12d, r12d
xor r13d, r13d
cmp rdx, 6
jb 8f
cmp rdx, ITEM_FILE_LIMIT
ja 8f
movzx eax, word ptr [rbx]
cmp eax, NEWEST
ja 7f
mov r13d, [rbx + 2]
lea eax, [r13 - 1]
cmp eax, 0xffff
ja 8f
imul rax, r13, SMALLEST_ITEM
cmp rax, r15
ja 8f
mov edi, r13d
mov esi, ITEM_SIZE
C calloc
mov [rip + items], rax
test rax, rax
jz 8f
mov rdi, rbx
mov rsi, r15
mov rdx, rax
call items_scan
mov r12d, eax
jc 8f
mov [rip + name_total], rdx
lea rdi, [rdx + 1]
C malloc
test rax, rax
jz 8f
mov [rip + names], rax
mov rdi, rax
call names_take
mov [rip + item_count], r13d
mov rdi, rbx
mov rsi, r15
call bytes_hash
mov [rip + items_hash], eax
mov [rip + items_size], r15
movzx ecx, word ptr [rbx]
LOG info, items_ready, at item_path, num rcx, num r13, big rax
mov rdi, rbx
C free
clc
RET
7: LOG error, items_bad_version, at item_path, num rax, num NEWEST
jmp 9f
8: LOG error, items_bad_file, at item_path, num r12, big r13
9: mov rdi, rbx
C free
stc
RET
END

FN items_scan, rbx, rbp, r12, r13, r14, r15
mov rbx, rdi
lea r14, [rdi + rsi]
mov r12, rdx
mov r13d, [rdi + 2]
movzx r15d, word ptr [rdi]
lea rsi, [rdi + 6]
xor ebp, ebp
xor r8d, r8d
inc r8d
AT r9, steps
AT r10, step_kinds
1: mov r11, r9
2: movzx eax, byte ptr [r11]
cmp eax, r15d
ja 4f
movzx ecx, byte ptr [r11 + 2]
movzx edi, byte ptr [r11 + 3]
movzx eax, byte ptr [r11 + 1]
lea rdx, [rsi + rcx]
cmp rdx, r14
ja 9f
movsxd rax, dword ptr [r10 + rax * 4]
add rax, r10
add rdi, r12
jmp rax
take_byte:
mov al, [rsi]
mov [rdi], al
jmp take_skip
take_word:
mov ax, [rsi]
mov [rdi], ax
jmp take_skip
take_tint:
AT rdi, tints
lea rdi, [rdi + rbp * 4]
take_long:
mov eax, [rsi]
mov [rdi], eax
take_skip:
mov rsi, rdx
3: add r11, 4
jmp 2b
take_id:
lea rdx, [rsi + 4]
cmp rdx, r14
ja 9f
cmp [rsi], ebp
jne 9f
jmp take_skip
take_name:
mov eax, esi
sub eax, ebx
mov [r12 + ITEM_name], eax
inc r8
call 5f
jc 9f
add r8, rcx
jmp 3b
take_about:
mov eax, esi
sub eax, ebx
mov [r12 + ITEM_about], eax
inc r8
call 5f
jc 9f
add r8, rcx
jmp 3b
take_text:
call 5f
jc 9f
jmp 3b
take_sound:
call 5f
jc 9f
lea rdx, [rsi + 4]
cmp rdx, r14
ja 9f
cmp ecx, 4
jb take_skip
cmp dword ptr [rsi - 4], '3' << 24 | 'p' << 16 | 'm' << 8 | '.'
jne take_skip
mov eax, [rip + silent_count]
cmp eax, SILENT_MOST
jae take_skip
inc dword ptr [rip + silent_count]
AT rcx, silents
mov edi, esi
sub edi, ebx
mov [rcx + rax * 4], edi
and dword ptr [rsi], 0
jmp take_skip
4: cmp byte ptr [r12 + ITEM_kind], IS_ANCES
jne 8f
mov byte ptr [r12 + ITEM_wear], SLOT_ANCES
8: add r12, ITEM_SIZE
inc ebp
cmp ebp, r13d
jb 1b
cmp rsi, r14
jne 9f
mov rdx, r8
mov eax, ebp
clc
RET
9: mov eax, ebp
stc
RET
5: lea rdx, [rsi + 2]
cmp rdx, r14
ja 6f
movzx ecx, word ptr [rsi]
test cx, cx
js 6f
add rdx, rcx
cmp r14, rdx
jb 7f
mov rsi, rdx
clc
7: BACK
6: stc
BACK
END

FN names_take, rbx, rbp
mov r8, rdi
mov r9, rdi
mov rdx, [rip + items]
xor ebp, ebp
mov byte ptr [r8], 0
inc r8
1: AT r10, name_key
mov esi, [rdx + ITEM_name]
call 4f
mov [rdx + ITEM_name], eax
mov esi, [rdx + ITEM_about]
test esi, esi
jz 2f
AT r10, nothing
call 4f
mov [rdx + ITEM_about], eax
2: add rdx, ITEM_SIZE
inc ebp
cmp ebp, r13d
jb 1b
RET
4: add rsi, rbx
movzx ecx, word ptr [rsi]
add rsi, 2
mov eax, r8d
sub eax, r9d
mov edi, ebp
5: sub ecx, 1
jb 6f
and edi, 15
mov r11b, [rsi]
inc rsi
xor r11b, [r10 + rdi]
inc edi
cmp r11b, 32
jb 5b
cmp r11b, 127
je 5b
cmp r11b, '|'
je 5b
mov [r8], r11b
inc r8
jmp 5b
6: mov byte ptr [r8], 0
inc r8
BACK
END

FN bytes_hash
mov eax, 0x55555555
lea rcx, [rdi + rsi]
jmp 2f
1: rol eax, 5
movzx edx, byte ptr [rdi]
inc rdi
add eax, edx
2: cmp rdi, rcx
jb 1b
RET
END

FN items_send, rbx
xor eax, eax
inc eax
xchg eax, [r15 + PLAYER_got_items]
test eax, eax
jnz 9f
TELL login_items_update
mov rbx, [rip + items_packet]
test rbx, rbx
jnz 2f
AT rdi, item_path
mov esi, SEND_FRONT
call file_load_after
jc 8f
mov rbx, rax
cmp rdx, [rip + items_size]
jne 7f
xor ecx, ecx
AT rsi, silents
1: cmp ecx, [rip + silent_count]
jae 1f
mov eax, [rsi + rcx * 4]
and dword ptr [rbx + rax + SEND_FRONT], 0
inc ecx
jmp 1b
1: lea rdi, [rbx + SEND_FRONT]
mov rsi, rdx
call bytes_hash
cmp eax, [rip + items_hash]
jne 7f
or qword ptr [rbx], -1
add rbx, 16
lea rdi, [rbx + PACKET_BLOCK]
mov eax, 0x10
call head_begin
mov byte ptr [rdi + 16], FLAG_DATA
mov rdx, [rip + items_size]
mov [rdi + 56], edx
add rdx, 60
mov rsi, rbx
call packet_open
AT rax, cb_items_sent
mov [rbx + PAKET_freeCallback], rax
mov [rip + items_packet], rbx
2: call items_widen
call peer_of
mov rdi, rax
mov rdx, rbx
call peer_send
mov rdi, rbx
GO packet_close
7: mov rdi, rbx
C free
8: LOG error, items_changed, at item_path
9: RET
END

CALLBACK items_sent
FN items_sent
and qword ptr [rip + items_packet], 0
RET
END

FN items_widen, rbx, r14, r15
cmp qword ptr [rip + items_packet], 0
je 3f
mov rbx, [rip + connected]
1: bsf rcx, rbx
jz 3f
btr rbx, rcx
call player_at
cmp dword ptr [r15 + PLAYER_got_items], 0
je 1b
call peer_of
mov dword ptr [rax + PEER_windowSize], SEND_WINDOW
jmp 1b
3: RET
END

CONST
.balign 4
step_kinds:
.irp kind, skip, byte, word, long, text, id, name, about, sound, tint
.long take_\kind - step_kinds
.endr

.globl tints, items, item_count, names, name_total, items_hash, items_size
ZERO
.balign 8
items: .quad 0
names: .quad 0
name_total: .quad 0
items_size: .quad 0
item_count: .long 0
items_hash: .long 0
items_packet: .quad 0
silent_count: .long 0
silents: .zero SILENT_MOST * 4
tints: .zero 0x10000 * 4
