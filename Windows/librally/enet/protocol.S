#include "enet/macros.inc"

.macro PERIKSA_DATA letak, gagal
	movzx	eax, byte ptr [A3 + 1]
	cmp	rax, [A2 + PEER_channelCount]
	jae	\gagal
	mov	eax, [A2 + PEER_state]
	sub	eax, TERSAMBUNG
	cmp	eax, 1
	ja	\gagal
	movzx	eax, word ptr [A3 + \letak]
	rol	ax, 8
	mov	r10, [A4]
	add	r10, rax
	mov	[A4], r10
	cmp	rax, [A1 + HOST_maximumPacketSize]
	ja	\gagal
	mov	r11, [A1 + HOST_receivedData]
	cmp	r10, r11
	jb	\gagal
	add	r11, [A1 + HOST_receivedDataLength]
	cmp	r10, r11
	ja	\gagal
.endm

FUNGSI enet_protocol_command_size
	PROLOG_SELESAI
	movzx	eax, A1b
	and	eax, 15
	lea	r10, [rip + ukuran]
	movzx	eax, byte ptr [r10 + rax]
	ret
AKHIR enet_protocol_command_size

FUNGSI enet_protocol_change_state
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A2
	mov	r12d, A3d
	mov	A1, A2
	lea	eax, [r12 - TERSAMBUNG]
	cmp	eax, 1
	ja	1f
	PANGGIL	enet_peer_on_connect
	jmp	2f
1:	PANGGIL	enet_peer_on_disconnect
2:	mov	[rbx + PEER_state], r12d
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
AKHIR enet_protocol_change_state

FUNGSI enet_protocol_dispatch_state
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A2
	lea	r12, [A1 + HOST_dispatchQueue]
	PANGGIL	enet_protocol_change_state
	test	byte ptr [rbx + PEER_flags], PERLU_DIBAGI
	jnz	1f
	or	byte ptr [rbx + PEER_flags], PERLU_DIBAGI
	SISIP	r12, rbx, r10
1:	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
AKHIR enet_protocol_dispatch_state

FUNGSI enet_protocol_dispatch_incoming_commands
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	RUANG	40
	PROLOG_SELESAI
	mov	rbp, A1
	mov	r12, A2
	lea	r13, [rbp + HOST_dispatchQueue]
1:	mov	rbx, [r13]
	xor	eax, eax
	cmp	rbx, r13
	je	9f
	COPOT	rbx, r10, r11
	and	byte ptr [rbx + PEER_flags], ~PERLU_DIBAGI
	mov	eax, [rbx + PEER_state]
	cmp	eax, TERSAMBUNG
	je	4f
	cmp	eax, ZOMBI
	je	3f
	sub	eax, SAMBUNGAN_MENUNGGU
	cmp	eax, 1
	ja	1b
	mov	A1, rbp
	mov	A2, rbx
	mov	A3d, TERSAMBUNG
	PANGGIL	enet_protocol_change_state
	mov	dword ptr [r12 + EVENT_type], 1
	mov	[r12 + EVENT_peer], rbx
	mov	eax, [rbx + PEER_eventData]
	mov	[r12 + EVENT_data], eax
	jmp	8f
3:	mov	dword ptr [rbp + HOST_recalculateBandwidthLimits], 1
	mov	dword ptr [r12 + EVENT_type], 2
	mov	[r12 + EVENT_peer], rbx
	mov	eax, [rbx + PEER_eventData]
	mov	[r12 + EVENT_data], eax
	mov	A1, rbx
	PANGGIL	enet_peer_reset
	jmp	8f
4:	lea	rax, [rbx + PEER_dispatchedCommands]
	cmp	[rax], rax
	je	1b
	mov	A1, rbx
	lea	A2, [r12 + EVENT_channelID]
	PANGGIL	enet_peer_receive
	mov	[r12 + EVENT_packet], rax
	test	rax, rax
	jz	1b
	mov	dword ptr [r12 + EVENT_type], 3
	mov	[r12 + EVENT_peer], rbx
	lea	rax, [rbx + PEER_dispatchedCommands]
	cmp	[rax], rax
	je	8f
	or	byte ptr [rbx + PEER_flags], PERLU_DIBAGI
	SISIP	r13, rbx, r10
8:	mov	eax, 1
9:	LEPAS	40
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR enet_protocol_dispatch_incoming_commands

FUNGSI enet_protocol_notify_connect
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	dword ptr [A1 + HOST_recalculateBandwidthLimits], 1
	mov	rbx, A2
	mov	r12, A3
	test	r12, r12
	jz	1f
	mov	A3d, TERSAMBUNG
	PANGGIL	enet_protocol_change_state
	mov	dword ptr [r12 + EVENT_type], 1
	mov	[r12 + EVENT_peer], rbx
	mov	eax, [rbx + PEER_eventData]
	mov	[r12 + EVENT_data], eax
	INGAT
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
	LANJUT
1:	xor	eax, eax
	cmp	dword ptr [rbx + PEER_state], MENYAMBUNG
	sete	al
	lea	A3d, [rax + SAMBUNGAN_MENUNGGU]
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	LOMPAT	enet_protocol_dispatch_state
AKHIR enet_protocol_notify_connect

FUNGSI enet_protocol_notify_disconnect
	PROLOG_SELESAI
	mov	eax, [A2 + PEER_state]
	cmp	eax, SAMBUNGAN_MENUNGGU
	jb	1f
	mov	dword ptr [A1 + HOST_recalculateBandwidthLimits], 1
	ja	2f
	jmp	3f
1:	cmp	eax, MENYAMBUNG
	jne	3f
2:	test	A3, A3
	jz	4f
	mov	dword ptr [A3 + EVENT_type], 2
	mov	[A3 + EVENT_peer], A2
	mov	dword ptr [A3 + EVENT_data], 0
3:	mov	A1, A2
	LOMPAT	enet_peer_reset
4:	mov	dword ptr [A2 + PEER_eventData], 0
	mov	A3d, ZOMBI
	LOMPAT	enet_protocol_dispatch_state
AKHIR enet_protocol_notify_disconnect

FUNGSI enet_protocol_remove_sent_unreliable_commands
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	mov	r13, [r12]
	cmp	r13, r12
	je	9f
1:	COPOT	r13, r10, r11
	mov	A1, [r13 + KELUAR_packet]
	test	A1, A1
	jz	2f
	dec	qword ptr [A1 + PAKET_referenceCount]
	jnz	2f
	or	dword ptr [A1 + PAKET_flags], 0x100
	PANGGIL	enet_packet_destroy
2:	mov	A1, r13
	PANGGIL	enet_free
	mov	r13, [r12]
	cmp	r13, r12
	jne	1b
	cmp	dword ptr [rbx + PEER_state], PUTUS_NANTI
	jne	9f
	mov	A1, rbx
	PANGGIL	enet_peer_has_outgoing_commands
	test	eax, eax
	jnz	9f
	mov	A1, rbx
	mov	A2d, [rbx + PEER_eventData]
	PANGGIL	enet_peer_disconnect
9:	LEPAS	32
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR enet_protocol_remove_sent_unreliable_commands

FUNGSI enet_protocol_find_sent_reliable_command
	PROLOG_SELESAI
	mov	rax, [A1]
	jmp	3f
1:	cmp	byte ptr [rax + KELUAR_command], 0
	jns	2f
	cmp	word ptr [rax + KELUAR_sendAttempts], 0
	je	8f
	cmp	[rax + KELUAR_reliableSequenceNumber], A2w
	jne	2f
	cmp	[rax + KELUAR_command + 1], A3b
	je	9f
2:	mov	rax, [rax]
3:	cmp	rax, A1
	jne	1b
8:	xor	eax, eax
9:	ret
AKHIR enet_protocol_find_sent_reliable_command

FUNGSI enet_protocol_remove_sent_reliable_command
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	movzx	r12d, A2w
	movzx	r13d, A3b
	mov	r14d, 1
	lea	r10, [rbx + PEER_sentReliableCommands]
	mov	rax, [r10]
	jmp	2f
	.p2align 4
1:	cmp	[rax + KELUAR_reliableSequenceNumber], r12w
	jne	3f
	cmp	[rax + KELUAR_command + 1], r13b
	je	5f
3:	mov	rax, [rax]
2:	cmp	rax, r10
	jne	1b
	xor	r14d, r14d
	lea	A1, [rbx + PEER_outgoingCommands]
	mov	A2d, r12d
	mov	A3d, r13d
	PANGGIL	enet_protocol_find_sent_reliable_command
	test	rax, rax
	jnz	5f
	lea	A1, [rbx + PEER_outgoingSendReliableCommands]
	mov	A2d, r12d
	mov	A3d, r13d
	PANGGIL	enet_protocol_find_sent_reliable_command
	test	rax, rax
	jz	9f

5:	mov	ecx, r12d
	mov	r12, rax
	cmp	r13, [rbx + PEER_channelCount]
	jae	6f
	lea	rax, [r13 + r13 * 4]
	shl	rax, 4
	add	rax, [rbx + PEER_channels]
	shr	ecx, 12
	movzx	edx, word ptr [rax + rcx * 2 + KANAL_reliableWindows]
	sub	edx, 1
	jc	6f
	mov	[rax + rcx * 2 + KANAL_reliableWindows], dx
	jnz	6f
	movzx	edx, word ptr [rax + KANAL_usedReliableWindows]
	btr	edx, ecx
	mov	[rax + KANAL_usedReliableWindows], dx
