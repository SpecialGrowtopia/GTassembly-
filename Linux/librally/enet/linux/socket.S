#include "enet/macros.inc"

#define AF_INET6 10
#define AI_ADDR 24
#define BACKLOG 0x1000
#define AF_INET 2
#define AI_FAMILY 4
#define AI_NEXT 40
#define SOCKADDR 28

.macro API f
	call	\f@PLT
.endm

.macro NOL_ATAU_GALAT
	xor	r10d, r10d
	cmp	eax, -1
	cmovne	eax, r10d
.endm

.macro CEK_SOKET_A1
	cmp	A1d, -1
.endm

.macro NOLKAN_SOCKADDR letak
	pxor	xmm0, xmm0
	movups	[rsp + \letak], xmm0
	movups	[rsp + \letak + 12], xmm0
.endm

.macro PECAH_WAKTU
	mov	ecx, eax
	mov	edx, 0x10624dd3
	mul	edx
	shr	edx, 6
	imul	eax, edx, -1000
	add	eax, ecx
	imul	eax, eax, 1000
.endm

FUNGSI enet_address_from_sock_addr
	movzx	eax, word ptr [A2]
	cmp	eax, AF_INET
	jne	1f
	LOMPAT	enet_address_from_sock_addr4
1:	cmp	eax, AF_INET6
	jne	2f
	LOMPAT	enet_address_from_sock_addr6
2:	or	eax, -1
	ret
AKHIR enet_address_from_sock_addr

FUNGSI enet_address_from_addr_info
	mov	eax, [A2 + AI_FAMILY]
	mov	A2, [A2 + AI_ADDR]
	cmp	eax, AF_INET
	jne	1f
	LOMPAT	enet_address_from_sock_addr4
1:	cmp	eax, AF_INET6
	jne	2f
	LOMPAT	enet_address_from_sock_addr6
2:	or	eax, -1
	ret
AKHIR enet_address_from_addr_info

FUNGSI enet_address_from_sock_addr4
	mov	r10, [A2]
	rol	r10, 32
	mov	dword ptr [A1 + ALAMAT_type], 1
	mov	[A1 + ALAMAT_host], r10d
	shr	r10, 48
	rol	r10w, 8
	mov	[A1 + ALAMAT_port], r10w
	xor	eax, eax
	ret
AKHIR enet_address_from_sock_addr4

FUNGSI enet_address_from_sock_addr6
	movzx	eax, word ptr [A2 + 2]
	rol	ax, 8
	mov	r10, [A2 + 8]
	mov	r11, [A2 + 16]
	mov	dword ptr [A1 + ALAMAT_type], 2
	mov	[A1 + ALAMAT_port], ax
	TUKAR_PASANGAN r10, r11, A2, rax
	mov	[A1 + ALAMAT_host], r10
	mov	[A1 + ALAMAT_host + 8], r11
	xor	eax, eax
	ret
AKHIR enet_address_from_sock_addr6

FUNGSI enet_address_to_sock_addr
	mov	r11d, [A1 + ALAMAT_type]
	movzx	r10d, word ptr [A1 + ALAMAT_port]
	rol	r10w, 8
	shl	r10d, 16
	xor	eax, eax
	cmp	r11d, 1
	jne	1f
	or	r10d, AF_INET
	mov	r11d, [A1 + ALAMAT_host]
	mov	[A2], r10d
	mov	[A2 + 4], r11d
	mov	[A2 + 8], rax
	mov	eax, 16
	ret
1:	cmp	r11d, 2
	jne	2f
	or	r10d, AF_INET6
	mov	[A2], r10
	mov	[A2 + 24], eax
	mov	r10, [A1 + ALAMAT_host]
	mov	r11, [A1 + ALAMAT_host + 8]
	TUKAR_PASANGAN r10, r11, A1, rax
	mov	[A2 + 8], r10
	mov	[A2 + 16], r11
	mov	eax, SOCKADDR
2:	ret
AKHIR enet_address_to_sock_addr

FUNGSI enet_address_set_host
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	112
	mov	rbx, A1
	mov	r12d, A2d
	mov	rbp, A3
	pxor	xmm0, xmm0
	.irp i, 32, 48, 64, 80, 96
	movups	[rsp + \i], xmm0
	.endr
	mov	A1, rbp
	xor	A2d, A2d
	lea	A3, [rsp + 32]
	lea	A4, [rsp + 80]
	API	getaddrinfo
	test	eax, eax
	jnz	8f
	or	r14d, -1
	mov	r13, [rsp + 80]
	jmp	6f
