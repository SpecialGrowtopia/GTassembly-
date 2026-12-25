#include "actions.inc"

#define ATUR net_settings_now
#define STATS_REPORT net_stats_report
#define RANGE_COMPRESS net_range_encoder_compress
	.data
	.globl	ATUR
	.p2align 5
ATUR:
	.long	50, 10, 20, 1, 0, 0, 0, 1, 0, 0
	.section .bss, "bw"
	.p2align 5
hitungan:	.zero	net_stats_table_UKURAN
gerak_awal:	.zero	8
gerak_banyak:	.zero	8
antrean:	.zero	24
lebar:		.zero	24
dilaporkan:	.zero	4
pernah_lapor:	.zero	1
dilayani:	.zero	1
	.text

FUNGSI net_packet_destroy
	PROLOG_SELESAI
	mov	A1, [A1]
	jmp	a_lepas
AKHIR net_packet_destroy
SAMA_DENGAN net_packet_destroy_base, net_packet_destroy

FUNGSI a_lepas
	PROLOG_SELESAI
	test	A1, A1
	jz	1f
	dec	qword ptr [A1 + PAKET_referenceCount]
	jnz	1f
	LOMPAT	enet_packet_destroy
1:	ret
AKHIR a_lepas

FUNGSI net_packet_send
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, [A1]
	xor	eax, eax
	test	rbx, rbx
	jz	9f
	mov	A1, A2
	movzx	A2d, A3b
	mov	A3, rbx
	PANGGIL	enet_peer_send
	neg	eax
	sbb	eax, eax
	inc	eax
	jz	9f
	mov	rcx, [rbx + PAKET_dataLength]
	mov	r8, [rbx + PAKET_data]
	lea	r9, [rip + hitungan + net_stats_table_message]
	xor	edx, edx
	test	rcx, rcx
	jz	2f
	mov	dl, [r8]
	cmp	edx, 4
	jb	2f
	mov	edx, 0
	jne	2f
	cmp	rcx, 4
	jbe	2f
	mov	dl, [r8 + move_packet_type]
	sub	r9, net_stats_table_message
2:	shl	edx, 4
	inc	qword ptr [r9 + rdx]
	add	[r9 + rdx + 8], rcx
9:	LEPAS	32
	PULIH	rbx
	ret
AKHIR net_packet_send

FUNGSI a_kirim
	SIMPAN	rbx
	RUANG	48
	PROLOG_SELESAI
	mov	rbx, A2
	test	rbx, rbx
	jz	1f
	inc	qword ptr [rbx + PAKET_referenceCount]
	mov	[rsp + 32], rbx
	mov	A2, A1
	lea	A1, [rsp + 32]
	xor	A3d, A3d
	call	net_packet_send
1:	mov	A1, rbx
	LEPAS	48
	PULIH	rbx
	jmp	a_lepas
AKHIR a_kirim

FUNGSI a_siar
	SIMPAN	rbx
	RUANG	48
	PROLOG_SELESAI
	xor	eax, eax
	mov	rbx, A2
	test	rbx, rbx
	jz	1f
	inc	qword ptr [rbx + PAKET_referenceCount]
	mov	[rsp + 32], rbx
	lea	A2, [rsp + 32]
	call	net_broadcast_world
	mov	[rsp + 40], rax
	mov	A1, rbx
	call	a_lepas
	mov	rax, [rsp + 40]
1:	LEPAS	48
	PULIH	rbx
	ret
AKHIR a_siar

FUNGSI net_make_packet_2
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	rcx, [rdx]
	mov	rdx, [rdx + 8]
.Lcipta:
	PANGGIL	enet_packet_create
.Lbungkus:
	mov	[rbx], rax
	test	rax, rax
	jz	1f
	inc	qword ptr [rax + PAKET_referenceCount]
1:	mov	rax, rbx
	LEPAS	32
	PULIH	rbx
	ret
AKHIR net_make_packet_2

FUNGSI net_make_static_packet
	PROLOG_SELESAI
	mov	r8d, 5
	jmp	net_make_packet_2
AKHIR net_make_static_packet

FUNGSI net_make_packet
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	A1, A2
	mov	A2d, A3d
	call	a_paket
	jmp	.Lbungkus
AKHIR net_make_packet

FUNGSI net_make_message
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	A1, A2
	call	a_paket_pesan
	jmp	.Lbungkus
AKHIR net_make_message

FUNGSI a_paket
	SIMPAN	rbx
	RUANG	48
	PROLOG_SELESAI
	mov	rbx, A1
	mov	A3d, A2d
	mov	A2d, move_packet_UKURAN
	xor	A1d, A1d
	PANGGIL	enet_packet_create
	test	rax, rax
	jz	1f
	mov	[rsp + 32], rax
	mov	A1, [rax + PAKET_data]
	mov	A2, rbx
	call	write_state
	mov	rax, [rsp + 32]
1:	LEPAS	48
	PULIH	rbx
	ret
AKHIR a_paket

FUNGSI a_paket_kepala
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	call	a_paket
	test	rax, rax
	jz	1f
	test	byte ptr [rbx + move_packet_state], 8
	jnz	2f
	cmp	dword ptr [rbx + move_packet_size], 1
	jbe	1f
2:	mov	rcx, [rax + PAKET_data]
	mov	dword ptr [rcx + move_packet_size], 0
1:	LEPAS	32
	PULIH	rbx
	ret
AKHIR a_paket_kepala

FUNGSI a_paket_pesan
	SIMPAN	rbx
	RUANG	48
	PROLOG_SELESAI
	mov	rbx, A1
	mov	A2, [A1 + text_packet_message + STR_panjang]
	add	A2, 5
	xor	A1d, A1d
	mov	A3d, 1
	PANGGIL	enet_packet_create
	test	rax, rax
	jz	1f
	mov	[rsp + 32], rax
	mov	A1, [rax + PAKET_data]
	mov	A2, rbx
	call	a_tulis_pesan
	mov	rax, [rsp + 32]
1:	LEPAS	48
	PULIH	rbx
	ret
AKHIR a_paket_pesan

FUNGSI a_variant_list
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	RUANG	48
	PROLOG_SELESAI
	mov	rbx, A1
	mov	rbp, A2
	mov	[rsp + 32], A3d
	mov	[rsp + 36], A4d
	cmp	rbp, 8
	ja	2f
1:	mov	A1, rbx
	mov	A2, rbp
	call	variant_list_size
	mov	r12, rax
	lea	A2, [rax + move_packet_UKURAN]
	xor	A1d, A1d
	mov	A3d, 1
	PANGGIL	enet_packet_create
	test	rax, rax
	jz	3f
	mov	[rsp + 40], rax
	mov	A1, [rax + PAKET_data]
	mov	A2d, 1
	mov	A3d, [rsp + 32]
	call	a_kepala
	mov	eax, [rsp + 36]
	mov	[A1 + move_packet_delay], eax
	mov	[A1 + move_packet_size], r12d
	add	A1, move_packet_UKURAN
	mov	A2, rbx
	mov	A3, rbp
	call	variant_list_write
	mov	rax, [rsp + 40]
3:	INGAT
	LEPAS	48
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
	LANJUT
2:	mov	[rsp + 40], rbp
	lea	A1, [rip + resep_kelebihan]
	lea	A2, [rsp + 40]
	call	a_cetak
	mov	ebp, 8
	jmp	1b
