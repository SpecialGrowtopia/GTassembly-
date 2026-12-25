#include "actions.inc"

#define EVENT 40
#define RUANG_KICK 72
MASUK action_kick, RUANG_KICK
	test	rbx, rbx
	jz	9f
	xorps	xmm0, xmm0
	movups	[rsp + EVENT], xmm0
	movups	[rsp + EVENT + ENetEvent_UKURAN - 16], xmm0
	mov	[rsp + EVENT + ENetEvent_peer], rbx
	lea	A1, [rsp + EVENT]
	call	check_player
	test	rax, rax
	jz	1f
	cmp	dword ptr [rbx + ENetPeer_state], CONNECTED
	jne	1f
	lea	rax, [rsp + EVENT]
	COBA	simpan, rax, gagal
1:	mov	A1, rbx
	xor	A2d, A2d
	PANGGIL	enet_peer_disconnect_later
KELUAR action_kick, RUANG_KICK

MASUK_LOKAL simpan, 40
	PAMIT
	mov	rbp, [rbx + ENetEvent_peer]
	mov	A1, [rbp + ENetPeer_data]
	cmp	byte ptr [A1 + player_dirty], 0
	je	9f
	PANGGIL	player_save_all
KELUAR simpan, 40

MASUK_LOKAL gagal, 56
	mov	rax, [rbx + ENetEvent_peer]
	mov	rax, [rax + ENetPeer_data]
	add	rax, player_account_name
	mov	[T(0)], rax
	mov	rax, A2
	call	d_panjang
	mov	[T(1)], rdx
	mov	[T(2)], rax
	mov	A1d, 3
	lea	A2, [rip + .Lgagal]
	lea	A3, [T(0)]
	call	t_ucap
KELUAR gagal, 56
RESEP .Lgagal
	TEKS_STR 0
	TEKS " diputus tanpa sempat disimpan: "
	TEKS_DARI 1
RESEP_SELESAI