1:	cmp	qword ptr [r13 + AI_ADDR], 0
	je	5f
	lea	A1, [rsp + 88]
	mov	A2, r13
	PANGGIL	enet_address_from_addr_info
	test	eax, eax
	jnz	5f
	mov	eax, [rsp + 88 + ALAMAT_type]
	mov	ecx, 10
	cmp	eax, r12d
	je	4f
	cmp	eax, 2
	jne	2f
	test	r12d, r12d
	jz	4f
	xor	ecx, ecx
	jmp	4f
2:	mov	ecx, 5
	test	r12d, r12d
	jz	4f
	xor	ecx, ecx
	cmp	r12d, 2
	jne	4f
	lea	A1, [rsp + 88]
	PANGGIL	enet_address_convert_ipv6
	mov	ecx, 3
4:	cmp	ecx, r14d
	jle	5f
	mov	r14d, ecx
	movzx	eax, word ptr [rbx + ALAMAT_port]
	mov	[rsp + 88 + ALAMAT_port], ax
	movups	xmm0, [rsp + 88]
	mov	rax, [rsp + 88 + 16]
	movups	[rbx], xmm0
	mov	[rbx + 16], rax
5:	mov	r13, [r13 + AI_NEXT]
6:	test	r13, r13
	jnz	1b
	mov	A1, [rsp + 80]
	test	A1, A1
	jz	7f
	API	freeaddrinfo
7:	test	r14d, r14d
	jns	9f
	mov	A1, rbx
	mov	A2, rbp
	PANGGIL	enet_address_set_host_ip
	test	eax, eax
	jnz	8f
	test	r12d, r12d
	jnz	9f
	mov	A1, rbx
	PANGGIL	enet_address_convert_ipv6
9:	xor	eax, eax
	jmp	10f
8:	or	eax, -1
10:	LEPAS	112
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR enet_address_set_host

FUNGSI enet_address_get_host
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	RUANG	96
	mov	rbx, A1
	mov	rbp, A2
	mov	r12, A3
	lea	A2, [rsp + 64]
	PANGGIL	enet_address_to_sock_addr
	lea	A1, [rsp + 64]
	mov	A2d, eax
	mov	A3, rbp
	mov	A4d, r12d
	xor	eax, eax
	xor	r8d, r8d
	xor	r9d, r9d
	mov	qword ptr [rsp], 8
	API	getnameinfo
	test	eax, eax
	jz	1f
	cmp	eax, -2
	mov	eax, -1
	jne	9f
	mov	A1, rbx
	mov	A2, rbp
	mov	A3, r12
	PANGGIL	enet_address_get_host_ip
	jmp	9f
1:	test	rbp, rbp
	jz	9f
	test	r12, r12
	jz	9f
2:	cmp	byte ptr [rbp], 0
	je	9f
	inc	rbp
	dec	r12
	jnz	2b
	or	eax, -1
9:	LEPAS	96
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR enet_address_get_host

FUNGSI enet_socket_bind
	SIMPAN	rbx
	RUANG	64
	mov	rbx, A1
	mov	A1, A2
	lea	A2, [rsp + 32]
	PANGGIL	enet_address_to_sock_addr
	mov	A1, rbx
	lea	A2, [rsp + 32]
	mov	A3d, eax
	API	bind
	NOL_ATAU_GALAT
	LEPAS	64
	PULIH	rbx
	ret
AKHIR enet_socket_bind

FUNGSI enet_socket_get_address
	SIMPAN	rbx
	RUANG	64
	mov	rbx, A2
	NOLKAN_SOCKADDR 32
	mov	dword ptr [rsp + 60], SOCKADDR
	lea	A2, [rsp + 32]
	lea	A3, [rsp + 60]
	API	getsockname
	cmp	eax, -1
	je	9f
	mov	A1, rbx
	lea	A2, [rsp + 32]
	PANGGIL	enet_address_from_sock_addr
9:	LEPAS	64
	PULIH	rbx
	ret
AKHIR enet_socket_get_address

FUNGSI enet_socket_listen
	RUANG	40
	mov	eax, BACKLOG
	test	A2d, A2d
	cmovs	A2d, eax
	API	listen
	NOL_ATAU_GALAT
	LEPAS	40
	ret
AKHIR enet_socket_listen

FUNGSI enet_socket_create
	RUANG	40
	xor	eax, eax
	cmp	A2d, 2
	sete	al
	inc	eax
	mov	A2d, eax
	cmp	A1d, 1
	mov	A1d, AF_INET
	mov	eax, AF_INET6
	cmovne	A1d, eax
	xor	A3d, A3d
	API	socket
	LEPAS	40
	ret
AKHIR enet_socket_create

