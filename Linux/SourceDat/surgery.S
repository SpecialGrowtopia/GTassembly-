#include "core.inc"
#include "feats.inc"
#include "button.inc"
#include "drop.inc"
#include "tables/table.inc"

STRUCT SURG
F place, 8
F patient, 8
F ill, 8
F text, 8
F event, 8
F patient_id
F tile
F robot
F pulse
F sleep
F temp
F fever
F dirt
F blur
F bleed
F broken
F shattered
F cuts
F need
F trait
F known
F heart
F moves
F failed
F tool
ENDS

STRUCT ILL
F name
F sign
F found
F prize, 2
F temp, 2
F pulse, 1
F fever, 1
F dirt, 1
F blur, 1
F bleed, 1
F broken, 1
F shattered, 1
F cuts, 1
F flags, 1
F event, 1
F spare, 2
ENDS

.if SURG_SIZE > OP_ROOM
.error "a surgery does not fit in PLAYER"
.endif

.equ K_SCAN, 1
.equ K_LAB, 2
.equ K_ILL, 4
.equ K_FOUND, 8
.equ K_FIXED, 16
.equ K_BLED, 32
.equ K_VICIOUS, 64
.equ K_CRUEL, 128
.equ ILL_LAB, 1
.equ ILL_NOFIX, 2
.equ ILL_OPEN, 4
.equ TOUGH, 1
.equ RESIST, 2
.equ FILTHY, 3
.equ HYPER, 4
.equ HEMO, 5
.equ E_HEART, 1
.equ E_FAT, 2
.equ E_CHAOS, 3
.equ E_BURST, 4
.equ E_WORMS, 5
.equ E_HOWL, 6
.equ E_ECTO, 7
.equ E_GUTS, 8
.equ T_CUT, 4
.equ T_FIX, 7
.equ T_PIN, 12
.equ TOOLS, 14
.equ TOOL_SIZE, 20
.equ GIVE_UP, 15
.equ BLIND, 20
.equ FOUL, 10
.equ COLD, 9860
.equ CURED, 10040
.equ BOILED, 11000
.equ FEVER_STEP, 6
.equ FEVER_MOST, 26
.equ FEVER_LEAST, -34
.equ CURE, 8
.equ CURE_RESIST, 4
.equ PULSE_MOST, 40
.equ HEART_WAIT, 2
.equ HEART_ODDS, 60
.equ EVENT_ODDS, 8
.equ HEALTHY_ILLS, 18
.equ TRAIN_ILLS, 9
.equ ACTIVITY_ILLS, 18
.equ VIAL_ILLS, 23
.equ BROKEN_HEART, 21
.equ SURGE, 4296
.equ TRAINE, 8558
.equ BED, 1256
.equ SICKBAY, 6426
.equ TABLE_BED, 14662
.equ CHEESE, 9084
.equ AXE, 8554
.equ AXE_ODDS, 200
.equ AXE_BREAKS, 5
.equ SKILL_MOST, 100
.equ TRAIN_MOST, 20
.equ MALPRACTICE, 3600
.equ RECOVERY, 14400
.equ RECOVERY_ILL, 3600
.equ MALADY_TIME, 43200
.equ VIALS, 8538
.equ BRIEFS, 3172
.equ VACCINE, 8536
.equ VACCINE_DROP, 8534
.equ NURSE_BOT, 9068
.equ CADUCEUS, 4298
.equ INSTRUMENT_PULL, 1296
.equ REACH_OP, 10
.equ OP_XP, 40
.equ OP_GEMS, 250
.equ PATIENT_GEMS, 100
.equ CATCH_ODDS, 50

CONST
#include "tables/ills.inc"
.if ills_end - ills - ILLS * ILL_SIZE
.error "surgery.S"
.endif
.balign 2
steady: .short 3130, 6252, 9068, 0
steady_food: .short 6912, 5114, 0
healers: .short 8954, 13168, 0
blings: .short 8442, 8550, 8444, 8446, 8450, 8448

ROOM op_found, 4

FN band
1: cmp edi, [rsi]
jge 2f
add rsi, 8
jmp 1b
2: lea rcx, [rsi + 4]
FOLLOW rcx
RET
END

FN wears_any, rbx
mov rbx, rdi
1: movzx edi, word ptr [rbx]
add rbx, 2
test edi, edi
stc
jz 2f
call wearing
jc 1b
2: RET
END

FN ill_of
mov eax, [rdi + STAT_malady_end]
cmp [rip + now_s], eax
cmc
jc 1f
mov eax, [rdi + STAT_malady]
cmp eax, 1
1: RET
END

FN ill_mine
push rdi
push rdi
mov rdi, [r15 + PLAYER_account]
call ill_of
pop rdi
pop rdi
jc 1f
movzx eax, al
cmp eax, edi
je 1f
stc
1: RET
END

FN ill_row
dec edi
imul eax, edi, ILL_SIZE
AT rcx, ills
add rax, rcx
RET
END

FN ill_name
call ill_row
mov rcx, rax
FOLLOW rcx
RET
END

FN ill_set
mov rcx, [r15 + PLAYER_account]
shl esi, 8
or esi, edi
mov [rcx + STAT_malady], esi
mov eax, [rip + now_s]
add eax, MALADY_TIME
mov [rcx + STAT_malady_end], eax
TOUCH rcx
push rsi
push rsi
call ill_name
pop rcx
pop rcx
AT rsi, ill_caught
AT rdx, ill_vicious
cmp ecx, 256
cmovae rsi, rdx
TELL , str rax
RET
END

