#include "tiles.inc"

	.data
	.globl	holiday_now
holiday_now:
	.byte	0

FUNGSI local_time_now
	SIMPAN	rbx
	RUANG	48
	PROLOG_SELESAI
	mov	rbx, A1
	pxor	xmm0, xmm0
	movups	[rbx], xmm0
	movups	[rbx + 16], xmm0
	movups	[rbx + tm_UKURAN - 16], xmm0
	xor	A1d, A1d
	call	_time64
	mov	[rsp + 32], rax
	mov	rcx, rbx
	lea	rdx, [rsp + 32]
	call	_localtime64_s
	mov	rax, rbx
	PULANG	48, 1
AKHIR local_time_now

FUNGSI holiday_on
	PROLOG_SELESAI
	xor	eax, eax
	mov	r8d, [A1 + tm_bulan]
	cmp	r8d, 9
	ja	1f
	mov	r9d, [A1 + tm_hari]
	lea	r10, [rip + acara]
	movzx	ecx, byte ptr [r10 + r8 * 2]
	sub	r9d, ecx
	cmp	r9d, 7
	ja	1f
	movzx	eax, byte ptr [r10 + r8 * 2 + 1]
1:	ret
AKHIR holiday_on

FUNGSI check_for_holiday
	RUANG	104
	PROLOG_SELESAI
	lea	A1, [rsp + 32]
	call	local_time_now
	mov	A1, rax
	call	holiday_on
	mov	[rip + holiday_now], al
	LEPAS	104
	ret
AKHIR check_for_holiday

LOKAL pilih
	PROLOG_SELESAI
	movzx	r8d, byte ptr [rip + holiday_now]
1:	movzx	r9d, byte ptr [r10]
	movzx	eax, byte ptr [r10 + 1]
	movzx	r11d, byte ptr [r10 + 2]
	add	r10, 3
	cmp	r9d, r8d
	je	2f
	cmp	r9d, 255
	je	2f
	add	r10, rax
	add	r10, r11
	jmp	1b
2:	ret
AKHIR pilih

FUNGSI game_theme_string
	PROLOG_SELESAI
	lea	r10, [rip + tema]
.Lsatu_teks:
	call	pilih
	mov	A2, r10
	mov	A3, rax
	LOMPAT	t_buat
AKHIR game_theme_string

FUNGSI holiday_banner
	PROLOG_SELESAI
	lea	r10, [rip + spanduk]
	jmp	.Lsatu_teks
AKHIR holiday_banner

FUNGSI holiday_greeting
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	lea	r10, [rip + salam]
	call	pilih
	lea	r12, [r10 + rax]
	mov	r13, r11
	mov	A2, r10
	mov	A3, rax
	call	t_buat
	lea	A1, [rbx + STR_UKURAN]
	mov	A2, r12
	mov	A3, r13
	call	t_buat
	mov	rax, rbx
	LEPAS	32
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR holiday_greeting

.macro TEKS_HARI hari, satu, dua=""
	.byte	\hari, .Lb\@ - .La\@, .Lc\@ - .Lb\@
.La\@:	.ascii	"\satu"
.Lb\@:	.ascii	"\dua"
.Lc\@:
.endm
#define VALENTINES 1
#define PATRICKS 2
#define CINCO 5
#define SUMMERFEST 6
#define HALLOWEEN 8
#define G4G 18
#define BAWAAN 255
	DATA_TETAP
acara:	.byte	0, 0, 13, VALENTINES, 14, PATRICKS, 0, 0, 5, CINCO, 0, 0, 10, SUMMERFEST, 0, 0, 0, 0, 23, HALLOWEEN
tema:	TEKS_HARI VALENTINES, "valentines-theme"
	TEKS_HARI PATRICKS, "patricks-theme"
	TEKS_HARI CINCO, "cinco-theme"
	TEKS_HARI SUMMERFEST, "summerfest-theme"
	TEKS_HARI G4G, "g4g-theme"
	TEKS_HARI BAWAAN, ""
spanduk: TEKS_HARI VALENTINES, "interface/large/gui_valentine_banner.rttex"
	TEKS_HARI CINCO, "interface/large/news_banner_split.rttex"
	TEKS_HARI BAWAAN, "interface/large/news_banner.rttex"
salam:	TEKS_HARI VALENTINES, "`5Valentine's Week!``", "`4Happy Valentine's Week!``"
	TEKS_HARI PATRICKS, "`5St. Patrick's Week!``", "`2Happy St. Patrick's Day!``"
	TEKS_HARI CINCO, "Cinco De Mayo Week``", "`3It's Approximately `2Cinco `wDe `4Mayo!`` Party with your friends and smash Piñatas for prizes!``"
	TEKS_HARI SUMMERFEST, "`5Summerfest``", "`3Party down, it's `4Summerfest!`` Collect Fireworks and celebrate!``"
	TEKS_HARI HALLOWEEN, "`5Halloween``", "`6It's `4Halloween!`` Visit the world `4GROWGANOTH`` to sacrifice your items to Almighty Growganoth!``"
	TEKS_HARI G4G, "`5Grow4Good Week!``", "It's `2Grow4Good!`` Complete tasks, earn rewards and contribute to a great cause!"
	TEKS_HARI BAWAAN, ""
	.text
