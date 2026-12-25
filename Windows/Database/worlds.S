#include "database.inc"

#define UBIN 6000
#define FIRST_WALL_SECOND 1000000000
#define MAX_SAVED_OBJECTS 4095
#define LABEL_LIMIT_AT (8 << 20)
#define AUTOSAVE_SECONDS 30
#define TICKS ticks
#define TILE_KINDS world_format_tile_kinds
#define GENERATE_WORLD generate_world
#define SIMPAN_SEMUA player_save_all
#define SIMPAN_DUNIA world_save
#define HAPUS_DUNIA world_destroy
#define DETAK_CACHE world_store_tick
#define TAKE_SNAPSHOT take_snapshot
#define TIME _time64

#define PINTU 1
#define PAPAN 2
#define BENIH 4
#define MESIN 9
#define BERISI (1 << PINTU | 1 << PAPAN | 1 << BENIH)
#define PORTAL 0x1a

#define UNSTORED 0
#define PENDING 1
#define STORED 2
#define FAILED 3

#define DAFTAR_at 24
#define DAFTAR_stale 48
#define DAFTAR_unique 49
#define DAFTAR_UKURAN 56

#define BARIS_panjang world_snapshot_UKURAN
#define BARIS_UKURAN (world_snapshot_UKURAN + 48)
#define BLOB_awal world_snapshot_access

#define TIKET_dipakai 8
#define TIKET_lemah 12
#define TIKET_isi 16
#define TIKET_status (TIKET_isi + world_ticket_state)
#define TIKET_UKURAN (TIKET_isi + world_ticket_UKURAN)

	DATA_TETAP
	.p2align 2

#define JENIS(ukuran, pos, teks) ((ukuran) | (pos) << 8 | (teks) << 16)
#define J_PINTU JENIS(door_UKURAN, door_pos, 3)
#define J_PAPAN JENIS(sign_UKURAN, sign_pos, 1)
#define J_POHON JENIS(tree_UKURAN, tree_pos, 0)
#define J_PENYEDIA JENIS(provider_UKURAN, provider_pos, 0)
unsur:	.long	J_PINTU, PINTU
	.long	JENIS(random_block_UKURAN, random_block_pos, 0), 0
	.long	J_PAPAN, PAPAN
	.long	J_POHON, BENIH
	.long	J_PENYEDIA, MESIN
ikat_kolom:
	IKAT	BIND_LONG, world_snapshot_owner
	IKAT	BIND_LONG, world_snapshot_weather_id
	IKAT	BIND_LONG, world_snapshot_is_public
	IKAT	BIND_LONG, world_snapshot_lock_state
	IKAT	BIND_LONG, world_snapshot_minimum_entry_level
	IKAT	BIND_LONG, world_snapshot_tempo
	IKAT	BIND_LONG, world_snapshot_world_timer
	IKAT	C_VEKTOR, world_snapshot_access
	IKAT_PANJANG	(BARIS_panjang)
	IKAT	C_VEKTOR, world_snapshot_access_offers
	IKAT_PANJANG	(BARIS_panjang+8)
	IKAT	C_VEKTOR, world_snapshot_lock_areas
	IKAT_PANJANG	(BARIS_panjang+16)
	IKAT	C_VEKTOR, world_snapshot_blocks
	IKAT_PANJANG	(BARIS_panjang+24)
	IKAT	C_VEKTOR, world_snapshot_objects
	IKAT_PANJANG	(BARIS_panjang+32)
	IKAT	C_VEKTOR, world_snapshot_extras
	IKAT_PANJANG	(BARIS_panjang+40)
	IKAT_SELESAI
	DATA_TETAP
ikat_simpan:
	IKAT	C_TEKS, world_snapshot_name
	IKAT	BIND_LONG, world_snapshot_owner
	IKAT	BIND_LONG, world_snapshot_weather_id
	IKAT	BIND_LONG, world_snapshot_is_public
	IKAT	BIND_LONG, world_snapshot_lock_state
	IKAT	BIND_LONG, world_snapshot_minimum_entry_level
	IKAT	BIND_LONG, world_snapshot_tempo
	IKAT	BIND_LONG, world_snapshot_world_timer
	IKAT	C_VEKTOR, world_snapshot_access
	IKAT	C_VEKTOR, world_snapshot_access_offers
	IKAT	C_VEKTOR, world_snapshot_lock_areas
	IKAT	C_VEKTOR, world_snapshot_blocks
	IKAT	C_VEKTOR, world_snapshot_objects
	IKAT	C_VEKTOR, world_snapshot_extras
	IKAT_SELESAI

SQL sql_baca, "SELECT owner, weather, is_public, lock_state, minimum_entry_level, tempo, world_timer, access_list, access_offers, tile_locks, blocks, objects, extras FROM world WHERE name = ? LIMIT 1"
SQL sql_ada, "SELECT 1 FROM world WHERE name = ? LIMIT 1"
SQL sql_simpan, "INSERT INTO world (name, owner, weather, is_public, lock_state, minimum_entry_level, tempo, world_timer, access_list, access_offers, tile_locks, blocks, objects, extras) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?) ON DUPLICATE KEY UPDATE owner = VALUES(owner), weather = VALUES(weather), is_public = VALUES(is_public), lock_state = VALUES(lock_state), minimum_entry_level = VALUES(minimum_entry_level), tempo = VALUES(tempo), world_timer = VALUES(world_timer), access_list = VALUES(access_list), access_offers = VALUES(access_offers), tile_locks = VALUES(tile_locks), blocks = VALUES(blocks), objects = VALUES(objects), extras = VALUES(extras)"

RESEP kunci_dunia
	TEKS	"world:"
	TEKS_STR 0
RESEP_SELESAI
RESEP gagal_memuat
	TEKS	"gagal memuat world "
	TEKS_STR 0
	TEKS	": "
	TEKS_DARI 1
RESEP_SELESAI
RESEP data_rusak
	TEKS	"world "
	TEKS_STR 0
	TEKS	": data rusak dilewati:"
	TEKS_STR 1
RESEP_SELESAI
RESEP dibuang
	TEKS	"world "
	TEKS_STR 0
	TEKS	" dibuang dari memori sebelum tersimpan: database menolak tulisan"
RESEP_SELESAI

RESEP rusak_akses
	TEKS	" access_list"
RESEP_SELESAI
RESEP rusak_tawaran
	TEKS	" access_offers"
RESEP_SELESAI
RESEP rusak_blocks
	TEKS	" blocks (terbaca "
	ANGKA_I64 0
	TEKS	" tile)"
RESEP_SELESAI
RESEP rusak_id
	TEKS	" "
	ANGKA_I64 0
	TEKS	" id item di luar items.dat"
RESEP_SELESAI
RESEP rusak_extras
	TEKS	" extras"
RESEP_SELESAI
RESEP rusak_gembok
	TEKS	" tile_locks"
RESEP_SELESAI
RESEP rusak_objek
	TEKS	" "
	ANGKA_I64 0
	TEKS	" objek"
RESEP_SELESAI

	DATA_TETAP
sibuk:	.asciz	"World sedang tidak bisa dibuka. Coba lagi sebentar lagi."

	DATA_ALAMAT
	.quad	0, 0
tiket_virtual:
	.quad	tiket_kosong, buang_alamat, tiket_buang_isi, buang_alamat, tiket_kosong
pasangan_simpan:
	.quad	lepas_pekerjaan, tulis_baris

	.data
	.p2align 3
sedang_disimpan:.quad	0
cache:		.quad	0, 0, 0
giliran:	.quad	0
detik_terakhir:	.long	0
detik_nyala:	.long	0
sudah_detik:	.byte	0
sudah_nyala:	.byte	0
	.text

FUNGSI world_format_wall_clock_init
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	PANGGIL	TICKS
	mov	r12d, eax
	cmp	byte ptr [rip + sudah_nyala], 0
	jne	1f
	xor	A1d, A1d
	PANGGIL	TIME
	mov	ecx, FIRST_WALL_SECOND
	cmp	rax, rcx
	cmovl	rax, rcx
	mov	[rip + detik_nyala], eax
	PANGGIL	TICKS
	sub	[rip + detik_nyala], eax
	mov	byte ptr [rip + sudah_nyala], 1
1:	mov	[rbx + world_format_wall_clock_now], r12d
	add	r12d, [rip + detik_nyala]
	mov	[rbx + world_format_wall_clock_wall], r12d
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
AKHIR world_format_wall_clock_init
SAMA_DENGAN world_format_wall_clock_init_base, world_format_wall_clock_init

FUNGSI world_format_wall_clock_store
	PROLOG_SELESAI
	mov	r8d, [A1 + world_format_wall_clock_now]
	mov	eax, [A1 + world_format_wall_clock_wall]
	sub	r8d, A2d
	lea	ecx, [rax - FIRST_WALL_SECOND]
	cmp	r8d, ecx
	cmova	r8d, ecx
	sub	eax, r8d
	ret
AKHIR world_format_wall_clock_store

FUNGSI world_format_wall_clock_load
	PROLOG_SELESAI
	mov	eax, [A1 + world_format_wall_clock_now]
	mov	r10d, [A1 + world_format_wall_clock_wall]
	cmp	A2d, FIRST_WALL_SECOND
	jae	1f
	mov	r10d, eax
	sub	r10d, A3d
	cmp	A2d, eax
	cmova	A2d, r10d
	mov	eax, A2d
	ret
1:	xor	r11d, r11d
	sub	r10d, A2d
	cmovb	r10d, r11d
	sub	eax, r10d
	ret
AKHIR world_format_wall_clock_load

LOKAL yatim
	PROLOG_SELESAI
	js	1f
	mov	rcx, [rbx + DAFTAR_at]
	movzx	ecx, word ptr [rcx + rax * 2]
	dec	ecx
	movzx	edx, r12b
	imul	ecx, edx
	add	rcx, [rbx]
	cmp	rcx, rbp
	jne	1f
	lea	eax, [rax + rax * 4]
	mov	rcx, [r14 + 8]
	movzx	eax, word ptr [rcx + rax * 2]
	mov	rcx, [r14]
	movzx	eax, byte ptr [rcx + rax]
	cmp	eax, [r14 + 16]
1:	sete	al
	test	al, al
	ret
AKHIR yatim

LOKAL pos_dari
	PROLOG_SELESAI
	xor	edx, edx
	mov	r10d, 100
	div	r10d
	movd	xmm0, edx
	movd	xmm1, eax
	punpckldq xmm0, xmm1
	cvtdq2ps xmm0, xmm0
	ret
