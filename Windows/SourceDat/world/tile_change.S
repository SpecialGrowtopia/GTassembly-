#include "tiles.inc"

#define TINJU 18
#define WRENCH 32
#define PERMATA 112
#define BENIH 0x13
#define TANGAN (player_clothing + 5 * 4)
#define S_KIRI 0x20
#define S_NYALA 0x40
#define S_UMUM 0x80
#define S_CAMPURAN 0x1d
#define S_AIR 0x04
#define S_LEM 0x08
#define S_API 0x10
#define S_CAT 0xe0
#if lock_area_air_only != lock_area_ignore_empty_air + 1 || lock_area_builder_only != lock_area_ignore_empty_air + 2 || lock_area_restrict_admins != lock_area_ignore_empty_air + 3 || tile_fg != 0 || tile_bg != 2 || tile_hits != 8 || item_raw_name != 0 || provider_tick != 0 || tree_tick != 0
#error susunan block, item, provider, atau tree berubah
#endif

#define AKSI_tile move_packet_UKURAN
#define AKSI_T 64
#define AKSI_S 128
#define AKSI_S2 160
#define AKSI_SALIN 192
#define AKSI_LETAK 256
#define AKSI_LAPIS 264
#define AKSI_UKURAN 280
#define LOKAL_ (48 + AKSI_UKURAN)

.macro ACAK dari, sampai
	mov	A1d, \dari
	mov	A2d, \sampai
	PANGGIL	random_range
.endm
.macro TANDA k, alamat, bit
	test	byte ptr [\alamat], \bit
	setnz	al
	add	al, '0'
	mov	[rbx + AKSI_T + \k * 8], al
.endm

.macro KATA_B isi:vararg
	DATA_TETAP
.Lkc\@:	.byte	.Lkb\@ - .Lka\@
.Lka\@:	.ascii	\isi
.Lkb\@:
	.text
	lea	A2, [rip + .Lkc\@]
.endm

.macro PAKET_SALINAN
	mov	r11, rbx
	lea	r10, [rbx + AKSI_SALIN]
	call	salin_paket
	mov	A2, r10
.endm

FUNGSI change_tile
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	LOKAL_ + 32
	PROLOG_SELESAI
	mov	r12, A1
	mov	rax, [A1 + ENetEvent_peer]
	mov	rbp, [rax + ENetPeer_data]
	mov	r13, [rbp + player_current_world]
	cmp	dword ptr [rbp + player_netid], 0
	je	.Lselesai
	test	r13, r13
	jz	.Lselesai
	lea	rbx, [rsp + LOKAL_ - AKSI_UKURAN]
	mov	r11, A2
	mov	r10, rbx
	call	salin_paket
	call	bidik
	test	eax, eax
	jz	.Lselesai
	movzx	eax, byte ptr [rbx + move_packet_type]
	mov	[rbx + move_packet_type], eax
	test	byte ptr [r14 + tile_state + 3], S_API
	jz	1f
	cmp	dword ptr [rbp + TANGAN], 0x453fa000
	jne	1f
	call	padamkan
	jmp	.Lselesai
1:	call	boleh
	test	eax, eax
	jz	.Lselesai
	mov	eax, [rbx + move_packet_id]
	cmp	eax, TINJU
	jne	2f
	cmp	dword ptr [rbp + TANGAN], 0x45ab4000
	jne	1f
	call	rayman
1:	call	pukul
	jmp	.Lselesai
2:	cmp	eax, WRENCH
	je	.Lwrench
	cmp	byte ptr [r15 + item_cloth_type], 10
	jne	.Lbaju
	cmp	byte ptr [r15 + item_type], 8
	je	.Lpakai
	xor	eax, eax
	mov	[rsp + LOKAL_ + 8], eax
	cmp	byte ptr [r15 + item_type], 0x12
	sete	al
	mov	[rbx + AKSI_LAPIS], rax
	mov	A1, rbp
	movzx	A2d, word ptr [r15 + item_id]
	PANGGIL	player_have_slot
	test	ax, ax
	jz	.Lselesai
	movzx	eax, byte ptr [r15 + item_type]
	cmp	eax, 0x0d
	je	1f
	cmp	eax, 0x04
	je	1f
	cmp	eax, 0x0f
	jne	2f
	cmp	byte ptr [rbp + player_role], 0
	jne	2f
	mov	ecx, [rbp + player_user_id]
	cmp	ecx, [r13 + world_owner]
	je	2f
1:	KATA_B	"You can't place that here!"
.Lucap:
	call	balon
	jmp	.Lselesai
2:	cmp	eax, BENIH
	jne	.Lbukan_sambung
	movsx	rax, word ptr [r14 + tile_fg]
	call	b_item
	cmp	byte ptr [rax + item_type], BENIH
	jne	.Lbukan_sambung
	mov	al, [r14 + tile_state + 2]
	and	al, S_CAMPURAN
	cmp	al, S_CAMPURAN
	jne	1f
	KATA_B	"It would be too dangerous to try to mix three seeds."
	jmp	.Lucap
1:	LETAK	rax, item_table
	mov	rax, [rax]
	cmp	rax, [rip + campuran_dari]
	je	1f
	call	daftar_campuran
1:	movzx	eax, word ptr [r15 + item_id]
	movzx	ecx, word ptr [r14 + tile_fg]
	call	cari_campuran
	movsx	rax, word ptr [r14 + tile_fg]
	mov	[rsp + LOKAL_ + 8], ecx
	test	ecx, ecx
	jnz	1f
	call	b_item
	mov	[rbx + AKSI_T], rax
	mov	[rbx + AKSI_T + 8], r15
	lea	A2, [rip + tidak_cocok]
	call	balon_susun
	jmp	.Lselesai
1:	call	ambil_satu
	test	al, al
	jz	.Lselesai
	mov	eax, [rsp + LOKAL_ + 8]
	call	b_item
	mov	r10, rax
	mov	rax, [r10 + SV_teks]
	mov	[rbx + AKSI_T + 24], rax
	mov	rax, [r10 + SV_panjang]
	lea	rcx, [rax - 5]
	cmp	rax, 5
	cmovae	rax, rcx
	mov	[rbx + AKSI_T + 16], rax
	movzx	eax, word ptr [r10 + item_splice]
	call	b_item
	mov	[rbx + AKSI_T], rax
	movzx	eax, word ptr [r10 + item_splice + 2]
	call	b_item
	mov	[rbx + AKSI_T + 8], rax
	lea	A2, [rip + tercampur]
	call	balon_susun
	PANGGIL	ticks
	mov	[rbx + AKSI_S + tree_tick], eax
	lea	A1, [r13 + world_trees]
	mov	A3d, J_POHON
	call	data_di_sini
	test	rax, rax
	jz	1f
	mov	ecx, [rbx + AKSI_S + tree_tick]
	mov	[rax + tree_tick], ecx
	jmp	2f
1:	mov	byte ptr [rbx + AKSI_S + tree_fruit], 1
	mov	rax, [rbx + move_packet_punch]
	mov	[rbx + AKSI_S + tree_pos], rax
	lea	A1, [r13 + world_trees]
	lea	A2, [rbx + AKSI_S]
	mov	A3d, J_POHON
	call	b_taruh
2:	and	byte ptr [r14 + tile_state + 2], AREA
	or	byte ptr [r14 + tile_state + 2], S_CAMPURAN
	mov	eax, [rsp + LOKAL_ + 8]
	mov	[r14 + tile_fg], ax
	mov	byte ptr [r13 + world_dirty], 1
	call	kurangi_satu
	call	perbarui
	jmp	.Lselesai
.Lbukan_sambung:
	mov	rax, [rbx + AKSI_LAPIS]
	cmp	word ptr [r14 + rax * 2], 0
	jne	.Lselesai
	cmp	byte ptr [r15 + item_collision], 1
	jne	1f
	movq	xmm0, qword ptr [rbx + move_packet_pos]
	call	di_sana
	je	.Lselesai
1:	cmp	byte ptr [r15 + item_type], GEMBOK
	jne	.Lpasang
	movzx	eax, word ptr [r15 + item_id]
	call	b_petak
	seta	al
	mov	[rsp + LOKAL_], al
	cmp	dword ptr [rbx + AKSI_tile], 0
	jne	1f
	KATA_B	"For some reason, a lock can't be placed here. I wonder why.."
	jmp	.Ltolak_ucap
1:	test	al, al
	jz	1f
	mov	eax, [r13 + world_owner]
	cmp	eax, [rbp + player_user_id]
	jne	1f
	mov	A1, r13
	PANGGIL	world_world_lock_index
	test	eax, eax
	js	1f
	KATA_B	"Only one `$World Lock`` can be placed in a world, you'd have to remove the other one first."
	jmp	.Ltolak_ucap
1:	call	bisa_pasang
	test	al, al
	jnz	1f
	call	milik_orang
	jmp	.Ltolak
1:	call	pemilik
	mov	edx, [rbp + player_user_id]
	mov	ecx, [r13 + world_owner]
	test	ecx, ecx
	jle	1f
	cmp	ecx, edx
	jne	2f
1:	test	eax, eax
	jle	1f
	cmp	eax, edx
	je	1f
2:	lea	A1, [rbx + AKSI_S2]
	mov	[rbx + AKSI_T], A1
	mov	A2d, eax
	PANGGIL	username_of
	lea	A2, [rip + tanpa_gembok]
	call	balon_susun
	lea	A1, [rbx + AKSI_S2]
	call	t_hapus
	jmp	.Ltolak
1:	cmp	byte ptr [rsp + LOKAL_], 0
	je	1f
	mov	A1, r13
	mov	A2d, [rbp + player_user_id]
	PANGGIL	world_has_other_locks
	test	al, al
	jz	1f
	mov	[rbx + AKSI_T], r15
	lea	A2, [rip + ada_gembok_lain]
	call	balon_susun
	jmp	.Ltolak
.Ltolak_ucap:
	call	balon
.Ltolak:
	call	suara_terkunci
	jmp	.Lselesai
1:	call	ambil_satu
	test	al, al
	jz	.Lselesai
	call	lupakan
	and	dword ptr [r14 + tile_state], 0xff000000
	call	hadap
	mov	[r14 + tile_state + 2], al
	movzx	eax, word ptr [r15 + item_id]
	mov	[r14 + tile_fg], ax
	mov	byte ptr [r14 + tile_hits], 0
	call	b_petak
	jbe	.Lgembok_area
	mov	A1, r13
	PANGGIL	world_clear_world_lock
	mov	eax, [rbp + player_user_id]
	mov	[r13 + world_owner], eax
	mov	A1, rbp
	lea	A2, [rip + nama_hijau]
	call	nama_tampil
	mov	A1, r12
	PANGGIL	send_name_changed
	mov	r10, rbp
	call	cari_milik
	test	rax, rax
	jnz	2f
	mov	rax, [rbp + player_my_worlds]
	cmp	rax, [rbp + player_my_worlds + VEC_akhir]
	jne	1f
	lea	A1, [rbp + player_my_worlds]
	mov	A2d, 200 * STR_UKURAN
	call	t_ruang
	mov	r10, rax
	mov	ecx, 200
	call	b_teks_kosong
1:	mov	A1, [rbp + player_my_worlds]
	call	t_hapus
	mov	r10, [rbp + player_my_worlds]
	mov	r9d, J_TEKS
1:	lea	r11, [r10 + STR_UKURAN]
	cmp	r11, [rbp + player_my_worlds + VEC_akhir]
	je	1f
	call	b_geser
	add	r10, STR_UKURAN
	jmp	1b
