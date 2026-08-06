//r15 - ports
//r1 - x head
//r2 - y head
//r3 - x tail
//r4 - y tail
//r5 - head pointer 1
//r6 - head pointer 2
//r7 - tail pointer 1
//r8 - tail pointer 2
//r9 - apple x
//r10 - apple y
//r11 - last move


//screen
define X -8
define Y -7
define DRAW -6
define CLEAR -5
define LOAD -4
define BUFFER -3
define RNG 6

define IO 7

ldi r15 248
ldi r14 170 //bitmask 

.setup
//generate the border
ldi r2 31
ldi r1 31
.frame_loop
str r15 r1 X
str r15 r0 Y
str r15 r0 DRAW
str r15 r2 Y
str r15 r0 DRAW
str r15 r1 Y
str r15 r0 X
str r15 r0 DRAW
str r15 r2 X
str r15 r0 DRAW
dec r1
brh ge .frame_loop
str r15 r0 BUFFER

//stores some value into index 225-239
ldi r1 240
ldi r2 192
.ve_loop
mov r2 r3
.vi_loop
adi r1 -15
str r1 r3
rsh r3 r3
rsh r3 r3
adi r1 19
brh lt .vi_loop
adi r1 -15
adi r2 -64
brh ne .ve_loop

str r15 r0 3
ldi r1 16
ldi r2 16
ldi r3 15
ldi r4 16
ldi r6 233
ldi r11 4
ldi r12 2
str r0 r12 
str r15 r1 X
str r15 r2 Y
str r15 r0 DRAW
str r15 r0 BUFFER
cal .score10
cal .gen_apple
jmp .loop

.gen_apple
ldi r12 31
.reroll
lod r15 r9 RNG
lod r15 r10 RNG
//--------------change later---------------
//				TO CHANGE FOR
//				MATT'S CPU
//
// remove this code
and r9 r12 r9
and r10 r12 r10
//-----------------------------------------
str r15 r9 X
str r15 r10 Y
lod r15 r13 LOAD
dec r13
brh eq .reroll
str r15 r0 DRAW
ret

.score
ldi r15 224
adi r4 32
brh lt .f_score
adi r3 32
brh lt .f_score
adi r2 32
.f_score
rsh r4 r12
rsh r12 r12
rsh r12 r12
and r3 r15 r13
add r13 r12 r12
rsh r12 r12
rsh r12 r12
and r2 r15 r13
lsh r13 r13
add r12 r13 r12
ldi r15 248
str r15 r12 2
ret

.score10
ldi r15 224
adi r4 32
brh lt .f_score10
adi r3 32
brh lt .f_score10
adi r2 32
brh lt .f_score10
adi r1 32
.f_score10
cal .win_detect

//peak programming fr
ldi r15 248
str r15 r0 1
lsh r1 r12 
lsh r12 r12

//r1
lsh r12 r12
brh lt .c1
ldi r13 "I"
str r15 r13 -1
jmp .e1
.c1
ldi r13 "o"
str r15 r13 -1
.e1

//r2
lsh r2 r12
brh lt .c2
ldi r13 "I"
str r15 r13 -1
jmp .e2
.c2
ldi r13 "o"
str r15 r13 -1
.e2
lsh r12 r12
brh lt .c3
ldi r13 "I"
str r15 r13 -1
jmp .e3
.c3
ldi r13 "o"
str r15 r13 -1
.e3
lsh r12 r12
brh lt .c4
ldi r13 "I"
str r15 r13 -1
jmp .e4
.c4
ldi r13 "o"
str r15 r13 -1
.e4

//r3
lsh r3 r12
brh lt .c5
ldi r13 "I"
str r15 r13 -1
jmp .e5
.c5
ldi r13 "o"
str r15 r13 -1
.e5
lsh r12 r12
brh lt .c6
ldi r13 "I"
str r15 r13 -1
jmp .e6
.c6
ldi r13 "o"
str r15 r13 -1
.e6
lsh r12 r12
brh lt .c7
ldi r13 "I"
str r15 r13 -1
jmp .e7
.c7
ldi r13 "o"
str r15 r13 -1
.e7

