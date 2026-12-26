#include "core.inc"

CONST
.globl sound_locked, sound_refused, sound_used, sound_secret, sound_cancel
sound_locked: .asciz "audio/punch_locked.wav"
sound_refused: .asciz "audio/cant_place_tile.wav"
sound_used: .asciz "audio/use_lock.wav"
sound_secret: .asciz "audio/secret.wav"
sound_cancel: .asciz "audio/dialog_cancel.wav"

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
SAY world, bubble, big rcx, str rax, big 0
SAY world, console, at line_text, big 0
RET
END

FN sound_world
mov ecx, [r15 + PLAYER_netid]
SAY world, play_at, big rcx, str rsi
RET
END
