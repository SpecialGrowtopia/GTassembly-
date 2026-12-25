#include "database.inc"

#define SESI_lanjut trade_session_UKURAN
#define SESI_UKURAN (trade_session_UKURAN + 8)
#define SISI_setuju trade_side_accepted
#define SISI_yakin trade_side_confirmed

#define T_sesi 0
#define T_a 8
#define T_b 16
#define T_milik 24
#define T_lawan 32
#define T_partner 40
#define T_UKURAN 48
#define RUANG_ACARA (40+(ENetEvent_UKURAN+15)/16*16)

	.bss
	.p2align 3
daftar:	.quad	0
	.text

LOKAL cari_sesi
	PROLOG_SELESAI
	xor	eax, eax
	test	A1d, A1d
	jle	2f
	lea	rax, [rip + daftar - SESI_lanjut]
1:	mov	rax, [rax + SESI_lanjut]
	test	rax, rax
	jz	2f
	cmp	[rax + trade_session_a], A1d
	je	2f
	cmp	[rax + trade_session_b], A1d
	jne	1b
2:	ret
AKHIR cari_sesi

LOKAL lepas
	PROLOG_SELESAI
	lea	rax, [rip + daftar - SESI_lanjut]
1:	mov	r10, rax
	mov	rax, [rax + SESI_lanjut]
	test	rax, rax
	jz	2f
	cmp	rax, A1
	jne	1b
	mov	rax, [A1 + SESI_lanjut]
	mov	[r10 + SESI_lanjut], rax
2:	ret
AKHIR lepas

LOKAL sama_sisi
	PROLOG_SELESAI
	cmp	byte ptr [A3 + player_logged_in], 1
	jne	1f
	mov	eax, [A3 + player_user_id]
	cmp	eax, [A2 + trade_side_user_id]
	jne	1f
	mov	eax, [A3 + player_netid]
	cmp	eax, [A2 + trade_side_netid]
	jne	1f
	lea	A2, [A3 + PEER_recent_akhir]
	jmp	a_sama
1:	ret
AKHIR sama_sisi

LOKAL hadir_sisi
	PROLOG_SELESAI
	cmp	byte ptr [A3 + player_displaced], 0
	jne	1f
	cmp	dword ptr [A3 + player_user_id], 1
	jl	1f
	cmp	dword ptr [A3 + player_netid], 1
	jge	sama_sisi
1:	ret
AKHIR hadir_sisi

LOKAL anggota
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	32
	PROLOG_SELESAI
	mov	r12, A1
	mov	r13, A2
	xor	r14d, r14d
	call	c_cari_world
	test	rax, rax
	jz	2f
	mov	rbx, [rax + world_members]
	mov	rbp, [rax + world_members + VEC_akhir]
1:	cmp	rbx, rbp
	je	2f
	mov	rax, [rbx]
	add	rbx, 8
	cmp	dword ptr [rax + ENetPeer_state], TERSAMBUNG
	jne	1b
	mov	A1, r12
	mov	A2, r13
	mov	A3, [rax + ENetPeer_data]
	call	hadir_sisi
	cmove	r14, [rbx - 8]
	jmp	1b
2:	mov	rax, r14
	LEPAS	32
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR anggota

LOKAL suara
	SIMPAN	rbx
	RUANG	80
	PROLOG_SELESAI
	mov	rbx, A1
	mov	dword ptr [rsp + 32 + text_packet_packet_create], 3
	mov	byte ptr [rsp + 32 + text_packet_terminator], 0
	lea	A1, [rsp + 32 + text_packet_message]
	call	t_susun_baru
	mov	A1, rbx
	lea	A2, [rsp + 32]
	PANGGIL	send_text_packet
	lea	A1, [rsp + 32 + text_packet_message]
	call	t_hapus
	LEPAS	80
	PULIH	rbx
	ret
AKHIR suara

LOKAL tutup
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	RUANG	72
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A4
	call	lepas
	lea	A1, [rsp + 32]
	call	t_susun_baru
	lea	rbp, [rbx + trade_session_a]
