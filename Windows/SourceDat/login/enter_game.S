#include "actions.inc"

#define SALAM 56
MASUK action_enter_game, 136
	mov	rbp, [rbx + ENetEvent_peer]
	mov	rbp, [rbp + ENetPeer_data]
	mov	eax, 'w'
	call	d_beri_warna
	xor	A2d, A2d
	cmp	byte ptr [rbp + player_announced], 0
	jne	1f
	cmp	qword ptr [rbp + player_account_name + STR_panjang], 0
	je	1f
	lea	A2, [rip + .Lmasuk]
1:	call	d_kabari_teman
	mov	byte ptr [rbp + player_announced], 1
	lea	rcx, [rbp + player_display_account_name]
	mov	[T(0)], rcx
	mov	[T(1)], eax
	lea	A2, [rip + .Lselamat]
	test	eax, eax
	jnz	2f
	lea	A2, [rip + .Lselamat_sepi]
2:	call	d_kirim
	cmp	byte ptr [rbp + player_kicked_existing], 0
	je	3f
	KIRIM	.Lsudah_online
	mov	byte ptr [rbp + player_kicked_existing], 0
3:	lea	A1, [rsp + SALAM]
	PANGGIL	holiday_greeting
	lea	rax, [rsp + SALAM + STR_UKURAN]
	mov	[T(0)], rax
	cmp	qword ptr [rax + STR_panjang], 0
	je	4f
	KIRIM	.Lsalam
4:	lea	A1, [rsp + SALAM + STR_UKURAN]
	call	t_hapus
	HAPUS	SALAM
	LETAK	rax, holiday_now
	cmp	byte ptr [rax], 8
	jne	5f
	KIRIM	.Larwah
	KIRIM	.Ltombol
5:	KIRIM	.Lsetelan
	mov	A1, rbx
	PANGGIL	send_inventory_state
	mov	A1, rbx
	PANGGIL	send_set_bux
	lea	rax, [rbp + player_account_name]
	mov	[T(0)], rax
	KIRIM	.Lvoucher
	KIRIM	.Laccount_name
	lea	A1, [rsp + SALAM]
	PANGGIL	local_time_now
	mov	eax, [rsp + SALAM + tm_mon]
	inc	eax
	mov	[T(0)], eax
	mov	eax, [rsp + SALAM + tm_mday]
	mov	[T(1)], eax
	KIRIM	.Ltanggal
	KIRIM	.Lhouston
	mov	A1, rbx
	PANGGIL	send_request_world_select_menu
	mov	A1, rbx
	PANGGIL	send_request_gazette
	mov	A1, [rbx + ENetEvent_peer]
	lea	A2, [rip + ping]
	PANGGIL	send_data
	cvtss2sd xmm0, dword ptr [rbp + player_game_version]
	comisd	xmm0, [rip + .Lversi_fitur]
	jb	9f
	KIRIM	.Lfitur
KELUAR action_enter_game, 136

	.data
	.p2align 3
ping:	.quad	isi_ping, isi_ping + move_packet_UKURAN, isi_ping + move_packet_UKURAN
isi_ping:
	.long	4, 0x16
	.zero	move_packet_UKURAN - 8
	.section TETAP
	.p2align 3
.Lversi_fitur:
	.double	5.47
	.text

KONSOL .Lmasuk
	TEKS "`5>> Your friend `$"
	TEKS_STR 0
	TEKS "`` has logged on!``"
RESEP_SELESAI
KONSOL .Lselamat
	TEKS "`9Selamat datang di `2AssemblyTopia``, "
	TEKS_STR 0
	TEKS "!`` "
	ANGKA_I32 1
	TEKS " teman sedang online."
RESEP_SELESAI
KONSOL .Lselamat_sepi
	TEKS "`9Selamat datang di `2AssemblyTopia``, "
	TEKS_STR 0
	TEKS "!`` Belum ada teman yang online."
RESEP_SELESAI
KONSOL .Lsudah_online
	TEKS "`4ALREADY ON: `oThis account is already online, kicking it off so you could log on."
RESEP_SELESAI
KONSOL .Lsalam
	TEKS_STR 0
RESEP_SELESAI
KONSOL .Larwah
	TEKS "Growtopians have collectively released `20`` `9Corrupted Souls`` from the Tomb of Growganoth! Growganoth is pleased and unleashes the corrupted `2Tarantula Legs`` upon Growtopia!"
RESEP_SELESAI
DAFTAR .Ltombol
	ARG_TETAP "OnEventButtonDataSet"
	ARG_TETAP "HalloweenButton"
	ARG_TETAP_I32 1
RESEP_SELESAI
KONSOL .Lsetelan
	TEKS "`5Personal Settings active:`` `#Punch Joystick enabled``"
RESEP_SELESAI
DAFTAR .Lvoucher
	ARG_TETAP "OnSetVouchers"
	ARG_TETAP_I32 0
RESEP_SELESAI
DAFTAR .Laccount_name
	ARG_TETAP "SetHasGrowID"
	ARG_TETAP_U32 1
	ARG_STR 0
	ARG_TETAP ""
RESEP_SELESAI
DAFTAR .Ltanggal
	ARG_TETAP "OnTodaysDate"
	ARG_I32 0
	ARG_I32 1
	ARG_TETAP_U32 0
	ARG_TETAP_U32 0
RESEP_SELESAI
DAFTAR .Lhouston
	ARG_TETAP "OnRequestHoustonPricing"
RESEP_SELESAI
DAFTAR .Lfitur
	ARG_TETAP "OnSetFeatureEnableFlags"
	ARG_TETAP "EAcGAQoDEAQRBQ0JCAwCDw4="
RESEP_SELESAI