FN ill_catch, rbx
mov ebx, edi
mov edi, esi
call dice
test eax, eax
jnz 1f
mov rdi, [r15 + PLAYER_account]
call ill_of
jnc 1f
mov edi, ebx
xor esi, esi
GO ill_set
1: RET
END

FN use_vial, rbp
mov edi, ebx
call other_at
jc 9f
mov rbp, rax
mov rdi, [rbp + PLAYER_account]
call ill_of
jnc 8f
HERALD ill_given, str [rbp + PLAYER_name]
mov edi, 10
call dice
xor esi, esi
cmp eax, 1
adc esi, 0
lea edi, [r12 - VIALS]
shr edi, 1
add edi, VIAL_ILLS + 1
push r15
mov r15, rbp
call ill_set
pop r15
clc
RET
8: BUBBLE ill_already, str [rbp + PLAYER_name]
stc
9: RET
END

FN use_check, rbp
call who_at
jc 9f
mov rbp, rax
mov rdi, [rbp + PLAYER_account]
call ill_of
jc 8f
movzx edi, al
call ill_name
BUBBLE ill_check, str [rbp + PLAYER_name], str rax
clc
RET
8: BUBBLE ill_healthy, str [rbp + PLAYER_name]
stc
9: RET
END

FN op_button
mov rax, [r15 + PLAYER_account]
mov eax, [rax + STAT_surgeon]
cmp rbx, r15
je 1f
mov rdi, rbx
call bed_of
jc 2f
SHOW dlg_op_offer
RET
1: test eax, eax
jz 2f
SHOW dlg_op_skill, num rax
2: RET
END

FN bed_of
push r15
mov r15, rdi
call stand_tile
pop r15
movzx ecx, word ptr [r14 + rax * 8 + PLACE_tiles]
cmp ecx, BED
je 1f
cmp ecx, SICKBAY
je 1f
cmp ecx, TABLE_BED
je 1f
stc
1: RET
END

FN op_on_player, rbx, rbp
mov rbp, rdi
call bed_of
jc 8f
mov ebx, eax
mov esi, 3
call tile_far_by
jc 9f
xor edi, edi
mov rsi, rbp
mov edx, ebx
GO op_begin
8: BUBBLE op_no_bed
9: RET
END

FN robot_page
mov rax, [r15 + PLAYER_account]
mov eax, [rax + STAT_surgeon]
SHOW dlg_op_skill, num rax
SHOW dlg_op_robot
RET
END

FN on_robot, rbx
mov ebx, edi
KEYNUM button
jc 9f
call tile_mine
jc 9f
movzx edi, word ptr [r14 + rbx * 8 + PLACE_tiles]
cmp edi, SURGE
je 1f
cmp edi, TRAINE
jne 9f
1: xor esi, esi
mov edx, ebx
GO op_begin
9: RET
END

FN op_valid
cmp [rbx + SURG_place], r14
jne 9f
mov ecx, [rbx + SURG_robot]
jrcxz 1f
mov eax, [rbx + SURG_tile]
cmp [r14 + rax * 8 + PLACE_tiles], cx
jne 9f
RET
1: mov rax, [rbx + SURG_patient]
mov rcx, [rax + PLAYER_account]
jrcxz 9f
mov edx, [rbx + SURG_patient_id]
cmp [rcx + ACCOUNT_id], edx
jne 9f
mov ecx, [rax + PLAYER_index]
bt [r14 + LIVE_present], rcx
cmc
RET
9: stc
RET
END

FN op_taken, rbx
mov rbx, r15
and dword ptr [rip + op_found], 0
EACH qword ptr [r14 + LIVE_present]
cmp r15, rbx
je 1f
cmp [r15 + PLAYER_op + SURG_place], r14
jne 1f
cmp [r15 + PLAYER_op + SURG_patient], r13
jne 1f
test r13, r13
jnz 2f
cmp [r15 + PLAYER_op + SURG_tile], ebp
jne 1f
2: mov byte ptr [rip + op_found], 1
1: ENDEACH
cmp dword ptr [rip + op_found], 1
cmc
RET
END

FN op_barred_now, rbx
mov rbx, [r15 + PLAYER_account]
mov eax, [rbx + STAT_malpractice]
sub eax, [rip + now_s]
jbe 8f
push rax
push rax
mov edi, BRIEFS
call wearing
pop rax
pop rax
jc 1f
mov edi, BRIEFS
or esi, -1
call bag_change
jc 8f
and dword ptr [rbx + STAT_malpractice], 0
TOUCH rbx
BUBBLE op_briefs
8: clc
RET
1: add eax, 59
xor edx, edx
mov ecx, 60
div ecx
AT rsi, op_barred
AT rcx, op_barred_robot
test r12d, r12d
cmovnz rsi, rcx
BUBBLE , num rax
stc
RET
END