1:	mov	A1, rbx
	mov	A2, rbp
	call	anggota
	test	rax, rax
	jz	2f
	mov	r13, rax
	mov	A1, rax
	lea	A2, [rip + v_tutup]
	or	A4d, -1
	call	b_var
	mov	A1, r13
	lea	A2, [rsp + 32]
	xor	A3d, A3d
	xor	A4d, A4d
	PANGGIL	ConsoleMessage
	mov	A1, r13
	mov	A2, r12
	test	r12, r12
	jz	2f
	call	suara
2:	mov	A1, [rbp + trade_side_offers]
	PANGGIL	OPERATOR_DELETE
	add	rbp, trade_side_UKURAN
	lea	rax, [rbx + trade_session_UKURAN]
	cmp	rbp, rax
	jb	1b
	lea	A1, [rsp + 32]
	call	t_hapus
	mov	A1, rbx
	call	t_hapus
	mov	A1, rbx
	PANGGIL	OPERATOR_DELETE
	LEPAS	72
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR tutup

LOKAL tutup_basi
	PROLOG_SELESAI
	lea	A2, [rip + r_batal]
	xor	A4d, A4d
	jmp	tutup
AKHIR tutup_basi

LOKAL cari_aktif
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	32
	PROLOG_SELESAI
	mov	r12, A2
	mov	r13, [A1 + ENetPeer_data]
	mov	A1d, [r13 + player_user_id]
	call	cari_sesi
	test	rax, rax
	jz	9f
	mov	rbx, rax
	mov	[r12 + T_sesi], rax
	lea	A2, [rax + trade_session_a]
	lea	rcx, [rax + trade_session_b]
	mov	[r12 + T_milik], A2
	mov	[r12 + T_lawan], rcx
	mov	A1, rax
	lea	A2, [rax + trade_session_a]
	mov	A3, r13
	call	hadir_sisi
	je	1f
	movups	xmm0, [r12 + T_milik]
	shufpd	xmm0, xmm0, 1
	movups	[r12 + T_milik], xmm0
	mov	A1, rbx
	lea	A2, [rbx + trade_session_b]
	mov	A3, r13
	call	hadir_sisi
	mov	eax, 0
	jne	9f
1:	mov	A1, rbx
	lea	A2, [rbx + trade_session_a]
	call	anggota
	mov	[r12 + T_a], rax
	mov	A1, rbx
	lea	A2, [rbx + trade_session_b]
	call	anggota
	mov	[r12 + T_b], rax
	mov	rcx, [r12 + T_a]
	test	rax, rax
	jz	2f
	test	rcx, rcx
	jz	2f
	lea	rdx, [rbx + trade_session_a]
	cmp	rdx, [r12 + T_milik]
	cmovne	rax, rcx
	mov	[r12 + T_partner], rax
	jmp	9f
2:	mov	A1, rbx
	call	tutup_basi
	xor	eax, eax
9:	LEPAS	32
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	test	rax, rax
	ret
AKHIR cari_aktif

LOKAL kirim_keadaan
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	RUANG	48
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12d, A2d
	xor	ebp, ebp
1:	mov	ecx, ebp
	shr	ecx, 1
	mov	eax, ecx
	xor	eax, ebp
	xor	eax, 1
	and	eax, 1
	mov	r10, [rbx + T_a + rcx * 8]
	mov	r11, [rbx + T_a + rax * 8]
	imul	eax, eax, trade_side_UKURAN
	add	rax, [rbx + T_sesi]
	ARG5	r12d
	movzx	A4d, byte ptr [rax + trade_session_a + SISI_setuju]
	lea	A3, [rax + trade_session_a + trade_side_offers]
	mov	A2, [r11 + ENetPeer_data]
	mov	A1, r10
	PANGGIL	send_trade_status
	inc	ebp
	cmp	ebp, 4
	jb	1b
	LEPAS	48
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR kirim_keadaan

LOKAL berubah
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	rax, [A1 + T_sesi]
	mov	word ptr [rax + trade_session_a + SISI_setuju], 0
	mov	word ptr [rax + trade_session_b + SISI_setuju], 0
	mov	A2d, 1
	call	kirim_keadaan
	mov	r12, [rbx + T_a]