6:	COPOT	r12, r10, r11
	movzx	r13d, byte ptr [r12 + KELUAR_command]
	and	r13d, 15
	mov	A1, [r12 + KELUAR_packet]
	test	A1, A1
	jz	8f
	test	r14d, r14d
	jz	7f
	movzx	eax, word ptr [r12 + KELUAR_fragmentLength]
	sub	[rbx + PEER_reliableDataInTransit], eax
7:	dec	qword ptr [A1 + PAKET_referenceCount]
	jnz	8f
	or	dword ptr [A1 + PAKET_flags], 0x100
	PANGGIL	enet_packet_destroy
8:	mov	A1, r12
	PANGGIL	enet_free
	lea	rdx, [rbx + PEER_sentReliableCommands]
	mov	rax, [rdx]
	cmp	rax, rdx
	je	4f
	mov	ecx, [rax + KELUAR_sentTime]
	add	ecx, [rax + KELUAR_roundTripTimeout]
	mov	[rbx + PEER_nextTimeout], ecx
4:	mov	eax, r13d
9:	LEPAS	40
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR enet_protocol_remove_sent_reliable_command

.macro SESI_BERIKUT v, lama, s
	inc	\v
	and	\v, 3
	lea	\s, [\v + 1]
	and	\s, 3
	cmp	\v, \lama
	cmove	\v, \s
.endm

FUNGSI enet_protocol_handle_connect
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	104
	PROLOG_SELESAI
	mov	rbp, A1
	mov	r13, A3
	mov	r14d, [r13 + 16]
	bswap	r14d
	lea	eax, [r14 - 1]
	cmp	eax, 254
	ja	8f
	mov	r12, [rbp + HOST_peers]
	imul	rax, [rbp + HOST_peerCount], PEER_UKURAN
	add	rax, r12
	mov	[rsp + 96], rax
	xor	ebx, ebx
	xor	r15d, r15d
	jmp	4f
1:	mov	eax, [r12 + PEER_state]
	test	eax, eax
	jnz	2f
	test	rbx, rbx
	cmovz	rbx, r12
	jmp	3f
2:	cmp	eax, MENYAMBUNG
	je	3f
	lea	A1, [r12 + PEER_address]
	lea	A2, [rbp + HOST_receivedAddress]
	PANGGIL	enet_address_equal_host
	test	eax, eax
	jz	3f
	movzx	eax, word ptr [rbp + HOST_receivedAddress + ALAMAT_port]
	cmp	[r12 + PEER_address + ALAMAT_port], ax
	jne	5f
	mov	eax, [r13 + 40]
	cmp	[r12 + PEER_connectID], eax
	je	8f
5:	inc	r15
3:	add	r12, PEER_UKURAN
4:	cmp	r12, [rsp + 96]
	jb	1b
	test	rbx, rbx
	jz	8f
	cmp	r15, [rbp + HOST_duplicatePeers]
	jae	8f
	mov	rax, [rbp + HOST_channelLimit]
	cmp	rax, r14
	cmovb	r14d, eax
	lea	eax, [r14 + r14 * 4]
	shl	eax, 4
	mov	A1d, eax
	PANGGIL	enet_malloc
	mov	[rbx + PEER_channels], rax
	test	rax, rax
	jz	9f
	mov	[rbx + PEER_channelCount], r14
	mov	ecx, r14d
	test	ecx, ecx
	jz	6f
	SIAPKAN_CHANNEL rax, ecx, r10

6:	mov	dword ptr [rbx + PEER_state], MENGAKUI_SAMBUNGAN
	mov	eax, [r13 + 40]
	mov	[rbx + PEER_connectID], eax
	mov	[rsp + CMD + 40], eax
	mov	rax, [rbp + HOST_receivedAddress]
	mov	[rbx + PEER_address], rax
	mov	rax, [rbp + HOST_receivedAddress + 8]
	mov	[rbx + PEER_address + 8], rax
	mov	rax, [rbp + HOST_receivedAddress + 16]
	mov	[rbx + PEER_address + 16], rax
	movzx	eax, word ptr [r13 + 4]
	rol	ax, 8
	mov	[rbx + PEER_outgoingPeerID], ax
	mov	eax, [r13 + 20]
	bswap	eax
	mov	[rbx + PEER_incomingBandwidth], eax
	mov	eax, [r13 + 24]
	bswap	eax
	mov	[rbx + PEER_outgoingBandwidth], eax
	mov	eax, [r13 + 28]
	mov	[rsp + CMD + 28], eax
	bswap	eax
	mov	[rbx + PEER_packetThrottleInterval], eax
	mov	eax, [r13 + 32]
	mov	[rsp + CMD + 32], eax
	bswap	eax
	mov	[rbx + PEER_packetThrottleAcceleration], eax
	mov	eax, [r13 + 36]
	mov	[rsp + CMD + 36], eax
	bswap	eax
	mov	[rbx + PEER_packetThrottleDeceleration], eax
	mov	eax, [r13 + 44]
	bswap	eax
	mov	[rbx + PEER_eventData], eax

	movzx	eax, byte ptr [r13 + 6]
	movzx	ecx, byte ptr [rbx + PEER_outgoingSessionID]
	cmp	eax, 255
	cmove	eax, ecx
	SESI_BERIKUT eax, ecx, r10d
	mov	[rbx + PEER_outgoingSessionID], al
	mov	[rsp + CMD + 6], al
	movzx	eax, byte ptr [r13 + 7]
	movzx	ecx, byte ptr [rbx + PEER_incomingSessionID]
	cmp	eax, 255
	cmove	eax, ecx
	SESI_BERIKUT eax, ecx, r10d
	mov	[rbx + PEER_incomingSessionID], al
	mov	[rsp + CMD + 7], al

	mov	eax, [r13 + 8]
	bswap	eax
	JEPIT	eax, 576, MTU_TERBESAR, r10d
	mov	r10d, [rbp + HOST_mtu]
	cmp	eax, r10d
	cmova	eax, r10d
	mov	[rbx + PEER_mtu], eax
	bswap	eax
	mov	[rsp + CMD + 8], eax

	mov	r10d, [rbx + PEER_incomingBandwidth]
	mov	r11d, [rbp + HOST_outgoingBandwidth]
	HITUNG_JENDELA
	mov	[rbx + PEER_windowSize], eax

	mov	r10d, [rbp + HOST_incomingBandwidth]
	mov	eax, 0x10000
	test	r10d, r10d
	jz	7f
	mov	eax, r10d
	shr	eax, 16
	shl	eax, 12
7:	mov	r10d, [r13 + 12]
	bswap	r10d
	cmp	eax, r10d
	cmova	eax, r10d
	JEPIT	eax, 0x1000, 0x10000, r10d
	bswap	eax
	mov	[rsp + CMD + 12], eax

	mov	word ptr [rsp + CMD], 0xff83
	movzx	eax, word ptr [rbx + PEER_incomingPeerID]
	rol	ax, 8
	mov	[rsp + CMD + 4], ax
	bswap	r14d
	mov	[rsp + CMD + 16], r14d
	mov	eax, [rbp + HOST_incomingBandwidth]
	bswap	eax
	mov	[rsp + CMD + 20], eax
	mov	eax, [rbp + HOST_outgoingBandwidth]
	bswap	eax
	mov	[rsp + CMD + 24], eax
	mov	A1, rbx
	lea	A2, [rsp + CMD]
	xor	A3d, A3d
	xor	A4d, A4d
	ARG5	0
	PANGGIL	enet_peer_queue_outgoing_command
	mov	rax, rbx
9:	LEPAS	104
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
8:	xor	eax, eax
	jmp	9b
AKHIR enet_protocol_handle_connect

.macro ANTRE_MASUK letak, bendera
	mov	A1, A2
	mov	A2, A3
	add	A3, \letak
	mov	A4, rax
	ARG5	\bendera
	ARG6	0
	PANGGIL	enet_peer_queue_incoming_command
	cmp	rax, 1
	sbb	eax, eax
.endm

FUNGSI enet_protocol_handle_send_reliable
	RUANG	56
	PROLOG_SELESAI
	PERIKSA_DATA 4, 8f
	ANTRE_MASUK 6, 1
9:	LEPAS	56
	ret
8:	or	eax, -1
	jmp	9b
AKHIR enet_protocol_handle_send_reliable

FUNGSI enet_protocol_handle_send_unreliable
	RUANG	56
	PROLOG_SELESAI
	PERIKSA_DATA 6, 8f
	ANTRE_MASUK 8, 0
9:	LEPAS	56
	ret
8:	or	eax, -1
	jmp	9b
AKHIR enet_protocol_handle_send_unreliable

FUNGSI enet_protocol_handle_send_unsequenced
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	56
	PROLOG_SELESAI
	PERIKSA_DATA 6, 8f
	movzx	r12d, word ptr [A3 + 4]
	rol	r12w, 8
	movzx	r10d, word ptr [A2 + PEER_incomingUnsequencedGroup]
	mov	r11d, r12d
	sub	r11d, r10d
	movzx	r11d, r11w
	cmp	r11d, 0x8000
	jae	7f
	mov	r11d, r12d
	and	r11d, 0xfc00
	cmp	r11d, r10d
	je	1f
	mov	[A2 + PEER_incomingUnsequencedGroup], r11w
	pxor	xmm0, xmm0
	.irp i, 0, 16, 32, 48, 64, 80, 96, 112
	movups	[A2 + PEER_unsequencedWindow + \i], xmm0
	.endr
1:	and	r12d, 1023
	mov	r10d, r12d
	shr	r10d, 5
	lea	rbx, [A2 + r10 * 4 + PEER_unsequencedWindow]
	mov	r11d, [rbx]
	bt	r11d, r12d
	jc	7f
	ANTRE_MASUK 8, 2
	test	eax, eax
	jnz	9f
	mov	r10d, [rbx]
	bts	r10d, r12d
	mov	[rbx], r10d
