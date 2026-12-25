#include "packets.inc"

FUNGSI send_text_packet
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	A1, A2
	call	a_paket_pesan
	mov	A1, rbx
	mov	A2, rax
	LEPAS	32
	PULIH	rbx
	jmp	a_kirim
AKHIR send_text_packet

FUNGSI send_data
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	A1, [A2 + VEC_awal]
	mov	A2, [A2 + VEC_akhir]
	sub	A2, A1
	mov	A3d, 1
	PANGGIL	enet_packet_create
	mov	A1, rbx
	mov	A2, rax
	LEPAS	32
	PULIH	rbx
	jmp	a_kirim
AKHIR send_data

FUNGSI send_move_packet
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, [A1 + PEER_data]
	mov	A1, A2
	mov	A2d, 1
	call	a_paket_kepala
.Lsiar_dunia:
	mov	A2, rax
	lea	A1, [rbx + player_world_terakhir]
.Lsiar:
	xor	A3d, A3d
	xor	A4d, A4d
	LEPAS	32
	PULIH	rbx
	jmp	a_siar
AKHIR send_move_packet

FUNGSI tile_apply_damage
	PROLOG_SELESAI
#define BLOK r8
#define NILAI r9d
	xor	eax, eax
	cmp	word ptr [BLOK + tile_fg], 1
	adc	eax, 0
	inc	byte ptr [BLOK + tile_hits + rax]
	shl	NILAI, 24
	or	NILAI, 8
	GP_ARG	A2, A2, 0
	mov	[rdx + move_packet_type], r9d
	mov	A1, [A1 + EVENT_peer]
	mov	rax, [A1 + PEER_data]
	mov	eax, [rax + player_netid]
	mov	[A2 + move_packet_netid], eax
	mov	dword ptr [A2 + move_packet_id], 6
	jmp	send_move_packet
AKHIR tile_apply_damage

FUNGSI send_item_change
	SIMPAN	rbx
	RUANG	96
	PROLOG_SELESAI
	mov	rbx, [A1 + EVENT_peer]
	GP_KOSONG	rsp + 32
	movsx	eax, A2w
	mov	[rsp + 32 + move_packet_id], eax
	sar	A2d, 16
	mov	eax, A2d
	neg	eax
	shl	eax, 16
	test	A2d, A2d
	js	1f
	mov	eax, A2d
	shl	eax, 24
1:	or	eax, 0x0d
	mov	[rsp + 32 + move_packet_type], eax
	lea	A1, [rsp + 32]
	mov	A2d, 1
	call	a_paket
	mov	A1, rbx
	mov	A2, rax
	LEPAS	96
	PULIH	rbx
	jmp	a_kirim
AKHIR send_item_change

FUNGSI change_backpack
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	RUANG	88
	PROLOG_SELESAI
	mov	r12, A1
	mov	ebp, A2d
	mov	rax, [A1 + EVENT_peer]
	mov	rbx, [rax + PEER_data]
	movups	xmm0, [rbx + player_clothing]
	movups	xmm1, [rbx + player_clothing + 16]
	movups	xmm2, [rbx + player_clothing + 24]
	movups	[rsp + 32], xmm0
	movups	[rsp + 48], xmm1
	movups	[rsp + 56], xmm2
	mov	A1, rbx
	PANGGIL	player_add_item
	movzx	r13d, ax
	mov	edx, ebp
	sar	edx, 16
	mov	ecx, edx
	neg	ecx
	cmovs	ecx, edx
	sub	ecx, r13d
	jz	1f
	mov	eax, ecx
	neg	eax
	test	edx, edx
	cmovns	eax, ecx
	shl	eax, 16
	movzx	A2d, bp
	or	A2d, eax
	mov	A1, r12
	call	send_item_change
	movups	xmm0, [rbx + player_clothing]
	movups	xmm1, [rbx + player_clothing + 16]
	movups	xmm2, [rbx + player_clothing + 24]
	movups	xmm3, [rsp + 56]
	cmpneqps	xmm0, [rsp + 32]
	cmpneqps	xmm1, [rsp + 48]
	cmpneqps	xmm2, xmm3
	orps	xmm0, xmm1
	orps	xmm0, xmm2
	movmskps	eax, xmm0
	test	eax, eax
	jz	1f
	mov	A1, [r12 + EVENT_peer]
	PANGGIL	send_set_clothing