1:	mov	A1, r12
	lea	A2, [rip + v_berubah]
	or	A4d, -1
	call	b_var
	mov	A1, r12
	lea	A2, [rip + r_suara_berubah]
	call	suara
	mov	rax, r12
	mov	r12, [rbx + T_b]
	cmp	rax, r12
	jne	1b
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
AKHIR berubah

LOKAL daftar_tawaran
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	56
	PROLOG_SELESAI
	mov	r12, A1
	mov	rbx, [A2]
	mov	r13, [A2 + VEC_akhir]
	STR_KOSONG	r12
	lea	r14, [rip + r_tanpa]
	cmp	rbx, r13
	je	2f
	lea	r14, [rip + r_tawaran + 4]
1:	movsx	eax, word ptr [rbx + slot_count]
	mov	[rsp + 32], rax
	movsx	rax, word ptr [rbx + slot_id]
	call	b_item
	mov	[rsp + 40], rax
	add	rbx, slot_UKURAN
2:	mov	A1, r12
	mov	A2, r14
	lea	A3, [rsp + 32]
	call	t_susun
	lea	r14, [rip + r_tawaran]
	cmp	rbx, r13
	jb	1b
	LEPAS	56
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR daftar_tawaran

LOKAL minta_yakin
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	152
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A4
	add	A2, player_display_account_name
	mov	[rsp + 32], A2
	lea	A1, [rsp + 56]
	mov	[rsp + 40], A1
	mov	A2, A3
	call	daftar_tawaran
	lea	A1, [rsp + 88]
	mov	[rsp + 48], A1
	mov	A2, r12
	call	daftar_tawaran
	lea	A1, [rsp + 120]
	lea	A2, [rip + r_yakin]
	lea	A3, [rsp + 32]
	call	t_susun_baru
	mov	[rsp + 32], rax
	mov	A1, rbx
	lea	A2, [rip + v_dialog]
	lea	A3, [rsp + 32]
	or	A4d, -1
	call	b_var
	lea	rbx, [rsp + 56]
	lea	r12, [rsp + 152]
1:	mov	A1, rbx
	call	t_hapus
	add	rbx, STR_UKURAN
	cmp	rbx, r12
	jb	1b
	LEPAS	152
	PULIH	r12
	PULIH	rbx
	ret
AKHIR minta_yakin

LOKAL lepas_pakaian
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	40
	PROLOG_SELESAI
	mov	r12, A1
	mov	r13, [A1 + ENetPeer_data]
	mov	rbx, [A2]
	mov	rbp, [A2 + VEC_akhir]
	xor	r15d, r15d
	jmp	2f
1:	movsx	rax, word ptr [rbx]
	add	rbx, slot_UKURAN
	cvtsi2ss xmm0, eax
	call	b_item
	movzx	r14d, byte ptr [rax + item_cloth_type]
	cmp	r14d, 10
	jae	2f
	ucomiss	xmm0, [r13 + player_clothing + r14 * 4]
	jne	2f
	mov	A2d, [rbx - slot_UKURAN]
	mov	A1, r13
	PANGGIL	player_have_slot
	test	ax, ax
	jnz	2f
	mov	dword ptr [r13 + player_clothing + r14 * 4], 0
	inc	r15d
2:	cmp	rbx, rbp
	jne	1b
	test	r15d, r15d
	jz	3f
	mov	A1, r13
	PANGGIL	player_update_effects
	mov	A1, r12
	PANGGIL	send_set_clothing
3:	LEPAS	40
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR lepas_pakaian

FUNGSI trade_is_tradeable
	PROLOG_SELESAI
	LETAK	r11, item_table
	movsxd	rax, A1d
	test	eax, eax
	jle	1f
	shl	rax, 6
	add	rax, [r11]
	cmp	rax, [r11 + VEC_akhir]
	jae	1f
	cmp	byte ptr [rax + item_type], 1
	jbe	1f
	mov	al, [rax + item_cat]
	not	al
	shr	al, 7
	ret
1:	xor	eax, eax
	ret
AKHIR trade_is_tradeable

LOKAL cari_slot
	PROLOG_SELESAI
	lea	r11, [r8 - slot_UKURAN]
