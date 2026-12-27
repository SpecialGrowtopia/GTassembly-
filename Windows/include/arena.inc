STRUCT PET
F secs, 32
F amts, 32
F items, 8
F rows, 4
F cool, 4
F life
F most
F traits
F kind, 1
F static, 1
F grow, 1
F duck, 1
ENDS

STRUCT SIDE
F pets, 2*PET_SIZE
F who, 8
F foe, 8
F home, 8
F active
F swap
F think
F dealt
F result
F power
F extra
F versus
F element
F wait
F spare_side
ENDS

STRUCT ARENA
F sides, 2*SIDE_SIZE
F place, 8
F tile
F time
F sky
F sky_left
F fifth
F seen, 16
F shown, 8
F moods, 4
ENDS

STRUCT PETROW
F item, 2
F kind, 1
F cool, 1
F hit, 1
F flags, 1
F ops, 6
F words
ENDS

.macro ENUM first, names:vararg
.set enum, \first
.irp n, \names
.set \n, enum
.set enum, enum + 1
.endr
.endm
ENUM 0, E_DODGE, E_BLOCK, E_THORNS, E_REGEN, E_BOOST, E_CHARGE, E_CRIT, E_HASTE, E_ABSORB, E_GHOST, E_REVIVE, E_ESCAPE, E_SURPRISE, E_TOAST
ENUM 16, E_BURN, E_STUN, E_LOCK, E_TRAUMA, E_SLOW, E_CHILL, E_FAIL, E_SOFT, E_WEAK, E_SPORE, E_DOOM, E_LASH, E_POSSESS
ENUM 128, P_RAND, P_WILD, P_STATIC, P_GROW, P_EAT, P_ZAP, P_NEED, P_LAST, P_PREC, P_VS, P_CLEAN, A_HEAL, A_MEND, A_BACK, A_MIND, A_WISH, A_THROW, A_SKY, H_DRAIN, H_PUSH, H_SPLASH, H_SPILL, H_COLD, H_SPIRIT
ENUM 0, SKY_TOXIC, SKY_HAZE, SKY_FIRE, SKY_MIST
ENUM 0, T_SOAR, T_WIND, T_GIFT, T_SHELL, T_BIG, T_TOUGH, T_FOUL, T_DUCK, T_DAWN
ENUM 0, WATER, FIRE, EARTH, AIR
.equ BAD, 16
.equ FOE, 0x20
.equ MATE, 0x40
.equ NONE, 0xff
.equ SURE, 1
.equ PIERCE, 2
.equ PASSIVE, 4
.equ LEASH, 3552
.equ TRAINER, 3554
.equ MEDAL, 3672
