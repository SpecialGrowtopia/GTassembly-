#include "tiles.inc"

#define PINTU_UTAMA 6
#define BATU_DASAR 8
#define BUKA_UMUM 0x80

FUNGSI get_type
	PROLOG_SELESAI
	movzx	ecx, byte ptr [A1 + item_type]
.Ljenis:
	xor	eax, eax
	cmp	ecx, 0x3f
	ja	1f
	lea	rdx, [rip + bentuk]
	movzx	eax, byte ptr [rdx + rcx]
1:	ret
AKHIR get_type

FUNGSI world_format_tile_kinds
	PROLOG_SELESAI
	LETAK	r8, item_table
	mov	r9, [r8 + VEC_akhir]
	mov	r8, [r8]
	sub	r9, r8
	shr	r9, 6
	cmp	r9, [rip + diketahui]
	jne	1f
	lea	rax, [rip + jenis]
	ret
1:	mov	[rip + diketahui], r9
	lea	r11, [rip + jenis]
	xor	r10d, r10d
	xor	eax, eax
	test	r9, r9
	jz	4f
2:	mov	rcx, r10
	cmp	r10, r9
	jb	3f
	xor	ecx, ecx
3:	shl	rcx, 6
	movzx	ecx, byte ptr [r8 + rcx + item_type]
	call	.Ljenis
4:	mov	[r11 + r10], al
	inc	r10d
	cmp	r10d, 65536
	je	5f
	test	r9, r9
	jnz	2b
	jmp	4b
5:	mov	rax, r11
	ret
AKHIR world_format_tile_kinds

.macro BLOB nama, penulis, byte
	FUNGSI	\nama
	PROLOG_SELESAI
	.ifnb \byte
	mov	eax, \byte
	.endif
	lea	r10, [rip + .Lblob_\penulis]
	jmp	blob
	AKHIR	\nama
.endm

.macro PANJANG_LABEL A
	mov	r11d, 0x7fff
	mov	rax, [\A + STR_panjang]
	cmp	rax, r11
	cmova	rax, r11
.endm

LOKAL tulis_objek
	PROLOG_SELESAI
	mov	ecx, [rbp]
	mov	rdx, [rbp + object_pos]
	mov	[rax], cx
	mov	[rax + 2], rdx
	shr	ecx, 16
	mov	edx, [rbp + object_uid]
	mov	[rax + 10], cx
	mov	[rax + 12], edx
	ret
AKHIR tulis_objek

LOKAL label
	RUANG	40
	PROLOG_SELESAI
	mov	r10, rax
	PANJANG_LABEL rbp
	mov	[r10], ax
	lea	rcx, [r10 + rax + 2]
	mov	[rsp + 32], rcx
	mov	A3, rax
	mov	A2, [rbp]
	lea	A1, [r10 + 2]
	PANGGIL	memcpy
	mov	rax, [rsp + 32]
	LEPAS	40
	ret
AKHIR label

#define SELA 4096
FUNGSI world_serialize
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	88
	PROLOG_SELESAI
	mov	[rsp + 32], A1
	mov	rbx, A2
	call	world_format_tile_kinds
	mov	r13, rax
	PANGGIL	ticks
	mov	[rsp + 60], eax

	mov	rcx, [rbx + world_lock_areas]
	mov	r8, [rbx + world_lock_areas + VEC_akhir]
	cmp	rcx, r8
	je	4f
	lea	r9, [rip + gembok_di]
	pxor	xmm0, xmm0
	xor	eax, eax
1:	movaps	[r9 + rax], xmm0
	add	eax, 16
	cmp	eax, TILE * 2
	jne	1b
	mov	r10, rcx
	xor	r11d, r11d
2:	inc	r11d
	movq	xmm0, qword ptr [r10 + lock_area_pos]
	call	b_tile_of
	js	3f
	cmp	word ptr [r9 + rax * 2], 0
	jne	3f
	mov	[r9 + rax * 2], r11w
3:	add	r10, lock_area_UKURAN
	cmp	r10, r8
	jne	2b
4:
	mov	eax, 64 + TILE * 11 + SELA
	add	rax, [rbx + world_name + STR_panjang]
	add	rax, [rbx + world_objects + VEC_akhir]
	sub	rax, [rbx + world_objects]
	add	rax, [rbx + world_trees + daftar_values + VEC_akhir]
	sub	rax, [rbx + world_trees + daftar_values]
	mov	rcx, [rbx + world_doors + daftar_values]
	jmp	2f
