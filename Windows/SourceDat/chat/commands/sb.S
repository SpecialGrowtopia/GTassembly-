#include "actions.inc"

#define PESANKU 56
MASUK command_sb, 96, r12
	BOLEH_ARGUMEN "sb"
	jz	9f
	mov	rbp, [rbx + ENetEvent_peer]
	mov	rbp, [rbp + ENetPeer_data]
	lea	rcx, [rsp + PESANKU]
	mov	r8d, 256
	call	d_bersih
	LETAK	rax, net_host
	mov	rax, [rax]
	mov	rax, [rax + ENetHost_connectedPeers]
	mov	[T(0)], rax
	imul	r12, rax, 30
	mov	[T(1)], r12
	mov	rax, [rbp + player_gems]
	mov	[T(2)], rax
	lea	A2, [rip + .Lcara]
	cmp	qword ptr [rsp + PESANKU + STR_panjang], 0
	je	1f
	lea	A2, [rip + .Lkurang]
	cmp	rax, r12
	jl	1f
	JATAH	J_BROADCAST
	jz	2f
	sub	[rbp + player_gems], r12
	mov	byte ptr [rbp + player_dirty], 1
	mov	A1, rbx
	PANGGIL	send_set_bux
	mov	A1, rbx
	lea	A2, [rsp + PESANKU]
	call	super_broadcast
	jmp	2f
1:	call	d_kirim
2:	HAPUS	PESANKU
KELUAR command_sb, 96, r12

MASUK super_broadcast, 72
	mov	[T(3)], A2
	mov	A1, [rbx + ENetEvent_peer]
	mov	rbp, [A1 + ENetPeer_data]
	PANGGIL	duct_tape_muffle
	lea	rax, [rbp + player_display_account_name]
	mov	[T(0)], rax
	mov	rax, [rbp + player_dunia]
	mov	[T(2)], rax
	xor	eax, eax
	cmp	[rbp + player_netid], eax
	cmovne	rax, [rbp + player_dunia + STR_panjang]
	mov	[T(1)], rax
	lea	A2, [rip + .Lsiaran]
	call	d_semua
	lea	A2, [rip + .Lbunyi]
	call	d_semua
KELUAR super_broadcast, 72

PESAN .Lcara
	TEKS "action|log\nmsg|`5msg|>> This lets you send a message to "
	ANGKA_I64 0
	TEKS "`` random users online and make an annoying beep noise.  Costs `$"
	ANGKA_I64 1
	TEKS " Gems`` to use. Example:`` `w/sb Hey guys, come to my world!"
RESEP_SELESAI
KONSOL .Lkurang
	TEKS "`6>> You need `$"
	ANGKA_I64 1
	TEKS " Gems`` to send that, you have `$"
	ANGKA_I64 2
	TEKS "``.``"
RESEP_SELESAI
KONSOL .Lsiaran
	TEKS "CP:0_PL:0_OID:_CT:[SB]_ `5** from ("
	TEKS_STR 0
	TEKS "```5) in [```$"
	TEKS_DARI 1
	TEKS "```5] ** : ```$"
	TEKS_STR 3
	TEKS "``"
RESEP_SELESAI
PESAN .Lbunyi
	TEKS "action|play_sfx\nfile|audio/beep.wav\ndelayMS|0"
RESEP_SELESAI