AKHIR pos_dari

LOKAL sandi_angka
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, [A2]
	mov	r13, [A2 + VEC_akhir]
	sub	r13, r12
	lea	A1, [r13 + 4]
	call	blob_baru
	mov	rcx, r13
	shr	rcx, 2
	mov	[rax], ecx
	lea	A1, [rax + 4]
	mov	A2, r12
	mov	A3, r13
	LEPAS	32
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	LOMPAT	memcpy
AKHIR sandi_angka

LOKAL blob_baru
	SIMPAN	r12
	RUANG	32
	PROLOG_SELESAI
	mov	r12, A1
	PANGGIL	OPERATOR_NEW
	mov	[rbx], rax
	add	r12, rax
	mov	[rbx + VEC_akhir], r12
	mov	[rbx + VEC_ujung], r12
	LEPAS	32
	PULIH	r12
	ret
AKHIR blob_baru

LOKAL sandi_gembok
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, [A2]
	mov	r13, [A2 + VEC_akhir]
	mov	A1d, 4
	xor	r14d, r14d
	mov	rax, r12
1:	cmp	rax, r13
	je	2f
	inc	r14d
	add	A1, 25 + 3 * 4
	.irp v, lock_area_access, lock_area_offers, lock_area_tiles
	add	A1, [rax + \v + VEC_akhir]
	sub	A1, [rax + \v]
	.endr
	add	rax, lock_area_UKURAN
	jmp	1b
2:	call	blob_baru
	mov	[rax], r14d
	lea	rbp, [rax + 4]
	jmp	5f
3:	cvttss2si eax, dword ptr [r12 + lock_area_pos]
	mov	[rbp], eax
	cvttss2si eax, dword ptr [r12 + lock_area_pos + 4]
	mov	[rbp + 4], eax
	mov	eax, [r12 + lock_area_owner]
	mov	[rbp + 8], eax
	mov	eax, [r12 + lock_area_flags]
	mov	[rbp + 12], eax
	mov	al, [r12 + lock_area_restrict_admins]
	mov	[rbp + 16], al
	mov	rax, [r12 + lock_area_entry_level]
	mov	[rbp + 17], rax
	add	rbp, 25
	xor	r14d, r14d
4:	mov	A2, [r12 + lock_area_access + r14 * 8]
	mov	A3, [r12 + lock_area_access + VEC_akhir + r14 * 8]
	sub	A3, A2
	lea	A1, [rbp + 4]
	mov	rax, A3
	shr	rax, 2
	mov	[rbp], eax
	lea	rbp, [rbp + A3 + 4]
	PANGGIL	memcpy
	add	r14d, 3
	cmp	r14d, 9
	jne	4b
	add	r12, lock_area_UKURAN
5:	cmp	r12, r13
	jne	3b
	LEPAS	32
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR sandi_gembok

LOKAL sandi_blocks
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	72
	PROLOG_SELESAI
#define SB_tile 32
#define SB_batas 40
#define SB_jam 48
#define SB_jenis 56
#define SB_ke 64
	mov	rbx, A1
	mov	r12, A2
	mov	rax, [A2 + world_blocks + VEC_akhir]
	mov	r15, [A2 + world_blocks]
	sub	rax, r15
	xor	edx, edx
	mov	ecx, tile_UKURAN
	div	rcx
	mov	[rsp + SB_tile], rax
	mov	rcx, [r12 + world_trees + VEC_akhir]
	sub	rcx, [r12 + world_trees]
	shr	rcx, 4
	lea	rcx, [rcx + rcx * 4]
	lea	r13, [rcx + rax * 8]
	mov	rax, [r12 + world_doors]
	jmp	2f
1:	mov	rcx, [rax + door_label + STR_panjang]
	lea	r13, [r13 + rcx + 3]
	add	rax, door_UKURAN
2:	cmp	rax, [r12 + world_doors + VEC_akhir]
	jne	1b
	mov	rax, [r12 + world_signs]
	jmp	2f
1:	mov	rcx, [rax + sign_label + STR_panjang]
	lea	r13, [r13 + rcx + 6]
	add	rax, sign_UKURAN
2:	cmp	rax, [r12 + world_signs + VEC_akhir]
	jne	1b
	mov	eax, 0x7fff
	mov	ecx, LABEL_LIMIT_AT
	cmp	r13, rcx
	jbe	1f
	mov	r13, rcx
	mov	eax, 1024
1:	mov	[rsp + SB_batas], rax
	mov	rax, [rsp + SB_tile]
	lea	rax, [rax + rax * 2]
	lea	A1, [r13 + rax * 2]
	call	blob_baru
	mov	rbp, rax
	lea	A1, [rsp + SB_jam]
	call	world_format_wall_clock_init
	PANGGIL	TILE_KINDS
	mov	r14, rax
	xor	edx, edx
.Lsb_lagi:
	mov	r8, [rsp + SB_tile]
	mov	r9d, BERISI
	jmp	2f
	.p2align 5
1:	mov	rax, [r15]
	movzx	ecx, ax
	mov	[rbp], rax
	movzx	ecx, byte ptr [r14 + rcx]
	add	r15, tile_UKURAN
	add	rbp, 8
	inc	rdx
	bt	r9, rcx
	jc	.Lsb_isi
2:	cmp	rdx, r8
	jb	1b
	mov	[rbx + VEC_akhir], rbp
	INGAT
	LEPAS	72
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
	LANJUT

.Lsb_isi:
	mov	[rsp + SB_jenis], ecx
	mov	[rsp + SB_ke], rdx
	lea	A1, [r12 + world_doors]
	cmp	byte ptr [rsp + SB_jenis], PAPAN
	mov	A3d, J_PINTU
	jb	1f
	lea	A1, [r12 + world_signs]
	mov	A3d, J_PAPAN
	je	1f
	lea	A1, [r12 + world_trees]
	mov	A3d, J_POHON
1:	mov	A2d, [rsp + SB_ke]
	dec	A2d
	call	b_data
	mov	r13, rax
	mov	eax, [rsp + SB_jenis]
	cmp	eax, BENIH
	je	3f
	xor	r8d, r8d
	test	r13, r13
	jz	1f
	mov	r8, [rsp + SB_batas]
	cmp	r8, [r13 + STR_panjang]
	cmova	r8, [r13 + STR_panjang]
1:	mov	[rbp], r8w
	lea	r10, [rbp + 2]
	lea	rcx, [r10 + r8]
	lea	rbp, [rcx + 1]
	dec	eax
	jz	1f
	add	rbp, 3
	or	eax, -1
	test	r13, r13
	jz	1f
	mov	eax, [r13 + sign_unknown]
1:	mov	[rcx], eax
	test	r8d, r8d
	jz	4f
	mov	A3, r8
	mov	A1, r10
	mov	A2, [r13]
	PANGGIL	memcpy
	jmp	4f
3:	mov	eax, FIRST_WALL_SECOND
	mov	r10d, 1
	test	r13, r13
	jz	1f
	lea	A1, [rsp + SB_jam]
	mov	A2d, [r13 + tree_tick]
	call	world_format_wall_clock_store
	movzx	r10d, byte ptr [r13 + tree_fruit]
1:	mov	[rbp], eax
	mov	[rbp + 4], r10b
	add	rbp, 5
4:	mov	rdx, [rsp + SB_ke]
	jmp	.Lsb_lagi
AKHIR sandi_blocks

LOKAL sandi_objek
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	mov	r13, [A2 + world_objects + VEC_akhir]
	sub	r13, [A2 + world_objects]
	shr	r13, 4
	mov	eax, MAX_SAVED_OBJECTS
	cmp	r13, rax
	cmova	r13, rax
	shl	r13, 4
	lea	A1, [r13 + 4]
	call	blob_baru
	mov	ecx, [r12 + world_last_object_uid]
	mov	[rax], ecx
	mov	r10, [r12 + world_objects]
	lea	r10, [r10 + r13]
	lea	rax, [rax + r13 + 4]
	neg	r13
	jz	2f
1:	mov	rcx, [r10 + r13]
	mov	rdx, [r10 + r13 + 8]
	mov	[rax + r13], cx
	mov	r8, rcx
	shr	r8, 32
	mov	[rax + r13 + 2], r8d
	shr	ecx, 16
	mov	[rax + r13 + 6], edx
	mov	[rax + r13 + 10], cx
	shr	rdx, 32
	mov	[rax + r13 + 12], edx
	add	r13, 16
	jnz	1b
2:	LEPAS	32
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR sandi_objek

LOKAL ubin_berikut
	PROLOG_SELESAI
1:	cmp	ebp, UBIN
	jae	4f
	test	ebp, 3
	jnz	2f
	cmp	qword ptr [rbx + rbp * 2], 0
	jne	2f
	add	ebp, 4
	jmp	1b
2:	movzx	eax, word ptr [rbx + rbp * 2]
	inc	ebp
	test	eax, eax
	jz	1b
	mov	r10, [r12 + world_blocks]
	lea	rcx, [rbp + rbp * 4]
	movzx	ecx, word ptr [r10 + rcx * 2 - tile_UKURAN]
	cmp	[r14 + rcx], r8b
	jne	1b
	stc
4:	ret
AKHIR ubin_berikut

LOKAL sandi_extras
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	56
	PROLOG_SELESAI
#define SE_blob 32
#define SE_jam 40
#define SE_jumlah 48
	mov	[rsp + SE_blob], A1
	mov	r12, A2
	xor	eax, eax
	mov	[A1], rax
	mov	[A1 + VEC_akhir], rax
	mov	[A1 + VEC_ujung], rax

	mov	r13, [r12 + world_providers + VEC_akhir]
	sub	r13, [r12 + world_providers]
	shr	r13, 1
	mov	rax, [r12 + world_doors]
	jmp	2f
1:	mov	rcx, [rax + door_dest + STR_panjang]
	add	rcx, [rax + door_id + STR_panjang]
	lea	r8, [r13 + rcx + 4]
	test	rcx, rcx
	cmovnz	r13, r8
	add	rax, door_UKURAN