1:	add	r11, slot_UKURAN
	cmp	r11, r9
	je	2f
	cmp	[r11], ax
	jne	1b
2:	ret
AKHIR cari_slot

LOKAL buang_slot
	PROLOG_SELESAI
	sub	r9, slot_UKURAN
1:	cmp	r11, r9
	je	2f
	mov	eax, [r11 + slot_UKURAN]
	mov	[r11], eax
	add	r11, slot_UKURAN
	jmp	1b
2:	ret
AKHIR buang_slot

FUNGSI trade_plan_swap
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	mov	r13, A3
	mov	r14, A4
	mov	rax, [rbx + player_slots + VEC_akhir]
	sub	rax, [rbx + player_slots]
	add	rax, [r13 + VEC_akhir]
	sub	rax, [r13]
	mov	A1, r14
	mov	A2, rax
	call	c_cadang
	mov	r8, rax
	mov	r9, rax
	mov	r10, [rbx + player_slots]
	mov	rdx, [rbx + player_slots + VEC_akhir]
	jmp	2f
1:	mov	eax, [r10]
	mov	[r9], eax
	add	r10, slot_UKURAN
	lea	rcx, [r9 + slot_UKURAN]
	cmp	eax, 0x10000
	cmovge	r9, rcx
2:	cmp	r10, rdx
	jne	1b

	mov	r10, [r12]
	mov	r12, [r12 + VEC_akhir]
.Lberi:	cmp	r10, r12
	je	.Lsudah_beri
	movzx	eax, word ptr [r10 + slot_count]
	dec	eax
	cmp	eax, 199
	ja	.Lhilang
	movsx	A1d, word ptr [r10 + slot_id]
	call	trade_is_tradeable
	test	al, al
	jz	.Lhilang
	mov	eax, [r10]
	call	cari_slot
	cmp	r11, r9
	je	.Lhilang
	shr	eax, 16
	mov	cx, [r11 + slot_count]
	cmp	cx, ax
	jl	.Lhilang
	add	r10, slot_UKURAN
	sub	cx, ax
	mov	[r11 + slot_count], cx
	jnz	.Lberi
	call	buang_slot
	jmp	.Lberi

.Lsudah_beri:
	mov	r10, [r13]
	mov	r12, [r13 + VEC_akhir]
.Lterima:
	xor	eax, eax
	cmp	r10, r12
	je	.Lsusun_selesai
	mov	eax, [r10]
	add	r10, slot_UKURAN
	call	cari_slot
	cmp	r11, r9
	je	5f
	sar	eax, 16
	movsx	ecx, word ptr [r11 + slot_count]
	add	ecx, eax
	cmp	ecx, 200
	jg	.Lpenuh
	mov	[r11 + slot_count], cx
	jmp	.Lterima
5:	mov	rcx, r9
	sub	rcx, r8
	shr	rcx, 2
	cmp	ecx, [rbx + player_slot_size]
	jge	.Lpenuh
	mov	[r9], eax
	add	r9, slot_UKURAN
	jmp	.Lterima
.Lhilang:
	mov	eax, 1
	jmp	.Lsusun_selesai
.Lpenuh:
	mov	eax, 2
.Lsusun_selesai:
	mov	[r14 + VEC_akhir], r9
	LEPAS	40
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR trade_plan_swap

FUNGSI trade_is_trading
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	call	cari_sesi
	test	rax, rax
	jz	2f
	mov	rbx, rax
	mov	A1, rax
	lea	A2, [rax + trade_session_a]
	call	anggota
	test	rax, rax
	jz	1f
	mov	A1, rbx
	lea	A2, [rbx + trade_session_b]
	call	anggota
	test	rax, rax
	setnz	al
	jnz	2f
1:	mov	A1, rbx
	call	tutup_basi
	xor	eax, eax
2:	LEPAS	32
	PULIH	rbx
	ret
AKHIR trade_is_trading

FUNGSI trade_start
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	RUANG	56
	PROLOG_SELESAI
	mov	rbx, A1
	mov	rbp, A2
	mov	r12, [A1 + ENetPeer_data]
	mov	r13, [A2 + ENetPeer_data]
	mov	rax, r12