1:	mov	eax, r13d
	LEPAS	88
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR change_backpack

FUNGSI remove_object
	RUANG	104
	PROLOG_SELESAI
	mov	A1, [A1 + EVENT_peer]
	mov	r10, [A1 + PEER_data]
	mov	rax, [r10 + player_current_world]
	test	rax, rax
	jz	1f
	mov	byte ptr [rax + world_dirty], 1
1:	GP_KOSONG	rsp + 32
	mov	dword ptr [rsp + 32 + move_packet_type], 0x0e
	mov	eax, [r10 + player_netid]
	mov	[rsp + 32 + move_packet_netid], eax
	mov	dword ptr [rsp + 32 + move_packet_uid], -1
	mov	[rsp + 32 + move_packet_id], A2d
	lea	A2, [rsp + 32]
	call	send_move_packet
	LEPAS	104
	ret
AKHIR remove_object

.macro KOTAK
	movsd	xmm3, [r8]
	movaps	xmm4, [rip + kali_32]
	mulps	xmm3, [rip + bagi_32]
	roundps	xmm3, xmm3, 1
	mulps	xmm3, xmm4
	addps	xmm4, xmm3
.endm

.macro BUKAN_TUMPUKAN r, id, kiri, kanan, lewat
	cmp	[\r + object_id], \id
	jne	\lewat
	cmp	word ptr [\r + object_count], 200
	jae	\lewat
	movsd	xmm0, [\r + object_pos]
	movaps	xmm1, \kiri
	cmpleps	xmm1, xmm0
	cmpltps	xmm0, \kanan
	andps	xmm0, xmm1
	movmskps	eax, xmm0
	not	eax
	test	al, 3
	jnz	\lewat
.endm

FUNGSI ground_has_room
	PROLOG_SELESAI
	mov	r8, A3
	mov	r9d, A2d
	mov	r10, [A1 + world_objects + VEC_awal]
	mov	r11, [A1 + world_objects + VEC_akhir]
	mov	rax, r11
	sub	rax, r10
	shr	rax, 4
	mov	edx, MAX_OBJEK
	sub	rdx, rax
	mov	eax, 0
	cmovg	eax, edx
	imul	edx, eax, 200
	mov	ecx, r9d
	sar	ecx, 16
	sub	ecx, edx
	jle	3f
	KOTAK
	jmp	2f
1:	BUKAN_TUMPUKAN	r10, r9w, xmm3, xmm4, 4f
	movzx	eax, word ptr [r10 + object_count]
	lea	ecx, [rcx + rax - 200]
4:	add	r10, object_UKURAN
2:	cmp	r10, r11
	jne	1b
	test	ecx, ecx
3:	setle	al
	ret
AKHIR ground_has_room

FUNGSI add_object
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	152
	PROLOG_SELESAI
	mov	rbx, [A1 + EVENT_peer]
	mov	r14d, A2d
	movzx	r15d, A2w
	mov	r8, A3
	mov	rbp, A4
	xor	r13d, r13d
	sar	r14d, 16
	test	r14d, r14d
	jle	.Ljatuh_selesai
	movsx	rax, r15w
	call	a_item
	cmp	word ptr [rax + item_id], 0
	je	.Ljatuh_selesai
	KOTAK
	movaps	[rsp + 32], xmm3
	movaps	[rsp + 48], xmm4
	mov	r8, [r8]
	mov	[rsp + 128], r8
	mov	r12, [rbp + world_objects + VEC_awal]
	jmp	3f