9:	LEPAS	56
	PULIH	r12
	PULIH	rbx
	ret
7:	xor	eax, eax
	jmp	9b
8:	or	eax, -1
	jmp	9b
AKHIR enet_protocol_handle_send_unsequenced

.macro TERIMA_PECAHAN nama, jenis, antrean, serahkan
FUNGSI \nama
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	88
	PROLOG_SELESAI
	PERIKSA_DATA 6, .Lgagal\@
	test	eax, eax
	jz	.Lgagal\@
	mov	rbx, A2
	mov	r13, A3
	mov	ebp, eax
	mov	r14, [A1 + HOST_maximumPacketSize]
	movzx	eax, byte ptr [r13 + 1]
	lea	r12, [rax + rax * 4]
	shl	r12, 4
	add	r12, [rbx + PEER_channels]
	movzx	r15d, word ptr [r13 + 4]
	rol	r15w, 8
	.if \jenis == 8
	mov	r10d, r15d
	.else
	movzx	r10d, word ptr [r13 + 2]
	.endif
	movzx	r11d, word ptr [r12 + KANAL_incomingReliableSequenceNumber]
	mov	eax, r10d
	shr	eax, 12
	mov	ecx, r11d
	shr	ecx, 12
	sub	eax, ecx
	lea	ecx, [rax + 16]
	cmp	r10d, r11d
	cmovb	eax, ecx
	cmp	eax, 7
	jae	.Lnol\@
	sub	r10d, r11d
	movzx	r10d, r10w
	.if \jenis == 12
	test	r10d, r10d
	jnz	.Lbaru\@
	cmp	[r12 + KANAL_incomingUnreliableSequenceNumber], r15w
	jae	.Lnol\@
.Lbaru\@:
	.endif
	mov	eax, [r13 + 8]
	bswap	eax
	mov	r9d, [r13 + 12]
	bswap	r9d
	mov	r8d, [r13 + 16]
	bswap	r8d
	mov	ecx, [r13 + 20]
	bswap	ecx
	cmp	eax, PECAHAN_TERBANYAK
	ja	.Lgagal\@
	cmp	r9d, eax
	jae	.Lgagal\@
	cmp	r8, r14
	ja	.Lgagal\@
	cmp	r8d, eax
	jb	.Lgagal\@
	mov	edx, r8d
	sub	edx, ecx
	jbe	.Lgagal\@
	cmp	edx, ebp
	jb	.Lgagal\@
	mov	[rsp + 72], ecx
	mov	[rsp + 76], r9d

	lea	rcx, [r12 + \antrean]
	mov	r14, [rcx + 8]
	jmp	.Lcek\@
.Lcari\@:
	movzx	edx, word ptr [r14 + MASUK_reliableSequenceNumber]
	sub	edx, r11d
	movzx	edx, dx
	cmp	edx, r10d
	jb	.Lpertama\@
	ja	.Lmundur\@
	.if \jenis == 12
	cmp	[r14 + MASUK_unreliableSequenceNumber], r15w
	jb	.Lpertama\@
	ja	.Lmundur\@
	.endif
	movzx	edx, byte ptr [r14 + MASUK_command]
	and	edx, 15
	cmp	edx, \jenis
	jne	.Lgagal\@
	mov	rdx, [r14 + MASUK_packet]
	cmp	r8, [rdx + PAKET_dataLength]
	jne	.Lgagal\@
	cmp	eax, [r14 + MASUK_fragmentCount]
	jne	.Lgagal\@
	jmp	.Lisi\@
.Lmundur\@:
	mov	r14, [r14 + 8]
.Lcek\@:
	cmp	r14, rcx
	jne	.Lcari\@

.Lpertama\@:
	mov	r10d, eax
	mov	r11d, r8d
	mov	A1, rbx
	.if \jenis == 8
	mov	eax, [r13]
	mov	[rsp + CMD], ax
	mov	[rsp + CMD + 2], r15w
	lea	A2, [rsp + CMD]
	.else
	mov	A2, r13
	.endif
	xor	A3d, A3d
	mov	A4d, r11d
	.if \jenis == 8
	ARG5	1
	.else
	ARG5	8
	.endif
	ARG6	r10d
	PANGGIL	enet_peer_queue_incoming_command
	test	rax, rax
	jz	.Lgagal\@
	mov	r14, rax

.Lisi\@:
	mov	eax, [rsp + 76]
	mov	ecx, eax
	shr	eax, 5
	mov	r10, [r14 + MASUK_fragments]
	mov	r11d, [r10 + rax * 4]
	bts	r11d, ecx
	jc	.Lnol\@
	mov	[r10 + rax * 4], r11d
	dec	dword ptr [r14 + MASUK_fragmentsRemaining]
	mov	r10, [r14 + MASUK_packet]
	mov	eax, [rsp + 72]
	mov	r11, [r10 + PAKET_dataLength]
	sub	r11d, eax
	cmp	ebp, r11d
	cmova	ebp, r11d
	add	rax, [r10 + PAKET_data]
	mov	A1, rax
	lea	A2, [r13 + 24]
	mov	A3d, ebp
	PANGGIL	memcpy
	cmp	dword ptr [r14 + MASUK_fragmentsRemaining], 0
	jne	.Lnol\@
	mov	A1, rbx
	mov	A2, r12
	xor	A3d, A3d
	PANGGIL	\serahkan
.Lnol\@:
	xor	eax, eax
.Lkeluar\@:
	LEPAS	88
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
.Lgagal\@:
	or	eax, -1
	jmp	.Lkeluar\@
AKHIR \nama
.endm
	TERIMA_PECAHAN enet_protocol_handle_send_fragment, 8, KANAL_incomingReliableCommands, enet_peer_dispatch_incoming_reliable_commands
	TERIMA_PECAHAN enet_protocol_handle_send_unreliable_fragment, 12, KANAL_incomingUnreliableCommands, enet_peer_dispatch_incoming_unreliable_commands

FUNGSI enet_protocol_handle_ping
	PROLOG_SELESAI
	mov	eax, [A2 + PEER_state]
	sub	eax, TERSAMBUNG
	cmp	eax, 2
	sbb	eax, eax
	not	eax
	ret
AKHIR enet_protocol_handle_ping

FUNGSI enet_protocol_handle_bandwidth_limit
	PROLOG_SELESAI
	mov	eax, [A2 + PEER_state]
	sub	eax, TERSAMBUNG
	cmp	eax, 1
	ja	8f
	mov	r10d, [A3 + 4]
	bswap	r10d
	cmp	dword ptr [A2 + PEER_incomingBandwidth], 1
	adc	qword ptr [A1 + HOST_bandwidthLimitedPeers], -1
	cmp	r10d, 1
	sbb	qword ptr [A1 + HOST_bandwidthLimitedPeers], -1
	mov	[A2 + PEER_incomingBandwidth], r10d
	mov	eax, [A3 + 8]
	bswap	eax
	mov	[A2 + PEER_outgoingBandwidth], eax
	mov	r11d, [A1 + HOST_outgoingBandwidth]
	HITUNG_JENDELA
	mov	[A2 + PEER_windowSize], eax
	xor	eax, eax
	ret
8:	or	eax, -1
	ret
AKHIR enet_protocol_handle_bandwidth_limit

FUNGSI enet_protocol_handle_throttle_configure
	PROLOG_SELESAI
	mov	eax, [A2 + PEER_state]
	sub	eax, TERSAMBUNG
	cmp	eax, 1
	ja	8f
	mov	eax, [A3 + 4]
	bswap	eax
	mov	[A2 + PEER_packetThrottleInterval], eax
	mov	eax, [A3 + 8]
	bswap	eax
	mov	[A2 + PEER_packetThrottleAcceleration], eax
	mov	eax, [A3 + 12]
	bswap	eax
	mov	[A2 + PEER_packetThrottleDeceleration], eax
	xor	eax, eax
	ret
8:	or	eax, -1
	ret
AKHIR enet_protocol_handle_throttle_configure

FUNGSI enet_protocol_handle_disconnect
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	RUANG	32
	PROLOG_SELESAI
	mov	rbp, A1
	mov	rbx, A2
	mov	r12, A3
	mov	eax, [rbx + PEER_state]
	test	eax, eax
	jz	9f
	cmp	eax, MENGAKUI_PUTUS
	jae	8f
	mov	A1, rbx
	PANGGIL	enet_peer_reset_queues
	mov	eax, [rbx + PEER_state]
	cmp	eax, SAMBUNGAN_BERHASIL
	je	3f
	cmp	eax, MEMUTUS
	je	3f
	cmp	eax, MENYAMBUNG
	je	3f
	cmp	eax, TERSAMBUNG
	jae	2f
	cmp	eax, SAMBUNGAN_MENUNGGU
	jne	1f
	mov	dword ptr [rbp + HOST_recalculateBandwidthLimits], 1
1:	mov	A1, rbx
	PANGGIL	enet_peer_reset
	jmp	4f
2:	cmp	byte ptr [r12], 0
	jns	3f
	mov	A1, rbp
	mov	A2, rbx
	mov	A3d, MENGAKUI_PUTUS
	PANGGIL	enet_protocol_change_state
	jmp	4f
3:	mov	A1, rbp
	mov	A2, rbx
	mov	A3d, ZOMBI
	PANGGIL	enet_protocol_dispatch_state
