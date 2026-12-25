#include "tiles.inc"

#define TUMPUKAN 200
#define TANPA_BAJU 10
#define LEVEL_PUNCAK 125
#define XP_PUNCAK (50 * (LEVEL_PUNCAK * LEVEL_PUNCAK + 2))

FUNGSI player_have_slot
	PROLOG_SELESAI
	mov	r10, A1
	mov	ecx, A2d
.Lcari:
	movd	xmm0, ecx
	pshuflw	xmm0, xmm0, 0
	pshufd	xmm0, xmm0, 0
	mov	rdx, [r10 + player_slots]
	mov	r11, [r10 + player_slots + VEC_akhir]
	jmp	2f
1:	movdqa	xmm1, xmm0
	pcmpeqw	xmm1, [rdx]
	add	rdx, 16
	pmovmskb eax, xmm1
	and	eax, 0x1111
	jnz	4f
2:	cmp	rdx, r11
	jb	1b
3:	xor	eax, eax
	ret
4:	bsf	ecx, eax
	lea	rdx, [rdx + rcx - 16]
	cmp	rdx, r11
	jae	3b
	movsx	eax, word ptr [rdx + slot_count]
	test	eax, eax
	jg	5f
	movzx	ecx, word ptr [rdx]
6:	add	rdx, slot_UKURAN
	cmp	rdx, r11
	jae	3b
	cmp	[rdx], cx
	jne	6b
	movsx	eax, word ptr [rdx + slot_count]
	test	eax, eax
	jle	6b
5:	ret
AKHIR player_have_slot

FUNGSI player_room_for
	PROLOG_SELESAI
	mov	r10, A1
	mov	r9d, A2d
.Lruang:
	xor	r8d, r8d
	movsx	rax, r9w
	test	eax, eax
	jle	4f
	LETAK	rcx, item_table
	mov	rdx, [rcx]
	cmp	rdx, [rcx + VEC_akhir]
	je	1f
	call	b_item
	cmp	[rax + item_id], r9w
	jne	4f
1:	mov	ecx, r9d
	call	.Lcari
	test	eax, eax
	jz	1f
	mov	r8, rdx
	xor	edx, edx
	sub	eax, TUMPUKAN
	neg	eax
	cmovs	eax, edx
	ret
1:	movsxd	rdx, dword ptr [r10 + player_slot_size]
	mov	rcx, [r10 + player_slots]
	mov	eax, TUMPUKAN
	jmp	3f
2:	cmp	word ptr [rcx + slot_count], 0
	lea	rcx, [rcx + slot_UKURAN]
	jle	3f
	dec	rdx
3:	cmp	rcx, r11
	jne	2b
	test	rdx, rdx
	jg	5f
4:	xor	eax, eax
5:	ret
AKHIR player_room_for

FUNGSI player_add_item
	SIMPAN	rbx
	RUANG	48
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r10, A1
	mov	r9d, A2d
	test	r9d, r9d
	js	5f
	call	.Lruang
	mov	ecx, r9d
	shr	ecx, 16
	cmp	eax, ecx
	cmova	eax, ecx
	sub	ecx, eax
	test	eax, eax
	jz	9f
	mov	byte ptr [rbx + player_dirty], 1
	test	r8, r8
	jz	1f
	add	[r8 + slot_count], ax
9:	mov	eax, ecx
	KELUAR	48, 1

1:	mov	[rsp + 40], ecx
	mov	[rsp + 36], eax
	mov	[rsp + 32], r9d
	mov	rax, [rbx + player_slots]
	mov	rdx, rax
	jmp	3f
2:	mov	ecx, [rax]
	add	rax, slot_UKURAN
	mov	[rdx], ecx
	sar	ecx, 16
	jle	3f
	add	rdx, slot_UKURAN