//r4
lsh r4 r12
brh lt .c8
ldi r13 "I"
str r15 r13 -1
jmp .e8
.c8
ldi r13 "o"
str r15 r13 -1
.e8
lsh r12 r12
brh lt .c9
ldi r13 "I"
str r15 r13 -1
jmp .e9
.c9
ldi r13 "o"
str r15 r13 -1
.e9
lsh r12 r12
brh lt .c10
ldi r13 "I"
str r15 r13 -1
jmp .e10
.c10
ldi r13 "o"
str r15 r13 -1
.e10

str r15 r0
ret

.win_detect
and r1 r15 r13
dec r13
brh ne .e_wd
and r2 r15 r13
adi r13 -6
brh ne .e_wd
and r3 r15 r13
brh ne .e_wd
and r4 r15 r13
adi r13 -8
brh ne .e_wd
hlt
.e_wd
ret

.lose
ldi r15 248
str r15 r0 1
ldi r12 "y"
str r15 r12 -1
ldi r12 "o"
str r15 r12 -1
ldi r12 "u"
str r15 r12 -1
ldi r12 " "
str r15 r12 -1
ldi r12 "L"
str r15 r12 -1
ldi r12 "o"
str r15 r12 -1
ldi r12 "s"
str r15 r12 -1
ldi r12 "e"
str r15 r12 -1
str r15 r0
hlt

.loop
//input
lod r15 r12 io
and r12 r14 r12
brh eq .c_input
adi r12 -5 //idiot proofing
brh eq .c_input
adi r12 -5
brh eq .c_input
adi r12 10
cmp r11 r12
brh eq .c_input
mov r12 r11
nor r14 r0 r14
.c_input

//compress input
rsh r11 r13
adi r13 -4
brh ne .c2_input
dec r13
.c2_input
adi r13 4

//store input
lod r5 r12
lod r6 r15
not r15 r15
and r12 r15 r12
ldi r15 3
xor r15 r13 r13
add r13 r6 r13
lod r13 r13
add r12 r13 r12
str r5 r12
ldi r15 248

//move head
adi r14 86 //check if r14 = 170
brh ne .lr_detect
adi r11 -1
brh ne .l
dec r1 //move left
.l
adi r11 -3
brh ne .r
inc r1 //move right
.r
adi r11 4
.lr_detect
adi r14 85 //check if r14 = 85
brh ne .ud_detect
adi r11 -2
brh ne .d
dec r2 // move down
.d
adi r11 -6
brh ne .u
inc r2 //move up
.u
adi r11 8
.ud_detect
adi r14 85

str r15 r1 X
str r15 r2 Y

//collision detection
lod r15 r13 LOAD
dec r13
brh ne .skip_detection
ldi r15 31
and r1 r15 r12
cmp r12 r9
brh ne .lose
and r2 r15 r13
cmp r13 r10
brh ne .lose
cal .score10
cal .gen_apple
jmp .skip_tail
.skip_detection
str r15 r0 DRAW

//move tail
lod r7 r12
mov r8 r13
brh eq .e_rsh
.rsh_loop
rsh r12 r12
rsh r12 r12
dec r13
brh ne .rsh_loop
.e_rsh

ldi r13 3
and r12 r13 r12
brh ne .l_t
dec r3
.l_t
dec r12
brh ne .d_t
dec r4
.d_t
dec r12
brh ne .r_t
inc r3
.r_t
dec r12
brh ne .u_t
inc r4
.u_t

str r15 r3 X
str r15 r4 Y

str r15 r0 CLEAR
//wrap pointer around
adi r8 -3
brh lt .c3_loop
ldi r8 -4
adi r7 32
brh lt .c4_loop
ldi r7 31
.c4_loop
adi r7 -31
.c3_loop
adi r8 4

.skip_tail
str r15 r0 BUFFER

adi r6 27
brh ge .c_loop
ldi r6 12
adi r5 32
brh lt .c2_loop
ldi r5 31
.c2_loop
adi r5 -31
.c_loop
adi r6 -31
jmp .loop