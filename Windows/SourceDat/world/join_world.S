#include "actions.inc"

#define MAX_NAMA 24
#define C_PEER 8
#define C_TEKS 16
#define C_DARI 24
#define C_MASUK 32
#define C_LAIN 40
#define C_ONLINE 48
#define C_NETID 56
#define C_TAMPIL 64
#define C_NAMA 72
#define NAMA (32 + C_NAMA)
.macro KIRIM_C skrip
	KIRIM_DENGAN [rbx + ENetEvent_peer], \skrip, r12
.endm

FUNGSI action_join_busy
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	KIRIM	.Lsibuk
	KIRIM	.Lbatal
	LEPAS	32
	PULIH	rbx
	ret
AKHIR action_join_busy

MASUK JOIN_REQUEST, 152, r12, r13
	mov	r12, A2
	mov	r13, A3
	mov	rbp, [rbx + ENetEvent_peer]
	mov	rbp, [rbp + ENetPeer_data]
	mov	[rsp + 32], rbx
	mov	[rsp + 32 + C_PEER], rbp
	mov	rax, [rbp + player_current_world]
	or	rax, [r13 + STR_panjang]
	mov	[rsp + 32 + C_DARI], rax
	mov	byte ptr [rsp + 32 + C_MASUK], 0
	KIRIM	.Ltutup_trade
	AMBIL_STR r13
	test	rdx, rdx
	jnz	1f
	ISIAN	r12, "name"
1:	KUNCI	r11, "wotd_world"
	call	d_sama
	jne	2f
	lea	rax, [rip + .Lwotd]
	mov	edx, 5
2:	lea	rcx, [rsp + NAMA]
	mov	[rsp + 32 + C_TEKS], rcx
	call	d_buat

	mov	rax, [rsp + NAMA]
	mov	rdx, [rsp + NAMA + STR_panjang]
	lea	r12, [rip + .Lkosong]
	cmp	rdx, MAX_NAMA
	ja	3f
	lea	r12, [rip + .Lkarakter]
	test	rdx, rdx
	jz	3f
	call	d_alnum
	jz	3f
	mov	rax, [rsp + NAMA]
	mov	rdx, [rsp + NAMA + STR_panjang]
	call	d_besar
	lea	rax, [rsp + 32]
	COBA	masuk, rax, gagal
	jmp	4f
3:	lea	A1, [rsp + 32]
	mov	A2, r12
	call	gagal
4:	HAPUS	NAMA
KELUAR JOIN_REQUEST, 152, r12, r13

MASUK_LOKAL gagal, 56, r12, r13
	mov	r12, A2
	mov	r13, rbx
	mov	rbx, [r13]
	cmp	byte ptr [r13 + C_MASUK], 0
	je	1f
	mov	A1, r13
	call	tutup
	cmp	byte ptr [r13 + C_MASUK], 1
	je	1f
	PAMIT
1:	mov	rax, r12
	call	d_panjang
	mov	[T(0)], rdx
	mov	[T(1)], r12
	KIRIM	.Lsebab
	KIRIM	.Lbatal
	mov	rax, [r13 + C_PEER]
	cmp	qword ptr [rax + player_current_world], 0
	jne	9f
	cmp	qword ptr [r13 + C_DARI], 0
	je	9f
	mov	A1, rbx
	PANGGIL	send_request_world_select_menu
KELUAR gagal, 56, r12, r13

LOKAL tutup
	RUANG	40
	PROLOG_SELESAI
	COBA	tutup_world, [A1 + C_TEKS], gagal_tutup
	LEPAS	40
	ret
AKHIR tutup
LOKAL tutup_world
	RUANG	56
	PROLOG_SELESAI
	AMBIL_STR A1
	KE_SV1	32
	PANGGIL	find_world
	test	rax, rax
	jz	1f
	mov	A1, rax
	PANGGIL	close_world
1:	LEPAS	56
	ret
AKHIR tutup_world
CATAT_GAGAL gagal_tutup, "close_world"

#define SYARAT 40
MASUK_LOKAL masuk, 72, r12, r13
	mov	r12, rbx
	mov	rbx, [r12]
	mov	rbp, [r12 + C_PEER]
	mov	r11, [rbp + player_current_world]
	test	r11, r11
	jz	1f
	mov	rax, [r12 + C_TEKS]
	AMBIL_STR rax
	call	d_sama_teks
	jne	1f
	PAMIT