1:	mov	A1, r10
	mov	A2, [r13 + world_name]
	mov	A3, [r13 + world_name + STR_panjang]
	call	t_buat
2:	lea	rax, [r13 + world_name]
	mov	[rbx + AKSI_T], rax
	lea	rax, [rbp + player_account_name]
	mov	[rbx + AKSI_T + 8], rax
	lea	A2, [rip + gembok_dipasang]
	call	susun
	lea	A2, [rip + var_kabar]
	xor	A3d, A3d
	call	siarkan
	lea	A2, [rip + var_dikunci]
	call	suara
	jmp	2f
.Lgembok_area:
	mov	A1, r13
	lea	A2, [rbx + move_packet_punch]
	PANGGIL	world_remove_lock_area
	lea	A1, [r13 + world_lock_areas]
	mov	A2d, lock_area_UKURAN
	call	t_ruang
	mov	[rsp + LOKAL_ + 8], rax
	mov	ecx, lock_area_UKURAN
1:	mov	qword ptr [rax + rcx - 8], 0
	sub	ecx, 8
	jnz	1b
	mov	rcx, [rbx + move_packet_punch]
	mov	[rax + lock_area_pos], rcx
	mov	ecx, [rbp + player_user_id]
	mov	[rax + lock_area_owner], ecx
	mov	dword ptr [rax + lock_area_entry_level], 1
	mov	A1, r13
	mov	A2, rax
	movzx	A3d, word ptr [r15 + item_id]
	xor	A4d, A4d
	PANGGIL	world_apply_lock_area
	mov	[rsp + LOKAL_ + 16], al
	KATA_B	"Area Locked."
	call	balon
	lea	A2, [rip + var_dikunci]
	call	suara
	cmp	byte ptr [rsp + LOKAL_ + 16], 0
	je	2f
	mov	rax, [rsp + LOKAL_ + 8]
	mov	A1, r13
	mov	A2d, [rax + lock_area_owner]
	movzx	A3d, word ptr [r15 + item_id]
	lea	A4, [rbx + move_packet_punch]
	add	rax, lock_area_tiles
	ARG5Q	rax
	PANGGIL	broadcast_lock_packet
2:	call	tandai
	call	kurangi_satu
	mov	rax, [rbx + move_packet_punch]
	mov	r11, r14
	call	siarkan_tile
	mov	A1, r13
	PANGGIL	world_save
	jmp	.Lselesai
.Lpasang:
	call	ambil_satu
	test	al, al
	jz	.Lselesai
	cmp	dword ptr [rbx + AKSI_LAPIS], 0
	jne	.Lisi
	call	lupakan
	movzx	eax, byte ptr [r15 + item_type]
	mov	r10, [rbx + move_packet_punch]
	cmp	eax, BENIH
	je	.Ltanam
	cmp	eax, 0x02
	je	1f
	cmp	eax, 0x1a
	je	2f
	cmp	eax, 0x0a
	je	3f
	cmp	eax, 0x09
	je	4f
	cmp	eax, 0x26
	jne	.Lisi
	PANGGIL	ticks
	mov	[rbx + AKSI_S + provider_tick], eax
	mov	rax, [rbx + move_packet_punch]
	mov	[rbx + AKSI_S + provider_pos], rax
	lea	A1, [r13 + world_providers]
	mov	A3d, J_PENYEDIA
	jmp	5f
1:	mov	byte ptr [rsp + LOKAL_ + 8], 1
2:	mov	[rbx + AKSI_S + door_pos], r10
	mov	ecx, 3
	call	teks_kosong
	lea	A1, [r13 + world_doors]
	mov	A3d, J_PINTU
	jmp	5f
3:	mov	byte ptr [rsp + LOKAL_ + 8], 1
	mov	[rbx + AKSI_S + sign_pos], r10
	mov	dword ptr [rbx + AKSI_S + sign_unknown], -1
	mov	ecx, 1
	call	teks_kosong
	lea	A1, [r13 + world_signs]
	mov	A3d, J_PAPAN
	jmp	5f
4:	mov	byte ptr [rsp + LOKAL_ + 8], 1
	or	byte ptr [r14 + tile_state + 2], S_UMUM
	jmp	.Lisi
.Ltanam:
	PANGGIL	ticks
	mov	[rbx + AKSI_S + tree_tick], eax
	ACAK	1, 3
	mov	[rbx + AKSI_S + tree_fruit], al
	mov	rax, [rbx + move_packet_punch]
	mov	[rbx + AKSI_S + tree_pos], rax
	mov	byte ptr [r14 + tile_state + 2], 0x11
	mov	byte ptr [rsp + LOKAL_ + 8], 1
	lea	A1, [r13 + world_trees]
	mov	A3d, J_POHON
5:	lea	A2, [rbx + AKSI_S]
	call	b_taruh
.Lisi:
	call	hadap
	or	[r14 + tile_state + 2], al
	mov	rcx, [rbx + AKSI_LAPIS]
	mov	ax, [r15 + item_id]
	mov	[r14 + rcx * 2], ax
	mov	byte ptr [r14 + rcx + tile_hits], 0
	call	tandai
	mov	byte ptr [r13 + world_dirty], 1
	mov	eax, [rsp + LOKAL_ + 8]
	call	umumkan
	jmp	.Lselesai
.Lpakai:
	mov	A1, rbp
	movzx	A2d, word ptr [r15 + item_id]
	PANGGIL	player_have_slot
	test	ax, ax
	jz	.Lselesai
	movzx	eax, word ptr [r15 + item_id]
	mov	[rbx + AKSI_T], rax
	mov	[rbx + AKSI_T + 8], r15
	KATA_B	" Blast"
	call	ada
	lea	A2, [rip + dialog_blast]
	je	.Ldialog
	lea	A2, [rip + dialog_megaphone]
	cmp	word ptr [r15 + item_id], 2480
	jne	1f
.Ldialog:
	call	dialog
	jmp	.Lselesai
1:	cmp	dword ptr [rbp + TANGAN], 0x455a6000
	je	1f
	KATA_B	"Paint Bucket - "
	call	ada
	jne	1f
	KATA_B	"you need a Paintbrush to apply paint!"
	jmp	.Lucap
1:	KATA_B	"Hair Dye"
	call	ada
	jne	2f
	movq	xmm0, qword ptr [rbp + player_pos]
	call	di_sana
	je	1f
	KATA_B	"Don't spill your dye!"
	jmp	.Lucap
1:	cmp	word ptr [r14 + tile_fg], 230
	je	1f
	KATA_B	"You'll make a huge mess if you do that outside the Bathtub!"
	jmp	.Lucap
1:	KATA	"shower"
	mov	[rbx + AKSI_T + SV_panjang], A3
	mov	[rbx + AKSI_T + SV_teks], A2
	lea	A2, [rbx + AKSI_T]
	mov	A1, r12
	PANGGIL	send_action
	KATA_B	"You dyed your hair!"
	call	balon
2:	movzx	eax, word ptr [r15 + item_id]
	lea	r10, [rip + guna - 12]
1:	add	r10, 12
	mov	ecx, [r10]
	test	ecx, ecx
	jz	1f
	cmp	ecx, eax
	jne	1b
	jmp	2f
1:	sub	eax, 3478
	ror	eax, 1
	cmp	eax, 8
	jae	.Lselesai
2:	mov	[rsp + LOKAL_ + 8], r10
	movsxd	rax, dword ptr [r10 + 4]
.Lke_guna:
	lea	rcx, [rip + guna]
	add	rax, rcx
	jmp rax
.Lcek_pintu:
	movq	xmm0, qword ptr [rbx + move_packet_punch]
	addps	xmm0, [rip + satu_ke_bawah]
	movq	qword ptr [rbx + AKSI_LETAK], xmm0
	call	b_tile_of
	js	1f
	mov	ax, [r14 + tile_fg]
	or	ax, [r14 + 100 * tile_UKURAN + tile_fg]
	jz	2f
1:	KATA_B	"There's no room to put the door there! You need 2 empty spaces vertically."
	jmp	.Lucap
2:	call	dipercaya
	jne	1f
	lea	A3, [rbx + AKSI_LETAK]
	call	.Lbisa_pasang_di
	test	al, al
	jnz	.Lambil
1:	lea	A2, [rbx + AKSI_LETAK]
	call	.Lmilik_orang_di
	jmp	.Ltolak
.Lcek_pemantik:
	cmp	dword ptr [r14], 0
	jne	1f
	KATA_B	"There's nothing to burn!"
	jmp	.Lucap
1:	test	byte ptr [r14 + tile_state + 3], S_API | S_AIR
	jz	.Lambil
	jmp	.Lselesai
.Lcek_batu:
	cmp	word ptr [r14 + tile_fg], 10
	je	.Lambil
	jmp	.Lselesai
.Lcek_lakban:
	call	dipercaya
	je	1f
	call	milik_orang
	jmp	.Lselesai
1:	xor	eax, eax
	mov	[rbx + AKSI_T], eax
	call	ke_peserta
	cmp	dword ptr [rbx + AKSI_T], 0
	jne	.Lambil
	KATA_B	"There's nobody there to tape up!"
	jmp	.Lucap
.Lambil:
	call	ambil_satu
	test	al, al
	jz	.Lselesai
	mov	qword ptr [rsp + LOKAL_], 0
	mov	r10, [rsp + LOKAL_ + 8]
	movsxd	rax, dword ptr [r10 + 8]
	jmp	.Lke_guna
.Lpindah_pintu:
	mov	A1, r13
	lea	A2, [rbx + move_packet_punch]
	PANGGIL	door_mover
	test	al, al
	jz	.Lselesai
	mov	byte ptr [r13 + world_dirty], 1
	call	kurangi_satu
	lea	A1, [rbx + AKSI_S]
	mov	A2, [r13 + world_name]
	mov	A3, [r13 + world_name + STR_panjang]
	call	t_buat
	lea	A1, [rbx + AKSI_S]
	lea	A2, [rip + masuk_lagi]
	mov	A3, A1
	call	b_peserta
	call	lepas_s
	jmp	.Lselesai
.Lember:
	test	byte ptr [r14 + tile_state + 3], S_API
	jz	1f
	call	padamkan
	jmp	.Lterpakai
1:	xor	byte ptr [r14 + tile_state + 3], S_AIR
	jmp	.Lterpakai
.Llem:
	xor	byte ptr [r14 + tile_state + 3], S_LEM
	jmp	.Lterpakai
.Lpemantik:
	or	byte ptr [r14 + tile_state + 3], S_API
	KATA	"`7[```4MWAHAHAHA!! FIRE FIRE FIRE```7]``"
	lea	A1, [rbx + AKSI_S]
	call	t_buat
	lea	A2, [rip + var_api]
	xor	A3d, A3d
	call	siarkan
	mov	dword ptr [rsp + LOKAL_ + 4], 0x43160000
	cmp	word ptr [r14 + tile_fg], 3090
	jne	.Lterpakai
	call	lupakan
	mov	word ptr [r14 + tile_fg], 3128
	mov	byte ptr [r14 + tile_hits], 0
	jmp	.Lterpakai
.Lpermen:
	lea	A2, [rip + var_yum]
	call	ucapkan
	jmp	.Lterpakai
.Lramuan:
	mov	word ptr [r14 + tile_fg], 392
	mov	byte ptr [r14 + tile_hits], 0
	mov	dword ptr [rsp + LOKAL_ + 4], 0x42300000
	jmp	.Lterpakai
