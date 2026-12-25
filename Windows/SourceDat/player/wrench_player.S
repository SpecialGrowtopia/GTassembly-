#include "actions.inc"

#define NAMA 120
#define ISI 152
MASUK action_wrench, 184, r12, r13
	mov	r13, A2
	JAGA_PEMAIN
	mov	r12, [rbp + player_current_world]
	test	r12, r12
	jz	9f
	ISIAN	r13, "netid"
	call	d_nomor
	jne	9f
	mov	[T(0)], rcx
	mov	qword ptr [T(1)], 0
	mov	A1, r12
	lea	A2, [rip + cari]
	lea	A3, [T(0)]
	call	d_tiap
	mov	r13, [T(1)]
	test	r13, r13
	jz	9f
	lea	rax, [r13 + player_display_account_name]
	AMBIL_STR rax
	lea	rcx, [rsp + NAMA]
	mov	[T(1)], rcx
	mov	r8d, 64
	call	d_bersih
	movzx	eax, word ptr [r13 + player_level]
	mov	[T(2)], eax
	mov	ecx, [r13 + player_user_id]
	cmp	ecx, [rbp + player_user_id]
	je	1f
	KIRIM	.Lorang_lain
	jmp	8f
1:	imul	eax, eax
	imul	eax, eax, 50
	add	eax, 100
	mov	[T(4)], eax
	mov	eax, [r13 + player_level + 4]
	mov	[T(3)], eax
	movzx	eax, word ptr [r13 + player_fires_removed]
	mov	[T(6)], eax
	mov	eax, [r13 + player_slot_size]
	mov	[T(7)], eax
	lea	rax, [r13 + player_dunia]
	mov	[T(8)], rax
	movss	xmm0, [r13 + player_pos]
	mulss	xmm0, [rip + .Lper_32]
	call	d_lantai
	mov	[T(9)], eax
	movss	xmm0, [r13 + player_pos + 4]
	mulss	xmm0, [rip + .Lper_32]
	call	d_lantai
	mov	[T(10)], eax
	lea	A1, [rsp + ISI]
	lea	A2, [rip + .Lawal]
	lea	A3, [T(0)]
	call	t_susun_baru
	call	tawaran
	test	rax, rax
	jz	2f
	mov	[T(5)], rax
	lea	A1, [rsp + ISI]
	lea	A2, [rip + .Ltawaran]
	lea	A3, [T(0)]
	call	t_susun
2:	lea	A1, [rsp + ISI]
	lea	A2, [rip + .Lsisa]
	lea	A3, [T(0)]
	call	t_susun
	lea	rax, [rsp + ISI]
	mov	[T(0)], rax
	KIRIM	.Lsendiri
	HAPUS	ISI
8:	HAPUS	NAMA
KELUAR action_wrench, 184, r12, r13
	.section TETAP
	.p2align 2
.Lper_32:
	.float	0.03125
	.text

LOKAL cari
	PROLOG_SELESAI
	mov	rax, [A1 + ENetPeer_data]
	mov	r10d, [rax + player_netid]
	cmp	r10d, [A2]
	jne	1f
	cmp	qword ptr [A2 + 8], 0
	jne	1f
	mov	[A2 + 8], rax
1:	ret
AKHIR cari

LOKAL tawaran
	SIMPAN	r13
	RUANG	32
	PROLOG_SELESAI
	mov	ecx, [rbp + player_user_id]
	lea	r11, [r12 + world_access_offers]
	call	d_ada_int
	jne	1f
	mov	A1, r12
	PANGGIL	world_world_lock_index
	call	balok
	test	rax, rax
	jz	1f
	cmp	qword ptr [rax + SV_panjang], 0
	jne	4f
1:	mov	r13, [r12 + world_lock_areas]
2:	xor	eax, eax
	cmp	r13, [r12 + world_lock_areas + VEC_akhir]
	je	4f
	mov	ecx, [rbp + player_user_id]
	lea	r11, [r13 + lock_area_offers]
	call	d_ada_int
	jne	3f
	lea	r11, [r13 + lock_area_pos]
	call	d_indeks
	call	balok
	test	rax, rax
	jnz	5f
3:	add	r13, lock_area_UKURAN
	jmp	2b
5:	xor	ecx, ecx
	cmp	[rax + SV_panjang], rcx
	cmove	rax, rcx
4:	LEPAS	32
	PULIH	r13
	ret
AKHIR tawaran
LOKAL balok
	PROLOG_SELESAI
	mov	ecx, eax
	xor	eax, eax
	imul	rcx, rcx, tile_UKURAN
	add	rcx, [r12 + world_blocks]
	cmp	rcx, [r12 + world_blocks + VEC_akhir]
	jae	1f
	movsx	rax, word ptr [rcx + tile_fg]
	jmp	a_item