FUNGSI enet_socket_set_option
	RUANG	72
	cmp	A2d, 11
	ja	.Ltak_dikenal
	mov	eax, A2d
	lea	r10, [rip + opsi_soket]
	movzx	r11d, word ptr [r10 + rax * 4]
	movzx	r10d, word ptr [r10 + rax * 4 + 2]
	mov	[rsp + 48], A3d
	cmp	eax, 1
	je	.Ltak_menunggu
	test	r10d, r10d
	jz	.Ltak_dikenal
	sub	eax, 6
	cmp	eax, 1
	mov	r8d, 4
	ja	1f
	mov	eax, A3d
	cdq
	mov	ecx, 1000
	idiv	ecx
	imul	edx, edx, 1000
	cdqe
	movsxd	rdx, edx
	mov	[rsp + 48], rax
	mov	[rsp + 56], rdx
	mov	r8d, 16
1:	mov	A2d, r11d
	mov	A3d, r10d
	lea	A4, [rsp + 48]
	API	setsockopt
	jmp	.Lopsi_hasil
.Ltak_menunggu:
	mov	[rsp + 56], A1d
	mov	A2d, 3
	xor	eax, eax
	API	fcntl
	mov	A3d, eax
	btr	A3d, 11
	xor	eax, eax
	cmp	[rsp + 48], eax
	setne	al
	shl	eax, 11
	or	A3d, eax
	mov	A1d, [rsp + 56]
	mov	A2d, 4
	xor	eax, eax
	API	fcntl
.Lopsi_hasil:
	NOL_ATAU_GALAT
	jmp	9f
.Ltak_dikenal:
	or	eax, -1
9:	LEPAS	72
	ret
AKHIR enet_socket_set_option

FUNGSI enet_socket_get_option
	RUANG	56
	mov	A4, A3
	cmp	A2d, 8
	je	1f
	cmp	A2d, 10
	jne	8f
	xor	A2d, A2d
	mov	A3d, 2
	jmp	2f
1:	mov	A2d, 1
	mov	A3d, 4
2:	mov	dword ptr [rsp + 48], 4
	lea	rax, [rsp + 48]
	ARG5Q	rax
	API	getsockopt
	NOL_ATAU_GALAT
9:	LEPAS	56
	ret
8:	or	eax, -1
	jmp	9b
AKHIR enet_socket_get_option

FUNGSI enet_socket_connect
	SIMPAN	rbx
	RUANG	64
	mov	rbx, A1
	mov	A1, A2
	lea	A2, [rsp + 32]
	PANGGIL	enet_address_to_sock_addr
	mov	A1, rbx
	lea	A2, [rsp + 32]
	mov	A3d, eax
	API	connect
	cmp	eax, -1
	jne	8f
	API	__errno_location
	cmp	dword ptr [rax], 0x73
	mov	eax, -1
	jne	9f
8:	xor	eax, eax
9:	LEPAS	64
	PULIH	rbx
	ret
AKHIR enet_socket_connect

FUNGSI enet_socket_accept
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	72
	mov	r12, A2
	NOLKAN_SOCKADDR 32
	mov	dword ptr [rsp + 60], SOCKADDR
	xor	A3d, A3d
	test	A2, A2
	jz	1f
	lea	A2, [rsp + 32]
	lea	A3, [rsp + 60]
1:	API	accept
	mov	rbx, rax
	cmp	eax, -1
	je	9f
	test	r12, r12
	jz	9f
	mov	A1, r12
	lea	A2, [rsp + 32]
	PANGGIL	enet_address_from_sock_addr
	test	eax, eax
	jz	9f
	or	rbx, -1
9:	mov	rax, rbx
	LEPAS	72
	PULIH	r12
	PULIH	rbx
	ret
AKHIR enet_socket_accept

FUNGSI enet_socket_shutdown
	RUANG	40
	API	shutdown
	NOL_ATAU_GALAT
	LEPAS	40
	ret
AKHIR enet_socket_shutdown

FUNGSI enet_socket_destroy
	RUANG	40
	CEK_SOKET_A1
	je	1f
	API	close
1:	LEPAS	40
	ret
AKHIR enet_socket_destroy

FUNGSI enet_socket_send
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	112
	mov	rbx, A1
	mov	r12, A3
	mov	r13, A4
	xor	eax, eax
	xor	r10d, r10d
	test	A2, A2
	jz	1f
	mov	A1, A2
	lea	A2, [rsp + 80]
	PANGGIL	enet_address_to_sock_addr
	test	eax, eax
	jz	8f
	lea	r10, [rsp + 80]
1:
	mov	[rsp + 16], r10
	mov	[rsp + 24], rax
	mov	[rsp + 32], r12
	mov	[rsp + 40], r13
	xor	eax, eax
	mov	[rsp + 48], rax
	mov	[rsp + 56], rax
	mov	[rsp + 64], rax
	mov	A1d, ebx
	lea	A2, [rsp + 16]
	mov	A3d, 0x4000
	API	sendmsg
	cmp	eax, -1
	jne	9f
	API	__errno_location
	cmp	dword ptr [rax], 11
	mov	eax, 0
	je	9f