1:	BUKAN_TUMPUKAN	r12, r15w, [rsp + 32], [rsp + 48], 2f
	movzx	ecx, word ptr [r12 + object_count]
	mov	eax, 200
	sub	eax, ecx
	cmp	eax, r14d
	cmovg	eax, r14d
	add	[r12 + object_count], ax
	sub	r14d, eax
	mov	eax, -3
	call	kabar_objek
	test	r14d, r14d
	jz	.Ljatuh_selesai
2:	add	r12, object_UKURAN
3:	cmp	r12, [rbp + world_objects + VEC_akhir]
	jne	1b
4:	lea	A1, [rbp + world_objects]
	mov	rax, [A1 + VEC_akhir]
	sub	rax, [A1]
	xor	r13d, r13d
	cmp	rax, MAX_OBJEK * object_UKURAN
	jae	.Ljatuh_selesai
	mov	A2d, object_UKURAN
	call	t_ruang
	mov	r12, rax
	mov	eax, 200
	cmp	eax, r14d
	cmovg	eax, r14d
	sub	r14d, eax
	mov	[r12 + object_id], r15w
	mov	[r12 + object_count], ax
	mov	rax, [rsp + 128]
	mov	[r12 + object_pos], rax
	mov	eax, [rbp + world_last_object_uid]
	inc	eax
	mov	[rbp + world_last_object_uid], eax
	mov	[r12 + object_uid], eax
	mov	eax, -1
	call	kabar_objek
	test	r14d, r14d
	jnz	4b
.Ljatuh_selesai:
	mov	eax, r13d
	LEPAS	152
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR add_object
SAMA_DENGAN merge_object, add_object

LOKAL kabar_objek
	RUANG	104
	PROLOG_SELESAI
	mov	byte ptr [rbp + world_dirty], 1
	GP_KOSONG	rsp + 32
	mov	dword ptr [rsp + 32 + move_packet_type], 0x0e
	mov	[rsp + 32 + move_packet_netid], eax
	mov	r13d, [r12 + object_uid]
	mov	[rsp + 32 + move_packet_uid], r13d
	movzx	eax, word ptr [r12 + object_count]
	cvtsi2ss	xmm0, eax
	movss	[rsp + 32 + move_packet_count], xmm0
	movzx	eax, word ptr [r12 + object_id]
	mov	[rsp + 32 + move_packet_id], eax
	mov	rax, [r12 + object_pos]
	mov	[rsp + 32 + move_packet_pos], rax
	mov	A1, rbx
	lea	A2, [rsp + 32]
	call	send_move_packet
	LEPAS	104
	ret
AKHIR kabar_objek

FUNGSI add_drop
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	RUANG	48
	PROLOG_SELESAI
	mov	rbx, A1
	mov	ebp, A2d
	mov	[rsp + 32], r8
	mov	r12, r9
	.irp k, 0, 4
	xor	A1d, A1d
	mov	A2d, 16
	PANGGIL	random_range
	cvtsi2ss	xmm0, eax
	addss	xmm0, [rsp + 32 + \k]
	movss	[rsp + 32 + \k], xmm0
	.endr
	mov	A1, rbx
	mov	A2d, ebp
	lea	A3, [rsp + 32]
	mov	A4, r12
	call	add_object
	LEPAS	48
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR add_drop

LOKAL paket_tile
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN_SIDI
	RUANG	88
	PROLOG_SELESAI
#define DEPAN 32
#define EKOR 56
#define PANJANG_EKOR 60
#define ISI 64
#define PANJANG_ISI 72
	mov	rbx, A1
	mov	rbp, A2
	mov	r12, A3
	mov	byte ptr [rbx + world_dirty], 1
	mov	dword ptr [rbp + move_packet_type], 5
	mov	dword ptr [rbp + move_packet_state], 8
	mov	rax, [r12]
	mov	[rsp + DEPAN], rax
	lea	r13, [rsp + DEPAN + 8]
	test	byte ptr [r12 + tile_state + 2], 2
	jz	1f
	mov	eax, [r12 + tile_state]
	mov	[r13], ax
	add	r13, 2
