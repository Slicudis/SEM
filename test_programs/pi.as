 
# PI.as:
# Written in asm by Drought Ender
# =================================
# Uses the spigot method
# for calculating Pi + some other
# messy memory hacks to accurately
# fill the screen with digits of Pi
#
# The digits are computed on-the-fly
# and are not loaded into memory by
# hand.
#
# The program takes a long time
# to complete (2m) on 100k IPS,
# so go grab a drink while it runs
# =================================
# TODO:
# Optimize mul and div operations
# Add more descriptive comments
# to functions
# =================================
# NOTE:
# r10-r15 are to persist through calls
# r3-r8 are used for function calls
# r9 is used as the heap pointer
# r2 is the scratch register
# r1 is used as the stack pointer
# r0 is the zero register

define pixel_op 240 # pixel_x
define pi_array_size 163
define digit_count 48

define carry_bits_size 21
define predigit_array_size 5


LDI r1 240 # stack adress
LDI r9 0 # heap adress

LDI r2 clear_screen_buffer
STR r2 r0

LDI r3 4
LDI r4 59
CAL .draw_pixel

CAL .alloc_pi_array
MOV r3 r14

CAL .alloc_carry_bits
MOV r3 r12

CAL .alloc_predigit_arragy
MOV r3 r10



LDI r15 0
.loop_test
MOV r14 r3
MOV r12 r4
MOV r10 r5
CAL .get_next_draw_digit
MOV r3 r13

MOV r15 r3
CAL .index_to_point
MOV r13 r5

CAL .draw_num
LDI r2 buffer_screen
STR r2 r0
ADI r13 4

INC r15
LDI r2 digit_count

CMP r15 r2
BRH NE .loop_test
HLT


# r3 - x
# r4 - y
.draw_pixel
LDI r2 pixel_op
STR r2 r3 0 # pixel_x
STR r2 r4 1 # pixel_y
STR r2 r0 2 # draw_pixel
RET

# r3 - x
# r4 - y
.clear_pixel
LDI r2 pixel_op
STR r2 r3 0 # pixel_x
STR r2 r4 1 # pixel_y
STR r2 r0 3 # clear_pixel

LDI r2 buffer_screen
STR r2 r0
RET


# r3 -> r14 = x
# r4 -> r15 = y
.draw_one
ADI r1 -3
STR r1 r15 0
STR r1 r14 1
STR r1 r13 2


MOV r3 r14
MOV r4 r15

ADI r14 2
LDI r13 5 # loop control
.loop_start__draw_one_1
MOV r14 r3
MOV r15 r4
CAL .draw_pixel
DEC r15
DEC r13
BRH NE .loop_start__draw_one_1

LOD r1 r15 0
LOD r1 r14 1
LOD r1 r13 2
ADI r1 3
RET

# r3 -> r14 = x
# r4 -> r15 = y
.draw_three
ADI r1 -4
STR r1 r15 0
STR r1 r14 1
STR r1 r13 2
STR r1 r12 3


MOV r3 r14
MOV r4 r15
CAL .draw_one

LDI r12 2
LDI r13 3
.loop_start__draw_three_1
MOV r14 r3
MOV r15 r4
CAL .draw_pixel
INC r14
DEC r12
BRH NE .loop_start__draw_three_1
LDI r12 2
ADI r14 -2
ADI r15 -2
DEC r13
BRH NE .loop_start__draw_three_1

LOD r1 r15 0
LOD r1 r14 1
LOD r1 r13 2
LOD r1 r12 3
ADI r1 4
RET

# r3 -> r14 = x
# r4 -> r15 = y
.draw_four
ADI r1 -3
STR r1 r15 0
STR r1 r14 1
STR r1 r13 2


MOV r3 r14
MOV r4 r15
CAL .draw_one

MOV r14 r3
MOV r15 r4
CAL .draw_pixel

LDI r2 -1
MOV r14 r3
ADD r15 r2 r4
CAL .draw_pixel

LDI r2 -2
MOV r14 r3
ADD r15 r2 r4
CAL .draw_pixel

LDI r2 -2
MOV r14 r3
ADD r15 r2 r4
CAL .draw_pixel

LDI r2 -2
ADD r15 r2 r4
LDI r2 1
ADD r14 r2 r3
CAL .draw_pixel