4:	cmp	dword ptr [rbx + PEER_state], TERPUTUS
	je	8f
	mov	eax, [r12 + 4]
	bswap	eax
	mov	[rbx + PEER_eventData], eax
8:	xor	eax, eax
9:	LEPAS	32
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR enet_protocol_handle_disconnect

FUNGSI enet_protocol_handle_acknowledge
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	32
	PROLOG_SELESAI
	mov	rbp, A1
	mov	r12, A2
	mov	rbx, A3
	mov	r13, A4
	mov	eax, [rbx + PEER_state]
	test	eax, eax
	jz	9f
	cmp	eax, ZOMBI
	je	8f

	movzx	eax, word ptr [r13 + 6]
	rol	ax, 8
	mov	r14d, [rbp + HOST_serviceTime]
	mov	r10d, r14d
	mov	r11d, r14d
	and	r10d, 0xffff0000
	and	r11d, 0x8000
	or	r10d, eax
	and	eax, 0x8000
	cmp	r11d, eax
	jae	1f
	sub	r10d, 0x10000
1:	sub	r14d, r10d
	cmp	r14d, BATAS_WAKTU
	jae	8f
	cmp	r14d, 1
	adc	r14d, 0

	cmp	dword ptr [rbx + PEER_lastReceiveTime], 0
	je	3f
	mov	A1, rbx
	mov	A2d, r14d
	PANGGIL	enet_peer_throttle
	mov	r10d, [rbx + PEER_roundTripTimeVariance]
	mov	eax, r10d
	shr	eax, 2
	sub	r10d, eax
	mov	r11d, [rbx + PEER_roundTripTime]
	mov	eax, r14d
	sub	eax, r11d
	jb	2f
	mov	ecx, eax
	shr	eax, 2
	shr	ecx, 3
	add	r10d, eax
	add	r11d, ecx
	jmp	4f
2:	neg	eax
	mov	ecx, eax
	shr	eax, 2
	shr	ecx, 3
	add	r10d, eax
	sub	r11d, ecx
	jmp	4f
3:	mov	r11d, r14d
	lea	r10d, [r14 + 1]
	shr	r10d, 1
4:	mov	[rbx + PEER_roundTripTime], r11d
	mov	[rbx + PEER_roundTripTimeVariance], r10d
	mov	eax, [rbx + PEER_lowestRoundTripTime]
	cmp	r11d, eax
	cmovb	eax, r11d
	mov	ecx, [rbx + PEER_highestRoundTripTimeVariance]
	cmp	r10d, ecx
	cmova	ecx, r10d
	mov	r9d, [rbp + HOST_serviceTime]
	mov	edx, [rbx + PEER_packetThrottleEpoch]
	test	edx, edx
	jz	5f
	mov	r8d, r9d
	SELISIH	r8d, edx
	cmp	r8d, [rbx + PEER_packetThrottleInterval]
	jb	6f
5:	mov	[rbx + PEER_lastRoundTripTime], eax
	cmp	ecx, 1
	adc	ecx, 0
	mov	[rbx + PEER_lastRoundTripTimeVariance], ecx
	mov	eax, r11d
	mov	ecx, r10d
	mov	[rbx + PEER_packetThrottleEpoch], r9d
6:	mov	[rbx + PEER_lowestRoundTripTime], eax
	mov	[rbx + PEER_highestRoundTripTimeVariance], ecx
	cmp	r9d, 1
	adc	r9d, 0
	mov	[rbx + PEER_lastReceiveTime], r9d
	mov	dword ptr [rbx + PEER_earliestTimeout], 0

	mov	A1, rbx
	movzx	A2d, word ptr [r13 + 4]
	rol	A2w, 8
	movzx	A3d, byte ptr [r13 + 1]
	PANGGIL	enet_protocol_remove_sent_reliable_command
	mov	ecx, [rbx + PEER_state]
	cmp	ecx, MENGAKUI_SAMBUNGAN
	je	10f
	cmp	ecx, MEMUTUS
	je	11f
	cmp	ecx, PUTUS_NANTI
	jne	8f
	mov	A1, rbx
	PANGGIL	enet_peer_has_outgoing_commands
	test	eax, eax
	jnz	8f
	mov	A1, rbx
	mov	A2d, [rbx + PEER_eventData]
	PANGGIL	enet_peer_disconnect
	jmp	8f
10:	cmp	eax, 3
	jne	7f
	mov	A1, rbp
	mov	A2, rbx
	mov	A3, r12
	PANGGIL	enet_protocol_notify_connect
	jmp	8f
11:	cmp	eax, 4
	jne	7f
	mov	A1, rbp
	mov	A2, rbx
	mov	A3, r12
	PANGGIL	enet_protocol_notify_disconnect
8:	xor	eax, eax
9:	LEPAS	32
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
7:	or	eax, -1
	jmp	9b
AKHIR enet_protocol_handle_acknowledge

FUNGSI enet_protocol_handle_verify_connect
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	32
	PROLOG_SELESAI
	mov	rbp, A1
	mov	r12, A2
	mov	rbx, A3
	mov	r13, A4
	xor	eax, eax
	cmp	dword ptr [rbx + PEER_state], MENYAMBUNG
	jne	9f
	mov	r14d, [r13 + 16]
	bswap	r14d
	lea	eax, [r14 - 1]
	cmp	eax, 254
	ja	8f
	mov	eax, [r13 + 28]
	bswap	eax
	cmp	eax, [rbx + PEER_packetThrottleInterval]
	jne	8f
	mov	eax, [r13 + 32]
	bswap	eax
	cmp	eax, [rbx + PEER_packetThrottleAcceleration]
	jne	8f
	mov	eax, [r13 + 36]
	bswap	eax
	cmp	eax, [rbx + PEER_packetThrottleDeceleration]
	jne	8f
	mov	eax, [r13 + 40]
	cmp	eax, [rbx + PEER_connectID]
	jne	8f
	mov	A1, rbx
	mov	A2d, 1
	mov	A3d, 255
	PANGGIL	enet_protocol_remove_sent_reliable_command
	cmp	r14, [rbx + PEER_channelCount]
	jae	1f
	mov	[rbx + PEER_channelCount], r14
1:	movzx	eax, word ptr [r13 + 4]
	rol	ax, 8
	mov	[rbx + PEER_outgoingPeerID], ax
	movzx	eax, byte ptr [r13 + 6]
	mov	[rbx + PEER_incomingSessionID], al
	movzx	eax, byte ptr [r13 + 7]
	mov	[rbx + PEER_outgoingSessionID], al
	mov	eax, [r13 + 8]
	bswap	eax
	JEPIT	eax, 576, MTU_TERBESAR, r10d
	mov	r10d, [rbx + PEER_mtu]
	cmp	eax, r10d
	cmova	eax, r10d
	mov	[rbx + PEER_mtu], eax
	mov	eax, [r13 + 12]
	bswap	eax
	JEPIT	eax, 0x1000, 0x10000, r10d
	mov	r10d, [rbx + PEER_windowSize]
	cmp	eax, r10d
	cmova	eax, r10d
	mov	[rbx + PEER_windowSize], eax
	mov	eax, [r13 + 20]
	bswap	eax
	mov	[rbx + PEER_incomingBandwidth], eax
	mov	eax, [r13 + 24]
	bswap	eax
	mov	[rbx + PEER_outgoingBandwidth], eax
	mov	A1, rbp
	mov	A2, rbx
	mov	A3, r12
	PANGGIL	enet_protocol_notify_connect
	xor	eax, eax
9:	LEPAS	32
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
8:	mov	dword ptr [rbx + PEER_eventData], 0
	mov	A1, rbp
	mov	A2, rbx
	mov	A3d, ZOMBI
	PANGGIL	enet_protocol_dispatch_state
	or	eax, -1
	jmp	9b
AKHIR enet_protocol_handle_verify_connect

FUNGSI enet_protocol_handle_incoming_commands
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	88
	PROLOG_SELESAI
	mov	rbp, A1
	mov	r15, A2
	mov	r12, [rbp + HOST_receivedData]
	xor	r10d, r10d
	cmp	byte ptr [rbp + HOST_usingNewPacketForServer], 0
	setne	r10b
	neg	r10
	and	r10d, 6
	lea	r13d, [r10 + 2]
	cmp	[rbp + HOST_receivedDataLength], r13
	jb	.Labaikan
	add	r12, r10
	movzx	eax, word ptr [r12]
	rol	ax, 8
	mov	r14d, eax
	mov	r11d, eax
	shr	r11d, 12
	and	r11d, 3
	mov	ecx, eax
	shr	ecx, 15
	lea	r13d, [r13 + rcx * 2]
	xor	ecx, ecx
	cmp	[rbp + HOST_checksum], rcx
	setne	cl
	lea	r13d, [r13 + rcx * 4]
	xor	ebx, ebx
	and	eax, 0xfff
	cmp	eax, PEER_ID_MAKSIMUM
	je	.Ltanpa_peer

	cmp	rax, [rbp + HOST_peerCount]
	jae	.Labaikan
	imul	rbx, rax, PEER_UKURAN
	add	rbx, [rbp + HOST_peers]
	mov	eax, [rbx + PEER_state]
	test	eax, eax
	jz	.Labaikan
	cmp	eax, ZOMBI
	je	.Labaikan
	mov	rax, [rbp + HOST_receivedAddress]
	mov	rcx, [rbp + HOST_receivedAddress + 8]
	mov	r8d, eax
	xor	rax, [rbx + PEER_address]
	jnz	2f
	xor	rcx, [rbx + PEER_address + 8]
	cmp	r8d, 1
	jne	1f
	test	cx, cx
	jz	3f
	jmp	2f
