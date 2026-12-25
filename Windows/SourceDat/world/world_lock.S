#include "tiles.inc"

#define KE_OWNER (-8)
#define KE_OFFERS 24
#if world_owner - world_access != KE_OWNER || lock_area_owner - lock_area_access != KE_OWNER
#error letak owner berubah
#endif
#if world_access_offers - world_access != KE_OFFERS || lock_area_offers - lock_area_access != KE_OFFERS
#error letak offers berubah
#endif
#if lock_area_air_only - lock_area_ignore_empty_air != 1 || lock_area_UKURAN != 104
#error susunan lock_area berubah
#endif

.macro MASUK
	mov	r10, A1
	BULATKAN r11, A3
.endm

LOKAL rutin
	PROLOG_SELESAI

.Lblok:
	mov	rax, r11
.Lblok_di:
	mov	ecx, eax
	shr	rax, 32
	cmp	ecx, 100
	jae	1f
	cmp	eax, 60
	jae	1f
	imul	eax, eax, 100
	add	eax, ecx
.Lblok_ke:
	lea	rcx, [rax + rax * 4]
	add	rcx, rcx
	add	rcx, [r10 + world_blocks]
	cmp	rcx, [r10 + world_blocks + VEC_akhir]
	ret
1:	mov	eax, -1
	ret

.Lmeliputi:
	call	.Lblok
	mov	r9d, eax
.Lmeliputi_r9:
	mov	rcx, [r10 + world_lock_area_map]
	lea	rcx, [rcx + r9 * 4]
	cmp	rcx, [r10 + world_lock_area_map + VEC_akhir]
	jae	.Lkosong
	mov	eax, [rcx]
	sub	eax, 1
	jl	.Lkosong
.Ldi_tile:
	BAGI100	ecx
	movd	xmm1, eax
	imul	r9d, ecx, -100
	add	r9d, eax
	shl	rcx, 32
	or	r9, rcx
.Ldi:
	mov	rax, [r10 + world_lock_areas]
	jmp	2f
1:	add	rax, lock_area_UKURAN
2:	cmp	rax, [r10 + world_lock_areas + VEC_akhir]
	je	.Lkosong
	cvttss2si ecx, dword ptr [rax + lock_area_pos + pos_x]
	cmp	ecx, r9d
	jne	1b
	BULATKAN rcx, rax
	cmp	rcx, r9
	jne	1b
	movd	r9d, xmm1
	test	rax, rax
	ret
.Lkosong:
	xor	eax, eax
	ret

.Lcari:
	mov	rax, [r9]
1:	cmp	rax, [r9 + VEC_akhir]
	je	2f
	cmp	[rax], edx
	lea	rax, [rax + 4]
	jne	1b
	sub	rax, 4
2:	ret

1:	mov	ecx, [rax]
	mov	[rax - 4], ecx
.Lhapus:
	add	rax, 4
	cmp	rax, [r9 + VEC_akhir]
	jne	1b
	sub	qword ptr [r9 + VEC_akhir], 4
	ret

.Lkuasa:
	call	.Lblok
	jae	.Lkosong
	mov	r9d, eax
	movzx	r8d, byte ptr [rcx + tile_state + 2]
	movsx	rax, word ptr [rcx + tile_fg]
	call	b_item
	cmp	byte ptr [rax + item_type], GEMBOK
	jne	1f
	movzx	eax, word ptr [rax + item_id]
	call	b_petak
	ja	.Lkuasa_world
	mov	r9, r11
	call	.Ldi
	jnz	2f
	ret
1:	call	.Lmeliputi_r9
	jnz	2f
	cmp	dword ptr [r10 + world_owner], 0
	jle	.Lkosong
	test	r8b, AREA
	jnz	.Lkosong
.Lkuasa_world:
	lea	rax, [r10 + world_access - lock_area_access]
2:	add	rax, lock_area_access
	ret

.Lgembok_awal:
	mov	r8, [r10 + world_blocks]
	sub	r8, tile_UKURAN
