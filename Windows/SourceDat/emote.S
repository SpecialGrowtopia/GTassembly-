#include "core.inc"

.equ EMOTICONS, 201560520
.equ TITLES, 17

.macro EMOTICON name, code, item=0
.short \item
.byte (\code) - 0x100
.ascii "(\name)|"
.byte 0xC0 | (\code) >> 6, 0x80 | ((\code) & 0x3F)
.asciz "|"
.endm

CONST
.globl emoticons, emoticons_end, titles
emoticons:
#include "tables/emoticons.inc"
emoticons_end:
.balign 2
titles: .short 11816, 14186, 14408, 14410, 14412, 15114, 15478, 15480, 15856, 16160, 16162, 16164, 16166, 16168, 16170, 16430, 16440
title_end: .asciz " Title"

ROOM emote_text, 2048
ROOM title_text, NAME_SHOWN

FN emotes_send, rbx, rbp
mov rbx, [r15 + PLAYER_account]
add rbx, STAT_emotes
AT rsi, emoticons
AT rbp, emoticons_end
AT rdi, emote_text
1: movzx eax, word ptr [rsi]
movzx ecx, byte ptr [rsi + 2]
add rsi, 3
bt [rbx], ecx
setc dl
test eax, eax
setz cl
or dl, cl
2: lodsb
stosb
test al, al
jnz 2b
lea eax, [rdx + '0']
mov ah, '&'
mov [rdi - 1], ax
inc rdi
cmp rsi, rbp
jb 1b
mov byte ptr [rdi], 0
SAY me, emoticons, big EMOTICONS, at emote_text
RET
END

FN use_growmoji
AT rsi, emoticons
1: movzx eax, word ptr [rsi]
movzx ecx, byte ptr [rsi + 2]
add rsi, 3
cmp eax, r12d
je 3f
2: lodsb
test al, al
jnz 2b
jmp 1b
3: mov rdx, [r15 + PLAYER_account]
bts [rdx + STAT_emotes], ecx
jc 4f
TOUCH rdx
call emotes_send
mov rcx, r12
ITEM_NAME rcx
NOTICE emote_opened, str rcx
clc
RET
4: BUBBLE emote_known
stc
RET
END

FN title_find
mov eax, edi
AT rdi, titles
mov ecx, TITLES
repne scasw
clc
je 1f
stc
1: RET
END

FN title_tap, rbx
mov ebx, edi
call title_find
jc 9f
mov esi, ebx
call bag_count
jc 9f
ITEM_NAME rbx
AT rdi, title_text
mov ecx, NAME_SHOWN - 1
mov rdx, [rip + title_end]
1: mov rax, [rbx]
xor rax, rdx
shl rax, 8
jz 2f
mov al, [rbx]
test al, al
jz 2f
stosb
inc rbx
dec ecx
jnz 1b
2: mov byte ptr [rdi], 0
AT rsi, title_text
GO title_flip
9: stc
RET
END

FN title_flip, rbx, rbp
mov rbp, rsi
mov rbx, [r15 + PLAYER_account]
TOUCH rbx
add rbx, ACCOUNT_profile + PROFILE_title
mov rdi, rbp
mov rsi, rbx
call text_same
jne 3f
mov byte ptr [rbx], 0
jmp 4f
3: mov rsi, rbp
mov rdi, rbx
5: lodsb
stosb
test al, al
jnz 5b
4: call name_send
clc
RET
END
