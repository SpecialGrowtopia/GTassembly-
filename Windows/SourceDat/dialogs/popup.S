#include "actions.inc"

#define NAMA 112
#define ISI 144
.macro PASANGAN
	mov	A1d, [rbp + player_user_id]
	mov	A2d, [r14 + player_user_id]
.endm
.macro HURUF_TANDA k, letak
	movzx	eax, byte ptr [rbp + player_billboard + \letak]
	add	eax, '0'
	mov	[T(\k)], eax
.endm
MASUK popup, 176, r12, r13, r14
	mov	r12, A2
	mov	rbp, [rbx + ENetEvent_peer]
	mov	rbp, [rbp + ENetPeer_data]
	ISIAN	r12, "buttonClicked"
	lea	r11, [rip + .Ltombol]
	jmp	d_pilih
.Lmy_worlds:
	mov	A1, rbx
	xor	A2d, A2d
	PANGGIL	show_worlds_list
	jmp	9f
.Lbuku:	KIRIM	.Lrml_buku
	jmp	9f
.Lgudang:
	KIRIM	.Lrml_gudang
	jmp	9f
.Ltrade:
	call	sasaran
	jz	9f
	mov	A1, [rbx + ENetEvent_peer]
	mov	A2, r13
	PANGGIL	trade_start
	jmp	9f
.Lfriend_add:
	call	sasaran_lain
	je	9f
	JATAH	J_REQUEST
	jz	9f
	mov	A1, [rbx + ENetEvent_peer]
	mov	A2d, [r14 + player_user_id]
	lea	A3, [r14 + player_account_name]
	PANGGIL	social_request_friend
	jmp	9f
.Lignore:
	call	sasaran_lain
	je	9f
	JATAH	J_SOCIAL
	jz	9f
	lea	rax, [r14 + player_account_name]
	mov	[T(0)], rax
	PASANGAN
	PANGGIL	social_is_ignoring
	test	al, al
	jz	1f
	PASANGAN
	PANGGIL	social_remove_ignore
	test	al, al
	jz	9f
	KIRIM	.Llepas
	jmp	9f
1:	PASANGAN
	PANGGIL	social_set_ignore
	test	al, al
	lea	A2, [rip + .Lgagal]
	lea	rcx, [rip + .Ldiabaikan]
	cmovnz	A2, rcx
	call	d_kirim
	jmp	9f
.Lsend_message:
	call	sasaran
	jz	9f
	lea	rax, [r14 + player_display_account_name]
	mov	[T(0)], rax
	mov	eax, [r14 + player_user_id]
	mov	[T(1)], eax
	lea	rax, [r14 + player_account_name]
	mov	[T(2)], rax
	KIRIM	.Ltulis_pm
	jmp	9f

.Lclothes:
	call	sasaran
	jz	9f
	lea	rcx, [rsp + NAMA]
	mov	[T(0)], rcx
	AMBIL_STR r14, player_account_name
	call	d_bersih_nama
	lea	A1, [rsp + ISI]
	lea	A2, [rip + .Lbaju_awal]
	lea	A3, [T(0)]
	call	t_susun_baru
	HAPUS	NAMA
	xor	r12d, r12d
	xor	r13d, r13d
1:	movss	xmm0, [r14 + player_clothing + r12 * 4]
	xorps	xmm1, xmm1
	comiss	xmm1, xmm0
	jae	2f
	cvttss2si eax, xmm0
	cdqe
	call	a_item
	mov	[T(0)], rax
	movzx	eax, word ptr [rax + item_id]
	mov	[T(1)], eax
	lea	A2, [rip + .Lbaju]
	call	tambah
	inc	r13d
2:	inc	r12d
	cmp	r12d, 10
	jne	1b
	test	r13d, r13d
	jnz	3f
	lea	A2, [rip + .Ltanpa_baju]
	call	tambah
3:	lea	rax, [rsp + ISI]
	mov	[T(0)], rax
	KIRIM	.Lbaju_tampil
	HAPUS	ISI
	jmp	9f

