#include "tiles.inc"

#define GEM 112

LOKAL cari_objek
	PROLOG_SELESAI
	mov	rax, [r10 + world_objects]
	mov	rcx, [r10 + world_objects + VEC_akhir]
	jmp	2f
1:	cmp	[rax + object_uid], r11d
	je	3f
	add	rax, object_UKURAN
2:	cmp	rax, rcx
	jne	1b
	test	rsp, rsp
3:	ret
AKHIR cari_objek

FUNGSI b_item_activate_object
	SIMPAN	rbx
	SIMPAN	rbp
	RUANG	56
	PROLOG_SELESAI
	mov	rbx, A1
	mov	rax, [A1 + ENetEvent_peer]
	test	rax, rax
	jz	9f
	mov	r9, [rax + ENetPeer_data]
	test	r9, r9
	jz	9f
	cmp	dword ptr [r9 + player_netid], 0
	je	9f
	mov	r10, [r9 + player_current_world]
	test	r10, r10
	jz	9f
	mov	rbp, r10
	mov	r11d, [A2 + move_packet_id]
	call	cari_objek
	jne	9f
	movq	xmm0, qword ptr [rax + object_pos]
	call	b_per32
	movq	qword ptr [rsp + 32], xmm0
	mov	[rsp + 40], r11d
	mov	A1, r10
	mov	A2, r9
	lea	A3, [rsp + 32]
	PANGGIL	collision_at_hand
	test	al, al
	jz	9f
	mov	A1, rbx
	mov	A2, rbp
	mov	A3d, [rsp + 40]
	call	collect_object
9:	KELUAR	56, 2
AKHIR b_item_activate_object

FUNGSI collect_object
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	RUANG	104
	PROLOG_SELESAI
	mov	rbx, A1
	mov	rbp, A2
	mov	r10, A2
	mov	r11d, A3d
	call	cari_objek
	jne	9f
	mov	r12, rax
	mov	r13, [rbx + ENetEvent_peer]
	mov	A1, [r13 + ENetPeer_data]
	movzx	eax, word ptr [r12 + object_id]
	movzx	r10d, word ptr [r12 + object_count]
	cmp	eax, GEM
	je	5f
	call	b_item
	lea	rcx, [rax + item_raw_name]
	movsx	eax, word ptr [rax + item_rarity]
	mov	[rsp + 40], rcx
	mov	[rsp + 48], eax
	mov	A1, [r13 + ENetPeer_data]
	mov	A2d, [r12]
	PANGGIL	player_add_item
	movzx	eax, ax
	movzx	ecx, word ptr [r12 + object_count]
	mov	[rsp + 56], eax
	sub	ecx, eax
	movzx	ecx, cx
	test	ecx, ecx
	jz	9f
	mov	[rsp + 32], ecx
	lea	A1, [rsp + 72]
	lea	A2, [rip + teks_langka]
	lea	rax, [rip + teks_pungut]
	cmp	dword ptr [rsp + 48], 999
	cmovge	A2, rax
	lea	A3, [rsp + 32]
	call	t_susun_baru
	mov	A1, r13
	lea	A2, [rsp + 72]
	xor	A3d, A3d
	xor	A4d, A4d
	PANGGIL	send_console_message
	lea	A1, [rsp + 72]
	call	t_hapus
	jmp	6f
5:	add	[A1 + player_gems], r10
	mov	byte ptr [A1 + player_dirty], 1
	mov	dword ptr [rsp + 56], 0
	mov	A1, rbx
	PANGGIL	send_set_bux
6:	mov	A1, rbx
	mov	A2d, [r12 + object_uid]
	PANGGIL	remove_object
	movups	xmm0, [r12]
	movups	[rsp + 32], xmm0
	mov	rcx, [rbp + world_objects + VEC_akhir]
	jmp	8f
7:	movups	xmm0, [r12]
	movups	[r12 - object_UKURAN], xmm0
8:	add	r12, object_UKURAN
	cmp	r12, rcx
	jne	7b
	sub	qword ptr [rbp + world_objects + VEC_akhir], object_UKURAN
	mov	eax, [rsp + 56]
	shl	eax, 16
	jz	9f
	mov	ax, [rsp + 32 + object_id]
	mov	A1, rbx
	mov	A2d, eax
	lea	A3, [rsp + 32 + object_pos]
	mov	A4, rbp
	PANGGIL	add_object
9:	PULANG	104, 4
AKHIR collect_object
RESEP teks_pungut
	TEKS	"Collected `w"
	ANGKA_I32 0
	TEKS	" "
	TEKS_SV	1
	TEKS	"``."
RESEP_SELESAI
RESEP teks_langka
	TEKS	"Collected `w"
	ANGKA_I32 0
	TEKS	" "
	TEKS_SV	1
	TEKS	"``. Rarity: `w"
	ANGKA_I32 2
	TEKS	"``"
RESEP_SELESAI