2:	cmp	rax, [r12 + world_doors + VEC_akhir]
	jne	1b
	test	r13, r13
	jz	9f
	lea	A1, [r13 + 9]
	mov	rbx, [rsp + SE_blob]
	call	blob_baru
	mov	r15, rax
	mov	byte ptr [r15], 1
	lea	rax, [r15 + 1]
	mov	[rsp + SE_jumlah], rax
	mov	dword ptr [rax], 0
	add	r15, 5
	lea	A1, [rsp + SE_jam]
	call	world_format_wall_clock_init
	PANGGIL	TILE_KINDS
	mov	r14, rax

	mov	r13, [r12 + world_providers]
	cmp	r13, [r12 + world_providers + VEC_akhir]
	je	2f
	lea	A1, [r12 + world_providers]
	xor	A2d, A2d
	mov	A3d, J_PENYEDIA
	call	b_data
	mov	rbx, [r12 + world_providers + DAFTAR_at]
	xor	ebp, ebp
1:	mov	r8d, MESIN
	call	ubin_berikut
	jnc	2f
	lea	rax, [rax + rax * 2]
	mov	A2d, [r13 + rax * 4 - provider_UKURAN + provider_tick]
	lea	A1, [rsp + SE_jam]
	call	world_format_wall_clock_store
	lea	ecx, [rbp - 1]
	mov	[r15], cx
	mov	[r15 + 2], eax
	add	r15, 6
	mov	rax, [rsp + SE_jumlah]
	inc	dword ptr [rax]
	jmp	1b

2:	mov	[rsp + SE_jumlah], r15
	mov	dword ptr [r15], 0
	add	r15, 4
	mov	rax, [r12 + world_doors]
	cmp	rax, [r12 + world_doors + VEC_akhir]
	je	5f
	lea	A1, [r12 + world_doors]
	xor	A2d, A2d
	mov	A3d, J_PINTU
	call	b_data
	mov	rbx, [r12 + world_doors + DAFTAR_at]
	xor	ebp, ebp
3:	mov	r8d, PINTU
	call	ubin_berikut
	jnc	5f
	imul	r13, rax, door_UKURAN
	add	r13, [r12 + world_doors]
	sub	r13, door_UKURAN - door_dest
	mov	rax, [r13 + STR_panjang]
	or	rax, [r13 + STR_UKURAN + STR_panjang]
	jz	3b
	lea	ecx, [rbp - 1]
	mov	[r15], cx
	add	r15, 2
	call	teks_pendek
	add	r13, STR_UKURAN
	call	teks_pendek
	mov	rax, [rsp + SE_jumlah]
	inc	dword ptr [rax]
	jmp	3b

5:	mov	rbx, [rsp + SE_blob]
	mov	rax, [rbx]
	mov	[rbx + VEC_akhir], r15
	sub	r15, rax
	cmp	r15, 9
	jne	9f
	mov	A1, rax
	xor	eax, eax
	mov	[rbx], rax
	mov	[rbx + VEC_akhir], rax
	mov	[rbx + VEC_ujung], rax
	PANGGIL	OPERATOR_DELETE
9:	LEPAS	56
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR sandi_extras

LOKAL teks_pendek
	RUANG	40
	PROLOG_SELESAI
	mov	A2, [r13]
	mov	A3, [r13 + STR_panjang]
	mov	eax, 255
	cmp	A3, rax
	cmova	A3, rax
	mov	[r15], A3b
	lea	A1, [r15 + 1]
	lea	r15, [r15 + A3 + 1]
	PANGGIL	memcpy
	LEPAS	40
	ret
AKHIR teks_pendek

FUNGSI TAKE_SNAPSHOT
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	STR_KOSONG A1
	PANGGIL	STRING_ASSIGN
	mov	eax, [r12 + world_owner]
	mov	[rbx + world_snapshot_owner], eax
	mov	eax, [r12 + world_weather_id]
	mov	[rbx + world_snapshot_weather_id], eax
	movzx	eax, byte ptr [r12 + world_is_public]
	mov	[rbx + world_snapshot_is_public], eax
	movzx	eax, byte ptr [r12 + world_lock_state]
	mov	[rbx + world_snapshot_lock_state], eax
	mov	rax, [r12 + world_minimum_entry_level]
	mov	[rbx + world_snapshot_minimum_entry_level], rax
	mov	eax, [r12 + world_world_timer]
	mov	[rbx + world_snapshot_world_timer], eax
	.macro	SANDI kerja, tujuan, asal
	lea	A1, [rbx + \tujuan]
	lea	A2, [r12 + \asal]
	call	\kerja
	.endm
	SANDI	sandi_angka, world_snapshot_access, world_access
	SANDI	sandi_angka, world_snapshot_access_offers, world_access_offers
	SANDI	sandi_gembok, world_snapshot_lock_areas, world_lock_areas
	SANDI	sandi_blocks, world_snapshot_blocks, 0
	SANDI	sandi_objek, world_snapshot_objects, 0
	SANDI	sandi_extras, world_snapshot_extras, 0
	mov	rax, rbx
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
AKHIR TAKE_SNAPSHOT

FUNGSI same_content
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	call	a_sama
	jne	8f
	lea	A1, [rbx + world_snapshot_owner]
	lea	A2, [r12 + world_snapshot_owner]
	mov	A3d, 7 * 4
	PANGGIL	memcmp
	test	eax, eax
	jnz	8f
	mov	r13d, world_snapshot_extras
1:	mov	A1, [rbx + r13]
	mov	A2, [r12 + r13]
	mov	A3, [rbx + r13 + VEC_akhir]
	mov	rax, [r12 + r13 + VEC_akhir]
	sub	A3, A1
	sub	rax, A2
	cmp	A3, rax
	jne	8f
	PANGGIL	memcmp
	test	eax, eax
	jnz	8f
	sub	r13d, 24
	cmp	r13d, BLOB_awal
	jae	1b
	mov	eax, 1
	jmp	9f
8:	xor	eax, eax
9:	LEPAS	32
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR same_content

LOKAL buat_tiket
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	32
	PROLOG_SELESAI
	mov	r12, A1
	mov	r13d, A2d
	mov	A1d, TIKET_UKURAN
	PANGGIL	OPERATOR_NEW
	mov	rbx, rax
	lea	rcx, [rip + tiket_virtual]
	mov	[rax], rcx
	movabs	rcx, 0x100000001
	mov	[rax + TIKET_dipakai], rcx
	mov	[rax + TIKET_status], r13b
	lea	A1, [rax + TIKET_isi]
	mov	A2, r12
	call	TAKE_SNAPSHOT
	mov	rax, rbx
	LEPAS	32
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR buat_tiket

LOKAL lepas_tiket
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	test	A1, A1
	jz	1f
	lock dec dword ptr [A1 + TIKET_dipakai]
	jnz	1f
	mov	rbx, A1
	call	tiket_buang_isi
	lock dec dword ptr [rbx + TIKET_lemah]
	jnz	1f
	mov	A1, rbx
	PANGGIL	OPERATOR_DELETE
1:	LEPAS	32
	PULIH	rbx
	ret
AKHIR lepas_tiket

LOKAL tiket_buang_isi
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	lea	rbx, [A1 + TIKET_isi]
	mov	A1, rbx
	call	buang_blob
	mov	A1, rbx
	LEPAS	32
	PULIH	rbx
	jmp	t_hapus
AKHIR tiket_buang_isi

LOKAL buang_blob
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	lea	rbx, [A1 + BLOB_awal]
	mov	r12d, 6
1:	mov	A1, [rbx]
	PANGGIL	OPERATOR_DELETE
	add	rbx, 24
	dec	r12d
	jnz	1b
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
AKHIR buang_blob

LOKAL buang_alamat
	PROLOG_SELESAI
	LOMPAT	OPERATOR_DELETE
AKHIR buang_alamat

LOKAL tiket_kosong
	PROLOG_SELESAI
	xor	eax, eax
	ret
AKHIR tiket_kosong

LOKAL baca_angka
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	32
	PROLOG_SELESAI
	mov	r13, A1
	mov	rax, [A1]
	mov	[A1 + VEC_akhir], rax
	xor	r15d, r15d
	mov	rax, r12
	sub	rax, rbx
	sub	rax, 4
	jb	1f
	mov	ecx, [rbx]
	add	rbx, 4
	test	ecx, ecx
	js	1f
	shr	rax, 2
	mov	r14, rcx
	cmp	rax, rcx
	setae	r15b
	cmovb	r14, rax
	shl	r14, 2
	mov	A1, r13
	mov	A2, r14
	call	c_cadang
	mov	A1, rax
	mov	A2, rbx
	mov	A3, r14
	add	rbx, r14
	add	rax, r14
	mov	[r13 + VEC_akhir], rax
	PANGGIL	memcpy
1:	mov	eax, r15d
	LEPAS	32
	PULIH	r15
	PULIH	r14
	PULIH	r13
	ret
AKHIR baca_angka

LOKAL kosongkan_gembok
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	r12, A1
	mov	rbx, [A1]
	jmp	2f
1:	mov	A1, [rbx + lock_area_access]
	PANGGIL	OPERATOR_DELETE
	mov	A1, [rbx + lock_area_offers]
	PANGGIL	OPERATOR_DELETE
	mov	A1, [rbx + lock_area_tiles]
	PANGGIL	OPERATOR_DELETE
	add	rbx, lock_area_UKURAN
2:	cmp	rbx, [r12 + VEC_akhir]
	jne	1b
	mov	rax, [r12]
	mov	[r12 + VEC_akhir], rax
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
AKHIR kosongkan_gembok

LOKAL baca_gembok
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	56
	PROLOG_SELESAI
	mov	r13, A1
	mov	rbx, [A2]
	mov	r12, [A2 + VEC_akhir]
	call	kosongkan_gembok
	mov	eax, 1
	cmp	rbx, r12
	je	9f
	mov	rax, r12
	sub	rax, rbx
	sub	rax, 4
	jb	8f
	mov	ebp, [rbx]
	add	rbx, 4
	cmp	ebp, UBIN
	ja	8f
	xor	edx, edx
	mov	ecx, 12
	div	rcx
	cmp	rax, rbp
	cmova	eax, ebp
	imul	A2, rax, lock_area_UKURAN
	mov	A1, r13
	call	c_cadang
