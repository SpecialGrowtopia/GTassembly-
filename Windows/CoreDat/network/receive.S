#include "packets.inc"

FUNGSI_JAGA on_receive
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, [A1 + EVENT_packet]
	test	rbx, rbx
	jz	1f
.Ldari:	call	terima
.Lsampai:
	mov	A1, rbx
	PANGGIL	enet_packet_destroy
1:	INGAT
	LEPAS	32
	PULIH	rbx
	ret
	LANJUT
.Lbersih:
	mov	A1, rbx
	mov	rbx, rax
	PANGGIL	enet_packet_destroy
	mov	A1, rbx
	PANGGIL	_Unwind_Resume
	nop
.Lujung:
TABEL_JAGA on_receive
	JAGA	on_receive, .Ldari, .Lsampai, .Lbersih
	LEWAT	on_receive, .Lsampai, .Lujung
TABEL_SELESAI on_receive

.macro DUA_SV
.endm

LOKAL terima
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	RUANG	136
	PROLOG_SELESAI
#define ISI 32
#define NAMA 96
#define PIPA 48
#define FIELD 72
#define HASH 80
	mov	rbx, A1
	mov	rbp, [A1 + EVENT_packet]
	mov	r13, [A1 + EVENT_peer]
	cmp	qword ptr [rbp + PAKET_dataLength], 0
	je	.Lkeluar
	test	r13, r13
	jz	.Lkeluar
	mov	r12, [r13 + PEER_data]
	test	r12, r12
	jz	.Lkeluar
	cmp	dword ptr [r13 + PEER_state], PEER_TERSAMBUNG
	jne	.Lkeluar
	cmp	byte ptr [r12 + player_displaced], 0
	jne	.Lkeluar
	PANGGIL	ticks
	cmp	eax, [r12 + player_rl_pkt_sec]
	je	1f
	mov	[r12 + player_rl_pkt_sec], eax
	mov	word ptr [r12 + player_rl_pkt_count], 1
	jmp	2f
1:	inc	word ptr [r12 + player_rl_pkt_count]
	cmp	word ptr [r12 + player_rl_pkt_count], 121
	jb	2f
	jne	.Lkeluar
	inc	word ptr [r12 + player_rl_pkt_strikes]
	cmp	word ptr [r12 + player_rl_pkt_strikes], 5
	jb	.Lkeluar
	mov	A1, r13
	PANGGIL	action_kick
	jmp	.Lkeluar
2:	mov	r8, [rbp + PAKET_data]
	mov	rax, [rbp + PAKET_dataLength]
	movzx	ecx, byte ptr [r8]
	sub	ecx, 2
	cmp	ecx, 1
	jbe	.Lteks
	cmp	ecx, 2
	jne	.Lkeluar

	cmp	rax, move_packet_UKURAN
	jb	.Lkeluar
	movzx	A1d, byte ptr [r8 + 4]
	PANGGIL	find_move_packet
	mov	r13, rax
	cmp	qword ptr [rax + packet_entry_handler], 0
	je	.Lkeluar
	mov	A1, [rax + packet_entry_name]
	mov	[rsp + NAMA + 8], A1
	PANGGIL	strlen
	mov	[rsp + NAMA], rax
	mov	A1, r12
	movzx	A2d, byte ptr [r13 + packet_entry_need]
	call	session_allows
	test	al, al
	jz	.Lsesi
	mov	A1, r12
	movzx	A2d, byte ptr [r13 + packet_entry_rate]
	call	rate_allows
	lea	A2, [rip + terlalu_sering]
	test	al, al
	jz	.Ltolak
	lea	A1, [rsp + ISI]
	mov	A2, [rbp + PAKET_data]
	call	make_move_packet
	mov	eax, [rbp + PAKET_dataLength]
	sub	eax, move_packet_UKURAN
	mov	[rsp + ISI + move_packet_size], eax
	cmp	byte ptr [r13 + packet_entry_need], 4
	jne	3f
	movups	xmm0, [rsp + ISI + move_packet_pos]
	movaps	xmm1, [rip + tak_hingga]
	andps	xmm0, xmm1
	pcmpeqd	xmm0, xmm1
	pmovmskb	eax, xmm0
	test	eax, eax
	jnz	.Lkeluar
