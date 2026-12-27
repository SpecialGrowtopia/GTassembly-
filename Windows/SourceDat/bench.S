#include "core.inc"

.equ FORGE, 3194
.equ ENGINE_HOT, 500
.equ CHARGER_TIME, 3600
.equ MINUTE, 60
.equ COMPACTOR, 2452
.equ BALLOONS, 3

CONST
.balign 2
dna_from: .short 3948, 3942, 3950, 3946, 4234, 0

FN feed_refuse
movzx eax, byte ptr [r13 + ITEM_kind]
cmp eax, IS_USED
je 1f
cmp eax, IS_PART
je 1f
cmp eax, IS_REMOTE
je 1f
cmp eax, IS_BACK
je 1f
cmp eax, IS_CLOTHES
jne 2f
cmp word ptr [r14 + rbx * 8 + PLACE_tiles], COMPACTOR
je 2f
1: stc
RET
2: GO feed_no
END

FN feed_no
BUBBLE
HEAR me, cant_place_tile
clc
RET
END

FN info_page
movzx ecx, word ptr [r14 + rbx * 8 + PLACE_tiles]
ITEM_ABOUT rcx
SHOW dlg_about, str rcx
SHOW dlg_shut
RET
END

FN grinder_page
SHOW dlg_grinder
RET
END

FN heat_page
mov edi, ebx
call forge_heat
SHOW dlg_heat, num rax
AT rsi, dlg_heat_forge
cmp word ptr [r14 + rbx * 8 + PLACE_tiles], FORGE
je 1f
AT rsi, dlg_heat_right
test word ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], TILE_FLIPPED
jz 1f
AT rsi, dlg_heat_left
1: SHOW
SHOW dlg_shut
RET
END

FN extractor_page, rbp
SHOW dlg_extractor
AT rbp, dna_from
1: movzx esi, word ptr [rbp]
add rbp, 2
test esi, esi
jz 2f
push rsi
push rsi
call bag_count
pop rcx
pop rcx
mov edx, 0
cmovc eax, edx
mov edx, ecx
ITEM_NAME rdx
SHOW dlg_have, str rdx, num rcx, num rax
jmp 1b
2: SHOW dlg_shut
RET
END

FN minutes
add eax, MINUTE - 1
xor edx, edx
mov ecx, MINUTE
div ecx
RET
END

FN charger_page
AT rsi, dlg_charger_none
cmp word ptr [r14 + rbx * 2 + PLACE_values], 0
je 1f
mov eax, [r14 + rbx * 4 + PLACE_stamps]
add eax, CHARGER_TIME
AT rsi, dlg_charger_done
sub eax, [rip + now_s]
jle 1f
call minutes
SHOW dlg_charger_left, num rax
jmp 2f
1: SHOW
2: SHOW dlg_shut
RET
END

FN prep_page
AT rsi, dlg_prep_none
test word ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], TILE_ON
jz 1f
AT rsi, dlg_prep_done
mov eax, [r14 + rbx * 4 + PLACE_stamps]
sub eax, [rip + now_s]
jle 1f
call minutes
SHOW dlg_prep_left, num rax
jmp 2f
1: SHOW
2: SHOW dlg_shut
RET
END

FN balloon_page
mov rax, [r15 + PLAYER_account]
SHOW dlg_balloon, num [rax+STAT_given+BALLOONS*4]
SHOW dlg_shut
RET
END

FN charger_extra
xor eax, eax
cmp [r14 + rbx * 2 + PLACE_values], ax
je 1f
mov eax, [rip + now_s]
sub eax, [r14 + rbx * 4 + PLACE_stamps]
mov ecx, CHARGER_TIME
cmp eax, ecx
cmova eax, ecx
1: stosd
RET
END