1:	test	rcx, rcx
	jnz	2f
	mov	rax, [rbp + HOST_receivedAddress + 14]
	cmp	rax, [rbx + PEER_address + 14]
	je	3f
2:	cmp	dword ptr [rbx + PEER_address], 1
	jne	.Labaikan
	cmp	dword ptr [rbx + PEER_address + ALAMAT_host], -1
	jne	.Labaikan
3:	cmp	word ptr [rbx + PEER_outgoingPeerID], PEER_ID_MAKSIMUM
	jae	4f
	cmp	r11b, [rbx + PEER_incomingSessionID]
	jne	.Labaikan

4:	test	r10d, r10d
	jz	.Ltanpa_peer
	movzx	eax, word ptr [r12 - 6]
	rol	ax, 8
	movzx	ecx, word ptr [r12 - 4]
	rol	cx, 8
	movzx	r10d, word ptr [rbp + HOST_address + ALAMAT_port]
	cmp	eax, r10d
	ja	.Labaikan
	xor	eax, ecx
	cmp	eax, r10d
	jne	.Labaikan

.Ltanpa_peer:
	test	r14d, 0x4000
	jz	6f
	mov	r10, [rbp + HOST_compressor + KOMPRESOR_decompress]
	mov	rax, [rbp + HOST_compressor + KOMPRESOR_context]
	test	rax, rax
	jz	.Labaikan
	test	r10, r10
	jz	.Labaikan
	mov	A1, rax
	mov	A2, [rbp + HOST_receivedData]
	add	A2, r13
	mov	A3, [rbp + HOST_receivedDataLength]
	sub	A3, r13
	lea	A4, [rbp + r13 + HOST_packetData + MTU_TERBESAR]
	mov	eax, MTU_TERBESAR
	sub	rax, r13
	ARG5Q	rax
	call	r10
	test	rax, rax
	jz	.Labaikan
	mov	ecx, MTU_TERBESAR
	sub	rcx, r13
	cmp	rax, rcx
	ja	.Labaikan
	add	rax, r13
	mov	[rbp + HOST_receivedDataLength], rax
	mov	r10, [rbp + HOST_receivedData]
	lea	r11, [rbp + HOST_packetData + MTU_TERBESAR]
	mov	[rbp + HOST_receivedData], r11
	mov	rcx, r13
5:	movzx	eax, word ptr [r10 + rcx - 2]
	mov	[r11 + rcx - 2], ax
	sub	rcx, 2
	jnz	5b

6:	mov	r10, [rbp + HOST_checksum]
	test	r10, r10
	jz	7f
	mov	r11, [rbp + HOST_receivedData]
	xor	eax, eax
	test	rbx, rbx
	jz	1f
	mov	eax, [rbx + PEER_connectID]
1:	mov	ecx, [r11 + r13 - 4]
	mov	[rsp + 72], ecx
	mov	[r11 + r13 - 4], eax
	mov	[rsp + 56 + BUF_DATA], r11
	mov	rax, [rbp + HOST_receivedDataLength]
	mov	[rsp + 56 + BUF_LEN], rax
	lea	A1, [rsp + 56]
	mov	A2d, 1
	call	r10
	cmp	eax, [rsp + 72]
	jne	.Labaikan

7:	test	rbx, rbx
	jz	8f
	movups	xmm0, [rbp + HOST_receivedAddress + ALAMAT_host]
	movups	[rbx + PEER_address + ALAMAT_host], xmm0
	movzx	eax, word ptr [rbp + HOST_receivedAddress + ALAMAT_port]
	mov	[rbx + PEER_address + ALAMAT_port], ax
	mov	eax, [rbp + HOST_receivedDataLength]
	add	[rbx + PEER_incomingDataTotal], eax
8:	add	r13, [rbp + HOST_receivedData]
	mov	[rsp + 48], r13

.Lperintah:
	mov	r13, [rsp + 48]
	mov	r10, [rbp + HOST_receivedData]
	add	r10, [rbp + HOST_receivedDataLength]
	lea	rcx, [r13 + 4]
	cmp	rcx, r10
	ja	.Lselesai
	movzx	eax, byte ptr [r13]
	and	eax, 15
	lea	r11, [rip + ukuran]
	movzx	ecx, byte ptr [r11 + rax]
	test	ecx, ecx
	jz	.Lselesai
	add	rcx, r13
	cmp	rcx, r10
	ja	.Lselesai
	mov	[rsp + 48], rcx
	test	rbx, rbx
	jnz	1f
	cmp	eax, 2
	jne	.Lselesai
1:	movzx	ecx, word ptr [r13 + 2]
	rol	cx, 8
	mov	[r13 + 2], cx

	mov	A1, rbp
	cmp	eax, 1
	je	.Lack
	cmp	eax, 3
	jbe	.Lsambung
	mov	A2, rbx
	mov	A3, r13
	lea	A4, [rsp + 48]
	cmp	eax, 6
	je	.Lreliable
	cmp	eax, 7
	je	.Lunreliable
	cmp	eax, 5
	je	.Lping
	cmp	eax, 8
	je	.Lpecahan
	cmp	eax, 9
	je	.Lbebas
	cmp	eax, 12
	je	.Lpecahan_unreliable
	cmp	eax, 10
	je	.Lbandwidth
	cmp	eax, 11
	je	.Lthrottle
	PANGGIL	enet_protocol_handle_disconnect
	jmp	.Lditangani
.Lack:	mov	A2, r15
	mov	A3, rbx
	mov	A4, r13
	PANGGIL	enet_protocol_handle_acknowledge
	jmp	.Lditangani
.Lsambung:
	jb	2f
	mov	A2, r15
	mov	A3, rbx
	mov	A4, r13
	PANGGIL	enet_protocol_handle_verify_connect
	jmp	.Lditangani
2:	test	rbx, rbx
	jnz	.Lselesai
	mov	A2, r12
	mov	A3, r13
	PANGGIL	enet_protocol_handle_connect
	mov	rbx, rax
	test	rax, rax
	jz	.Lselesai
	xor	eax, eax
	jmp	.Lditangani
.Lreliable:
	PANGGIL	enet_protocol_handle_send_reliable
	jmp	.Lditangani
.Lunreliable:
	PANGGIL	enet_protocol_handle_send_unreliable
	jmp	.Lditangani
.Lping:	PANGGIL	enet_protocol_handle_ping
	jmp	.Lditangani
.Lpecahan:
	PANGGIL	enet_protocol_handle_send_fragment
	jmp	.Lditangani
.Lbebas:
	PANGGIL	enet_protocol_handle_send_unsequenced
	jmp	.Lditangani
.Lpecahan_unreliable:
	PANGGIL	enet_protocol_handle_send_unreliable_fragment
	jmp	.Lditangani
.Lbandwidth:
	PANGGIL	enet_protocol_handle_bandwidth_limit
	jmp	.Lditangani
.Lthrottle:
	PANGGIL	enet_protocol_handle_throttle_configure

.Lditangani:
	test	eax, eax
	jnz	.Lselesai
	movzx	eax, byte ptr [r13]
	test	al, al
	jns	.Lperintah
	test	r14d, 0x8000
	jz	.Lselesai
	mov	ecx, [rbx + PEER_state]
	cmp	ecx, TERSAMBUNG
	je	3f
	mov	edx, 0x285
	bt	edx, ecx
	jc	.Lperintah
	cmp	ecx, MENGAKUI_PUTUS
	jne	3f
	and	eax, 15
	cmp	eax, 4
	jne	.Lperintah
3:	mov	A1, rbx
	mov	A2, r13
	movzx	A3d, word ptr [r12 + 2]
	rol	A3w, 8
	PANGGIL	enet_peer_queue_acknowledgement
	jmp	.Lperintah

.Lselesai:
	xor	eax, eax
	test	r15, r15
	jz	9f
	cmp	dword ptr [r15 + EVENT_type], eax
	setne	al
9:	INGAT
	LEPAS	88
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
	LANJUT
.Labaikan:
	xor	eax, eax
	jmp	9b
AKHIR enet_protocol_handle_incoming_commands

FUNGSI enet_protocol_receive_incoming_commands
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	RUANG	48
	PROLOG_SELESAI
	mov	rbp, A1
	mov	r12, A2
	mov	ebx, 256
1:	lea	rax, [rbp + HOST_packetData]
	mov	[rsp + 32 + BUF_DATA], rax
	mov	qword ptr [rsp + 32 + BUF_LEN], MTU_TERBESAR
	SOKET_KE_A1 rbp
	lea	A2, [rbp + HOST_receivedAddress]
	lea	A3, [rsp + 32]
	mov	A4d, 1
	PANGGIL	enet_socket_receive
	cmp	eax, -2
	je	4f
	test	eax, eax
	js	8f
	jz	9f
	lea	r10, [rbp + HOST_packetData]
	mov	[rbp + HOST_receivedData], r10
	mov	ecx, eax
	mov	[rbp + HOST_receivedDataLength], rcx
	add	[rbp + HOST_totalReceivedData], eax
	inc	dword ptr [rbp + HOST_totalReceivedPackets]
	mov	r10, [rbp + HOST_intercept]
	test	r10, r10
	jz	2f
	mov	A1, rbp
	mov	A2, r12
	call	r10
	cmp	eax, -1
	je	8f
	cmp	eax, 1
	jne	2f
	test	r12, r12
	jz	4f
	cmp	dword ptr [r12 + EVENT_type], 0
	jne	7f
	jmp	4f
2:	mov	A1, rbp
	mov	A2, r12
	PANGGIL	enet_protocol_handle_incoming_commands
	test	eax, eax
	jnz	7f