1:	cmp	word ptr [rax + player_logged_in], 1
	jne	9f
	cmp	dword ptr [rax + player_user_id], 0
	jle	9f
	cmp	dword ptr [rax + player_netid], 0
	jle	9f
	cmp	rax, r13
	mov	rax, r13
	jne	1b
	mov	eax, [r12 + player_user_id]
	cmp	eax, [r13 + player_user_id]
	je	9f
	cmp	qword ptr [r12 + PEER_recent_akhir + STR_panjang], 0
	je	9f
	lea	A1, [r12 + PEER_recent_akhir]
	lea	A2, [r13 + PEER_recent_akhir]
	call	a_sama
	jne	9f
	mov	A1d, [r12 + player_user_id]
	call	trade_is_trading
	test	al, al
	jnz	2f
	mov	A1d, [r13 + player_user_id]
	call	trade_is_trading
	test	al, al
	jz	3f
2:	lea	A2, [rip + r_sudah]
	jmp	4f
3:	mov	A1d, [r13 + player_user_id]
	mov	A2d, [r12 + player_user_id]
	PANGGIL	social_is_ignoring
	test	al, al
	jz	5f
	lea	A2, [rip + r_abai]
4:	mov	A1, rbx
	call	c_ucap
	jmp	9f
5:	mov	A1, rbx
	mov	A2d, 6
	PANGGIL	limits_allow
	test	al, al
	jz	9f

	mov	A1d, SESI_UKURAN
	PANGGIL	OPERATOR_NEW
	mov	[rsp + 32], rax
	mov	A1, rax
	xor	eax, eax
	lea	r10, [A1 + SESI_UKURAN]
	lea	r11, [A1 + trade_session_a]
6:	mov	[r11], rax
	add	r11, 8
	cmp	r11, r10
	jb	6b
	mov	eax, [r12 + player_user_id]
	mov	[A1 + trade_session_a + trade_side_user_id], eax
	mov	eax, [r12 + player_netid]
	mov	[A1 + trade_session_a + trade_side_netid], eax
	mov	eax, [r13 + player_user_id]
	mov	[A1 + trade_session_b + trade_side_user_id], eax
	mov	eax, [r13 + player_netid]
	mov	[A1 + trade_session_b + trade_side_netid], eax
	mov	A2, [r12 + PEER_recent_akhir]
	mov	A3, [r12 + PEER_recent_akhir + STR_panjang]
	call	t_buat
	mov	rax, [rsp + 32]
	mov	rcx, [rip + daftar]
	mov	[rax + SESI_lanjut], rcx
	mov	[rip + daftar], rax

	mov	A1, rbx
	mov	rax, r13
	call	mulai
	mov	A1, rbp
	mov	rax, r12
	call	mulai
9:	LEPAS	56
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR trade_start

LOKAL mulai
	RUANG	56
	PROLOG_SELESAI
	lea	r10, [rax + player_display_account_name]
	mov	[rsp + 32], r10
	mov	eax, [rax + player_netid]
	mov	[rsp + 40], rax
	lea	A2, [rip + v_mulai]
	lea	A3, [rsp + 32]
	or	A4d, -1
	call	b_var
	LEPAS	56
	ret
AKHIR mulai

FUNGSI trade_sync_status
	RUANG	88
	PROLOG_SELESAI
	lea	A2, [rsp + 32]
	call	cari_aktif
	jz	1f
	lea	A1, [rsp + 32]
	xor	A2d, A2d
	call	kirim_keadaan
1:	LEPAS	88
	ret
AKHIR trade_sync_status