LOD r1 r15 0
LOD r1 r14 1
LOD r1 r13 2
ADI r1 3
RET

# r3 -> r14 = x
# r4 -> r15 = y
.draw_eight
ADI r1 -4
STR r1 r15 0
STR r1 r14 1
STR r1 r13 2
STR r1 r12 3


LDI r2 -1
ADD r3 r2 r14
SUB r4 r2 r15

LDI r12 3 # loop x
LDI r13 5 # loop y
.loop_start__draw_eight_1
ADD r14 r12 r3
SUB r15 r13 r4
CAL .draw_pixel
DEC r12
BRH NE .loop_start__draw_eight_1
LDI r12 3
DEC r13
BRH NE .loop_start__draw_eight_1

LDI r2 2
ADD r14 r2 r3
SUB r15 r2 r4
CAL .clear_pixel

LDI r2 2
ADD r14 r2 r3
LDI r2 4
SUB r15 r2 r4
CAL .clear_pixel

LOD r1 r15 0
LOD r1 r14 1
LOD r1 r13 2
LOD r1 r12 3
ADI r1 4
RET

.draw_two
ADI r1 -2
STR r1 r15 0
STR r1 r14 1


MOV r3 r14
MOV r4 r15

CAL .draw_eight

LDI r2 -1
MOV r14 r3
ADD r15 r2 r4
CAL .clear_pixel

LDI r2 2
ADD r14 r2 r3
LDI r2 -3
ADD r15 r2 r4
CAL .clear_pixel


LOD r1 r15 0
LOD r1 r14 1
ADI r1 2
RET

.draw_five
ADI r1 -2
STR r1 r15 0
STR r1 r14 1


MOV r3 r14
MOV r4 r15

CAL .draw_eight

LDI r2 -3
MOV r14 r3
ADD r15 r2 r4
CAL .clear_pixel

LDI r2 2
ADD r14 r2 r3
LDI r2 -1
ADD r15 r2 r4
CAL .clear_pixel

LOD r1 r15 0
LOD r1 r14 1
ADI r1 2
RET

.draw_six
ADI r1 -2
STR r1 r15 0
STR r1 r14 1

MOV r3 r14
MOV r4 r15

CAL .draw_eight

LDI r2 2
ADD r14 r2 r3
LDI r2 -1
ADD r15 r2 r4
CAL .clear_pixel

LOD r1 r15 0
LOD r1 r14 1
ADI r1 2
RET

.draw_seven
ADI r1 -3
STR r1 r15 0
STR r1 r14 1
STR r1 r13 2

MOV r3 r14
MOV r4 r15
CAL .draw_one

LDI r13 2
.loop_start__draw_seven_1
MOV r14 r3
MOV r15 r4
CAL .draw_pixel
INC r14
DEC r13
BRH NE .loop_start__draw_seven_1

LOD r1 r15 0
LOD r1 r14 1
LOD r1 r13 2
ADI r1 3
RET

.draw_nine
ADI r1 -4
STR r1 r15 0
STR r1 r14 1
STR r1 r13 2
STR r1 r12 3

MOV r3 r14
MOV r4 r15
CAL .draw_one

LDI r12 2
LDI r13 2
.loop_start__draw_nine_1
MOV r14 r3
MOV r15 r4
CAL .draw_pixel
INC r14
DEC r12
BRH NE .loop_start__draw_nine_1
LDI r12 2
ADI r14 -2
ADI r15 -2
DEC r13
BRH NE .loop_start__draw_nine_1


LDI r2 3
MOV r14 r3
ADD r15 r2 r4
CAL .draw_pixel

LOD r1 r15 0
LOD r1 r14 1
LOD r1 r13 2
LOD r1 r12 3
ADI r1 4
RET

.draw_zero
ADI r1 -2
STR r1 r15 0
STR r1 r14 1

MOV r3 r14
MOV r4 r15

CAL .draw_eight

LDI r2 1
ADD r14 r2 r3
LDI r2 -2
ADD r15 r2 r4
CAL .clear_pixel

LOD r1 r15 0
LOD r1 r14 1
ADI r1 2
RET