1:	add	rax, [rcx + door_label + STR_panjang]
	add	rax, 3
	add	rcx, door_UKURAN
2:	cmp	rcx, [rbx + world_doors + daftar_values + VEC_akhir]
	jne	1b
	mov	rcx, [rbx + world_signs + daftar_values]
	jmp	2f
1:	add	rax, [rcx + sign_label + STR_panjang]
	add	rax, 6
	add	rcx, sign_UKURAN
2:	cmp	rcx, [rbx + world_signs + daftar_values + VEC_akhir]
	jne	1b
	mov	[rsp + 48], rax
	mov	A1, rax
	PANGGIL	OPERATOR_NEW
	mov	[rsp + 40], rax
	mov	r15d, SELA

	mov	r14, [rbx + world_name + STR_panjang]
	xor	ecx, ecx
	mov	[rax], rcx
	mov	[rax + 6], r14w
	lea	rbp, [rax + 8]
	mov	A1, rbp
	mov	A2, [rbx + world_name]
	mov	A3, r14
	PANGGIL	memcpy
	add	rbp, r14
	movups	xmm0, [rip + ukuran]
	movups	[rbp], xmm0
	mov	byte ptr [rbp + 16], 0
	add	rbp, 17

	mov	r12, [rbx + world_blocks]
	mov	r14, [rbx + world_blocks + VEC_akhir]
	jmp	2f
.Lubin:
	mov	rax, [r12]
	mov	[rbp], rax
	mov	rdx, rax
	shr	rdx, 32
	mov	[rbp + 8], dx
	shr	edx, 16
	and	edx, AREA
	lea	rbp, [rbp + rdx + 8]
	movzx	ecx, ax
	movzx	ecx, byte ptr [r13 + rcx]
	test	ecx, ecx
	jnz	.Ltambahan
.Lberikut:
	add	r12, tile_UKURAN
2:	cmp	r12, r14
	jne	.Lubin

	xor	ecx, ecx
	mov	[rbp], rcx
	mov	[rbp + 8], ecx
	mov	r12, rbp
	lea	rax, [rbp + 20]
	mov	rbp, [rbx + world_objects]
	mov	r8, [rbx + world_objects + VEC_akhir]
	mov	rcx, r8
	sub	rcx, rbp
	shr	rcx, 4
	mov	[r12 + 12], ecx
	mov	ecx, [rbx + world_last_object_uid]
	mov	[r12 + 16], ecx
	jmp	2f
1:	call	tulis_objek
	add	rax, 16
	add	rbp, object_UKURAN
2:	cmp	rbp, r8
	jne	1b
	mov	rcx, [rsp + 40]
	mov	rdx, [rsp + 48]
	add	rdx, rcx
	mov	r8, rax
	mov	rax, [rsp + 32]
	mov	[rax], rcx
	mov	[rax + VEC_akhir], r8
	mov	[rax + VEC_ujung], rdx
	PULANG	88, 6

.Ltambahan:
	mov	[rbp], cl
	inc	rbp
	cmp	ecx, 4
	ja	.Lberikut
	mov	edx, r12d
	sub	edx, [rbx + world_blocks]
	imul	edx, edx, 52429
	shr	edx, 19
	mov	[rsp + 56], edx
	cmp	ecx, 3
	je	.Lgembok
	ja	.Lpohon
	cmp	ecx, 2
	je	.Lpapan

	cmp	ax, PINTU_UTAMA
	jne	1f
	mov	eax, edx
	BAGI100	ecx
	imul	eax, ecx, 100
	sub	edx, eax
	shl	ecx, 5
	shl	edx, 5
	cvtsi2ss xmm0, edx
	cvtsi2ss xmm1, ecx
	unpcklps xmm0, xmm1
	movq	qword ptr [rbx + world_spawn], xmm0
1:	lea	A1, [rbx + world_doors]
	mov	A2d, [rsp + 56]
	mov	A3d, J_PINTU
	call	b_data
	test	rax, rax
	jz	.Lberikut
	xchg	rbp, rax
	call	label
	mov	byte ptr [rax], 0
	lea	rbp, [rax + 1]
	jmp	.Lberikut