1:	movsx	rax, word ptr [r12 + tile_fg]
	call	a_item
	mov	A1, rax
	PANGGIL	get_type
	mov	[r13], al
	inc	r13
	xor	ecx, ecx
	mov	[rsp + PANJANG_ISI], rcx
	mov	[rsp + EKOR], rcx
	dec	al
	jz	.Lpintu
	dec	al
	jz	.Lpapan
	dec	al
	jz	.Lkunci
	dec	al
	jnz	.Lkirim_tile
	lea	A1, [rbx + world_trees]
	mov	A3d, tree_UKURAN
	mov	A4d, tree_pos
	call	cari_tile
	mov	[rsp + ISI], rax
	xor	ecx, ecx
	mov	dl, 1
	test	rax, rax
	jz	2f
	PANGGIL	ticks
	mov	ecx, eax
	mov	rax, [rsp + ISI]
	sub	ecx, [rax + tree_tick]
	mov	dl, [rax + tree_fruit]
2:	mov	[r13], ecx
	mov	[r13 + 4], dl
	add	r13, 5
	jmp	.Lkirim_tile
.Lpintu:
	mov	byte ptr [rsp + PANJANG_EKOR], 1
	lea	A1, [rbx + world_doors]
	mov	A3d, door_UKURAN
	mov	A4d, door_pos
	call	cari_tile
	jmp	.Llabel
.Lpapan:
	mov	byte ptr [rsp + PANJANG_EKOR], 4
	or	dword ptr [rsp + EKOR], -1
	lea	A1, [rbx + world_signs]
	mov	A3d, sign_UKURAN
	mov	A4d, sign_pos
	call	cari_tile
	test	rax, rax
	jz	.Llabel
	mov	ecx, [rax + sign_unknown]
	mov	[rsp + EKOR], ecx
.Llabel:
	xor	ecx, ecx
	test	rax, rax
	jz	3f
	mov	rdx, [rax]
	mov	[rsp + ISI], rdx
	mov	rcx, [rax + STR_panjang]
	mov	edx, 0x7fff
	cmp	rcx, rdx
	cmova	rcx, rdx
	mov	[rsp + PANJANG_ISI], rcx
3:	mov	[r13], cx
	add	r13, 2
	jmp	.Lkirim_tile
.Lkunci:
	movsx	eax, word ptr [r12 + tile_fg]
	cmp	eax, 4994
	je	4f
	sub	eax, 202
	cmp	eax, 4
	ja	5f
	test	al, 1
	jnz	5f
4:	mov	A1, rbx
	lea	A2, [rbp + move_packet_punch]
	PANGGIL	world_lock_area_at
	xor	ecx, ecx
	xor	edx, edx
	xor	r8d, r8d
	test	rax, rax
	jz	6f
	mov	cl, [rax + lock_area_flags]
	mov	edx, [rax + lock_area_owner]
	lea	r9, [rax + lock_area_access]
	jmp	7f
5:	test	byte ptr [r12 + tile_state + 2], 0x80
	setnz	byte ptr [rbx + world_is_public]
	mov	cl, [rbx + world_lock_state]
	mov	edx, [rbx + world_owner]
	lea	r9, [rbx + world_access]
7:	mov	rax, [r9]
	mov	r8, [r9 + VEC_akhir]
	mov	[rsp + ISI], rax
	sub	r8, rax
	mov	[rsp + PANJANG_ISI], r8
	shr	r8, 2
6:	mov	[r13], cl
	mov	[r13 + 1], edx
	mov	[r13 + 5], r8d
	add	r13, 9