# r3 = x pos
# r4 = y pos
# r5 = num to draw
.draw_num
LDI r2 1
CMP r5 r2
BRH LT .draw_zero
BRH EQ .draw_one
LDI r2 3
CMP r5 r2
BRH LT .draw_two
BRH EQ .draw_three
LDI r2 5
CMP r5 r2
BRH LT .draw_four
BRH EQ .draw_five
LDI r2 7
CMP r5 r2
BRH LT .draw_six
BRH EQ .draw_seven
LDI r2 9
CMP r5 r2
BRH LT .draw_eight
BRH EQ .draw_nine
RET

# r3 = r3 * r4
.mul
MOV r3 r2
LDI r3 0
LDI r5 1
.mul_loop
AND r4 r5 r0
BRH EQ .mul_shift
ADD r3 r2 r3
.mul_shift
RSH r4 r4
LSH r2 r2
CMP r4 r0
BRH NE .mul_loop
RET

# input:
# r3 -> r15 = index
# output:
# r3 = x-pos
# r4 = y-pos
.index_to_point
ADI r1 -4
STR r1 r15 0
STR r1 r14 1
STR r1 r13 2
STR r1 r12 3

MOV r3 r15

# divide by 8
RSH r15 r14
RSH r14 r14
RSH r14 r14

# stupid modulo
LSH r14 r13
LSH r13 r13
LSH r13 r13

SUB r15 r13 r12

# y-pos = 63 - (index / 8) * 6
MOV r14 r3
LDI r4 5
CAL .mul


LDI r15 0
LDI r2 1
AND r14 r2 r0
BRH EQ .skip_set_one
LDI r15 1
.skip_set_one

LDI r2 63
SUB r2 r3 r14

# x-pos = (index % 8) * 4
MOV r12 r3
LDI r4 4
CAL .mul

ADD r3 r15 r3

MOV r14 r4

LOD r1 r15 0
LOD r1 r14 1
LOD r1 r13 2
LOD r1 r12 3
ADI r1 4
RET

# r3 = size in bytes
# out:
# r3 = object pointer
.alloc
MOV r9 r4
ADD r9 r3 r9
MOV r4 r3
RET

# r3 = size in bytes
.free
SUB r9 r3 r9
RET


# r3 / r4 -> r3
# r3 % r4 -> r4
.div
MOV r4 r5
MOV r3 r4
LDI r3 0
.div_loop
CMP r4 r5
BRH LT .leave_div_loop
SUB r4 r5 r4
INC r3
JMP .div_loop
.leave_div_loop
RET

# (r3 + r4) / r5 -> r3
# (r3 + r4) % r5 -> r4
.divadds

MOV r5 r6

MOV r4 r5
MOV r3 r4

LDI r3 0
.div_loop_adds_1
CMP r5 r6
BRH LT .leave_div_loop_adds_1
SUB r5 r6 r5
INC r3
JMP .div_loop_adds_1
.leave_div_loop_adds_1


MOV r3 r7
ADD r4 r5 r4

LDI r3 0
.div_loop_adds_2
CMP r4 r6
BRH LT .leave_div_loop_adds_2
SUB r4 r6 r4
INC r3
JMP .div_loop_adds_2
.leave_div_loop_adds_2
ADD r3 r7 r3
RET

.alloc_pi_array
LDI r3 pi_array_size
CAL .alloc
MOV r3 r4
LDI r5 pi_array_size
LDI r2 2
.array_loop
STR r4 r2
INC r4
DEC r5
BRH NE .array_loop
RET

# r3 = pi array ptr
.pi_array_mul_all_by_ten
ADI r1 -2
STR r1 r15 0
STR r1 r14 1

MOV r3 r14
LDI r15 pi_array_size
.array_loop_2
LOD r14 r3
LDI r4 10
CAL .mul
STR r14 r3
INC r14
DEC r15
BRH NE .array_loop_2

LOD r1 r15 0
LOD r1 r14 1
ADI r1 2
RET

# r3 -> r14 = pi array ptr
.pi_array_regular_form
ADI r1 -4
STR r1 r15 0
STR r1 r14 1
STR r1 r13 2 # carry
STR r1 r12 3

LDI r13 0
LDI r15 pi_array_size # "i"
MOV r3 r14

.pi_array_loop
DEC r15
ADD r14 r15 r12 # r5 = data adress
LOD r12 r3 # r3 = value
MOV r13 r4 # problem child
LSH r15 r5
INC r5 # r4 = 2i - 1
CAL .divadds