FUNGSI trade_add_offer
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	88
	PROLOG_SELESAI
	movzx	eax, A3w
	mov	r12d, eax
	dec	eax
	cmp	eax, 199
	ja	9f
	shl	r12d, 16
	movzx	eax, A2w
	or	r12d, eax
	mov	rbx, A1
	movsx	A1d, A2w
	call	trade_is_tradeable
	test	al, al
	jz	9f
	mov	A1, rbx
	lea	A2, [rsp + 32]
	call	cari_aktif
	jz	9f
	mov	rax, [rbx + ENetPeer_data]
	mov	r8, [rax + player_slots]
	mov	r9, [rax + player_slots + VEC_akhir]
	mov	eax, r12d
	call	cari_slot
	cmp	r11, r9
	je	9f
	shr	eax, 16
	cmp	[r11 + slot_count], ax
	jl	9f
	mov	A1, [rsp + 32 + T_milik]
	add	A1, trade_side_offers
	mov	r8, [A1]
	mov	r9, [A1 + VEC_akhir]
	mov	eax, r12d
	call	cari_slot
	cmp	r11, r9
	jne	1f
	sub	r9, r8
	cmp	r9, 4 * slot_UKURAN
	jae	9f
	mov	A2d, slot_UKURAN
	call	t_ruang
	mov	r11, rax
1:	mov	[r11], r12d
	lea	A1, [rsp + 32]
	call	berubah
9:	LEPAS	88
	PULIH	r12
	PULIH	rbx
	ret
AKHIR trade_add_offer

FUNGSI trade_remove_offer
	SIMPAN	rbx
	RUANG	80
	PROLOG_SELESAI
	movzx	ebx, A2w
	lea	A2, [rsp + 32]
	call	cari_aktif
	jz	9f
	mov	rcx, [rsp + 32 + T_milik]
	mov	r8, [rcx + trade_side_offers]
	mov	r9, [rcx + trade_side_offers + VEC_akhir]
	mov	eax, ebx
	call	cari_slot
	cmp	r11, r9
	je	9f
	call	buang_slot
	mov	[rcx + trade_side_offers + VEC_akhir], r9
	lea	A1, [rsp + 32]
	call	berubah
9:	LEPAS	80
	PULIH	rbx
	ret
AKHIR trade_remove_offer

FUNGSI trade_accept
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	RUANG	136
	PROLOG_SELESAI
	mov	rbx, A1
	movzx	ebp, A2b
	lea	A2, [rsp + 32]
	call	cari_aktif
	jz	9f
	mov	r12, [rsp + 32 + T_milik]
	mov	r13, [rsp + 32 + T_lawan]
	test	ebp, ebp
	jnz	1f
	mov	byte ptr [r13 + SISI_yakin], 0
	jmp	2f
1:	lea	A3, [rsp + 80]
	lea	A4, [rsp + 104]
	pxor	xmm0, xmm0
	movups	[A3], xmm0
	movups	[A3 + 16], xmm0
	movups	[A3 + 32], xmm0
	mov	A1, [rbx + ENetPeer_data]
	lea	A2, [r12 + trade_side_offers]
	call	trade_plan_swap
	mov	[rsp + 80], eax
	mov	A1, [rsp + 104]
	PANGGIL	OPERATOR_DELETE
	cmp	byte ptr [rsp + 80], 0
	je	2f
	lea	A2, [rip + r_tidak_sah]
	mov	A1, [rsp + 32 + T_sesi]
	xor	A4d, A4d
	call	tutup
	jmp	9f
2:	mov	eax, ebp
	and	al, [r12 + SISI_setuju]
	mov	[rsp + 80], al
	mov	[r12 + SISI_setuju], bpl
	mov	byte ptr [r12 + SISI_yakin], 0
	lea	A1, [rsp + 32]
	xor	A2d, A2d
	call	kirim_keadaan
	test	bpl, [r13 + SISI_setuju]
	jz	9f
	mov	rbp, [rsp + 32 + T_partner]
	mov	A1, rbx
	mov	A2, [rbp + ENetPeer_data]
	lea	A3, [r12 + trade_side_offers]
	lea	A4, [r13 + trade_side_offers]
	call	minta_yakin
	cmp	byte ptr [rsp + 80], 0
	jne	9f
	mov	A1, rbp
	mov	A2, [rbx + ENetPeer_data]
	lea	A3, [r13 + trade_side_offers]
	lea	A4, [r12 + trade_side_offers]
	call	minta_yakin
9:	LEPAS	136
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR trade_accept

