#include "core.inc"
#include "tables/table.inc"

CONST
.globl sound_locked, sound_refused, sound_used, sound_secret, sound_cancel
sound_locked: .asciz "audio/punch_locked.wav"
sound_refused: .asciz "audio/cant_place_tile.wav"
sound_used: .asciz "audio/use_lock.wav"
sound_secret: .asciz "audio/secret.wav"
sound_cancel: .asciz "audio/dialog_cancel.wav"

.macro WAV names:vararg
.irp name, \names
1: .asciz "audio/\name\\().wav"
.org 1b + 32
.endr
.endm
.balign 32
wav_files:
#include "tables/wavs.inc"
.macro TASTE sound, items:vararg
.irp item, \items
.short \item, WAV_\sound
.endr
.endm
TABLE tastes, 2
#include "tables/tastes.inc"
ENDTABLE

FN wav_file
shl edi, 5
AT rsi, wav_files
add rsi, rdi
RET
END

.macro HEARS who, call:vararg
FN hear_\who
pushfq
push rax
call wav_file
\call
pop rax
popfq
RET
END
.endm
HEARS me, RAW raw_sound, str rsi
HEARS seen, call sound_world
HEARS world, CALL_WITH send_text_world, raw_sound, str rsi

FN hear_to, rbx
mov rbx, rsi
call wav_file
CALL_WITH text_out, raw_sound, str rsi
mov rsi, rbx
GO post_to
END

FN hear_item
AT rsi, tastes
mov ecx, tastes_rows
1: cmp [rsi], di
je 2f
add rsi, 4
dec ecx
jnz 1b
RET
2: movzx edi, word ptr [rsi + 2]
GO hear_seen
END

FN bubble_me
call line
mov ecx, [r15 + PLAYER_netid]
SAY me, bubble_self, big rcx, str rax, big 0, big 1
RET
END

FN notice_me
call bubble_me
SAY me, console, at line_text, big 0
RET
END

FN tell_world
call line
SAY world, console, str rax, big 0
RET
END

FN herald
call line
mov ecx, [r15 + PLAYER_netid]
SAY seen, bubble, big rcx, str rax, big 0
SAY world, console, at line_text, big 0
RET
END

FN sound_world
mov ecx, [r15 + PLAYER_netid]
SAY seen, play_at, big rcx, str rsi
RET
END