3:	cmp	rax, r11
	jne	2b
	mov	[rbx + player_slots + VEC_akhir], rdx
	lea	A1, [rbx + player_slots]
	mov	A2d, slot_UKURAN
	call	t_ruang
	mov	ecx, [rsp + 32]
	mov	[rax + slot_id], cx
	mov	ecx, [rsp + 36]
	mov	[rax + slot_count], cx
	mov	ecx, [rsp + 40]
	jmp	9b

5:	mov	ecx, r9d
	call	.Lcari
	mov	ecx, r9d
	sar	ecx, 16
	neg	ecx
	cmp	eax, ecx
	cmova	eax, ecx
	sub	ecx, eax
	test	eax, eax
	jz	9b
	mov	byte ptr [rbx + player_dirty], 1
	sub	[rdx + slot_count], ax
	jnz	9b
	mov	[rsp + 40], ecx
	jmp	7f
6:	mov	eax, [rdx]
	mov	[rdx - slot_UKURAN], eax
7:	add	rdx, slot_UKURAN
	cmp	rdx, r11
	jne	6b
	sub	qword ptr [rbx + player_slots + VEC_akhir], slot_UKURAN
	movsx	rax, r9w
	cvtsi2ss xmm0, eax
	call	b_item
	movzx	ecx, byte ptr [rax + item_cloth_type]
	cmp	ecx, TANPA_BAJU
	je	8f
	ucomiss	xmm0, [rbx + rcx * 4 + player_clothing]
	jne	8f
	mov	dword ptr [rbx + rcx * 4 + player_clothing], 0
	mov	A1, rbx
	call	player_update_effects
8:	mov	ecx, [rsp + 40]
	jmp	9b
AKHIR player_add_item

FUNGSI player_take
	SIMPAN	rbx
	SIMPAN	rbp
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	ebp, A2d
	call	player_have_slot
	mov	ecx, ebp
	sar	ecx, 16
	jle	1f
	cmp	eax, ecx
	jl	1f
	mov	eax, ebp
	and	eax, 0xffff0000
	neg	eax
	mov	ax, bp
	mov	A1, rbx
	mov	A2d, eax
	call	player_add_item
	mov	eax, 1
	jmp	2f
1:	xor	eax, eax
2:	KELUAR	40, 2
AKHIR player_take

FUNGSI player_give
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	rbp, A2
	mov	r12d, A3d
	mov	A1, A2
	mov	A2d, r12d
	PANGGIL	change_backpack
	movzx	eax, ax
	test	eax, eax
	jz	1f
	test	r12d, r12d
	js	1f
	mov	r10, [rbx + player_current_world]
	test	r10, r10
	jz	1f
	shl	eax, 16
	mov	ax, r12w
	mov	A1, rbp
	mov	A2d, eax
	mov	rax, [rbx + player_pos]
	ARG3_POS rax
	mov	SESUDAH_POS, r10
	PANGGIL	add_drop
1:	PULANG	32, 3
AKHIR player_give

FUNGSI player_add_xp
	SIMPAN	rbx
	SIMPAN	rbp
	RUANG	104
	PROLOG_SELESAI
	movzx	eax, A3w
	test	eax, eax
	jz	9f
	mov	rbx, A1
	mov	rbp, A2
	mov	byte ptr [rbx + player_dirty], 1
	mov	edx, [rbx + player_level + 4]
	xor	ecx, ecx
	test	edx, edx
	cmovs	edx, ecx
	add	edx, eax
	mov	ecx, 0x7fffffff
	cmovo	edx, ecx
	mov	[rbx + player_level + 4], edx
1:	mov	eax, [rbx + player_level]
	cmp	eax, LEVEL_PUNCAK
	jge	7f
	mov	ecx, eax
	imul	ecx, eax
	imul	ecx, ecx, 50
	add	ecx, 100
	sub	[rbx + player_level + 4], ecx
	jl	8f
	inc	eax
	mov	[rbx + player_level], eax
	cmp	eax, 50
	jne	2f
	mov	A1, rbx
	mov	A2, rbp
	mov	A3d, 1400 | 1 << 16
	call	player_give
