#include "packets.inc"

FUNGSI session_allows
	PROLOG_SELESAI
	movzx	A2d, A2b
	xor	eax, eax
	cmp	A2d, 4
	ja	2f
	cmp	byte ptr [A1 + player_logged_in], 0
	je	1f
	inc	eax
	cmp	dword ptr [A1 + player_netid], 0
	je	1f
	cmp	qword ptr [A1 + player_current_world], 1
	sbb	eax, -1
1:	lea	A2d, [A2 + A2 * 2]
	add	A2d, eax
	mov	ecx, 042617
	bt	ecx, A2d
	setc	al
2:	ret
AKHIR session_allows

FUNGSI rate_allows
	SIMPAN	rbx
	RUANG	48
	PROLOG_SELESAI
	movzx	eax, A2b
	mov	[rsp + 32], rax
	lea	rax, [rax + rax * 2]
	lea	rbx, [A1 + rax * 4 + player_rate]
	PANGGIL	enet_time_get
	mov	rcx, [rsp + 32]
	lea	rdx, [rip + jatah]
	movss	xmm0, [rdx + rcx * 8]
	movaps	xmm1, xmm0
	cmp	byte ptr [rbx + token_bucket_started], 0
	mov	byte ptr [rbx + token_bucket_started], 1
	je	1f
	mov	r8d, eax
	sub	r8d, [rbx + token_bucket_last_ms]
	cvtsi2ss	xmm1, r8
	mulss	xmm1, [rdx + rcx * 8 + 4]
	divss	xmm1, [rip + seribu]
	addss	xmm1, [rbx + token_bucket_tokens]
	minss	xmm1, xmm0
1:	mov	[rbx + token_bucket_last_ms], eax
	xor	eax, eax
	movss	xmm0, [rip + satu]
	comiss	xmm1, xmm0
	jb	2f
	subss	xmm1, xmm0
	inc	eax
2:	movss	[rbx + token_bucket_tokens], xmm1
	LEPAS	48
	PULIH	rbx
	ret
AKHIR rate_allows

FUNGSI log_packet
	RUANG	72
	PROLOG_SELESAI
	movups	xmm0, [rcx]
	movups	xmm1, [rdx]
	movups	[rsp + 32], xmm0
	movups	[rsp + 48], xmm1
	xor	A1d, A1d
	PANGGIL	logger_enabled
	test	al, al
	jz	1f
	xor	A1d, A1d
	lea	A2, [rip + catatan_paket]
	lea	A3, [rsp + 32]
	call	t_ucap
1:	LEPAS	72
	ret
AKHIR log_packet

FUNGSI_JAGA log_failure
	SIMPAN	rbx
	RUANG	64
	PROLOG_SELESAI
	movups	xmm0, [rcx]
	movups	[rsp + 32], xmm0
	mov	[rsp + 56], rdx
	LETAK	rax, metrics_event_errors
	lock inc	qword ptr [rax]
.Lcatat:
	PANGGIL	ticks
	mov	ebx, eax
	cmp	eax, [rip + detik]
	je	2f
	cmp	dword ptr [rip + dilewati], 0
	je	1f
	mov	A1d, 3
	lea	A2, [rip + kegagalan_lain]
	lea	A3, [rip + dilewati]
	call	t_ucap
1:	mov	[rip + detik], ebx
	mov	qword ptr [rip + ditulis], 0
2:	inc	dword ptr [rip + ditulis]
	cmp	dword ptr [rip + ditulis], 5
	jbe	3f
	inc	dword ptr [rip + dilewati]
	jmp	4f
3:	mov	A1, [rsp + 56]
	PANGGIL	strlen
	mov	[rsp + 48], rax
	mov	A1d, 3
	lea	A2, [rip + kegagalan]
	lea	A3, [rsp + 32]
	call	t_ucap
.Ltercatat:
	nop
4:	INGAT
	LEPAS	64
	PULIH	rbx
	ret
	LANJUT
.Lhabis:
	mov	A1, rax
	PANGGIL	__cxa_begin_catch
	mov	ecx, 2
	call	__acrt_iob_func
	mov	A2, rax
	lea	A1, [rip + kehabisan]
	PANGGIL	fputs
	PANGGIL	__cxa_end_catch
	jmp	4b
.Lujung:
TABEL_JAGA log_failure
	JAGA	log_failure, .Lcatat, .Ltercatat, .Lhabis, 1
	LEWAT	log_failure, .Ltercatat, .Lujung
TABEL_SELESAI log_failure

	.data
	.p2align 3
detik:	.long	0, 0
ditulis:
	.long	0
dilewati:
	.long	0
RESEP catatan_paket
	TEKS	"paket "
	TEKS_DARI	0
	TEKS	": "
	TEKS_DARI	2
	.byte	0
kegagalan_lain:
	ANGKA_U32	0
	TEKS	" kegagalan lain tidak dicatat"
	.byte	0
kegagalan:
	TEKS_DARI	0
	TEKS	" gagal: "
	TEKS_DARI	2
	.byte	0
kehabisan:
	.asciz	"[gagal] kehabisan memori saat mencatat kegagalan\n"
	.p2align 3
jatah:	.float	40, 20
	.float	4, 0.5
	.float	2
	.long	0x3d088889
	.float	20, 10
	.float	15, 5
	.float	10, 2
	.float	120, 70
	.float	30, 12
	.float	100, 50
seribu:	.float	1000
satu:	.float	1
	.text
