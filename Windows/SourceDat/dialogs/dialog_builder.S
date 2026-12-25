#include "macros.inc"

#define TEKS_ARG(win, lin) TEKS_BERSIH_SV win
#define ANGKA_ARG(jenis, win, lin) ANGKA_##jenis win
#define HURUF_ARG(win, lin) HURUF win
#define DARI_TUMPUKAN 3

.macro BARIS nama
	FUNGSI	\nama
	PROLOG_SELESAI
	lea	rax, [rip + 1f]
	jmp	baris
	AKHIR	\nama
	RESEP	1
.endm

RESEP akhir_dialog
	TEKS	"end_dialog|"
	TEKS_ARG(0, 0)
	TEKS	"|"
	TEKS_ARG(1, 2)
	TEKS	"|"
	TEKS_ARG(2, 4)
	TEKS	"|\n"
RESEP_SELESAI
