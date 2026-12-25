#include "actions.inc"

SAMA_DENGAN missing_feature_action, missing_feature_reply
FUNGSI missing_feature_reply
	PROLOG_SELESAI
	lea	A2, [rip + .Lbelum]
	jmp	d_balas
AKHIR missing_feature_reply
KONSOL .Lbelum
	TEKS "`oFitur ini belum tersedia di server ini.``"
RESEP_SELESAI

#define MAX_NAMES 100
#define MAX_LENGTH 48
MASUK missing_feature_note, 72
	mov	rax, [rdx + SV_teks]
	mov	rdx, [rdx + SV_panjang]
	mov	r8, [rcx + SV_teks]
	mov	rcx, [rcx + SV_panjang]
	mov	[T(0)], rcx
	mov	[T(1)], r8
	mov	[T(2)], rdx
	mov	[T(3)], rax
	lea	rcx, [rdx - 1]
	cmp	rcx, MAX_LENGTH
	jae	9f
	cmp	dword ptr [rip + banyak], MAX_NAMES
	jae	9f
1:	movzx	ecx, byte ptr [rax + rdx - 1]
	cmp	ecx, '_'
	je	2f
	lea	r8d, [rcx - '0']
	cmp	r8d, 10
	jb	2f
	or	ecx, 32
	sub	ecx, 'a'
	cmp	ecx, 26
	jae	9f
2:	dec	rdx
	jnz	1b
	lea	rbx, [rip + terlihat]
	mov	rbp, [rbx + STR_panjang]
	mov	A1, rbx
	lea	A2, [rip + .Lentri]
	lea	A3, [T(0)]
	call	t_susun
	mov	A1, [rbx]
	lea	A2, [A1 + rbp]
	add	rbp, A1
	PANGGIL	strstr
	cmp	rax, rbp
	je	3f
	mov	byte ptr [rbp], 0
	sub	rbp, [rbx]
	mov	[rbx + STR_panjang], rbp
	jmp	9f
3:	inc	dword ptr [rip + banyak]
	mov	A1d, 1
	lea	A2, [rip + .Lcatatan]
	lea	A3, [T(0)]
	call	t_ucap
KELUAR missing_feature_note, 72
	.data
	.p2align 3
terlihat:
	.quad	terlihat + STR_lokal, 0, 0, 0
	.bss
banyak:	.zero	4
	.text
RESEP .Lentri
	TEKS "\n"
	TEKS_DARI 0
	TEKS " "
	TEKS_DARI 2
	TEKS "\n"
RESEP_SELESAI
RESEP .Lcatatan
	TEKS "belum ditangani server: "
	TEKS_DARI 0
	TEKS " "
	TEKS_DARI 2
RESEP_SELESAI