FN op_begin, rbx, rbp, r12, r13
mov r12d, edi
mov r13, rsi
mov ebp, edx
lea rbx, [r15 + PLAYER_op]
cmp qword ptr [rbx + SURG_place], 0
je 2f
call op_valid
jc 1f
cmp [rbx + SURG_patient], r13
jne 6f
cmp [rbx + SURG_tile], ebp
jne 6f
GO op_show
6: BUBBLE op_other
9: RET
1: and qword ptr [rbx + SURG_place], 0
2: call op_barred_now
jc 9b
call op_taken
jnc 3f
BUBBLE op_busy
RET
3: test r13, r13
jz 4f
mov rax, [r13 + PLAYER_account]
mov eax, [rax + STAT_recovery]
cmp eax, [rip + now_s]
jbe 4f
BUBBLE op_resting
RET
4: mov rdi, rbx
mov ecx, SURG_SIZE / 4
xor eax, eax
rep stosd
mov [rbx + SURG_place], r14
mov [rbx + SURG_patient], r13
mov [rbx + SURG_tile], ebp
mov [rbx + SURG_robot], r12d
AT rax, op_ready
mov [rbx + SURG_text], rax
mov edi, HEALTHY_ILLS
test r13, r13
jz 5f
mov rdi, [r13 + PLAYER_account]
mov eax, [rdi + ACCOUNT_id]
mov [rbx + SURG_patient_id], eax
call ill_of
mov edi, HEALTHY_ILLS
jc 5f
movzx r13d, al
test ah, 1
jz 7f
or dword ptr [rbx + SURG_known], K_CRUEL
mov edi, VACCINE
call wearing
jnc 1f
or dword ptr [rbx + SURG_known], K_VICIOUS
jmp 7f
1: mov edi, VACCINE
or esi, -1
call bag_change
jmp 7f
5: cmp r12d, TRAINE
mov eax, TRAIN_ILLS
cmove edi, eax
call dice
lea r13d, [rax + 1]
7: mov edi, r13d
call ill_row
mov rbp, rax
mov [rbx + SURG_ill], rax
.irp field, pulse, fever, dirt, blur, bleed, broken, shattered
movzx ecx, byte ptr [rax + ILL_\field]
mov [rbx + SURG_\field], ecx
.endr
movzx ecx, word ptr [rax + ILL_temp]
mov [rbx + SURG_temp], ecx
movzx ecx, byte ptr [rax + ILL_cuts]
mov [rbx + SURG_need], ecx
test byte ptr [rax + ILL_flags], ILL_OPEN
jz 1f
or dword ptr [rbx + SURG_known], K_ILL
1: cmp r12d, TRAINE
je 3f
mov edi, 25
call dice
cmp eax, HEMO
jae 3f
inc eax
mov [rbx + SURG_trait], eax
cmp eax, TOUGH
jne 3f
mov ecx, 2
cmp [rbx + SURG_need], ecx
jae 3f
mov [rbx + SURG_need], ecx
3: GO op_show
END

FN op_offer, rbp, r12, r13
mov ebp, 1 << 1
cmp dword ptr [rbx + SURG_blur], BLIND
jge 5f
or ebp, 1 << 2 | 1 << 3 | 1 << 4 | 1 << 6
cmp dword ptr [rbx + SURG_heart], 0
je 1f
or ebp, 1 << 0
1: mov ecx, [rbx + SURG_known]
mov edx, [rbx + SURG_cuts]
xor eax, eax
cmp dword ptr [rbx + SURG_trait], TOUGH
jne 2f
cmp edx, 2
setb al
2: mov esi, 1 << 8
mov edi, 1 << 9
test ecx, K_LAB
cmovnz esi, edi
or ebp, esi
mov esi, 1 << 10
xor edi, edi
test ecx, K_BLED
cmovz esi, edi
or ebp, esi
test edx, edx
jz 3f
or ebp, 1 << 13
3: test ecx, K_SCAN
jnz 4f
or ebp, 1 << 5
jmp 6f
4: or ebp, 1 << 11
test edx, edx
jz 6f
or ebp, 1 << T_PIN
6: and ecx, K_FOUND | K_FIXED
cmp ecx, K_FOUND
jne 7f
or ebp, 1 << T_FIX
7: test eax, eax
jz 5f
and ebp, ~(1 << T_FIX | 1 << 11 | 1 << 13)
5: cmp dword ptr [rbx + SURG_robot], TRAINE
je 9f
AT r12, instruments
xor r13d, r13d
8: mov esi, [r12]
add r12, TOOL_SIZE
cmp r13d, T_FIX
je 1f
call bag_count
jnc 1f
btr ebp, r13d
1: inc r13d
cmp r13d, TOOLS
jb 8b
9: mov eax, ebp
RET
END

