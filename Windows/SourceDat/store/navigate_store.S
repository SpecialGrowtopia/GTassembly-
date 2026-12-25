#include "actions.inc"

MASUK action_navigate_store, 56
	mov	rbp, A2
	ISIAN	A2, "selection"
	KE_SV3	32
	mov	A1, rbx
	mov	A2, rbp
	call	BUY
KELUAR action_navigate_store, 56
