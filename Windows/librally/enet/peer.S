#include "enet/macros.inc"
#include "enet/structs.inc"

.macro TANDAI_DIBAGI peer, s1, s2
	test	byte ptr [\peer + PEER_flags], PERLU_DIBAGI
	jnz	.Lsudah\@
	or	byte ptr [\peer + PEER_flags], PERLU_DIBAGI
	mov	\s1, [\peer + PEER_host]
	add	\s1, HOST_dispatchQueue
	SISIP	\s1, \peer, \s2
.Lsudah\@:
.endm

FUNGSI enet_peer_throttle_configure
	RUANG	104
	PROLOG_SELESAI
	mov	[A1 + PEER_packetThrottleInterval], A2d
	mov	[A1 + PEER_packetThrottleAcceleration], A3d
	mov	[A1 + PEER_packetThrottleDeceleration], A4d
	bswap	A2d
	bswap	A3d
	bswap	A4d
	mov	dword ptr [rsp + CMD], 0xff8b
	mov	[rsp + CMD + 4], A2d
	mov	[rsp + CMD + 8], A3d
	mov	[rsp + CMD + 12], A4d
	ANTRE_PERINTAH
	LEPAS	104
	ret
AKHIR enet_peer_throttle_configure

FUNGSI enet_peer_throttle
	PROLOG_SELESAI
	mov	r10d, [A1 + PEER_lastRoundTripTime]
	mov	r11d, [A1 + PEER_lastRoundTripTimeVariance]
	xor	eax, eax
	cmp	r10d, r11d
	jbe	3f
	cmp	A2d, r10d
	ja	1f
	mov	r10d, [A1 + PEER_packetThrottle]
	add	r10d, [A1 + PEER_packetThrottleAcceleration]
	mov	r11d, [A1 + PEER_packetThrottleLimit]
	cmp	r10d, r11d
	cmova	r10d, r11d
	mov	[A1 + PEER_packetThrottle], r10d
	inc	eax
	ret
1:	lea	r10d, [r10 + r11 * 2]
	cmp	A2d, r10d
	jbe	2f
	mov	r10d, [A1 + PEER_packetThrottle]
	sub	r10d, [A1 + PEER_packetThrottleDeceleration]
	cmovb	r10d, eax
	mov	[A1 + PEER_packetThrottle], r10d
	dec	eax
2:	ret
3:	mov	r10d, [A1 + PEER_packetThrottleLimit]
	mov	[A1 + PEER_packetThrottle], r10d
	ret
AKHIR enet_peer_throttle

FUNGSI enet_peer_send
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	72
	PROLOG_SELESAI
	mov	rbx, A1
	movzx	r13d, A2b
	mov	r12, A3
	cmp	dword ptr [rbx + PEER_state], TERSAMBUNG
	jne	8f
	cmp	r13, [rbx + PEER_channelCount]
	jae	8f
	mov	r10, [rbx + PEER_host]
	mov	r11, [r12 + PAKET_dataLength]
	cmp	r11, [r10 + HOST_maximumPacketSize]
	ja	8f
	lea	r14, [r13 + r13 * 4]
	shl	r14, 4
	add	r14, [rbx + PEER_channels]
	mov	eax, [rbx + PEER_mtu]
	lea	rbp, [rax - 28]
	sub	rax, 34
	cmp	byte ptr [r10 + HOST_usingNewPacket], 0
	cmovne	rbp, rax
	xor	eax, eax
	cmp	[r10 + HOST_checksum], rax
	setne	al
	shl	eax, 2
	sub	rbp, rax
	mov	r10d, [r12 + PAKET_flags]
	cmp	r11, rbp
	ja	10f

	mov	r15d, r11d
	movzx	eax, r11w
	rol	ax, 8
	mov	ebp, eax
	mov	eax, r10d
	and	eax, 3
	cmp	eax, 2
	mov	eax, 0x49
	je	2f
	mov	eax, 7
	test	r10b, 1
	jnz	1f
	cmp	word ptr [r14 + KANAL_outgoingUnreliableSequenceNumber], 0xffff
	jne	2f
1:	mov	eax, 0x86
	jmp	3f
2:	shl	ebp, 16
3:	shl	r13d, 8
	or	r13d, eax
	mov	A1d, KELUAR_UKURAN
	PANGGIL	enet_malloc
	test	rax, rax
	jz	8f
	mov	[rax + KELUAR_packet], r12
	mov	dword ptr [rax + KELUAR_fragmentOffset], 0
	mov	[rax + KELUAR_fragmentLength], r15w
	mov	[rax + KELUAR_command], r13d
	mov	[rax + KELUAR_command + 4], ebp
	inc	qword ptr [r12 + PAKET_referenceCount]
	mov	A1, rbx
	mov	A2, rax
	PANGGIL	enet_peer_setup_outgoing_command