3:	cmp	byte ptr [r13 + packet_entry_punches_tile], 0
	je	4f
	movsd	xmm0, [rsp + ISI + move_packet_punch]
	movaps	xmm1, [rip + ukuran_dunia]
	xorps	xmm2, xmm2
	cmpleps	xmm1, xmm0
	cmpltps	xmm0, xmm2
	orps	xmm0, xmm1
	movmskps	eax, xmm0
	test	eax, eax
	jnz	.Lkeluar
4:	mov	A3, [r13 + packet_entry_handler]
.Ljalankan:
	mov	A1, rbx
	lea	A2, [rsp + ISI]
	lea	A4, [rsp + NAMA]
	call	terjaga
.Lkeluar:
	INGAT
	LEPAS	136
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
	LANJUT

.Lpanjang:
	lea	A2, [rip + salah_panjang]
	jmp	.Ltolak
.Lsesi:	lea	A2, [rip + salah_sesi]
.Ltolak:
	lea	A1, [rsp + NAMA]
	DUA_SV
	call	log_packet
	jmp	.Lkeluar

.Lteks:	lea	rcx, [rax - 6]
	cmp	rcx, 8192 - 6
	ja	.Lkeluar
	add	r8, 4
	mov	r9, r8
	lea	r10, [r8 + rax - 5]
	mov	[rsp + ISI], r8
	xor	r11d, r11d
1:	movzx	eax, byte ptr [r8]
	inc	r8
	cmp	al, 0x20
	jb	4f
	cmp	al, 0x7f
	je	3f
	cmp	al, '|'
	jne	2f
5:	inc	r11d
	cmp	r11d, 2
	ja	2f
	mov	[rsp + PIPA - 8 + r11 * 8], r9
2:	mov	[r9], al
	inc	r9
3:	cmp	r8, r10
	jne	1b
	jmp	6f
4:	cmp	al, '\r'
	je	2b
	cmp	al, '\t'
	je	2b
	cmp	al, '\n'
	mov	al, '|'
	je	5b
	jmp	3b
6:	mov	byte ptr [r9], 0
	mov	r8, [rsp + ISI]
	mov	rdx, r9
	sub	rdx, r8
	mov	[rsp + ISI + STR_panjang], rdx
	jz	7f
	xor	eax, eax
	cmp	byte ptr [r9 - 1], '|'
	setne	al
	add	eax, r11d
	mov	[rsp + FIELD], eax
	xor	edx, edx
	test	r11d, r11d
	jz	7f
	mov	rcx, [rsp + PIPA]
	lea	rax, [rcx + 1]
	cmp	rax, r9
	je	7f
	mov	rdx, rcx
	sub	rdx, r8
	cmp	rdx, 8
	jb	8f
	mov	r10, [r8]
	je	2f
	cmp	rdx, 10
	je	3f
	cmp	rdx, 13
	jne	8f
	lea	rax, [rip + requestedName]
	cmp	r10, [rax]
	jne	8f
	mov	r10, [r8 + 5]
	cmp	r10, [rax + 5]
	jne	8f
	lea	r8, [rip + login_player]
	mov	edx, 10
	jmp	7f
2:	cmp	r10, [rip + protocol]
	je	7f
	jmp	8f
3:	cmp	r10, [rip + login_player]
	jne	8f
	cmp	word ptr [r8 + 8], 'm' | 'e' << 8
	je	7f
8:	cmp	r11d, 2
	cmovae	r9, [rsp + PIPA + 8]
	mov	rdx, r9
	sub	rdx, r8
7:	mov	[rsp + NAMA], rdx
	mov	[rsp + NAMA + 8], r8
	mov	A1, r8
	mov	A2, [rsp + NAMA]
	mov	A3d, 0xc70f6907
	PANGGIL	HASH_BYTES
	mov	[rsp + HASH], rax
	LETAK	rcx, action_table
	xor	edx, edx
	div	qword ptr [rcx + 8]
	mov	rcx, [rcx]
	mov	r13, [rcx + rdx * 8]
	test	r13, r13
	jz	.Ltidak_dikenal
