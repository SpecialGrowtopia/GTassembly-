#include "actions.inc"

FUNGSI action_respawn_spike
	PROLOG_SELESAI
	xor	A3d, A3d
	jmp	d_lahir
AKHIR action_respawn_spike
