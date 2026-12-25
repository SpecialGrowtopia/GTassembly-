#include "actions.inc"

#define JAM 104
MASUK command_time, 168
	lea	A1, [rsp + JAM]
	PANGGIL	local_time_now
	mov	eax, [rsp + JAM + tm_mday]
	mov	ecx, [rsp + JAM + tm_mon]
	lea	r9, [T(0)]
	call	d_tanggal
	mov	ecx, 10
.macro PULUHAN letak, k
	mov	eax, [rsp + JAM + \letak]
	xor	edx, edx
	div	ecx
	add	eax, '0'
	add	edx, '0'
	mov	[T(\k)], eax
	mov	[T(\k + 1)], edx
.endm
	PULUHAN	tm_hour, 5
	PULUHAN	tm_min, 7
	KIRIM	.Lpukul
KELUAR command_time, 168

KONSOL .Lpukul
	TEKS "`2Growtopia Time (EDT/UTC-5): "
	TEKS_DARI 0
	TEKS " "
	ANGKA_I32 2
	TEKS_DARI 3
	TEKS ", "
	HURUF 5
	HURUF 6
	TEKS ":"
	HURUF 7
	HURUF 8
	TEKS "."
RESEP_SELESAI
