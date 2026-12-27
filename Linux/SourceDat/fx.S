#include "core.inc"

STRUCT FX
F spark
F tint
F sound, 0
ENDS

.macro SPARK name, effect=0, tint=0, sound
.globl fx_\name
.balign 4
fx_\name: .long \effect, \tint
.ifnb \sound
.ascii "audio/\sound"
.endif
.byte 0
.endm

CONST
#include "tables/fx.inc"

FN fx_me, rbx
mov rbx, rsi
test r14, r14
jz 1f
call stand_tile
mov edi, eax
mov rsi, rbx
GO fx_at
1: RET
END

FN fx_at
mov edx, [rsi + FX_tint]
lea rcx, [rsi + FX_sound]
mov esi, [rsi + FX_spark]
GO fx_play
END

FN fx_play, rbx
mov rbx, rcx
xchg edi, esi
test edi, edi
jz 1f
call particle
1: mov rsi, rbx
cmp byte ptr [rsi], 0
je 3f
test r15, r15
jz 2f
call sound_world
RET
2: CALL_WITH send_text_world, raw_sound, str rsi
3: RET
END

FN fly_mine, rbx, rbp, r12
mov ebx, edi
mov ebp, esi
mov edi, edx
call tile_middle
mov r12, rax
call stand_tile
mov edi, eax
call tile_middle
SAY seen, item_fly, big 6, big rbx, big rbp, big r12, big rax, big -1
RET
END