STR r12 r4
MOV r15 r4

LDI r2 0
CMP r15 r2

BRH EQ .pi_array_loop_leave

CAL .mul
MOV r3 r13

JMP .pi_array_loop

.pi_array_loop_leave


LDI r4 10
CAL .div

STR r14 r4

LDI r2 show_number
STR r2 r3


LOD r1 r12 3
LOD r1 r13 2
LOD r1 r15 0
LOD r1 r14 1
ADI r1 4
RET


# r3 = input
# r4 = pow
# r3 = output LO
# r4 = output HI
.mul_2powN
MOV r4 r5
LDI r4 0
.mul_2powN_loop
LSH r4 r4
LSH r3 r3
BRH LT .mul_2_powN_no_carry
INC r4
.mul_2_powN_no_carry
DEC r5
BRH NE .mul_2powN_loop 
RET

# r3 = input 1 LO
# r4 = input 1 HI
# r5 = input 2 LO
# r6 = input 2 HI

# r3 = output LO
# r4 = output HI
.add_u16
ADD r3 r5 r3
BRH LT .add_u16_after_carry
INC r4
.add_u16_after_carry
ADD r4 r6 r4
RET

# r3 = input 1 LO
# r4 = input 1 HI
# r5 = input 2 LO
# r6 = input 2 HI

# r3 = output LO
# r4 = output HI
.sub_u16

CMP r3 r5
BRH GE .sub_16_no_carry

DEC r4

.sub_16_no_carry
SUB r3 r5 r3
SUB r4 r6 r4
RET

# r3 = pi array
# r4 = bit carry

# r3 -> digit
.pi_array_get_digit
ADI r1 -8
STR r1 r15 0
STR r1 r14 1
STR r1 r13 2
STR r1 r12 3
STR r1 r11 4
STR r1 r10 5
STR r1 r4 6 # carry_bit_array

LDI r10 pi_array_size
ADD r3 r10 r12 



LDI r11 0 # carry LO
LDI r15 0 # carry HI

STR r1 r12 7

.pi_array_iter
DEC r10 # pi array index
LOD r1 r12 7
DEC r12 # pi array address
STR r1 r12 7

LOD r12 r3 # pi array value
CAL .mul_ten
ADD r3 r11 r3 # value*10 + carry LO
BRH LT .pi_array_iter_skip_add_to_15
INC r15
.pi_array_iter_skip_add_to_15

LOD r1 r8 6

ADI r1 -4
STR r1 r3 0
STR r1 r4 1
STR r1 r5 2
STR r1 r6 3

MOV r8 r3
MOV r10 r4

CAL .get_carry_bit
CAL .mul_ten
ADD r15 r3 r15

LOD r1 r3 0
LOD r1 r4 1
LOD r1 r5 2
LOD r1 r6 3
ADI r1 4


ADD r4 r15 r4 # value*10 + carry HI
LSH r10 r5 # denominator LO
LDI r6 0
BRH LT .skip_carry_get_digit
LDI r6 1 # denominator HI
.skip_carry_get_digit

INC r5
CAL .div_u16
STR r12 r5 # put remainder


MOV r12 r8
LOD r1 r12 6

ADI r1 -4
STR r1 r3 0
STR r1 r4 1
STR r1 r5 2
STR r1 r6 3

MOV r12 r3
MOV r8 r4 # bit id

CMP r6 r0
BRH EQ .reset_the_bit_pi_array 
CAL .set_carry_bit
JMP .after_the_bit_pi_array
.reset_the_bit_pi_array
CAL .reset_carry_bit
.after_the_bit_pi_array

LOD r1 r3 0
LOD r1 r4 1
LOD r1 r5 2
LOD r1 r6 3
ADI r1 4

LOD r1 r12 7

CMP r10 0
BRH EQ .pi_iter_escape

MOV r10 r5
CAL .mul_u16_by_u8_lazy
MOV r3 r11
MOV r4 r15
JMP .pi_array_iter
.pi_iter_escape

LDI r5 10
LDI r6 0
CAL .div_u16
STR r12 r5 # put remainder

LOD r1 r15 0
LOD r1 r14 1
LOD r1 r13 2
LOD r1 r12 3
LOD r1 r11 4
LOD r1 r10 5
ADI r1 8
RET