1:	inc	byte ptr [r12 + C_MASUK]
	mov	A1, r12
	call	buka
	mov	r13, rax
	test	rax, rax
	jz	9f
	mov	ecx, [rbp + player_level]
	cmp	ecx, [r13 + world_minimum_entry_level]
	jge	2f
	mov	ecx, [rbp + player_user_id]
	cmp	ecx, [r13 + world_owner]
	je	2f
	cmp	byte ptr [rbp + player_role], 0
	jne	2f
	lea	r11, [r13 + world_access]
	call	d_ada_int
	je	2f
	lea	A1, [rsp + SYARAT]
	lea	A2, [rip + .Lsyarat]
	lea	A3, [r13 + world_minimum_entry_level]
	call	t_susun_baru
	mov	A1, r12
	mov	A2, [rsp + SYARAT]
	call	gagal
	HAPUS	SYARAT
	jmp	9f
2:	PAMIT
	mov	eax, [r13 + world_visitors]
	mov	[r12 + C_LAIN], eax
	mov	eax, [r13 + world_weather_id]
	mov	[r12 + C_NETID], eax
	mov	A1, [rbx + ENetEvent_peer]
	mov	A2, r13
	call	kirim_peta
	KIRIM_C	.Lcuaca
	mov	A1, rbx
	PANGGIL	send_emoticon_data_changed
	mov	r11, r13
	call	d_warna_world
	mov	rax, [r13 + world_spawn]
	mov	[rbp + player_rest_pos], rax
	mov	[rbp + player_pos], rax
	inc	byte ptr [r12 + C_MASUK]
	mov	A1, [rbx + ENetEvent_peer]
	mov	A2, r13
	PANGGIL	online_enter_world
	mov	eax, [rbp + player_netid]
	mov	[r12 + C_NETID], eax
	lea	rax, [rbp + player_display_account_name]
	mov	[r12 + C_TAMPIL], rax
	mov	A1, [rbx + ENetEvent_peer]
	mov	A2, rbp
	lea	A3, [rbp + player_rest_pos]
	mov	A4d, 1
	call	muncul
	mov	rax, [rbp + player_rest_pos]
	mov	[T(0)], rax
	mov	eax, [rbp + player_netid]
	mov	[T(1)], rax
	KIRIM	.Lletak
	mov	A1, [rbx + ENetEvent_peer]
	mov	A2, rbp
	PANGGIL	send_set_clothing_2
	lea	A1, [rbp + player_dunia]
	lea	A2, [rip + sapa]
	mov	A3, r12
	call	d_tiap
	cmp	word ptr [rbp + player_billboard], 0
	je	4f
	mov	A1, rbx
	PANGGIL	send_billboard_change
4:	LETAK	rax, net_host
	mov	rax, [rax]
	mov	rax, [rax + ENetHost_connectedPeers]
	mov	[r12 + C_ONLINE], rax
	KIRIM_C	.Lsambutan
	KIRIM_C	.Ljudul
	mov	A2d, [r13 + world_owner]
	test	A2d, A2d
	jle	5f
	lea	A1, [rsp + SYARAT]
	PANGGIL	account_name_of
	lea	rax, [rsp + SYARAT]
	mov	[r12 + C_TAMPIL], rax
	mov	ecx, [rbp + player_user_id]
	lea	A2, [rip + .Lkunci_boleh]
	cmp	ecx, [r13 + world_owner]
	je	6f
	lea	r11, [r13 + world_access]
	call	d_ada_int
	je	6f
	lea	A2, [rip + .Lkunci]
6:	mov	A1, [rbx + ENetEvent_peer]
	mov	A3, r12
	call	d_kirim_dengan
	HAPUS	SYARAT
5:	mov	A1, rbx
	PANGGIL	send_country_state
	KIRIM	.Lfitur
	mov	A1, r13
	lea	A2, [rip + nama_pemain]
	mov	A3, r12
	call	d_tiap
	mov	A1, r12
	call	tutup
KELUAR masuk, 72, r12, r13

