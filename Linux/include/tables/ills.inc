.macro ILL name, sign, found, prize, temp, fields:vararg
LINK \name
LINK \sign
LINK \found
.short \prize, \temp
.byte \fields
.endm
.balign 4
ills:
ILL ill_1, ill_1_sign, op_nothing, 0, 9860, 40, 0, 3, 0, 2, 1, 0, 0, 2, 0, 0, 0
ILL ill_2, ill_2_sign, op_nothing, 0, 9860, 40, 0, 3, 0, 2, 1, 1, 1, 2, 0, 0, 0
ILL ill_3, ill_3_sign, op_nothing, 0, 10400, 40, 7, 3, 12, 0, 0, 0, 0, 3, 0, 0, 0
ILL ill_4, ill_4_sign, op_nothing, 0, 10150, 40, 10, 3, 12, 0, 0, 0, 0, 3, 0, 0, 0
ILL ill_5, ill_5_sign, op_nothing, 0, 10760, 40, 10, 3, 0, 0, 0, 0, 0, 3, 0, 0, 0
ILL ill_6, ill_6_sign, ill_6_found, 0, 9860, 40, 0, 4, 0, 0, 0, 0, 1, 4, 0, 0, 0
ILL ill_7, ill_7_sign, ill_7_found, 0, 9860, 40, 0, 4, 0, 0, 0, 0, 1, 0, 0, 0, 0
ILL ill_8, ill_8_sign, ill_8_found, 0, 9860, 40, 0, 4, 0, 0, 0, 0, 2, 0, 0, 0, 0
ILL ill_9, ill_9_sign, ill_9_found, 0, 9860, 40, 0, 4, 0, 0, 0, 0, 5, 0, 0, 0, 0
ILL ill_10, ill_10_sign, ill_10_found, 0, 10350, 40, 7, 7, 0, 0, 0, 0, 2, 0, 0, 0, 0
ILL ill_11, ill_11_sign, ill_11_found, 0, 10150, 40, 7, 7, 0, 0, 0, 0, 1, 0, 0, 0, 0
ILL ill_12, ill_12_sign, ill_12_found, 0, 10150, 40, 10, 11, 0, 0, 0, 0, 3, 0, 0, 0, 0
ILL ill_13, ill_13_sign, ill_13_found, 0, 10150, 40, 10, 7, 12, 0, 0, 0, 2, 0, 8, 0, 0
ILL ill_14, ill_14_sign, ill_14_found, 0, 10000, 40, 0, 3, 0, 0, 0, 0, 3, 0, 0, 0, 0
ILL ill_15, ill_15_sign, ill_15_found, 0, 9860, 40, 0, 11, 12, 2, 0, 4, 2, 0, 0, 0, 0
ILL ill_16, ill_16_sign, ill_16_found, 0, 9860, 20, 0, 11, 12, 9, 0, 0, 1, 0, 0, 0, 0
ILL ill_17, ill_17_sign, ill_17_found, 0, 9860, 40, 0, 11, 12, 5, 2, 1, 2, 0, 0, 0, 0
ILL ill_18, ill_18_sign, ill_18_found, 0, 9860, 30, 0, 11, 12, 9, 3, 2, 3, 0, 0, 0, 0
ILL ill_19, ill_19_sign, ill_19_found, 8478, 9860, 40, 0, 3, 0, 0, 0, 0, 1, 8, 0, 0, 0
ILL ill_20, ill_20_sign, ill_20_found, 8480, 9860, 40, 0, 3, 0, 2, 0, 0, 2, 8, 0, 0, 0
ILL ill_21, ill_21_sign, ill_21_found, 8486, 10500, 40, 10, 3, 0, 0, 0, 2, 2, 8, 1, 0, 0
ILL ill_22, ill_22_sign, ill_22_found, 8484, 10350, 40, 3, 3, 12, 0, 0, 1, 1, 8, 0, 0, 0
ILL ill_23, ill_23_sign, ill_23_found, 8482, 10150, 40, 10, 11, 0, 0, 0, 2, 2, 8, 0, 0, 0
ILL ill_24, ill_24_sign, ill_24_found, 8452, 10500, 40, 10, 3, 12, 5, 2, 0, 3, 8, 3, 0, 0
ILL ill_25, ill_25_sign, ill_25_found, 8490, 10350, 40, 7, 11, 12, 0, 0, 1, 2, 8, 4, 0, 0
ILL ill_26, ill_26_sign, ill_26_found, 8460, 10350, 40, 7, 3, 12, 5, 0, 1, 2, 8, 5, 0, 0
ILL ill_27, ill_27_sign, ill_27_found, 8468, 10000, 20, 10, 3, 0, 2, 0, 2, 3, 8, 6, 0, 0
ILL ill_28, ill_28_sign, ill_28_found, 8472, 9860, 40, 0, 3, 12, 0, 6, 2, 0, 8, 7, 0, 0
ILL ill_29, ill_29_sign, ill_29_found, 8474, 10350, 40, 10, 3, 0, 0, 0, 0, 3, 8, 2, 0, 0
ills_end:
.purgem ILL
.macro INSTRUMENT item, name, fields:vararg
.long \item
LINK op_do_\name
LINK op_ok_\name
LINK op_bad_\name
.byte \fields
.endm
instruments:
INSTRUMENT 4312, shock, 0, 0, 0, 0
INSTRUMENT 1258, sponge, 0, 0, 0, 0
INSTRUMENT 1262, sleep, 8, 0, 0, 0
INSTRUMENT 1270, stitch, 0, 0, 0, 0
INSTRUMENT 1260, cut, 0, 0, 5, 0
INSTRUMENT 4316, scan, 0, 0, 0, 0
INSTRUMENT 1264, clean, 0, 0, 0, 0
INSTRUMENT 1296, fix, 0, 0, 0, 0
INSTRUMENT 4318, lab, 0, 0, 0, 0
INSTRUMENT 1266, cure, 0, 0, 0, 4
INSTRUMENT 4310, blood, 6, 5, 0, 0
INSTRUMENT 1268, splint, 0, 0, 2, 0
INSTRUMENT 4308, pin, 6, 0, 3, 0
INSTRUMENT 4314, clamp, 0, 0, 0, 0
.purgem INSTRUMENT
traits:
LINK op_trait_1
LINK op_trait_2
LINK op_trait_3
LINK op_trait_4
LINK op_trait_5
op_pulses:
.long 31
LINK op_pulse_0
.long 21
LINK op_pulse_1
.long 11
LINK op_pulse_2
.long -9999
LINK op_pulse_3
op_sites:
.long 10
LINK op_site_0
.long 6
LINK op_site_1
.long 3
LINK op_site_2
.long -9999
LINK op_site_3
op_heats:
.long 10710
LINK op_heat_0
.long 10210
LINK op_heat_1
.long 10010
LINK op_heat_2
.long -9999
LINK op_heat_3
op_sights:
.long 20
LINK op_sight_0
.long 10
LINK op_sight_1
.long -9999
LINK op_sight_2
op_losss:
.long 8
LINK op_loss_0
.long 4
LINK op_loss_1
.long 1
LINK op_loss_2
.long -9999
LINK op_loss_3
op_burns:
.long 10
LINK op_burn_0
.long 5
LINK op_burn_1
.long 1
LINK op_burn_2
.long -9999
LINK op_burn_3