7:	xor	eax, eax
9:	INGAT
	LEPAS	72
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
	LANJUT
8:	or	eax, -1
	jmp	9b

10:	lea	rax, [r11 + rbp - 1]
	xor	edx, edx
	div	rbp
	cmp	eax, PECAHAN_TERBANYAK
	ja	8b
	mov	r15d, eax
	shl	r13d, 8
	and	r10d, 9
	cmp	r10d, 8
	jne	11f
	movzx	eax, word ptr [r14 + KANAL_outgoingUnreliableSequenceNumber]
	cmp	eax, 0xffff
	je	11f
	or	r13d, 0x0c
	jmp	12f
11:	movzx	eax, word ptr [r14 + KANAL_outgoingReliableSequenceNumber]
	or	r13d, 0x88
12:	inc	eax
	rol	ax, 8
	movzx	eax, ax
	mov	[rsp + 40], r13d
	mov	[rsp + 44], eax
	bswap	r15d
	lea	rax, [rsp + 48]
	mov	[rsp + 56], rax
	mov	qword ptr [rsp + 48], 0
	xor	r13d, r13d
	xor	r14d, r14d
13:	mov	rax, [r12 + PAKET_dataLength]
	sub	rax, r13
	jbe	14f
	cmp	rax, rbp
	cmovb	rbp, rax
	mov	A1d, KELUAR_UKURAN
	PANGGIL	enet_malloc
	test	rax, rax
	jz	16f
	mov	[rax + KELUAR_packet], r12
	mov	[rax + KELUAR_fragmentOffset], r13d
	mov	[rax + KELUAR_fragmentLength], bp
	mov	ecx, [rsp + 40]
	mov	[rax + KELUAR_command], ecx
	movzx	ecx, bp
	rol	cx, 8
	shl	ecx, 16
	or	ecx, [rsp + 44]
	mov	[rax + KELUAR_command + 4], ecx
	mov	[rax + KELUAR_command + 8], r15d
	mov	ecx, r14d
	bswap	ecx
	mov	[rax + KELUAR_command + 12], ecx
	mov	ecx, [r12 + PAKET_dataLength]
	bswap	ecx
	mov	[rax + KELUAR_command + 16], ecx
	mov	ecx, r13d
	bswap	ecx
	mov	[rax + KELUAR_command + 20], ecx
	mov	qword ptr [rax], 0
	mov	rcx, [rsp + 56]
	mov	[rcx], rax
	mov	[rsp + 56], rax
	inc	r14d
	add	r13, rbp
	jmp	13b
14:	add	[r12 + PAKET_referenceCount], r14
	mov	r13, [rsp + 48]
15:	test	r13, r13
	jz	7b
	mov	A1, rbx
	mov	A2, r13
	mov	r13, [r13]
	PANGGIL	enet_peer_setup_outgoing_command
	jmp	15b
16:	mov	r13, [rsp + 48]
17:	test	r13, r13
	jz	8b
	mov	A1, r13
	mov	r13, [r13]
	PANGGIL	enet_free
	jmp	17b
AKHIR enet_peer_send

FUNGSI enet_peer_receive
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	lea	rax, [rbx + PEER_dispatchedCommands]
	mov	r12, [rax]
	cmp	r12, rax
	je	8f
	COPOT	r12, r10, r11
	test	A2, A2
	jz	1f
	mov	r10b, [r12 + MASUK_command + 1]
	mov	[A2], r10b
1:	mov	r13, [r12 + MASUK_packet]
	dec	qword ptr [r13 + PAKET_referenceCount]
	mov	A1, [r12 + MASUK_fragments]
	test	A1, A1
	jz	2f
	PANGGIL	enet_free
2:	mov	A1, r12
	PANGGIL	enet_free
	xor	eax, eax
	mov	r10, [rbx + PEER_totalWaitingData]
	sub	r10, [r13 + PAKET_dataLength]
	cmovb	r10, rax
	mov	[rbx + PEER_totalWaitingData], r10
	mov	rax, r13
9:	LEPAS	32
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
8:	xor	eax, eax
	jmp	9b
AKHIR enet_peer_receive

FUNGSI enet_peer_reset_outgoing_commands
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A2
	jmp	3f
1:	COPOT	r12, r10, r11
	mov	A1, [r12 + KELUAR_packet]
	test	A1, A1
	jz	2f
	dec	qword ptr [A1 + PAKET_referenceCount]
	jnz	2f
	PANGGIL	enet_packet_destroy
