#include "core.inc"
#include "feats.inc"
#include "button.inc"
#include "tables/table.inc"

.equ FORGE, 7008
.equ SHIP_FIRST, 6428
.equ SHIP_PARTS, 36
.equ SHIP_LAST, 6516
.equ STAR_TOOL, 6518
.equ STAR_TOOLS, 12
.equ STAR_FUEL, 6416
.equ BUCK, 6418
.equ FUEL_MOST, 100
.equ FUEL_EVERY, 600
.equ STAR_FULL, 100 << 16 | 100 << 8 | 100
.equ STAR_STEPS, 4
.equ FORGE_COST, 20
.equ SCANNER, 6942
.equ STAR_LOG, 9092
.equ PART_LUCK, 6
.equ CADET_BOX, 12044
.equ OFFICER_BOX, 12046
.equ PROTO_FINAL, 20

CONST
#include "tables/stars.inc"
.balign 4
star_events:
.irp n, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11
LINK star_event_\n
.endr
sector_names:
.irp n, 0, 1, 2, 3, 4, 5, 6
LINK sector_\n
.endr
star_sides: .byte 0, 0, 0, 1, 1, 1, 0, 0, 2, 2, 2, 0
.balign 2
star_suits: .short 6346, 6348, 6344

ROOM ship_best, 24
ROOM forge_rows, 8*STAR_TOOLS

FN wears
mov rcx, [r15 + PLAYER_account]
lea rcx, [rcx + ACCOUNT_profile + PROFILE_clothes]
mov edx, 10
1: cmp [rcx], ax
je 2f
add rcx, 2
dec edx
jnz 1b
stc
2: RET
END

FN ship_read, rbx, rbp
AT rdi, ship_best
push rdi
xor eax, eax
mov ecx, 6
rep stosd
pop rdi
xor ebx, ebx
AT rbp, star_ratings
1: movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
sub eax, SHIP_FIRST
cmp eax, SHIP_LAST - SHIP_FIRST
ja 4f
shr eax, 1
xor edx, edx
mov ecx, 9
div ecx
lea esi, [rax + rax * 2]
mov eax, edx
xor edx, edx
mov ecx, 3
div ecx
cmp esi, 12
jae 2f
add esi, edx
movzx edx, word ptr [rbp + rsi * 2]
jmp 3f
2: add eax, 3
inc edx
3: cmp [rdi + rax * 4], edx
jae 4f
mov [rdi + rax * 4], edx
4: inc ebx
cmp ebx, [r14 + PLACE_count]
jb 1b
mov eax, [rdi]
mov ecx, [rdi + 4]
mov edx, [rdi + 8]
test eax, eax
jz 5f
test ecx, ecx
jz 5f
test edx, edx
jz 5f
add eax, ecx
add eax, edx
RET
5: xor eax, eax
RET
END

FN fuel_now
mov rcx, [r15 + PLAYER_account]
mov eax, [rip + now_s]
sub eax, [rcx + STAT_star_at]
xor edx, edx
mov esi, FUEL_EVERY
div esi
test eax, eax
jz 1f
mov esi, [rip + now_s]
sub esi, edx
mov [rcx + STAT_star_at], esi
add eax, [rcx + STAT_star_fuel]
mov edx, FUEL_MOST
cmp eax, edx
cmova eax, edx
mov [rcx + STAT_star_fuel], eax
TOUCH rcx
1: mov rcx, [r15 + PLAYER_account]
mov eax, [rcx + STAT_star_fuel]
RET
END

FN star_luck, rbx, rbp
mov ebx, edi
call ship_read
mov ebp, eax
movzx ecx, byte ptr [r15 + PLAYER_star_sector]
AT rdx, sectors
movzx ecx, word ptr [rdx + rcx * 8 - 8]
xor edx, edx
imul eax, eax, 20
div ecx
mov ecx, 40
cmp eax, ecx
cmova eax, ecx
lea ebp, [rax + 40]
AT rdx, ship_best
mov eax, [rdx + rbx * 4 + 12]
lea eax, [rax + rax * 4]
add ebp, eax
AT rdx, star_suits
movzx eax, word ptr [rdx + rbx * 2]
call wears
jc 1f
add ebp, 5
1: mov eax, SCANNER
call wears
jc 2f
add ebp, 5
2: mov eax, 95
cmp ebp, eax
cmovb eax, ebp
RET
END

