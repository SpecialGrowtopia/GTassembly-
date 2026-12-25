#include "actions.inc"

#define BUILDER 4994
#define MAX_LOCK_ACCESS 200
#define S_PUBLIC 0x80
#define DISABLE_MUSIC 0x10
#define DISABLE_MUSIC_RENDER 0x20
#define OFFERS 24
#define PETAK 88
#define CLEARED 120
#define NAMA 120
#define UKURAN 168

.macro KUNCI_DIALOG
	PETAK_DIALOG PETAK
	call	kunci
	jz	9f
.endm
.macro ANGKA_KE tujuan, kunci, min, max
	ISIAN	r13, "\kunci"
	mov	r8d, \min
	mov	r9d, \max
	call	d_angka
	cmp	edx, 1
	adc	eax, 0
	mov	\tujuan, eax
.endm
.macro TANDA_KE tujuan, kunci
	TANDA	r13, "\kunci"
	mov	\tujuan, al
.endm
.macro SIARKAN skrip
	lea	A1, [rbp + player_dunia]
	lea	A2, [rip + \skrip]
	call	d_siar
.endm
MASUK lock_edit, UKURAN, r12, r13, r14, r15
	KUNCI_DIALOG
	mov	eax, [rbp + player_user_id]
	lea	rcx, [r12 + world_owner]
	lea	rdx, [r14 + lock_area_owner]
	test	r14, r14
	cmovnz	rcx, rdx
	cmp	eax, [rcx]
	je	1f
	cmp	byte ptr [rbp + player_role], 0
	je	9f
1:	test	r14, r14
	jnz	4f
	TANDA	r13, "WorldPublic"
	cmp	al, [r12 + world_is_public]
	mov	[r12 + world_is_public], al
	je	3f
	lea	A2, [rip + .Lpublik]
	test	al, al
	jnz	2f
	lea	A2, [rip + .Lprivat]
2:	lea	A1, [rbp + player_dunia]
	call	d_siar
3:	ANGKA_KE [r12 + world_minimum_entry_level], "EntryLevel", 1, 125
	ANGKA_KE [r12 + world_tempo], "Tempo", 1, 999
	ISIAN	r13, "WorldTimer"
	xor	r8d, r8d
	mov	r9d, 999
	call	d_angka
	mov	[r12 + world_world_timer], eax
	and	byte ptr [r12 + world_lock_state], ~(DISABLE_MUSIC | DISABLE_MUSIC_RENDER) & 0xff
	TANDA	r13, "NoMusic"
	shl	eax, 4
	or	[r12 + world_lock_state], al
	TANDA	r13, "InvisibleMusic"
	shl	eax, 5
	or	[r12 + world_lock_state], al
	mov	al, [r12 + world_is_public]
	call	publik
	jmp	8f

4:	cmp	dword ptr [T(3)], BUILDER
	jne	5f
	TANDA_KE [r14 + lock_area_builder_only], "BuildingOnly"
	TANDA_KE [r14 + lock_area_restrict_admins], "RestrictAdmins"
5:	TANDA	r13, "AreaPublic"
	call	publik
	TANDA_KE [r14 + lock_area_air_only], "AirOnly"
	TANDA	r13, "IgnoreEmptyAir"
	mov	[r14 + lock_area_ignore_empty_air], al
	xor	eax, 1
	and	[r14 + lock_area_air_only], al
	ISIAN	r13, "buttonClicked"
	KUNCI	r11, "Reapply"
	call	d_sama
	jne	8f
	xorps	xmm0, xmm0
	movups	[rsp + CLEARED], xmm0
	movups	[rsp + CLEARED + 8], xmm0
	mov	A1, r12
	mov	A2, r14
	mov	A3d, [T(3)]
	lea	A4, [rsp + CLEARED]
	PANGGIL	world_apply_lock_area
	mov	[T(5)], eax
	mov	r15, [rsp + CLEARED]
6:	cmp	r15, [rsp + CLEARED + VEC_akhir]
	je	7f
	mov	eax, [r15]
	add	r15, 4
	imul	rcx, rax, tile_UKURAN
	add	rcx, [r12 + world_blocks]
	cmp	rcx, [r12 + world_blocks + VEC_akhir]
	jae	6b
	mov	[T(4)], rcx
	call	d_pos
	mov	A4, rax
	mov	A3, r12
	mov	A2, [T(4)]
	call	d_ubin_siar
	jmp	6b
7:	lea	r15, [r14 + lock_area_access]
	cmp	byte ptr [T(5)], 0
	je	7f
	lea	rax, [r14 + lock_area_tiles]
	ARG5Q	rax
	mov	A1, r12
	mov	A2d, [r14 + lock_area_owner]
	mov	A3d, [T(3)]
	lea	A4, [rsp + PETAK]
	PANGGIL	broadcast_lock_packet
7:	mov	A1, [rsp + CLEARED]
	PANGGIL	OPERATOR_DELETE
	SIARKAN	.Lpasang

