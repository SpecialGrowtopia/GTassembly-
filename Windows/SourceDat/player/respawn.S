#include "actions.inc"

FUNGSI action_respawn
	PROLOG_SELESAI
	mov	A3d, 1
	jmp	d_lahir
AKHIR action_respawn
