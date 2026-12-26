.macro OPTION name, kind, low, high, value:vararg
F \name, 8
.endm

STRUCT SET
#include "tables/settings.inc"
ENDS
.purgem OPTION