2:	mov	A1, r12
	PANGGIL	enet_free
3:	mov	r12, [rbx]
	cmp	r12, rbx
	jne	1b
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
AKHIR enet_peer_reset_outgoing_commands

FUNGSI enet_peer_remove_incoming_commands
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A3
	mov	r13, A4
	AMBIL5Q	r14, 72
	jmp	5f
1:	mov	rbp, r12
	mov	r12, [r12]
	cmp	rbp, r14
	je	5f
	COPOT	rbp, r10, r11
	mov	A1, [rbp + MASUK_packet]
	test	A1, A1
	jz	3f
	xor	eax, eax
	mov	r10, [rbx + PEER_totalWaitingData]
	sub	r10, [A1 + PAKET_dataLength]
	cmovb	r10, rax
	mov	[rbx + PEER_totalWaitingData], r10
	dec	qword ptr [A1 + PAKET_referenceCount]
	jnz	3f
	PANGGIL	enet_packet_destroy
3:	mov	A1, [rbp + MASUK_fragments]
	test	A1, A1
	jz	4f
	PANGGIL	enet_free
4:	mov	A1, rbp
	PANGGIL	enet_free
5:	cmp	r12, r13
	jne	1b
	LEPAS	32
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR enet_peer_remove_incoming_commands

FUNGSI enet_peer_reset_incoming_commands
	RUANG	40
	PROLOG_SELESAI
	mov	A3, [A2]
	mov	A4, A2
	xor	eax, eax
	ARG5Q	rax
	PANGGIL	enet_peer_remove_incoming_commands
	LEPAS	40
	ret
AKHIR enet_peer_reset_incoming_commands

FUNGSI enet_peer_reset_queues
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	test	byte ptr [rbx + PEER_flags], PERLU_DIBAGI
	jz	2f
	and	byte ptr [rbx + PEER_flags], ~PERLU_DIBAGI
	COPOT	rbx, r10, r11
	jmp	2f
1:	COPOT	A1, r10, r11
	PANGGIL	enet_free
2:	lea	rax, [rbx + PEER_acknowledgements]
	mov	A1, [rax]
	cmp	A1, rax
	jne	1b
	mov	A1, rbx
	lea	A2, [rbx + PEER_sentReliableCommands]
	PANGGIL	enet_peer_reset_outgoing_commands
	mov	A1, rbx
	lea	A2, [rbx + PEER_outgoingCommands]
	PANGGIL	enet_peer_reset_outgoing_commands
	mov	A1, rbx
	lea	A2, [rbx + PEER_outgoingSendReliableCommands]
	PANGGIL	enet_peer_reset_outgoing_commands
	mov	A1, rbx
	lea	A2, [rbx + PEER_dispatchedCommands]
	PANGGIL	enet_peer_reset_incoming_commands
	mov	r12, [rbx + PEER_channels]
	mov	r13, [rbx + PEER_channelCount]
	test	r12, r12
	jz	4f
	test	r13, r13
	jz	4f
3:	mov	A1, rbx
	lea	A2, [r12 + KANAL_incomingReliableCommands]
	PANGGIL	enet_peer_reset_incoming_commands
	mov	A1, rbx
	lea	A2, [r12 + KANAL_incomingUnreliableCommands]
	PANGGIL	enet_peer_reset_incoming_commands
	add	r12, KANAL_UKURAN
	dec	r13
	jnz	3b
	mov	A1, [rbx + PEER_channels]
	PANGGIL	enet_free
4:	xor	eax, eax
	mov	[rbx + PEER_channels], rax
	mov	[rbx + PEER_channelCount], rax
	LEPAS	32
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR enet_peer_reset_queues

FUNGSI enet_peer_on_connect
	PROLOG_SELESAI
	mov	eax, [A1 + PEER_state]
	sub	eax, TERSAMBUNG
	cmp	eax, 1
	jbe	1f
	mov	r10, [A1 + PEER_host]
	cmp	dword ptr [A1 + PEER_incomingBandwidth], 1
	sbb	qword ptr [r10 + HOST_bandwidthLimitedPeers], -1
	inc	qword ptr [r10 + HOST_connectedPeers]
1:	ret
AKHIR enet_peer_on_connect

FUNGSI enet_peer_on_disconnect
	PROLOG_SELESAI
	HARUS_AKTIF A1, eax, 1f
	mov	r10, [A1 + PEER_host]
	cmp	dword ptr [A1 + PEER_incomingBandwidth], 1
	adc	qword ptr [r10 + HOST_bandwidthLimitedPeers], -1
	dec	qword ptr [r10 + HOST_connectedPeers]