4:	dec	ebx
	jnz	1b
	xor	eax, eax
	jmp	9f
7:	mov	eax, 1
9:	LEPAS	48
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
8:	or	eax, -1
	jmp	9b
AKHIR enet_protocol_receive_incoming_commands

.macro BUKA_DATAGRAM
	mov	rax, [rbp + HOST_commandCount]
	lea	rax, [rax + rax * 2]
	shl	rax, 4
	lea	r12, [rbp + rax + HOST_commands]
	mov	rax, [rbp + HOST_bufferCount]
	shl	rax, 4
	lea	r13, [rbp + rax + HOST_buffers]
.endm
.macro TUTUP_DATAGRAM
	sub	r12, rbp
	lea	eax, [r12 - HOST_commands]
	shr	eax, 4
	imul	eax, eax, 43691
	shr	eax, 17
	mov	[rbp + HOST_commandCount], rax
	sub	r13, rbp
	lea	eax, [r13 - HOST_buffers]
	shr	eax, 4
	mov	[rbp + HOST_bufferCount], rax
.endm

FUNGSI enet_protocol_send_acknowledgements
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	32
	PROLOG_SELESAI
	mov	rbp, A1
	mov	rbx, A2
	BUKA_DATAGRAM
	mov	r14, [rbx + PEER_acknowledgements]
	jmp	3f
1:	lea	rax, [rbp + HOST_commands + PERINTAH_TERBANYAK * 48]
	cmp	r12, rax
	jae	4f
	lea	rax, [rbp + HOST_bufferCount]
	cmp	r13, rax
	jae	4f
	mov	eax, [rbx + PEER_mtu]
	sub	rax, [rbp + HOST_packetSize]
	cmp	rax, 8
	jb	4f
	mov	[r13 + BUF_DATA], r12
	mov	qword ptr [r13 + BUF_LEN], 8
	add	qword ptr [rbp + HOST_packetSize], 8
	movzx	eax, byte ptr [r14 + ACK_command + 1]
	shl	eax, 8
	inc	eax
	movzx	ecx, word ptr [r14 + ACK_command + 2]
	rol	cx, 8
	mov	r10d, ecx
	shl	ecx, 16
	or	eax, ecx
	mov	[r12], eax
	mov	eax, [r14 + ACK_sentTime]
	rol	ax, 8
	shl	eax, 16
	or	eax, r10d
	mov	[r12 + 4], eax
	mov	al, [r14 + ACK_command]
	and	al, 15
	cmp	al, 4
	jne	2f
	mov	A1, rbp
	mov	A2, rbx
	mov	A3d, ZOMBI
	PANGGIL	enet_protocol_dispatch_state
2:	mov	A1, r14
	mov	r14, [r14]
	COPOT	A1, r10, r11
	PANGGIL	enet_free
	add	r12, 48
	add	r13, 16
3:	lea	rax, [rbx + PEER_acknowledgements]
	cmp	r14, rax
	jne	1b
	jmp	5f
4:	or	byte ptr [rbx + PEER_flags], KIRIM_LAGI
5:	TUTUP_DATAGRAM
	LEPAS	32
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR enet_protocol_send_acknowledgements

FUNGSI enet_protocol_check_timeouts
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	32
	PROLOG_SELESAI
	mov	r12, A1
	mov	rbx, A2
	mov	r15, [rbx + PEER_sentReliableCommands]
	mov	r13, [rbx + PEER_outgoingCommands]
	mov	r14, [rbx + PEER_outgoingSendReliableCommands]
	mov	r8, A3
	jmp	7f
1:	mov	rax, r15
	mov	r15, [r15]
	mov	r11d, [r12 + HOST_serviceTime]
	mov	r9d, [rax + KELUAR_sentTime]
	mov	r10d, r11d
	SELISIH	r10d, r9d
	cmp	r10d, [rax + KELUAR_roundTripTimeout]
	jb	7f
	mov	edx, [rbx + PEER_earliestTimeout]
	test	edx, edx
	jz	2f
	mov	r10d, r9d
	sub	r10d, edx
	cmp	r10d, BATAS_WAKTU
	jb	3f
2:	mov	[rbx + PEER_earliestTimeout], r9d
	mov	edx, r9d
	test	edx, edx
	jz	4f
3:	mov	r10d, r11d
	SELISIH	r10d, edx
	cmp	r10d, [rbx + PEER_timeoutMaximum]
	jae	8f
	movzx	ecx, word ptr [rax + KELUAR_sendAttempts]
	dec	ecx
	mov	edx, 1
	shl	edx, cl
	cmp	edx, [rbx + PEER_timeoutLimit]
	jb	4f
	cmp	r10d, [rbx + PEER_timeoutMinimum]
	jae	8f
4:	inc	dword ptr [rbx + PEER_packetsLost]
	shl	dword ptr [rax + KELUAR_roundTripTimeout], 1
	COPOT	rax, r10, r11
	mov	r10, r13
	cmp	qword ptr [rax + KELUAR_packet], 0
	je	5f
	movzx	r11d, word ptr [rax + KELUAR_fragmentLength]
	sub	[rbx + PEER_reliableDataInTransit], r11d
	mov	r10, r14
5:	SISIP	r10, rax, r11
	lea	rax, [rbx + PEER_sentReliableCommands]
	cmp	r15, [rax]
	jne	7f
	cmp	r15, rax
	je	7f
	mov	r10d, [r15 + KELUAR_sentTime]
	add	r10d, [r15 + KELUAR_roundTripTimeout]
	mov	[rbx + PEER_nextTimeout], r10d
7:	lea	rax, [rbx + PEER_sentReliableCommands]
	cmp	r15, rax
	jne	1b
	xor	eax, eax
	jmp	9f
8:	mov	rax, r8
	mov	A1, r12
	mov	A2, rbx
	mov	A3, rax
	PANGGIL	enet_protocol_notify_disconnect
	mov	eax, 1
9:	LEPAS	32
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR enet_protocol_check_timeouts

FUNGSI enet_protocol_check_outgoing_commands
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	72
	PROLOG_SELESAI
	mov	rbp, A1
	mov	rbx, A2
	mov	[rsp + 32], A3
	mov	dword ptr [rsp + 40], 1
	mov	dword ptr [rsp + 44], 0
	BUKA_DATAGRAM
	mov	r14, [rbx + PEER_outgoingCommands]
	mov	r15, [rbx + PEER_outgoingSendReliableCommands]
	.p2align 4
.Lpilih:
	lea	rax, [rbx + PEER_outgoingCommands]
	lea	rdx, [rbx + PEER_outgoingSendReliableCommands]
	cmp	r14, rax
	je	1f
	cmp	r15, rdx
	je	2f
	mov	ecx, [r15 + KELUAR_queueTime]
	sub	ecx, [r14 + KELUAR_queueTime]
	cmp	ecx, BATAS_WAKTU
	jae	3f
2:	mov	r10, r14
	mov	r14, [r14]
	jmp	4f
1:	cmp	r15, rdx
	je	.Lpenuh_dicek
3:	mov	r10, r15
	mov	r15, [r15]

4:	movzx	r11d, byte ptr [r10 + KELUAR_command]
	xor	r8d, r8d
	test	r11b, r11b
	jns	6f
	movzx	edx, word ptr [r10 + KELUAR_reliableSequenceNumber]
	mov	ecx, edx
	shr	ecx, 12
	movzx	eax, byte ptr [r10 + KELUAR_command + 1]
	cmp	rax, [rbx + PEER_channelCount]
	jae	5f
	lea	r8, [rax + rax * 4]
	shl	r8, 4
	add	r8, [rbx + PEER_channels]
	cmp	dword ptr [rsp + 44], 0
	jne	.Lpilih
	cmp	word ptr [r10 + KELUAR_sendAttempts], 0
	jne	5f
	test	edx, 0xfff
	jnz	5f
	lea	eax, [rcx + 15]
	and	eax, 15
	cmp	word ptr [r8 + rax * 2 + KANAL_reliableWindows], 0x1000
	jae	.Ljendela_penuh
	mov	eax, 0x3ff
	shl	eax, cl
	mov	edx, eax
	shr	edx, 16
	or	eax, edx
	test	[r8 + KANAL_usedReliableWindows], ax
	jnz	.Ljendela_penuh
5:	cmp	qword ptr [r10 + KELUAR_packet], 0
	je	6f
	mov	eax, [rbx + PEER_windowSize]
	imul	eax, [rbx + PEER_packetThrottle]
	shr	eax, 5
	mov	edx, [rbx + PEER_mtu]
	cmp	eax, edx
	cmovb	eax, edx
	movzx	edx, word ptr [r10 + KELUAR_fragmentLength]
	add	edx, [rbx + PEER_reliableDataInTransit]
	cmp	edx, eax
	ja	.Ltunggu_ack
	mov	dword ptr [rsp + 40], 0

6:	mov	eax, r11d
	and	eax, 15
	lea	rdx, [rip + ukuran]
	movzx	r9d, byte ptr [rdx + rax]
	lea	rax, [rbp + HOST_commands + PERINTAH_TERBANYAK * 48]
	cmp	r12, rax
	jae	.Lpenuh
	lea	rax, [rbp + HOST_bufferCount - 16]
	cmp	r13, rax
	jae	.Lpenuh
	mov	eax, [rbx + PEER_mtu]
	sub	rax, [rbp + HOST_packetSize]
	cmp	rax, r9
	jb	.Lpenuh
	cmp	qword ptr [r10 + KELUAR_packet], 0
	je	7f
	movzx	edx, word ptr [r10 + KELUAR_fragmentLength]
	add	edx, r9d
	cmp	ax, dx
	jb	.Lpenuh
