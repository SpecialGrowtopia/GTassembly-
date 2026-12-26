.equ READ_NOTHING, 0
.equ READ_COUNT, 1
.equ READ_ROLE, 2
.equ READ_ITEM, 3
.equ READ_HOURS, 4
.equ READ_TEXT, 5
.equ READ_FORM, 6

.equ TO_ME, 0
.equ TO_PLAYER, 1
.equ TO_HERE, 2
.equ TO_WORLD, 3

.equ OTHERS, 1
.equ LOOK, 2

.equ BAN_NEVER, 255
.equ MUTE_USUAL, 24
.equ DEED_TEXT_MOST, 159
.equ DEED_NAME_MOST, 31

.equ PANEL_ITEM, 0x10000
.equ PANEL_PRESS, 1 << 20

.macro DEED name, rest:vararg
.equ DO_\name, deed_count
.set deed_count, deed_count + 1
.endm
.macro ALIAS rest:vararg
DEED \rest
.endm
.macro PRESS rest:vararg
DEED \rest
.endm
.set deed_count, 0
#include "tables/deeds.inc"
.purgem DEED
.purgem ALIAS
.purgem PRESS

STRUCT DEEDROW
F hash
F call
F word
F help
F right, 1
F shape, 1
F target, 1
F flags, 1
F act, 4
ENDS

STRUCT DEED, JOB_data
F shelf, 32
F row, 8
F number, 8
F item
F view
F name, DEED_NAME_MOST + 1
F text, DEED_TEXT_MOST + 1
ENDS
.equ DEED_uid, DEED_shelf + 4
