#include "enet/macros.inc"

.macro OPSI_SOKET opsi, nilai
	SOKET_KE_A1 rbx
	mov	A2d, \opsi
	mov	A3d, \nilai
	PANGGIL	enet_socket_set_option
.endm

FUNGSI enet_host_create
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	40
	PROLOG_SELESAI
	mov	r14d, A1d
	mov	rbp, A2
	mov	r12, A3
	mov	r13, A4
	AMBIL6D	eax, 88
	mov	[rsp + 32], eax
	AMBIL5D	r15d, 88
	cmp	r12, PEER_ID_MAKSIMUM
	ja	8f
	test	rbp, rbp
	jz	1f
	test	r14d, r14d
	jz	1f
	cmp	r14d, [rbp + ALAMAT_type]
	jne	8f
1:	mov	A1d, HOST_UKURAN
	PANGGIL	enet_malloc
	mov	rbx, rax
	test	rax, rax
	jz	9f
	mov	A1, rax
	xor	A2d, A2d
	mov	A3d, HOST_UKURAN
	PANGGIL	memset
	imul	eax, r12d, PEER_UKURAN
	mov	A1d, eax
	PANGGIL	enet_malloc
	mov	[rbx + HOST_peers], rax
	test	rax, rax
	jz	7f
	mov	A1, rax
	imul	eax, r12d, PEER_UKURAN
	mov	A3d, eax
	xor	A2d, A2d
	PANGGIL	memset

	mov	A1d, r14d
	mov	A2d, 2
	PANGGIL	enet_socket_create
	SOKET_DARI_RAX rbx
	je	6f
	test	r14d, r14d
	jnz	2f
	OPSI_SOKET 11, 0
2:	test	rbp, rbp
	jz	3f
	SOKET_KE_A1 rbx
	mov	A2, rbp
	PANGGIL	enet_socket_bind
	test	eax, eax
	js	5f
3:	OPSI_SOKET 1, 1
	OPSI_SOKET 2, 1
	OPSI_SOKET 3, 0x40000
	OPSI_SOKET 4, 0x40000
	test	rbp, rbp
	jz	4f
	SOKET_KE_A1 rbx
	lea	A2, [rbx + HOST_address]
	PANGGIL	enet_socket_get_address
	test	eax, eax
	jns	4f
	movups	xmm0, [rbp]
	mov	rax, [rbp + 16]
	movups	[rbx + HOST_address], xmm0
	mov	[rbx + HOST_address + 16], rax

4:	mov	eax, 255
	lea	r10, [r13 - 1]
	cmp	r10, rax
	cmovae	r13, rax
	mov	[rbx + HOST_channelLimit], r13
	PANGGIL	enet_host_random_seed
	add	eax, ebx
	rol	eax, 16
	mov	[rbx + HOST_randomSeed], eax
	mov	[rbx + HOST_incomingBandwidth], r15d
	mov	eax, [rsp + 32]
	mov	[rbx + HOST_outgoingBandwidth], eax
	mov	dword ptr [rbx + HOST_mtu], 1392
	mov	[rbx + HOST_peerCount], r12
	mov	dword ptr [rbx + HOST_duplicatePeers], PEER_ID_MAKSIMUM
	mov	dword ptr [rbx + HOST_maximumPacketSize], 0x2000000
	mov	dword ptr [rbx + HOST_maximumWaitingData], 0x2000000
	lea	rax, [rbx + HOST_dispatchQueue]
	KOSONGKAN rax

	mov	rbp, [rbx + HOST_peers]
	xor	r14d, r14d
	jmp	2f
1:	mov	[rbp + PEER_host], rbx
	mov	[rbp + PEER_incomingPeerID], r14w
	mov	word ptr [rbp + PEER_outgoingSessionID], -1
	lea	rax, [rbp + PEER_acknowledgements]
	.rept 5
	KOSONGKAN rax
	add	rax, 16
	.endr
	mov	A1, rbp
	PANGGIL	enet_peer_reset
	add	rbp, PEER_UKURAN
	inc	r14d
2:	cmp	r14d, r12d
	jb	1b
	mov	rax, rbx
9:	INGAT
	LEPAS	40
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
	LANJUT

5:	SOKET_KE_A1 rbx
	PANGGIL	enet_socket_destroy
6:	mov	A1, [rbx + HOST_peers]
	PANGGIL	enet_free
7:	mov	A1, rbx
	PANGGIL	enet_free
8:	xor	eax, eax
	jmp	9b
AKHIR enet_host_create