# r3 = input
# r3 = output LO
# r4 = output HI
.mul_ten
ADI r1 -3
STR r1 r15 0
STR r1 r14 1
STR r1 r13 2


MOV r3 r13

LDI r4 3 # mul 8
CAL .mul_2powN
MOV r3 r14
MOV r4 r15

MOV r13 r3
LDI r4 1 # mul 2
CAL .mul_2powN

MOV r14 r5
MOV r15 r6
CAL .add_u16

LOD r1 r15 0
LOD r1 r14 1
LOD r1 r13 2
ADI r1 3
RET

# r3 = input 1 LO
# r4 = input 1 HI
# r5 = input 2 LO
# r6 = input 2 HI

# r3 = 1 if greater, 0 if lesser

.u16_is_greater_or_equal
CMP r4 r6
BRH LT .RET_ZERO
BRH NE .RET_ONE
CMP r3 r5
BRH GE .RET_ONE
JMP .RET_ZERO
RET

.RET_ZERO
LDI r3 0
RET
.RET_ONE
LDI r3 1
RET


# r3 = dividend LO
# r4 = dividend HI
# r5 = divisor LO
# r6 = divisor HI
# out:
# r3 = quotient LO
# r4 = quotient HI
# r5 = remainder LO
# r6 = remainder HI

.div_u16
ADI r1 -6
STR r1 r15 0
STR r1 r14 1
STR r1 r13 2
STR r1 r12 3
STR r1 r11 4
STR r1 r10 5

MOV r3 r12
MOV r4 r13
MOV r5 r14
MOV r6 r15

LDI r10 0 # quotient LO
LDI r11 0 # quotient HI
.div_loop_u16

# if dividend < divisor, escape
MOV r12 r3
MOV r13 r4
MOV r14 r5
MOV r15 r6
CAL .u16_is_greater_or_equal

CMP r3 0
BRH EQ .leave_div_loop_u16

# dividend = dividend - divsior
MOV r12 r3
MOV r13 r4
MOV r14 r5
MOV r15 r6
CAL .sub_u16
MOV r3 r12
MOV r4 r13

# quotient += 1
INC r10
BRH LT .div_loop_u16
INC r11
JMP .div_loop_u16
.leave_div_loop_u16

MOV r12 r5
MOV r13 r6
MOV r10 r3
MOV r11 r4

LOD r1 r15 0
LOD r1 r14 1
LOD r1 r13 2
LOD r1 r12 3
LOD r1 r11 4
LOD r1 r10 5
ADI r1 6
RET

# r3 = input 1 LO
# r4 = input 1 HI
# r5 = input 2 LO
.mul_u16_by_u8_lazy
ADI r1 -3
STR r1 r15 0
STR r1 r14 1
STR r1 r13 2

MOV r3 r13
MOV r4 r14
MOV r5 r15

LDI r3 0
LDI r4 0

.mul_u16_by_u8_loop
MOV r13 r5
MOV r14 r6
CAL .add_u16
DEC r15
BRH NE .mul_u16_by_u8_loop

LOD r1 r15 0
LOD r1 r14 1
LOD r1 r13 2
ADI r1 3
RET

# carry bits are used to store
# an extra flag bit to reach
# 48 digits, otherwise
# overflows occour which
# ruin precision

# ...

# yeah, turns out you need
# 9 bits of storage per array index
# :upside_down:

# r3 -> carry_bit_array ptr
.alloc_carry_bits
LDI r3 carry_bits_size
CAL .alloc
RET

# r3 = carry_bit_array
# r4 = index
.set_carry_bit
# r5 = r4 / 8
RSH r4 r5
RSH r5 r5
RSH r5 r5

LSH r5 r6
LSH r6 r6
LSH r6 r6

# r7 = r4 % 8
SUB r4 r6 r7
LDI r8 1
BRH EQ .bit_hack_loop_skip_set

.stupid_bit_hack_loop_set
LSH r8 r8
DEC r7
BRH NE .stupid_bit_hack_loop_set
.bit_hack_loop_skip_set

ADD r3 r5 r3 # bit adress

LOD r3 r4 0

NOR r4 r8 r4
NOT r4 r4
STR r3 r4 0
RET