7:	test	r11b, r11b
	jns	.Lunreliable_keluar

	cmp	word ptr [r10 + KELUAR_sendAttempts], 0
	jne	8f
	test	r8, r8
	jz	8f
	movzx	eax, word ptr [r8 + KANAL_usedReliableWindows]
	bts	eax, ecx
	mov	[r8 + KANAL_usedReliableWindows], ax
	inc	word ptr [r8 + rcx * 2 + KANAL_reliableWindows]
8:	inc	word ptr [r10 + KELUAR_sendAttempts]
	mov	eax, [r10 + KELUAR_roundTripTimeout]
	test	eax, eax
	jnz	9f
	mov	eax, [rbx + PEER_roundTripTimeVariance]
	mov	edx, [rbx + PEER_roundTripTime]
	lea	eax, [rdx + rax * 4]
	mov	[r10 + KELUAR_roundTripTimeout], eax
9:	mov	ecx, [rbp + HOST_serviceTime]
	lea	rdx, [rbx + PEER_sentReliableCommands]
	cmp	[rdx], rdx
	jne	10f
	add	eax, ecx
	mov	[rbx + PEER_nextTimeout], eax
10:	mov	[r10 + KELUAR_sentTime], ecx
	COPOT	r10, rax, rcx
	SISIP	rdx, r10, rax
	or	byte ptr [rbp + HOST_headerFlags + 1], 0x80
	movzx	eax, word ptr [r10 + KELUAR_fragmentLength]
	add	[rbx + PEER_reliableDataInTransit], eax
	jmp	.Lsalin

.Lunreliable_keluar:
	mov	rdx, [r10 + KELUAR_packet]
	test	rdx, rdx
	jz	11f
	cmp	dword ptr [r10 + KELUAR_fragmentOffset], 0
	jne	11f
	mov	eax, [rbx + PEER_packetThrottleCounter]
	add	eax, 7
	and	eax, 31
	mov	[rbx + PEER_packetThrottleCounter], eax
	cmp	eax, [rbx + PEER_packetThrottle]
	ja	.Lbuang
11:	COPOT	r10, rax, rcx
	test	rdx, rdx
	jz	.Lsalin
	mov	rdx, [rsp + 32]
	SISIP	rdx, r10, rax

.Lsalin:
	movups	xmm0, [r10 + KELUAR_command]
	movups	xmm1, [r10 + KELUAR_command + 16]
	movups	xmm2, [r10 + KELUAR_command + 32]
	movups	[r12], xmm0
	movups	[r12 + 16], xmm1
	movups	[r12 + 32], xmm2
	mov	[r13 + BUF_DATA], r12
	mov	[r13 + BUF_LEN], r9
	mov	rdx, [r10 + KELUAR_packet]
	test	rdx, rdx
	jz	12f
	mov	eax, [r10 + KELUAR_fragmentOffset]
	add	rax, [rdx + PAKET_data]
	movzx	ecx, word ptr [r10 + KELUAR_fragmentLength]
	mov	[r13 + 16 + BUF_DATA], rax
	mov	[r13 + 16 + BUF_LEN], rcx
	add	r9, rcx
	add	[rbp + HOST_packetSize], r9
	inc	dword ptr [rbx + PEER_packetsSent]
	add	r12, 48
	add	r13, 32
	jmp	.Lpilih
12:	add	[rbp + HOST_packetSize], r9
	inc	dword ptr [rbx + PEER_packetsSent]
	add	r12, 48
	add	r13, 16
	test	r11b, r11b
	js	.Lpilih
	mov	A1, r10
	PANGGIL	enet_free
	jmp	.Lpilih

.Ljendela_penuh:
	mov	dword ptr [rsp + 44], 1
.Ltunggu_ack:
	lea	r15, [rbx + PEER_outgoingSendReliableCommands]
	jmp	.Lpilih

.Lbuang:
	mov	eax, [r10 + KELUAR_reliableSequenceNumber]
	mov	[rsp + 48], eax
	mov	[rsp + 56], r10
13:	mov	r10, [rsp + 56]
	mov	A1, [r10 + KELUAR_packet]
	test	A1, A1
	jz	14f
	dec	qword ptr [A1 + PAKET_referenceCount]
	jnz	14f
	PANGGIL	enet_packet_destroy
14:	mov	A1, [rsp + 56]
	COPOT	A1, rax, r10
	PANGGIL	enet_free
	lea	rax, [rbx + PEER_outgoingCommands]
	cmp	r14, rax
	je	.Lpilih
	mov	eax, [r14 + KELUAR_reliableSequenceNumber]
	cmp	eax, [rsp + 48]
	jne	.Lpilih
	mov	[rsp + 56], r14
	mov	r14, [r14]
	jmp	13b

.Lpenuh:
	or	byte ptr [rbx + PEER_flags], KIRIM_LAGI
.Lpenuh_dicek:
	TUTUP_DATAGRAM
	cmp	dword ptr [rbx + PEER_state], PUTUS_NANTI
	jne	15f
	mov	A1, rbx
	PANGGIL	enet_peer_has_outgoing_commands
	test	eax, eax
	jnz	15f
	mov	rax, [rsp + 32]
	cmp	[rax], rax
	jne	15f
	mov	A1, rbx
	mov	A2d, [rbx + PEER_eventData]
	PANGGIL	enet_peer_disconnect
15:	mov	eax, [rsp + 40]
	LEPAS	72
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR enet_protocol_check_outgoing_commands

#define KEPALA 48
#define TERKIRIM 64
FUNGSI enet_protocol_send_outgoing_commands
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	104
	PROLOG_SELESAI
	mov	rbp, A1
	mov	[rsp + 80], A2
	mov	[rsp + 88], A3d
	lea	rax, [rsp + TERKIRIM]
	KOSONGKAN rax
	lea	r12, [rsp + KEPALA]
	mov	r13d, 4
	cmp	byte ptr [rbp + HOST_usingNewPacket], 0
	je	1f
	lea	r12, [rsp + KEPALA + 6]
	mov	r13d, 10
	mov	A1, rbp
	PANGGIL	enet_host_random
	mov	r10, [rbp + HOST_peers]
	movzx	r10d, word ptr [r10 + PEER_address + ALAMAT_port]
	lea	ecx, [r10 + 1]
	xor	edx, edx
	div	ecx
	xor	r10d, edx
	rol	dx, 8
	rol	r10w, 8
	mov	[rsp + KEPALA], dx
	mov	[rsp + KEPALA + 2], r10w
	mov	A1, rbp
	PANGGIL	enet_host_random
	and	eax, 0x61d2
	or	eax, 0x920d
	rol	ax, 8
	mov	[rsp + KEPALA + 4], ax
1:	mov	qword ptr [rsp + 92], 0

.Lputaran:
	mov	rbx, [rbp + HOST_peers]
	imul	r15, [rbp + HOST_peerCount], PEER_UKURAN
	add	r15, rbx
	jmp	.Lpeer_cek
.Lpeer:	mov	eax, [rbx + PEER_state]
	test	eax, eax
	jz	.Lpeer_lewat
	cmp	eax, ZOMBI
	je	.Lpeer_lewat
	cmp	dword ptr [rsp + 92], 0
	je	2f
	test	byte ptr [rbx + PEER_flags], KIRIM_LAGI
	jz	.Lpeer_lewat
2:	and	byte ptr [rbx + PEER_flags], ~KIRIM_LAGI
	xor	eax, eax
	mov	[rbp + HOST_headerFlags], ax
	mov	[rbp + HOST_commandCount], rax
	mov	qword ptr [rbp + HOST_bufferCount], 1
	mov	[rbp + HOST_packetSize], r13

	lea	rax, [rbx + PEER_acknowledgements]
	cmp	[rax], rax
	je	3f
	mov	A1, rbp
	mov	A2, rbx
	PANGGIL	enet_protocol_send_acknowledgements

3:	lea	rax, [rbx + PEER_sentReliableCommands]
	cmp	[rax], rax
	je	4f
	cmp	dword ptr [rsp + 88], 0
	je	4f
	mov	eax, [rbp + HOST_serviceTime]
	sub	eax, [rbx + PEER_nextTimeout]
	cmp	eax, BATAS_WAKTU
	jae	4f
	mov	A1, rbp
	mov	A2, rbx
	mov	A3, [rsp + 80]
	PANGGIL	enet_protocol_check_timeouts
	cmp	eax, 1
	jne	4f
	mov	r10, [rsp + 80]
	test	r10, r10
	jz	.Lpeer_selesai
	cmp	dword ptr [r10 + EVENT_type], 0
	jne	.Lkirim_keluar
	jmp	.Lpeer_selesai

4:	lea	rax, [rbx + PEER_outgoingCommands]
	cmp	[rax], rax
	jne	5f
	sub	rax, 16
	cmp	[rax], rax
	je	6f
5:	mov	A1, rbp
	mov	A2, rbx
	lea	A3, [rsp + TERKIRIM]
	PANGGIL	enet_protocol_check_outgoing_commands
	test	eax, eax
	jz	7f
6:	lea	rax, [rbx + PEER_sentReliableCommands]
	cmp	[rax], rax
	jne	7f
	mov	eax, [rbp + HOST_serviceTime]
	SELISIH	eax, [rbx + PEER_lastReceiveTime]
	cmp	eax, [rbx + PEER_pingInterval]
	jb	7f
	mov	eax, [rbx + PEER_mtu]
	sub	rax, [rbp + HOST_packetSize]
	cmp	rax, 4
	jb	7f
	mov	A1, rbx
	PANGGIL	enet_peer_ping
	mov	A1, rbp
	mov	A2, rbx
	lea	A3, [rsp + TERKIRIM]
	PANGGIL	enet_protocol_check_outgoing_commands