1:	ret
AKHIR enet_peer_on_disconnect

FUNGSI enet_peer_reset
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	PANGGIL	enet_peer_on_disconnect
	xor	eax, eax
	pxor	xmm0, xmm0
	mov	word ptr [rbx + PEER_outgoingPeerID], PEER_ID_MAKSIMUM
	mov	[rbx + PEER_connectID], eax
	mov	[rbx + PEER_state], eax
	movups	[rbx + PEER_incomingBandwidth], xmm0
	movups	[rbx + PEER_incomingBandwidth + 16], xmm0
	movups	[rbx + PEER_incomingBandwidth + 32], xmm0
	movups	[rbx + PEER_incomingBandwidth + 44], xmm0
	movups	xmm1, [rip + awal_throttle]
	movups	[rbx + PEER_packetThrottle], xmm1
	movups	xmm1, [rip + awal_throttle + 16]
	movups	[rbx + PEER_packetThrottleAcceleration], xmm1
	movups	xmm1, [rip + awal_throttle + 32]
	movups	[rbx + PEER_timeoutLimit], xmm1
	movups	xmm1, [rip + awal_throttle + 48]
	movups	[rbx + PEER_lowestRoundTripTime], xmm1
	mov	[rbx + PEER_roundTripTimeVariance], eax
	mov	r10, [rbx + PEER_host]
	mov	r10d, [r10 + HOST_mtu]
	mov	[rbx + PEER_mtu], r10d
	mov	dword ptr [rbx + PEER_windowSize], 0x10000
	mov	[rbx + PEER_reliableDataInTransit], eax
	mov	[rbx + PEER_outgoingReliableSequenceNumber], ax
	mov	[rbx + PEER_flags], ax
	mov	[rbx + PEER_incomingUnsequencedGroup], eax
	.irp i, 0, 16, 32, 48, 64, 80, 96, 112
	movups	[rbx + PEER_unsequencedWindow + \i], xmm0
	.endr
	mov	[rbx + PEER_eventData], eax
	mov	[rbx + PEER_totalWaitingData], rax
	mov	A1, rbx
	LEPAS	32
	PULIH	rbx
	LOMPAT	enet_peer_reset_queues
AKHIR enet_peer_reset

FUNGSI enet_peer_ping
	RUANG	104
	PROLOG_SELESAI
	cmp	dword ptr [A1 + PEER_state], TERSAMBUNG
	jne	1f
	mov	dword ptr [rsp + CMD], 0xff85
	ANTRE_PERINTAH
1:	LEPAS	104
	ret
AKHIR enet_peer_ping

FUNGSI enet_peer_ping_interval
	PROLOG_SELESAI
	mov	eax, 500
	test	A2d, A2d
	cmovnz	eax, A2d
	mov	[A1 + PEER_pingInterval], eax
	ret
AKHIR enet_peer_ping_interval

FUNGSI enet_peer_timeout
	PROLOG_SELESAI
	mov	eax, 32
	test	A2d, A2d
	cmovnz	eax, A2d
	mov	[A1 + PEER_timeoutLimit], eax
	mov	eax, 5000
	test	A3d, A3d
	cmovnz	eax, A3d
	mov	[A1 + PEER_timeoutMinimum], eax
	mov	eax, 30000
	test	A4d, A4d
	cmovnz	eax, A4d
	mov	[A1 + PEER_timeoutMaximum], eax
	ret
AKHIR enet_peer_timeout

FUNGSI enet_peer_disconnect_now
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	104
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12d, A2d
	mov	eax, [rbx + PEER_state]
	test	eax, eax
	jz	2f
	cmp	eax, ZOMBI
	je	1f
	cmp	eax, MEMUTUS
	je	1f
	PANGGIL	enet_peer_reset_queues
	bswap	r12d
	mov	dword ptr [rsp + CMD], 0xff44
	mov	[rsp + CMD + 4], r12d
	mov	A1, rbx
	ANTRE_PERINTAH
	mov	A1, [rbx + PEER_host]
	PANGGIL	enet_host_flush
1:	mov	A1, rbx
	PANGGIL	enet_peer_reset
2:	LEPAS	104
	PULIH	r12
	PULIH	rbx
	ret
AKHIR enet_peer_disconnect_now