1:	mov	r13, [r13]
	test	r13, r13
	jz	.Ltidak_dikenal
	mov	rax, [rsp + HASH]
	cmp	rax, [r13 + SIMPUL_hash]
	jne	1b
	mov	A3, [rsp + NAMA]
	cmp	A3, [r13 + 8]
	jne	1b
	mov	A1, [rsp + NAMA + 8]
	mov	A2, [r13 + 16]
	PANGGIL	memcmp
	test	eax, eax
	jnz	1b
	add	r13, SIMPUL_isi
	movzx	eax, word ptr [r13 + action_entry_max_size]
	cmp	[rbp + PAKET_dataLength], rax
	ja	.Lpanjang
	movzx	eax, byte ptr [r13 + action_entry_min_fields]
	cmp	[rsp + FIELD], eax
	jb	.Lpanjang
	mov	A1, r12
	movzx	A2d, byte ptr [r13 + action_entry_need]
	call	session_allows
	test	al, al
	jz	.Lsesi
	mov	A1, r12
	movzx	A2d, byte ptr [r13 + action_entry_rate]
	call	rate_allows
	lea	A2, [rip + terlalu_sering]
	mov	rbp, [r13 + action_entry_busy]
	test	al, al
	jz	2f
	lea	A2, [rip + diterima]
	mov	rbp, [r13 + action_entry_handler]
2:	lea	A1, [rsp + NAMA]
	DUA_SV
	call	log_packet
	mov	A3, rbp
	test	rbp, rbp
	jnz	.Ljalankan
	jmp	.Lkeluar

.Ltidak_dikenal:
	lea	A1, [rip + teks]
	lea	A2, [rip + tidak_dikenal]
	DUA_SV
	call	log_packet
	cmp	byte ptr [r12 + player_logged_in], 0
	je	.Lkeluar
	sub	qword ptr [rsp + NAMA], 7
	jb	.Lkeluar
	mov	A1, [rsp + NAMA + 8]
	add	qword ptr [rsp + NAMA + 8], 7
	lea	A2, [rip + aksi]
	mov	A3d, 7
	PANGGIL	memcmp
	test	eax, eax
	jnz	.Lkeluar
	lea	A1, [rip + sv_aksi]
	lea	A2, [rsp + NAMA]
	DUA_SV
	PANGGIL	missing_feature_note
	jmp	.Lkeluar
AKHIR terima

FUNGSI_JAGA terjaga, 0
	SIMPAN	rbx
	SIMPAN	rbp
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A4
.Lpanggil:
	call	A3
.Lterpanggil:
	nop
1:	INGAT
	LEPAS	40
	PULIH	rbp
	PULIH	rbx
	ret
	LANJUT
.Ltangkap:
	mov	ebp, edx
	mov	A1, rax
	PANGGIL	__cxa_begin_catch
	lea	A3, [rip + tidak_jelas]
	cmp	ebp, 1
	jne	2f
	mov	A1, rax
	mov	rax, [rax]
	call	[rax + 16]
	mov	A3, rax
2:	mov	A1, rbx
	mov	A2, A3
	call	log_failure
	PANGGIL	__cxa_end_catch
	jmp	1b
.Lakhir_terjaga:
TABEL_JAGA terjaga
	JAGA	terjaga, .Lpanggil, .Lterpanggil, .Ltangkap, 1
	LEWAT	terjaga, .Lterpanggil, .Lakhir_terjaga
TABEL_DUA terjaga, _ZTISt9exception

.macro SV nama, isi:vararg
\nama:	.quad	78f - 77f, 77f
77:	.ascii	\isi
78:	.p2align 3
.endm
A_DATA
	SV	terlalu_sering, "ditolak: terlalu sering"
	SV	salah_panjang, "ditolak: panjang atau jumlah field"
	SV	salah_sesi, "ditolak: keadaan sesi tidak cocok"
	SV	diterima, "diterima"
	SV	teks, "teks"
	SV	tidak_dikenal, "aksi tidak dikenal"
	SV	sv_aksi, "aksi"
	.p2align 4
tak_hingga:
	.long	0x7f800000, 0x7f800000, 0x7f800000, 0x7f800000
ukuran_dunia:
	.float	100, 60, 1, 1
protocol:
	.ascii	"protocol"
login_player:
	.ascii	"tankIDName"
requestedName:
	.ascii	"requestedName"
aksi:	.ascii	"action|"
tidak_jelas:
	.asciz	"kegagalan tidak dikenal"
	.text