.Lgembok_lagi:
	mov	rcx, [r10 + world_blocks + VEC_akhir]
	LETAK	r9, item_table
1:	add	r8, tile_UKURAN
	cmp	r8, rcx
	jae	3f
	movsx	rax, word ptr [r8]
	test	eax, eax
	jle	1b
	shl	rax, 6
	add	rax, [r9]
	cmp	rax, [r9 + VEC_akhir]
	jae	1b
	cmp	byte ptr [rax + item_type], GEMBOK
	jne	1b
	movzx	eax, word ptr [rax + item_id]
	stc
3:	ret
.Lnomor:
	mov	rax, r8
	sub	rax, [r10 + world_blocks]
	shr	eax, 1
	imul	eax, eax, -858993459
	ret

.Lgembok_world:
	call	.Lgembok_awal
1:	jae	2f
	call	b_petak
	ja	.Lnomor
	call	.Lgembok_lagi
	jmp	1b
2:	or	eax, -1
	ret

.Lgembok_lain:
	call	.Lgembok_awal
1:	jae	.Ltidak
	call	b_petak
	mov	eax, [r10 + world_owner]
	ja	2f
	call	.Lnomor
	call	.Ldi_tile
	jz	2f
	mov	eax, [rax + lock_area_owner]
2:	cmp	eax, edx
	jne	.Lya
	call	.Lgembok_lagi
	jmp	1b

.Llepas:
	mov	word ptr [r8 + tile_state], 0
	and	byte ptr [r8 + tile_state + 2], ~AREA
	ret

.Lbersihkan:
	BULATKAN rax, r8
	call	.Lblok_di
	lea	r11d, [rax + 1]
	mov	rdx, [r8 + lock_area_tiles]
	mov	r9, rdx
1:	cmp	rdx, [r8 + lock_area_tiles + VEC_akhir]
	je	3f
	mov	eax, [rdx]
	add	rdx, 4
	call	.Lblok_ke
	jae	1b
	mov	[r9], eax
	shl	rax, 2
	add	rax, [r10 + world_lock_area_map]
	cmp	rax, [r10 + world_lock_area_map + VEC_akhir]
	jae	1b
	test	r11d, r11d
	jz	2f
	cmp	[rax], r11d
	jne	1b
2:	add	r9, 4
	mov	dword ptr [rax], 0
	mov	word ptr [rcx + tile_state], 0
	and	byte ptr [rcx + tile_state + 2], ~AREA
	jmp	1b
3:	ret

.Lada_di:
	mov	rax, [r9]
	mov	r9, [r9 + VEC_akhir]
1:	cmp	rax, r9
	je	.Ltidak
	add	rax, 4
	cmp	[rax - 4], edx
	jne	1b
.Lya:	mov	eax, 1
	ret
.Ltidak:
	xor	eax, eax
	ret
AKHIR rutin

FUNGSI world_lock_area_at
	PROLOG_SELESAI
	mov	r10, A1
	BULATKAN r9, A2
	jmp	.Ldi
AKHIR world_lock_area_at
SAMA_DENGAN world_lock_area_at_2, world_lock_area_at

FUNGSI world_tile_owner_id
	PROLOG_SELESAI
	mov	r10, A1
	BULATKAN r11, A2
	call	.Lkuasa
	jz	1f
	mov	eax, [rax + KE_OWNER]
1:	ret
AKHIR world_tile_owner_id

FUNGSI world_mark_tile_locked
	PROLOG_SELESAI
	mov	r10, A1
	BULATKAN r11, A2
	call	.Lmeliputi
	jz	.Llepas
.Ltandai:
	movsx	rax, word ptr [r8 + tile_fg]
	call	b_item
	cmp	byte ptr [rax + item_type], GEMBOK
	je	.Llepas
	mov	[r8 + tile_state], r9w
	or	byte ptr [r8 + tile_state + 2], AREA
	ret
AKHIR world_mark_tile_locked

FUNGSI world_has_access
	PROLOG_SELESAI
	test	A4d, A4d
	jnz	.Lya
	MASUK