LOKAL tampilkan
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	RUANG_ACARA
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	pxor	xmm0, xmm0
	movups	[rsp + 32], xmm0
	movups	[rsp + 32 + ENetEvent_UKURAN - 16], xmm0
	mov	[rsp + 32 + ENetEvent_peer], A1
	lea	A1, [rsp + 32]
	PANGGIL	send_inventory_state
	mov	A1, rbx
	mov	A2, r12
	call	lepas_pakaian
	LEPAS	RUANG_ACARA
	PULIH	r12
	PULIH	rbx
	ret
AKHIR tampilkan

FUNGSI trade_confirm
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	RUANG	136
	PROLOG_SELESAI
	mov	rbx, A1
	lea	A2, [rsp + 32]
	call	cari_aktif
	jz	9f
	mov	rax, [rsp + 32 + T_milik]
	mov	rcx, [rsp + 32 + T_lawan]
	cmp	word ptr [rax + SISI_setuju], 1
	jne	9f
	cmp	byte ptr [rcx + SISI_setuju], 0
	je	9f
	mov	byte ptr [rax + SISI_yakin], 1
	cmp	byte ptr [rcx + SISI_yakin], 0
	jne	1f
	mov	rax, [rsp + 32 + T_partner]
	mov	rax, [rax + ENetPeer_data]
	add	rax, player_display_account_name
	mov	[rsp + 32], rax
	mov	A1, rbx
	lea	A2, [rip + r_menunggu]
	lea	A3, [rsp + 32]
	call	c_ucap
	jmp	9f

1:	mov	rbx, [rsp + 32 + T_sesi]
	mov	A1, rbx
	call	lepas
	mov	rax, [rsp + 32 + T_a]
	mov	r12, [rax + ENetPeer_data]
	mov	rax, [rsp + 32 + T_b]
	mov	r13, [rax + ENetPeer_data]
	lea	A4, [rsp + 80]
	pxor	xmm0, xmm0
	movups	[A4], xmm0
	movups	[A4 + 16], xmm0
	movups	[A4 + 32], xmm0
	mov	A1, r12
	lea	A2, [rbx + trade_session_a + trade_side_offers]
	lea	A3, [rbx + trade_session_b + trade_side_offers]
	call	trade_plan_swap
	mov	ebp, eax
	mov	A1, r13
	lea	A2, [rbx + trade_session_b + trade_side_offers]
	lea	A3, [rbx + trade_session_a + trade_side_offers]
	lea	A4, [rsp + 104]
	call	trade_plan_swap
	or	ebp, eax
	lea	A2, [rip + r_hilang]
	test	bpl, 1
	jnz	2f
	lea	A2, [rip + r_penuh]
	test	ebp, ebp
	jnz	2f

	lea	r10, [r12 + player_slots]
	lea	r11, [rsp + 80]
	call	tukar
	lea	r10, [r13 + player_slots]
	lea	r11, [rsp + 104]
	call	tukar
	mov	byte ptr [r12 + player_dirty], 1
	mov	byte ptr [r13 + player_dirty], 1
	LETAK	A1, autosave_dirty_state
	xor	A2d, A2d
	call	c_bersama
	mov	A1, [rsp + 32 + T_a]
	lea	A2, [rbx + trade_session_a + trade_side_offers]
	call	tampilkan
	mov	A1, [rsp + 32 + T_b]
	lea	A2, [rbx + trade_session_b + trade_side_offers]
	call	tampilkan
	lea	A2, [rip + r_selesai]
	lea	A4, [rip + r_suara_selesai]
	jmp	3f
2:	xor	A4d, A4d
3:	mov	A1, rbx
	call	tutup
	mov	A1, [rsp + 80]
	PANGGIL	OPERATOR_DELETE
	mov	A1, [rsp + 104]
	PANGGIL	OPERATOR_DELETE
9:	LEPAS	136
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR trade_confirm

LOKAL tukar
	PROLOG_SELESAI
	movups	xmm0, [r10]
	movups	xmm1, [r11]
	mov	rax, [r10 + VEC_ujung]
	mov	rcx, [r11 + VEC_ujung]
	movups	[r11], xmm0
	movups	[r10], xmm1
	mov	[r11 + VEC_ujung], rax
	mov	[r10 + VEC_ujung], rcx
	ret