8:	mov	byte ptr [r12 + world_dirty], 1
	ISIAN	r13, "NewAdminNetID"
	test	rax, rax
	jz	.Lcabut
	call	d_int
	test	ecx, ecx
	jz	9f
	call	d_cari
	lea	A2, [rip + .Lpergi]
	jz	.Lbalon
	mov	r13, rax
	mov	rax, [r13 + ENetPeer_data]
	lea	rcx, [rax + player_display_account_name]
	mov	[T(4)], rcx
	mov	ecx, [rax + player_user_id]
	lea	A2, [rip + .Lsendiri]
	cmp	ecx, [rbp + player_user_id]
	je	.Lbalon
	mov	ecx, [rax + player_user_id]
	mov	r11, r15
	call	d_ada_int
	lea	A2, [rip + .Lsudah]
	je	.Lbalon
	lea	r11, [r15 + OFFERS]
	mov	rax, [T(4)]
	mov	ecx, [rax - player_display_account_name + player_user_id]
	call	d_ada_int
	je	1f
	mov	rax, [r15 + VEC_akhir]
	sub	rax, [r15]
	add	rax, [r15 + OFFERS + VEC_akhir]
	sub	rax, [r15 + OFFERS]
	lea	A2, [rip + .Lpenuh]
	cmp	rax, MAX_LOCK_ACCESS * 4
	jae	.Lbalon
	lea	A1, [r15 + OFFERS]
	mov	A2d, 4
	call	t_ruang
	mov	rcx, [T(4)]
	mov	ecx, [rcx - player_display_account_name + player_user_id]
	mov	[rax], ecx
1:	KIRIM	.Lditawari
	KIRIM_KE r13, .Lundangan
	KIRIM_KE r13, .Lrahasia
	jmp	.Lakhir
.Lbalon:
	call	d_kirim
	jmp	9f

.Lcabut:
	mov	r14, [r15]
1:	cmp	r14, [r15 + VEC_akhir]
	je	.Lakhir
	mov	eax, [r14]
	mov	[T(4)], eax
	lea	A1, [rsp + NAMA]
	lea	A2, [rip + .Lkunci_admin]
	lea	A3, [T(0)]
	call	t_susun_baru
	mov	rdx, [rax + STR_panjang]
	mov	rax, [rax]
	dec	edx
	mov	[rax], dl
	mov	A2, rax
	mov	A1, r13
	call	d_isian
	test	rax, rax
	setz	cl
	mov	[T(5)], cl
	call	d_tanda
	or	[T(5)], al
	HAPUS	NAMA
	add	r14, 4
	cmp	byte ptr [T(5)], 0
	jne	1b
	call	dicabut
	sub	r14, 4
	call	hapus
	jmp	1b
.Lakhir:
	mov	byte ptr [r12 + world_dirty], 1
	call	petak_baru
KELUAR lock_edit, UKURAN, r12, r13, r14, r15

MASUK remove_self_access, UKURAN, r12, r13, r14, r15
	KUNCI_DIALOG
	mov	ecx, [rbp + player_user_id]
	mov	r11, r15
	call	d_ada_int
	jne	9f
	lea	r14, [r11 - 4]
	SIARKAN	.Lmundur
	KIRIM	.Laku_mundur
	call	hapus
	mov	byte ptr [r12 + world_dirty], 1
	call	d_nama_baru
	call	petak_baru
KELUAR remove_self_access, UKURAN, r12, r13, r14, r15

#define T8(k) 8 + T(k)
LOKAL kunci
	RUANG	40
	PROLOG_SELESAI
	mov	eax, [rbp + player_netid]
	mov	[40 + T8(6)], rax
	lea	rax, [rbp + player_account_name]
	mov	[40 + T8(1)], rax
	mov	rax, [rsp + 48 + PETAK + check_dialog_tile_item]
	mov	[40 + T8(2)], rax
	movzx	ecx, word ptr [rax + item_id]
	mov	[40 + T8(3)], ecx
	cmp	byte ptr [rax + item_type], LOCK
	jne	2f
	xor	r14d, r14d
	lea	r15, [r12 + world_access]
	cmp	ecx, BUILDER
	je	1f
	sub	ecx, 202
	cmp	ecx, 4
	ja	3f
	test	cl, 1
	jnz	3f
1:	mov	A1, r12
	lea	A2, [rsp + 48 + PETAK]
	PANGGIL	world_lock_area_at
	mov	r14, rax
	lea	r15, [rax + lock_area_access]
	test	rax, rax
	jmp	3f
2:	xor	eax, eax
3:	LEPAS_ZF 40
	ret
AKHIR kunci
LOKAL publik
	PROLOG_SELESAI
	mov	rcx, [rsp + 8 + PETAK + check_dialog_tile_tile]
	and	byte ptr [rcx + tile_state + 2], ~S_PUBLIC & 0xff
	shl	eax, 7
	or	[rcx + tile_state + 2], al
	ret
