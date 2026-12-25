#include "actions.inc"

FUNGSI get_weather_id
	PROLOG_SELESAI
	lea	r10, [rip + .Lcuaca]
	jmp	d_tabel_id
AKHIR get_weather_id
	.section TETAP
	.p2align 1
.Lcuaca:
	.short	830, 1
	.short	934, 2
	.short	946, 3
	.short	984, 5
	.short	1060, 6
	.short	1136, 7
	.short	1210, 8
	.short	1490, 10
	.short	1364, 11
	.short	1532, 14
	.short	1750, 15
	.short	2046, 17
	.short	2284, 18
	.short	2744, 19
	.short	3252, 20
	.short	3446, 21
	.short	3534, 22
	.short	3694, 23
	.short	3832, 29
	.short	4242, 30
	.short	4486, 31
	.short	4774, 32
	.short	4892, 33
	.short	5000, 34
	.short	5112, 35
	.short	5654, 36
	.short	5716, 37
	.short	6854, 42
	.short	7380, 43
	.short	7644, 44
	.short	8556, 45
	.short	8738, 46
	.short	8836, 47
	.short	8896, 48
	.short	10286, 51
	.short	11880, 59
	.short	12054, 60
	.short	12056, 61
	.short	12408, 62
	.short	12844, 64
	.short	13004, 65
	.short	13070, 66
	.short	13640, 69
	.short	13690, 70
	.short	14032, 71
	.short	14094, 72
	.short	14598, 76
	.short	14802, 77
	.short	14896, 78
	.short	15150, 79
	.short	15240, 80
	.short	0, 0

MASUK command_weather, 40
	BOLEH_ARGUMEN "weather"
	jz	9f
	xor	r8d, r8d
	mov	r9d, 999
	call	d_angka_chat
	mov	[T(0)], rcx
	lea	A2, [rip + .Lcara]
	lea	rcx, [rip + .Lganti]
	cmove	A2, rcx
	call	d_kirim
KELUAR command_weather, 40

KONSOL .Lcara
	TEKS "`6>> Usage: /weather <number>``"
RESEP_SELESAI
DAFTAR .Lganti
	ARG_TETAP "OnSetCurrentWeather"
	ARG_I32 0
RESEP_SELESAI