AKHIR tukar

FUNGSI trade_cancel
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	48
	PROLOG_SELESAI
	mov	r12, [A1 + ENetPeer_data]
	mov	r13, A2
	mov	A1d, [r12 + player_user_id]
	call	cari_sesi
	test	rax, rax
	jz	9f
	mov	rbx, rax
	mov	A1, rax
	lea	A2, [rax + trade_session_a]
	mov	A3, r12
	call	sama_sisi
	je	1f
	mov	A1, rbx
	lea	A2, [rbx + trade_session_b]
	mov	A3, r12
	call	sama_sisi
	jne	9f
1:	lea	A2, [rip + r_sebab]
	cmp	qword ptr [r13 + STR_panjang], 0
	jne	2f
	lea	A2, [rip + r_dibatalkan]
	lea	r13, [r12 + player_display_account_name]
2:	mov	[rsp + 32], r13
	lea	A3, [rsp + 32]
	mov	A1, rbx
	xor	A4d, A4d
	call	tutup
9:	LEPAS	48
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR trade_cancel

VAR v_tutup
	V_TEKS	"OnForceTradeEnd"
V_SELESAI
VAR v_berubah
	V_TEKS	"OnTextOverlay"
	V_TEKS	"The deal has changed"
V_SELESAI
VAR v_dialog
	V_TEKS	"OnDialogRequest"
	V_STR	0
V_SELESAI
VAR v_mulai
	V_TEKS	"OnStartTrade"
	V_STR	0
	V_ANGKA	1
V_SELESAI
RESEP r_suara_berubah
	TEKS	"action|play_sfx\nfile|audio/tile_removed.wav\ndelayMS|0\n"
RESEP_SELESAI
RESEP r_suara_selesai
	TEKS	"action|play_sfx\nfile|audio/secret.wav\ndelayMS|0\n"
RESEP_SELESAI
RESEP r_batal
	TEKS	"`oTrade canceled.``"
RESEP_SELESAI
RESEP r_tidak_sah
	TEKS	"`oTrade canceled because an offered item is no longer valid.``"
RESEP_SELESAI
RESEP r_hilang
	TEKS	"`4Trade canceled: offered items are no longer available.``"
RESEP_SELESAI
RESEP r_penuh
	TEKS	"`4Trade canceled: insufficient backpack space or stack limit reached.``"
RESEP_SELESAI
RESEP r_selesai
	TEKS	"`2Trade completed!``"
RESEP_SELESAI
RESEP r_sudah
	TEKS	"`oOne of you is already trading.``"
RESEP_SELESAI
RESEP r_abai
	TEKS	"`6>> `4SYSTEM``: Sorry! This player is ignoring you.``"
RESEP_SELESAI
RESEP r_dibatalkan
	TEKS	"`o"
	TEKS_STR 0
	TEKS	" canceled the trade.``"
RESEP_SELESAI
RESEP r_sebab
	TEKS	"`o"
	TEKS_STR 0
	TEKS	"``"
RESEP_SELESAI
RESEP r_menunggu
	TEKS	"`oWaiting for "
	TEKS_STR 0
	TEKS	" to confirm the trade.``"
RESEP_SELESAI
RESEP r_tanpa
	TEKS	"Nothing"
RESEP_SELESAI
RESEP r_tawaran
	TEKS	", "
	ANGKA_I32 0
	TEKS	" `w"
	TEKS_SV	1
	TEKS	"``"
RESEP_SELESAI
RESEP r_yakin
	TEKS	"set_default_color|`o\nadd_label_with_icon|big|`wConfirm Trade``|left|18|\nadd_spacer|small|\nadd_textbox|`oTrading with "
	TEKS_BERSIH_STR 0
	TEKS	"``|left|\nadd_textbox|`4You give:`` "
	TEKS_BERSIH_STR 1
	TEKS	"|left|\nadd_textbox|`2You receive:`` "
	TEKS_BERSIH_STR 2
	TEKS	"|left|\nadd_spacer|small|\nend_dialog|trade_confirm|Cancel|Do The Trade!|\n"
RESEP_SELESAI
