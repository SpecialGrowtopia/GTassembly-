#include "macros.inc"

#define INFO 1
#define ERROR 3

#define print print_line

FUNGSI print
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	56
	PROLOG_SELESAI
	mov	rbx, A1
	test	rbx, rbx
	jz	1f
	mov	r12, A2
	mov	ecx, 1
	PANGGIL_DLL	__acrt_iob_func
	cmp	r12, rax
	mov	r12d, INFO
	mov	eax, ERROR
	cmovne	r12d, eax
	mov	A1, rbx
	PANGGIL	strlen
	mov	[rsp + 32 + SV_panjang], rax
	mov	[rsp + 32 + SV_teks], rbx
	lea	rdx, [rsp + 32]
	mov	A1d, r12d
	PANGGIL	logger_write
1:	LEPAS	56
	PULIH	r12
	PULIH	rbx
	ret
AKHIR print