AKHIR a_variant_list

RESEP resep_kelebihan
	TEKS	"varlist kelebihan argumen: "
	ANGKA_I64 0
	TEKS	" dari maksimal 8"
RESEP_SELESAI

FUNGSI net_broadcast_world
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	RUANG	120
	PROLOG_SELESAI
	mov	rbx, A2
	mov	rbp, A3
	movzx	r12d, A4b
	xor	r13d, r13d
	mov	rax, [A1]
	mov	r8, [A1 + STR_panjang]
	lea	A1, [rsp + 48]
	ARG_SV2	r8, rax, 32
	PANGGIL	online_member_cursor_init
1:	lea	A1, [rsp + 48]
	PANGGIL	online_member_cursor_next
	test	rax, rax
	jz	2f
	cmp	rax, rbp
	je	1b
	mov	A1, rbx
	mov	A2, rax
	mov	A3d, r12d
	call	net_packet_send
	add	r13, rax
	jmp	1b
2:	lea	A1, [rsp + 48]
	call	t_hapus
	mov	rax, r13
	LEPAS	120
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR net_broadcast_world

FUNGSI net_broadcast_variant_list
	SIMPAN	rbx
	SIMPAN	rbp
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	rbp, [rsp + 40 + 16 + 40]
	mov	rcx, [rdx]
	mov	rdx, [rdx + 8]
	call	a_variant_list
	mov	A1, rbx
	mov	A2, rax
	mov	A3, rbp
	xor	A4d, A4d
	LEPAS	40
	PULIH	rbp
	PULIH	rbx
	jmp	a_siar
AKHIR net_broadcast_variant_list

FUNGSI net_broadcast_all
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	32
	PROLOG_SELESAI
	mov	r13, A1
	mov	r14, A2
	xor	r12d, r12d
	LETAK	rax, net_host
	mov	rax, [rax]
	mov	rbx, [rax + HOST_peers]
	mov	rbp, [rax + HOST_peerCount]
	jmp	2f
1:	cmp	dword ptr [rbx + PEER_state], PEER_TERSAMBUNG
	jne	3f
	cmp	rbx, r14
	je	3f
	mov	A1, r13
	mov	A2, rbx
	xor	A3d, A3d
	call	net_packet_send
	add	r12, rax
3:	add	rbx, PEER_UKURAN
2:	sub	rbp, 1
	jae	1b
	mov	rax, r12
	LEPAS	32
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR net_broadcast_all

#define SKIP 0
#define HOLD 1
#define LIGHT 2
#define FULL 3
#define DETAK 1000
#define TENANG 250
#define MENDESAK 20

LOKAL berubah
	PROLOG_SELESAI
	movups	xmm0, [r10 + move_packet_uid]
	movups	xmm1, [r11 + move_packet_uid]
	movaps	xmm2, xmm0
	cmpneqps xmm0, xmm1
	pcmpeqd	xmm2, xmm1
	movmskps ecx, xmm0
	movmskps eax, xmm2
	and	ecx, 4
	xor	eax, 15
	and	eax, 11
	or	eax, ecx
	movups	xmm0, [r10 + move_packet_unknown]
	movups	xmm1, [r11 + move_packet_unknown]
	cmpneqps xmm0, xmm1
	movmskps ecx, xmm0
	and	ecx, 7
	or	eax, ecx
	movq	xmm0, qword ptr [r10 + move_packet_speed]
	movhps	xmm0, [r11 + move_packet_speed]
	xorps	xmm1, xmm1
	movaps	xmm2, xmm1
	cmpltps	xmm1, xmm0
	cmpltps	xmm0, xmm2
	movmskps ecx, xmm1
	movmskps edx, xmm0
	shl	ecx, 4
	or	ecx, edx
	mov	edx, ecx
	shr	edx, 2
	xor	ecx, edx
	and	ecx, 0x33
	or	eax, ecx
	mov	ecx, [r10 + move_packet_type]
	xor	ecx, [r11 + move_packet_type]
	or	eax, ecx
	ret
AKHIR berubah

FUNGSI net_move_gate_commit
	PROLOG_SELESAI
	mov	r10, A1
	mov	r11, A2
	movzx	eax, A4b
	jmp	.Lsahkan
.Lpenuh:
	mov	eax, 1
.Lsahkan:
	SALIN60	r10, r11
	mov	[r10 + net_move_gate_sent_at], r8d
	mov	word ptr [r10 + net_move_gate_started], 1
	cmp	eax, 1
	setb	[r10 + net_move_gate_light]
	sbb	eax, eax
	add	eax, FULL
	ret
AKHIR net_move_gate_commit

FUNGSI net_move_gate_offer
	PROLOG_SELESAI
	mov	r10, A1
	mov	r11, A2
	cmp	byte ptr [r10 + net_move_gate_started], 0
	je	.Lpenuh
	cmp	dword ptr [r9 + net_move_rules_interval], 0
	je	.Lpenuh
	call	berubah
	mov	ecx, r8d
	sub	ecx, [r10 + net_move_gate_sent_at]
	test	eax, eax
	jnz	1f
	movups	xmm0, [r10 + move_packet_pos]
	movups	xmm1, [r11 + move_packet_pos]
	cmpeqps	xmm0, xmm1
	movmskps edx, xmm0
	cmp	edx, 15
	jne	1f
	test	dword ptr [r11 + move_packet_state], ~0x30
	jnz	1f
	cmp	ecx, DETAK
	jae	1f
	mov	byte ptr [r10 + net_move_gate_held], al
	ret
1:	cmp	ecx, [r9 + net_move_rules_interval]
	jae	.Lsahkan
	test	eax, eax
	jz	3f
	mov	edx, r8d
	sub	edx, [r10 + net_move_gate_window]
	cmp	edx, 1000
	jb	2f
	mov	[r10 + net_move_gate_window], r8d
	mov	dword ptr [r10 + net_move_gate_urgent], 0
2:	cmp	dword ptr [r10 + net_move_gate_urgent], MENDESAK
	jae	3f
	inc	dword ptr [r10 + net_move_gate_urgent]
	jmp	.Lpenuh
3:	add	r10, net_move_gate_pending
	SALIN60	r10, r11
	mov	eax, HOLD
	mov	[r10 + net_move_gate_held - net_move_gate_pending], al
	ret
AKHIR net_move_gate_offer

FUNGSI net_move_gate_poll
	PROLOG_SELESAI
	mov	r10, A1
	mov	r9, A3
	mov	r8d, A2d
	mov	ecx, r8d
	sub	ecx, [r10 + net_move_gate_sent_at]
	cmp	byte ptr [r10 + net_move_gate_held], 0
	je	1f
	mov	eax, HOLD
	cmp	ecx, [r9 + net_move_rules_interval]
	jb	2f
	lea	r11, [r10 + net_move_gate_pending]
	call	berubah
	jmp	.Lsahkan
1:	xor	eax, eax
	cmp	[r9 + net_move_rules_settle], al
	je	2f
	cmp	[r10 + net_move_gate_light], al
	je	2f
	cmp	ecx, TENANG
	jb	2f
	mov	r11, r10
	jmp	.Lpenuh
2:	ret
AKHIR net_move_gate_poll