1:	ret
AKHIR balok

#define NETID "embed_data|netID|"
.macro GAMBAR id, png
	TEKS	"add_custom_button|\id|image:interface/large/gui_wrench_\png", PNG
.endm
DAFTAR .Lsendiri
	ARG_TETAP "OnDialogRequest"
	ARG_STR 0
RESEP_SELESAI
RESEP .Lawal
	TEKS NETID
	ANGKA_I32 0
	TEKS "\nadd_popup_name|WrenchMenu|\n", D_WARNA, "add_player_info|"
	TEKS_BERSIH_STR 1
	TEKS "|"
	ANGKA_I32 2
	TEKS "|"
	ANGKA_I32 3
	TEKS "|"
	ANGKA_I32 4
	TEKS "|\n", D_SPASI, D_SPASI, "add_button|acceptlock|"
RESEP_SELESAI
RESEP .Ltawaran
	TEKS "`2Accept Access on "
	TEKS_BERSIH_SV 5
	TEKS "``"
RESEP_SELESAI
RESEP .Lsisa
	TEKS "|noflags|0|0|\n"
	TOMBOL "renew_pvp_license", "Get Card Battle License"
	TEKS D_SPASI, "set_custom_spacing|x:5;y:10|\n"
	GAMBAR "open_personlize_profile", "personalize_profile"
	GAMBAR "set_online_status", "online_status_1green"
	GAMBAR "billboard_edit", "edit_billboard"
	GAMBAR "wardrobe_customization", "wardrobe"
	GAMBAR "seed_diary_customization", "seed_diary"
	GAMBAR "notebook_edit", "notebook"
	GAMBAR "goals", "goals_quests"
	GAMBAR "bonus", "daily_bonus_active"
	GAMBAR "my_worlds", "my_worlds"
	GAMBAR "alist", "achievements"
	TEKS "add_custom_label|(0/173)|target:alist;top:0.72;left:0.5;size:small|\n"
	GAMBAR "emojis", "growmojis"
	GAMBAR "marvelous_missions", "marvelous_missions"
	GAMBAR "title_edit", "title"
	GAMBAR "trade_scan", "trades"
	TEKS NETID
	ANGKA_I32 0
	TEKS "\n"
	GAMBAR "pets", "battle_pets"
	GAMBAR "wrench_customization", "customization"
	GAMBAR "open_worldlock_storage", "auction"
	TEKS "add_custom_break|\n", D_SPASI, "set_custom_spacing|x:0;y:0|\n", D_SPASI, "add_textbox|Surgeon Level: 0|left|\n", D_SPASI, "add_textbox|`wActive effects:``|left|\n", D_SPASI, "add_smalltext|Fires Put Out: "
	ANGKA_I32 6
	TEKS "|left|\n", D_SPASI, "add_textbox|`oYou have `w"
	ANGKA_I32 7
	TEKS "`` backpack slots.``|left|\nadd_textbox|`oCurrent world: `w"
	TEKS_BERSIH_STR 8
	TEKS "`` (`w"
	ANGKA_I32 9
	TEKS "``, `w"
	ANGKA_I32 10
	TEKS "``) (`w0`` person)````|left|\nadd_textbox|`oYou are standing on the note \"A\".``|left|\n", D_SPASI
	TEKS "add_textbox|`oTotal time played is `w0.0`` hours.  This account was created `w0`` days ago.``|left|\n", D_SPASI, D_KELUAR, "end_dialog|popup||Continue|\n"
RESEP_SELESAI

DIALOG .Lorang_lain
	TEKS NETID
	ANGKA_I32 0
	TEKS "\nadd_popup_name|WrenchMenu|\n", D_WARNA, "add_label_with_icon|big|"
	TEKS_BERSIH_STR 1
	TEKS " (`2"
	ANGKA_I32 2
	TEKS "``)``|left|18|\n", NETID
	ANGKA_I32 0
	TEKS "\n", D_SPASI
	TOMBOL "trade", "`wTrade``"
	TOMBOL "sendpm", "`wSend Message``"
	TEKS "add_textbox|(No Battle Leash equipped)|left|\nadd_textbox|You need a valid license to battle!|left|\n"
	TOMBOL "friend_add", "`wAdd as friend``"
	TOMBOL "show_clothes", "`wView worn clothes``"
	TOMBOL "ignore_player", "`wIgnore Player``"
	TOMBOL "report_player", "`wReport Player``"
	TEKS D_SPASI, D_KELUAR, "end_dialog|popup||Continue|\n"
RESEP_SELESAI