.Lpapan:
	lea	A1, [rbx + world_signs]
	mov	A2d, edx
	mov	A3d, J_PAPAN
	call	b_data
	test	rax, rax
	jz	.Lberikut
	xchg	rbp, rax
	call	label
	mov	ecx, [rbp + sign_unknown]
	mov	[rax], ecx
	lea	rbp, [rax + 4]
	jmp	.Lberikut
.Lpohon:
	lea	A1, [rbx + world_trees]
	mov	A2d, edx
	mov	A3d, J_POHON
	call	b_data
	test	rax, rax
	jz	.Lberikut
	mov	ecx, [rsp + 60]
	sub	ecx, [rax + tree_tick]
	mov	[rbp], ecx
	movzx	ecx, byte ptr [rax + tree_fruit]
	mov	[rbp + 4], cl
	add	rbp, 5
	jmp	.Lberikut

.Lgembok:
	movzx	eax, ax
	call	b_petak
	jbe	1f
	movzx	eax, byte ptr [r12 + tile_state + 2]
	shr	eax, 7
	cmp	[rbx + world_is_public], al
	je	3f
	mov	[rbx + world_is_public], al
	mov	byte ptr [rbx + world_dirty], 1
3:	movzx	edx, byte ptr [rbx + world_lock_state]
	mov	ecx, [rbx + world_owner]
	lea	r8, [rbx + world_access]
	jmp	2f
1:	mov	eax, edx
	xor	edx, edx
	xor	ecx, ecx
	lea	r8, [rip + tanpa_akses]
	mov	r9, [rbx + world_lock_areas]
	cmp	r9, [rbx + world_lock_areas + VEC_akhir]
	je	2f
	lea	r10, [rip + gembok_di]
	movzx	eax, word ptr [r10 + rax * 2]
	test	eax, eax
	jz	2f
	imul	eax, eax, lock_area_UKURAN
	lea	r8, [r9 + rax - lock_area_UKURAN + lock_area_access]
	movzx	edx, byte ptr [r8 - lock_area_access + lock_area_flags]
	mov	ecx, [r8 - lock_area_access + lock_area_owner]
2:	mov	r9, [r8 + VEC_akhir]
	sub	r9, [r8]
	lea	rax, [r9 + 9]
	sub	r15, rax
	js	.Lperluas
3:	mov	[rbp], dl
	mov	[rbp + 1], ecx
	mov	eax, r9d
	shr	eax, 2
	mov	[rbp + 5], eax
	lea	r10, [rbp + 9]
	lea	rbp, [r10 + r9]
	mov	A2, [r8]
	mov	A3, r9
	mov	A1, r10
	PANGGIL	memcpy
	jmp	.Lberikut
.Lperluas:
	mov	[rsp + 64], edx
	mov	[rsp + 68], ecx
	mov	[rsp + 72], r8
	mov	rcx, [rsp + 48]
	add	rax, rcx
	add	r15, rax
	add	rax, rcx
	mov	[rsp + 48], rax
	mov	A1, rax
	PANGGIL	OPERATOR_NEW
	mov	r10, [rsp + 40]
	mov	[rsp + 40], rax
	mov	[rsp + 80], r10
	mov	A3, rbp
	sub	A3, r10
	lea	rbp, [rax + A3]
	mov	A2, r10
	mov	A1, rax
	PANGGIL	memcpy
	mov	A1, [rsp + 80]
	PANGGIL	OPERATOR_DELETE
	mov	edx, [rsp + 64]
	mov	ecx, [rsp + 68]
	mov	r8, [rsp + 72]
	mov	r9, [r8 + VEC_akhir]
	sub	r9, [r8]
	jmp	3b
AKHIR world_serialize

FUNGSI world_forget_tile
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	RUANG	32
	PROLOG_SELESAI
	lea	rbx, [A1 + world_doors]
	mov	ebp, A2d
	xor	r12d, r12d
	cmp	ebp, TILE
	jae	4f
1:	mov	rax, [rbx + daftar_values]
	cmp	rax, [rbx + daftar_values + VEC_akhir]
	je	3f
	cmp	byte ptr [rbx + daftar_stale], 0
	jne	2f
	mov	rax, [rbx + daftar_at]
	cmp	word ptr [rax + rbp * 2], 0
	je	3f
2:	mov	A1, rbx
	mov	A2d, ebp
	lea	rax, [rip + urutan]
	mov	A3d, [rax + r12 * 4]
	call	b_buang
3:	add	rbx, daftar_UKURAN
	inc	r12d
	cmp	r12d, 5
	jne	1b