FUNGSI net_move_gate_wait
	PROLOG_SELESAI
	mov	eax, [A3 + net_move_rules_interval]
	cmp	byte ptr [A1 + net_move_gate_held], 0
	jne	1f
	mov	eax, TENANG
	mov	r9b, [A3 + net_move_rules_settle]
	and	r9b, [A1 + net_move_gate_light]
	jnz	1f
	or	eax, -1
1:	cmp	eax, -1
	je	2f
	sub	A2d, [A1 + net_move_gate_sent_at]
	sub	eax, A2d
	mov	A2d, 0
	cmovb	eax, A2d
2:	ret
AKHIR net_move_gate_wait

LOKAL nomor_slot
	PROLOG_SELESAI
	mov	rax, A1
	mov	rdx, [A1 + PEER_host]
	sub	rax, [rdx + HOST_peers]
	xor	edx, edx
	mov	ecx, PEER_UKURAN
	div	rcx
	ret
AKHIR nomor_slot

LOKAL isi_mover
	SIMPAN	rbx
	SIMPAN	rdi
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	[rbx + mover_connectID], A2d
	mov	r9, A3
	xor	eax, eax
	mov	dl, [rbx + mover_queued]
	lea	rdi, [rbx + mover_gate]
	mov	ecx, (mover_UKURAN - mover_gate) / 4
	rep	stosd
	mov	[rbx + mover_queued], dl
	mov	dword ptr [rbx + mover_budget], 0x451c4000
	mov	[rbx + mover_netid], eax
	mov	[rbx + mover_world + STR_panjang], rax
	mov	rcx, [rbx + mover_world]
	mov	[rcx], al
	test	r9, r9
	jz	1f
	mov	eax, [r9 + player_netid]
	mov	[rbx + mover_netid], eax
	lea	A1, [rbx + mover_world]
	lea	A2, [r9 + player_world_terakhir]
	PANGGIL	STRING_ASSIGN
1:	LEPAS	40
	PULIH	rdi
	PULIH	rbx
	ret
AKHIR isi_mover

LOKAL mover_milik
	SIMPAN	rbx
	SIMPAN	rbp
	RUANG	40
	PROLOG_SELESAI
	mov	rbp, A1
	xor	ebx, ebx
	cmp	[A1 + PEER_data], rbx
	je	1f
	call	nomor_slot
	cmp	rax, [rip + gerak_banyak]
	jae	1f
	imul	rbx, rax, mover_UKURAN
	add	rbx, [rip + gerak_awal]
	mov	r8, [rbp + PEER_data]
	mov	eax, [rbp + PEER_connectID]
	cmp	eax, [rbx + mover_connectID]
	jne	2f
	mov	eax, [r8 + player_netid]
	cmp	eax, [rbx + mover_netid]
	jne	2f
	lea	A1, [rbx + mover_world]
	lea	A2, [r8 + player_world_terakhir]
	call	a_sama
	je	1f
2:	mov	A1, rbx
	mov	A2d, [rbp + PEER_connectID]
	mov	A3, [rbp + PEER_data]
	call	isi_mover
1:	mov	rax, rbx
	LEPAS	40
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR mover_milik

LOKAL aturan
	PROLOG_SELESAI
	xor	eax, eax
	xor	edx, edx
	mov	ecx, [rip + ATUR + net_settings_move_per_second]
	test	ecx, ecx
	jz	1f
	mov	eax, 1000
	div	ecx
1:	movzx	edx, byte ptr [rip + ATUR + net_settings_move_unreliable]
	or	edx, [rip + ATUR + net_settings_move_radius]
	jz	1f
	bts	rax, 32
1:	ret
AKHIR aturan

LOKAL siar_gerak
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	128
	PROLOG_SELESAI
	mov	rbx, A1
	mov	rbp, A2
	mov	[rsp + 120], A3d
	xor	r13d, r13d
	mov	A2d, 1
	test	A3d, A3d
	jnz	1f
	cmp	byte ptr [rip + ATUR + net_settings_move_unreliable], 0
	je	1f
	mov	r13d, [rip + ATUR + net_settings_move_channel]
	xor	A2d, A2d
1:	mov	A1, rbp
	call	a_paket_kepala
	mov	[rsp + 112], rax
	xor	r12d, r12d
	cmp	byte ptr [rip + ATUR + net_settings_move_echo], 0
	cmove	r12, rbx
	mov	rbx, [rbx + PEER_data]
	add	rbx, player_world_terakhir
	cmp	dword ptr [rsp + 120], 0
	jne	9f
	cmp	dword ptr [rip + ATUR + net_settings_move_radius], 0
	je	9f
	test	rax, rax
	jz	9f
	inc	qword ptr [rax + PAKET_referenceCount]
	mov	rax, [rbx]
	mov	r8, [rbx + STR_panjang]
	lea	A1, [rsp + 48]
	ARG_SV2	r8, rax, 32
	PANGGIL	online_member_cursor_init
2:	lea	A1, [rsp + 48]
	PANGGIL	online_member_cursor_next
	mov	r14, rax
	test	rax, rax
	jz	3f
	cmp	rax, r12
	je	2b
	mov	rax, [rax + PEER_data]
	movss	xmm0, dword ptr [rax + player_pos]
	movss	xmm1, dword ptr [rax + player_pos + 4]
	subss	xmm0, dword ptr [rbp + move_packet_pos]
	subss	xmm1, dword ptr [rbp + move_packet_pos + 4]
	PANGGIL	hypotf
	mov	eax, [rip + ATUR + net_settings_move_radius]
	cvtsi2ss xmm1, rax
	comiss	xmm1, xmm0
	jb	2b
	lea	A1, [rsp + 112]
	mov	A2, r14
	mov	A3d, r13d
	call	net_packet_send
	jmp	2b
3:	lea	A1, [rsp + 48]
	call	t_hapus
	mov	A1, [rsp + 112]
	call	a_lepas
	jmp	8f
9:	mov	A1, rbx
	mov	A2, [rsp + 112]
	mov	A3, r12
	mov	A4d, r13d
	call	a_siar
8:	LEPAS	128
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR siar_gerak

LOKAL susulkan
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	56
	PROLOG_SELESAI
	or	dword ptr [rsp + 52], -1
	mov	r12, [rip + antrean]
	cmp	r12, [rip + antrean + VEC_akhir]
	je	9f
	mov	r15, [A1 + HOST_peers]
	mov	[rsp + 48], A2d
	mov	[rsp + 40], r12
	call	aturan
	mov	[rsp + 32], rax
1:	mov	r14, [r12]
	imul	rbx, r14, mover_UKURAN
	add	rbx, [rip + gerak_awal]
	imul	rbp, r14, PEER_UKURAN
	add	rbp, r15
	cmp	dword ptr [rbp + PEER_state], PEER_TERSAMBUNG
	jne	7f
	mov	eax, [rbp + PEER_connectID]
	cmp	eax, [rbx + mover_connectID]
	jne	7f
	mov	rdx, [rbp + PEER_data]
	test	rdx, rdx
	jz	7f
	mov	eax, [rdx + player_netid]
	test	eax, eax
	jz	7f
	cmp	eax, [rbx + mover_netid]
	jne	7f
	lea	A1, [rdx + player_world_terakhir]
	lea	A2, [rbx + mover_world]
	call	a_sama
	jne	7f
	lea	r13, [rbx + mover_gate]
	mov	A1, r13
	mov	A2d, [rsp + 48]
	lea	A3, [rsp + 32]
	call	net_move_gate_poll
	sub	eax, LIGHT
	jb	2f
	mov	A1, rbp
	mov	A2, r13
	mov	A3d, eax
	call	siar_gerak