FN star_page, rbx, r12, r13
movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
sub eax, SHIP_FIRST
cmp eax, SHIP_PARTS * 2
jae 5f
shr eax, 1
xor edx, edx
mov ecx, 9
div ecx
cmp edx, 3
jb 1f
cmp edx, 6
jae 5f
call fuel_now
mov ebx, eax
mov esi, STAR_FUEL
call bag_count
mov ecx, 0
cmovc eax, ecx
SHOW dlg_star_fuel, num rbx, num rax
RET
5: call ship_read
AT rdx, ship_best
mov rcx, [r15 + PLAYER_account]
SHOW dlg_star_view, num rax, num [rdx+12], num [rdx+16], num [rdx+20], num [rcx+STAT_star_won]
RET
1: cmp byte ptr [r15 + PLAYER_star_sector], 0
jne 3f
call ship_read
mov r12d, eax
call fuel_now
SHOW dlg_star_helm, num r12, num rax
xor r13d, r13d
2: mov eax, r13d
call sector_name
AT rcx, sectors
movzx ecx, word ptr [rcx + r13 * 8]
SHOW dlg_star_sector, num r13, str rax, num rcx
inc r13d
cmp r13d, sectors_rows
jb 2b
SHOW dlg_star_end
RET
3: movzx eax, byte ptr [r15 + PLAYER_star_sector]
mov ecx, eax
dec eax
call sector_name
movzx ecx, byte ptr [r15 + PLAYER_star_sector]
add ecx, STAR_STEPS
movzx edx, byte ptr [r15 + PLAYER_star_step]
movzx esi, byte ptr [r15 + PLAYER_star_left]
movzx edi, byte ptr [r15 + PLAYER_star_left + 1]
movzx r8d, byte ptr [r15 + PLAYER_star_left + 2]
SHOW dlg_star_trip, str rax, num rdx, num rcx, num rsi, num rdi, num r8
movzx r13d, byte ptr [r15 + PLAYER_star_event]
AT rcx, star_sides
movzx edi, byte ptr [rcx + r13]
call star_luck
mov r12d, eax
lea esi, [r13 * 2 + STAR_TOOL]
call bag_count
mov ecx, 0
cmovc eax, ecx
mov edx, eax
AT rcx, star_events
lea rcx, [rcx + r13 * 4]
FOLLOW rcx
lea ecx, [r13 * 2 + STAR_TOOL]
ITEM_NAME rcx
SHOW dlg_star_event, str rax, str rcx, num rdx, num r12
RET
END

FN sector_name
AT rcx, sector_names
lea rcx, [rcx + rax * 4]
FOLLOW rcx
RET
END

FN star_next
mov edi, STAR_TOOLS
call dice
mov [r15 + PLAYER_star_event], al
RET
END

FN on_star, rbx, rbp, r12, r13
mov ebx, edi
KEY button
jc 9f
movzx ebp, byte ptr [rax]
mov r12b, [rax + 1]
mov r13, [r15 + PLAYER_account]
cmp ebp, 'l'
jne 1f
call fuel_now
mov esi, STAR_FUEL
mov ebp, FUEL_MOST
sub ebp, eax
call bag_count
jc 9f
cmp eax, ebp
cmova eax, ebp
mov ebp, eax
mov esi, eax
neg esi
jz 8f
mov edi, STAR_FUEL
call bag_change
jc 9f
add [r13 + STAT_star_fuel], ebp
jmp 7f
1: cmp ebp, 's'
jne 2f
cmp byte ptr [r15 + PLAYER_star_sector], 0
jne 8f
movzx r12d, r12b
sub r12d, '0'
cmp r12d, sectors_rows
jae 9f
call ship_read
AT rcx, sectors
cmp ax, [rcx + r12 * 8]
jb 5f
call fuel_now
mov ecx, [r13 + STAT_star_owed]
sub eax, ecx
jb 6f
mov [r13 + STAT_star_fuel], eax
AT rcx, sectors
movzx eax, word ptr [rcx + r12 * 8 + 2]
mov [r13 + STAT_star_owed], eax
inc r12d
mov dword ptr [r15 + PLAYER_star_left], STAR_FULL
mov [r15 + PLAYER_star_sector], r12b
mov byte ptr [r15 + PLAYER_star_step], 1
call star_next
jmp 7f
5: BUBBLE star_weak
RET
6: BUBBLE star_dry, num rcx, num [r13+STAT_star_fuel]
RET
2: cmp byte ptr [r15 + PLAYER_star_sector], 0
je 8f
movzx r12d, byte ptr [r15 + PLAYER_star_event]
cmp ebp, 't'
jne 3f
mov eax, STAR_LOG
call wears
jc 4f
mov edi, 10
call dice
test eax, eax
jnz 4f
lea esi, [r12 * 2 + STAR_TOOL]
call bag_count
jc 9f
jmp 10f
4: lea edi, [r12 * 2 + STAR_TOOL]
or esi, -1
call bag_change
jc 9f
10: TELL star_good
jmp 11f
3: cmp ebp, 'r'
jne 9f
AT rcx, star_sides
movzx r12d, byte ptr [rcx + r12]
mov edi, r12d
call star_luck
mov ebp, eax
mov edi, 100
call dice
cmp eax, ebp
jb 10b
mov edi, 31
call dice
add eax, 20
sub [r15 + r12 + PLAYER_star_left], al
ja 12f
mov byte ptr [r15 + PLAYER_star_sector], 0
TELL star_lost, num [r13+STAT_star_owed]
jmp 7f
12: TELL star_bad, num rax
11: movzx eax, byte ptr [r15 + PLAYER_star_step]
inc eax
mov [r15 + PLAYER_star_step], al
movzx ecx, byte ptr [r15 + PLAYER_star_sector]
add ecx, STAR_STEPS
cmp eax, ecx
ja 13f
call star_next
jmp 7f
13: call star_win
7: TOUCH r13
call keep_now
8: mov edi, ebx
GO tile_wrench
9: RET
END