2:	cmp	dword ptr [rbx + player_level], LEVEL_PUNCAK
	jne	3f
	mov	A1, rbp
	PANGGIL	send_country_state
3:
	movq	xmm0, qword ptr [rbx + player_pos]
	addps	xmm0, [rip + tengah]
	movq	qword ptr [rsp + 32], xmm0
	mov	eax, [rbx + player_netid]
	mov	[rsp + 40], rax
	lea	rax, [rsp + 72]
	mov	[rsp + 48], rax
	lea	rcx, [rbx + player_display_account_name]
	mov	[rsp + 56], rcx
	mov	eax, [rbx + player_level]
	mov	[rsp + 64], rax
	mov	A1, [rbp + ENetEvent_peer]
	lea	A2, [rip + var_level]
	lea	A3, [rsp + 32]
	or	A4d, -1
	call	b_var
	lea	A1, [rsp + 72]
	lea	A2, [rip + pesan_level]
	lea	A3, [rsp + 32]
	call	t_susun_baru
	lea	A1, [rbx + RECENT_TERAKHIR]
	lea	A2, [rip + umumkan]
	lea	A3, [rsp + 32]
	cmp	qword ptr [A1 + STR_panjang], 0
	je	4f
	call	b_peserta
	jmp	5f
4:	mov	A1, [rbp + ENetEvent_peer]
	mov	A2, A3
	call	umumkan
5:	lea	A1, [rsp + 72]
	call	t_hapus
	jmp	1b

7:	cmp	dword ptr [rbx + player_level + 4], XP_PUNCAK
	jle	9f
	mov	dword ptr [rbx + player_level + 4], XP_PUNCAK
	jmp	9f
8:	add	[rbx + player_level + 4], ecx
9:	KELUAR	104, 2
AKHIR player_add_xp

LOKAL umumkan
	SIMPAN	rbx
	SIMPAN	rbp
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	rbp, A2
	lea	A2, [rip + var_partikel]
	mov	A3, rbp
	or	A4d, -1
	call	b_var
	mov	A1, rbx
	lea	A2, [rip + var_pesan]
	mov	A3, rbp
	or	A4d, -1
	call	b_var
	mov	A1, rbx
	mov	A2, [rbp + 16]
	xor	A3d, A3d
	xor	A4d, A4d
	PANGGIL	send_console_message
	KELUAR	40, 2
AKHIR umumkan
RESEP pesan_level
	TEKS_STR 3
	TEKS	" is now level "
	ANGKA_I32 4
	TEKS	"!"
RESEP_SELESAI
VAR var_level
	V_TEKS	"OnPlayerLeveledUp"
	V_DARI	VIEW_UINT32, 4
VAR_SELESAI
VAR var_partikel
	V_TEKS	"OnParticleEffect"
	V_TETAP	VIEW_UINT32, 46
	V_DARI	VIEW_VECTOR2, 0
	V_TETAP	VIEW_FLOAT, 0
	V_TETAP	VIEW_FLOAT, 0
VAR_SELESAI
VAR var_pesan
	V_TEKS	"OnTalkBubble"
	V_DARI	VIEW_INT32, 1
	V_STR	2
	V_TETAP	VIEW_UINT32, 0
VAR_SELESAI
	DATA_TETAP
	.p2align 4
tengah:	.float	16, 16, 0, 0
	.text

FUNGSI player_update_effects
	SIMPAN	rbx
	SIMPAN	rbp
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	byte ptr [rbx + player_punch_effect], 0
	xor	ebp, ebp
1:	cvttss2si rax, dword ptr [rbx + rbp * 4 + player_clothing]
	mov	A1d, eax
	PANGGIL	get_punch_id
	test	al, al
	jz	2f
	mov	[rbx + player_punch_effect], al
2:	inc	ebp
	cmp	ebp, 10
	jne	1b
	KELUAR	40, 2
AKHIR player_update_effects