FN op_show, rbx, rbp, r12, r13
lea rbx, [r15 + PLAYER_op]
call page_begin
mov r12, [rbx + SURG_ill]
mov ebp, [rbx + SURG_known]
mov eax, [rbx + SURG_robot]
test eax, eax
jz 1f
ITEM_NAME rax
jmp 2f
1: mov rax, [rbx + SURG_patient]
mov rax, [rax + PLAYER_name]
2: SHOW dlg_op_head, str rax
test ebp, K_SCAN | K_LAB
jz 3f
mov ecx, [rbx + SURG_trait]
jrcxz 3f
AT rdx, traits
lea rcx, [rdx + rcx * 4 - 4]
FOLLOW rcx
SHOW dlg_op_warn, str rax
3: AT rax, op_unknown
test ebp, K_ILL
jz 5f
AT rax, op_done
test ebp, K_FIXED
jnz 5f
lea rcx, [r12 + ILL_found]
lea rdx, [r12 + ILL_sign]
test ebp, K_FOUND
cmovz rcx, rdx
FOLLOW rcx
SHOW dlg_op_warn, str rax
jmp 6f
5: SHOW dlg_op_line, str rax
6: mov edi, [rbx + SURG_pulse]
AT rsi, op_pulses
call band
mov r13, rax
call op_status
SHOW dlg_op_state, str r13, str rax
mov edi, [rbx + SURG_dirt]
AT rsi, op_sites
call band
mov r13, rax
mov edi, [rbx + SURG_temp]
AT rsi, op_heats
call band
mov r8, rax
mov eax, [rbx + SURG_temp]
xor edx, edx
mov ecx, 100
div ecx
mov r9d, eax
mov eax, edx
xor edx, edx
mov ecx, 10
div ecx
push rdx
push rdx
SHOW dlg_op_temp, str r8, num r9, num rax
pop rax
pop rax
test eax, eax
jz 1f
SHOW dlg_op_digit, num rax
1: SHOW dlg_op_site, str r13
mov edi, [rbx + SURG_blur]
AT rsi, op_sights
call op_band_line
mov eax, [rbx + SURG_cuts]
AT rcx, op_cuts_ok
AT rdx, op_cuts_no
cmp eax, [rbx + SURG_need]
cmovl rcx, rdx
SHOW dlg_op_cuts, str rcx, num rax
test ebp, K_SCAN
jz 7f
mov eax, [rbx + SURG_broken]
mov ecx, [rbx + SURG_shattered]
mov edx, eax
or edx, ecx
jz 7f
SHOW dlg_op_bones, num rax, num rcx
7: SHOW dlg_op_close
mov edi, [rbx + SURG_bleed]
AT rsi, op_losss
call op_band_line
mov edi, [rbx + SURG_fever]
AT rsi, op_burns
call op_band_line
SHOW dlg_op_open
mov eax, [rbx + SURG_failed]
test eax, eax
jz 8f
SHOW dlg_op_fail, num rax
8: mov rcx, r12
FOLLOW rcx
mov rsi, [rbx + SURG_text]
SHOW , str rax
AT rax, op_ok_scan
cmp [rbx + SURG_text], rax
jne 1f
mov eax, [rbx + SURG_broken]
mov ecx, [rbx + SURG_shattered]
mov edx, eax
or edx, ecx
jz 1f
SHOW dlg_op_found, num rax, num rcx
1: SHOW dlg_op_close
mov rax, [rbx + SURG_event]
test rax, rax
jz 2f
SHOW dlg_op_line, str rax
2: call op_offer
mov r13d, eax
SHOW dlg_op_row
AT r12, instruments
xor ebp, ebp
3: bt r13d, ebp
jnc 6f
cmp ebp, T_FIX
je 5f
mov esi, [r12]
call bag_count
mov ecx, 0
cmovc eax, ecx
mov ecx, [r12]
lea edx, [rbp + 1]
SHOW dlg_op_tool, num rdx, num rcx, num rax
jmp 7f
5: SHOW dlg_op_glove
jmp 7f
6: SHOW dlg_op_tray
7: add r12, TOOL_SIZE
cmp ebp, T_FIX
jne 8f
SHOW dlg_op_break
8: inc ebp
cmp ebp, TOOLS
jb 3b
SHOW dlg_op_tray
SHOW dlg_op_break
mov eax, [rbx + SURG_moves]
SHOW dlg_op_end, num rax
GO page_send
END

FN op_band_line
call band
cmp byte ptr [rax], 0
je 1f
SHOW dlg_op_line, str rax
1: RET
END

FN op_status
AT rax, op_stopped
cmp dword ptr [rbx + SURG_heart], 0
jne 9f
mov ecx, [rbx + SURG_sleep]
cmp dword ptr [rbx + SURG_trait], HYPER
jne 1f
add ecx, ecx
1: AT rax, op_coma
cmp ecx, 13
jae 9f
AT rax, op_out
cmp ecx, 2
ja 9f
AT rax, op_coming
test ecx, ecx
jnz 9f
AT rax, op_awake
AT rdx, op_awake_bad
test dword ptr [rbx + SURG_known], K_ILL
jz 9f
cmp dword ptr [rbx + SURG_need], 0
cmovne rax, rdx
9: RET
END

FN op_rate, rbp, r12
mov r12d, edi
xor eax, eax
cmp dword ptr [rbx + SURG_robot], TRAINE
je 9f
mov rax, [r15 + PLAYER_account]
imul eax, [rax + STAT_surgeon], 15
xor edx, edx
mov ecx, 100
div ecx
mov ebp, 20
sub ebp, eax
AT rdi, steady
call wears_any
jnc 1f
mov edi, 6912
call buff_has
jnc 1f
mov edi, 5114
call buff_has
jc 2f
1: shr ebp, 1
2: mov edi, BROKEN_HEART
call ill_mine
jc 3f
mov eax, ebp
shr eax, 1
add ebp, eax
3: mov eax, [rbx + SURG_blur]
mov ecx, BLIND
cmp eax, ecx
cmova eax, ecx
imul eax, eax
add eax, 100
imul eax, ebp
xor edx, edx
mov ecx, 100
div ecx
cmp r12d, T_PIN
jne 4f
mov rcx, [rbx + SURG_ill]
cmp byte ptr [rcx + ILL_event], E_ECTO
jne 4f
add eax, eax
4: mov ecx, 75
cmp eax, ecx
cmova eax, ecx
9: RET
END

