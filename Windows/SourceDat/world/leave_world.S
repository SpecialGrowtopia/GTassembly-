#include "actions.inc"

#define TEKS_ID 88
MASUK QUIT_TO_EXIT, 120, r12, r13
	mov	rbp, [rbx + ENetEvent_peer]
	mov	rbp, [rbp + ENetPeer_data]
	movzx	r13d, A3b
	cmp	dword ptr [rbp + player_netid], 0
	je	9f
	mov	A1, [rbx + ENetEvent_peer]
	KOSONG	A2
	PANGGIL	trade_cancel
	mov	r12, [rbp + player_current_world]
	test	r12, r12
	jz	9f
	mov	A1, r12
	mov	A2d, [rbp + player_user_id]
	PANGGIL	world_has_pending_offer
	test	al, al
	jz	1f
	mov	A1, r12
	mov	A2d, [rbp + player_user_id]
	PANGGIL	world_remove_access_offers
	mov	byte ptr [r12 + world_dirty], 1
1:	mov	eax, [rbp + player_netid]
	mov	[T(0)], eax
	mov	eax, [rbp + player_user_id]
	mov	[T(1)], eax
	lea	A1, [rsp + TEKS_ID]
	lea	A2, [rip + .Lnetid]
	lea	A3, [T(0)]
	call	t_susun_baru
	mov	rax, [rsp + TEKS_ID + STR_panjang]
	mov	[T(2)], rax
	lea	A1, [rsp + TEKS_ID]
	lea	A2, [rip + .Lpid]
	lea	A3, [T(0)]
	call	t_susun
	mov	rax, [rsp + TEKS_ID]
	mov	rdx, [T(2)]
	mov	[T(3)], rax
	add	rax, rdx
	mov	[T(5)], rax
	mov	rax, [rsp + TEKS_ID + STR_panjang]
	sub	rax, rdx
	mov	[T(4)], rax
	mov	A1, [rbx + ENetEvent_peer]
	PANGGIL	online_leave_world
	lea	rax, [rbp + player_display_account_name]
	mov	[T(0)], rax
	mov	dword ptr [T(6)], 0
	mov	A1, r12
	lea	A2, [rip + hitung]
	lea	A3, [T(0)]
	call	d_tiap
	mov	A1, r12
	lea	A2, [rip + pamit]
	lea	A3, [T(0)]
	call	d_tiap
	HAPUS	TEKS_ID
	mov	A1, r12
	PANGGIL	close_world
	mov	eax, 'w'
	call	d_beri_warna
	test	r13d, r13d
	jnz	9f
	mov	A1, rbx
	PANGGIL	send_request_world_select_menu
KELUAR QUIT_TO_EXIT, 120, r12, r13

LOKAL hitung
	PROLOG_SELESAI
	mov	rax, [A1 + ENetPeer_data]
	mov	eax, [rax + player_user_id]
	cmp	eax, [A2 + 8]
	je	1f
	inc	dword ptr [A2 + 48]
1:	ret
AKHIR hitung
MASUK_LOKAL pamit, 40
	mov	rbp, A2
	mov	rax, [rbx + ENetPeer_data]
	mov	eax, [rax + player_user_id]
	cmp	eax, [rbp + 8]
	je	9f
	KIRIM_DENGAN rbx, .Lpergi, rbp
	KIRIM_DENGAN rbx, .Lhapus, rbp
KELUAR pamit, 40

RESEP .Lnetid
	TEKS "netID|"
	ANGKA_I32 0
	TEKS "\n"
RESEP_SELESAI
RESEP .Lpid
	TEKS "pId|"
	ANGKA_I32 1
	TEKS "\n"
RESEP_SELESAI
KONSOL .Lpergi
	TEKS "`5<"
	TEKS_STR 0
	TEKS " left, `w"
	ANGKA_I32 6
	TEKS "`` others here>``"
RESEP_SELESAI
DAFTAR .Lhapus
	ARG_TETAP "OnRemove"
	ARG_SV 2
	ARG_SV 4
RESEP_SELESAI