FUNGSI enet_peer_disconnect
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	104
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12d, A2d
	mov	eax, [rbx + PEER_state]
	test	eax, eax
	jz	9f
	cmp	eax, MEMUTUS
	jae	9f
	PANGGIL	enet_peer_reset_queues
	bswap	r12d
	mov	[rsp + CMD + 4], r12d
	mov	A1, rbx
	mov	eax, [rbx + PEER_state]
	sub	eax, TERSAMBUNG
	cmp	eax, 1
	ja	1f
	mov	dword ptr [rsp + CMD], 0xff84
	ANTRE_PERINTAH
	mov	A1, rbx
	PANGGIL	enet_peer_on_disconnect
	mov	dword ptr [rbx + PEER_state], MEMUTUS
	jmp	9f
1:	mov	dword ptr [rsp + CMD], 0xff44
	ANTRE_PERINTAH
	mov	A1, [rbx + PEER_host]
	PANGGIL	enet_host_flush
	mov	A1, rbx
	PANGGIL	enet_peer_reset
9:	LEPAS	104
	PULIH	r12
	PULIH	rbx
	ret
AKHIR enet_peer_disconnect

FUNGSI enet_peer_has_outgoing_commands
	PROLOG_SELESAI
	lea	r10, [A1 + PEER_outgoingCommands]
	mov	eax, 1
	cmp	[r10], r10
	jne	1f
	sub	r10, 16
	cmp	[r10], r10
	jne	1f
	sub	r10, 16
	xor	eax, eax
	cmp	[r10], r10
	setne	al
1:	ret
AKHIR enet_peer_has_outgoing_commands

FUNGSI enet_peer_disconnect_later
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12d, A2d
	HARUS_AKTIF rbx, eax, 1f
	PANGGIL	enet_peer_has_outgoing_commands
	test	eax, eax
	jz	1f
	mov	dword ptr [rbx + PEER_state], PUTUS_NANTI
	mov	[rbx + PEER_eventData], r12d
	INGAT
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
	LANJUT
1:	mov	A1, rbx
	mov	A2d, r12d
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	LOMPAT	enet_peer_disconnect
AKHIR enet_peer_disconnect_later

FUNGSI enet_peer_queue_acknowledgement
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12d, [A2]
	movzx	r13d, A3w
	mov	eax, r12d
	shr	eax, 8
	movzx	eax, al
	cmp	rax, [rbx + PEER_channelCount]
	jae	1f
	lea	rax, [rax + rax * 4]
	shl	rax, 4
	add	rax, [rbx + PEER_channels]
	movzx	eax, word ptr [rax + KANAL_incomingReliableSequenceNumber]
	mov	r10d, r12d
	shr	r10d, 16
	xor	r11d, r11d
	cmp	r10d, eax
	setb	r11b
	shl	r11d, 4
	shr	r10d, 12
	shr	eax, 12
	add	r10d, r11d
	sub	r10d, eax
	sub	r10d, 7
	cmp	r10d, 1
	jbe	8f
1:	mov	A1d, ACK_UKURAN
	PANGGIL	enet_malloc
	test	rax, rax
	jz	9f
	add	dword ptr [rbx + PEER_outgoingDataTotal], 8
	mov	[rax + ACK_sentTime], r13d
	mov	[rax + ACK_command], r12d
	lea	r10, [rbx + PEER_acknowledgements]
	SISIP	r10, rax, r11
9:	LEPAS	32
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
8:	xor	eax, eax
	jmp	9b
AKHIR enet_peer_queue_acknowledgement

FUNGSI enet_peer_setup_outgoing_command
	PROLOG_SELESAI
	movzx	eax, byte ptr [A2 + KELUAR_command]
	mov	r8d, eax
	and	r8d, 15
	lea	r10, [rip + ukuran]
	movzx	r10d, byte ptr [r10 + r8]
	movzx	r11d, word ptr [A2 + KELUAR_fragmentLength]
	add	r10d, r11d
	add	[A1 + PEER_outgoingDataTotal], r10d
	xor	r11d, r11d
	movzx	r10d, byte ptr [A2 + KELUAR_command + 1]
	cmp	r10d, 255
	jne	1f
	movzx	r9d, word ptr [A1 + PEER_outgoingReliableSequenceNumber]
	inc	r9d
	mov	[A1 + PEER_outgoingReliableSequenceNumber], r9w
	jmp	5f
1:	lea	r10, [r10 + r10 * 4]
	shl	r10, 4
	add	r10, [A1 + PEER_channels]
	test	al, al
	jns	2f
	movzx	r9d, word ptr [r10 + KANAL_outgoingReliableSequenceNumber]
	inc	r9d
	movzx	r9d, r9w
	mov	[r10 + KANAL_outgoingReliableSequenceNumber], r9d
	jmp	5f