FN on_surgery, rbx, rbp, r12, r13
lea rbx, [r15 + PLAYER_op]
cmp qword ptr [rbx + SURG_place], 0
je 9f
call op_valid
jc 7f
push rbx
push rbx
mov ebx, [rbx + SURG_tile]
mov esi, REACH_OP
call tile_far_by
pop rbx
pop rbx
AT rax, op_dead_left
jc 6f
KEYNUM button
mov ebp, GIVE_UP
jc 1f
mov ebp, eax
1: KEYNUM steps
jc 8f
cmp eax, [rbx + SURG_moves]
jne 8f
AT rax, op_dead_gave
cmp ebp, GIVE_UP
je 6f
dec ebp
cmp ebp, TOOLS
jae 8f
call op_offer
bt eax, ebp
jnc 8f
imul eax, ebp, TOOL_SIZE
AT r12, instruments
add r12, rax
cmp ebp, T_FIX
je 2f
cmp dword ptr [rbx + SURG_robot], TRAINE
je 2f
mov edi, NURSE_BOT
call wearing
jc 1f
mov edi, 10
call dice
test eax, eax
jz 2f
1: mov edi, [r12]
or esi, -1
call bag_change
jc 8f
2: inc dword ptr [rbx + SURG_moves]
and qword ptr [rbx + SURG_event], 0
and dword ptr [rbx + SURG_failed], 0
mov [rbx + SURG_tool], ebp
mov edi, ebp
call op_rate
mov r13d, eax
mov edi, 100
call dice
cmp eax, r13d
jae 3f
mov [rbx + SURG_failed], r13d
lea rcx, [r12 + 12]
FOLLOW rcx
mov [rbx + SURG_text], rax
movzx eax, byte ptr [r12 + 16]
add [rbx + SURG_blur], eax
movzx eax, byte ptr [r12 + 17]
add [rbx + SURG_dirt], eax
movzx eax, byte ptr [r12 + 18]
add [rbx + SURG_bleed], eax
movzx eax, byte ptr [r12 + 19]
add [rbx + SURG_fever], eax
cmp ebp, T_CUT
jne 1f
call op_do_cut
jc 6f
jmp 5f
1: cmp ebp, T_PIN
jne 5f
mov rcx, [rbx + SURG_ill]
cmp byte ptr [rcx + ILL_event], E_ECTO
jne 5f
inc dword ptr [rbx + SURG_shattered]
AT rax, op_pin_ghost
jmp 4f
3: lea rcx, [r12 + 8]
FOLLOW rcx
mov [rbx + SURG_text], rax
lea rcx, [r12 + 4]
FOLLOW rcx
call rax
jc 6f
test rax, rax
jz 5f
4: mov [rbx + SURG_text], rax
5: call op_pass
jc 6f
call op_cured
jc 8f
GO op_win
6: mov rdi, rax
GO op_lose
7: mov eax, [rbx + SURG_robot]
AT rdi, op_dead_robot
cmp [rbx + SURG_place], r14
jne 1f
test eax, eax
jnz 2f
1: and qword ptr [rbx + SURG_place], 0
BUBBLE op_gone
RET
2: GO op_lose
8: call op_show
9: RET
END

FN op_do_shock
and dword ptr [rbx + SURG_heart], 0
xor eax, eax
RET
END

FN op_do_sponge
AT rax, op_sponge_waste
cmp dword ptr [rbx + SURG_blur], 0
je 1f
and dword ptr [rbx + SURG_blur], 0
xor eax, eax
1: RET
END

FN op_do_sleep
mov ecx, 9
mov edx, 15
cmp dword ptr [rbx + SURG_trait], HYPER
jne 1f
mov ecx, 4
mov edx, 8
1: add ecx, [rbx + SURG_sleep]
cmp edx, ecx
AT rax, op_dead_sleep
jb 2f
inc ecx
mov [rbx + SURG_sleep], ecx
xor eax, eax
2: RET
END

FN op_do_stitch
mov ecx, [rbx + SURG_cuts]
mov edx, [rbx + SURG_bleed]
AT rax, op_stitch_waste
mov esi, ecx
or esi, edx
jz 9f
AT rax, op_stitch_blood
sub ecx, 1
jb 1f
mov [rbx + SURG_cuts], ecx
AT rax, op_ok_stitch
jnz 1f
xor edx, edx
1: sub edx, 4
mov ecx, 0
cmovs edx, ecx
mov [rbx + SURG_bleed], edx
9: clc
RET
END

FN op_do_cut
AT rax, op_dead_awake
cmp dword ptr [rbx + SURG_sleep], 1
jb 9f
mov ecx, [rbx + SURG_cuts]
cmp ecx, [rbx + SURG_need]
jge 1f
test dword ptr [rbx + SURG_known], K_FIXED
jz 2f
1: test ecx, ecx
jnz 3f
cmp dword ptr [rbx + SURG_shattered], 0
je 3f
2: inc dword ptr [rbx + SURG_cuts]
inc dword ptr [rbx + SURG_bleed]
xor eax, eax
RET
3: add dword ptr [rbx + SURG_bleed], 8
AT rax, op_cut_waste
clc
9: RET
END

FN op_do_scan
or dword ptr [rbx + SURG_known], K_SCAN
mov rcx, [rbx + SURG_ill]
movzx ecx, byte ptr [rcx + ILL_flags]
AT rax, op_scan_flu
test ecx, ILL_LAB
jnz 1f
AT rax, op_scan_nose
test ecx, ILL_OPEN
jnz 1f
or dword ptr [rbx + SURG_known], K_ILL
xor eax, eax
1: RET
END