2:	mov	A1, r13
	mov	A2d, [rsp + 48]
	lea	A3, [rsp + 32]
	call	net_move_gate_wait
	cmp	eax, -1
	je	7f
	cmp	eax, [rsp + 52]
	jae	3f
	mov	[rsp + 52], eax
3:	mov	rax, [rsp + 40]
	mov	[rax], r14
	add	qword ptr [rsp + 40], 8
	jmp	8f
7:	mov	byte ptr [rbx + mover_queued], 0
8:	add	r12, 8
	cmp	r12, [rip + antrean + VEC_akhir]
	jne	1b
	mov	rax, [rsp + 40]
	mov	[rip + antrean + VEC_akhir], rax
9:	mov	eax, [rsp + 52]
	LEPAS	56
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR susulkan

FUNGSI net_relay_movement
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	RUANG	56
	PROLOG_SELESAI
	mov	rbp, A1
	mov	r12, A2
	cmp	byte ptr [rip + dilayani], 0
	je	8f
	call	mover_milik
	test	rax, rax
	jz	8f
	mov	rbx, rax
	call	aturan
	mov	[rsp + 32], rax
	PANGGIL	enet_time_get
	mov	r13d, eax
	lea	A1, [rbx + mover_gate]
	mov	A2, r12
	mov	A3d, eax
	lea	A4, [rsp + 32]
	call	net_move_gate_offer
	sub	eax, LIGHT
	jb	1f
	mov	A1, rbp
	mov	A2, r12
	mov	A3d, eax
	call	siar_gerak
1:	cmp	byte ptr [rbx + mover_queued], 0
	jne	9f
	lea	A1, [rbx + mover_gate]
	mov	A2d, r13d
	lea	A3, [rsp + 32]
	call	net_move_gate_wait
	inc	eax
	jz	9f
	mov	byte ptr [rbx + mover_queued], 1
	lea	A1, [rip + antrean]
	mov	A2d, 8
	call	t_ruang
	mov	rbx, rax
	mov	A1, rbp
	call	nomor_slot
	mov	[rbx], rax
	jmp	9f
8:	mov	A1, rbp
	mov	A2, r12
	mov	A3d, 1
	call	siar_gerak
9:	LEPAS	56
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR net_relay_movement

FUNGSI net_move_budget_take
	PROLOG_SELESAI
.Ljatah:
	mov	eax, 60000
	cmp	r8d, eax
	cmova	r8d, eax
	cvtsi2ss xmm0, r8d
	mulss	xmm0, dword ptr [rip + per_ms]
	addss	xmm0, dword ptr [A1]
	minss	xmm0, dword ptr [rip + paling_banyak]
	movss	dword ptr [A1], xmm0
	xor	eax, eax
	comiss	xmm1, xmm0
	ja	1f
	subss	xmm0, xmm1
	movss	dword ptr [A1], xmm0
	inc	eax
1:	ret
AKHIR net_move_budget_take

RESEP tetapan_jatah
	.p2align 2
per_ms:	.float	2.5
paling_banyak:
	.float	2500.0
	.text

LOKAL ada_jalan
	RUANG	72
	PROLOG_SELESAI
	mov	[rsp + 56], A2d
	PANGGIL	collision_tile_of
	mov	A1, [rbx + player_current_world]
	mov	A2, rbx
	mov	A3d, eax
	mov	A4d, r15d
	mov	eax, [rsp + 56]
	ARG5	eax
	ARG6	0
	PANGGIL	collision_connected
	LEPAS	72
	ret
AKHIR ada_jalan

#define J_CETAK 32
#define J_ASAL 104
#define J_JARAK 112
#define J_LAMA 116
#define J_CUKUP 120

FUNGSI net_accept_movement
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	136
	PROLOG_SELESAI
	mov	r12, A1
	mov	r13, A2
	mov	rbx, [A1 + PEER_data]
	call	mover_milik
	mov	rbp, rax
	test	rax, rax
	jz	.Lboleh
	cmp	qword ptr [rbx + player_current_world], 0
	je	.Lboleh
	PANGGIL	enet_time_get
	cmp	eax, 1
	adc	eax, 0
	mov	r14d, eax
	mov	ecx, [rbp + mover_moved_at]
	test	ecx, ecx
	jnz	1f
	mov	[rbp + mover_entered_at], eax
	mov	ecx, eax
1:	mov	[rbp + mover_moved_at], eax
	sub	eax, ecx
	mov	[rsp + J_LAMA], eax
	mov	rax, [rbx + player_pos]
	mov	[rsp + J_ASAL], rax
	mov	A1, r13
	PANGGIL	collision_tile_of
	mov	r15d, eax
	movss	xmm0, dword ptr [r13]
	movss	xmm1, dword ptr [r13 + 4]
	subss	xmm0, dword ptr [rsp + J_ASAL]
	subss	xmm1, dword ptr [rsp + J_ASAL + 4]
	PANGGIL	hypotf
	movss	dword ptr [rsp + J_JARAK], xmm0
	movaps	xmm1, xmm0
	lea	A1, [rbp + mover_budget]
	mov	r8d, [rsp + J_LAMA]
	call	.Ljatah
	mov	[rsp + J_CUKUP], eax
	test	eax, eax
	jz	1f
	lea	A1, [rsp + J_ASAL]
	mov	A2d, 6000
	call	ada_jalan
	test	al, al
	jnz	.Lboleh
1:	lea	A1, [rbx + player_rest_pos]
	mov	A2d, 6
	call	ada_jalan
	test	al, al
	jnz	.Lboleh
	mov	A1, rbx
	PANGGIL	collision_ignores_walls
	test	al, al
	jnz	.Lboleh
	inc	dword ptr [rbp + mover_warnings]
	mov	ecx, [rbp + mover_warned_at]
	mov	eax, r14d
	sub	eax, ecx
	test	ecx, ecx
	jz	2f
	cmp	eax, 10000
	jb	3f
2:	mov	[rbp + mover_warned_at], r14d
	lea	rax, [rbx + player_account_name]
	mov	[rsp + J_CETAK], rax
	lea	rax, [rip + menembus]
	lea	rcx, [rip + berpindah]
	cmp	dword ptr [rsp + J_CUKUP], 0
	cmove	rax, rcx
	mov	[rsp + J_CETAK + 8], rax
	cvttss2si eax, dword ptr [rsp + J_JARAK]
	mov	[rsp + J_CETAK + 16], rax
	mov	eax, [rsp + J_LAMA]
	mov	[rsp + J_CETAK + 24], rax
	lea	rax, [rbp + mover_world]
	mov	[rsp + J_CETAK + 32], rax
	mov	eax, r15d
	cdq
	mov	ecx, 100
	idiv	ecx
	mov	[rsp + J_CETAK + 40], rdx
	mov	[rsp + J_CETAK + 48], rax
	mov	eax, [rbp + mover_warnings]
	mov	[rsp + J_CETAK + 56], rax
	lea	A1, [rip + resep_gerak]
	lea	A2, [rsp + J_CETAK]
	call	a_cetak