1:	sub	ebp, 1
	jb	7f
	lea	rax, [rbx + 12]
	cmp	rax, r12
	ja	8f
	mov	ecx, [rbx]
	cmp	ecx, 100
	jae	8f
	mov	edx, [rbx + 4]
	cmp	edx, 60
	jae	8f

	mov	r14, [r13 + VEC_akhir]
	add	qword ptr [r13 + VEC_akhir], lock_area_UKURAN
	pxor	xmm0, xmm0
	movups	[r14], xmm0
	movups	[r14 + 16], xmm0
	movups	[r14 + 32], xmm0
	movups	[r14 + 48], xmm0
	movups	[r14 + 64], xmm0
	movups	[r14 + 80], xmm0
	mov	qword ptr [r14 + 96], 0
	movq	xmm0, qword ptr [rbx]
	cvtdq2ps xmm0, xmm0
	movq	qword ptr [r14 + lock_area_pos], xmm0
	mov	ecx, [rbx + 8]
	mov	[r14 + lock_area_owner], ecx
	mov	rbx, rax

	mov	qword ptr [rsp + 32], 0
	mov	qword ptr [rsp + 40], 0
	mov	r15, r12
	sub	r15, rbx
	mov	ecx, 13
	cmp	r15, rcx
	cmova	r15, rcx
	lea	A3, [r15 - 1]
	and	A3, -4
	inc	A3
	cmp	r15, 5
	cmovb	A3, r15
	lea	A1, [rsp + 32]
	mov	A2, rbx
	add	rbx, r15
	PANGGIL	memcpy
	mov	al, [rsp + 32]
	mov	[r14 + lock_area_flags], al
	mov	eax, [rsp + 33]
	movd	xmm0, eax
	pxor	xmm1, xmm1
	pcmpeqb	xmm0, xmm1
	movd	eax, xmm0
	not	eax
	and	eax, 0x01010101
	mov	[r14 + lock_area_ignore_empty_air], eax
	mov	eax, [rsp + 37]
	mov	ecx, 1
	test	eax, eax
	cmovle	eax, ecx
	mov	[r14 + lock_area_entry_level], eax
	mov	eax, [rsp + 41]
	dec	ecx
	test	eax, eax
	cmovs	eax, ecx
	mov	[r14 + lock_area_world_timer], eax
	cmp	r15, 13
	jne	8f
#if lock_area_offers != lock_area_access + 24 || lock_area_tiles != lock_area_offers + 24
#error urutan anggota lock_area berubah
#endif
	xor	r15d, r15d
2:	lea	A1, [r14 + r15 + lock_area_access]
	call	baca_angka
	test	eax, eax
	jz	3f
	add	r15d, 24
	cmp	r15d, 72
	jne	2b
3:	mov	rcx, [r14 + lock_area_tiles]
	mov	rdx, rcx
	jmp	5f
4:	mov	eax, [rcx]
	add	rcx, 4
	mov	[rdx], eax
	lea	r8, [rdx + 4]
	cmp	eax, UBIN
	cmovb	rdx, r8
5:	cmp	rcx, [r14 + lock_area_tiles + VEC_akhir]
	jne	4b
	mov	[r14 + lock_area_tiles + VEC_akhir], rdx
	cmp	r15d, 72
	je	1b
8:	xor	eax, eax
	jmp	9f
7:	mov	eax, 1
9:	LEPAS	56
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR baca_gembok

#define BACA_awal 0
#define BACA_akhir 8
#define BACA_polos 16
#define BACA_terbaca 20
#define BACA_pintu 24
#define BACA_papan 28
#define BACA_pohon 32
#define BACA_waktu_lama 36
#define BACA_asing 40
#define BACA_UKURAN 48

LOKAL hitung_blocks
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	32
	PROLOG_SELESAI
	mov	r13, A1
	mov	rbx, [A1 + BACA_awal]
	mov	r12, [A1 + BACA_akhir]
	xor	eax, eax
	mov	[A1 + BACA_pintu], rax
	mov	[A1 + BACA_pohon], rax
	mov	[A1 + BACA_asing], eax
	PANGGIL	TILE_KINDS
	mov	r14, rax
	xor	ebp, ebp
	mov	r8d, BERISI
	.p2align 5
1:	lea	rax, [rbx + 8]
	cmp	rax, r12
	ja	8f
	movsx	r10, word ptr [rbx]
	mov	rbx, rax
	movzx	ecx, r10w
	movzx	ecx, byte ptr [r14 + rcx]
	bt	r8, rcx
	jc	3f
2:	inc	ebp
	cmp	ebp, UBIN
	jne	1b
	cmp	rbx, r12
	sete	al
	jmp	9f
3:	cmp	ecx, BENIH
	je	5f
	inc	dword ptr [r13 + BACA_pintu + rcx * 4 - 4]
	lea	r9d, [rcx + rcx * 2 - 2]
	cmp	ecx, PINTU
	jne	4f
	cmp	dword ptr [r13 + BACA_polos], 0
	je	4f
	mov	rax, r10
	call	b_item
	cmp	byte ptr [rax + item_type], PORTAL
	je	2b
4:	lea	rax, [rbx + 2]
	cmp	rax, r12
	ja	8f
	movsx	rcx, word ptr [rbx]
	test	rcx, rcx
	js	8f
	add	rax, rcx
	add	rax, r9
	cmp	rax, r12
	ja	8f
	mov	rbx, rax
	jmp	2b
5:	inc	dword ptr [r13 + BACA_pohon]
	lea	rax, [rbx + 5]
	cmp	rax, r12
	ja	8f
	cmp	dword ptr [rbx], FIRST_WALL_SECOND
	sbb	ecx, ecx
	or	[r13 + BACA_waktu_lama], ecx
	mov	rbx, rax
	jmp	2b
8:	xor	eax, eax
9:	mov	[r13 + BACA_terbaca], ebp
	LEPAS	32
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR hitung_blocks

LOKAL baca_label
	SIMPAN	r13
	RUANG	32
	PROLOG_SELESAI
	xor	eax, eax
	lea	A2, [rbx + 2]
	cmp	A2, r12
	ja	1f
	movsx	A3, word ptr [rbx]
	mov	rbx, A2
	test	A3, A3
	js	1f
	lea	r13, [A2 + A3]
	cmp	r13, r12
	ja	1f
	call	t_buat
	mov	rbx, r13
	mov	eax, 1
1:	LEPAS	32
	PULIH	r13
	ret
AKHIR baca_label

LOKAL isi_blocks
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	72
	PROLOG_SELESAI
#define IB_jam 32
#define IB_baca 40
#define IB_item 48
#define IB_kinds 56
#define IB_id 64
	mov	r13, A1
	mov	[rsp + IB_baca], A2
	mov	rbx, [A2 + BACA_awal]
	mov	r12, [A2 + BACA_akhir]
	mov	r14, A2
	.macro	SIAPKAN daftar, jumlah, ukuran
	lea	A1, [r13 + \daftar]
	mov	rax, [A1 + DAFTAR_at]
	mov	[A1 + DAFTAR_at + VEC_akhir], rax
	mov	A2d, [r14 + \jumlah]
	imul	A2, A2, \ukuran
	call	c_cadang
	.endm
	SIAPKAN	world_doors, BACA_pintu, door_UKURAN
	SIAPKAN	world_signs, BACA_papan, sign_UKURAN
	SIAPKAN	world_trees, BACA_pohon, tree_UKURAN
	lea	A1, [r13 + world_blocks]
	mov	A2d, UBIN * tile_UKURAN
	call	c_cadang
	mov	r15, rax
	add	rax, UBIN * tile_UKURAN
	mov	[r13 + world_blocks + VEC_akhir], rax
	mov	A1, r15
	xor	A2d, A2d
	mov	A3d, UBIN * tile_UKURAN
	PANGGIL	memset
	lea	A1, [rsp + IB_jam]
	call	world_format_wall_clock_init
	PANGGIL	TILE_KINDS
	mov	[rsp + IB_kinds], rax
	LETAK	rcx, item_table
	mov	rax, [rcx + VEC_akhir]
	sub	rax, [rcx]
	shr	rax, 6
	mov	ecx, 0x10000
	test	eax, eax
	cmovz	eax, ecx
	mov	[rsp + IB_item], rax
	xor	ebp, ebp
.Lib_lagi:
	mov	r8, [rsp + IB_kinds]
	mov	r9d, [rsp + IB_item]
	mov	r11d, BERISI
	jmp	2f
	.p2align 5
1:	lea	rax, [rbx + 8]
	cmp	rax, r12
	ja	.Lib_selesai
	mov	r10, [rbx]
	mov	rbx, rax
	mov	[r15], r10
	movzx	eax, r10w
	movzx	ecx, byte ptr [r8 + rax]
	cmp	eax, r9d
	jae	3f
4:	mov	eax, r10d
	shr	eax, 16
	cmp	eax, r9d
	jae	5f
6:	add	r15, tile_UKURAN
	inc	ebp
	bt	r11, rcx
	jc	.Lib_isi
2:	cmp	ebp, UBIN
	jne	1b
.Lib_selesai:
	INGAT
	LEPAS	72
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
	LANJUT
3:	mov	word ptr [r15 + tile_fg], 0
	mov	rax, [rsp + IB_baca]
	inc	dword ptr [rax + BACA_asing]
	jmp	4b
5:	mov	word ptr [r15 + tile_bg], 0
	mov	rax, [rsp + IB_baca]
	inc	dword ptr [rax + BACA_asing]
	jmp	6b

.Lib_isi:
	movsx	rax, r10w
	mov	[rsp + IB_id], rax
	lea	eax, [rbp - 1]
	call	pos_dari
	cmp	ecx, PAPAN
	je	2f
	ja	3f
	mov	r14, [r13 + world_doors + VEC_akhir]
	add	qword ptr [r13 + world_doors + VEC_akhir], door_UKURAN
	movq	qword ptr [r14 + door_pos], xmm0
	STR_KOSONG r14 + door_label
	STR_KOSONG r14 + door_dest
	STR_KOSONG r14 + door_id
	mov	rax, [rsp + IB_baca]
	cmp	dword ptr [rax + BACA_polos], 0
	je	1f
	mov	rax, [rsp + IB_id]
	call	b_item
	cmp	byte ptr [rax + item_type], PORTAL
	je	.Lib_lagi
1:	mov	A1, r14
	call	baca_label
	test	eax, eax
	jz	.Lib_selesai
	inc	rbx
	cmp	rbx, r12
	jbe	.Lib_lagi
	jmp	.Lib_selesai
2:	mov	r14, [r13 + world_signs + VEC_akhir]
	add	qword ptr [r13 + world_signs + VEC_akhir], sign_UKURAN
	movq	qword ptr [r14 + sign_pos], xmm0
	mov	dword ptr [r14 + sign_unknown], -1
	STR_KOSONG r14 + sign_label
	mov	A1, r14
	call	baca_label
	test	eax, eax
	jz	.Lib_selesai
	lea	rax, [rbx + 4]
	cmp	rax, r12
	ja	.Lib_selesai
	mov	ecx, [rbx]
	mov	[r14 + sign_unknown], ecx
	mov	rbx, rax
	jmp	.Lib_lagi