FN op_do_clean
mov eax, [rbx + SURG_dirt]
sub eax, 8
mov ecx, 0
cmovs eax, ecx
mov [rbx + SURG_dirt], eax
xor eax, eax
RET
END

FN op_do_fix
or dword ptr [rbx + SURG_known], K_FIXED
xor eax, eax
RET
END

FN op_do_lab
or dword ptr [rbx + SURG_known], K_LAB
mov rcx, [rbx + SURG_ill]
xor eax, eax
test byte ptr [rcx + ILL_flags], ILL_LAB
jz 1f
or dword ptr [rbx + SURG_known], K_ILL
AT rax, op_lab_found
1: RET
END

FN op_do_cure
mov eax, [rbx + SURG_fever]
lea ecx, [rax - CURE]
lea eax, [rax - CURE_RESIST]
cmp dword ptr [rbx + SURG_trait], RESIST
cmove ecx, eax
mov eax, FEVER_LEAST
cmp ecx, eax
cmovl ecx, eax
mov [rbx + SURG_fever], ecx
xor eax, eax
RET
END

FN op_do_blood
mov eax, [rbx + SURG_pulse]
add eax, 15
mov ecx, PULSE_MOST
cmp eax, ecx
cmova eax, ecx
mov [rbx + SURG_pulse], eax
xor eax, eax
RET
END

FN op_do_splint
AT rax, op_splint_waste
cmp dword ptr [rbx + SURG_broken], 0
je 1f
dec dword ptr [rbx + SURG_broken]
xor eax, eax
1: clc
RET
END

FN op_do_pin
AT rax, op_pin_waste
cmp dword ptr [rbx + SURG_shattered], 0
je 1f
dec dword ptr [rbx + SURG_shattered]
inc dword ptr [rbx + SURG_broken]
xor eax, eax
1: clc
RET
END

FN op_do_clamp
mov eax, [rbx + SURG_bleed]
sub eax, 3
mov ecx, 0
cmovs eax, ecx
mov [rbx + SURG_bleed], eax
xor eax, eax
RET
END

FN op_stop
cmp dword ptr [rbx + SURG_heart], 0
jne 1f
mov dword ptr [rbx + SURG_heart], HEART_WAIT
mov [rbx + SURG_event], rax
1: RET
END

FN op_pass, rbp
mov rbp, [rbx + SURG_ill]
cmp dword ptr [rbx + SURG_heart], 0
je 1f
dec dword ptr [rbx + SURG_heart]
jnz 1f
AT rax, op_dead_heart
stc
RET
1: cmp dword ptr [rbx + SURG_sleep], 0
je 2f
dec dword ptr [rbx + SURG_sleep]
jnz 2f
AT rax, op_event_wake
cmp dword ptr [rbx + SURG_cuts], 0
je 3f
add dword ptr [rbx + SURG_bleed], 4
add dword ptr [rbx + SURG_blur], 10
AT rax, op_event_flail
3: mov [rbx + SURG_event], rax
2: mov eax, [rbx + SURG_bleed]
test eax, eax
jz 3f
or dword ptr [rbx + SURG_known], K_BLED
add eax, 5
xor edx, edx
mov ecx, 6
div ecx
cmp dword ptr [rbx + SURG_trait], HEMO
jne 1f
inc eax
1: add [rbx + SURG_blur], eax
inc dword ptr [rbx + SURG_dirt]
sub [rbx + SURG_pulse], eax
jg 3f
AT rax, op_dead_blood
stc
RET
3: cmp dword ptr [rbx + SURG_cuts], 0
je 4f
inc dword ptr [rbx + SURG_blur]
cmp byte ptr [rbp + ILL_event], E_GUTS
jne 4f
add dword ptr [rbx + SURG_blur], 3
add dword ptr [rbx + SURG_dirt], 3
4: cmp dword ptr [rbx + SURG_trait], FILTHY
jne 5f
inc dword ptr [rbx + SURG_dirt]
5: cmp dword ptr [rbx + SURG_dirt], FOUL
jl 6f
mov eax, [rbx + SURG_cuts]
or eax, [rbx + SURG_bleed]
jz 6f
mov eax, [rbx + SURG_fever]
add eax, 3
mov ecx, FEVER_MOST
cmp eax, ecx
cmovg eax, ecx
mov [rbx + SURG_fever], eax
6: imul eax, [rbx + SURG_fever], FEVER_STEP
add eax, [rbx + SURG_temp]
cmp eax, COLD
jge 7f
mov eax, COLD
and dword ptr [rbx + SURG_fever], 0
7: mov [rbx + SURG_temp], eax
cmp eax, BOILED
jle 8f
AT rax, op_dead_heat
stc
RET
8: call op_trouble
cmp dword ptr [rbx + SURG_robot], TRAINE
je 1f
cmp dword ptr [rbx + SURG_sleep], 0
je 1f
mov edi, HEART_ODDS
call dice
test eax, eax
jnz 1f
AT rax, op_event_heart
call op_stop
1: mov eax, 30
cmp [rbx + SURG_blur], eax
jl 2f
mov [rbx + SURG_blur], eax
2: test dword ptr [rbx + SURG_known], K_ILL
jz 3f
test byte ptr [rbp + ILL_flags], ILL_NOFIX
jnz 3f
mov eax, [rbx + SURG_cuts]
cmp eax, [rbx + SURG_need]
jl 3f
or dword ptr [rbx + SURG_known], K_FOUND
3: clc
RET
END