FUNGSI enet_host_destroy
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	RUANG	32
	PROLOG_SELESAI
	test	A1, A1
	jz	9f
	mov	rbp, A1
	SOKET_KE_A1 rbp
	PANGGIL	enet_socket_destroy
	mov	rbx, [rbp + HOST_peers]
	imul	r12, [rbp + HOST_peerCount], PEER_UKURAN
	add	r12, rbx
	jmp	2f
1:	mov	A1, rbx
	PANGGIL	enet_peer_reset
	add	rbx, PEER_UKURAN
2:	cmp	rbx, r12
	jb	1b
	mov	A1, rbp
	xor	A2d, A2d
	PANGGIL	enet_host_compress
	mov	A1, [rbp + HOST_peers]
	PANGGIL	enet_free
	mov	A1, rbp
	PANGGIL	enet_free
9:	LEPAS	32
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR enet_host_destroy

FUNGSI enet_host_random
	PROLOG_SELESAI
	mov	eax, [A1 + HOST_randomSeed]
	add	eax, 0x6d2b79f5
	mov	[A1 + HOST_randomSeed], eax
	mov	r10d, eax
	mov	r11d, eax
	shr	r10d, 15
	or	r11d, 1
	xor	eax, r10d
	imul	eax, r11d
	mov	r10d, eax
	mov	r11d, eax
	shr	r10d, 7
	or	r11d, 61
	xor	r10d, eax
	imul	r10d, r11d
	add	r10d, eax
	xor	eax, r10d
	mov	r10d, eax
	shr	r10d, 14
	xor	eax, r10d
	ret
AKHIR enet_host_random

FUNGSI enet_host_connect
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	96
	PROLOG_SELESAI
	mov	rbp, A1
	mov	r12, A2
	mov	r14d, A4d
	mov	eax, 1
	test	A3, A3
	cmovz	A3, rax
	mov	eax, 255
	cmp	A3, rax
	cmova	A3, rax
	mov	r13d, A3d
	mov	rbx, [rbp + HOST_peers]
	imul	r10, [rbp + HOST_peerCount], PEER_UKURAN
	add	r10, rbx
	jmp	2f
1:	cmp	dword ptr [rbx + PEER_state], TERPUTUS
	je	3f
	add	rbx, PEER_UKURAN
2:	cmp	rbx, r10
	jb	1b
	xor	eax, eax
	jmp	9f
3:	lea	A1d, [r13 + r13 * 4]
	shl	A1d, 4
	PANGGIL	enet_malloc
	mov	[rbx + PEER_channels], rax
	test	rax, rax
	jz	9f
	mov	ecx, r13d
	SIAPKAN_CHANNEL rax, ecx, r10
	mov	[rbx + PEER_channelCount], r13
	mov	dword ptr [rbx + PEER_state], MENYAMBUNG
	movups	xmm0, [r12]
	mov	rax, [r12 + 16]
	movups	[rbx + PEER_address], xmm0
	mov	[rbx + PEER_address + 16], rax
	mov	A1, rbp
	PANGGIL	enet_host_random
	mov	[rbx + PEER_connectID], eax
	mov	[rsp + CMD + 40], eax
	mov	eax, [rbp + HOST_mtu]
	mov	[rbx + PEER_mtu], eax
	bswap	eax
	mov	[rsp + CMD + 8], eax
	mov	r11d, [rbp + HOST_outgoingBandwidth]
	mov	r10d, r11d
	bswap	r11d
	mov	[rsp + CMD + 24], r11d
	mov	r11d, r10d
	HITUNG_JENDELA
	mov	[rbx + PEER_windowSize], eax
	bswap	eax
	mov	[rsp + CMD + 12], eax
	mov	word ptr [rsp + CMD], 0xff82
	movzx	eax, word ptr [rbx + PEER_incomingPeerID]
	rol	ax, 8
	mov	[rsp + CMD + 4], ax
	movzx	eax, word ptr [rbx + PEER_outgoingSessionID]
	rol	ax, 8
	mov	[rsp + CMD + 6], ax
	bswap	r13d
	mov	[rsp + CMD + 16], r13d
	mov	eax, [rbp + HOST_incomingBandwidth]
	bswap	eax
	mov	[rsp + CMD + 20], eax
	mov	eax, [rbx + PEER_packetThrottleInterval]
	bswap	eax
	mov	[rsp + CMD + 28], eax
	mov	eax, [rbx + PEER_packetThrottleAcceleration]
	bswap	eax
	mov	[rsp + CMD + 32], eax
	mov	eax, [rbx + PEER_packetThrottleDeceleration]
	bswap	eax
	mov	[rsp + CMD + 36], eax
	bswap	r14d
	mov	[rsp + CMD + 44], r14d
	mov	A1, rbx
	ANTRE_PERINTAH
	mov	rax, rbx