7:	cmp	qword ptr [rbp + HOST_commandCount], 0
	je	.Lpeer_selesai

	mov	r9d, [rbp + HOST_serviceTime]
	mov	eax, [rbx + PEER_packetLossEpoch]
	test	eax, eax
	jz	9f
	mov	r10d, r9d
	SELISIH	r10d, eax
	cmp	r10d, 10000
	jb	10f
	mov	ecx, [rbx + PEER_packetsSent]
	test	ecx, ecx
	jz	10f
	mov	eax, [rbx + PEER_packetsLost]
	shl	eax, 16
	xor	edx, edx
	div	ecx
	mov	ecx, [rbx + PEER_packetLoss]
	mov	r10d, eax
	sub	r10d, ecx
	jae	8f
	neg	r10d
8:	mov	edx, [rbx + PEER_packetLossVariance]
	lea	edx, [rdx + rdx * 2]
	add	edx, r10d
	shr	edx, 2
	mov	[rbx + PEER_packetLossVariance], edx
	lea	edx, [rcx * 8]
	sub	edx, ecx
	add	eax, edx
	shr	eax, 3
	mov	[rbx + PEER_packetLoss], eax
	mov	qword ptr [rbx + PEER_packetsSent], 0
9:	mov	[rbx + PEER_packetLossEpoch], r9d

10:	lea	rax, [rsp + KEPALA]
	mov	[rbp + HOST_buffers + BUF_DATA], rax
	lea	rax, [r13 - 2]
	test	byte ptr [rbp + HOST_headerFlags + 1], 0x80
	jz	11f
	mov	ecx, r9d
	rol	cx, 8
	mov	[r12 + 2], cx
	mov	rax, r13
11:	mov	[rbp + HOST_buffers + BUF_LEN], rax

	xor	r14d, r14d
	mov	r10, [rbp + HOST_compressor + KOMPRESOR_context]
	mov	r11, [rbp + HOST_compressor + KOMPRESOR_compress]
	test	r10, r10
	jz	12f
	test	r11, r11
	jz	12f
	mov	rax, [rbp + HOST_packetSize]
	sub	rax, 4
	ARG6Q	rax
	lea	r10, [rbp + HOST_packetData + MTU_TERBESAR]
	ARG5Q	r10
	mov	A4, rax
	mov	A3, [rbp + HOST_bufferCount]
	dec	A3
	lea	A2, [rbp + HOST_buffers + 16]
	mov	A1, [rbp + HOST_compressor + KOMPRESOR_context]
	call	r11
	mov	rcx, [rbp + HOST_packetSize]
	sub	rcx, 4
	cmp	rax, rcx
	jae	12f
	test	rax, rax
	jz	12f
	mov	r14, rax
	or	byte ptr [rbp + HOST_headerFlags + 1], 0x40

12:	movzx	eax, word ptr [rbp + HOST_headerFlags]
	movzx	ecx, word ptr [rbx + PEER_outgoingPeerID]
	xor	r10d, r10d
	cmp	ecx, PEER_ID_MAKSIMUM
	jae	13f
	movzx	edx, byte ptr [rbx + PEER_outgoingSessionID]
	shl	edx, 12
	or	eax, edx
	mov	[rbp + HOST_headerFlags], ax
	mov	r10d, [rbx + PEER_connectID]
13:	or	eax, ecx
	rol	ax, 8
	mov	[r12], ax

	mov	r11, [rbp + HOST_checksum]
	test	r11, r11
	jz	14f
	mov	rax, [rbp + HOST_buffers + BUF_LEN]
	mov	[rsp + rax + KEPALA], r10d
	add	rax, 4
	mov	[rbp + HOST_buffers + BUF_LEN], rax
	lea	A1, [rbp + HOST_buffers]
	mov	A2, [rbp + HOST_bufferCount]
	call	r11
	mov	rcx, [rbp + HOST_buffers + BUF_LEN]
	mov	[rsp + rcx + KEPALA - 4], eax
14:	test	r14, r14
	jz	15f
	lea	rax, [rbp + HOST_packetData + MTU_TERBESAR]
	mov	[rbp + HOST_buffers + 16 + BUF_DATA], rax
	mov	[rbp + HOST_buffers + 16 + BUF_LEN], r14
	mov	qword ptr [rbp + HOST_bufferCount], 2

15:	mov	eax, [rbp + HOST_serviceTime]
	mov	[rbx + PEER_lastSendTime], eax
	SOKET_KE_A1 rbp
	lea	A2, [rbx + PEER_address]
	lea	A3, [rbp + HOST_buffers]
	mov	A4, [rbp + HOST_bufferCount]
	PANGGIL	enet_socket_send
	mov	r14d, eax
	mov	A1, rbx
	lea	A2, [rsp + TERKIRIM]
	PANGGIL	enet_protocol_remove_sent_unreliable_commands
	test	r14d, r14d
	js	.Lkirim_gagal
	add	[rbp + HOST_totalSentData], r14d
	inc	dword ptr [rbp + HOST_totalSentPackets]

.Lpeer_selesai:
	test	byte ptr [rbx + PEER_flags], KIRIM_LAGI
	jz	.Lpeer_lewat
	mov	eax, [rsp + 92]
	inc	eax
	mov	[rsp + 96], eax
.Lpeer_lewat:
	add	rbx, PEER_UKURAN
.Lpeer_cek:
	cmp	rbx, r15
	jb	.Lpeer
	mov	eax, [rsp + 92]
	inc	eax
	mov	[rsp + 92], eax
	cmp	eax, [rsp + 96]
	jle	.Lputaran
	xor	eax, eax
.Lkirim_keluar:
	INGAT
	LEPAS	104
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
	LANJUT
.Lkirim_gagal:
	or	eax, -1
	jmp	.Lkirim_keluar
AKHIR enet_protocol_send_outgoing_commands

FUNGSI enet_host_flush
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	PANGGIL	enet_time_get
	mov	[rbx + HOST_serviceTime], eax
	mov	A1, rbx
	xor	A2d, A2d
	xor	A3d, A3d
	LEPAS	32
	PULIH	rbx
	LOMPAT	enet_protocol_send_outgoing_commands
AKHIR enet_host_flush

FUNGSI enet_host_check_events
	PROLOG_SELESAI
	xor	eax, eax
	test	A2, A2
	jz	1f
	mov	[A2 + EVENT_type], eax
	mov	[A2 + EVENT_peer], rax
	mov	[A2 + EVENT_packet], rax
	LOMPAT	enet_protocol_dispatch_incoming_commands
1:	dec	eax
	ret
AKHIR enet_host_check_events

FUNGSI enet_host_service
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	48
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	mov	r13d, A3d
	test	r12, r12
	jz	1f
	xor	eax, eax
	mov	[r12 + EVENT_type], eax
	mov	[r12 + EVENT_peer], rax
	mov	[r12 + EVENT_packet], rax
	PANGGIL	enet_protocol_dispatch_incoming_commands
	test	eax, eax
	jnz	9f
1:	PANGGIL	enet_time_get
	mov	[rbx + HOST_serviceTime], eax
	add	r13d, eax

2:	mov	eax, [rbx + HOST_serviceTime]
	SELISIH	eax, [rbx + HOST_bandwidthThrottleEpoch]
	cmp	eax, 1000
	jb	3f
	mov	A1, rbx
	PANGGIL	enet_host_bandwidth_throttle
3:	mov	A1, rbx
	mov	A2, r12
	mov	A3d, 1
	PANGGIL	enet_protocol_send_outgoing_commands
	test	eax, eax
	jnz	9f
	mov	A1, rbx
	mov	A2, r12
	PANGGIL	enet_protocol_receive_incoming_commands
	test	eax, eax
	jnz	9f
	mov	A1, rbx
	mov	A2, r12
	mov	A3d, 1
	PANGGIL	enet_protocol_send_outgoing_commands
	test	eax, eax
	jnz	9f
	test	r12, r12
	jz	4f
	mov	A1, rbx
	mov	A2, r12
	PANGGIL	enet_protocol_dispatch_incoming_commands
	test	eax, eax
	jnz	9f
4:	mov	eax, [rbx + HOST_serviceTime]
	sub	eax, r13d
	cmp	eax, BATAS_WAKTU
	jb	8f
5:	PANGGIL	enet_time_get
	mov	[rbx + HOST_serviceTime], eax
	mov	r10d, eax
	sub	eax, r13d
	cmp	eax, BATAS_WAKTU
	jb	8f
	mov	dword ptr [rsp + 40], 6
	mov	eax, r13d
	sub	eax, r10d
	mov	A3d, eax
	SOKET_KE_A1 rbx
	lea	A2, [rsp + 40]
	PANGGIL	enet_socket_wait
	test	eax, eax
	jnz	7f
	test	byte ptr [rsp + 40], 4
	jnz	5b
	PANGGIL	enet_time_get
	mov	[rbx + HOST_serviceTime], eax
	test	byte ptr [rsp + 40], 2
	jnz	2b
8:	xor	eax, eax
9:	LEPAS	48
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
7:	or	eax, -1
	jmp	9b
AKHIR enet_host_service

	.section .rdata,"dr"
ukuran:	.byte	0, 8, 48, 44, 8, 4, 6, 8, 24, 8, 12, 16, 24, 0, 0, 0