.Lpintar:
	lea	A2, [rip + var_pintar]
	call	ucapkan
	mov	A3d, 10000
	call	pengalaman
	jmp	.Lterpakai
.Lkembang_api:
	call	tengah
	movq	qword ptr [rbx + AKSI_LETAK], xmm0
	mov	A1, r12
	lea	A2, [rbx + AKSI_LETAK]
	PANGGIL	fireworks
	jmp	.Lterpakai
.Llakban:
	mov	al, 1
	call	ke_peserta
	jmp	.Lterpakai
.Lcat:
	movzx	eax, word ptr [r15 + item_id]
	lea	rcx, [rip + warna_cat - 3478 * 2]
	mov	ecx, [rcx + rax * 2]
	mov	[rsp + LOKAL_], ecx
	lea	rcx, [rip + sifat_cat - 3478 / 2]
	shr	eax, 1
	mov	al, [rcx + rax]
	or	[r14 + tile_state + 3], al
	mov	dword ptr [rsp + LOKAL_ + 4], 0x43280000
	test	al, al
	jnz	.Lterpakai
	and	byte ptr [r14 + tile_state + 3], 0xff ^ S_CAT
.Lterpakai:
	mov	rax, [rsp + LOKAL_]
	cmp	dword ptr [rsp + LOKAL_ + 4], 0
	je	1f
	call	percik
1:	call	perbarui
	call	kurangi_satu
	mov	A3d, 1
	call	pengalaman
	jmp	.Lselesai
.Lbaju:
	movq	xmm0, qword ptr [rbp + player_pos]
	call	di_sana
	jne	1f
	mov	A1, r12
	mov	A2, rbx
	PANGGIL	b_item_activate
	jmp	.Lselesai
1:	KATA_B	"To wear clothing, use on yourself"
	jmp	.Lucap
.Lwrench:
	mov	[rbx + AKSI_T], r15
	movzx	eax, word ptr [r15 + item_id]
	mov	[rbx + AKSI_T + 8], rax
	mov	eax, [rbx + AKSI_tile]
	BAGI100	ecx
	mov	[rbx + AKSI_T + 24], rcx
	imul	ecx, ecx, 100
	sub	eax, ecx
	mov	[rbx + AKSI_T + 16], rax
	LETAK	r10, b_kosong
	movzx	eax, byte ptr [r15 + item_type]
	cmp	eax, GEMBOK
	je	.Lgembok
	cmp	eax, 2
	je	.Lpintu
	cmp	eax, 0x1a
	je	.Lpintu
	cmp	eax, 0x0a
	je	.Lpapan
	lea	A2, [rip + dialog_gerbang]
	cmp	eax, 0x09
	je	1f
	lea	A2, [rip + dialog_vending]
	cmp	eax, 0x3e
	jne	.Lselesai
1:	TANDA	4, r14+tile_state+2, S_UMUM
	jmp	.Ldialog
.Lpintu:
	lea	A1, [r13 + world_doors]
	mov	A3d, J_PINTU
	call	data_di_sini
	LETAK	rcx, b_kosong
	mov	r10, rcx
	mov	r11, rcx
	test	rax, rax
	jz	1f
	mov	r10, rax
	lea	r11, [rax + door_dest]
	lea	rcx, [rax + door_id]
1:	mov	[rbx + AKSI_T + 32], r10
	mov	[rbx + AKSI_T + 40], r11
	mov	[rbx + AKSI_T + 48], rcx
	lea	A2, [rip + dialog_pintu]
	jmp	.Ldialog
.Lpapan:
	lea	A1, [r13 + world_signs]
	mov	A3d, J_PAPAN
	call	data_di_sini
	test	rax, rax
	jnz	1f
	LETAK	rax, b_kosong
1:	mov	[rbx + AKSI_T + 32], rax
	lea	A2, [rip + dialog_papan]
	jmp	.Ldialog
.Lgembok:
	call	pemilik
	cmp	eax, [rbp + player_user_id]
	je	1f
	cmp	byte ptr [rbp + player_role], 0
	jne	1f
	mov	[rsp + LOKAL_], eax
	call	punya_akses
	test	al, al
	jz	.Ltanpa_akses
	lea	A1, [rbx + AKSI_S2]
	mov	A2d, [rsp + LOKAL_]
	PANGGIL	username_of
	movsx	rax, word ptr [r14 + tile_fg]
	mov	[rbx + AKSI_T + 8], rax
	call	b_item
	mov	[rbx + AKSI_T], rax
	lea	rax, [rbx + AKSI_S2]
	mov	[rbx + AKSI_T + 32], rax
	lea	A2, [rip + dialog_lepas_akses]
	call	dialog
	lea	A1, [rbx + AKSI_S2]
	call	t_hapus
	jmp	.Lselesai
1:	lea	A2, [rip + gembok_kepala]
	call	susun
	xor	eax, eax
	mov	[rsp + LOKAL_], rax
	movsx	eax, word ptr [r14 + tile_fg]
	call	b_petak
	lea	rcx, [r13 + world_access]
	ja	1f
	mov	A1, r13
	lea	A2, [rbx + move_packet_punch]
	PANGGIL	world_lock_area_at_2
	mov	[rsp + LOKAL_], rax
	test	rax, rax
	jz	2f
	lea	rcx, [rax + lock_area_access]
1:	mov	rax, [rcx + VEC_akhir]
	mov	rcx, [rcx]
	mov	[rsp + LOKAL_ + 16], rax
	cmp	rcx, rax
	je	2f
1:	mov	[rsp + LOKAL_ + 8], rcx
	mov	A2d, [rcx]
	mov	[rbx + AKSI_T], A2
	lea	A1, [rbx + AKSI_S2]
	mov	[rbx + AKSI_T + 8], A1
	PANGGIL	username_of
	lea	A2, [rip + gembok_orang]
	call	tambah
	lea	A1, [rbx + AKSI_S2]
	call	t_hapus
	mov	rcx, [rsp + LOKAL_ + 8]
	add	rcx, 4
	cmp	rcx, [rsp + LOKAL_ + 16]
	jne	1b
	jmp	1f
2:	lea	A2, [rip + gembok_sendiri]
	call	tambah
1:	lea	A2, [rip + gembok_undang]
	call	tambah
	TANDA	0, r14+tile_state+2, S_UMUM
	movsx	eax, word ptr [r14 + tile_fg]
	call	b_petak
	jbe	1f
	TANDA	1, r13+world_lock_state, 0x10
	TANDA	3, r13+world_lock_state, 0x20
	mov	eax, [r13 + world_tempo]
	mov	[rbx + AKSI_T + 16], rax
	mov	eax, [r13 + world_minimum_entry_level]
	mov	[rbx + AKSI_T + 32], rax
	mov	eax, [r13 + world_world_timer]
	mov	[rbx + AKSI_T + 40], rax
	lea	A2, [rip + gembok_dunia]
	jmp	2f
1:	mov	r10, [rsp + LOKAL_]
	test	r10, r10
	jnz	1f
	lea	r10, [rip + gembok_mati]
1:	mov	ecx, 4
1:	mov	al, [r10 + lock_area_ignore_empty_air - 1 + rcx]
	add	al, '0'
	mov	[rbx + AKSI_T + rcx * 8], al
	dec	ecx
	jnz	1b
	lea	A2, [rip + gembok_builder]
	cmp	word ptr [r15 + item_id], 4994
	je	1f
	lea	A2, [rip + gembok_biasa]
1:	call	tambah
	lea	A2, [rip + gembok_area]
2:	call	tambah
	lea	A2, [rip + gembok_tutup]
	call	tambah
	call	kirim_dialog
	jmp	.Lselesai
.Ltanpa_akses:
	mov	A1, [r12 + ENetEvent_peer]
	lea	A2, [rip + bunyi_gagal]
	PANGGIL	send_text_packet
	KATA	"`wI'm `4unable`w to pick the lock!"
	xor	A4d, A4d
	call	.Lbalon_ulang
.Lselesai:
	PULANG	LOKAL_ + 32, 6
AKHIR change_tile

FUNGSI in_tile_reach
	PROLOG_SELESAI
	cmp	byte ptr [A1 + player_role], 1
	jae	1f
	movq	xmm4, qword ptr [A2]
	movq	xmm0, qword ptr [A1 + player_pos]
	call	b_per32
	subps	xmm4, xmm0
	andps	xmm4, [rip + tanpa_tanda]
	cmpleps	xmm4, [rip + enam]
	movmskps eax, xmm4
	cmp	eax, 15
1:	setae	al
	ret
AKHIR in_tile_reach

LOKAL salin_paket
	PROLOG_SELESAI
	movups	xmm0, [r11]
	movups	xmm1, [r11 + 16]
	movups	xmm2, [r11 + 32]
	movups	xmm3, [r11 + move_packet_UKURAN - 16]
	movups	[r10], xmm0
	movups	[r10 + 16], xmm1
	movups	[r10 + 32], xmm2
	movups	[r10 + move_packet_UKURAN - 16], xmm3
	ret
AKHIR salin_paket

LOKAL bidik
	RUANG	40
	PROLOG_SELESAI
	movq	xmm0, qword ptr [rbx + move_packet_punch]
	call	b_tile_of
	js	8f
	mov	[rbx + AKSI_tile], eax
	lea	r14, [rax + rax * 4]
	add	r14, r14
	add	r14, [r13 + world_blocks]
	cmp	r14, [r13 + world_blocks + VEC_akhir]
	jae	8f
	mov	A1, rbp
	lea	A2, [rbx + move_packet_punch]
	call	in_tile_reach
	test	al, al
	jz	8f
	movsxd	rax, dword ptr [rbx + move_packet_id]
	cmp	eax, WRENCH
	je	1f
	cmp	eax, TINJU
	jne	2f
1:	movsx	rax, word ptr [r14 + tile_fg]
	test	eax, eax
	jnz	2f
	movsx	rax, word ptr [r14 + tile_bg]
2:	call	b_item
	mov	r15, rax
	movzx	eax, word ptr [rax + item_id]
	jmp	9f
8:	xor	eax, eax
9:	LEPAS	40
	ret
AKHIR bidik

LOKAL di_sana
	PROLOG_SELESAI
	call	b_per32
	movq	xmm1, qword ptr [rbx + move_packet_punch]
	cmpneqps xmm1, xmm0
	movmskps eax, xmm1
	test	eax, eax
	ret
AKHIR di_sana

LOKAL balon
	PROLOG_SELESAI
	movzx	A3d, byte ptr [A2]
	inc	A2
.Lbalon_sv:
	mov	A4d, 1
.Lbalon_ulang:
	lea	rax, [rbx + AKSI_T + 24]
	mov	[rbx + AKSI_T + 8], rax
	mov	[rbx + AKSI_T + 16], A4
	mov	[rbx + AKSI_T + 24 + SV_panjang], A3
	mov	[rbx + AKSI_T + 24 + SV_teks], A2
	lea	A2, [rip + var_balon]
	jmp	ucapkan
AKHIR balon

LOKAL ucapkan
	PROLOG_SELESAI
	mov	eax, [rbp + player_netid]
	mov	[rbx + AKSI_T], rax
	mov	A1, [r12 + ENetEvent_peer]
	lea	A3, [rbx + AKSI_T]
	or	A4d, -1
	jmp	b_var
AKHIR ucapkan
VAR var_balon
	V_TEKS	"OnTalkBubble"
	V_DARI	VIEW_INT32, 0
	V_SV	1
	V_TETAP	VIEW_UINT32, 0
	V_DARI	VIEW_UINT32, 2
VAR_SELESAI