FN op_trouble
cmp byte ptr [rbp + ILL_event], 0
je 9f
mov edi, EVENT_ODDS
test dword ptr [rbx + SURG_known], K_VICIOUS
jz 1f
shr edi, 1
1: call dice
test eax, eax
jnz 9f
movzx ecx, byte ptr [rbp + ILL_event]
AT rax, op_event_heart
dec ecx
jz op_stop
AT rax, op_event_fat
dec ecx
jnz 2f
cmp dword ptr [rbx + SURG_sleep], 0
je 9f
jmp op_stop
2: dec ecx
jnz 4f
AT rax, op_event_chaos
mov [rbx + SURG_event], rax
mov edi, 4
call dice
sub eax, 1
jb 3f
je 5f
dec eax
jz 6f
AT rax, op_event_heart
jmp op_stop
3: add dword ptr [rbx + SURG_temp], 100
RET
5: mov dword ptr [rbx + SURG_sleep], 3
RET
6: mov ecx, 1
cmp dword ptr [rbx + SURG_sleep], 0
cmove ecx, [rbx + SURG_sleep]
mov [rbx + SURG_sleep], ecx
RET
4: AT rax, op_event_burst
dec ecx
jnz 7f
mov dword ptr [rbx + SURG_blur], BLIND
mov [rbx + SURG_event], rax
RET
7: AT rax, op_event_worms
dec ecx
jnz 8f
test dword ptr [rbx + SURG_known], K_FIXED
jz 9f
cmp dword ptr [rbx + SURG_cuts], 0
je 9f
and dword ptr [rbx + SURG_known], ~K_FIXED
mov [rbx + SURG_event], rax
RET
8: AT rax, op_event_howl
dec ecx
jnz 9f
inc dword ptr [rbx + SURG_cuts]
add dword ptr [rbx + SURG_bleed], 4
mov [rbx + SURG_event], rax
9: RET
END

FN op_cured
mov rcx, [rbx + SURG_ill]
test byte ptr [rcx + ILL_flags], ILL_NOFIX
jnz 1f
test dword ptr [rbx + SURG_known], K_FIXED
jz 9f
1: mov eax, [rbx + SURG_broken]
or eax, [rbx + SURG_shattered]
or eax, [rbx + SURG_cuts]
or eax, [rbx + SURG_bleed]
or eax, [rbx + SURG_heart]
jnz 9f
mov eax, CURED
cmp eax, [rbx + SURG_temp]
RET
9: stc
RET
END

FN op_over, rbx, rbp
lea rbx, [r15 + PLAYER_op]
cmp dword ptr [rbx + SURG_robot], 0
je 1f
call op_valid
jc 1f
mov ebx, [rbx + SURG_tile]
lea rbp, [r14 + rbx * 8 + PLACE_tiles]
xor eax, eax
call tile_wipe
mov edi, ebx
call tile_send
1: and qword ptr [r15 + PLAYER_op + SURG_place], 0
RET
END

FN op_lose, rbx, rbp
lea rbx, [r15 + PLAYER_op]
mov rbp, rdi
mov rsi, rdi
BUBBLE
mov rsi, rbp
TELL
FXME lost
AT rax, op_dead_left
cmp rbp, rax
je 1f
cmp dword ptr [rbx + SURG_robot], TRAINE
jne 1f
and qword ptr [rbx + SURG_place], 0
RET
1: mov edi, MALPRACTICE
call op_rest
mov rcx, [r15 + PLAYER_account]
mov [rcx + STAT_malpractice], eax
TOUCH rcx
mov edi, RECOVERY
call op_patient_rest
GO op_over
END

FN op_rest
push rdi
push rdi
AT rdi, healers
call wears_any
pop rax
pop rax
jc 1f
lea eax, [rax + rax * 2]
shr eax, 2
1: add eax, [rip + now_s]
RET
END

FN op_patient_rest
mov rdx, [rbx + SURG_patient]
test rdx, rdx
jz 1f
push rdi
push rdi
call op_valid
pop rdi
pop rdi
jc 1f
push r15
mov r15, [rbx + SURG_patient]
call op_rest
mov rcx, [r15 + PLAYER_account]
mov [rcx + STAT_recovery], eax
TOUCH rcx
pop r15
1: RET
END

FN op_prize, rbp, r12
call pull
mov ebp, edi
mov r12d, esi
push rdx
push rdx
call bag_give
pop rdx
pop rdx
mov eax, ebp
ITEM_NAME rax
test edx, edx
jnz 1f
TELL op_bonus, num r12, str rax
clc
RET
1: TELL op_won, str rax
stc
RET
END

FN op_feat
AT rcx, ills
mov rax, r12
sub rax, rcx
xor edx, edx
mov ecx, ILL_SIZE
div ecx
inc eax
FEAT F_SURGERY, 1, eax
RET
END