#define ISI_WORLD 32
MASUK_LOKAL kirim_peta, 56, r12, r13
	mov	r13, A2
	lea	A1, [rsp + ISI_WORLD]
	PANGGIL	world_serialize
	mov	r12, [rsp + ISI_WORLD + VEC_akhir]
	sub	r12, [rsp + ISI_WORLD]
	xor	A1d, A1d
	lea	A2, [r12 + move_packet_UKURAN]
	mov	A3d, 1
	PANGGIL	enet_packet_create
	mov	rbp, rax
	mov	rax, [rax + ENetPacket_data]
	mov	A1, rax
	mov	A2d, 4
	xor	A3d, A3d
	call	a_kepala
	add	A1, move_packet_UKURAN
	mov	A2, [rsp + ISI_WORLD]
	mov	A3, r12
	PANGGIL	memcpy
	mov	A1, [rsp + ISI_WORLD]
	PANGGIL	OPERATOR_DELETE
	mov	A1, rbx
	xor	A2d, A2d
	mov	A3, rbp
	PANGGIL	enet_peer_send
	test	eax, eax
	jz	9f
	mov	A1, rbp
	PANGGIL	enet_packet_destroy
KELUAR kirim_peta, 56, r12, r13

LOKAL muncul
	RUANG	88
	PROLOG_SELESAI
	lea	r10, [A2 + player_display_account_name]
	lea	r11, [A2 + player_country]
	movzx	eax, byte ptr [A2 + player_role]
	mov	[rsp + 64], r9
	mov	r9, [r8]
	mov	[rsp + 32], r10
	mov	[rsp + 40], r11
	cmp	eax, DEVELOPER
	setae	[rsp + 56]
	test	eax, eax
	setne	[rsp + 48]
	mov	r8d, [rdx + player_user_id]
	mov	edx, [rdx + player_netid]
	PANGGIL	send_spawn
	LEPAS	88
	ret
AKHIR muncul

MASUK_LOKAL sapa, 40, r12, r13
	mov	r12, A2
	mov	r13, [r12 + C_PEER]
	mov	rbp, [rbx + ENetPeer_data]
	mov	eax, [rbp + player_user_id]
	cmp	eax, [r13 + player_user_id]
	je	9f
	mov	rax, [r12]
	mov	A1, [rax + ENetEvent_peer]
	mov	A2, rbp
	lea	A3, [rbp + player_pos]
	call	muncul_pakaian
	mov	A1, rbx
	mov	A2, r13
	lea	A3, [r13 + player_rest_pos]
	call	muncul_pakaian
	KIRIM_DENGAN rbx, .Ldatang, r12
	KIRIM_DENGAN rbx, .Ldatang_balon, r12
KELUAR sapa, 40, r12, r13
MASUK_LOKAL muncul_pakaian, 40
	mov	rbp, A2
	xor	A4d, A4d
	call	muncul
	mov	A1, rbx
	mov	A2, rbp
	PANGGIL	send_set_clothing_2
KELUAR muncul_pakaian, 40

LOKAL nama_pemain
	RUANG	56
	PROLOG_SELESAI
	mov	rax, [A1 + ENetPeer_data]
	mov	ecx, [rax + player_user_id]
	mov	r10, [A2 + C_PEER]
	cmp	ecx, [r10 + player_user_id]
	je	1f
	mov	ecx, [rax + player_netid]
	mov	[T(0)], ecx
	add	rax, player_account_name
	mov	[T(1)], rax
	mov	rax, [A2]
	KIRIM_KE [rax + ENetEvent_peer], .Lnama_pemain
1:	LEPAS	56
	ret
AKHIR nama_pemain

#define A_KOIN 4
#define A_KAPAN 8
#define A_BERIKUT 12
#define A_NAMA 16
#define A_NAMA_BANYAK 10
#define A_UKURAN 256
#define A_BANYAK 4096
	.bss
	.p2align 4
akun:	.zero	A_BANYAK * A_UKURAN
banyak_akun:
	.zero	8
	.text

MASUK_LOKAL buka, 64, r12, r13, r14
	mov	rbp, [rbx + C_TEKS]
	AMBIL_STR rbp
	KE_SV1	32
	PANGGIL	find_world
	test	rax, rax
	jnz	9f
	xorps	xmm0, xmm0
	movups	[T(1)], xmm0
	movups	[T(2)], xmm0
	AMBIL_STR rbp