.Lakses:
	call	.Lkuasa
	jz	.Ltidak
	mov	r9, rax
	jmp	.Lada_di
AKHIR world_has_access

FUNGSI world_can_break
	PROLOG_SELESAI
	test	A4d, A4d
	jnz	.Lya
	MASUK
	mov	r8d, 1
	jmp	.Lboleh
AKHIR world_can_break

FUNGSI world_can_place
	PROLOG_SELESAI
	test	A4d, A4d
	jnz	.Lya
	MASUK
.Lboleh_pasang:
	xor	r8d, r8d
.Lboleh:
	call	.Lblok
	jae	.Ltidak
	mov	r9d, eax
	movsx	rax, word ptr [rcx + tile_fg]
	test	eax, eax
	jnz	1f
	movsx	rax, word ptr [rcx + tile_bg]
1:	ITEM_SINI
	cmp	byte ptr [rax + item_type], GEMBOK
	je	.Ltidak
	movzx	eax, byte ptr [rax + item_cat]
	shr	eax, 4
	test	eax, r8d
	jnz	.Lya
	call	.Lmeliputi_r9
	jz	2f
	cmp	[rax + lock_area_owner], edx
	je	.Lya
	mov	r11, rax
	lea	rcx, [r9 + r9 * 4]
	add	rcx, rcx
	add	rcx, [r10 + world_blocks]
	cmp	rcx, [r10 + world_blocks + VEC_akhir]
	jae	.Ltidak
	movzx	eax, byte ptr [rcx + tile_state + 2]
	shr	eax, 7
	cmp	word ptr [rcx + tile_fg], 4994
	jne	1f
	xor	r8b, byte ptr [r11 + lock_area_builder_only]
	jnz	1f
	xor	eax, eax
	cmp	byte ptr [r11 + lock_area_restrict_admins], al
	jne	.Ltidak
1:	test	eax, eax
	jnz	.Lya
	lea	r9, [r11 + lock_area_access]
	jmp	.Lada_di
2:	mov	eax, [r10 + world_owner]
	test	eax, eax
	jle	.Lya
	cmp	eax, edx
	je	.Lya
	cmp	byte ptr [r10 + world_is_public], 0
	jne	.Lya
	jmp	.Lakses
AKHIR world_can_place

FUNGSI world_has_other_locks
	PROLOG_SELESAI
	mov	r10, A1
	mov	edx, A2d
	jmp	.Lgembok_lain
AKHIR world_has_other_locks

FUNGSI world_world_lock_index
	PROLOG_SELESAI
	mov	r10, A1
	jmp	.Lgembok_world
AKHIR world_world_lock_index

FUNGSI world_has_pending_offer
	PROLOG_SELESAI
	mov	r10, A1
	mov	edx, A2d
	lea	r9, [r10 + world_access_offers]
	mov	r8, [r10 + world_lock_areas]
1:	call	.Lcari
	jne	.Lya
	cmp	r8, [r10 + world_lock_areas + VEC_akhir]
	lea	r9, [r8 + lock_area_offers]
	lea	r8, [r8 + lock_area_UKURAN]
	jne	1b
	jmp	.Ltidak
AKHIR world_has_pending_offer

FUNGSI world_remove_access_offers
	PROLOG_SELESAI
	mov	r10, A1
	mov	edx, A2d
	lea	r9, [r10 + world_access_offers]
	mov	r8, [r10 + world_lock_areas]
1:	call	.Lcari
	je	2f
	call	.Lhapus
	mov	byte ptr [r10 + world_dirty], 1
2:	cmp	r8, [r10 + world_lock_areas + VEC_akhir]
	lea	r9, [r8 + lock_area_offers]
	lea	r8, [r8 + lock_area_UKURAN]
	jne	1b
	ret
AKHIR world_remove_access_offers

FUNGSI world_accept_access_offers
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	ebp, A2d
	xor	r13d, r13d
	lea	r12, [rbx + world_access]
	mov	r14, [rbx + world_lock_areas]