2:	test	al, 0x40
	jz	3f
	inc	word ptr [A1 + PEER_outgoingUnsequencedGroup]
	xor	r9d, r9d
	jmp	5f
3:	movzx	r11d, word ptr [r10 + KANAL_outgoingUnreliableSequenceNumber]
	cmp	dword ptr [A2 + KELUAR_fragmentOffset], 0
	jne	4f
	inc	r11d
	mov	[r10 + KANAL_outgoingUnreliableSequenceNumber], r11w
4:	movzx	r9d, word ptr [r10 + KANAL_outgoingReliableSequenceNumber]
5:	movzx	r9d, r9w
	movzx	r10d, r11w
	shl	r10d, 16
	or	r10d, r9d
	mov	[A2 + KELUAR_reliableSequenceNumber], r10d
	mov	qword ptr [A2 + KELUAR_sentTime], 0
	mov	word ptr [A2 + KELUAR_sendAttempts], 0
	rol	r9w, 8
	mov	[A2 + KELUAR_command + 2], r9w
	mov	r10, [A1 + PEER_host]
	mov	r9d, [r10 + HOST_totalQueued]
	inc	r9d
	mov	[r10 + HOST_totalQueued], r9d
	mov	[A2 + KELUAR_queueTime], r9d
	cmp	r8d, 7
	je	6f
	cmp	r8d, 9
	jne	7f
	movzx	r11d, word ptr [A1 + PEER_outgoingUnsequencedGroup]
6:	rol	r11w, 8
	mov	[A2 + KELUAR_command + 4], r11w
7:	lea	r10, [A1 + PEER_outgoingCommands]
	test	al, al
	jns	8f
	cmp	qword ptr [A2 + KELUAR_packet], 0
	je	8f
	lea	r10, [A1 + PEER_outgoingSendReliableCommands]
8:	SISIP	r10, A2, r11
	ret
AKHIR enet_peer_setup_outgoing_command

FUNGSI enet_peer_queue_outgoing_command
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	mov	r13, A3
	mov	ebp, A4d
	AMBIL5D	r14d, 72
	mov	A1d, KELUAR_UKURAN
	PANGGIL	enet_malloc
	test	rax, rax
	jz	9f
	movups	xmm0, [r12]
	movups	xmm1, [r12 + 16]
	movups	xmm2, [r12 + 32]
	movups	[rax + KELUAR_command], xmm0
	movups	[rax + KELUAR_command + 16], xmm1
	movups	[rax + KELUAR_command + 32], xmm2
	mov	[rax + KELUAR_fragmentOffset], ebp
	mov	[rax + KELUAR_fragmentLength], r14w
	mov	[rax + KELUAR_packet], r13
	test	r13, r13
	jz	1f
	inc	qword ptr [r13 + PAKET_referenceCount]
1:	mov	r12, rax
	mov	A1, rbx
	mov	A2, rax
	PANGGIL	enet_peer_setup_outgoing_command
	mov	rax, r12
9:	LEPAS	32
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR enet_peer_queue_outgoing_command

.macro SERAHKAN
	mov	rcx, [r15 + 8]
	mov	rax, [r13 + 8]
	mov	[rax], r15
	mov	[r15 + 8], rax
	lea	r8, [rbx + PEER_dispatchedCommands]
	mov	rax, [r8 + 8]
	mov	[r13 + 8], rax
	mov	[rcx], r8
	mov	[rax], r13
	mov	[r8 + 8], rcx
	TANDAI_DIBAGI rbx, rax, rcx
.endm

FUNGSI enet_peer_dispatch_incoming_unreliable_commands
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	mov	rbp, A3
	mov	r15, [r12 + KANAL_incomingUnreliableCommands]
	mov	r13, r15
	mov	r14, r15
	jmp	8f
1:	movzx	eax, byte ptr [r15 + MASUK_command]
	and	eax, 15
	cmp	eax, 9
	je	7f
	movzx	r9d, word ptr [r15 + MASUK_reliableSequenceNumber]
	movzx	r10d, word ptr [r12 + KANAL_incomingReliableSequenceNumber]
	cmp	r9d, r10d
	jne	4f
	cmp	dword ptr [r15 + MASUK_fragmentsRemaining], 0
	jne	2f
	movzx	eax, word ptr [r15 + MASUK_unreliableSequenceNumber]
	mov	[r12 + KANAL_incomingUnreliableSequenceNumber], ax
	jmp	7f
2:	cmp	r13, r15
	je	3f
	SERAHKAN
	mov	r14, r15
	jmp	6f
3:	cmp	r14, r15
	je	6f
	mov	r14, [r15 + 8]
	jmp	6f