LOKAL balon_susun
	RUANG	40
	PROLOG_SELESAI
	call	susun
	mov	A2, [rbx + AKSI_S]
	mov	A3, [rbx + AKSI_S + STR_panjang]
	call	.Lbalon_sv
	LEPAS	40
	jmp	lepas_s
AKHIR balon_susun
LOKAL susun
	PROLOG_SELESAI
	lea	A1, [rbx + AKSI_S]
	lea	A3, [rbx + AKSI_T]
	jmp	t_susun_baru
AKHIR susun
LOKAL tambah
	PROLOG_SELESAI
	lea	A1, [rbx + AKSI_S]
	lea	A3, [rbx + AKSI_T]
	jmp	t_susun
AKHIR tambah
LOKAL lepas_s
	PROLOG_SELESAI
	lea	A1, [rbx + AKSI_S]
	jmp	t_hapus
AKHIR lepas_s

LOKAL dialog
	RUANG	40
	PROLOG_SELESAI
	call	susun
	LEPAS	40
	jmp	kirim_dialog
AKHIR dialog
LOKAL kirim_dialog
	RUANG	40
	PROLOG_SELESAI
	mov	A1, [r12 + ENetEvent_peer]
	lea	A2, [rip + var_dialog]
	lea	A3, [rbx + AKSI_T]
	lea	rax, [rbx + AKSI_S]
	mov	[A3], rax
	or	A4d, -1
	call	b_var
	LEPAS	40
	jmp	lepas_s
AKHIR kirim_dialog
VAR var_dialog
	V_TEKS	"OnDialogRequest"
	V_STR	0
VAR_SELESAI

LOKAL suara
	PROLOG_SELESAI
	lea	A1, [r13 + world_name]
	mov	A4d, [rbp + player_netid]
	jmp	b_var_siar
AKHIR suara
LOKAL suara_terkunci
	PROLOG_SELESAI
	lea	A2, [rip + var_terkunci]
	jmp	suara
AKHIR suara_terkunci
VAR var_terkunci
	V_TEKS	"OnPlayPositioned"
	V_TEKS	"audio/punch_locked.wav"
VAR_SELESAI
VAR var_tidak_bisa
	V_TEKS	"OnPlayPositioned"
	V_TEKS	"audio/cant_place_tile.wav"
VAR_SELESAI
VAR var_dikunci
	V_TEKS	"OnPlayPositioned"
	V_TEKS	"audio/use_lock.wav"
VAR_SELESAI

LOKAL siarkan
	RUANG	40
	PROLOG_SELESAI
	mov	eax, [rbp + player_netid]
	mov	[rbx + AKSI_T], rax
	lea	rax, [rbx + AKSI_S]
	mov	[rbx + AKSI_T + 8], rax
	mov	[rbx + AKSI_T + 16], A2
	mov	[rbx + AKSI_T + 24], A3
	lea	A1, [r13 + world_name]
	lea	A2, [rip + terima_kabar]
	lea	A3, [rbx + AKSI_T]
	call	b_peserta
	LEPAS	40
	jmp	lepas_s
AKHIR siarkan
LOKAL terima_kabar
	SIMPAN	rbx
	SIMPAN	rbp
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	rbp, A2
	mov	A3, A2
	mov	A2, [rbp + 16]
	or	A4d, -1
	call	b_var
	mov	A1, rbx
	mov	A2, [rbp + 8]
	mov	A3d, [rbp + 24]
	xor	A4d, A4d
	PANGGIL	send_console_message
	KELUAR	40, 2
AKHIR terima_kabar
VAR var_kabar
	V_TEKS	"OnTalkBubble"
	V_DARI	VIEW_INT32, 0
	V_STR	1
VAR_SELESAI

LOKAL paket_tile
	PROLOG_SELESAI
	lea	A2, [rbx + AKSI_SALIN]
	PAKET_BARU A2
	mov	[A2 + move_packet_punch], rax
	movsx	eax, word ptr [r11 + tile_fg]
	mov	[A2 + move_packet_id], eax
	mov	A3, r11
	ret
AKHIR paket_tile
LOKAL perbarui
	PROLOG_SELESAI
	mov	A1, r12
	mov	A2, rbx
	mov	A3, r14
	mov	A4, r13
	LOMPAT	b_send_tile_update
AKHIR perbarui

LOKAL umumkan
	RUANG	40
	PROLOG_SELESAI
	mov	[rsp + 32], eax
	mov	eax, [rbp + player_netid]
	mov	[rbx + move_packet_netid], eax
	mov	A1, [r12 + ENetEvent_peer]
	mov	A2, rbx
	PANGGIL	send_move_packet
	mov	eax, [rsp + 32]
	LEPAS	40
	test	byte ptr [r14 + tile_state + 2], AREA
	jnz	perbarui
	test	eax, eax
	jnz	perbarui
	ret
AKHIR umumkan
LOKAL padamkan
	RUANG	40
	PROLOG_SELESAI
	PAKET_SALINAN
	mov	A1, r12
	mov	A3, r14
	mov	A4, r13
	PANGGIL	b_remove_fire
	LEPAS	40
	ret
AKHIR padamkan

LOKAL pemilik
	PROLOG_SELESAI
	mov	A1, r13
	lea	A2, [rbx + move_packet_punch]
	LOMPAT	world_tile_owner_id
AKHIR pemilik
LOKAL bisa_pasang
	PROLOG_SELESAI
	lea	A3, [rbx + move_packet_punch]
.Lbisa_pasang_di:
	mov	A1, r13
	mov	A2d, [rbp + player_user_id]
	movzx	A4d, byte ptr [rbp + player_role]
	LOMPAT	world_can_place
AKHIR bisa_pasang
LOKAL punya_akses
	PROLOG_SELESAI
	mov	A1, r13
	mov	A2d, [rbp + player_user_id]
	lea	A3, [rbx + move_packet_punch]
	xor	A4d, A4d
	LOMPAT	world_has_access
AKHIR punya_akses
LOKAL lupakan
	PROLOG_SELESAI
	mov	A1, r13
	mov	A2d, [rbx + AKSI_tile]
	LOMPAT	world_forget_tile
AKHIR lupakan
LOKAL data_di_sini
	PROLOG_SELESAI
	mov	A2d, [rbx + AKSI_tile]
	jmp	b_data
AKHIR data_di_sini
LOKAL milik_orang
	PROLOG_SELESAI
	lea	A2, [rbx + move_packet_punch]
.Lmilik_orang_di:
	mov	A1, r12
	mov	A3, r13
	LOMPAT	world_owned_by
AKHIR milik_orang
LOKAL ambil_satu
	PROLOG_SELESAI
	mov	A1, rbp
	movzx	A2d, word ptr [r15 + item_id]
	or	A2d, 1 << 16
	LOMPAT	player_take
AKHIR ambil_satu
LOKAL kurangi_satu
	PROLOG_SELESAI
	mov	A1, r12
	movzx	A2d, word ptr [r15 + item_id]
	or	A2d, -1 << 16
	LOMPAT	send_item_change
AKHIR kurangi_satu
LOKAL pengalaman
	PROLOG_SELESAI
	mov	A1, rbp
	mov	A2, r12
	LOMPAT	player_add_xp
AKHIR pengalaman
LOKAL tandai
	PROLOG_SELESAI
	mov	A1, r13
	lea	A2, [rbx + move_packet_punch]
	mov	A3, r14
	LOMPAT	world_mark_tile_locked
AKHIR tandai
LOKAL tengah
	PROLOG_SELESAI
	movq	xmm0, qword ptr [rbx + move_packet_punch]
	mulps	xmm0, [rip + kali32]
	ret
AKHIR tengah
LOKAL jatuhkan
	PROLOG_SELESAI
	call	tengah
	movq	r8, xmm0
	mov	A1, r12
	mov	SESUDAH_POS, r13
	LOMPAT	add_drop
AKHIR jatuhkan

LOKAL permata
	RUANG	56
	PROLOG_SELESAI
	mov	[rsp + 40], eax
	mov	[rsp + 48], rcx
1:	mov	rcx, [rsp + 48]
	movzx	A2d, byte ptr [rcx]
	test	A2d, A2d
	jz	9f
	cmp	[rsp + 40], A2d
	jl	2f
	sub	[rsp + 40], A2d
	shl	A2d, 16
	or	A2d, PERMATA
	call	jatuhkan
	jmp	1b
2:	inc	qword ptr [rsp + 48]
	jmp	1b
9:	LEPAS	56
	ret
AKHIR permata

LOKAL undi
	RUANG	40
	PROLOG_SELESAI
1:	mov	[rsp + 32], rcx
	movzx	A2d, word ptr [rcx]
	test	A2d, A2d
	jz	2f
	xor	A1d, A1d
	PANGGIL	random_range
	mov	rcx, [rsp + 32]
	add	rcx, 4
	test	eax, eax
	jnz	1b
	sub	rcx, 4
2:	movzx	eax, word ptr [rcx + 2]
	LEPAS	40
	ret
AKHIR undi
LOKAL percik
	RUANG	56
	PROLOG_SELESAI
	call	tengah
	movq	qword ptr [rsp + 40], xmm0
	mov	A1, r12
	lea	A2, [rsp + 40]
	ARG3_POS rax
	xor	SESUDAH_POS, SESUDAH_POS
	mov	dword ptr [rsp + 32], 0
	PANGGIL	send_particle_effect
	LEPAS	56
	ret
AKHIR percik
LOKAL tanah_penuh
	PROLOG_SELESAI
	KATA_B	"There's too much stuff on the ground! Pick some up first."
	jmp	balon
AKHIR tanah_penuh

LOKAL muat
	RUANG	56
	PROLOG_SELESAI
	call	tengah
	movq	qword ptr [rsp + 40], xmm0
	mov	A1, r13
	lea	A3, [rsp + 40]
	PANGGIL	ground_has_room
	movzx	eax, al
	test	eax, eax
	jnz	1f
	call	tanah_penuh
	xor	eax, eax
1:	LEPAS	56
	ret
AKHIR muat
LOKAL nama_tampil
	RUANG	40
	PROLOG_SELESAI
	lea	rax, [A1 + player_account_name]
	mov	[rsp + 32], rax
	add	A1, player_display_account_name
	mov	qword ptr [A1 + STR_panjang], 0
	lea	A3, [rsp + 32]
	call	t_susun
	LEPAS	40
	ret
AKHIR nama_tampil
RESEP nama_putih
	TEKS	"`w"
	TEKS_STR 0
	TEKS	"``"
RESEP_SELESAI
RESEP nama_hijau
	TEKS	"`2"
	TEKS_STR 0
	TEKS	"``"
RESEP_SELESAI

LOKAL cari_milik
	PROLOG_SELESAI
	mov	r11, [r10 + player_my_worlds]
	mov	r10, [r10 + player_my_worlds + VEC_akhir]
	mov	r9, [r13 + world_name]
	jmp	3f
1:	mov	rcx, [r13 + world_name + STR_panjang]
	cmp	rcx, [r11 + STR_panjang]
	jne	2f
	mov	r8, [r11]
4:	dec	rcx
	js	5f
	mov	al, [r8 + rcx]
	cmp	al, [r9 + rcx]
	je	4b
2:	add	r11, STR_UKURAN
3:	cmp	r11, r10
	jne	1b
	xor	r11d, r11d
5:	mov	rax, r11
	ret
AKHIR cari_milik