1:	mov	cl, [rax + rdx - 1]
	mov	[rsp + 40 + rdx - 1], cl
	dec	rdx
	jnz	1b
	mov	rax, [rbx + C_PEER]
	mov	ecx, [rax + player_user_id]
	call	catatan_akun
	mov	r12, rax
	mov	r13d, A_NAMA_BANYAK
	lea	r8, [r12 + A_NAMA]
	movups	xmm0, [T(1)]
	mov	rcx, [T(3)]
2:	movups	xmm1, [r8]
	pcmpeqb	xmm1, xmm0
	pmovmskb edx, xmm1
	cmp	edx, 0xffff
	jne	3f
	cmp	rcx, [r8 + 16]
	je	4f
3:	add	r8, MAX_NAMA
	dec	r13d
	jnz	2b
4:	mov	rax, [rbx + C_PEER]
	cmp	byte ptr [rax + player_role], MODERATOR
	jae	5f
	test	r13d, r13d
	jnz	5f
	call	ada_jatah
	jae	5f
	mov	A1, rbp
	PANGGIL	world_exists
	test	al, al
	jnz	5f
	mov	A1, rbx
	lea	A2, [rip + .Lterlalu_sering]
	call	gagal
	xor	eax, eax
	jmp	9f
5:	mov	byte ptr [T(0)], 0
	mov	A1, rbp
	lea	A2, [T(0)]
	PANGGIL	open_world
	mov	r14, rax
	cmp	byte ptr [T(0)], 0
	je	7f
	test	r13d, r13d
	jnz	7f
	call	ada_jatah
	jb	6f
	subss	xmm0, [rip + .Lsatu]
	movss	[r12 + A_KOIN], xmm0
6:	mov	eax, [r12 + A_BERIKUT]
	imul	ecx, eax, MAX_NAMA
	movups	xmm0, [T(1)]
	mov	rdx, [T(3)]
	movups	[r12 + rcx + A_NAMA], xmm0
	mov	[r12 + rcx + A_NAMA + 16], rdx
	inc	eax
	xor	ecx, ecx
	cmp	eax, A_NAMA_BANYAK
	cmove	eax, ecx
	mov	[r12 + A_BERIKUT], eax
7:	mov	rax, r14
KELUAR buka, 64, r12, r13, r14

LOKAL catatan_akun
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	32
	PROLOG_SELESAI
	mov	r14d, ecx
	lea	r12, [rip + akun]
	mov	r13, [rip + banyak_akun]
	shl	r13, 8
	mov	rax, r12
	add	r13, r12
1:	cmp	rax, r13
	je	2f
	cmp	r14d, [rax]
	je	6f
	add	rax, A_UKURAN
	jmp	1b
2:	cmp	qword ptr [rip + banyak_akun], A_BANYAK
	jne	5f
7:	call	ada_jatah
	jb	4f
	sub	r13, A_UKURAN
	mov	A1, r12
	mov	A2, r13
	mov	A3d, A_UKURAN
	PANGGIL	memcpy
	jmp	3f
4:	add	r12, A_UKURAN
3:	cmp	r12, r13
	jne	7b
	lea	r12, [rip + akun]
	lea	rax, [r12 + (A_BANYAK - 1) * A_UKURAN]
	cmp	r13, rax
	cmova	r13, rax
5:	mov	A1, r13
	xor	A2d, A2d
	mov	A3d, A_UKURAN
	PANGGIL	memset
	mov	rax, r13
	mov	[rax], r14d
	mov	dword ptr [rax + A_KOIN], 0x41200000
	lea	rdx, [rip + akun - A_UKURAN]
	sub	r13, rdx
	shr	r13, 8
	mov	[rip + banyak_akun], r13
6:	LEPAS	32
	PULIH	r14
	PULIH	r13
	PULIH	r12
	ret
AKHIR catatan_akun

