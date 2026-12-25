#include "actions.inc"

#define S_GHOST 1

MASUK command_ghost, 40
	BOLEH	"ghost"
	jz	9f
	JATAH	J_LOOK
	jz	9f
	mov	A1, [rbx + ENetEvent_peer]
	mov	rax, [A1 + ENetPeer_data]
	xor	dword ptr [rax + player_state], S_GHOST
	PANGGIL	send_set_clothing
KELUAR command_ghost, 40