3:	cmp	byte ptr [rip + ATUR + net_settings_move_guard], 0
	je	.Lboleh
	mov	eax, r14d
	sub	eax, [rbp + mover_entered_at]
	cmp	eax, 1000
	jb	5f
	mov	ecx, [rbp + mover_pulled_at]
	mov	eax, r14d
	sub	eax, ecx
	test	ecx, ecx
	jz	4f
	cmp	eax, 500
	jb	5f
4:	mov	[rbp + mover_pulled_at], r14d
	mov	eax, [rbx + player_netid]
	mov	[rsp + J_CETAK], rax
	mov	rax, [rsp + J_ASAL]
	mov	[rsp + J_CETAK + 8], rax
	mov	A1, r12
	lea	A2, [rip + resep_set_pos]
	lea	A3, [rsp + J_CETAK]
	call	d_kirim_dengan
5:	xor	eax, eax
	jmp	9f
.Lboleh:
	mov	eax, 1
9:	LEPAS	136
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR net_accept_movement

DAFTAR resep_set_pos
	ARG_TETAP "OnSetPos"
	ARG_VEC2 1
	DARI_NETID 0
RESEP_SELESAI
RESEP resep_gerak
	TEKS	"[gerak] "
	TEKS_STR 0
	TEKS	" "
	TEKS_SV	1
	TEKS	" "
	ANGKA_I32 2
	TEKS	" piksel dalam "
	ANGKA_U32 3
	TEKS	" ms di "
	TEKS_STR 4
	TEKS	", tile "
	ANGKA_I32 5
	TEKS	","
	ANGKA_I32 6
	TEKS	" (ke-"
	ANGKA_U32 7
	TEKS	")"
RESEP_SELESAI
	.section .rdata, "dr"
	.p2align 3
menembus:	.quad	21, 1f
berpindah:	.quad	9, 2f
1:	.ascii	"menembus balok sejauh"
2:	.ascii	"berpindah"
	.text

.macro ATURAN_ENV nama, letak, bawaan, terkecil, terbesar
71:	.ascii	"\nama"
	.zero	24 - (. - 71b)
	.long	\letak, \bawaan, \terkecil, \terbesar
.endm
RESEP tetapan_env
	.p2align 2
daftar_env:
	ATURAN_ENV GT_MAX_PLAYERS, net_settings_max_players, 50, 1, (PEER_ID_TERBESAR-4)
	ATURAN_ENV GT_MAX_PER_IP, net_settings_max_per_ip, 10, 1, PEER_ID_TERBESAR
	ATURAN_ENV GT_MOVE_PER_SECOND, net_settings_move_per_second, 20, 0, 1000
	ATURAN_ENV GT_MOVE_GUARD, net_settings_move_guard, 1, 0, 1
	ATURAN_ENV GT_NET_STATS, net_settings_stats_seconds, 0, 0, 86400
	ATURAN_ENV GT_MOVE_UNRELIABLE, net_settings_move_unreliable, 0, 0, 1
	ATURAN_ENV GT_MOVE_CHANNEL, net_settings_move_channel, 0, 0, 1
	ATURAN_ENV GT_MOVE_ECHO, net_settings_move_echo, 1, 0, 1
	ATURAN_ENV GT_MOVE_RADIUS, net_settings_move_radius, 0, 0, 10000
	ATURAN_ENV GT_EFFECT_UNRELIABLE, net_settings_effect_unreliable, 0, 0, 1
	.text
#define ENV_letak 24
#define ENV_bawaan 28
#define ENV_terkecil 32
#define ENV_terbesar 36
#define ENV_UKURAN 40

FUNGSI net_load_settings
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	RUANG	104
	PROLOG_SELESAI
	lea	rbx, [rip + daftar_env]
	mov	r13d, 10
1:	mov	A1, rbx
	PANGGIL	getenv
	mov	ebp, [rbx + ENV_bawaan]
	test	rax, rax
	jz	3f
	cmp	byte ptr [rax], 0
	je	3f
	mov	r12, rax
	mov	A1, rax
	lea	A2, [rsp + 88]
	mov	A3d, 10
	PANGGIL	strtoul
	mov	eax, eax
	mov	rcx, [rsp + 88]
	cmp	byte ptr [rcx], 0
	jne	2f
	mov	ecx, [rbx + ENV_terkecil]
	cmp	rax, rcx
	jb	2f
	mov	ecx, [rbx + ENV_terbesar]
	cmp	rax, rcx
	ja	2f
	mov	ebp, eax
	jmp	3f
2:	mov	A1, rbx
	PANGGIL	strlen
	mov	[rsp + 32], rax
	mov	[rsp + 40], rbx
	mov	A1, r12
	PANGGIL	strlen
	mov	[rsp + 48], rax
	mov	[rsp + 56], r12
	mov	rax, [rbx + ENV_terkecil]
	mov	[rsp + 64], rax
	shr	rax, 32
	mov	[rsp + 72], rax
	mov	[rsp + 80], rbp
	lea	A1, [rip + resep_env]
	lea	A2, [rsp + 32]
	call	a_cetak
3:	mov	ecx, [rbx + ENV_letak]
	lea	rax, [rip + ATUR]
	mov	[rax + rcx], ebp
	add	rbx, ENV_UKURAN
	dec	r13d
	jnz	1b
	LEPAS	104
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR net_load_settings

RESEP resep_env
	TEKS_DARI 0
	TEKS	"="
	TEKS_DARI 2
	TEKS	" diabaikan, harus angka "
	ANGKA_U32 4
	TEKS	" sampai "
	ANGKA_U32 5
	TEKS	"; dipakai "
	ANGKA_U32 6
RESEP_SELESAI

FUNGSI net_is_loopback
	PROLOG_SELESAI
	xor	eax, eax
	cmp	dword ptr [A1 + ALAMAT_type], 1
	jne	1f
	cmp	byte ptr [A1 + ALAMAT_host], 127
	sete	al
1:	ret
AKHIR net_is_loopback

LOKAL ip_sama
	PROLOG_SELESAI
	mov	eax, [A1 + ALAMAT_type]
	cmp	eax, [A2 + ALAMAT_type]
	jne	2f
	dec	eax
	jnz	1f
	mov	eax, [A1 + ALAMAT_host]
	cmp	eax, [A2 + ALAMAT_host]
	ret
1:	movups	xmm0, [A1 + ALAMAT_host]
	movups	xmm1, [A2 + ALAMAT_host]
	pcmpeqb	xmm0, xmm1
	pmovmskb eax, xmm0
	cmp	eax, 0xffff
2:	ret
AKHIR ip_sama

LOKAL batasi_ip
	PROLOG_SELESAI
	mov	r8, A1
	lea	A1, [r8 + HOST_receivedAddress]
	call	net_is_loopback
	mov	r9, [r8 + HOST_peerCount]
	mov	r10d, [rip + ATUR + net_settings_max_per_ip]
	inc	r10d
	test	eax, eax
	cmovnz	r10, r9
	mov	[r8 + HOST_duplicatePeers], r10
	jnz	8f
	mov	eax, HEADER_LAMA_peerID
	mov	r11d, HEADER_BARU_peerID
	cmp	byte ptr [r8 + HOST_usingNewPacketForServer], 0
	cmovne	eax, r11d
	lea	r11d, [rax + 2]
	cmp	[r8 + HOST_receivedDataLength], r11
	jb	8f
	add	rax, [r8 + HOST_receivedData]
	movzx	eax, word ptr [rax]
	xchg	al, ah
	not	eax
	test	eax, PEER_ID_TERBESAR
	jnz	8f
	mov	A2, A1
	mov	A1, [r8 + HOST_peers]
	add	A1, PEER_address
	xor	r11d, r11d
	jmp	2f