.Lreport:
	call	sasaran_lain
	je	9f
	JATAH	J_REQUEST
	jz	9f
	lea	rax, [rbp + player_account_name]
	mov	[T(0)], rax
	mov	eax, [rbp + player_user_id]
	mov	[T(1)], eax
	lea	rax, [r14 + player_account_name]
	mov	[T(2)], rax
	mov	eax, [r14 + player_user_id]
	mov	[T(3)], eax
	lea	rax, [rbp + player_dunia]
	mov	[T(4)], rax
	mov	A1d, 1
	lea	A2, [rip + .Llaporan_log]
	lea	A3, [T(0)]
	call	t_ucap
	lea	rcx, [rsp + ISI]
	mov	[T(0)], rcx
	AMBIL_STR rbp, player_account_name
	call	d_bersih_nama
	lea	rcx, [rsp + NAMA]
	mov	[T(1)], rcx
	AMBIL_STR r14, player_account_name
	call	d_bersih_nama
	lea	rax, [rbp + player_dunia]
	mov	[T(2)], rax
	LETAK	rax, net_host
	mov	rax, [rax]
	mov	r12, [rax + ENetHost_peers]
	mov	r13, [rax + ENetHost_peerCount]
1:	dec	r13
	js	2f
	mov	rax, [r12 + ENetPeer_data]
	add	r12, ENetPeer_UKURAN
	cmp	dword ptr [r12 - ENetPeer_UKURAN + ENetPeer_state], CONNECTED
	jne	1b
	test	rax, rax
	jz	1b
	cmp	byte ptr [rax + player_logged_in], 0
	je	1b
	cmp	byte ptr [rax + player_role], MODERATOR
	jb	1b
	lea	rax, [r12 - ENetPeer_UKURAN]
	KIRIM_KE rax, .Llaporan
	jmp	1b
2:	KIRIM	.Ltercatat
	HAPUS	NAMA
	HAPUS	ISI
	jmp	9f

.Lbillboard:
	lea	rax, [rsp + ISI + STR_lokal]
	mov	[rsp + ISI], rax
	mov	qword ptr [rsp + ISI + STR_panjang], 0
	movsx	rax, word ptr [rbp + player_billboard]
	test	eax, eax
	jz	1f
	mov	[T(1)], eax
	call	a_item
	mov	[T(0)], rax
	lea	A2, [rip + .Lbarang]
	call	tambah
1:	lea	rax, [rsp + ISI]
	mov	[T(0)], rax
	HURUF_TANDA 1, Billboard_show
	HURUF_TANDA 2, Billboard_isBuying
	HURUF_TANDA 4, Billboard_perItem
	xor	eax, 1
	mov	[T(5)], eax
	mov	eax, [rbp + player_billboard + Billboard_price]
	mov	[T(3)], eax
	KIRIM	.Lpapan
	HAPUS	ISI
	jmp	9f

.Lacceptlock:
	mov	r12, [rbp + player_current_world]
	test	r12, r12
	jz	9f
	xorps	xmm0, xmm0
	movups	[rsp + NAMA], xmm0
	movups	[rsp + NAMA + 8], xmm0
	mov	ecx, [rbp + player_user_id]
	lea	r11, [r12 + world_access_offers]
	call	d_ada_int
	jne	1f
	mov	A1, r12
	PANGGIL	world_world_lock_index
	call	tawar
1:	mov	r13, [r12 + world_lock_areas]
2:	cmp	r13, [r12 + world_lock_areas + VEC_akhir]
	je	4f
	mov	ecx, [rbp + player_user_id]
	lea	r11, [r13 + lock_area_offers]
	call	d_ada_int
	jne	3f
	lea	r11, [r13 + lock_area_pos]
	call	d_indeks
	call	tawar
3:	add	r13, lock_area_UKURAN
	jmp	2b
4:	mov	r13, [rsp + NAMA]
	cmp	r13, [rsp + NAMA + VEC_akhir]
	jne	5f
	KIRIM	.Ltanpa_tawaran
	jmp	7f
5:	mov	A1, r12
	mov	A2d, [rbp + player_user_id]
	PANGGIL	world_accept_access_offers
	test	al, al
	jz	7f
	call	d_nama_baru
	KIRIM	.Lbunyi
	lea	rax, [rbp + player_account_name]
	mov	[T(0)], rax
6:	mov	eax, [r13]
	imul	r14, rax, tile_UKURAN
	add	r14, [r12 + world_blocks]
	movsx	rax, word ptr [r14 + tile_fg]
	call	a_item
	mov	[T(1)], rax
	lea	A1, [rbp + player_dunia]
	lea	A2, [rip + .Ldiberi]
	call	d_siar
	mov	eax, [r13]
	call	d_pos
	mov	A4, rax
	mov	A3, r12
	mov	A2, r14
	call	d_ubin
	add	r13, 4
	cmp	r13, [rsp + NAMA + VEC_akhir]
	jne	6b
	mov	A1, r12
	PANGGIL	world_save
