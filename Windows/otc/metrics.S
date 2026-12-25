#include "macros.inc"

#define KOTAK 240
#define H_maks 960
#define H_UKURAN 964
#define MAKS_JARAK 86400

#define record metrics_histogram_record
#define read metrics_histogram_read

.macro WADAH nama, n
	.globl	\nama
	.p2align 6
\nama:	.skip	\n
.endm

	.bss
	WADAH	metrics_loop_us, H_UKURAN
	WADAH	metrics_event_us, H_UKURAN
	WADAH	metrics_world_save_us, H_UKURAN
	WADAH	metrics_db_queue, H_UKURAN
	.p2align 6
hitungan:
	.globl	metrics_slow_rounds, metrics_event_errors, metrics_https_served, metrics_https_rejected, metrics_https_failed
metrics_slow_rounds:	.quad	0
metrics_event_errors:	.quad	0
metrics_https_served:	.quad	0
metrics_https_rejected:	.quad	0
metrics_https_failed:	.quad	0

	.data
	.p2align 3
baris:	.quad	n_event - n_putaran, n_putaran, metrics_loop_us, 2
	.quad	n_world - n_event, n_event, metrics_event_us, 2
	.quad	n_db - n_world, n_world, metrics_world_save_us, 2
	.quad	n_us - n_db, n_db, metrics_db_queue, 0
baris_akhir:
jarak:	.long	-1

RESEP n_putaran
		.ascii	"metrik: putaran"
n_event:	.ascii	"; event"
n_world:	.ascii	"; simpan world"
n_db:		.ascii	"; antrean db"
n_us:		.ascii	"us"
n_env:		.asciz	"GT_METRICS"
persen:		.byte	50, 95, 99
RESEP r_sepi
	TEKS_DARI 0
	TEKS	" -"
	.byte	0
RESEP r_ada
	TEKS_DARI 0
	TEKS	" n="
	ANGKA_I64 2
	TEKS	" p50="
	ANGKA_I64 3
	TEKS	" p95="
	ANGKA_I64 4
	TEKS	" p99="
	ANGKA_I64 5
	TEKS	" maks="
	ANGKA_I64 6
	TEKS_DARI 7
	.byte	0
RESEP r_ekor
	TEKS	"; putaran lambat="
	ANGKA_I64 0
	TEKS	" event gagal="
	ANGKA_I64 1
	TEKS	"; https dijawab="
	ANGKA_I64 2
	TEKS	" ditolak="
	ANGKA_I64 3
	TEKS	" gagal="
	ANGKA_I64 4
	TEKS	"; log dibuang="
	ANGKA_I64 5
	RESEP_SELESAI

FUNGSI record
	PROLOG_SELESAI
	mov	r10, A1
	mov	eax, -1
	cmp	A2, rax
	cmovb	rax, A2
	mov	ecx, eax
	or	ecx, 8
	bsr	ecx, ecx
	sub	ecx, 3
	mov	edx, eax
	shr	edx, cl
	lea	edx, [rdx + rcx * 8]
	lock inc	dword ptr [r10 + rdx * 4]
	mov	edx, eax
	mov	eax, [r10 + H_maks]
1:	cmp	eax, edx
	jae	2f
	lock cmpxchg	[r10 + H_maks], edx
	jne	1b
2:	ret
AKHIR record

FUNGSI read
	SIMPAN	rbx
	RUANG	976
	PROLOG_SELESAI
	mov	r10, A1
	mov	r11, A2
	movzx	r9d, A3b
	neg	r9d
	xor	r8d, r8d
	xor	ecx, ecx
1:	mov	eax, [r11 + rcx * 4]
	test	eax, r9d
	jz	2f
	xor	eax, eax
	xchg	eax, [r11 + rcx * 4]
2:	mov	[rsp + rcx * 4], eax
	add	r8, rax
	inc	ecx
	cmp	ecx, KOTAK + 1
	jb	1b
	sub	r8, rax
	mov	[r10], r8
	mov	[r10 + 32], rax
	xor	r11d, r11d
	mov	[r10 + 8], r11
	mov	[r10 + 16], r11
	mov	[r10 + 24], r11
	test	r8, r8
	jz	6f
	xor	r9d, r9d
	mov	rbx, -1
3:	lea	rax, [rip + persen]
	movzx	eax, byte ptr [rax + r11]
	imul	rax, r8
	add	rax, 99
	xor	edx, edx
	mov	ecx, 100
	div	rcx