1:	cmp	dword ptr [A1 + PEER_state - PEER_address], PEER_PUTUS
	je	3f
	call	ip_sama
	jne	3f
	inc	r11
3:	add	A1, PEER_UKURAN
2:	sub	r9, 1
	jae	1b
	xor	eax, eax
	cmp	r11, r10
	setae	al
	ret
8:	xor	eax, eax
	ret
AKHIR batasi_ip

LOKAL perbesar
	RUANG	72
	PROLOG_SELESAI
	mov	[rsp + 56], r12
	and	dword ptr [rsp + 48], 0
	mov	A1, [rbx + HOST_socket]
	mov	A2d, ebp
	lea	A3, [rsp + 48]
	PANGGIL	enet_socket_get_option
	test	eax, eax
	jnz	1f
	cmp	dword ptr [rsp + 48], 1 << 20
	jge	2f
1:
	mov	A1, [rbx + HOST_socket]
	mov	A2d, ebp
	mov	A3d, 1 << 20
	PANGGIL	enet_socket_set_option
	test	eax, eax
	jz	2f
	lea	A1, [rsp + 56]
	mov	[rsp + 40], A1
	PANGGIL	strlen
	mov	[rsp + 32], rax
	lea	A1, [rip + resep_soket]
	lea	A2, [rsp + 32]
	call	a_cetak
2:	LEPAS	72
	ret
AKHIR perbesar

RESEP resep_soket
	TEKS	"buffer soket "
	TEKS_DARI 0
	TEKS	" tidak bisa diperbesar, tetap "
	ANGKA_I32 2
	TEKS	" byte"
RESEP_SELESAI

FUNGSI net_configure_host
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	RUANG	64
	PROLOG_SELESAI
	xor	eax, eax
	mov	rbx, A1
	test	rbx, rbx
	jz	9f
	mov	qword ptr [rbx + HOST_maximumWaitingData], 256 * 1024
	lea	rax, [rip + batasi_ip]
	mov	[rbx + HOST_intercept], rax
	mov	ebp, SOKET_RCVBUF
	mov	r12, 0x616d69726574
	call	perbesar
	mov	ebp, SOKET_SNDBUF
	mov	r12, 0x6d6972696b
	call	perbesar

	mov	rbp, [rip + gerak_banyak]
	mov	r12, [rip + gerak_awal]
	jmp	2f
1:	lea	A1, [r12 + mover_world]
	call	t_hapus
	add	r12, mover_UKURAN
2:	sub	rbp, 1
	jae	1b
	mov	A1, [rip + gerak_awal]
	PANGGIL	OPERATOR_DELETE
	mov	rbp, [rbx + HOST_peerCount]
	mov	[rip + gerak_banyak], rbp
	imul	A1, rbp, mover_UKURAN
	PANGGIL	OPERATOR_NEW
	mov	[rip + gerak_awal], rax
	mov	r12, rax
	jmp	4f
3:	lea	rax, [r12 + mover_world + STR_lokal]
	mov	[r12 + mover_world], rax
	mov	byte ptr [r12 + mover_queued], 0
	mov	A1, r12
	xor	A2d, A2d
	xor	A3d, A3d
	call	isi_mover
	add	r12, mover_UKURAN
4:	sub	rbp, 1
	jae	3b
	mov	rax, [rip + antrean]
	mov	[rip + antrean + VEC_akhir], rax
	mov	rax, [rip + lebar]
	mov	[rip + lebar + VEC_akhir], rax

	PANGGIL	enet_range_coder_create
	test	rax, rax
	jz	9f
	mov	rbp, rax
	mov	A1d, compressor_UKURAN
	PANGGIL	OPERATOR_NEW
	mov	[rax + compressor_decoder], rbp
	mov	[rsp + 32 + KOMPRESOR_context], rax
	lea	rax, [rip + kompres]
	mov	[rsp + 32 + KOMPRESOR_compress], rax
	lea	rax, [rip + buka]
	mov	[rsp + 32 + KOMPRESOR_decompress], rax
	lea	rax, [rip + buang]
	mov	[rsp + 32 + KOMPRESOR_destroy], rax
	mov	A1, rbx
	lea	A2, [rsp + 32]
	PANGGIL	enet_host_compress
	mov	eax, 1
9:	LEPAS	64
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR net_configure_host

LOKAL kompres
	PROLOG_SELESAI
	cmp	A4, 24
	jb	1f
	mov	r9, [rsp + 40]
	mov	rax, [rsp + 48]
	mov	[rsp + 40], rax
	jmp	RANGE_COMPRESS
1:	xor	eax, eax
	ret
AKHIR kompres

LOKAL buka
	PROLOG_SELESAI
	mov	A1, [A1 + compressor_decoder]
	LOMPAT	enet_range_coder_decompress
AKHIR buka

LOKAL buang
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	A1, [A1 + compressor_decoder]
	PANGGIL	enet_range_coder_destroy
	mov	A1, rbx
	LEPAS	32
	PULIH	rbx
	LOMPAT	OPERATOR_DELETE
AKHIR buang

LOKAL jaga_lebar
	PROLOG_SELESAI
	mov	r8, [A1 + HOST_peers]
	mov	r9, [rip + lebar]
	mov	r10, r9
	jmp	4f
1:	imul	rax, [r9 + wide_slot], PEER_UKURAN
	add	rax, r8
	mov	ecx, [rax + PEER_connectID]
	cmp	ecx, [r9 + wide_connectID]
	jne	3f
	cmp	dword ptr [rax + PEER_state], PEER_TERSAMBUNG
	jne	3f
	mov	dword ptr [rax + PEER_windowSize], JENDELA_BAWAAN
.irp daftar, PEER_sentReliableCommands, PEER_outgoingCommands, PEER_outgoingSendReliableCommands
	lea	rcx, [rax + \daftar]
	cmp	[rcx], rcx
	jne	2f
.endr
	jmp	3f
2:	mov	dword ptr [rax + PEER_windowSize], 128 * 1024
	movups	xmm0, [r9]
	movups	[r10], xmm0
	add	r10, wide_UKURAN
3:	add	r9, wide_UKURAN
4:	cmp	r9, [rip + lebar + VEC_akhir]
	jne	1b
	mov	[rip + lebar + VEC_akhir], r10
	ret
AKHIR jaga_lebar

FUNGSI net_service
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	72
	PROLOG_SELESAI
	mov	rbx, A1
	mov	rbp, A2
	mov	r12d, A3d
	cmp	qword ptr [rip + gerak_banyak], 0
	setne	[rip + dilayani]
	PANGGIL	enet_time_get
	mov	r13d, eax
	imul	ecx, [rip + ATUR + net_settings_stats_seconds], 1000
	cmp	dword ptr [rip + ATUR + net_settings_stats_seconds], 0
	je	1f
	cmp	byte ptr [rip + pernah_lapor], 0
	mov	byte ptr [rip + pernah_lapor], 1
	jne	2f
	mov	[rip + dilaporkan], eax