1:	mov	edx, ebp
	lea	r9, [r12 + KE_OFFERS]
	call	.Lcari
	je	2f
	call	.Lhapus
	mov	r13d, 1
	cmp	[r12 + KE_OWNER], ebp
	je	2f
	mov	r9, r12
	call	.Lcari
	jne	2f
	mov	A1, r12
	mov	A2d, 4
	call	t_ruang
	mov	[rax], ebp
2:	cmp	r14, [rbx + world_lock_areas + VEC_akhir]
	lea	r12, [r14 + lock_area_access]
	lea	r14, [r14 + lock_area_UKURAN]
	jne	1b
	mov	eax, r13d
	PULANG	32, 5
AKHIR world_accept_access_offers

LOKAL peta_kosong
	SIMPAN	r12
	SIMPAN	r13
	RUANG	40
	PROLOG_SELESAI
	mov	rax, [rbx + world_blocks + VEC_akhir]
	sub	rax, [rbx + world_blocks]
	movabs	r12, -3689348814741910323
	imul	r12, rax
	add	r12, r12
	mov	rcx, [rbx + world_lock_area_map + VEC_ujung]
	sub	rcx, [rbx + world_lock_area_map]
	cmp	rcx, r12
	jae	1f
	mov	A1, r12
	PANGGIL	OPERATOR_NEW
	lea	rcx, [rax + r12]
	mov	r13, [rbx + world_lock_area_map]
	mov	[rbx + world_lock_area_map], rax
	mov	[rbx + world_lock_area_map + VEC_ujung], rcx
	mov	A1, r13
	PANGGIL	OPERATOR_DELETE
1:	mov	A1, [rbx + world_lock_area_map]
	mov	A3, r12
	lea	rax, [A1 + r12]
	xor	A2d, A2d
	mov	[rbx + world_lock_area_map + VEC_akhir], rax
	PANGGIL	memset
	LEPAS	40
	PULIH	r13
	PULIH	r12
	ret
AKHIR peta_kosong

FUNGSI world_apply_lock_area
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	rsi
	SIMPAN	rdi
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	56
	PROLOG_SELESAI
	mov	rbx, A1
	mov	rbp, A2
	mov	r12d, A3d
	mov	r15, A4

	mov	r10, rbx
	mov	r8, rbp
	call	.Lbersihkan
	mov	rax, [rbp + lock_area_tiles]
	mov	[rbp + lock_area_tiles + VEC_akhir], rax
	test	r15, r15
	jz	1f
	mov	rdx, [rbp + lock_area_tiles + VEC_ujung]
	mov	rcx, [r15]
	mov	[rbp + lock_area_tiles], rcx
	mov	[rbp + lock_area_tiles + VEC_akhir], rcx
	mov	rcx, [r15 + VEC_ujung]
	mov	[rbp + lock_area_tiles + VEC_ujung], rcx
	mov	[r15], rax
	mov	[r15 + VEC_akhir], r9
	mov	[r15 + VEC_ujung], rdx

1:	mov	rax, [rbx + world_lock_area_map + VEC_akhir]
	sub	rax, [rbx + world_lock_area_map]
	mov	rcx, [rbx + world_blocks + VEC_akhir]
	sub	rcx, [rbx + world_blocks]
	lea	rax, [rax + rax * 4]
	add	rcx, rcx
	cmp	rax, rcx
	je	1f
	call	peta_kosong

1:	mov	r14d, 10
	cmp	r12d, 202
	je	1f
	mov	r14d, 48
	cmp	r12d, 204
	je	1f
	mov	r14d, 200
	cmp	r12d, 206
	je	1f
	cmp	r12d, 4994
	jne	.Lgagal
1:	BULATKAN r11, rbp
	mov	[rsp + 32], r11
	mov	r10, rbx
	call	.Lblok
	jae	.Lgagal
	mov	r13d, eax
	mov	r8, rcx

	call	.Lmeliputi
	jz	3f
	mov	rdx, [rax + lock_area_tiles]
	mov	r9, rdx
