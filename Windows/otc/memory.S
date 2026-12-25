#include "macros.inc"

RESEP peta
isi_teks:	.byte	-1, 0, -1, -1
isi_kunci:	.byte	lock_area_access / 8, lock_area_offers / 8, lock_area_tiles / 8, -1, -1, -1
isi_pintu:	.byte	-1, door_label / 8, door_dest / 8, door_id / 8, -1, -1
isi_player:	.byte	player_slots / 8, player_fav / 8, player_my_worlds / 8, -1
		.byte	player_account_name / 8, player_display_account_name / 8, player_country / 8
	.set	k, 0
	.rept	6
		.byte	player_recent_worlds / 8 + k
	.set	k, k + STR_UKURAN / 8
	.endr
		.byte	-1, player_my_worlds / 8, STR_UKURAN / 8, isi_teks - peta, -1
isi_world:	.byte	world_access / 8, world_access_offers / 8, world_blocks / 8, world_lock_area_map / 8, world_objects / 8, world_lock_areas / 8
		.byte	world_doors / 8, world_doors / 8 + 3, world_random_blocks / 8, world_random_blocks / 8 + 3, world_signs / 8, world_signs / 8 + 3
		.byte	world_trees / 8, world_trees / 8 + 3, world_providers / 8, world_providers / 8 + 3, -1
		.byte	world_name / 8, -1
		.byte	world_lock_areas / 8, lock_area_UKURAN / 8, isi_kunci - peta
		.byte	world_doors / 8, door_UKURAN / 8, isi_pintu - peta
		.byte	world_signs / 8, sign_UKURAN / 8, isi_teks - peta, -1
	.text

LOKAL timbang
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	PROLOG_SELESAI
	mov	r12, r10
	mov	r13, r11
1:	movsx	rdx, byte ptr [r12]
	inc	r12
	test	edx, edx
	js	2f
	add	rax, [r13 + rdx * 8 + VEC_ujung]
	sub	rax, [r13 + rdx * 8]
	jmp	1b
2:	movsx	rdx, byte ptr [r12]
	inc	r12
	test	edx, edx
	js	3f
	lea	rdx, [r13 + rdx * 8 + STR_lokal]
	cmp	[rdx - STR_lokal], rdx
	je	2b
	add	rax, [rdx]
	inc	rax
	jmp	2b
3:	movsx	rdx, byte ptr [r12]
	test	edx, edx
	js	6f
	mov	rbx, [r13 + rdx * 8]
4:	movzx	edx, byte ptr [r12]
	cmp	rbx, [r13 + rdx * 8 + VEC_akhir]
	je	5f
	movzx	r10d, byte ptr [r12 + 2]
	lea	rdx, [rip + peta]
	add	r10, rdx
	mov	r11, rbx
	call	timbang
	movzx	edx, byte ptr [r12 + 1]
	lea	rbx, [rbx + rdx * 8]
	jmp	4b
5:	add	r12, 3
	jmp	3b
6:	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR timbang

FUNGSI memory_of
	PROLOG_SELESAI
	mov	r11, A1
	lea	r10, [rip + isi_world]
	mov	eax, world_UKURAN
	jmp	timbang
AKHIR memory_of