2:	sub	eax, [rip + dilaporkan]
	cmp	eax, ecx
	jb	1f
	mov	[rip + dilaporkan], r13d
	lea	A1, [rsp + 32]
	mov	A2d, 6
	call	STATS_REPORT
	lea	A1, [rsp + 32]
	call	a_cetak_teks
1:	PANGGIL	enet_time_get
	mov	A2d, eax
	sub	eax, r13d
	xor	r14d, r14d
	mov	ecx, r12d
	sub	ecx, eax
	cmova	r14d, ecx
	mov	A1, rbx
	call	susulkan
	cmp	eax, r14d
	cmova	eax, r14d
	mov	r15d, eax
	mov	rax, [rip + lebar]
	cmp	rax, [rip + lebar + VEC_akhir]
	je	3f
	mov	A1, rbx
	call	jaga_lebar
3:	mov	rax, [rbx + HOST_maximumPacketSize]
	mov	[rsp + 32], rax
	mov	ecx, 64 * 1024
	cmp	rax, rcx
	cmova	rax, rcx
	mov	[rbx + HOST_maximumPacketSize], rax
	mov	A1, rbx
	mov	A2, rbp
	mov	A3d, r15d
	PANGGIL	enet_host_service
	mov	rcx, [rsp + 32]
	mov	[rbx + HOST_maximumPacketSize], rcx
	test	eax, eax
	jnz	9f
	cmp	r15d, r14d
	jb	1b
9:	LEPAS	72
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR net_service

FUNGSI net_widen_window
	SIMPAN	rbx
	RUANG	48
	PROLOG_SELESAI
	mov	ebx, [A1 + PEER_connectID]
	call	nomor_slot
	mov	rdx, [rip + lebar]
	jmp	2f
1:	cmp	[rdx + wide_slot], rax
	jne	3f
	cmp	[rdx + wide_connectID], ebx
	je	9f
3:	add	rdx, wide_UKURAN
2:	cmp	rdx, [rip + lebar + VEC_akhir]
	jne	1b
	mov	[rsp + 32], rax
	lea	A1, [rip + lebar]
	mov	A2d, wide_UKURAN
	call	t_ruang
	mov	rcx, [rsp + 32]
	mov	[rax + wide_slot], rcx
	mov	[rax + wide_connectID], ebx
9:	LEPAS	48
	PULIH	rbx
	ret
AKHIR net_widen_window

FUNGSI net_prepare_player
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	A2d, BATAS_ULANG
	mov	A3d, 8000
	mov	A4d, 20000
	PANGGIL	enet_peer_timeout
	mov	A1, rbx
	call	nomor_slot
	cmp	rax, [rip + gerak_banyak]
	jae	1f
	imul	A1, rax, mover_UKURAN
	add	A1, [rip + gerak_awal]
	mov	A2d, [rbx + PEER_connectID]
	xor	A3d, A3d
	call	isi_mover
1:	LEPAS	32
	PULIH	rbx
	ret
AKHIR net_prepare_player

FUNGSI net_connections_from
	PROLOG_SELESAI
	lea	A2, [A1 + PEER_address]
	LETAK	rax, net_host
	mov	rax, [rax]
	mov	A1, [rax + HOST_peers]
	mov	r8, [rax + HOST_peerCount]
	add	A1, PEER_address
	xor	r9d, r9d
	jmp	2f
1:	cmp	dword ptr [A1 + PEER_state - PEER_address], PEER_TERSAMBUNG
	jne	3f
	call	ip_sama
	jne	3f
	inc	r9
3:	add	A1, PEER_UKURAN
2:	sub	r8, 1
	jae	1b
	mov	rax, r9
	ret
AKHIR net_connections_from

#define COUNT 1
#define UNDER 2
#define LEFT 4
#define RIGHT 6
#define SYMBOLS 8
#define ESCAPES 10
#define TOTAL 12
#define PARENT 14

LOKAL skala
	RUANG	24
	PROLOG_SELESAI
	mov	[rsp + 8], r10
	xor	r10d, r10d
1:	movzx	eax, byte ptr [rdx + COUNT]
	inc	eax
	shr	eax, 1
	mov	[rdx + COUNT], al
	mov	[rdx + UNDER], ax
	movzx	ecx, word ptr [rdx + LEFT]
	shl	ecx, 4
	jz	2f
	mov	[rsp], rdx
	add	rdx, rcx
	call	skala
	mov	rdx, [rsp]
	add	[rdx + UNDER], ax
2:	add	r10w, [rdx + UNDER]
	movzx	ecx, word ptr [rdx + RIGHT]
	shl	ecx, 4
	lea	rdx, [rdx + rcx]
	jnz	1b
	mov	eax, r10d
	mov	r10, [rsp + 8]
	LEPAS	24
	ret
AKHIR skala

LOKAL bagi_dua
	RUANG	24
	PROLOG_SELESAI
	movzx	eax, word ptr [r8 + ESCAPES]
	inc	eax
	shr	eax, 1
	mov	[r8 + ESCAPES], ax
	shl	edx, 8
	add	eax, edx
	mov	[rsp], eax
	xor	eax, eax
	movzx	edx, word ptr [r8 + SYMBOLS]
	shl	edx, 4
	jz	1f
	add	rdx, r8
	call	skala
1:	add	eax, [rsp]
	mov	[r8 + TOTAL], ax
	LEPAS	24
	ret
AKHIR bagi_dua

#define K_AWAL		[rsp]
#define K_BUFFER	[rsp + 8]
#define K_SISA		[rsp + 16]
#define K_UJUNG		[rsp + 24]
#define K_BATAS		[rsp + 32]
#define K_ORDE		[rsp + 40]
#define K_RAMAL		[rsp + 44]

FUNGSI RANGE_COMPRESS
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	rsi
	SIMPAN	rdi
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	56
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A4
	AMBIL5Q	rax, 56 + 64
	mov	K_BUFFER, A2
	mov	K_SISA, A3
	mov	K_AWAL, r12
	add	rax, r12
	mov	K_BATAS, rax
	xor	esi, esi
	mov	K_UJUNG, rsi
	xor	r13d, r13d
	or	r15d, -1
.Lakar:
	xor	eax, eax
	xor	r8d, r8d
	mov	[rbx], rax
	mov	K_ORDE, rax
	mov	rax, 257 << 32 | 1 << 16
	mov	[rbx + SYMBOLS], rax
	lea	rbp, [rbx + 16]
.Lbyte:
	cmp	rsi, K_UJUNG
	jae	.Lbuffer
.Lambil:
	movzx	r9d, byte ptr [rsi]
	inc	rsi
	lea	r14, K_RAMAL
	.p2align 4
.Lkonteks:
	mov	edi, 3
	mov	r11d, r9d
	shl	r8d, 4
	jz	1f
	dec	edi
	xor	r11d, r11d
1:	add	r8, rbx
	mov	r10, r8
	lea	rdx, [r8 + SYMBOLS]
	movzx	ecx, word ptr [r8 + SYMBOLS]
	shl	ecx, 4
	jz	5f
2:	add	r10, rcx
	movzx	eax, word ptr [r10 + UNDER]
	cmp	r9b, [r10]
	jb	1f
	je	4f
	movzx	ecx, word ptr [r10 + RIGHT]
	lea	rdx, [r10 + RIGHT]
	add	r11d, eax
	shl	ecx, 4
	jnz	2b
	jmp	5f
