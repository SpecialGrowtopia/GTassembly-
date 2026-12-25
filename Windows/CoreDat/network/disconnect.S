#include "packets.inc"

FUNGSI on_disconnect
	PROLOG_SELESAI
	lea	A2, [rip + kosong]
	LOMPAT	action_quit
AKHIR on_disconnect

A_STRING kosong, ""