9:	LEPAS	96
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR enet_host_connect

FUNGSI enet_host_broadcast
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	RUANG	40
	PROLOG_SELESAI
	movzx	r12d, A2b
	mov	r13, A3
	mov	rbx, [A1 + HOST_peers]
	imul	rbp, [A1 + HOST_peerCount], PEER_UKURAN
	add	rbp, rbx
	jmp	3f
1:	cmp	dword ptr [rbx + PEER_state], TERSAMBUNG
	jne	2f
	mov	A1, rbx
	mov	A2d, r12d
	mov	A3, r13
	PANGGIL	enet_peer_send
2:	add	rbx, PEER_UKURAN
3:	cmp	rbx, rbp
	jb	1b
	cmp	qword ptr [r13 + PAKET_referenceCount], 0
	jne	4f
	mov	A1, r13
	PANGGIL	enet_packet_destroy
4:	LEPAS	40
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR enet_host_broadcast

FUNGSI enet_host_compress
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	mov	A1, [rbx + HOST_compressor + KOMPRESOR_context]
	mov	r10, [rbx + HOST_compressor + KOMPRESOR_destroy]
	test	A1, A1
	jz	1f
	test	r10, r10
	jz	1f
	call	r10
1:	xor	eax, eax
	test	r12, r12
	jz	2f
	movups	xmm0, [r12]
	movups	xmm1, [r12 + 16]
	movups	[rbx + HOST_compressor], xmm0
	movups	[rbx + HOST_compressor + 16], xmm1
	jmp	3f
2:	mov	[rbx + HOST_compressor + KOMPRESOR_context], rax
3:	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
AKHIR enet_host_compress

FUNGSI enet_host_channel_limit
	PROLOG_SELESAI
	mov	eax, 255
	lea	r10, [A2 - 1]
	cmp	r10, rax
	cmovae	A2, rax
	mov	[A1 + HOST_channelLimit], A2
	ret
AKHIR enet_host_channel_limit

FUNGSI enet_host_bandwidth_limit
	PROLOG_SELESAI
	mov	[A1 + HOST_incomingBandwidth], A2d
	mov	[A1 + HOST_outgoingBandwidth], A3d
	mov	dword ptr [A1 + HOST_recalculateBandwidthLimits], 1
	ret
AKHIR enet_host_bandwidth_limit

.macro BAGI_SERIBU
	mov	edx, 0x10624dd3
	mul	edx
	shr	edx, 6
.endm

.macro HITUNG_THROTTLE
	mov	r10d, 32
	cmp	r9d, r8d
	jae	.Lpenuh\@
	mov	eax, r9d
	shl	eax, 5
	xor	edx, edx
	div	r8d
	mov	r10d, eax
.Lpenuh\@:
.endm

.macro PEER_PERTAMA
	mov	rbx, [rbp + HOST_peers]
.endm

FUNGSI enet_host_bandwidth_throttle
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	104
	PROLOG_SELESAI
	mov	rbp, A1
	PANGGIL	enet_time_get
	mov	r13d, eax
	mov	r14d, eax
	sub	r14d, [rbp + HOST_bandwidthThrottleEpoch]
	cmp	r14d, 1000
	jb	.Lselesai
	mov	[rbp + HOST_bandwidthThrottleEpoch], r13d
	mov	r15d, [rbp + HOST_connectedPeers]
	test	r15d, r15d
	jz	.Lselesai
	imul	r12, [rbp + HOST_peerCount], PEER_UKURAN
	add	r12, [rbp + HOST_peers]
	or	r8d, -1
	or	r9d, -1
	xor	r11d, r11d
	cmp	[rbp + HOST_bandwidthLimitedPeers], r11
	setne	r11b
	mov	eax, [rbp + HOST_outgoingBandwidth]
	test	eax, eax
	jz	.Lbagi
	imul	eax, r14d
	BAGI_SERIBU
	mov	r9d, edx
	xor	r8d, r8d
	PEER_PERTAMA
	jmp	3f
1:	HARUS_AKTIF rbx, eax, 2f
	add	r8d, [rbx + PEER_outgoingDataTotal]