4:	mov	eax, r9d
	shr	eax, 12
	mov	ecx, r10d
	shr	ecx, 12
	sub	eax, ecx
	lea	ecx, [rax + 16]
	cmp	r9d, r10d
	cmovb	eax, ecx
	cmp	eax, 7
	jb	9f
	mov	r14, [r15]
	cmp	r13, r15
	je	6f
	SERAHKAN
6:	mov	r13, [r15]
7:	mov	r15, [r15]
8:	lea	rax, [r12 + KANAL_incomingUnreliableCommands]
	cmp	r15, rax
	jne	1b
9:	cmp	r13, r15
	je	10f
	SERAHKAN
	mov	r14, r15
10:	lea	A2, [r12 + KANAL_incomingUnreliableCommands]
	mov	A3, [A2]
	cmp	A3, r14
	je	11f
	mov	A1, rbx
	mov	A4, r14
	ARG5Q	rbp
	PANGGIL	enet_peer_remove_incoming_commands
11:	LEPAS	40
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR enet_peer_dispatch_incoming_unreliable_commands

FUNGSI enet_peer_dispatch_incoming_reliable_commands
	PROLOG_SELESAI
	lea	r11, [A2 + KANAL_incomingReliableCommands]
	mov	rax, [r11]
	movzx	r10d, word ptr [A2 + KANAL_incomingReliableSequenceNumber]
	jmp	2f
1:	cmp	dword ptr [rax + MASUK_fragmentsRemaining], 0
	jne	3f
	inc	r10d
	cmp	[rax + MASUK_reliableSequenceNumber], r10w
	jne	3f
	mov	r9d, [rax + MASUK_fragmentCount]
	cmp	r9d, 1
	jbe	4f
	lea	r10d, [r10 + r9 - 1]
4:	mov	[A2 + KANAL_incomingReliableSequenceNumber], r10w
	mov	rax, [rax]
2:	cmp	rax, r11
	jne	1b
3:	mov	r9, [r11]
	cmp	rax, r9
	je	9f
	mov	word ptr [A2 + KANAL_incomingUnreliableSequenceNumber], 0
	mov	r10, [rax + 8]
	mov	[r11], rax
	mov	[rax + 8], r11
	lea	r11, [A1 + PEER_dispatchedCommands]
	mov	rax, [r11 + 8]
	mov	[r9 + 8], rax
	mov	[rax], r9
	mov	[r10], r11
	mov	[r11 + 8], r10
	TANDAI_DIBAGI A1, r10, r11
	lea	r10, [A2 + KANAL_incomingUnreliableCommands]
	cmp	[r10], r10
	je	9f
	LOMPAT	enet_peer_dispatch_incoming_unreliable_commands
9:	ret
AKHIR enet_peer_dispatch_incoming_reliable_commands

FUNGSI enet_peer_queue_incoming_command
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	72
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	mov	[rsp + 32], A3
	mov	[rsp + 40], A4
	AMBIL5D	eax, 120
	AMBIL6D	r15d, 120
	mov	[rsp + 48], eax
	movzx	eax, byte ptr [r12 + 1]
	lea	r13, [rax + rax * 4]
	shl	r13, 4
	add	r13, [rbx + PEER_channels]
	mov	dword ptr [rsp + 52], 0
	cmp	dword ptr [rbx + PEER_state], PUTUS_NANTI
	je	.Ldibuang
	movzx	r9d, byte ptr [r12]
	and	r9d, 15
	lea	r14, [r13 + KANAL_incomingUnreliableCommands]
	cmp	r9d, 9
	je	.Lsimpan

	movzx	r10d, word ptr [r12 + 2]
	movzx	r11d, word ptr [r13 + KANAL_incomingReliableSequenceNumber]
	mov	eax, r10d
	shr	eax, 12
	mov	ecx, r11d
	shr	ecx, 12
	sub	eax, ecx
	lea	ecx, [rax + 16]
	cmp	r10d, r11d
	cmovb	eax, ecx
	cmp	eax, 7
	jae	.Ldibuang
	sub	r10d, r11d
	movzx	r10d, r10w
	cmp	r9d, 6
	je	1f
	cmp	r9d, 8
	je	1f
	cmp	r9d, 7
	je	5f
	cmp	r9d, 12
	je	5f
	jmp	.Ldibuang

1:	test	r10d, r10d
	jz	.Ldibuang
	lea	r8, [r13 + KANAL_incomingReliableCommands]
	mov	r14, [r8 + 8]
	jmp	3f
