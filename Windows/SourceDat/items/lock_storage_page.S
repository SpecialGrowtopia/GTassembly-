#include "actions.inc"

MASUK action_worldlock_storage_page, 40
	JAGA_PEMAIN
	mov	A1, [rbx + ENetEvent_peer]
	PANGGIL	send_world_lock_storage_response
KELUAR action_worldlock_storage_page, 40