AKHIR publik
LOKAL hapus
	PROLOG_SELESAI
	mov	rcx, [r15 + VEC_akhir]
	sub	rcx, 4
	mov	[r15 + VEC_akhir], rcx
	mov	rax, r14
1:	cmp	rax, rcx
	je	2f
	mov	edx, [rax + 4]
	mov	[rax], edx
	add	rax, 4
	jmp	1b
2:	ret
AKHIR hapus
LOKAL petak_baru
	RUANG	40
	PROLOG_SELESAI
	mov	A2, [rsp + 48 + PETAK + check_dialog_tile_tile]
	mov	A3, r12
	mov	A4, [rsp + 48 + PETAK]
	call	d_ubin
	mov	A1, r12
	PANGGIL	world_save
	LEPAS	40
	ret
AKHIR petak_baru
LOKAL dicabut
	SIMPAN	r13
	SIMPAN	r14
	RUANG	120
	PROLOG_SELESAI
	mov	rax, [144 + T(2)]
	mov	[T(2)], rax
	mov	eax, [144 + T(4)]
	mov	[T(4)], eax
	lea	rax, [rbp + player_display_account_name]
	mov	[T(1)], rax
	LETAK	rax, net_host
	mov	rax, [rax]
	mov	r13, [rax + ENetHost_peers]
	mov	r14, [rax + ENetHost_peerCount]
1:	dec	r14
	js	2f
	mov	r11, [r13 + ENetPeer_data]
	add	r13, ENetPeer_UKURAN
	cmp	dword ptr [r13 - ENetPeer_UKURAN + ENetPeer_state], CONNECTED
	jne	1b
	test	r11, r11
	jz	1b
	mov	eax, [T(4)]
	cmp	eax, [r11 + player_user_id]
	jne	1b
	mov	eax, [r11 + player_netid]
	mov	[T(6)], eax
	test	eax, eax
	jz	1b
	add	r11, player_dunia
	AMBIL_STR r12, world_name
	call	d_sama_teks
	jne	1b
	lea	rax, [r13 - ENetPeer_UKURAN]
	KIRIM_KE rax, .Lakses_dicabut
	lea	rax, [r13 - ENetPeer_UKURAN]
	KIRIM_KE rax, .Lbatal
	jmp	1b
2:	lea	A1, [T(7)]
	mov	[T(1)], A1
	mov	A2d, [T(4)]
	PANGGIL	username_of
	SIARKAN	.Ldikeluarkan
	mov	A1, [T(1)]
	call	t_hapus
	LEPAS	120
	PULIH	r14
	PULIH	r13
	ret
AKHIR dicabut

RESEP .Lkunci_admin
	TEKS "?LockAdmin#"
	ANGKA_I32 4
RESEP_SELESAI
.macro BALON nama
DAFTAR \nama
	ARG_TETAP "OnTalkBubble"
	ARG_I32 6
	ARG_SUSUN 97f
	ARG_TETAP_U32 0
	ARG_TETAP_U32 1
RESEP_SELESAI
RESEP 97
.endm
BALON .Lpergi
	TEKS "That player already left."
RESEP_SELESAI
BALON .Lsendiri
	TEKS "I already have access."
RESEP_SELESAI
BALON .Lsudah
	TEKS "That player already has access."
RESEP_SELESAI
BALON .Lpenuh
	TEKS "Too many people already have access to this lock."
RESEP_SELESAI
BALON .Laku_mundur
	TEKS "`wI've removed my access!"
RESEP_SELESAI
BALON .Lditawari
	TEKS "``Offered `w"
	TEKS_STR 4
	TEKS " ``access to lock."
RESEP_SELESAI
BALON .Lakses_dicabut
	TEKS "`w"
	TEKS_STR 1
	TEKS "`` has `4removed`w your access from a ``"
	TEKS_SV 2
	TEKS "`w."
RESEP_SELESAI
.macro KABAR nama, awal, tengah, akhir
KONSOL \nama
	TEKS "\awal"
	TEKS_STR 1
	TEKS "\tengah"
	TEKS_SV 2
	TEKS "\akhir"
RESEP_SELESAI
.endm
	KABAR	.Lpublik, "``", "`` has set the `$", "`` to `$PUBLIC"
	KABAR	.Lprivat, "``", "`` has set the `$", "`` to `4PRIVATE"
	KABAR	.Lundangan, "`2", "`` wants to add you to a ", ". Wrench yourself to accept."
	KABAR	.Ldikeluarkan, "``", " `owas removed from a `o", "`o."
	KABAR	.Lmundur, "``", " `oremoved their access from a `o", "`o."
.macro BUNYI nama, berkas
PESAN \nama
	TEKS "action|play_sfx\nfile|audio/\berkas\().wav\ndelayMS|0\n"
RESEP_SELESAI
.endm
	BUNYI	.Lrahasia, secret
	BUNYI	.Lbatal, dialog_cancel
DAFTAR .Lpasang
	ARG_TETAP "OnPlayPositioned"
	ARG_TETAP "audio/use_lock.wav"
	DARI_NETID 6
RESEP_SELESAI