2:	movzx	eax, word ptr [r14 + MASUK_reliableSequenceNumber]
	sub	eax, r11d
	movzx	eax, ax
	cmp	eax, r10d
	jb	.Lsimpan
	je	.Ldibuang
	mov	r14, [r14 + 8]
3:	cmp	r14, r8
	jne	2b
	jmp	.Lsimpan

5:	movzx	ecx, word ptr [r12 + 4]
	rol	cx, 8
	mov	[rsp + 52], ecx
	test	r10d, r10d
	jnz	6f
	cmp	cx, [r13 + KANAL_incomingUnreliableSequenceNumber]
	jbe	.Ldibuang
6:	mov	r8, r14
	mov	r14, [r8 + 8]
	jmp	8f
7:	movzx	eax, word ptr [r14 + MASUK_reliableSequenceNumber]
	sub	eax, r11d
	movzx	eax, ax
	cmp	eax, r10d
	jb	.Lsimpan
	ja	9f
	cmp	[r14 + MASUK_unreliableSequenceNumber], cx
	jb	.Lsimpan
	je	.Ldibuang
9:	mov	r14, [r14 + 8]
8:	cmp	r14, r8
	jne	7b

.Lsimpan:	mov	r10, [rbx + PEER_host]
	mov	rax, [rbx + PEER_totalWaitingData]
	cmp	rax, [r10 + HOST_maximumWaitingData]
	jae	.Lgalat
	mov	A1, [rsp + 32]
	mov	A2, [rsp + 40]
	mov	A3d, [rsp + 48]
	PANGGIL	enet_packet_create
	test	rax, rax
	jz	.Lgalat
	mov	rbp, rax
	mov	A1d, MASUK_UKURAN
	PANGGIL	enet_malloc
	test	rax, rax
	jz	.Lgagal
	mov	ecx, [r12]
	mov	[rax + MASUK_command], ecx
	shr	ecx, 16
	mov	[rax + MASUK_reliableSequenceNumber], cx
	mov	ecx, [rsp + 52]
	mov	[rax + MASUK_unreliableSequenceNumber], cx
	mov	[rax + MASUK_fragmentCount], r15d
	mov	[rax + MASUK_fragmentsRemaining], r15d
	mov	[rax + MASUK_packet], rbp
	mov	qword ptr [rax + MASUK_fragments], 0
	test	r15d, r15d
	jnz	.Lpecahan
.Lsisipkan:
	inc	qword ptr [rbp + PAKET_referenceCount]
	mov	rcx, [rbp + PAKET_dataLength]
	add	[rbx + PEER_totalWaitingData], rcx
	mov	rbp, rax
	mov	r10, [r14]
	SISIP	r10, rax, r11
	mov	A1, rbx
	mov	A2, r13
	mov	A3, rax
	movzx	eax, byte ptr [r12]
	and	eax, 13
	cmp	eax, 4
	je	1f
	cmp	eax, 8
	je	1f
	PANGGIL	enet_peer_dispatch_incoming_unreliable_commands
	jmp	2f
1:	PANGGIL	enet_peer_dispatch_incoming_reliable_commands
2:	mov	rax, rbp
.Lkeluar:	INGAT
	LEPAS	72
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
	LANJUT

.Lpecahan:
	mov	[rsp + 32], rax
	cmp	r15d, PECAHAN_TERBANYAK
	ja	3f
	lea	A1d, [r15 + 31]
	shr	A1d, 5
	shl	A1d, 2
	mov	[rsp + 40], A1
	PANGGIL	enet_malloc
	test	rax, rax
	jz	3f
	mov	r10, [rsp + 32]
	mov	[r10 + MASUK_fragments], rax
	mov	A1, rax
	xor	A2d, A2d
	mov	A3, [rsp + 40]
	PANGGIL	memset
	mov	rax, [rsp + 32]
	jmp	.Lsisipkan
3:	mov	A1, [rsp + 32]
	PANGGIL	enet_free
.Lgagal:	mov	A1, rbp
	PANGGIL	enet_packet_destroy
.Lgalat:	xor	eax, eax
	jmp	.Lkeluar
.Ldibuang:
	test	r15d, r15d
	jnz	.Lgalat
	lea	rax, [rip + kosong]
	jmp	.Lkeluar
AKHIR enet_peer_queue_incoming_command

	.lcomm	kosong, MASUK_UKURAN
	.section .rdata,"dr"
	.p2align 4
awal_throttle:
	.long	32, 32, 0, 0
	.long	2, 2, 5000, 500
	.long	32, 5000, 30000, 500
	.long	500, 0, 0, 500
ukuran:	.byte	0, 8, 48, 44, 8, 4, 6, 8, 24, 8, 12, 16, 24, 0, 0, 0
