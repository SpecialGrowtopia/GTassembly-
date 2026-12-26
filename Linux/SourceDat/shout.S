#include "core.inc"

.equ SHOUT_PRICE, 30
.equ MEGAPHONE, 2480
.equ MEGAPHONE_MOST, 128

CONST
beep: .asciz "audio/beep.wav"

FN shout, rbx
mov rbx, rsi
mov rdi, rsi
call voice_tape
lea rdx, [r14 + PLACE_name]
LINE broadcast_message, str [r15+PLAYER_name], str rdx, str rbx
SAY all, console, str rax, big 0
AT rdi, out
mov dword ptr [rdi], 3
add rdi, 4
lea r8, [rdi + 200]
FILL raw_sound, at beep
inc rdi
GO post_all
END

FN on_sb, rbx, rbp
mov rbx, rsi
popcnt rbp, [rip + online]
imul ebp, ebp, SHOUT_PRICE
cmp byte ptr [rsi], 0
jne 1f
LINE broadcast_usage, num rbp
RAW raw_line, str rax
RET
1: mov rcx, [r15 + PLAYER_account]
mov rcx, [rcx + ACCOUNT_purse + PURSE_gems]
cmp rcx, rbp
jae 2f
TELL broadcast_short_gems, num rbp, big rcx
RET
2: mov edi, QUOTA_broadcast
call quota_check
jc 3f
mov edi, GEM_ITEM
mov esi, ebp
neg esi
call bag_change
mov rsi, rbx
GO shout
3: RET
END

FN megaphone_check
mov rdi, [r15 + PLAYER_account]
movzx eax, byte ptr [rdi + ACCOUNT_role]
AT rsi, megaphone_disabled
cmp eax, [rip + settings + SET_allow_broadcast]
jb 1f
add rdi, ACCOUNT_purse
mov esi, MEGAPHONE
call purse_find
AT rsi, megaphone_missing
1: jnc 2f
TELL
stc
2: RET
END

FN megaphone_open
call megaphone_check
jc 1f
call page_begin
SHOW dlg_megaphone
GO page_send
1: RET
END

FN on_megaphone, rbx
call megaphone_check
jc 2f
KEY message
AT rdi, nothing
cmovnc rdi, rax
AT rsi, megaphone_empty
jc 1f
mov esi, MEGAPHONE_MOST
call text_clean
mov rbx, rax
AT rsi, megaphone_empty
jz 1f
mov edi, QUOTA_broadcast
call quota_check
jc 2f
mov edi, MEGAPHONE
or esi, -1
call bag_change
mov rsi, rbx
call shout
mov edi, 1
GO xp_give
1: TELL
2: RET
END
