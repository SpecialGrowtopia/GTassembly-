#include "actions.inc"

MASUK action_trade_started, 32, r12
	mov	r12, A2
	mov	rbp, [rbx + ENetEvent_peer]
	mov	rbp, [rbp + ENetPeer_data]
	mov	A1d, [rbp + player_user_id]
	PANGGIL	trade_is_trading
	test	al, al
	jz	1f
	mov	A1, [rbx + ENetEvent_peer]
	PANGGIL	trade_sync_status
	jmp	9f
1:	ISIAN	r12, "netid"
	call	d_nomor_chat
	jne	9f
	cmp	dword ptr [rbp + player_netid], 0
	je	9f
	call	d_cari
	jz	9f
	mov	A2, rax
	mov	A1, [rbx + ENetEvent_peer]
	PANGGIL	trade_start
KELUAR action_trade_started, 32, r12