LOKAL ada_jatah
	RUANG	40
	PROLOG_SELESAI
	PANGGIL	enet_time_get
	mov	edx, eax
	xchg	edx, [r12 + A_KAPAN]
	sub	eax, edx
	cvtsi2ss xmm0, rax
	mulss	xmm0, [rip + .Lper_detik]
	divss	xmm0, [rip + .Lseribu]
	addss	xmm0, [r12 + A_KOIN]
	minss	xmm0, [rip + .Lsepuluh]
	movss	[r12 + A_KOIN], xmm0
	LEPAS	40
	comiss	xmm0, [rip + .Lsatu]
	ret
AKHIR ada_jatah
	.section TETAP
	.p2align 2
.Lper_detik:
	.long	0x3d088889
.Lseribu:
	.float	1000
.Lsepuluh:
	.float	10
.Lsatu:	.float	1
.Lwotd:	.ascii	"START"
.Lkosong:
	.byte	0
.Lkarakter:
	.asciz	"Sorry, spaces and special characters are not allowed in world or door names.  Try again."
.Lterlalu_sering:
	.asciz	"`4Kamu terlalu sering membuat world baru.`` Tunggu sebentar, atau masuk ke world yang sudah ada."
	.text

KONSOL .Lsibuk
	TEKS "`4Terlalu sering pindah world.`` Tunggu sebentar, lalu coba lagi."
RESEP_SELESAI
DAFTAR .Lbatal
	ARG_TETAP "OnFailedToEnterWorld"
RESEP_SELESAI
DAFTAR .Ltutup_trade
	ARG_TETAP "OnForceTradeEnd"
RESEP_SELESAI
DAFTAR .Lsebab
	ARG_TETAP "OnConsoleMessage"
	ARG_SV 0
	ARG_TETAP_I32 0
RESEP_SELESAI
RESEP .Lsyarat
	TEKS "You must be at least level "
	ANGKA_I32 0
	TEKS " to enter this world."
RESEP_SELESAI
DAFTAR .Lcuaca
	ARG_TETAP "OnSetCurrentWeather"
	ARG_I32 7
RESEP_SELESAI
DAFTAR .Lletak
	ARG_TETAP "OnSetPos"
	ARG_VEC2 0
	DARI_NETID 1
RESEP_SELESAI
KONSOL .Lsambutan
	TEKS "`9Kamu masuk ke world `w"
	TEKS_STR 2
	TEKS "``.`` Ada `2"
	ANGKA_I32 5
	TEKS "`` pemain lain di sini, `2"
	ANGKA_I64 6
	TEKS "`` online."
RESEP_SELESAI
DAFTAR .Ljudul
	ARG_TETAP "OnTextOverlay"
	ARG_SUSUN .Lselamat
RESEP_SELESAI
RESEP .Lselamat
	TEKS "`9Selamat datang di `w"
	TEKS_STR 2
	TEKS "``!``"
RESEP_SELESAI
.macro KUNCI_WORLD nama, boleh:vararg
KONSOL \nama
	TEKS "`5[```w"
	TEKS_STR 2
	TEKS "`` `$World Locked`` by "
	TEKS_STR 8
	TEKS \boleh, "`5]``"
RESEP_SELESAI
.endm
KUNCI_WORLD .Lkunci, ""
KUNCI_WORLD .Lkunci_boleh, " (`2ACCESS GRANTED``)"
DAFTAR .Lfitur
	ARG_TETAP "OnSetFeatureEnableFlags"
	ARG_TETAP "EA4PAgcGAQoDEAQRBQ0JCAw="
RESEP_SELESAI
DAFTAR .Lnama_pemain
	ARG_TETAP "OnTalkBubble"
	ARG_U32 0
	ARG_STR 1
	ARG_TETAP_U32 1
RESEP_SELESAI
KONSOL .Ldatang
	TEKS "`5<"
	TEKS_STR 8
	TEKS " entered, `w"
	ANGKA_I32 5
	TEKS "`` others here>``"
RESEP_SELESAI
DAFTAR .Ldatang_balon
	ARG_TETAP "OnTalkBubble"
	ARG_I32 7
	ARG_SUSUN .Lteks_datang
	ARG_TETAP_U32 1
RESEP_SELESAI
RESEP .Lteks_datang
	TEKS "`5<"
	TEKS_STR 8
	TEKS " entered, `w"
	ANGKA_I32 5
	TEKS "`` others here>``"
RESEP_SELESAI