7:	mov	A1, [rsp + NAMA]
	PANGGIL	OPERATOR_DELETE
	jmp	9f
.Llain:	test	rdx, rdx
	jz	9f
	CATAT_BELUM "tombol wrench"
	mov	A1, rbx
	PANGGIL	missing_feature_reply
KELUAR popup, 176, r12, r13, r14
LOKAL tambah
	PROLOG_SELESAI
	lea	A1, [rsp + 8 + ISI]
	lea	A3, [8 + T(0)]
	jmp	t_susun
AKHIR tambah
LOKAL tawar
	RUANG	40
	PROLOG_SELESAI
	mov	r14d, eax
	mov	rcx, [r12 + world_blocks + VEC_akhir]
	sub	rcx, [r12 + world_blocks]
	imul	rax, r14, tile_UKURAN
	cmp	rax, rcx
	jae	1f
	lea	A1, [rsp + 48 + NAMA]
	mov	A2d, 4
	call	t_ruang
	mov	[rax], r14d
1:	LEPAS	40
	ret
AKHIR tawar
LOKAL sasaran
	RUANG	40
	PROLOG_SELESAI
	xor	r13d, r13d
	cmp	[rbp + player_netid], r13d
	je	1f
	ISIAN	r12, "netID"
	call	d_nomor_chat
	jne	1f
	call	d_cari
	jz	1f
	mov	r13, rax
	mov	r14, [r13 + ENetPeer_data]
1:	test	r13, r13
	LEPAS_ZF 40
	ret
AKHIR sasaran
LOKAL sasaran_lain
	RUANG	40
	PROLOG_SELESAI
	call	sasaran
	jz	1f
	mov	eax, [r14 + player_user_id]
	cmp	eax, [rbp + player_user_id]
1:	LEPAS_ZF 40
	ret
AKHIR sasaran_lain
TABEL .Ltombol
	CABANG .Lmy_worlds, "my_worlds"
	CABANG .Lacceptlock, "acceptlock"
	CABANG .Lbillboard, "billboard_edit"
	CABANG .Lbuku, "seed_diary_customization"
	CABANG .Lgudang, "open_worldlock_storage"
	CABANG .Ltrade, "trade"
	CABANG .Lfriend_add, "friend_add"
	CABANG .Lignore, "ignore_player"
	CABANG .Lsend_message, "sendpm"
	CABANG .Lclothes, "show_clothes"
	CABANG .Lreport, "report_player"
	CABANG .Llain, ""
TABEL_TUTUP
.macro RML nama, isi
DAFTAR \nama
	ARG_TETAP "OnDialogRequestRML"
	ARG_TETAP "\isi"
RESEP_SELESAI
.endm
RML .Lrml_buku, "show_seed_diary_ui"
RML .Lrml_gudang, "show_world_lock_storage"
.macro KABAR nama, isi
KONSOL \nama
	TEKS "\isi"
	TEKS_STR 0
	TEKS "``.``"
RESEP_SELESAI
.endm
	KABAR	.Ldiabaikan, "`6>> You are now ignoring `$"
	KABAR	.Lgagal, "`6>> Unable to ignore `$"
	KABAR	.Llepas, "`6>> You are no longer ignoring `$"
DIALOG .Ltulis_pm
	TEKS D_WARNA, "add_label_with_icon|big|`wMessage "
	TEKS_BERSIH_STR 0
	TEKS "``|left|18|\n", D_SPASI, "embed_data|target_uid|"
	ANGKA_I32 1
	TEKS "\nembed_data|target_name|"
	TEKS_BERSIH_STR 2
	TEKS "\nadd_text_input|pm_text|Message:||120|\n", D_SPASI, "end_dialog|sendpm_dialog|Cancel|Send|\n"
RESEP_SELESAI
RESEP .Lbaju_awal
	TEKS D_WARNA, "add_label_with_icon|big|`w"
	TEKS_STR 0
	TEKS "``'s Clothes|left|32|\n", D_SPASI
RESEP_SELESAI
RESEP .Lbaju
	TEKS "add_label_with_icon|small|`w"
	TEKS_BERSIH_SV 0
	TEKS "``|left|"
	ANGKA_I32 1
	TEKS "|\n"