1:	cmp	rdx, [rax + lock_area_tiles + VEC_akhir]
	je	2f
	mov	ecx, [rdx]
	add	rdx, 4
	mov	[r9], ecx
	cmp	ecx, r13d
	je	1b
	add	r9, 4
	jmp	1b
2:	mov	[rax + lock_area_tiles + VEC_akhir], r9
3:	call	.Llepas

	lea	A1, [rbp + lock_area_tiles]
	lea	A2d, [r14 * 4]
	call	t_ruang
	mov	[rbp + lock_area_tiles + VEC_akhir], rax
	inc	r13d
	mov	r12, [rbx + world_lock_area_map]
	mov	r15, [rbx + world_blocks]
	mov	[r12 + r13 * 4 - 4], r13d
	xor	r8d, r8d

.Lkotak:
	inc	r8d
	mov	[rsp + 40], r14d
	mov	eax, [rsp + 36]
	add	eax, r8d
	mov	[rsp + 48], eax
.Lpilih:
	mov	r9d, 0x7fffffff
	or	r10d, -1
	mov	esi, [rsp + 32]
	sub	esi, r8d
.Lkolom:
	cmp	esi, 99
	ja	.Lkolom_lanjut
	mov	eax, esi
	sub	eax, [rsp + 32]
	mov	edx, eax
	neg	edx
	cmovs	edx, eax
	mov	edi, [rsp + 36]
	sub	edi, r8d
	imul	r11d, edi, 100
	add	r11d, esi
.Lbaris:
	cmp	edi, 59
	ja	.Lbaris_lanjut
	cmp	dword ptr [r12 + r11 * 4], 0
	jne	.Lbaris_lanjut
	mov	eax, edi
	sub	eax, [rsp + 36]
	mov	ecx, eax
	neg	ecx
	cmovs	ecx, eax
	add	ecx, edx
	cmp	ecx, r9d
	jge	.Lbaris_lanjut
	mov	[rsp + 44], ecx

	lea	rax, [r11 + r11 * 4]
	movsx	rcx, word ptr [r15 + rax * 2 + tile_fg]
	test	ecx, ecx
	jnz	1f
	movsx	rcx, word ptr [r15 + rax * 2 + tile_bg]
1:	cmp	ecx, 8
	je	.Lbaris_lanjut
	cmp	ecx, 1
	sbb	rax, rax
	cmp	byte ptr [rbp + rax + lock_area_air_only], 0
	jne	.Lbaris_lanjut
	cmp	esi, 99
	je	1f
	cmp	[r12 + r11 * 4 + 4], r13d
	je	4f
1:	test	esi, esi
	jz	2f
	cmp	[r12 + r11 * 4 - 4], r13d
	je	4f
2:	cmp	edi, 59
	je	3f
	cmp	[r12 + r11 * 4 + 400], r13d
	je	4f
3:	test	edi, edi
	jz	.Lbaris_lanjut
	cmp	[r12 + r11 * 4 - 400], r13d
	jne	.Lbaris_lanjut
4:	mov	rax, rcx
	call	b_item
	movzx	eax, byte ptr [rax + item_type]
	cmp	eax, GEMBOK
	je	.Lbaris_lanjut
	cmp	eax, 0x0d
	je	.Lbaris_lanjut
	mov	r9d, [rsp + 44]
	mov	r10d, r11d
.Lbaris_lanjut:
	add	r11d, 100
	inc	edi
	cmp	edi, [rsp + 48]
	jle	.Lbaris
.Lkolom_lanjut:
	inc	esi
	mov	eax, [rsp + 32]
	add	eax, r8d
	cmp	esi, eax
	jle	.Lkolom

	test	r10d, r10d
	js	.Lkotak_habis
	mov	[r12 + r10 * 4], r13d
	lea	rax, [r10 + r10 * 4]
	lea	ecx, [r13 - 1]
	mov	[r15 + rax * 2 + tile_state], cx
	or	byte ptr [r15 + rax * 2 + tile_state + 2], AREA
	mov	rax, [rbp + lock_area_tiles + VEC_akhir]
	mov	[rax], r10d
	add	qword ptr [rbp + lock_area_tiles + VEC_akhir], 4
	dec	r14d
	jnz	.Lpilih