2:	add	rbx, PEER_UKURAN
3:	cmp	rbx, r12
	jb	1b

.Lbagi:	test	r15d, r15d
	jz	.Lmasuk
	test	r11d, r11d
	jz	.Lratakan
	xor	r11d, r11d
	HITUNG_THROTTLE
	PEER_PERTAMA
	jmp	3f
1:	HARUS_AKTIF rbx, eax, 2f
	mov	eax, [rbx + PEER_incomingBandwidth]
	test	eax, eax
	jz	2f
	cmp	r13d, [rbx + PEER_outgoingBandwidthThrottleEpoch]
	je	2f
	imul	eax, r14d
	BAGI_SERIBU
	mov	ecx, edx
	mov	eax, [rbx + PEER_outgoingDataTotal]
	imul	eax, r10d
	shr	eax, 5
	cmp	ecx, eax
	jae	2f
	mov	eax, ecx
	shl	eax, 5
	xor	edx, edx
	div	dword ptr [rbx + PEER_outgoingDataTotal]
	cmp	eax, 1
	adc	eax, 0
	mov	[rbx + PEER_packetThrottleLimit], eax
	cmp	[rbx + PEER_packetThrottle], eax
	jbe	4f
	mov	[rbx + PEER_packetThrottle], eax
4:	mov	[rbx + PEER_outgoingBandwidthThrottleEpoch], r13d
	mov	qword ptr [rbx + PEER_incomingDataTotal], 0
	mov	r11d, 1
	dec	r15d
	sub	r9d, ecx
	sub	r8d, ecx
2:	add	rbx, PEER_UKURAN
3:	cmp	rbx, r12
	jb	1b
	jmp	.Lbagi

.Lratakan:
	HITUNG_THROTTLE
	PEER_PERTAMA
	jmp	3f
1:	HARUS_AKTIF rbx, eax, 2f
	cmp	r13d, [rbx + PEER_outgoingBandwidthThrottleEpoch]
	je	2f
	mov	[rbx + PEER_packetThrottleLimit], r10d
	cmp	[rbx + PEER_packetThrottle], r10d
	jbe	4f
	mov	[rbx + PEER_packetThrottle], r10d
4:	mov	qword ptr [rbx + PEER_incomingDataTotal], 0
2:	add	rbx, PEER_UKURAN
3:	cmp	rbx, r12
	jb	1b

.Lmasuk:
	xor	eax, eax
	cmp	[rbp + HOST_recalculateBandwidthLimits], eax
	je	.Lselesai
	mov	[rbp + HOST_recalculateBandwidthLimits], eax
	mov	r15d, [rbp + HOST_connectedPeers]
	mov	r9d, [rbp + HOST_incomingBandwidth]
	xor	r14d, r14d
	test	r9d, r9d
	jz	.Lkabari
5:	test	r15d, r15d
	jz	.Lkabari
	xor	r11d, r11d
	mov	eax, r9d
	xor	edx, edx
	div	r15d
	mov	r14d, eax
	PEER_PERTAMA
	jmp	3f
1:	HARUS_AKTIF rbx, eax, 2f
	cmp	r13d, [rbx + PEER_incomingBandwidthThrottleEpoch]
	je	2f
	mov	eax, [rbx + PEER_outgoingBandwidth]
	test	eax, eax
	jz	4f
	cmp	eax, r14d
	jae	2f
4:	mov	[rbx + PEER_incomingBandwidthThrottleEpoch], r13d
	mov	r11d, 1
	dec	r15d
	sub	r9d, eax
2:	add	rbx, PEER_UKURAN
3:	cmp	rbx, r12
	jb	1b
	test	r11d, r11d
	jnz	5b

.Lkabari:
	bswap	r14d
	PEER_PERTAMA
	jmp	3f
1:	HARUS_AKTIF rbx, eax, 2f
	mov	dword ptr [rsp + CMD], 0xff8a
	mov	eax, [rbp + HOST_outgoingBandwidth]
	bswap	eax
	mov	[rsp + CMD + 8], eax
	mov	eax, [rbx + PEER_outgoingBandwidth]
	bswap	eax
	cmp	r13d, [rbx + PEER_incomingBandwidthThrottleEpoch]
	cmovne	eax, r14d
	mov	[rsp + CMD + 4], eax
	mov	A1, rbx
	ANTRE_PERINTAH
2:	add	rbx, PEER_UKURAN
3:	cmp	rbx, r12
	jb	1b
.Lselesai:
	LEPAS	104
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR enet_host_bandwidth_throttle
