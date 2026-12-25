#include "actions.inc"

#define NAMA 96
MASUK command_msg, 136, r12, r13, r14, r15
	call	d_argumen
	call	d_kata
	mov	r12, rcx
	mov	r13, r8
	lea	rcx, [rsp + NAMA]
	call	d_buat
	test	r13, r13
	jnz	1f
	KIRIM	.Lcara
	jmp	8f
1:	LETAK	rax, net_host
	mov	rax, [rax]
	mov	r8, [rax + ENetHost_peers]
	mov	r9, [rax + ENetHost_peerCount]
	xor	r14d, r14d
	xor	r15d, r15d
	xor	ebp, ebp
2:	dec	r9
	js	5f
	cmp	dword ptr [r8 + ENetPeer_state], CONNECTED
	jne	4f
	mov	r11, [r8 + ENetPeer_data]
	test	r11, r11
	jz	4f
	cmp	word ptr [r11 + player_logged_in], 1
	jne	4f
	mov	rdx, [r11 + player_account_name + STR_panjang]
	cmp	rdx, r13
	jb	4f
	mov	r11, [r11 + player_account_name]
	mov	rcx, r13
3:	movzx	eax, byte ptr [r11 + rcx - 1]
	movzx	r10d, byte ptr [r12 + rcx - 1]
	xor	r10d, eax
	jz	1f
	cmp	r10d, 32
	jne	4f
	or	eax, r10d
	sub	eax, 'a'
	cmp	eax, 26
	jae	4f
1:	dec	rcx
	jnz	3b
	cmp	rdx, r13
	cmove	r14, r8
	je	4f
	cmp	r13, 5
	jb	4f
	mov	r15, r8
	inc	ebp
4:	add	r8, ENetPeer_UKURAN
	jmp	2b

5:	mov	[T(0)], r13
	mov	[T(1)], r12
	test	r14, r14
	jnz	7f
	mov	r14, r15
	cmp	ebp, 1
	je	7f
	lea	A2, [rip + .Lbanyak]
	ja	6f
	xor	eax, eax
	cmp	r13, 5
	mov	ecx, .Lpetunjuk_ujung - .Lpetunjuk
	cmovb	eax, ecx
	mov	[T(2)], rax
	lea	rax, [rip + .Lpetunjuk]
	mov	[T(3)], rax
	lea	A2, [rip + .Ltidak_ada]
6:	call	d_kirim
	jmp	8f
7:	cmp	qword ptr [rsp + NAMA + STR_panjang], 0
	jne	1f
	mov	rax, [r14 + ENetPeer_data]
	add	rax, player_account_name
	mov	[T(2)], rax
	KIRIM	.Lada
	jmp	8f
1:	mov	A1, rbx
	mov	A2, r14
	lea	A3, [rsp + NAMA]
	PANGGIL	social_send_private_message
8:	HAPUS	NAMA
KELUAR command_msg, 136, r12, r13, r14, r15

PESAN .Lcara
	TEKS "action|log\nmsg|Usage: /msg <`$full or first part of a name``> <`$your message``> - This will send a private message to someone anywhere in the universe.  "
	TEKS "If you don't include a message, you can just see if he/she is online or not."
RESEP_SELESAI
KONSOL .Lbanyak
	TEKS "`6>> More than one player matches `$"
	TEKS_DARI 0
	TEKS "``. Please be more specific!``"
RESEP_SELESAI
PESAN .Ltidak_ada
	TEKS "action|log\nmsg|`6>> `"
	TEKS_DARI 0
	TEKS "` is not online right now"
	TEKS_DARI 2
	TEKS ".``"
RESEP_SELESAI
KONSOL .Lada
	TEKS "`6>> `$"
	TEKS_STR 2
	TEKS "`` is online!``"
RESEP_SELESAI
	.section TETAP
.Lpetunjuk:
	.ascii	" (you need to enter at least 5 letters if you meant a longer name!)"
.Lpetunjuk_ujung:
	.text