3:	mov	r14, [r13 + world_trees + VEC_akhir]
	add	qword ptr [r13 + world_trees + VEC_akhir], tree_UKURAN
	mov	qword ptr [r14], 0
	movq	qword ptr [r14 + tree_pos], xmm0
	lea	rax, [rbx + 5]
	cmp	rax, r12
	ja	.Lib_selesai
	mov	cl, [rbx + 4]
	mov	[r14 + tree_fruit], cl
	mov	rax, [rsp + IB_id]
	call	umur_matang
	mov	A3d, eax
	mov	A2d, [rbx]
	add	rbx, 5
	lea	A1, [rsp + IB_jam]
	call	world_format_wall_clock_load
	mov	[r14 + tree_tick], eax
	jmp	.Lib_lagi
AKHIR isi_blocks

LOKAL umur_matang
	PROLOG_SELESAI
	call	b_item
	mov	eax, [rax + item_tick]
	xor	r11d, r11d
	test	eax, eax
	cmovs	eax, r11d
	ret
AKHIR umur_matang

LOKAL baca_extras
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	72
	PROLOG_SELESAI
#define BE_jam 32
#define BE_tile 40
#define BE_tujuan 48
#define BE_id 56
#define BE_mesin 48
	mov	r13, A1
	mov	rbx, [A2]
	mov	r12, [A2 + VEC_akhir]
	cmp	rbx, r12
	je	7f
	lea	rax, [rbx + 5]
	cmp	byte ptr [rbx], 1
	jne	8f
	cmp	rax, r12
	ja	8f
	mov	ebp, [rbx + 1]
	mov	rbx, rax
	PANGGIL	TILE_KINDS
	mov	r14, rax
	lea	A1, [rsp + BE_jam]
	call	world_format_wall_clock_init

	mov	rax, r12
	sub	rax, rbx
	xor	edx, edx
	mov	ecx, 6
	div	rcx
	cmp	rax, rbp
	cmova	rax, rbp
	mov	ecx, UBIN
	cmp	rax, rcx
	cmova	rax, rcx
	imul	A2, rax, provider_UKURAN
	lea	A1, [r13 + world_providers]
	call	c_cadang
1:	sub	ebp, 1
	jb	3f
	lea	rax, [rbx + 6]
	cmp	rax, r12
	ja	8f
	movzx	ecx, word ptr [rbx]
	mov	r15d, [rbx + 2]
	mov	rbx, rax
	call	jenis_tile
	cmp	eax, MESIN
	jne	1b
	mov	[rsp + BE_tile], rcx
	mov	rax, rdx
	call	umur_matang
	mov	A3d, eax
	mov	A2d, r15d
	lea	A1, [rsp + BE_jam]
	call	world_format_wall_clock_load
	mov	[rsp + BE_mesin + provider_tick], eax
	mov	eax, [rsp + BE_tile]
	call	pos_dari
	movq	qword ptr [rsp + BE_mesin + provider_pos], xmm0
	lea	A1, [r13 + world_providers]
	lea	A2, [rsp + BE_mesin]
	mov	A3d, J_PENYEDIA
	call	b_taruh
	jmp	1b

3:	lea	rax, [rbx + 4]
	cmp	rax, r12
	ja	8f
	mov	ebp, [rbx]
	mov	rbx, rax
4:	sub	ebp, 1
	jb	7f
	lea	rax, [rbx + 3]
	cmp	rax, r12
	ja	8f
	movzx	r15d, word ptr [rbx]
	movzx	ecx, byte ptr [rbx + 2]
	mov	[rsp + BE_tujuan], rax
	lea	rbx, [rax + rcx + 1]
	cmp	rbx, r12
	ja	8f
	movzx	ecx, byte ptr [rbx - 1]
	mov	[rsp + BE_id], rbx
	add	rbx, rcx
	cmp	rbx, r12
	ja	8f
	mov	ecx, r15d
	call	jenis_tile
	cmp	eax, PINTU
	jne	4b
	lea	A1, [r13 + world_doors]
	mov	A2d, r15d
	mov	A3d, J_PINTU
	call	b_data
	mov	r15, rax
	test	rax, rax
	jz	4b
	lea	A1, [r15 + door_dest]
	mov	A2, [rsp + BE_tujuan]
	call	ganti_teks
	lea	A1, [r15 + door_id]
	mov	A2, [rsp + BE_id]
	call	ganti_teks
	jmp	4b
8:	xor	eax, eax
	jmp	9f
7:	mov	eax, 1
9:	LEPAS	72
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR baca_extras

LOKAL jenis_tile
	PROLOG_SELESAI
	xor	eax, eax
	lea	r10, [rcx + rcx * 4]
	add	r10, r10
	add	r10, [r13 + world_blocks]
	cmp	r10, [r13 + world_blocks + VEC_akhir]
	jae	1f
	movzx	eax, word ptr [r10 + tile_fg]
	movsx	rdx, ax
	movzx	eax, byte ptr [r14 + rax]
1:	ret
AKHIR jenis_tile

LOKAL ganti_teks
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	call	t_hapus
	mov	A1, rbx
	mov	A2, r12
	movzx	A3d, byte ptr [r12 - 1]
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	jmp	t_buat
AKHIR ganti_teks

	DATA_TETAP
	.p2align 4
terkecil:	.float	-64, -64, 0, 0
terbesar:	.float	3264, 1984, 0, 0
ujung_dalam:	.float	3168, 1888, 0, 0
	.text

LOKAL baca_objek
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, [A2]
	mov	r13, [A2 + VEC_akhir]
	sub	r13, r12
	xor	eax, eax
	cmp	r13, 4
	jb	1f
	mov	eax, [r12]
	sub	r13, 4
	add	r12, 4
1:	mov	[rbx + world_last_object_uid], eax
	shr	r13, 4
	mov	eax, MAX_SAVED_OBJECTS
	cmp	r13, rax
	cmova	r13, rax
	shl	r13, 4
	lea	A1, [rbx + world_objects]
	mov	A2, r13
	call	c_cadang
	LETAK	rcx, item_table
	mov	r8, [rcx + VEC_akhir]
	sub	r8, [rcx]
	shr	r8, 6
	mov	ecx, 0x10000
	test	r8d, r8d
	cmovz	r8d, ecx
	movaps	xmm3, [rip + terkecil]
	movaps	xmm4, [rip + terbesar]
	xor	r11d, r11d
	add	r13, r12
	jmp	5f
2:	movzx	ecx, word ptr [r12]
	movzx	edx, word ptr [r12 + 10]
	mov	r9, [r12 + 2]
	mov	r10d, [r12 + 12]
	add	r12, 16
	test	ecx, ecx
	jz	4f
	cmp	ecx, r8d
	jae	4f
	test	dx, dx
	jle	4f
	movq	xmm0, r9
	movdqa	xmm1, xmm0
	cmpltps	xmm1, xmm3
	movdqa	xmm2, xmm4
	cmpltps	xmm2, xmm0
	orps	xmm1, xmm2
	movq	rcx, xmm1
	test	rcx, rcx
	jnz	6f
	movdqa	xmm1, xmm0
	cmpunordps xmm1, xmm1
	movq	rcx, xmm1
	test	rcx, rcx
	jnz	4f
3:	movzx	ecx, word ptr [r12 - 16]
	mov	[rax + object_id], cx
	mov	[rax + object_count], dx
	movq	qword ptr [rax + object_pos], xmm0
	mov	[rax + object_uid], r10d
	add	rax, object_UKURAN
	cmp	[rbx + world_last_object_uid], r10d
	jae	5f
	mov	[rbx + world_last_object_uid], r10d
5:	cmp	r12, r13
	jne	2b
	mov	[rbx + world_objects + VEC_akhir], rax
	mov	eax, r11d
	INGAT
	LEPAS	32
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
	LANJUT
6:	mov	rcx, 0x7f8000007f800000
	mov	rdx, r9
	and	rdx, rcx
	xor	rdx, rcx
	test	edx, edx
	jz	4f
	shr	rdx, 32
	jz	4f
	movzx	edx, word ptr [r12 - 6]
	pxor	xmm1, xmm1
	maxps	xmm1, xmm0
	movaps	xmm2, [rip + ujung_dalam]
	minps	xmm2, xmm1
	movaps	xmm0, xmm2
	inc	r11d
	jmp	3b
4:	inc	r11d
	jmp	5b
AKHIR baca_objek

#define PULIHKAN restore_snapshot
FUNGSI PULIHKAN
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	144
	PROLOG_SELESAI
#define RS_rusak 32
#define RS_tempat 64
#define RS_baca 80
	mov	r13, A1
	mov	r14, A2
	STR_KOSONG rsp + RS_rusak
	xor	eax, eax
	mov	[rsp + RS_baca + BACA_waktu_lama], eax
	mov	[rsp + RS_baca + BACA_polos], eax
	PANGGIL	STRING_ASSIGN
	mov	eax, [r14 + world_snapshot_owner]
	mov	[r13 + world_owner], eax
	mov	eax, [r14 + world_snapshot_weather_id]
	mov	[r13 + world_weather_id], eax
	xor	ecx, ecx
	cmp	[r14 + world_snapshot_is_public], ecx
	setne	[r13 + world_is_public]
	mov	al, [r14 + world_snapshot_lock_state]
	mov	[r13 + world_lock_state], al
	mov	eax, [r14 + world_snapshot_world_timer]
	test	eax, eax
	cmovs	eax, ecx
	mov	[r13 + world_world_timer], eax
	inc	ecx
	mov	eax, [r14 + world_snapshot_minimum_entry_level]
	test	eax, eax
	cmovle	eax, ecx
	mov	[r13 + world_minimum_entry_level], eax
	mov	ecx, 100
	mov	eax, [r14 + world_snapshot_tempo]
	test	eax, eax
	cmovle	eax, ecx
	mov	[r13 + world_tempo], eax

	.macro	BACA_ANGKA kolom, tujuan, resep
	mov	rbx, [r14 + \kolom]
	mov	r12, [r14 + \kolom + VEC_akhir]
	mov	r15, rbx
	lea	A1, [r13 + \tujuan]
	call	baca_angka
	test	eax, eax
	jnz	1f
	cmp	r15, r12
	je	1f
	lea	A2, [rip + \resep]
	call	rusak