RESEP_SELESAI
RESEP .Ltanpa_baju
	TEKS "add_textbox|Pemain ini tidak memakai apa-apa.|left|\n"
RESEP_SELESAI
DIALOG .Lbaju_tampil
	TEKS_STR 0
	TEKS D_SPASI, D_KELUAR, "end_dialog|show_clothes||Continue|\n"
RESEP_SELESAI
RESEP .Llaporan_log
	TEKS "laporan pemain: "
	TEKS_STR 0
	TEKS " (uid "
	ANGKA_I32 1
	TEKS ") melaporkan "
	TEKS_STR 2
	TEKS " (uid "
	ANGKA_I32 3
	TEKS ") di "
	TEKS_STR 4
RESEP_SELESAI
KONSOL .Llaporan
	TEKS "`4LAPORAN:`` `w"
	TEKS_STR 0
	TEKS "`` melaporkan `w"
	TEKS_STR 1
	TEKS "`` di `w"
	TEKS_STR 2
	TEKS "``."
RESEP_SELESAI
KONSOL .Ltercatat
	TEKS "`6>> Laporan tentang `$"
	TEKS_STR 1
	TEKS "`` sudah dicatat. Terima kasih!``"
RESEP_SELESAI
KONSOL .Ltanpa_tawaran
	TEKS "`oTidak ada akses lock yang sedang ditawarkan kepadamu.``"
RESEP_SELESAI
KONSOL .Ldiberi
	TEKS "``"
	TEKS_STR 0
	TEKS " `owas given access to a `o"
	TEKS_SV 1
	TEKS "`o."
RESEP_SELESAI
PESAN .Lbunyi
	TEKS "action|play_sfx\nfile|audio/secret.wav\ndelayMS|0\n"
RESEP_SELESAI
RESEP .Lbarang
	TEKS "add_label_with_icon|small|`w"
	TEKS_SV 0
	TEKS "``|left|"
	ANGKA_I32 1
	TEKS "|\n"
RESEP_SELESAI
DIALOG .Lpapan
	TEKS D_WARNA, "add_label_with_icon|big|`wTrade Billboard``|left|8282|\n", D_SPASI
	TEKS_STR 0
	TEKS "add_item_picker|billboard_item|`wSelect Billboard Item``|Choose an item to put on your billboard!|\n", D_SPASI, "add_checkbox|billboard_toggle|`$Show Billboard``|"
	HURUF 1
	TEKS "\nadd_checkbox|billboard_buying_toggle|`$Is Buying``|"
	HURUF 2
	TEKS "\nadd_text_input|setprice|Price of item:|"
	ANGKA_I32 3
	TEKS "|5|\nadd_checkbox|chk_peritem|World Locks per Item|"
	HURUF 4
	TEKS "\nadd_checkbox|chk_perlock|Items per World Lock|"
	HURUF 5
	TEKS "\n", D_SPASI, "end_dialog|billboard_edit|Close|Update|\n"
RESEP_SELESAI

#define PESANKU 64
MASUK send_message_dialog, 96, r12
	mov	r12, A2
	call	d_pemain
	jz	9f
	ISIAN	r12, "pm_text"
	call	d_rapi_chat
	test	rdx, rdx
	jz	9f
	mov	[T(2)], rdx
	mov	[T(3)], rax
	ISIAN	r12, "target_uid"
	call	d_nomor_chat
	mov	A1d, ecx
	PANGGIL	social_find_online_player_by_uid
	mov	rbp, rax
	test	rax, rax
	jnz	2f
	ISIAN	r12, "target_name"
	test	rdx, rdx
	jnz	1f
	lea	rax, [rip + .Lseseorang]
	mov	edx, 11
1:	mov	[T(0)], rdx
	mov	[T(1)], rax
	KIRIM	.Ltidak_online
	jmp	9f
2:	mov	rdx, [T(2)]
	mov	rax, [T(3)]
	lea	rcx, [rsp + PESANKU]
	call	d_buat
	mov	A1, rbx
	mov	A2, rbp
	lea	A3, [rsp + PESANKU]
	PANGGIL	social_send_private_message
	HAPUS	PESANKU
KELUAR send_message_dialog, 96, r12
	.section TETAP
.Lseseorang:
	.ascii	"That player"
	.text
KONSOL .Ltidak_online
	TEKS "`6>> `"
	TEKS_DARI 0
	TEKS "` is not online right now.``"
RESEP_SELESAI
