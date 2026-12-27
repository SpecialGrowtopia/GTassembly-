#include "core.inc"
#include "button.inc"

.equ PART_SIZE, 128

ROOM pass_text, DOOR_PASS + 1

FN pass_read
mov byte ptr [rip + pass_text], 0
call story_note
jc 1f
mov rsi, rax
sub rax, rcx
movzx eax, word ptr [rax + NOTE_size]
sub eax, ecx
mov ecx, DOOR_PASS
cmp ecx, eax
cmova ecx, eax
AT rdi, pass_text
rep movsb
mov [rdi], cl
clc
1: RET
END

FN pass_page
call edit_page
call door_parts
call pass_read
SHOW dlg_door_pass, at note_parts, at note_parts+PART_SIZE, at note_parts+PART_SIZE*2, at pass_text
RET
END

FN pass_ask, rbx
mov ebx, edi
call pass_read
jnc 1f
AT rax, pass_none
GO door_tell
1: call door_back
call tile_page
SHOW dlg_door_ask
GO page_send
END

FN on_door_pass, rbx, rbp
mov ebx, edi
cmp word ptr [r14 + rbx * 8 + PLACE_tiles], PASS_DOOR
jne 9f
call tile_reach
jc 9f
mov edi, QUOTA_secret
call quota_check
jc 9f
KEYTEXT pass, DOOR_PASS
mov rbp, rax
call pass_read
jc 9f
mov rdi, rbp
AT rsi, pass_text
call text_same
jne 1f
mov edi, ebx
call door_seen
and dword ptr [rip + door_noise], 0
mov edi, ebx
GO door_use
1: RAW raw_sound, at sound_refused
BUBBLE pass_wrong
9: RET
END