1:	movzx	ecx, word ptr [r10 + LEFT]
	add	eax, edi
	lea	rdx, [r10 + LEFT]
	mov	[r10 + UNDER], ax
	shl	ecx, 4
	jnz	2b
5:	mov	rax, rbp
	sub	rax, r10
	shr	eax, 4
	mov	[rdx], ax
	mov	r10, rbp
	imul	eax, edi, 0x10100
	or	eax, r9d
	mov	[rbp], rax
	mov	[rbp + SYMBOLS], rcx
	add	rbp, 16
	jmp	5f
4:	movzx	ecx, byte ptr [r10 + COUNT]
	add	r11d, eax
	sub	r11d, ecx
	add	eax, edi
	mov	[r10 + UNDER], ax
	lea	eax, [rcx + rdi]
	mov	[r10 + COUNT], al
5:	mov	rax, r10
	sub	rax, rbx
	shr	eax, 4
	mov	[r14], ax
	lea	r14, [r10 + PARENT]
	movzx	r10d, word ptr [r8 + TOTAL]
	movzx	eax, word ptr [r8 + ESCAPES]
	add	r11d, eax
	add	ecx, edi
	sub	ecx, 2
	jnz	1f
	xor	r11d, r11d
	mov	ecx, eax
	cmp	eax, r10d
	jae	6f
1:	mov	eax, r15d
	xor	edx, edx
	div	r10d
	mov	r15d, eax
	imul	eax, r11d
	add	r13d, eax
	imul	r15d, ecx
.Lcukup:
	lea	eax, [r13 + r15]
	xor	eax, r13d
	cmp	eax, 1 << 24
	jb	.Lkeluar
	cmp	r15d, 1 << 16
	jb	.Lsempit
6:	movzx	eax, word ptr [r8 + TOTAL]
	add	eax, edi
	test	r11d, r11d
	jnz	1f
	xor	ecx, ecx
	add	word ptr [r8 + ESCAPES], 5
	add	eax, 5
1:	mov	[r8 + TOTAL], ax
	add	ecx, edi
	cmp	ecx, 253
	ja	8f
	cmp	eax, 0xff00
	ja	8f
7:	movzx	r8d, word ptr [r8 + PARENT]
	test	r11d, r11d
	jz	.Lkonteks

	movzx	r8d, word ptr K_RAMAL
	cmp	dword ptr K_ORDE, 2
	jae	1f
	inc	dword ptr K_ORDE
	jmp	2f
1:	shl	r8d, 4
	movzx	r8d, word ptr [rbx + r8 + PARENT]
	mov	K_RAMAL, r8w
2:	mov	rax, rbp
	sub	rax, rbx
	cmp	eax, 16 * (4096 - 2)
	jb	.Lbyte
	jmp	.Lakar
8:	lea	edx, [rdi - 2]
	call	bagi_dua
	jmp	7b

.Lsempit:
	mov	r15d, r13d
	neg	r15d
	and	r15d, 0xffff
.Lkeluar:
	cmp	r12, K_BATAS
	jae	.Lgagal
	mov	eax, r13d
	shr	eax, 24
	mov	[r12], al
	inc	r12
	shl	r15d, 8
	shl	r13d, 8
	jmp	.Lcukup

.Lbuffer:
	sub	qword ptr K_SISA, 1
	jb	2f
	mov	rax, K_BUFFER
	add	qword ptr K_BUFFER, 16
	mov	rsi, [rax + BUF_data]
	mov	rcx, [rax + BUF_dataLength]
	add	rcx, rsi
	mov	K_UJUNG, rcx
	jmp	.Lbyte
1:	cmp	r12, K_BATAS
	jae	.Lgagal
	mov	eax, r13d
	shr	eax, 24
	mov	[r12], al
	inc	r12
	shl	r13d, 8
2:	test	r13d, r13d
	jnz	1b
	mov	rax, r12
	sub	rax, K_AWAL
9:	LEPAS	56
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rdi
	PULIH	rsi
	PULIH	rbp
	PULIH	rbx
	ret
.Lgagal:
	xor	eax, eax
	jmp	9b
AKHIR RANGE_COMPRESS

#define JENIS (net_stats_table_UKURAN / 16)
FUNGSI STATS_REPORT
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	80
	PROLOG_SELESAI
	mov	rbx, A1
	mov	rbp, A2
	lea	r14, [rip + hitungan]
	mov	eax, JENIS
	xorps	xmm0, xmm0
	mov	rcx, r14
1:	movups	xmm1, [rcx]
	paddq	xmm0, xmm1
	add	rcx, 16
	dec	eax
	jnz	1b
	movups	[rsp + 48], xmm0
	mov	A1, rbx
	lea	A2, [rip + resep_keluar]
	lea	A3, [rsp + 32]
	call	t_susun_baru
	or	r12, -1
	or	r13, -1
2:	sub	rbp, 1
	jb	9f
	xor	r9d, r9d
	or	r8d, -1
	xor	eax, eax
	mov	rcx, r14
3:	cmp	qword ptr [rcx], 0
	je	5f
	mov	rdx, [rcx + 8]
	cmp	rdx, r12
	ja	5f
	jne	4f
	cmp	eax, r13d
	jle	5f
4:	cmp	r8d, 0
	jl	6f
	cmp	rdx, r9
	jbe	5f
6:	mov	r9, rdx
	mov	r8d, eax
5:	add	rcx, 16
	inc	eax
	cmp	eax, JENIS
	jb	3b
	test	r8d, r8d
	js	9f
	mov	r12, r9
	movsxd	r13, r8d
	lea	rdx, [rip + nama_pesan]
	mov	ecx, r8d
	sub	ecx, JENIS - 4
	jb	7f
	mov	rax, [rdx + rcx * 8 + 16]
	cmp	ecx, 1
	sbb	ecx, ecx
	add	ecx, 5
	jmp	8f
7:	mov	eax, r8d
	shr	eax, 4
	and	r8d, 15
	movzx	eax, byte ptr [rdx + rax]
	movzx	ecx, byte ptr [rdx + r8]
	shl	eax, 16
	shl	ecx, 24
	lea	eax, [rax + rcx + 0x7830]
	mov	ecx, 4
8:	mov	[rsp + 72], rax
	mov	[rsp + 32], rcx
	lea	rax, [rsp + 72]
	mov	[rsp + 40], rax
	mov	rax, r13
	shl	eax, 4
	movups	xmm0, [r14 + rax]
	movups	[rsp + 48], xmm0
	mov	A1, rbx
	lea	A2, [rip + resep_jenis]
	lea	A3, [rsp + 32]
	call	t_susun
	jmp	2b
9:	mov	rax, rbx
	LEPAS	80
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR STATS_REPORT

RESEP nama_pesan
	.ascii	"0123456789abcdef"
	.ascii	"lain\0\0\0\0hello\0\0\0teks2\0\0\0teks3\0\0\0"
RESEP resep_keluar
	TEKS	"keluar "
	ANGKA_I64 2
	TEKS	" paket "
	ANGKA_I64 3
	TEKS	" byte"
RESEP_SELESAI
RESEP resep_jenis
	TEKS	" | "
	TEKS_DARI 0
	TEKS	" "
	ANGKA_I64 2
	TEKS	"/"
	ANGKA_I64 3
RESEP_SELESAI