1:
	.endm
	BACA_ANGKA world_snapshot_access, world_access, rusak_akses
	BACA_ANGKA world_snapshot_access_offers, world_access_offers, rusak_tawaran

	mov	A1, r13
	call	kosongkan_daftar
	mov	rax, [r14 + world_snapshot_blocks]
	mov	rcx, [r14 + world_snapshot_blocks + VEC_akhir]
	mov	[rsp + RS_baca + BACA_awal], rax
	mov	[rsp + RS_baca + BACA_akhir], rcx
	cmp	rax, rcx
	jne	2f
	mov	A1, r13
	PANGGIL	GENERATE_WORLD
	jmp	5f
2:	lea	A1, [rsp + RS_baca]
	call	hitung_blocks
	test	al, al
	jnz	4f
	mov	ebx, [rsp + RS_baca + BACA_terbaca]
	mov	dword ptr [rsp + RS_baca + BACA_polos], 1
	lea	A1, [rsp + RS_baca]
	call	hitung_blocks
	test	al, al
	jnz	4f
	mov	dword ptr [rsp + RS_baca + BACA_polos], 0
	lea	A1, [rsp + RS_baca]
	call	hitung_blocks
	mov	[rsp + RS_tempat], rbx
	lea	A2, [rip + rusak_blocks]
	call	rusak
4:	mov	A1, r13
	lea	A2, [rsp + RS_baca]
	call	isi_blocks
	mov	eax, [rsp + RS_baca + BACA_asing]
	test	eax, eax
	jz	5f
	mov	[rsp + RS_tempat], rax
	lea	A2, [rip + rusak_id]
	call	rusak

5:	mov	A1, r13
	lea	A2, [r14 + world_snapshot_extras]
	call	baca_extras
	test	eax, eax
	jnz	1f
	lea	A2, [rip + rusak_extras]
	call	rusak
1:	lea	A1, [r13 + world_lock_areas]
	lea	A2, [r14 + world_snapshot_lock_areas]
	call	baca_gembok
	test	eax, eax
	jnz	1f
	lea	A2, [rip + rusak_gembok]
	call	rusak
1:	mov	A1, r13
	PANGGIL	world_refresh_lock_area_map
	mov	A1, r13
	PANGGIL	world_world_lock_index
	cdqe
	test	rax, rax
	js	1f
	lea	rax, [rax + rax * 4]
	add	rax, rax
	add	rax, [r13 + world_blocks]
	mov	cl, [r13 + world_is_public]
	shl	cl, 7
	and	byte ptr [rax + tile_state + 2], 0x7f
	or	[rax + tile_state + 2], cl
1:	mov	A1, r13
	lea	A2, [r14 + world_snapshot_objects]
	call	baca_objek
	test	eax, eax
	jz	1f
	mov	[rsp + RS_tempat], rax
	lea	A2, [rip + rusak_objek]
	call	rusak
1:	cmp	qword ptr [rsp + RS_rusak + STR_panjang], 0
	je	1f
	mov	[rsp + RS_tempat], r13
	lea	rax, [rsp + RS_rusak]
	mov	[rsp + RS_tempat + 8], rax
	lea	A1, [rip + data_rusak]
	lea	A2, [rsp + RS_tempat]
	call	a_cetak
1:	lea	A1, [rsp + RS_rusak]
	call	t_hapus
	mov	eax, [rsp + RS_baca + BACA_waktu_lama]
	and	eax, 1
	LEPAS	144
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR PULIHKAN

LOKAL rusak
	PROLOG_SELESAI
	lea	A1, [rsp + 8 + RS_rusak]
	lea	A3, [rsp + 8 + RS_tempat]
	jmp	t_susun
AKHIR rusak

LOKAL kosongkan_daftar
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	32
	PROLOG_SELESAI
	lea	rbx, [A1 + world_doors]
	lea	r12, [rip + unsur]
	lea	r13, [A1 + world_providers]
1:	mov	A2d, [r12]
	mov	rax, [rbx]
	cmp	A2d, 1 << 16
	jb	2f
	mov	A1, rbx
	call	b_bersih
	mov	rax, [rbx]
2:	mov	[rbx + VEC_akhir], rax
	mov	byte ptr [rbx + DAFTAR_stale], 1
	add	rbx, DAFTAR_UKURAN
	add	r12, 8
	cmp	rbx, r13
	jbe	1b
	LEPAS	32
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR kosongkan_daftar

	DATA_TETAP
	.p2align 1
milik_dunia:
	.irp v, world_access, world_access_offers, world_members, world_blocks, world_lock_areas, world_lock_area_map, world_objects, world_doors, world_random_blocks, world_signs, world_trees, world_providers, world_doors + DAFTAR_at, world_random_blocks + DAFTAR_at, world_signs + DAFTAR_at, world_trees + DAFTAR_at, world_providers + DAFTAR_at
	.short	\v
	.endr
	.short	0
	.text

LOKAL hapus_isi
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	A1, [rbx + world_ticket + 8]
	call	lepas_tiket
	mov	A1, rbx
	call	kosongkan_daftar
	lea	A1, [rbx + world_lock_areas]
	call	kosongkan_gembok
	lea	r12, [rip + milik_dunia]
	jmp	2f
1:	mov	A1, [rbx + rax]
	add	r12, 2
	PANGGIL	OPERATOR_DELETE
2:	movzx	eax, word ptr [r12]
	test	eax, eax
	jnz	1b
	mov	A1, rbx
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	jmp	t_hapus
AKHIR hapus_isi

FUNGSI world_init
	PROLOG_SELESAI

	mov	rax, [A2]
	lea	r10, [A2 + STR_lokal]
	lea	r11, [A1 + STR_lokal]
	cmp	rax, r10
	cmove	rax, r11
	mov	[A1], rax
	mov	rax, [A2 + STR_panjang]
	mov	[A1 + STR_panjang], rax
	mov	[A2], r10
	mov	qword ptr [A2 + STR_panjang], 0
	movups	xmm0, [r10]
	movups	[r11], xmm0
	mov	byte ptr [r10], 0
	mov	eax, world_UKURAN - 8
1:	mov	r10, [A2 + rax]
	mov	[A1 + rax], r10
	sub	eax, 8
	cmp	eax, STR_UKURAN
	jae	1b

	pxor	xmm0, xmm0
	.irp v, world_access, world_access + 16, world_access + 32, world_members, world_members + 16, world_members + 32, world_members + 48, world_members + 64, world_members + 80, world_ticket
	movups	[A2 + \v], xmm0
	.endr
	movups	[A2 + world_objects], xmm0
	mov	qword ptr [A2 + world_objects + VEC_ujung], 0
	mov	eax, 4 * DAFTAR_UKURAN
2:	movups	[A2 + world_doors + rax], xmm0
	movups	[A2 + world_doors + rax + 16], xmm0
	movups	[A2 + world_doors + rax + 32], xmm0
	sub	eax, DAFTAR_UKURAN
	jae	2b
	ret
AKHIR world_init
SAMA_DENGAN world_init_base, world_init

FUNGSI world_assign
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	call	hapus_isi
	mov	A1, rbx
	mov	A2, r12
	call	world_init
	mov	rax, rbx
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
AKHIR world_assign

FUNGSI HAPUS_DUNIA
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	cmp	byte ptr [A1 + world_dirty], 0
	je	1f
	call	SIMPAN_DUNIA
1:	mov	A1, rbx
	LEPAS	32
	PULIH	rbx
	jmp	hapus_isi
AKHIR HAPUS_DUNIA
SAMA_DENGAN world_destroy_base, HAPUS_DUNIA

FUNGSI world_needs_save
	PROLOG_SELESAI
	movzx	eax, byte ptr [A1 + world_dirty]
	mov	r10, [A1 + world_ticket]
	test	r10, r10
	jz	1f
	cmp	byte ptr [r10 + world_ticket_state], FAILED
	sete	r10b
	or	al, r10b
1:	ret
AKHIR world_needs_save

FUNGSI world_never_stored
	PROLOG_SELESAI
	mov	r10, [A1 + world_ticket]
	mov	eax, 1
	test	r10, r10
	jz	1f
	cmp	byte ptr [r10 + world_ticket_state], UNSTORED
	sete	al
1:	ret
AKHIR world_never_stored

LOKAL baca_kolom
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	RUANG_BIND(13)
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	lea	A1, [rsp + 32]
	mov	A3d, C_TEKS
	call	c_ikat_satu
	mov	A1, rbx
	lea	A2, [rsp + 32]
	PANGGIL	statement_bind_param
	mov	A1, rbx
	PANGGIL	statement_execute
	mov	rbx, [rbx + statement_pStmt]
	mov	A1, rbx
	PANGGIL	mysql_stmt_errno
	test	eax, eax
	jnz	8f
	lea	A1, [rsp + 32]
	lea	A2, [rip + ikat_kolom]
	mov	A3, r12
	call	c_ikat
	mov	A1, rbx
	lea	A2, [rsp + 32]
	PANGGIL	mysql_stmt_bind_result
	test	al, al
	jnz	8f
	mov	A1, rbx
	PANGGIL	mysql_stmt_store_result
	test	eax, eax
	jnz	8f
	mov	A1, rbx
	PANGGIL	mysql_stmt_fetch
	cmp	eax, 100
	je	7f
	test	eax, eax
	jz	1f
	cmp	eax, 101
	jne	8f
1:	xor	r13d, r13d
2:	mov	r14, [r12 + BARIS_panjang + r13 * 8]
	test	r14, r14
	jz	3f
	lea	rax, [r13 + r13 * 2]
	lea	r14, [r12 + BLOB_awal + rax * 8]
	mov	A1, r14
	mov	A2, [r12 + BARIS_panjang + r13 * 8]
	call	c_cadang
	add	rax, [r12 + BARIS_panjang + r13 * 8]
	mov	[r14 + VEC_akhir], rax
	lea	A1, [rsp + 32]
	mov	A2, r14
	mov	A3d, C_VEKTOR
	call	c_ikat_satu
	lea	rcx, [r12 + BARIS_panjang + r13 * 8]
	mov	[rax + BIND_length], rcx
	mov	A2, rax
	mov	A1, rbx
	lea	A3d, [r13 + 7]
	xor	A4d, A4d
	PANGGIL	mysql_stmt_fetch_column
	test	eax, eax
	jnz	8f
3:	inc	r13d
	cmp	r13d, 6
	jne	2b
	mov	eax, 1
	jmp	9f