LOKAL boleh
	RUANG	56
	PROLOG_SELESAI
	cmp	dword ptr [rbx + move_packet_id], TINJU
	jne	.Lboleh_4
	cmp	byte ptr [r15 + item_type], GEMBOK
	je	1f
	mov	A1, r13
	mov	A2d, [rbp + player_user_id]
	lea	A3, [rbx + move_packet_punch]
	movzx	A4d, byte ptr [rbp + player_role]
	PANGGIL	world_can_break
	test	al, al
	jnz	.Lboleh_6
	jmp	2f
1:	call	pemilik
	cmp	eax, [rbp + player_user_id]
	je	.Lboleh_6
	cmp	byte ptr [rbp + player_role], 0
	jne	.Lboleh_6
	mov	[rsp + 32], eax
	call	punya_akses
	lea	rcx, [rip + akses_ada]
	test	al, al
	jnz	1f
	lea	rcx, [rip + akses_umum]
	test	byte ptr [r14 + tile_state + 2], S_UMUM
	jnz	1f
	lea	rcx, [rip + akses_tidak]
1:	mov	[rsp + 40], rcx
	lea	A1, [rbx + AKSI_S2]
	mov	A2d, [rsp + 32]
	PANGGIL	username_of
	lea	rax, [rbx + AKSI_S2]
	mov	[rbx + AKSI_T], rax
	mov	[rbx + AKSI_T + 8], r15
	mov	rcx, [rsp + 40]
	movzx	eax, byte ptr [rcx]
	inc	rcx
	mov	[rbx + AKSI_T + 16], rax
	mov	[rbx + AKSI_T + 24], rcx
	lea	A2, [rip + milik_siapa]
	call	balon_susun
	lea	A1, [rbx + AKSI_S2]
	call	t_hapus
2:	call	suara_terkunci
1:	xor	eax, eax
	jmp	1f
.Lboleh_4:
	cmp	byte ptr [r15 + item_type], GEMBOK
	je	.Lboleh_6
	call	bisa_pasang
	test	al, al
	jnz	.Lboleh_6
	cmp	dword ptr [rbx + move_packet_id], WRENCH
	je	2f
	call	milik_orang
	jmp	2b
2:	lea	A2, [rip + var_tidak_bisa]
	call	suara
	jmp	1b
.Lboleh_6:
	mov	eax, 1
1:	LEPAS	56
	ret
AKHIR boleh
RESEP milik_siapa
	TEKS_STR 0
	TEKS	"'s `o"
	TEKS_SV	1
	TEKS	"`w. ("
	TEKS_DARI 2
	TEKS	"`w)"
RESEP_SELESAI
	DATA_TETAP
akses_tidak: .byte 11
	.ascii	"`4No Access"
akses_ada: .byte 16
	.ascii	"`2Access Granted"
akses_umum: .byte 16
	.ascii	"`9Open To Public"
	.text

LOKAL rayman
	SIMPAN	rbx
	SIMPAN	r14
	SIMPAN	r15
	RUANG	AKSI_UKURAN + 32 + 40
	PROLOG_SELESAI
	movq	xmm0, qword ptr [rbx + move_packet_pos]
	call	b_per32
	movq	xmm1, qword ptr [rbx + move_packet_punch]
	movzx	ecx, byte ptr [rbp + player_facing_left]
	shl	ecx, 31
	or	ecx, 0x3f800000
	xor	edx, edx
	pshufd	xmm2, xmm0, 0x55
	pshufd	xmm3, xmm1, 0x55
	ucomiss	xmm2, xmm3
	jp	1f
	je	3f
1:	mov	eax, 0xbf800000
	mov	edx, 0x3f800000
	cmova	edx, eax
	ucomiss	xmm0, xmm1
	jp	3f
	jne	3f
	xor	ecx, ecx
3:	shl	rdx, 32
	or	rcx, rdx
	mov	[rsp + AKSI_UKURAN + 32], rcx
	movq	qword ptr [rsp + AKSI_UKURAN + 40], xmm1
	mov	[rsp + AKSI_UKURAN + 48], rbx
	mov	dword ptr [rsp + AKSI_UKURAN + 56], 2
	lea	rbx, [rsp + 32]
1:	mov	r11, [rsp + AKSI_UKURAN + 48]
	mov	r10, rbx
	call	salin_paket
	movq	xmm0, qword ptr [rsp + AKSI_UKURAN + 40]
	movq	xmm1, qword ptr [rsp + AKSI_UKURAN + 32]
	addps	xmm0, xmm1
	movq	qword ptr [rsp + AKSI_UKURAN + 40], xmm0
	movq	qword ptr [rbx + move_packet_punch], xmm0
	call	bidik
	test	eax, eax
	jz	2f
	call	boleh
	test	eax, eax
	jz	2f
	call	pukul
2:	dec	dword ptr [rsp + AKSI_UKURAN + 56]
	jnz	1b
	LEPAS	AKSI_UKURAN + 32 + 40
	PULIH	r15
	PULIH	r14
	PULIH	rbx
	ret
AKHIR rayman

#define LAMA_pemilik (AKSI_SALIN)
#define LAMA_akses (AKSI_SALIN + 8)
#define LAMA_pesan (AKSI_SALIN + 32)
LOKAL pukul
	RUANG	72
	PROLOG_SELESAI
	xor	eax, eax
	mov	[rsp + 40], eax
	cmp	word ptr [r14 + tile_fg], ax
	sete	al
	mov	[rbx + AKSI_LAPIS], rax
	movzx	ecx, word ptr [r15 + item_id]
	cmp	dword ptr [rbp + TANGAN], 0x45388000
	jne	2f
	cmp	ecx, 2
	je	1f
	cmp	ecx, 14
	jne	2f
1:	mov	byte ptr [r14 + rax + tile_hits], 3
	mov	A2d, ecx
	mov	A1d, ecx
	inc	A2d
	PANGGIL	random_range
	cvtsi2ss xmm0, eax
	movd	eax, xmm0
	mov	rcx, 0x42c2000000000000
	or	rax, rcx
	call	percik
2:	cmp	word ptr [r15 + item_id], 758
	jne	2f
	mov	A1, rbp
	mov	A2d, 4
	PANGGIL	rate_allows
	test	al, al
	jz	2f
	ACAK	0, 36
	movzx	eax, al
	mov	[rbx + AKSI_T + 16], rax
	mov	ecx, '2'
	test	eax, eax
	jz	1f
	ACAK	0, 3
	mov	ecx, 'b'
	cmp	eax, 2
	jl	1f
	mov	ecx, '4'
1:	mov	[rbx + AKSI_T + 8], rcx
	lea	rax, [rbp + player_display_account_name]
	mov	[rbx + AKSI_T], rax
	lea	A2, [rip + hasil_roulette]
	call	susun
	lea	A2, [rip + var_roulette]
	mov	A3d, 2000
	call	siarkan
2:	movzx	eax, byte ptr [r15 + item_type]
	cmp	eax, BENIH
	je	.Lpohon
	cmp	eax, 0x26
	je	.Lmesin
	cmp	eax, 0x24
	je	.Ldadu
	cmp	eax, 0x1f
	je	.Lsaklar
	cmp	eax, 0x20
	je	.Lsaklar
	cmp	eax, 0x0c
	je	.Lsaklar
	cmp	eax, 0x29
	je	.Lcuaca
	cmp	eax, 0x0f
	je	.Lkeras
	cmp	eax, 0x0d
	jne	.Lrusak
	KATA_B	"(stand over and punch to use)"
	jmp	.Lbilang
.Lkeras:
	KATA_B	"It's too strong to break."
.Lbilang:
	call	balon
	jmp	.Lpukul_13
.Lmesin:
	movzx	eax, word ptr [r15 + item_id]
	lea	r10, [rip + mesin - 6]
1:	add	r10, 6
	movzx	ecx, word ptr [r10]
	test	ecx, ecx
	jz	.Lrusak
	cmp	ecx, eax
	jne	1b
	mov	[rsp + 56], r10
	PANGGIL	ticks
	mov	[rbx + AKSI_S + provider_tick], eax
	lea	A1, [r13 + world_providers]
	mov	A3d, J_PENYEDIA
	call	data_di_sini
	test	rax, rax
	jz	1f
	mov	ecx, [rbx + AKSI_S + provider_tick]
	sub	ecx, [rax + provider_tick]
	mov	eax, ecx
	call	belum_waktunya
	jb	.Lrusak
1:	mov	r10, [rsp + 56]
	movzx	A2d, byte ptr [r10 + 5]
	shl	A2d, 16
	mov	A2w, [r10 + 2]
	call	muat
	test	eax, eax
	jz	.Lpukul_13
	mov	rax, [rbx + move_packet_punch]
	mov	[rbx + AKSI_S + provider_pos], rax
	lea	A1, [r13 + world_providers]
	lea	A2, [rbx + AKSI_S]
	mov	A3d, J_PENYEDIA
	call	b_taruh
	mov	r10, [rsp + 56]
	lea	rcx, [rip + kimia]
	cmp	word ptr [r10 + 2], 914
	je	1f
	movzx	A1d, byte ptr [r10 + 4]
	movzx	A2d, byte ptr [r10 + 5]
	PANGGIL	random_range
	mov	r10, [rsp + 56]
	lea	rcx, [rip + pecahan]
	cmp	word ptr [r10 + 2], PERMATA
	je	3f
	shl	eax, 16
	mov	ax, [r10 + 2]
	mov	A2d, eax
	jmp	2f
1:	call	undi
	lea	A2d, [rax + 0x10000]
2:	call	jatuhkan
	jmp	1f
3:	call	permata
1:	call	perbarui
	mov	A3d, 1
	call	pengalaman
	jmp	.Lpukul_13
.Lcuaca:
	movq	xmm0, qword ptr [r13 + world_weather]
	movq	xmm1, qword ptr [rbx + move_packet_punch]
	cmpneqps xmm1, xmm0
	movmskps eax, xmm1
	test	eax, eax
	jz	1f
	call	b_tile_of
	js	1f
	lea	r11, [rax + rax * 4]
	add	r11, r11
	add	r11, [r13 + world_blocks]
	test	byte ptr [r11 + tile_state + 2], S_NYALA
	jz	1f
	movsx	rax, word ptr [r11 + tile_fg]
	call	b_item
	cmp	byte ptr [rax + item_type], 0x29
	jne	1f
	and	byte ptr [r11 + tile_state + 2], ~S_NYALA
	mov	rax, [r13 + world_weather]
	call	paket_tile
	mov	A1, r12
	mov	A4, r13
	PANGGIL	b_send_tile_update
1:	mov	rax, [rbx + move_packet_punch]
	mov	[r13 + world_weather], rax
	xor	eax, eax
	xor	byte ptr [r14 + tile_state + 2], S_NYALA
	test	byte ptr [r14 + tile_state + 2], S_NYALA
	jz	1f
	movzx	A1d, word ptr [r15 + item_id]
	PANGGIL	get_weather_id
1:	mov	[r13 + world_weather_id], eax
	mov	byte ptr [r13 + world_dirty], 1
	mov	[rbx + AKSI_T], rax
	lea	A1, [r13 + world_name]
	lea	A2, [rip + var_cuaca]
	lea	A3, [rbx + AKSI_T]
	or	A4d, -1
	call	b_var_siar
	jmp	.Lrusak
.Lsaklar:
	xor	byte ptr [r14 + tile_state + 2], S_NYALA
	mov	byte ptr [r13 + world_dirty], 1
	jmp	.Lrusak
.Ldadu:
	movzx	r10d, word ptr [r15 + item_id]
	xor	eax, eax
	xor	A1d, A1d
	mov	A2d, 5
	cmp	r10d, 456
	je	1f
	inc	A1d
	mov	A2d, 3
	cmp	r10d, 1300
	jne	2f
