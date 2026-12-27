.set wavs, 0
.macro WAV names:vararg
.irp name, \names
.set WAV_\name, wavs
.set wavs, wavs + 1
.endr
.endm
#include "tables/wavs.inc"
.purgem WAV

.macro HEARD sound, texts:vararg
.irp text, \texts
.set heard_\text, WAV_\sound
.endr
.endm
#include "tables/heard.inc"
.purgem HEARD

.macro HEAR who, sound
mov edi, WAV_\sound
call hear_\who
.endm

.macro HEAR_TO player, sound
mov rsi, \player
mov edi, WAV_\sound
call hear_to
.endm

.macro HEARD_AS who, text
.ifnb \text
.ifdef heard_\text
mov edi, heard_\text
call hear_\who
.endif
.endif
.endm

.macro VARIANT name, text, kinds
.set args_\name, 0
.irpc kind, \kinds
.ifnb \kind
.set args_\name, args_\name + 1
.endif
.ifc \kind,v
.set args_\name, args_\name + 1
.endif
.endr
.endm
#include "variants.inc"
.purgem VARIANT

.macro PUSH_ARG kind, value:vararg
.ifc \kind,at
lea r11, [rip + \value]
push r11
.else
push \value
.endif
.set mask, mask << 2
.ifc \kind,num
.set mask, mask | 1
.endif
.ifc \kind,big
.set mask, mask | 2
.endif
.ifc \kind,sum
.set mask, mask | 3
.endif
.set pushed, pushed + 1
.endm

.macro PUSH_ALL kind, value, rest:vararg
.ifnb \rest
PUSH_ALL \rest
.endif
PUSH_ARG \kind, \value
.endm

.macro ARGS list:vararg
.set mask, 0
.set pushed, 0
.ifnb \list
PUSH_ALL \list
.endif
.endm

.macro CALL_PUSHED function
.if pushed
mov rcx, rsp
.endif
call \function
.if pushed
add rsp, pushed * 8
.endif
.endm

.macro CALL_WITH function, text, args:vararg
ARGS \args
.ifnb \text
AT rsi, \text
.endif
mov edx, mask
CALL_PUSHED \function
.endm

.macro LINE text, args:vararg
CALL_WITH line, \text, \args
.endm

.macro FILL text, args:vararg
CALL_WITH fill, \text, \args
.endm

.macro TELL text, args:vararg
CALL_WITH tell_me, \text, \args
HEARD_AS me, \text
.endm

.macro RAW text, args:vararg
CALL_WITH send_text, \text, \args
.endm

.macro LOG level, text, args:vararg
CALL_WITH log_\level, \text, \args
.endm

.macro VARIANT_ARGS what, args:vararg
ARGS \args
.if pushed != args_\what
.error "SAY \what: wrong number of arguments"
.endif
AT rsi, v_\what
.endm

.macro SAY who, what, args:vararg
VARIANT_ARGS \what, \args
CALL_PUSHED say_\who
.endm

.macro SAY_TO player, what, args:vararg
VARIANT_ARGS \what, \args
mov rdi, \player
CALL_PUSHED say_to
.endm

.macro SAY_SET players, what, args:vararg
VARIANT_ARGS \what, \args
mov rdi, \players
CALL_PUSHED say_set
.endm

.macro SHOW text, args:vararg
CALL_WITH page_add, \text, \args
.endm

.macro SHOW_ROWS piece, list
AT rsi, \piece
AT rdi, \list
call page_rows
.endm

.macro KEY name
AT rsi, key_\name
call key
.endm

.macro KEYNUM name
AT rsi, key_\name
call key_number
.endm

.macro BUBBLE text, args:vararg
CALL_WITH bubble_me, \text, \args
HEARD_AS me, \text
.endm

.macro NOTICE text, args:vararg
CALL_WITH notice_me, \text, \args
HEARD_AS me, \text
.endm

.macro TELL_WORLD text, args:vararg
CALL_WITH tell_world, \text, \args
HEARD_AS world, \text
.endm

.macro HERALD text, args:vararg
CALL_WITH herald, \text, \args
HEARD_AS seen, \text
.endm

.macro SOUND file
AT rsi, \file
call sound_world
.endm

.macro FX name, tile=ebx
mov edi, \tile
AT rsi, fx_\name
call fx_at
.endm

.macro FXME name
AT rsi, fx_\name
call fx_me
.endm