.Lkotak_habis:
	test	r14d, r14d
	jz	1f
	cmp	r14d, [rsp + 40]
	jne	.Lkotak
1:	mov	dword ptr [r12 + r13 * 4 - 4], 0
	jmp	1f
.Lgagal:
	or	r14d, -1
1:	xor	eax, eax
	test	r14d, r14d
	sete	al
	LEPAS	56
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rdi
	PULIH	rsi
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR world_apply_lock_area

FUNGSI world_remove_lock_area
	SIMPAN	rbx
	SIMPAN	rbp
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r10, A1
	BULATKAN r9, A2
	call	.Ldi
	jz	1f
	mov	rbp, rax
	mov	r8, rax
	call	.Lbersihkan
	mov	A1, [rbp + lock_area_access]
	PANGGIL	OPERATOR_DELETE
	mov	A1, [rbp + lock_area_offers]
	PANGGIL	OPERATOR_DELETE
	mov	A1, [rbp + lock_area_tiles]
	PANGGIL	OPERATOR_DELETE
	mov	rax, [rbx + world_lock_areas + VEC_akhir]
	sub	rax, lock_area_UKURAN
	mov	[rbx + world_lock_areas + VEC_akhir], rax
	sub	rax, rbp
	mov	A3, rax
	lea	A2, [rbp + lock_area_UKURAN]
	mov	A1, rbp
	PANGGIL	memmove
	mov	eax, 1
1:	KELUAR	40, 2
AKHIR world_remove_lock_area

FUNGSI world_clear_world_lock
	PROLOG_SELESAI
	mov	rax, [A1 + world_access]
	mov	[A1 + world_access + VEC_akhir], rax
	mov	rax, [A1 + world_access_offers]
	mov	[A1 + world_access_offers + VEC_akhir], rax
	xor	eax, eax
	mov	[A1 + world_owner], eax
	mov	[A1 + world_is_public], al
	mov	[A1 + world_lock_state], al
	mov	dword ptr [A1 + world_minimum_entry_level], 1
	mov	dword ptr [A1 + world_tempo], 100
	mov	[A1 + world_world_timer], eax
	ret
AKHIR world_clear_world_lock

FUNGSI world_refresh_lock_area_map
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	call	peta_kosong
	mov	r10, rbx
	mov	r8, [rbx + world_blocks]
	mov	rax, [rbx + world_blocks + VEC_akhir]
	jmp	2f
1:	mov	word ptr [r8 + tile_state], 0
	and	byte ptr [r8 + tile_state + 2], ~AREA
	add	r8, tile_UKURAN
2:	cmp	r8, rax
	jne	1b
	mov	rdx, [rbx + world_lock_areas]
	jmp	6f
3:	BULATKAN r11, rdx
	call	.Lblok
	jae	5f
	mov	r8, rcx
	mov	r9d, eax
	mov	rcx, [rbx + world_lock_area_map]
	mov	dword ptr [rcx + rax * 4], 0
	call	.Llepas
	mov	r11, [rdx + lock_area_tiles]
4:	cmp	r11, [rdx + lock_area_tiles + VEC_akhir]
	je	5f
	mov	eax, [r11]
	add	r11, 4
	call	.Lblok_ke
	jae	4b
	cmp	eax, r9d
	je	4b
	mov	r8, rcx
	mov	rcx, [rbx + world_lock_area_map]
	lea	rax, [rcx + rax * 4]
	lea	ecx, [r9 + 1]
	mov	[rax], ecx
	call	.Ltandai
	jmp	4b
5:	add	rdx, lock_area_UKURAN
6:	cmp	rdx, [rbx + world_lock_areas + VEC_akhir]
	jne	3b
	KELUAR	32, 1
AKHIR world_refresh_lock_area_map