7:	xor	eax, eax
	jmp	9f
8:	mov	A1, rbx
	PANGGIL	mysql_stmt_error
	mov	[rsp + 48], rax
	mov	A1, rax
	PANGGIL	strlen
	mov	[rsp + 40], rax
	mov	[rsp + 32], r12
	lea	A1, [rip + gagal_memuat]
	lea	A2, [rsp + 32]
	call	a_cetak
	mov	eax, 2
9:	LEPAS	RUANG_BIND(13)
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR baca_kolom

LOKAL tunggu_dunia
	RUANG	40
	PROLOG_SELESAI
	mov	[rsp + 32], A1
	lea	A1, [rip + kunci_dunia]
	lea	A2, [rsp + 32]
	call	c_tunggu
	LEPAS	40
	ret
AKHIR tunggu_dunia

FUNGSI_JAGA world_init_2
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	(32+BARIS_UKURAN)
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	add	A1, STR_UKURAN
	xor	A2d, A2d
	mov	A3d, world_UKURAN - STR_UKURAN
	PANGGIL	memset
	lea	A1, [rsp + 32]
	xor	A2d, A2d
	mov	A3d, BARIS_UKURAN
	PANGGIL	memset
	STR_KOSONG rbx + world_name
	mov	dword ptr [rbx + world_minimum_entry_level], 1
	mov	dword ptr [rbx + world_tempo], 100
	mov	eax, 4 * DAFTAR_UKURAN
1:	mov	word ptr [rbx + world_doors + DAFTAR_stale + rax], 0x101
	sub	eax, DAFTAR_UKURAN
	jae	1b
	mov	A1, rbx
	mov	A2, r12
.Lw1:	PANGGIL	STRING_ASSIGN
	mov	A1, r12
	call	ambil_cache
	mov	r13, rax
	test	rax, rax
	jz	2f
	mov	A1, rbx
	mov	A2, r13
	call	world_assign
	mov	A1, r13
	call	c_hapus_dunia
	jmp	.Lw2
2:	xor	r13d, r13d
	cmp	qword ptr [r12 + STR_panjang], 0
	je	3f

	mov	A1, r12
	call	tunggu_dunia
	test	al, al
	jz	8f
	movups	xmm0, [r12]
	movups	[rsp + 32], xmm0
	lea	A1, [rip + sql_baca]
	lea	A2, [rip + baca_kolom]
	lea	A3, [rsp + 32]
	call	c_tanya
	cmp	eax, 1
	ja	8f
	jb	3f
	mov	A1, rbx
	lea	A2, [rsp + 32]
	call	PULIHKAN
	movzx	eax, al
	lea	r13d, [rax + STORED]
	jmp	4f
3:	mov	A1, rbx
	PANGGIL	GENERATE_WORLD
4:	mov	A1, rbx
	mov	A2d, r13d
	call	buat_tiket
	mov	[rbx + world_ticket + 8], rax
	add	rax, TIKET_isi
	mov	[rbx + world_ticket], rax
	PANGGIL	TICKS
	mov	[rbx + world_last_save], eax
.Lw2:	lea	A1, [rsp + 32]
	call	buang_blob
	INGAT
	LEPAS	(32+BARIS_UKURAN)
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
	LANJUT
8:	lea	A1, [rip + sibuk]
.Lw3:	PANGGIL	_ZSt21__throw_runtime_errorPKc
	nop
.Lw4:	mov	r12, rax
	lea	A1, [rsp + 32]
	call	buang_blob
	mov	A1, rbx
	call	hapus_isi
	mov	A1, r12
	PANGGIL	_Unwind_Resume
	nop
.Lw5:
TABEL_JAGA world_init_2
	LEWAT	world_init_2, world_init_2, .Lw1
	JAGA	world_init_2, .Lw1, .Lw2, .Lw4
	LEWAT	world_init_2, .Lw2, .Lw3
	JAGA	world_init_2, .Lw3, .Lw4, .Lw4
	LEWAT	world_init_2, .Lw4, .Lw5
TABEL_SELESAI world_init_2
SAMA_DENGAN world_init_base_2, world_init_2

FUNGSI world_exists
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	call	cari_cache
	test	rax, rax
	jnz	1f
	mov	A1, rbx
	call	tunggu_dunia
	test	al, al
	jz	1f
	lea	A1, [rip + sql_ada]
	lea	A2, [rip + ada_baris]
	mov	A3, rbx
	call	c_tanya
	jmp	2f
1:	mov	eax, 1
2:	LEPAS	32
	PULIH	rbx
	ret
AKHIR world_exists

LOKAL ada_baris
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	RUANG_BIND(1)
	PROLOG_SELESAI
	mov	rbx, A1
	lea	A1, [rsp + 32]
	mov	A3d, C_TEKS
	call	c_ikat_satu
	mov	A1, rbx
	mov	A2, rax
	PANGGIL	statement_bind_param
	mov	A1, rbx
	PANGGIL	statement_execute
	mov	rbx, [rbx + statement_pStmt]
	mov	A1, rbx
	PANGGIL	mysql_stmt_errno
	test	eax, eax
	jnz	1f
	mov	A1, rbx
	PANGGIL	mysql_stmt_store_result
	test	eax, eax
	jnz	1f
	mov	A1, rbx
	PANGGIL	mysql_stmt_num_rows
	test	rax, rax
1:	setne	al
	LEPAS	RUANG_BIND(1)
	PULIH	r12
	PULIH	rbx
	ret
AKHIR ada_baris

LOKAL boleh_simpan
	PROLOG_SELESAI
	xor	eax, eax
	test	A1, A1
	jz	1f
	cmp	byte ptr [A1 + player_logged_in], al
	je	1f
	cmp	byte ptr [A1 + player_displaced], al
	jne	1f
	cmp	qword ptr [A1 + player_account_name + STR_panjang], rax
	setne	al
1:	ret
AKHIR boleh_simpan

LOKAL lepas_pekerjaan
	PROLOG_SELESAI
	cmp	A3d, 3
	mov	A1, [A1]
	je	lepas_tiket
	xor	eax, eax
	ret
AKHIR lepas_pekerjaan

LOKAL tulis_baris
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	RUANG_BIND(14)
	PROLOG_SELESAI
	mov	rbx, [A1]
	mov	r12, A2
	lea	A1, [rsp + 32]
	lea	A2, [rip + ikat_simpan]
	lea	A3, [rbx + TIKET_isi]
	call	c_ikat
	mov	A4d, eax
	mov	A1, r12
	lea	A2, [rip + sql_simpan]
	lea	A3, [rsp + 32]
	PANGGIL	DB_EXECUTE
	mov	ecx, FAILED
	movzx	eax, al
	sub	ecx, eax
	mov	[rbx + TIKET_status], cl
	LEPAS	RUANG_BIND(14)
	PULIH	r12
	PULIH	rbx
	ret
AKHIR tulis_baris

FUNGSI_JAGA SIMPAN_DUNIA
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	64
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r13, [rip + sedang_disimpan]
	cmp	r13, rbx
	je	9f
	cmp	qword ptr [rbx + world_name + STR_panjang], 0
	je	9f
	mov	rax, [rbx + world_blocks + VEC_akhir]
	sub	rax, [rbx + world_blocks]
	cmp	rax, UBIN * tile_UKURAN
	jne	9f
	lea	A1, [rsp + 32]
	LETAK	A2, metrics_world_save_us
	PANGGIL	metrics_timer_init
	xor	r12d, r12d
	mov	A1, rbx
	mov	A2d, PENDING
.Lp1:	call	buat_tiket
	mov	r12, rax
	mov	[rsp + 48], rbx
	mov	[rsp + 56], rax
	lea	A1, [rip + simpan_isinya]
	lea	A2, [rsp + 48]
	call	c_bersama
	nop
.Lp2:	mov	A1, r12
	call	lepas_tiket
	lea	A1, [rsp + 32]
	PANGGIL	metrics_timer_destroy
9:	INGAT
	LEPAS	64
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
	LANJUT
.Lp3:	mov	rbx, rax
	mov	[rip + sedang_disimpan], r13
	mov	A1, r12
	call	lepas_tiket
	lea	A1, [rsp + 32]
	PANGGIL	metrics_timer_destroy
	mov	A1, rbx
	PANGGIL	_Unwind_Resume
	nop
.Lp4:
TABEL_JAGA SIMPAN_DUNIA
	LEWAT	SIMPAN_DUNIA, SIMPAN_DUNIA, .Lp1
	JAGA	SIMPAN_DUNIA, .Lp1, .Lp2, .Lp3
	LEWAT	SIMPAN_DUNIA, .Lp2, .Lp4
TABEL_SELESAI SIMPAN_DUNIA

LOKAL simpan_isinya
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	48
	PROLOG_SELESAI
	mov	rbx, [A1]
	mov	r12, [A1 + 8]
	mov	r15, [rip + sedang_disimpan]
	mov	[rip + sedang_disimpan], rbx
	mov	r13, [rbx + world_members]
	mov	r14, [rbx + world_members + VEC_akhir]
	jmp	2f
1:	mov	rax, [r13]
	add	r13, 8
	mov	A1, [rax + ENetPeer_data]
	call	boleh_simpan
	test	al, al
	jz	2f
	cmp	byte ptr [A1 + player_dirty], 0
	je	2f
	PANGGIL	SIMPAN_SEMUA
2:	cmp	r13, r14
	jne	1b
	mov	byte ptr [rbx + world_dirty], 0
	PANGGIL	TICKS
	mov	[rbx + world_last_save], eax
	mov	A1, [rbx + world_ticket]
	test	A1, A1
	jz	3f
	cmp	byte ptr [A1 + world_ticket_state], FAILED
	je	3f
	lea	A2, [r12 + TIKET_isi]
	call	same_content
	test	al, al
	jnz	4f
3:	mov	A1, [rbx + world_ticket + 8]
	lock add dword ptr [r12 + TIKET_dipakai], 2
	lea	rax, [r12 + TIKET_isi]
	mov	[rbx + world_ticket], rax
	mov	[rbx + world_ticket + 8], r12
	call	lepas_tiket
	mov	[rsp + 32], rbx
	lea	A1, [rip + kunci_dunia]
	lea	A2, [rsp + 32]
	mov	A3, r12
	lea	A4, [rip + pasangan_simpan]
	call	c_serahkan
4:	mov	[rip + sedang_disimpan], r15
	LEPAS	48
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR simpan_isinya