.Lkirim_tile:
	xor	A1d, A1d
	lea	rax, [rsp + DEPAN - move_packet_UKURAN]
	mov	A2, r13
	sub	A2, rax
	add	A2, [rsp + PANJANG_ISI]
	mov	eax, [rsp + PANJANG_EKOR]
	add	A2, rax
	mov	A3d, 1
	PANGGIL	enet_packet_create
	test	rax, rax
	jz	8f
	mov	r12, rax
	mov	A1, [rax + PAKET_data]
	mov	A2, rbp
	call	write_state
	mov	rdi, [r12 + PAKET_data]
	add	rdi, move_packet_UKURAN
	lea	rsi, [rsp + DEPAN]
	mov	rcx, r13
	sub	rcx, rsi
	call	a_salin
	mov	rsi, [rsp + ISI]
	mov	rcx, [rsp + PANJANG_ISI]
	call	a_salin
	lea	rsi, [rsp + EKOR]
	mov	ecx, [rsp + PANJANG_EKOR]
	call	a_salin
	mov	rax, r12
8:	LEPAS	88
	PULIH_SIDI
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR paket_tile

LOKAL cari_tile
	PROLOG_SELESAI
	mov	r10, A3
	lea	r8, [rbp + move_packet_punch]
	call	a_tile
	mov	A2d, eax
	mov	A3, r10
	jmp	a_cari
AKHIR cari_tile

FUNGSI send_tile_update
	PROLOG_SELESAI
	GP_ARG	rax, A2, 0
	mov	r10, A1
	mov	rcx, r9
	mov	A2, rax
	jmp	ubah_tile
AKHIR send_tile_update

LOKAL ubah_tile
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, [r10 + EVENT_peer]
	call	paket_tile
	mov	rbx, [rbx + PEER_data]
	jmp	.Lsiar_dunia
AKHIR ubah_tile

FUNGSI broadcast_tile_update
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	call	paket_tile
	mov	A2, rax
	mov	A1, rbx
	jmp	.Lsiar
AKHIR broadcast_tile_update

FUNGSI broadcast_lock_packet
	PROLOG_SELESAI
	lea	rax, [rip + a_siar]
	jmp	paket_kunci
AKHIR broadcast_lock_packet

LOKAL paket_kunci
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	RUANG	112
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, rax
	mov	rax, [A4]
	AMBIL5Q	rbp, 136
	GP_KOSONG	rsp + 48
	mov	dword ptr [rsp + 48 + move_packet_type], 0x0f
	mov	[rsp + 48 + move_packet_netid], A2d
	mov	dword ptr [rsp + 48 + move_packet_state], 8
	mov	[rsp + 48 + move_packet_id], A3d
	mov	[rsp + 48 + move_packet_punch], rax
	mov	r10, [rbp + VEC_awal]
	mov	r11, [rbp + VEC_akhir]
	xor	A2d, A2d
	jmp	2f
1:	cmp	dword ptr [r10], WORLD_TILES
	adc	A2d, 0
	add	r10, 4
2:	cmp	r10, r11
	jne	1b
	mov	[rsp + 48 + move_packet_uid], A2d
	add	A2d, A2d
	mov	[rsp + 48 + move_packet_size], A2d
	add	A2d, move_packet_UKURAN
	xor	A1d, A1d
	mov	A3d, 1
	PANGGIL	enet_packet_create
	test	rax, rax
	jz	5f
	mov	[rsp + 32], rax
	mov	A1, [rax + PAKET_data]
	lea	A2, [rsp + 48]
	call	write_state
	mov	rax, [rsp + 32]
	mov	rcx, [rax + PAKET_data]
	add	rcx, move_packet_UKURAN
	mov	r10, [rbp + VEC_awal]
	mov	r11, [rbp + VEC_akhir]
	jmp	4f
3:	mov	edx, [r10]
	add	r10, 4
	cmp	edx, WORLD_TILES
	jae	4f
	mov	[rcx], dx
	add	rcx, 2
4:	cmp	r10, r11
	jne	3b
5:	mov	A1, rbx
	mov	A2, rax
	xor	A3d, A3d
	xor	A4d, A4d
	mov	rax, r12
	LEPAS	112
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	jmp	rax
AKHIR paket_kunci