1:	PANGGIL	random_range
2:	movzx	eax, al
	mov	[rsp + 40], eax
	mov	[rbx + AKSI_S + random_block_value], al
	mov	rax, [rbx + move_packet_punch]
	mov	[rbx + AKSI_S + random_block_pos], rax
	lea	A1, [r13 + world_random_blocks]
	lea	A2, [rbx + AKSI_S]
	mov	A3d, J_ACAK
	call	b_taruh
	jmp	.Lrusak
.Lpohon:
	lea	A1, [r13 + world_trees]
	mov	A3d, J_POHON
	call	data_di_sini
	test	rax, rax
	jz	.Lrusak
	mov	[rsp + 48], rax
	PANGGIL	ticks
	mov	rcx, [rsp + 48]
	sub	eax, [rcx + tree_tick]
	call	belum_waktunya
	jb	.Lrusak
	movzx	eax, byte ptr [rcx + tree_fruit]
	lea	eax, [rax + rax * 2]
	cmp	eax, 1
	adc	eax, 0
	mov	[rsp + 48], eax
	call	buah
	call	muat
	test	eax, eax
	jz	.Lpukul_13
	mov	rax, [rbx + AKSI_LAPIS]
	mov	byte ptr [r14 + rax + tile_hits], 99
	mov	A2d, [rsp + 48]
	mov	A1d, 1
	PANGGIL	random_range
	call	buah
	call	jatuhkan
.Lrusak:
	mov	rax, [rbx + AKSI_LAPIS]
	movzx	ecx, byte ptr [r14 + rax + tile_hits]
	movzx	edx, byte ptr [r15 + item_hits]
	inc	ecx
	cmp	ecx, edx
	jb	2f
	test	byte ptr [r15 + item_cat], 2
	jz	1f
	mov	A1, rbp
	movzx	A2d, word ptr [r15 + item_id]
	PANGGIL	player_room_for
	test	ax, ax
	jnz	1f
	call	lewat_tanah
	test	eax, eax
	jnz	1f
	KATA_B	"You don't have enough room in your backpack to take that!"
	jmp	.Lbilang
1:	call	harta_karun
	jne	2f
	mov	rax, [r13 + world_objects + VEC_akhir]
	sub	rax, [r13 + world_objects]
	cmp	rax, (400 - 2) * object_UKURAN
	jbe	2f
	call	tanah_penuh
	jmp	.Lpukul_13
2:	PAKET_SALINAN
	mov	A1, r12
	mov	A3, r14
	mov	A4d, [rsp + 40]
	PANGGIL	b_tile_apply_damage
	mov	rax, [rbx + AKSI_LAPIS]
	mov	cl, [r14 + rax + tile_hits]
	cmp	cl, [r15 + item_hits]
	jb	.Lpukul_13
	mov	byte ptr [r14 + rax + tile_hits], 0
	mov	word ptr [r14 + rax * 2], 0
	test	eax, eax
	jnz	1f
	call	lupakan
1:	mov	byte ptr [r13 + world_dirty], 1
	and	dword ptr [r14 + tile_state], (0xff ^ S_CAT) << 24
	cmp	byte ptr [r15 + item_type], GEMBOK
	jne	.Lpukul_10
	movzx	eax, word ptr [r15 + item_id]
	call	b_petak
	ja	.Lpukul_9
	mov	A1, r13
	lea	A2, [rbx + move_packet_punch]
	PANGGIL	world_lock_area_at_2
	test	rax, rax
	jz	.Lpukul_10
	pxor	xmm0, xmm0
	movups	[rsp + 32], xmm0
	movups	[rsp + 40], xmm0
	mov	rcx, [rax + lock_area_tiles]
	mov	[rsp + 56], rcx
	mov	A2, [rax + lock_area_tiles + VEC_akhir]
	sub	A2, [rsp + 56]
	mov	[rsp + 64], A2
	lea	A1, [rsp + 32]
	call	t_ruang
	mov	A1, rax
	mov	A2, [rsp + 56]
	mov	A3, [rsp + 64]
	PANGGIL	memcpy
	mov	A1, r13
	lea	A2, [rbx + move_packet_punch]
	PANGGIL	world_remove_lock_area
	mov	rcx, [rsp + 32]
1:	cmp	rcx, [rsp + 40]
	je	1f
	mov	eax, [rcx]
	add	rcx, 4
	mov	[rsp + 56], rcx
	lea	r11, [rax + rax * 4]
	add	r11, r11
	add	r11, [r13 + world_blocks]
	cmp	r11, [r13 + world_blocks + VEC_akhir]
	jae	2f
	BAGI100	ecx
	imul	edx, ecx, -100
	add	eax, edx
	shl	rcx, 32
	or	rax, rcx
	movq	xmm0, rax
	cvtdq2ps xmm0, xmm0
	movq	rax, xmm0
	call	siarkan_tile
2:	mov	rcx, [rsp + 56]
	jmp	1b
1:	mov	A1, [rsp + 32]
	jmp	.Lpukul_e1
.Lpukul_9:
	mov	eax, [r13 + world_owner]
	mov	[rbx + LAMA_pemilik], eax
	pxor	xmm1, xmm1
	movups	xmm0, [r13 + world_access]
	mov	rax, [r13 + world_access + VEC_ujung]
	movups	[rbx + LAMA_akses], xmm0
	mov	[rbx + LAMA_akses + VEC_ujung], rax
	movups	[r13 + world_access], xmm1
	movups	[r13 + world_access + 8], xmm1
	mov	A1, r13
	PANGGIL	world_clear_world_lock
	mov	eax, [rbx + LAMA_pemilik]
	cmp	eax, [rbp + player_user_id]
	jne	1f
	mov	A1, rbp
	lea	A2, [rip + nama_putih]
	call	nama_tampil
	mov	A1, r12
	PANGGIL	send_name_changed
1:	mov	A1d, [rbx + LAMA_pemilik]
	PANGGIL	online_find_uid
	test	rax, rax
	jz	1f
	mov	r10, [rax + ENetPeer_data]
	call	cari_milik
	test	rax, rax
	jz	1f
	mov	qword ptr [rax + STR_panjang], 0
	mov	rax, [rax]
	mov	byte ptr [rax], 0
1:	lea	rax, [r13 + world_name]
	mov	[rbx + AKSI_T], rax
	lea	A1, [rbx + LAMA_pesan]
	lea	A2, [rip + gembok_dibuka]
	lea	A3, [rbx + AKSI_T]
	call	t_susun_baru
	lea	A1, [r13 + world_name]
	lea	A2, [rip + kabar_dibuka]
	mov	A3, rbx
	call	b_peserta
	lea	A1, [rbx + LAMA_pesan]
	call	t_hapus
	mov	A1, [rbx + LAMA_akses]
.Lpukul_e1:
	PANGGIL	OPERATOR_DELETE
.Lpukul_10:
	call	tandai
	call	harta_karun
	jne	.Lpukul_11
	lea	rcx, [rip + harta]
	call	undi
	mov	[rsp + 32], eax
	mov	ecx, 10 << 16
	cmp	eax, 3408
	je	1f
	cmp	eax, 3404
	je	1f
	mov	ecx, 1 << 16
1:	lea	A2d, [rax + rcx]
	call	jatuhkan
	cmp	dword ptr [rsp + 32], 1458
	jne	1f
	lea	rax, [rbp + player_account_name]
	mov	[rbx + AKSI_T], rax
	mov	[rbx + AKSI_T + 8], r15
	lea	A1, [rbx + AKSI_SALIN + text_packet_message]
	lea	A2, [rip + menemukan_ghc]
	lea	A3, [rbx + AKSI_T]
	call	t_susun_baru
	mov	dword ptr [rbx + AKSI_SALIN + text_packet_packet_create], 3
	mov	byte ptr [rbx + AKSI_SALIN + text_packet_terminator], 0
	lea	A1, [rbx + AKSI_T]
	lea	A2, [rbx + AKSI_SALIN]
	PANGGIL	net_make_message
	lea	A1, [rbx + AKSI_T]
	xor	A2d, A2d
	PANGGIL	net_broadcast_all
	lea	A1, [rbx + AKSI_T]
	PANGGIL	net_packet_destroy
	lea	A1, [rbx + AKSI_SALIN + text_packet_message]
	call	t_hapus
1:	inc	word ptr [rbp + player_gbc_pity]
	movzx	eax, word ptr [rbp + player_gbc_pity]
	xor	edx, edx
	mov	ecx, 100
	div	ecx
	test	edx, edx
	jnz	.Lpukul_11
	mov	A1, rbp
	mov	A2, r12
	mov	A3d, 1 << 16 | 9350
	PANGGIL	player_give
.Lpukul_11:
	test	byte ptr [r15 + item_cat], 2
	jz	2f
	call	lewat_tanah
	mov	A1, r12
	movzx	A2d, word ptr [r15 + item_id]
	or	A2d, 1 << 16
	test	eax, eax
	jz	1f
	lea	A3, [rbx + AKSI_LETAK]
	mov	A4, r13
	PANGGIL	add_object
	mov	A1, r12
	mov	A2, r13
	mov	A3d, eax
	PANGGIL	collect_object
	jmp	.Lhadiah_9
1:	PANGGIL	change_backpack
	jmp	.Lhadiah_9
2:	test	byte ptr [r15 + item_property], 4
	jnz	.Lhadiah_9
	mov	A3d, 1
	movsx	eax, word ptr [r15 + item_rarity]
	cmp	eax, 999
	jge	3f
	cmp	byte ptr [r15 + item_type], BENIH
	je	2f
	lea	rcx, [rip + gem_rarity - 4]
1:	add	rcx, 4
	cmp	ax, [rcx]
	jl	1b
	movzx	eax, word ptr [rcx + 2]
	mov	[rsp + 40], eax
	lea	rcx, [rip + peluang]
	cmp	eax, 1
	jne	1f
	add	rcx, 3
1:	mov	[rsp + 48], rcx
	xor	ecx, ecx
	call	untung
	jnz	1f
	mov	A2d, [rsp + 40]
	mov	A1d, 1
	PANGGIL	random_range
	lea	rcx, [rip + pecahan + 2]
	call	permata
1:	mov	ecx, 1
	call	untung
	mov	A2w, [r15 + item_id]
	lea	A2d, [A2d + 1]
	jz	1f
	mov	ecx, 2
	call	untung
	jnz	2f
	mov	A2w, [r15 + item_id]
1:	movzx	A2d, A2w
	or	A2d, 1 << 16
	call	jatuhkan
2:	movsx	eax, word ptr [r15 + item_rarity]
	cvtsi2ss xmm0, eax
	divss	xmm0, dword ptr [rip + lima]
	addss	xmm0, dword ptr [rip + satu]
	cvttss2si A3d, xmm0
3:	call	pengalaman
.Lhadiah_9:
	xor	eax, eax
	cmp	byte ptr [r15 + item_type], GEMBOK
	jne	1f
	mov	A1, r13
	PANGGIL	world_save
	mov	eax, 1
1:	call	umumkan
.Lpukul_13:
	LEPAS	72
	ret
AKHIR pukul
LOKAL buah
	PROLOG_SELESAI
	shl	eax, 16
	mov	ax, [r15 + item_id]
	dec	ax
	mov	A2d, eax
	ret
AKHIR buah
LOKAL belum_waktunya
	PROLOG_SELESAI
	mov	edx, [r15 + item_tick]
	test	edx, edx
	jg	1f
	xor	edx, edx