LOKAL cari_cache
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	r12, A1
	mov	rbx, [rip + cache]
	jmp	2f
1:	mov	A1, [rbx]
	mov	A2, r12
	call	a_sama
	je	3f
	add	rbx, 16
2:	cmp	rbx, [rip + cache + VEC_akhir]
	jne	1b
	xor	ebx, ebx
3:	mov	rax, rbx
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
AKHIR cari_cache

LOKAL cabut_cache
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, [A1]
	mov	A3, [rip + cache + VEC_akhir]
	sub	A3, 16
	mov	[rip + cache + VEC_akhir], A3
	sub	A3, A1
	lea	A2, [A1 + 16]
	PANGGIL	memmove
	mov	rax, rbx
	LEPAS	32
	PULIH	rbx
	ret
AKHIR cabut_cache

LOKAL ambil_cache
	RUANG	40
	PROLOG_SELESAI
	call	cari_cache
	test	rax, rax
	jz	1f
	mov	A1, rax
	call	cabut_cache
1:	LEPAS	40
	ret
AKHIR ambil_cache

LOKAL buang_cache
	RUANG	40
	PROLOG_SELESAI
	call	cabut_cache
	mov	A1, rax
	LEPAS	40
	jmp	c_hapus_dunia
AKHIR buang_cache

FUNGSI world_store_take
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	A1, A2
	call	ambil_cache
	mov	[rbx], rax
	mov	rax, rbx
	LEPAS	32
	PULIH	rbx
	ret
AKHIR world_store_take

FUNGSI world_store_size
	PROLOG_SELESAI
	mov	rax, [rip + cache + VEC_akhir]
	sub	rax, [rip + cache]
	shr	rax, 4
	ret
AKHIR world_store_size

FUNGSI world_store_put
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	64
	PROLOG_SELESAI
	mov	r12, A1
	mov	rbx, [A1]
	test	rbx, rbx
	jz	9f
	cmp	qword ptr [rbx + world_name + STR_panjang], 0
	je	9f
	mov	A1, rbx
	call	SIMPAN_DUNIA
	mov	A1, rbx
	call	world_never_stored
	test	al, al
	jnz	9f

	mov	qword ptr [rbx + world_visitors], 0
	mov	rax, [rbx + world_random_blocks]
	mov	[rbx + world_random_blocks + VEC_akhir], rax
	mov	byte ptr [rbx + world_random_blocks + DAFTAR_stale], 1
	PANGGIL	TILE_KINDS
	mov	[rsp + 32], rax
	mov	rax, [rbx + world_blocks]
	mov	[rsp + 40], rax
	mov	rcx, [rbx + world_blocks + VEC_akhir]
	jmp	2f
1:	mov	word ptr [rax + tile_hits], 0
	add	rax, tile_UKURAN
2:	cmp	rax, rcx
	jne	1b
	lea	r13, [rbx + world_doors]
	lea	r14, [rip + unsur]
3:	mov	r15, [r13 + VEC_akhir]
	cmp	r15, [r13]
	je	4f
	mov	eax, [r14 + 4]
	mov	[rsp + 48], eax
	mov	A1, r13
	xor	A2d, A2d
	mov	A3d, [r14]
	call	b_data
	mov	A1, r13
	lea	A2, [rip + yatim]
	mov	A3d, [r14]
	lea	A4, [rsp + 32]
	call	b_saring
	cmp	r15, [r13 + VEC_akhir]
	jne	4f
	mov	byte ptr [r13 + DAFTAR_stale], 0
4:	add	r13, DAFTAR_UKURAN
	add	r14, 8
	lea	rax, [rbx + world_providers]
	cmp	r13, rax
	jbe	3b
	mov	A1, rbx
	call	cari_cache
	test	rax, rax
	jz	5f
	mov	A1, rax
	call	buang_cache
5:	mov	qword ptr [r12], 0
	PANGGIL	TICKS
	mov	r13d, eax
	lea	A1, [rip + cache]
	mov	A2d, 16
	call	t_ruang
	mov	[rax], rbx
	mov	[rax + 8], r13
	PANGGIL	TICKS
	mov	A1d, eax
	INGAT
	LEPAS	64
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	jmp	DETAK_CACHE
	LANJUT
9:	LEPAS	64
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR world_store_put

FUNGSI DETAK_CACHE
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	RUANG	40
	PROLOG_SELESAI
	mov	r12d, A1d
	call	world_store_size
	xor	r13d, r13d
	sub	rax, 64
	cmova	r13, rax
	mov	rbx, [rip + cache]
	jmp	4f
1:	mov	rbp, [rbx]
	mov	A1, rbp
	call	world_needs_save
	test	al, al
	jz	2f
	mov	eax, r12d
	sub	eax, [rbp + world_last_save]
	cmp	eax, AUTOSAVE_SECONDS
	jb	2f
	mov	A1, rbp
	call	SIMPAN_DUNIA
2:
	mov	rax, [rbp + world_ticket]
	cmp	byte ptr [rax + world_ticket_state], STORED
	jne	3f
	mov	eax, r12d
	sub	eax, [rbx + 8]
	cmp	eax, 300
	setae	al
	test	r13, r13
	setne	cl
	or	al, cl
	jz	3f
	mov	A1, rbx
	call	buang_cache
	sub	r13, 1
	adc	r13, 0
	jmp	4f
3:	add	rbx, 16
4:	cmp	rbx, [rip + cache + VEC_akhir]
	jne	1b
5:	call	world_store_size
	cmp	rax, 64 * 4
	jbe	6f
	lea	A1, [rip + dibuang]
	mov	A2, [rip + cache]
	call	a_cetak
	mov	A1, [rip + cache]
	call	buang_cache
	jmp	5b
6:	LEPAS	40
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR DETAK_CACHE

FUNGSI save_world_around
	PROLOG_SELESAI
	mov	A1, [A1 + player_current_world]
	test	A1, A1
	jnz	SIMPAN_DUNIA
	ret
AKHIR save_world_around

FUNGSI autosave_dirty_state
	PROLOG_SELESAI
	movzx	A2d, A1b
	lea	A1, [rip + simpan_kotor]
	jmp	c_bersama
AKHIR autosave_dirty_state

LOKAL simpan_kotor
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	32
	PROLOG_SELESAI
	mov	r13d, A1d
	LETAK	r12, world_table
	mov	rbx, [r12 + open_worlds_order]
	jmp	2f
1:	mov	A1, [rbx]
	add	rbx, 8
	call	world_needs_save
	or	al, r13b
	jz	2f
	mov	A1, [rbx - 8]
	call	SIMPAN_DUNIA
2:	cmp	rbx, [r12 + open_worlds_order + VEC_akhir]
	jne	1b
	mov	rbx, [rip + cache]
	jmp	4f
3:	mov	A1, [rbx]
	add	rbx, 16
	call	world_needs_save
	test	al, al
	jz	4f
	mov	A1, [rbx - 16]
	call	SIMPAN_DUNIA
4:	cmp	rbx, [rip + cache + VEC_akhir]
	jne	3b
	LETAK	rax, net_host
	mov	rax, [rax]
	test	rax, rax
	jz	9f
	mov	rbx, [rax + ENetHost_peers]
	mov	r12, [rax + ENetHost_peerCount]
	jmp	6f
5:	mov	A1, [rbx + ENetPeer_data]
	add	rbx, ENetPeer_UKURAN
	call	boleh_simpan
	test	al, al
	jz	6f
	mov	al, [A1 + player_dirty]
	or	al, r13b
	jz	6f
	PANGGIL	SIMPAN_SEMUA
6:	sub	r12, 1
	jae	5b
9:	LEPAS	32
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR simpan_kotor

FUNGSI autosave_tick
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	40
	PROLOG_SELESAI
	mov	r12d, A1d
	cmp	byte ptr [rip + sudah_detik], 0
	jne	1f
	mov	byte ptr [rip + sudah_detik], 1
	mov	[rip + detik_terakhir], A1d
1:	cmp	A1d, [rip + detik_terakhir]
	je	9f
	PANGGIL	STEADY_NOW
	lea	r13, [rax + 2000000]
	mov	r15d, 1
	mov	A1d, r12d
	call	DETAK_CACHE
	LETAK	rbp, world_table
	mov	rbx, [rbp + open_worlds_order]
	jmp	3f
2:	mov	r14, [rbx]
	add	rbx, 8
	mov	A1, r14
	call	world_needs_save
	test	al, al
	jz	3f
	mov	eax, r12d
	sub	eax, [r14 + world_last_save]
	cmp	eax, AUTOSAVE_SECONDS
	jb	3f
	PANGGIL	STEADY_NOW
	cmp	rax, r13
	jge	4f
	mov	A1, r14
	call	SIMPAN_DUNIA
	jmp	3f
4:	xor	r15d, r15d
3:	cmp	rbx, [rbp + open_worlds_order + VEC_akhir]
	jne	2b

	LETAK	rbp, net_host
	mov	rbp, [rbp]
	test	rbp, rbp
	jz	8f
	mov	eax, r12d
	sub	eax, [rip + detik_terakhir]
	mov	ecx, AUTOSAVE_SECONDS
	cmp	eax, ecx
	cmova	eax, ecx
	mov	rdx, [rbp + ENetHost_peerCount]
	test	rdx, rdx
	jz	8f
	imul	rax, rdx
	add	rax, AUTOSAVE_SECONDS - 1
	xor	edx, edx
	div	rcx
	mov	rbx, rax
	jmp	6f
5:	PANGGIL	STEADY_NOW
	cmp	rax, r13
	jge	7f
	mov	rax, [rip + giliran]
	inc	qword ptr [rip + giliran]
	xor	edx, edx
	div	qword ptr [rbp + ENetHost_peerCount]
	imul	rax, rdx, ENetPeer_UKURAN
	add	rax, [rbp + ENetHost_peers]
	cmp	dword ptr [rax + ENetPeer_state], TERSAMBUNG
	jne	6f
	mov	A1, [rax + ENetPeer_data]
	call	boleh_simpan
	test	al, al
	jz	6f
	cmp	byte ptr [A1 + player_dirty], 0
	je	6f
	PANGGIL	SIMPAN_SEMUA
6:	sub	rbx, 1
	jae	5b
	jmp	8f
7:	xor	r15d, r15d
8:	test	r15d, r15d
	jz	9f
	mov	[rip + detik_terakhir], r12d
9:	LEPAS	40
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR autosave_tick