# r3 = carry_bit_array
# r4 = index
.reset_carry_bit
# r5 = r4 / 8
RSH r4 r5
RSH r5 r5
RSH r5 r5

LSH r5 r6
LSH r6 r6
LSH r6 r6

# r7 = r4 % 8
SUB r4 r6 r7
LDI r8 1
BRH EQ .bit_hack_loop_skip_reset

.stupid_bit_hack_loop_reset
LSH r8 r8
DEC r7
BRH NE .stupid_bit_hack_loop_reset

.bit_hack_loop_skip_reset

ADD r3 r5 r3 # bit adress

LOD r3 r4 0

NOT r8 r8
AND r4 r8 r4

STR r3 r4 0
RET


# r3 = carry_bit_array
# r4 = index
.get_carry_bit
# r5 = r4 / 8
RSH r4 r5
RSH r5 r5
RSH r5 r5

LSH r5 r6
LSH r6 r6
LSH r6 r6

# r7 = r4 % 8
SUB r4 r6 r7

LDI r8 1
BRH EQ .bit_hack_loop_skip_get


.stupid_bit_hack_loop_get
LSH r8 r8
DEC r7
BRH NE .stupid_bit_hack_loop_get

.bit_hack_loop_skip_get

ADD r3 r5 r3 # bit adress

LOD r3 r4 0

AND r4 r8 r4
BRH EQ .RET_ZERO
JMP .RET_ONE
RET

# this is the predigit array
# lets us handle when we
# draw a 10
# r3 -> predigit_arragy ptr

# the array has 2 extra
# leading bytes
# byte 1: push count
# byte 2: next open slot

.alloc_predigit_arragy
LDI r3 predigit_array_size
ADI r3 2
CAL .alloc
RET

# r3 = predigit array
# r4 = digit to add
.add_predigit
LOD r3 r5 0
LOD r3 r6 1

ADD r3 r6 r7

STR r7 r4 2
INC r6

STR r3 r6 1
RET

# r3 = predigit array
# out r3 -> predigit
.pop_predigit
LOD r3 r4 0
LOD r3 r5 1

DEC r5

STR r3 r5 1

INC r5

LDI r6 0

.predigit_pop_loop
DEC r5
ADD r3 r5 r8

LOD r8 r7 2
STR r8 r6 2
MOV r7 r6

CMP r5 r0
BRH NE .predigit_pop_loop
MOV r6 r3
RET

.predigit_cascade_ten
LOD r3 r4 0
LOD r3 r5 1

# hacky: sets the last digit to 9
ADD r3 r5 r8
LDI r2 9
STR r8 r2 1 # 2 - 1



.predigit_cascade_loop
DEC r5
ADD r3 r5 r8

LOD r8 r7 2

INC r7
LDI r2 10
CMP r7 r2
BRH NE .do_not_set_zero_cascade
LDI r7 0
.do_not_set_zero_cascade
STR r8 r7 2
CMP r5 r0
BRH NE .predigit_cascade_loop
RET


# r3 = pi_array
# r4 = carry_digit_array
# r5 = predigit_array
.get_next_draw_digit
ADI r1 -4
STR r1 r15 0
STR r1 r14 1
STR r1 r13 2
STR r1 r12 3

MOV r3 r13
MOV r4 r14
MOV r5 r15

.go_check_next_digit
LOD r15 r6 0 # push count
LOD r15 r7 1

CMP r6 r0
BRH EQ .do_not_pop_array
DEC r6
STR r15 r6 0

MOV r15 r3
CAL .pop_predigit
JMP .get_next_draw_digit_return
.do_not_pop_array

MOV r13 r3
MOV r14 r4
CAL .pi_array_get_digit

MOV r3 r12
MOV r3 r4
MOV r15 r3
CAL .add_predigit

LDI r2 9
CMP r12 r2
BRH EQ .go_check_next_digit
LDI r2 10
CMP r12 r2
BRH NE .skip_stupid_10_procedure

MOV r15 r3
CAL .predigit_cascade_ten


.skip_stupid_10_procedure

LOD r15 r7 1 # next index
DEC r7
STR r15 r7 0 # push count
JMP .go_check_next_digit


JMP .go_check_next_digit
.get_next_draw_digit_return
LOD r1 r15 0
LOD r1 r14 1
LOD r1 r13 2
LOD r1 r12 3
ADI r1 4
RET



