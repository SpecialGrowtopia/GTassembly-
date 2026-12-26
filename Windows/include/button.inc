.equ BUTTON_SIZE, 12
.equ BUTTON_act, 8

.macro BUTTON name, handler, act=0, after=0
HASH \name
LINK \handler
.byte \act, \after, 0, 0
.endm

.macro CHECK name, bit
AT rsi, key_\name
mov edi, \bit
call key_check
.endm

.macro CLAMP name, low, high
AT rsi, key_\name
mov edi, \low
mov edx, \high
call key_clamp
.endm

.macro KEYTEXT name, most
AT rsi, key_\name
mov edi, \most
call key_words
.endm
