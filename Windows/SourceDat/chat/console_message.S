#include "actions.inc"

FUNGSI send_console_message
	RUANG	56
	PROLOG_SELESAI
	mov	dword ptr [T(0)], -1
	mov	[T(0) + 4], A4d
	mov	[T(1)], A2
	mov	[T(2)], A3d
	lea	A2, [rip + isi]
	call	d_kirim_ke
	LEPAS	56
	ret
AKHIR send_console_message

DAFTAR isi
	ARG_TETAP "OnConsoleMessage"
	ARG_STR 1
	ARG_I32 2
	DARI_NETID 0
RESEP_SELESAI