1:	cmp	eax, edx
	ret
AKHIR belum_waktunya

RESEP hasil_roulette
	TEKS	"["
	TEKS_STR 0
	TEKS	" spun the wheel and got `"
	HURUF	1
	ANGKA_U8 2
	TEKS	"``!]"
RESEP_SELESAI
VAR var_roulette, 2000
	V_TEKS	"OnTalkBubble"
	V_DARI	VIEW_INT32, 0
	V_STR	1
VAR_SELESAI

	DATA_TETAP
	.p2align 1
mesin:
.macro MESIN id, isi, dari, sampai
	.word	\id, \isi
	.byte	\dari, \sampai
.endm
	MESIN	1008, PERMATA, 1, 100
	MESIN	872, 874, 1, 2
	MESIN	866, 868, 1, 2
	MESIN	1632, 1634, 1, 2
	MESIN	3888, 3890, 1, 2
	MESIN	5116, 5114, 1, 2
	MESIN	2798, 822, 1, 2
	MESIN	928, 914, 1, 2
	.word	0
kimia:	.word	16, 918, 8, 920, 6, 924, 4, 916, 0, 914
harta:	.word	99, 1458, 20, 362, 8, 366, 8, 1470, 20, 2384, 4, 2396, 10, 3388, 10, 2390, 10, 3396, 2, 3404, 4, 3406, 2, 3408, 0, 388
pecahan: .byte	100, 50, 10, 5, 1, 0
	.text

VAR var_cuaca
	V_TEKS	"OnSetCurrentWeather"
	V_DARI	VIEW_INT32, 0
VAR_SELESAI

LOKAL siarkan_tile
	PROLOG_SELESAI
	call	paket_tile
	mov	A1, r13
	LOMPAT	b_broadcast_tile_update
AKHIR siarkan_tile

LOKAL kabar_dibuka
	SIMPAN	rbx
	SIMPAN	rbp
	RUANG	40
	PROLOG_SELESAI
	mov	rbp, A1
	mov	rbx, A2
	add	A2, LAMA_pesan
	xor	A3d, A3d
	xor	A4d, A4d
	PANGGIL	send_console_message
	mov	r10, [rbp + ENetPeer_data]
	mov	eax, [r10 + player_user_id]
	cmp	eax, [rbx + LAMA_pemilik]
	je	2f
	mov	rcx, [rbx + LAMA_akses]
1:	cmp	rcx, [rbx + LAMA_akses + VEC_akhir]
	je	9f
	cmp	eax, [rcx]
	lea	rcx, [rcx + 4]
	jne	1b
2:	lea	rax, [r10 + player_display_account_name]
	mov	[rsp + 32], rax
	mov	A1, r10
	mov	rbx, r10
	lea	A2, [rip + nama_putih]
	call	nama_tampil
	mov	A1, rbp
	lea	A2, [rip + var_nama]
	lea	A3, [rsp + 32]
	mov	A4d, [rbx + player_netid]
	call	b_var
9:	KELUAR	40, 2
AKHIR kabar_dibuka
RESEP gembok_dibuka
	TEKS	"`5[```w"
	TEKS_STR 0
	TEKS	"`` has had its `$World Lock`` removed!`5]``"
RESEP_SELESAI
VAR var_nama
	V_TEKS	"OnNameChanged"
	V_STR	0
VAR_SELESAI

LOKAL harta_karun
	PROLOG_SELESAI
	movzx	eax, word ptr [r15 + item_id]
	cmp	eax, 392
	je	1f
	cmp	eax, 3402
	je	1f
	cmp	eax, 9350
1:	ret
AKHIR harta_karun
RESEP menemukan_ghc
	TEKS	"action|log\nmsg|`4The Power of Love! `2"
	TEKS_STR 0
	TEKS	" found a `#Golden Heart Crystal`2 in a `#"
	TEKS_SV	1
	TEKS	"`2!"
RESEP_SELESAI

LOKAL lewat_tanah
	RUANG	40
	PROLOG_SELESAI
	xor	eax, eax
	cmp	byte ptr [r15 + item_cat], al
	js	9f
	movq	xmm0, qword ptr [rbx + move_packet_pos]
	movaps	xmm1, xmm0
	subps	xmm1, xmm1
	cmpunordps xmm1, xmm1
	movmskps eax, xmm1
	test	eax, eax
	jnz	1f
	call	b_per32
	movq	qword ptr [rsp + 32], xmm0
	mov	A1, rbp
	lea	A2, [rsp + 32]
	call	in_tile_reach
	test	al, al
	mov	rax, [rbx + move_packet_pos]
	jnz	2f
1:	mov	rax, [rbp + player_pos]
2:	mov	[rbx + AKSI_LETAK], rax
	mov	A1, r13
	movzx	A2d, word ptr [r15 + item_id]
	or	A2d, 1 << 16
	lea	A3, [rbx + AKSI_LETAK]
	PANGGIL	ground_has_room
	movzx	eax, al
9:	LEPAS	40
	ret
AKHIR lewat_tanah

LOKAL untung
	RUANG	40
	PROLOG_SELESAI
	add	rcx, [rsp + 48 + 48]
	movzx	A2d, byte ptr [rcx]
	xor	A1d, A1d
	PANGGIL	random_range
	LEPAS	40
	test	eax, eax
	ret
AKHIR untung
	DATA_TETAP
	.p2align 1
gem_rarity: .word 87, 22, 68, 18, 53, 14, 41, 11, 36, 10, 32, 9, 24, 5, -32768, 1
peluang: .byte	1, 2, 4,  4, 4, 8
	.text

LOKAL dipercaya
	PROLOG_SELESAI
	cmp	byte ptr [rbp + player_role], 0
	jne	3f
	mov	ecx, [rbp + player_user_id]
	mov	eax, [r13 + world_owner]
	test	eax, eax
	jz	4f
	cmp	eax, ecx
	je	4f
	mov	rax, [r13 + world_access]
	jmp	2f
1:	cmp	ecx, [rax]
	je	4f
	add	rax, 4
2:	cmp	rax, [r13 + world_access + VEC_akhir]
	jne	1b
	inc	rax
	ret
3:	xor	eax, eax
4:	ret
AKHIR dipercaya
LOKAL ada
	PROLOG_SELESAI
	movzx	A3d, byte ptr [A2]
	inc	A2
	mov	r10, [r15 + SV_teks]
	mov	r11, [r15 + SV_panjang]
	sub	r11, A3
	jb	9f
1:	mov	rax, A3
2:	mov	cl, [A2 + rax - 1]
	cmp	cl, [r10 + rax - 1]
	jne	3f
	dec	rax
	jnz	2b
	ret
3:	inc	r10
	dec	r11
	jns	1b
9:	ret
AKHIR ada

	DATA_TETAP
	.p2align 2
.macro GUNA id, cek, kerja
	.long	\id, \cek - guna, \kerja - guna
.endm
guna:	GUNA	1404, .Lcek_pintu, .Lpindah_pintu
	GUNA	3062, .Lcek_pemantik, .Lpemantik
	GUNA	3400, .Lcek_batu, .Lramuan
	GUNA	408, .Lcek_lakban, .Llakban
	GUNA	822, .Lambil, .Lember
	GUNA	1866, .Lambil, .Llem
	GUNA	3404, .Lambil, .Lpermen
	GUNA	3406, .Lambil, .Lpermen
	GUNA	1488, .Lambil, .Lpintar
	GUNA	834, .Lambil, .Lkembang_api
	GUNA	3822, .Lambil, .Lterpakai
	GUNA	3824, .Lambil, .Lterpakai
	GUNA	3826, .Lambil, .Lterpakai
	GUNA	0, .Lambil, .Lcat

warna_cat: .long 0x477f0000, 0x4b7fff00, 0x4b7f0000, 0x4f7fff00, 0x4f7f0000, 0x4f7f00ff, 0x4f800000, 0x4f7fffff
sifat_cat: .byte 0x20, 0x60, 0x40, 0xc0, 0x80, 0xa0, 0xe0, 0
	.text
VAR var_api
	V_TEKS	"OnTalkBubble"
	V_DARI	VIEW_INT32, 0
	V_STR	1
	V_TETAP	VIEW_UINT32, 0
VAR_SELESAI
VAR var_yum
	V_TEKS	"OnTalkBubble"
	V_DARI	VIEW_INT32, 0
	V_TEKS	"`#YUM!:D"
	V_TETAP	VIEW_UINT32, 0
VAR_SELESAI
VAR var_pintar
	V_TEKS	"OnTalkBubble"
	V_DARI	VIEW_INT32, 0
	V_TEKS	"`#GULP! You got smarter!"
	V_TETAP	VIEW_UINT32, 0
VAR_SELESAI
RESEP dialog_blast
	TEKS	"set_default_color|`o\nembed_data|id|"
	ANGKA_U16 0
	TEKS	"\nadd_label_with_icon|big|`w"
	TEKS_SV	1
	TEKS	"``|left|"
	ANGKA_U16 0
	TEKS	"|\nadd_label|small|This item creates a new world! Enter a unique name for it.|left\nadd_text_input|name|New World Name||24|\nend_dialog|create_blast|Cancel|Create!|\n"
RESEP_SELESAI
RESEP dialog_megaphone
	TEKS	"set_default_color|`o\nadd_label_with_icon|big|`wMegaphone``|left|2480|\nadd_textbox|Enter a message you want to broadcast to every player in Growtopia! This will use up 1 Megaphone|left|\n"
	TEKS	"add_text_input|message|||128|\nend_dialog|megaphone|Nevermind|Broadcast|\n"
RESEP_SELESAI

LOKAL ke_peserta
	PROLOG_SELESAI
	mov	[rbx + AKSI_T + 16], al
	lea	A1, [r13 + world_name]
	lea	A2, [rip + lakban]
	mov	al, [rbp + player_role]
	mov	[rbx + AKSI_T + 8], al
	mov	A3, rbx
	jmp	b_peserta
AKHIR ke_peserta
LOKAL bisa_dilakban
	PROLOG_SELESAI
	mov	r10, [rbp + ENetPeer_data]
	movq	xmm0, qword ptr [r10 + player_pos]
	call	di_sana
	jne	1f
	mov	al, [r10 + player_role]
	cmp	al, [rbx + AKSI_T + 8]
	ja	1f
	test	dword ptr [r10 + player_state], 0x2000
1:	ret
AKHIR bisa_dilakban
LOKAL lakban
	SIMPAN	rbx
	SIMPAN	rbp
	RUANG	40
	PROLOG_SELESAI
	mov	rbp, A1
	mov	rbx, A2
	cmp	byte ptr [rbx + AKSI_T + 16], 0
	jne	1f
	PANGGIL	duct_tape_active
	call	bisa_dilakban
	sete	al
	or	[rbx + AKSI_T], al
	jmp	2f
1:	call	bisa_dilakban
	jne	2f
	mov	A1, rbp
	PANGGIL	duct_tape_put_on
2:	KELUAR	40, 2
AKHIR lakban
LOKAL masuk_lagi
	SIMPAN	rbx
	RUANG	64
	PROLOG_SELESAI
	mov	rbx, A2
	pxor	xmm0, xmm0
	movups	[rsp + 32], xmm0
	movups	[rsp + 48], xmm0
	mov	[rsp + 32 + ENetEvent_peer], A1
	lea	A1, [rsp + 32]
	LETAK	A2, b_kosong
	mov	A3d, 1
	PANGGIL	action_leave_world_to_menu
	lea	A1, [rsp + 32]
	LETAK	A2, b_kosong
	mov	A3, rbx
	PANGGIL	action_join_world
	KELUAR	64, 1
