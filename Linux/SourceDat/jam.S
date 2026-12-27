#include "core.inc"
#include "button.inc"

.equ BALLOON_JAMMER, 4884
.equ JAM_WAIT, 5
.equ TILE_SILENT, 0x0200

STRUCT JAMTELL
F item, 2
F bit, 2
F on
F off
F tag
F about
ENDS

.macro JAMTELL item, bit, name
.short \item, JAM_\bit
LINK jam_\name\()_on
LINK jam_\name\()_off
LINK jam_\name\()_tag
LINK jam_\name\()_about
.endm

CONST
.balign 4
#include "tables/jamtells.inc"

ROOM jam_name, 256

FN tag_put
1: lodsb
stosb
test al, al
jnz 1b
dec rdi
RET
END

FN jam_row
AT rax, jamtells
AT rcx, jamtells_end
1: cmp [rax + JAMTELL_item], r12w
je 2f
add rax, JAMTELL_SIZE
cmp rax, rcx
jb 1b
stc
2: RET
END

FN jam_flip
cmp r12d, BALLOON_JAMMER
je 2f
call jams_count
call jam_row
jc 3f
lea rcx, [rax + JAMTELL_on]
test byte ptr [rbp + TILE_flags], TILE_ON
jnz 1f
add rcx, JAMTELL_off - JAMTELL_on
1: FOLLOW rcx
mov rsi, rax
HERALD
FX jam
RET
2: mov dword ptr [r14 + LIVE_jam_left], JAM_WAIT
call jams_count
FX jam
GO jam_warn
3: RET
END

FN jam_warn
AT rcx, jam_state_on
AT rax, jam_state_off
test dword ptr [r14 + LIVE_jam_next], JAM_BALLOON
cmovz rcx, rax
LINE jam_balloon_soon, str rcx, num [r14+LIVE_jam_left]
SAY world, overlay, str rax
SAY world, console, at line_text, big 0
HEAR world, beep
RET
END

FN jam_tick
AT rdi, jam_world
GO worlds_each
END

FN jam_world
cmp dword ptr [r14 + LIVE_jam_left], 0
je 2f
dec dword ptr [r14 + LIVE_jam_left]
jz 1f
GO jam_warn
1: mov eax, [r14 + LIVE_jam_next]
mov [r14 + LIVE_jams], eax
AT rsi, jam_balloon_on
AT rcx, jam_balloon_off
test eax, JAM_BALLOON
cmovz rsi, rcx
LINE
SAY world, overlay, str rax
SAY world, console, at line_text, big 0
HEAR world, switch2
2: RET
END

FN place_tags, rbx, rbp
AT rdi, jam_name
lea rsi, [r14 + PLACE_name]
call tag_put
AT rbx, jamtells
AT rbp, jamtells_end
1: movzx eax, word ptr [rbx + JAMTELL_bit]
test [r14 + LIVE_jams], eax
jz 2f
lea rcx, [rbx + JAMTELL_tag]
FOLLOW rcx
mov rsi, rax
call tag_put
2: add rbx, JAMTELL_SIZE
cmp rbx, rbp
jb 1b
AT rax, jam_name
RET
END

FN place_shown
lea rax, [r14 + PLACE_name]
AT rcx, jam_hidden_name
test dword ptr [r14 + LIVE_jams], JAM_SIGNAL
cmovnz rax, rcx
RET
END

FN switch_page, rbp, r12
lea rbp, [r14 + rbx * 8 + PLACE_tiles]
movzx r12d, word ptr [rbp]
AT rcx, jam_state_on
AT rax, jam_state_off
test byte ptr [rbp + TILE_flags], TILE_ON
cmovz rcx, rax
SHOW dlg_toggle, str rcx
call jam_row
jc 1f
lea rcx, [rax + JAMTELL_about]
FOLLOW rcx
SHOW dlg_toggle_about, str rax
1: movzx ecx, word ptr [rbp + TILE_flags]
mov eax, ecx
shr eax, 7
and eax, 1
shr ecx, 9
and ecx, 1
SHOW dlg_toggle_end, num rax, num rcx
RET
END

FN on_toggle, rbx, r13
mov ebx, edi
call tile_mine
jc 9f
xor r13d, r13d
CHECK checkbox_public, TILE_PUBLIC
CHECK checkbox_silence, TILE_SILENT
and word ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], ~(TILE_PUBLIC | TILE_SILENT) & 0xffff
or [r14 + rbx * 8 + PLACE_tiles + TILE_flags], r13w
mov edi, ebx
GO tile_saved
9: RET
END

FN switch_guest
movzx eax, byte ptr [r13 + ITEM_kind]
AT rcx, kinds
test byte ptr [rcx + rax], KIND_SWITCH
jz 1f
test byte ptr [rbp + TILE_flags], TILE_PUBLIC
jz 2f
call tile_react
mov edi, ebx
GO tile_send
1: call sky_kind
je 2f
SOUND sound_locked
RET
2: mov edi, ebx
GO build_refuse
END