4:	KELUAR	32, 3
AKHIR world_forget_tile

LOKAL undi
	PROLOG_SELESAI
	movabs	rax, 0x9e3779b97f4a7c15
	add	rbp, rax
	mov	rax, rbp
	shr	rax, 30
	xor	rax, rbp
	movabs	rcx, 0xbf58476d1ce4e5b9
	imul	rax, rcx
	mov	rcx, rax
	shr	rcx, 27
	xor	rax, rcx
	movabs	rcx, 0x94d049bb133111eb
	imul	rax, rcx
	mov	rcx, rax
	shr	rcx, 31
	xor	rax, rcx
	ret
AKHIR undi

FUNGSI generate_world
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	144
	PROLOG_SELESAI
	mov	rbx, A1
	movabs	rbp, 14695981039346656037
	movabs	r8, 1099511628211
	mov	rcx, [rbx + world_name]
	mov	rdx, [rbx + world_name + STR_panjang]
	add	rdx, rcx
	jmp	2f
1:	movzx	eax, byte ptr [rcx]
	inc	rcx
	xor	rbp, rax
	imul	rbp, r8
2:	cmp	rcx, rdx
	jne	1b
	call	undi
	xor	edx, edx
	mov	ecx, TILE / 100 - 4 - 2
	div	rcx
	lea	r12d, [rdx + 2]

	mov	rax, [rbx + world_blocks]
	mov	rcx, [rbx + world_blocks + VEC_akhir]
	sub	rcx, rax
	cmp	rcx, TILE * tile_UKURAN
	je	3f
	mov	A1d, TILE * tile_UKURAN
	PANGGIL	OPERATOR_NEW
	lea	rcx, [rax + TILE * tile_UKURAN]
	xchg	[rbx + world_blocks], rax
	mov	[rbx + world_blocks + VEC_akhir], rcx
	mov	[rbx + world_blocks + VEC_ujung], rcx
	mov	A1, rax
	PANGGIL	OPERATOR_DELETE
3:	mov	A1, [rbx + world_blocks]
	xor	A2d, A2d
	mov	A3d, TILE * tile_UKURAN
	PANGGIL	memset

	mov	r14, [rbx + world_blocks]
	add	r14, 3700 * tile_UKURAN
	mov	r13d, 3700
4:	mov	eax, BATU_DASAR
	cmp	r13d, 5400
	jae	7f
	cmp	r13d, 3800
	jb	6f
	cmp	r13d, 5000
	je	6f
	ja	5f
	call	undi
	shr	rax, 1
	movabs	rcx, 0x86bca1af286bca1b
	imul	rax, rcx
	movabs	rcx, 0xd79435e50d79435
	cmp	rax, rcx
	mov	eax, 10
	jbe	7f
	jmp	6f
5:	call	undi
	and	eax, 7
	cmp	eax, 3
	mov	eax, 4
	jb	7f
6:	mov	eax, 2
7:	or	eax, 14 << 16
	mov	[r14], eax
	add	r14, tile_UKURAN
	inc	r13d
	cmp	r13d, TILE
	jne	4b
	lea	eax, [r12 + r12 * 4]
	add	rax, rax
	add	rax, [rbx + world_blocks]
	mov	word ptr [rax + 3600 * tile_UKURAN], PINTU_UTAMA
	mov	word ptr [rax + 3700 * tile_UKURAN], BATU_DASAR

	lea	A1, [rbx + world_doors]
	mov	A2d, J_PINTU
	call	b_bersih
	lea	r10, [rsp + 32]
	mov	ecx, 3
	call	b_teks_kosong
	mov	byte ptr [rsp + 32 + STR_panjang], 4
	mov	dword ptr [rsp + 32 + STR_lokal], 0x54495845
	cvtsi2ss xmm0, r12d
	movss	dword ptr [rsp + 32 + door_pos], xmm0
	mov	dword ptr [rsp + 32 + door_pos + 4], 0x42100000
	lea	A1, [rbx + world_doors]
	lea	A2, [rsp + 32]
	mov	A3d, J_PINTU
	call	b_tambah
	KELUAR	144, 5
AKHIR generate_world