AKHIR masuk_lagi

	DATA_ALAMAT
bunyi_gagal: .quad 3, 1f, 2f - 1f, 0, 0, 0
	DATA_TETAP
1:	.ascii	"action|play_sfx\nfile|audio/cant_place_tile.wav\ndelayMS|0\n"
2:	.byte	0
	.text
RESEP dialog_pintu
	TEKS	"set_default_color|`o\nadd_label_with_icon|big|`wEdit "
	TEKS_SV	0
	TEKS	"``|left|"
	ANGKA_U16 1
	TEKS	"|\nadd_text_input|door_name|Label|"
	TEKS_STR 4
	TEKS	"|100|\nadd_popup_name|DoorEdit|\nadd_text_input|door_target|Destination|"
	TEKS_STR 5
	TEKS	"|24|\nadd_smalltext|Enter a Destination in this format: `2WORLDNAME:ID``|left|\n"
	TEKS	"add_smalltext|Leave `2WORLDNAME`` blank (:ID) to go to the door with `2ID`` in the `2Current World``.|left|\nadd_text_input|door_id|ID|"
	TEKS_STR 6
	TEKS	"|11|\nadd_smalltext|Set a unique `2ID`` to target this door as a Destination from another!|left|\nadd_checkbox|checkbox_locked|Is open to public|1\nembed_data|tilex|"
	ANGKA_I32 2
	TEKS	"\nembed_data|tiley|"
	ANGKA_I32 3
	TEKS	"\nend_dialog|door_edit|Cancel|OK|"
RESEP_SELESAI
RESEP dialog_papan
	TEKS	"set_default_color|`o\nadd_popup_name|SignEdit|\nadd_label_with_icon|big|`wEdit "
	TEKS_SV	0
	TEKS	"``|left|"
	ANGKA_U16 1
	TEKS	"|\nadd_textbox|What would you like to write on this sign?``|left|\nadd_text_input|sign_text||"
	TEKS_STR 4
	TEKS	"|128|\nembed_data|tilex|"
	ANGKA_I32 2
	TEKS	"\nembed_data|tiley|"
	ANGKA_I32 3
	TEKS	"\nend_dialog|sign_edit|Cancel|OK|"
RESEP_SELESAI
RESEP dialog_gerbang
	TEKS	"set_default_color|`o\nadd_label_with_icon|big|`wEdit "
	TEKS_SV	0
	TEKS	"``|left|"
	ANGKA_U16 1
	TEKS	"|\nadd_checkbox|checkbox_public|Is open to public|"
	HURUF	4
	TEKS	"\nembed_data|tilex|"
	ANGKA_I32 2
	TEKS	"\nembed_data|tiley|"
	ANGKA_I32 3
	TEKS	"\nend_dialog|gateway_edit|Cancel|OK|\n"
RESEP_SELESAI
RESEP dialog_vending
	TEKS	"set_default_color|`o\nadd_label_with_icon|big|`w"
	TEKS_BERSIH_SV 0
	TEKS	"``|left|"
	ANGKA_U16 1
	TEKS	"|\nadd_spacer|small|\nembed_data|tilex|"
	ANGKA_I32 2
	TEKS	"\nembed_data|tiley|"
	ANGKA_I32 3
	TEKS	"\nadd_textbox|This machine is empty.|left|\nadd_item_picker|stockitem|`wPut an item in``|Choose an item to put in the machine!|\n"
	TEKS	"add_smalltext|Upgrade to a DigiVend Machine for `44,000 Gems``.|left|\nadd_button|upgradedigital|Upgrade to DigiVend|noflags|0|0|\nadd_spacer|small|\nend_dialog|vending|Close||\n"
RESEP_SELESAI
RESEP dialog_lepas_akses
	TEKS	"set_default_color|`o\nadd_label_with_icon|big|`wEdit "
	TEKS_SV	0
	TEKS	"``|left|"
	ANGKA_I16 1
	TEKS	"|\nadd_label|small|This lock is owned by ``"
	TEKS_STR 4
	TEKS	"``, but I have access on it.|\nembed_data|tilex|"
	ANGKA_I32 2
	TEKS	"\nembed_data|tiley|"
	ANGKA_I32 3
	TEKS	"\nend_dialog|remove_self_access|Cancel|Remove My Access|\n"
RESEP_SELESAI

	DATA_TETAP
gembok_mati: .zero lock_area_UKURAN
	.text
RESEP gembok_kepala
	TEKS	"set_default_color|`o\nadd_label_with_icon|big|`wEdit "
	TEKS_SV	0
	TEKS	"``|left|"
	ANGKA_U16 1
	TEKS	"|\nadd_popup_name|LockEdit|\nadd_label|small|`wAccess list:``|left\nembed_data|tilex|"
	ANGKA_I32 2
	TEKS	"\nembed_data|tiley|"
	ANGKA_I32 3
	TEKS	"\nadd_spacer|small|\n"
RESEP_SELESAI
RESEP gembok_orang
	TEKS	"add_checkbox|LockAdmin#"
	ANGKA_I32 0
	TEKS	"|"
	TEKS_STR 1
	TEKS	"|1|\n"
RESEP_SELESAI
RESEP gembok_sendiri
	TEKS	"add_label|small|Currently, you're the only one with access.``|left\n"
RESEP_SELESAI
RESEP gembok_undang
	TEKS	"add_spacer|small|\nadd_player_picker|NewAdminNetID|`wAdd``|\n"
RESEP_SELESAI
RESEP gembok_dunia
	TEKS	"add_checkbox|WorldPublic|Allow anyone to build and break|"
	HURUF	0
	TEKS	"|\nadd_checkbox|NoMusic|Disable custom music blocks|"
	HURUF	1
	TEKS	"|\nadd_text_input|Tempo|Music Tempo|"
	ANGKA_I32 2
	TEKS	"|3|\nadd_checkbox|InvisibleMusic|Make custom music blocks invisible for other players|"
	HURUF	3
	TEKS	"|\nadd_checkbox|SetAsHome|Set as Home World|0|\nadd_text_input|EntryLevel|Minimum entry level|"
	ANGKA_U32 4
	TEKS	"|3|\nadd_smalltext|Set minimum world entry level.|\nadd_text_input|WorldTimer|World timer (minutes)|"
	ANGKA_U32 5
	TEKS	"|3|\n"
RESEP_SELESAI
RESEP gembok_builder
	TEKS	"add_checkbox|AreaPublic|Allow anyone to Build or Break|"
	HURUF	0
	TEKS	"|\nadd_smalltext|This lock allows Building or Breaking.|\nadd_smalltext|(ONLY if \"Allow anyone to Build or Break\" is checked above)|\nadd_spacer|small|\nadd_checkbox|BuildingOnly|Only Allow Building!|"
	HURUF	3
	TEKS	"|\nadd_smalltext|Leaving this box unchecked only allows Breaking.|\n"
	TEKS	"add_smalltext|People with lock access can both build and break unless you check the option below. The lock owner can always build and break.|\nadd_checkbox|RestrictAdmins|Admins Are Limited|"
	HURUF	4
	TEKS	"|\n"
RESEP_SELESAI
RESEP gembok_biasa
	TEKS	"add_checkbox|AreaPublic|Allow anyone to build and break|"
	HURUF	0
	TEKS	"|\n"
RESEP_SELESAI
RESEP gembok_area
	TEKS	"add_checkbox|IgnoreEmptyAir|Ignore empty air|"
	HURUF	1
	TEKS	"|\nadd_checkbox|AirOnly|Lock air only|"
	HURUF	2
	TEKS	"|\nadd_button|Reapply|Re-apply lock|noflags|0|0|\n"
RESEP_SELESAI
RESEP gembok_tutup
	TEKS	"end_dialog|lock_edit|Cancel|OK|\n"
RESEP_SELESAI

LOKAL hadap
	PROLOG_SELESAI
	movzx	eax, byte ptr [rbp + player_facing_left]
	shl	eax, 5
	ret
AKHIR hadap
LOKAL teks_kosong
	PROLOG_SELESAI
	lea	r10, [rbx + AKSI_S]
	jmp	b_teks_kosong
AKHIR teks_kosong

LOKAL cari_campuran
	PROLOG_SELESAI
	mov	r8d, eax
	shl	r8d, 16
	or	r8d, ecx
	mov	r9d, r8d
	ror	r9d, 16
	imul	eax, ecx
	imul	eax, eax, -1640531527
	shr	eax, 16
	LETAK	r11, item_table
	mov	r11, [r11]
	lea	rdx, [rip + campuran]
1:	lea	r10, [rdx + rax * 2]
	movzx	ecx, word ptr [r10]
	test	ecx, ecx
	jz	2f
	mov	r10d, ecx
	shl	r10, 6
	mov	r10d, [r11 + r10 + item_splice]
	cmp	r10d, r8d
	je	2f
	cmp	r10d, r9d
	je	2f
	inc	ax
	jmp	1b
2:	ret
AKHIR cari_campuran
LOKAL daftar_campuran
	SIMPAN	rbx
	SIMPAN	rbp
	RUANG	40
	PROLOG_SELESAI
	lea	A1, [rip + campuran]
	xor	A2d, A2d
	mov	A3d, 0x20000
	PANGGIL	memset
	LETAK	rax, item_table
	mov	rbx, [rax]
	mov	rbp, [rax + VEC_akhir]
	mov	[rip + campuran_dari], rbx
	jmp	3f
1:	movzx	eax, word ptr [rbx + item_splice]
	movzx	ecx, word ptr [rbx + item_splice + 2]
	test	eax, eax
	jz	2f
	test	ecx, ecx
	jz	2f
	call	cari_campuran
	test	ecx, ecx
	jnz	2f
	mov	ax, [rbx + item_id]
	mov	[r10], ax
2:	add	rbx, item_UKURAN
3:	cmp	rbx, rbp
	jne	1b
	KELUAR	40, 2
AKHIR daftar_campuran
	.bss
	.p2align 4
campuran: .zero	0x20000
campuran_dari: .zero 8
	.text
RESEP tidak_cocok
	TEKS	"Hmm, it looks like `w"
	TEKS_SV	0
	TEKS	"`` and `w"
	TEKS_SV	1
	TEKS	"`` can't be spliced."
RESEP_SELESAI
RESEP tercampur
	TEKS	"`w"
	TEKS_SV	0
	TEKS	"`` and `w"
	TEKS_SV	1
	TEKS	"`` have been spliced to make a `$"
	TEKS_DARI 2
	TEKS	" Tree``!"
RESEP_SELESAI

RESEP tanpa_gembok
	TEKS	"`w"
	TEKS_STR 0
	TEKS	"`w allows public building here but no locks!"
RESEP_SELESAI
RESEP ada_gembok_lain
	TEKS	"`wYour `$"
	TEKS_SV	0
	TEKS	"`` can't be placed in this world unless everyone else's locks are removed."
RESEP_SELESAI

RESEP gembok_dipasang
	TEKS	"`5[```w"
	TEKS_STR 0
	TEKS	"`` has been `$World Locked`` by "
	TEKS_STR 1
	TEKS	"`5]``"
RESEP_SELESAI

	DATA_TETAP
	.p2align 4
tanpa_tanda: .long 0x7fffffff, 0x7fffffff, 0x7fffffff, 0x7fffffff
enam:	.float	6, 6, 6, 6
kali32:	.float	32, 32, 0, 0
satu_ke_bawah: .float 0, 1, 0, 0
lima:	.float	5
satu:	.float	1
	.text
