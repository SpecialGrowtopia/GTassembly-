#include "actions.inc"

MASUK action_quit, 40
	mov	rax, [rbx + ENetEvent_peer]
	test	rax, rax
	jz	9f
	mov	rbp, [rax + ENetPeer_data]
	test	rbp, rbp
	jz	1f
	COBA	pergi, rbx, gagal
	mov	A1, [rbx + ENetEvent_peer]
	PANGGIL	online_forget
	mov	A1, rbp
	PANGGIL	player_destroy
	mov	A1, rbp
	PANGGIL	OPERATOR_DELETE
	mov	rax, [rbx + ENetEvent_peer]
	mov	qword ptr [rax + ENetPeer_data], 0
1:	mov	A1, [rbx + ENetEvent_peer]
	PANGGIL	enet_peer_reset
KELUAR action_quit, 40
CATAT_GAGAL gagal, "quit"

MASUK_LOKAL pergi, 40
	PAMIT
	JAGA_PEMAIN
	mov	A1, [rbx + ENetEvent_peer]
	KOSONG	A2
	PANGGIL	trade_cancel
	cmp	qword ptr [rbp + player_account_name + STR_panjang], 0
	je	9f
	lea	A2, [rip + .Lpamit]
	call	d_kabari_teman
KELUAR pergi, 40

KONSOL .Lpamit
	TEKS "`5>> Your friend `$"
	TEKS_STR 0
	TEKS "`` has logged off.``"
RESEP_SELESAI