FUNGSI door_mover
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	movq	xmm0, qword ptr [A2]
	call	b_tile_of
	js	7f
	cmp	eax, TILE - 100
	jae	7f
	lea	rbp, [rax + rax * 4]
	add	rbp, rbp
	add	rbp, [rbx + world_blocks]
	mov	eax, [rbp + tile_fg]
	or	eax, [rbp + 100 * tile_UKURAN + tile_fg]
	test	ax, ax
	jnz	7f
	mov	rcx, [rbx + world_blocks]
	mov	rdx, [rbx + world_blocks + VEC_akhir]
	xor	eax, eax
1:	cmp	word ptr [rcx + tile_fg], PINTU_UTAMA
	je	2f
	inc	eax
	add	rcx, tile_UKURAN
	cmp	rcx, rdx
	jne	1b
	jmp	4f
2:	mov	word ptr [rcx + tile_fg], 0
	cmp	eax, TILE - 100
	jae	3f
	cmp	word ptr [rcx + 100 * tile_UKURAN + tile_fg], BATU_DASAR
	jne	3f
	mov	word ptr [rcx + 100 * tile_UKURAN + tile_fg], 0
3:	lea	A1, [rbx + world_doors]
	mov	A2d, eax
	mov	A3, r12
	mov	A4d, J_PINTU
	call	b_pindah
4:	mov	word ptr [rbp + tile_fg], PINTU_UTAMA
	mov	word ptr [rbp + 100 * tile_UKURAN + tile_fg], BATU_DASAR
	mov	eax, 1
	jmp	9f
7:	xor	eax, eax
9:	KELUAR	32, 3
AKHIR door_mover

FUNGSI world_blast_thermonuclear
	SIMPAN	rbx
	SIMPAN	rbp
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	rcx, [rbx + world_blocks]
	xor	edx, edx
	jmp	3f
1:	movzx	eax, word ptr [rcx]
	cmp	eax, PINTU_UTAMA
	je	2f
	cmp	eax, BATU_DASAR
	je	2f
	mov	[rcx], rdx
	mov	[rcx + 8], dx
2:	add	rcx, tile_UKURAN
3:	cmp	rcx, [rbx + world_blocks + VEC_akhir]
	jne	1b
	lea	A1, [rbx + world_doors]
	lea	A2, [rip + 7f]
	mov	A3d, J_PINTU
	mov	A4, [rbx + world_blocks]
	call	b_saring
	mov	ebp, 4
4:	lea	r10, [rip + urutan]
	mov	A2d, [r10 + rbp * 4]
	imul	eax, ebp, daftar_UKURAN
	lea	A1, [rbx + rax + world_doors]
	call	b_bersih
	dec	ebp
	jnz	4b
	mov	byte ptr [rbx + world_dirty], 1
	mov	A1, rbx
	PANGGIL	world_clear_world_lock
	jmp	6f
5:	mov	A1, rbx
	PANGGIL	world_remove_lock_area
6:	mov	A2, [rbx + world_lock_areas]
	cmp	A2, [rbx + world_lock_areas + VEC_akhir]
	jne	5b
	mov	A1, rbx
	PANGGIL	world_refresh_lock_area_map
	KELUAR	40, 2
7:	test	eax, eax
	js	8f
	lea	rcx, [rax + rax * 4]
	cmp	word ptr [r14 + rcx * 2], PINTU_UTAMA
	setne	al
	cmp	al, 1
	ret
8:	cmp	eax, eax
	ret
AKHIR world_blast_thermonuclear

	DATA_TETAP
	.p2align 4
ukuran:	.long	100, 60
	.short	TILE
	.long	0
	.short	0
bentuk:	.byte	0, 0, 1, 3, 0, 0, 0, 0, 0, 0, 2, 0, 0, 1, 0, 0
	.byte	0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 8, 0, 9, 0, 0, 0, 0, 0, 0, 0, 0, 0
	.byte	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0x17, 0x18, 0
urutan:	.long	J_PINTU, J_ACAK, J_PAPAN, J_POHON, J_PENYEDIA
tanpa_akses: .long 0, 0, 0, 0, 0, 0
#if lock_area_pos != 0 || world_random_blocks != world_doors + daftar_UKURAN || world_signs != world_doors + 2 * daftar_UKURAN || world_trees != world_doors + 3 * daftar_UKURAN || world_providers != world_doors + 4 * daftar_UKURAN
#error urutan daftar di struct world berubah
#endif
	.bss
	.p2align 4
gembok_di: .skip TILE * 2
jenis:	.skip	65536
diketahui: .skip 8
	.text