8:	or	eax, -1
9:	LEPAS	112
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR enet_socket_send

FUNGSI enet_socket_receive
	SIMPAN	r12
	RUANG	128
	mov	r12, A2
	NOLKAN_SOCKADDR 96
	xor	eax, eax
	mov	dword ptr [rsp + 80], SOCKADDR
	lea	r10, [rsp + 96]
	mov	r11d, SOCKADDR
	test	r12, r12
	cmovz	r10, rax
	cmovz	r11, rax
	mov	[rsp + 16], r10
	mov	[rsp + 24], r11
	mov	[rsp + 32], A3
	mov	[rsp + 40], A4
	mov	[rsp + 48], rax
	mov	[rsp + 56], rax
	mov	[rsp + 64], rax
	lea	A2, [rsp + 16]
	mov	A3d, 0x4000
	API	recvmsg
	mov	[rsp + 88], eax
	cmp	eax, -1
	jne	2f
	API	__errno_location
	cmp	dword ptr [rax], 11
	je	7f
	jmp	8f
2:	test	byte ptr [rsp + 64], 0x20
	jnz	6f
	test	r12, r12
	jz	3f
	mov	A1, r12
	lea	A2, [rsp + 96]
	PANGGIL	enet_address_from_sock_addr
	test	eax, eax
	jnz	8f
3:	mov	eax, [rsp + 88]
9:	LEPAS	128
	PULIH	r12
	ret
6:	mov	eax, -2
	jmp	9b
7:	xor	eax, eax
	jmp	9b
8:	or	eax, -1
	jmp	9b
AKHIR enet_socket_receive

FUNGSI enet_socketset_select
	RUANG	56
	mov	eax, A4d
	mov	r10, A3
	PECAH_WAKTU
	mov	[rsp + 32], rdx
	mov	[rsp + 40], rax
	mov	A3, r10
	lea	r8, [rsp + 32]
	inc	A1d
	xor	A4d, A4d
	API	select
	LEPAS	56
	ret
AKHIR enet_socketset_select

FUNGSI enet_socket_wait
	SIMPAN	rbx
	RUANG	80
	mov	rbx, A2
	mov	[rsp + 32], A1d
	mov	r10d, [rbx]
	mov	eax, r10d
	and	eax, 1
	shl	eax, 2
	shr	r10d, 1
	and	r10d, 1
	or	eax, r10d
	mov	[rsp + 36], eax
	lea	A1, [rsp + 32]
	mov	A2d, 1
	API	poll
	test	eax, eax
	js	2f
	mov	ecx, 0
	jz	1f
	movzx	eax, word ptr [rsp + 38]
	mov	ecx, eax
	shr	ecx, 2
	and	ecx, 1
	and	eax, 1
	lea	ecx, [rcx + rax * 2]
1:	mov	[rbx], ecx
	xor	eax, eax
	jmp	9f
2:	API	__errno_location
	cmp	dword ptr [rax], 4
	jne	8f
	test	byte ptr [rbx], 4
	jz	8f
	mov	dword ptr [rbx], 4
	xor	eax, eax
9:	LEPAS	80
	PULIH	rbx
	ret
8:	or	eax, -1
	jmp	9b
AKHIR enet_socket_wait

FUNGSI enet_initialize
	xor	eax, eax
	ret
AKHIR enet_initialize

FUNGSI enet_deinitialize
	ret
AKHIR enet_deinitialize

.macro JAM
	lea	A1, [rsp + 32]
	xor	A2d, A2d
	API	gettimeofday
	mov	eax, [rsp + 40]
	mov	edx, 0x10624dd3
	mul	edx
	shr	edx, 6
	imul	eax, [rsp + 32], 1000
	add	eax, edx
.endm

FUNGSI enet_host_random_seed
	RUANG	40
	xor	A1d, A1d
	API	time
	LEPAS	40
	ret
AKHIR enet_host_random_seed

FUNGSI enet_time_get
	RUANG	56
	JAM
	sub	eax, [rip + jam_awal]
	LEPAS	56
	ret
AKHIR enet_time_get

FUNGSI enet_time_set
	SIMPAN	rbx
	RUANG	48
	mov	ebx, A1d
	JAM
	sub	eax, ebx
	mov	[rip + jam_awal], eax
	LEPAS	48
	PULIH	rbx
	ret
AKHIR enet_time_set

	.lcomm	jam_awal, 4

	.section .rodata
	.p2align 2
opsi_soket:
	.word	0, 0, 0, 0
	.word	1, 6
	.word	1, 8
	.word	1, 7
	.word	1, 2
	.word	1, 0x14
	.word	1, 0x15
	.word	0, 0
	.word	6, 1
	.word	0, 2
	.word	0x29, 0x1a
