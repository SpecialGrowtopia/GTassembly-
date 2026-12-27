SPAN sub_tier, SUB_TIERS
SPAN ring_row, RING_TASKS
SPAN ring_item
SPAN ladder, RUNGS+1
SPAN legend, LEGEND_STEPS, 0, 0xFF
SPAN legend, LEGENDS*0x100, 0x100, 0xFFFFFF00
SPAN malady, ILLS, 1, 0xFF
.set span_at, 0
.rept BUFF_SLOTS
SPAN buffs+span_at
.set span_at, span_at+8
.endr