FN op_win, rbx, rbp, r12, r13
lea rbx, [r15 + PLAYER_op]
mov rbp, [r15 + PLAYER_account]
TOUCH rbp
mov r12, [rbx + SURG_ill]
mov ecx, TRAIN_MOST
mov eax, SKILL_MOST
cmp dword ptr [rbx + SURG_robot], TRAINE
cmovne ecx, eax
mov eax, [rbp + STAT_surgeon]
cmp eax, ecx
adc eax, 0
mov [rbp + STAT_surgeon], eax
cmp dword ptr [rbx + SURG_robot], TRAINE
jne 1f
TELL op_trained, num rax
GO op_over
1: call op_feat
FX healed, [rbx+SURG_tile]
mov eax, [rbx + SURG_tile]
mov edi, BED
cmp word ptr [r14 + rax * 8 + PLACE_tiles], SICKBAY
jne 2f
mov edi, 4
call dice
test eax, eax
mov edi, BED
mov eax, SICKBAY
cmovz edi, eax
2: call op_prize
jc 3f
mov edi, CADUCEUS
mov esi, 1
call bag_give
mov eax, CADUCEUS
ITEM_NAME rax
TELL op_won, str rax
3: movzx r13d, word ptr [r12 + ILL_prize]
test r13d, r13d
jz 5f
mov edi, 2
call dice
test eax, eax
mov edi, VACCINE_DROP
cmovz edi, r13d
call op_prize
test dword ptr [rbx + SURG_known], K_CRUEL
jz 5f
mov edi, 3
call dice
test eax, eax
jnz 5f
AT rcx, ills
mov rax, r12
sub rax, rcx
xor edx, edx
mov ecx, ILL_SIZE
div ecx
AT rcx, blings
movzx edi, word ptr [rcx + rax * 2 - VIAL_ILLS * 2]
mov esi, 1
call bag_give
5: mov ebp, OP_XP
mov edi, 4596
call buff_has
jc 1f
add ebp, OP_XP * 3 / 10
1: mov edi, 6316
call buff_has
jc 2f
add ebp, OP_XP / 2
2: mov edi, ebp
call xp_give
mov edi, 6914
call buff_has
jc 3f
mov edi, GEM_ITEM
mov esi, OP_GEMS
call bag_give
3: call op_patient_win
call op_over
mov edi, 5
call dice
lea ebp, [rax + ACTIVITY_ILLS + 1]
mov edi, CHEESE
call wearing
mov edi, ebp
mov esi, CATCH_ODDS
jc 4f
mov esi, CATCH_ODDS / 5
4: GO ill_catch
END

FN op_patient_win, rbp
mov edi, RECOVERY
mov eax, RECOVERY_ILL
cmp word ptr [r12 + ILL_prize], 0
cmovne edi, eax
call op_patient_rest
cmp qword ptr [rbx + SURG_patient], 0
je 9f
call op_valid
jc 9f
mov rbp, [r15 + PLAYER_name]
push r15
mov r15, [rbx + SURG_patient]
cmp word ptr [r12 + ILL_prize], 0
je 1f
mov rcx, [r15 + PLAYER_account]
and dword ptr [rcx + STAT_malady], 0
TOUCH rcx
1: TELL op_healed, str rbp
mov edi, GEM_ITEM
mov esi, PATIENT_GEMS
call bag_give
mov edi, 2
call dice
test eax, eax
mov edi, INSTRUMENT_PULL
mov eax, VACCINE_DROP
cmovz edi, eax
call pull
call bag_give
pop r15
9: RET
END

FN op_abandon, rbx
lea rbx, [r15 + PLAYER_op]
cmp qword ptr [rbx + SURG_place], 0
je 1f
call op_valid
AT rdi, op_dead_left
jnc 2f
and qword ptr [rbx + SURG_place], 0
1: RET
2: GO op_lose
END

FN ill_talk, rbx
mov rbx, rdi
mov edi, 22
mov esi, 500
call ill_catch
mov edi, 22
call ill_mine
jc 9f
1: mov al, [rbx]
test al, al
jz 9f
cmp al, '`'
jne 3f
cmp byte ptr [rbx + 1], 1
jb 9f
add rbx, 2
jmp 1b
3: mov cl, al
or cl, 0x20
sub cl, 'a'
cmp cl, 26
jae 2f
and al, 0x20
and cl, 1
imul ecx, ecx, 'm' - 'f'
lea eax, [rax + rcx + 'F']
mov [rbx], al
2: inc rbx
jmp 1b
9: RET
END

FN ill_gems, rbx
mov ebx, edi
mov edi, 20
mov esi, 1000
call ill_catch
mov edi, 20
call ill_mine
mov eax, ebx
jc 1f
inc eax
shr eax, 1
1: RET
END

FN ill_punch
mov edi, 19
mov esi, 5000
call ill_catch
mov edi, 19
GO ill_mine
END

FN ill_fish, rbx
mov ebx, edi
mov edi, 26
mov esi, 50
call ill_catch
mov eax, 8542
test ebx, ebx
jz 1f
GO ill_vial
1: RET
END

FN ill_cook, rbx
mov ebx, edi
mov edi, 29
mov esi, 50
call ill_catch
mov eax, 8548
cmp ebx, 95
jb 1f
GO ill_vial
1: RET
END

FN ill_vial, rbx
mov ebx, eax
mov edi, 20
call dice
test eax, eax
jnz 1f
mov edi, ebx
mov esi, 1
call bag_give
1: RET
END

FN axe_hit
call hand_item
cmp eax, AXE
jne 1f
mov edi, AXE_ODDS
call dice
test eax, eax
jnz 1f
mov edi, 10
call dice
lea esi, [rax + 1]
mov edi, VACCINE_DROP
call bag_give
mov edi, AXE_BREAKS
call dice
test eax, eax
jnz 1f
mov edi, AXE
or esi, -1
call bag_change
BUBBLE axe_broke
1: RET
END