FN star_win, rbx, rbp
movzx ebx, byte ptr [r15 + PLAYER_star_sector]
mov byte ptr [r15 + PLAYER_star_sector], 0
mov rcx, [r15 + PLAYER_account]
and dword ptr [rcx + STAT_star_owed], 0
inc dword ptr [rcx + STAT_star_won]
AT rcx, sectors
movzx ebp, word ptr [rcx + rbx * 8 - 4]
TELL star_done, num rbp
FEAT F_STAR, 1, ebx
mov edi, BUCK
mov esi, ebp
call bag_give
mov edi, STAR_TOOLS
call dice
lea edi, [rax * 2 + STAR_TOOL]
mov esi, 1
call bag_give
cmp word ptr [r14 + PLACE_head + WORLDHEAD_blast], PROTOSTAR
jne 2f
mov rcx, [r15 + PLAYER_account]
mov eax, [rcx + STAT_proto_won]
inc eax
mov [rcx + STAT_proto_won], eax
mov ebp, eax
xor edx, edx
mov ecx, PROTO_FINAL
div ecx
mov edi, CADET_BOX
mov eax, OFFICER_BOX
test edx, edx
cmovz edi, eax
push rdi
mov esi, 1
call bag_give
pop rdi
ITEM_NAME rdi
TELL star_crate, str rdi, num rbp
2: mov edi, PART_LUCK
call dice
test eax, eax
jnz 1f
mov edi, 9
call dice
lea ecx, [rbx - 1]
shr ecx, 1
lea ecx, [rcx + rcx * 8]
add eax, ecx
lea edi, [rax * 2 + SHIP_FIRST]
mov esi, 1
GO bag_give
1: RET
END

FN forge_page, rbp, r12
SHOW dlg_forge
xor ebp, ebp
xor r12d, r12d
1: lea esi, [rbp * 2 + STAR_TOOL]
call bag_count
jc 2f
cmp eax, FORGE_COST
jb 2f
lea ecx, [rbp * 2 + STAR_TOOL]
mov edx, ecx
ITEM_NAME rcx
SHOW dlg_forge_row, num rbp, str rcx, num rax
inc r12d
2: inc ebp
cmp ebp, STAR_TOOLS
jb 1b
test r12d, r12d
jnz 3f
SHOW dlg_forge_none
3: SHOW dlg_forge_end
RET
END

FN on_forge, rbx
mov ebx, edi
cmp word ptr [r14 + rbx * 8 + PLACE_tiles], FORGE
jne 9f
KEYNUM button
jc 9f
cmp eax, STAR_TOOLS
jae 9f
AT rsi, forge_rows
xor ecx, ecx
1: lea edx, [rcx * 2 + STAR_TOOL]
mov [rsi + rcx * 8], edx
mov dword ptr [rsi + rcx * 8 + 4], 1
inc ecx
cmp ecx, STAR_TOOLS
jb 1b
mov dword ptr [rsi + rax * 8 + 4], -FORGE_COST
mov edx, STAR_TOOLS
call bag_plan
jc 8f
call bag_take
AT rsi, forge_rows
mov edx, STAR_TOOLS
call changes_tell
call keep_now
FX swapped
mov edi, ebx
GO tile_wrench
8: AT rsi, sale_short
GO feed_no
9: RET
END