FUNGSI send_particle_effect
	SIMPAN	rbx
	RUANG	96
	PROLOG_SELESAI
	mov	rax, [A1 + EVENT_peer]
	mov	rbx, [rax + PEER_data]
	mov	rax, r8
	movss	xmm1, [rsp + 144]
#define NOMOR r9d
	GP_KOSONG	rsp + 32
	mov	dword ptr [rsp + 32 + move_packet_type], 0x11
	mov	[rsp + 32 + move_packet_netid], NOMOR
	mov	[rsp + 32 + move_packet_id], NOMOR
	mov	[rsp + 32 + move_packet_speed], rax
	mov	rax, [A2]
	mov	[rsp + 32 + move_packet_pos], rax
	movss	[rsp + 32 + move_packet_unknown], xmm1
	xor	A2d, A2d
	cmp	byte ptr [rip + net_settings_now + net_settings_effect_unreliable], 1
	adc	A2d, 0
	lea	A1, [rsp + 32]
	call	a_paket
	LEPAS	64
	jmp	.Lsiar_dunia
AKHIR send_particle_effect

.macro PARTIKEL
	mov	r8, rax
	movss	[rsp + 32], xmm1
	call	send_particle_effect
.endm

FUNGSI remove_fire
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	RUANG	56
	PROLOG_SELESAI
	mov	rbx, A1
	GP_ARG	rbp, A2, 88
	mov	r12, r8
	mov	r13, r9
	xor	r9d, r9d
	movsd	xmm0, [rbp + move_packet_punch]
	mulps	xmm0, [rip + kali_32]
	movsd	[rsp + 40], xmm0
	lea	A2, [rsp + 40]
	mov	rax, 0x4315000000000000
	xorps	xmm1, xmm1
	PARTIKEL
	and	byte ptr [r12 + tile_state + 3], 0xef
	mov	A1, r13
	mov	A2, rbp
	mov	A3, r12
	mov	r10, rbx
	call	ubah_tile
	mov	r12, [rbx + EVENT_peer]
	mov	r13, [r12 + PEER_data]
	inc	word ptr [r13 + player_fires_removed]
	movzx	eax, word ptr [r13 + player_fires_removed]
	xor	edx, edx
	mov	ecx, 100
	div	ecx
	test	edx, edx
	jnz	1f
	mov	A1, r12
	lea	A2, [rip + pahlawan]
	xor	A3d, A3d
	xor	A4d, A4d
	PANGGIL	send_console_message
	mov	A1, r13
	mov	A2, rbx
	mov	A3d, 3090 | 1 << 16
	PANGGIL	player_give
1:	mov	A1, r13
	mov	A2, rbx
	mov	A3d, 1
	LEPAS	56
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	LOMPAT	player_add_xp
AKHIR remove_fire

FUNGSI fireworks
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	RUANG	80
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	xor	ebp, ebp
1:	mov	A1d, 0x25
	mov	A2d, 0x28
	cmp	ebp, 3
	jb	2f
	mov	A1d, 260
	mov	A2d, 2200
2:	PANGGIL	random_range
	cvtsi2ss	xmm0, eax
	movss	[rsp + 48 + rbp * 4], xmm0
	inc	ebp
	cmp	ebp, 6
	jb	1b
	xor	ebp, ebp
3:	mov	eax, [rsp + 48 + rbp * 4]
	lea	rcx, [rip + warna]
	mov	ecx, [rcx + rbp * 4]
	shl	rax, 32
	or	rax, rcx
	movss	xmm1, [rsp + 60 + rbp * 4]
	mov	A1, rbx
	mov	A2, r12
	imul	r9d, ebp, 200
	PARTIKEL
	inc	ebp
	cmp	ebp, 3
	jb	3b
	LEPAS	80
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR fireworks

A_STRING pahlawan, "`oI'm so good at fighting fires, I rescused this `2Highly Combustible Box``!"
	.section .rdata, "dr"
	.p2align 4
kali_32:	.float	32, 32, 32, 32
bagi_32:	.float	0.03125, 0.03125, 0.03125, 0.03125
warna:	.float	179, 190, 124
	.text