4:	inc	rbx
	mov	edx, [rsp + rbx * 4]
	add	r9, rdx
	cmp	r9, rax
	jb	4b
	mov	ecx, ebx
	shr	ecx, 3
	sub	ecx, 1
	adc	ecx, 0
	lea	edx, [rcx * 8 - 1]
	mov	eax, ebx
	sub	eax, edx
	shl	rax, cl
	dec	rax
	cmp	rax, [r10 + 32]
	cmova	rax, [r10 + 32]
	mov	[r10 + r11 * 8 + 8], rax
	mov	edx, [rsp + rbx * 4]
	sub	r9, rdx
	dec	rbx
	inc	r11d
	cmp	r11d, 3
	jb	3b
6:	mov	rax, r10
	LEPAS	976
	PULIH	rbx
	ret
AKHIR read

FUNGSI metrics_timer_init
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	[rbx], A2
	call	now_us
	mov	[rbx + 8], rax
	LEPAS	32
	PULIH	rbx
	ret
AKHIR metrics_timer_init
	SAMA_DENGAN	metrics_timer_init_base, metrics_timer_init

FUNGSI metrics_timer_destroy
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	call	now_us
	sub	rax, [rbx + 8]
	mov	A2, rax
	mov	A1, [rbx]
	LEPAS	32
	PULIH	rbx
	jmp	record
AKHIR metrics_timer_destroy
	SAMA_DENGAN	metrics_timer_destroy_base, metrics_timer_destroy

LOKAL setelan
	RUANG	40
	PROLOG_SELESAI
	mov	eax, [rip + jarak]
	test	eax, eax
	jns	2f
	lea	A1, [rip + n_env]
	PANGGIL	getenv
	test	rax, rax
	jz	1f
	mov	A1, rax
	xor	A2d, A2d
	mov	A3d, 10
	PANGGIL	strtol
	cdqe
	xor	edx, edx
	test	rax, rax
	cmovs	rax, rdx
	mov	edx, MAKS_JARAK
	cmp	rax, rdx
	cmova	rax, rdx
1:	mov	[rip + jarak], eax
2:	LEPAS	40
	ret
AKHIR setelan

FUNGSI metrics_enabled
	RUANG	40
	PROLOG_SELESAI
	call	setelan
	LEPAS	40
	test	eax, eax
	setnz	al
	jnz	1f
	xor	A1d, A1d
	LOMPAT	logger_enabled
1:	ret
AKHIR metrics_enabled

FUNGSI metrics_interval_ms
	RUANG	40
	PROLOG_SELESAI
	call	setelan
	imul	ecx, eax, 1000
	cmp	eax, 1
	mov	eax, 60000
	cmova	eax, ecx
	LEPAS	40
	ret
AKHIR metrics_interval_ms

FUNGSI metrics_report
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	104
	PROLOG_SELESAI
	mov	r12, A1
	lea	rax, [r12 + STR_lokal]
	mov	[r12], rax
	and	qword ptr [r12 + STR_panjang], 0
	lea	rbx, [rip + baris]
1:	movups	xmm0, [rbx]
	movups	[rsp + 32], xmm0
	mov	rax, [rbx + 24]
	mov	[rsp + 32 + 56], rax
	lea	rax, [rip + n_us]
	mov	[rsp + 32 + 64], rax
	lea	A1, [rsp + 32 + 16]
	mov	A2, [rbx + 16]
	mov	A3d, 1
	call	read
	lea	A2, [rip + r_sepi]
	lea	rax, [rip + r_ada]
	cmp	qword ptr [rsp + 32 + 16], 0
	cmovne	A2, rax
	mov	A1, r12
	lea	A3, [rsp + 32]
	call	t_susun
	add	rbx, 32
	lea	rax, [rip + baris_akhir]
	cmp	rbx, rax
	jne	1b
	PANGGIL	logger_dropped
	mov	[rsp + 32 + 40], rax
	lea	rdx, [rip + hitungan]
	mov	ecx, 4
2:	xor	eax, eax
	xchg	rax, [rdx + rcx * 8]
	mov	[rsp + 32 + rcx * 8], rax
	dec	ecx
	jns	2b
	mov	A1, r12
	lea	A2, [rip + r_ekor]
	lea	A3, [rsp + 32]
	call	t_susun
	LEPAS	104
	PULIH	r12
	PULIH	rbx
	ret
AKHIR metrics_report
