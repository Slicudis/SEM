#subruledef cond
{
	EQ => 0x0[1:0]
	NE => 0x1[1:0]
	GE => 0x2[1:0]
	LT => 0x3[1:0]
	
	Z => 0x0[1:0]
	NZ => 0x1[1:0]
	C => 0x2[1:0]
	NC => 0x3[1:0]
}

#subruledef reg
{
	x0 => 0x0
	at => 0x1
	sp => 0x2
	fp => 0x3
	s0 => 0x4
	s1 => 0x5
	s2 => 0x6
	s3 => 0x7
	a0 => 0x8
	a1 => 0x9
	a2 => 0xa
	a3 => 0xb
	a4 => 0xc
	a5 => 0xd
	t0 => 0xe
	t1 => exf
}

#ruledef
{
	NOP => 0x0000
    HLT => 0x1000
	ADD {dst:reg}, {src1:reg}, {src2:reg} => 0x2 @ src1[3:0] @ src2[3:0] @ dst[3:0]
	SUB {dst:reg}, {src1:reg}, {src2:reg} => 0x3 @ src1[3:0] @ src2[3:0] @ dst[3:0]
	NOR {dst:reg}, {src1:reg}, {src2:reg} => 0x4 @ src1[3:0] @ src2[3:0] @ dst[3:0]
	AND {dst:reg}, {src1:reg}, {src2:reg} => 0x5 @ src1[3:0] @ src2[3:0] @ dst[3:0]
	XOR {dst:reg}, {src1:reg}, {src2:reg} => 0x6 @ src1[3:0] @ src2[3:0] @ dst[3:0]
	RSH {dst:reg}, {src1:reg} => 0x7 @ src1[3:0] @ 0x0 @ dst[3:0]
	LDI {dst:reg}, {imm:i8} => 0x8 @ dst[3:0] @ imm
	ADI {dst:reg}, {imm:i8} => 0x9 @ dst[3:0] @ imm
	JMP {addr} => 0xa @ 0x0[1:0] @ addr[9:0]
	BRH {cond: cond}, {addr} => 0xb @ cond @ addr[9:0]
	CAL {addr} => 0xc @ 0x0[1:0] @ addr[9:0]
	RET => 0xd000
	LOD {dst:reg}, [{src1:reg}, {imm:s4}] => 0xe @ src1[3:0] @ dst [3:0] @ imm
	STR {src2:reg}, [{src1:reg}, {imm:s4}] => 0xf @ src1[3:0] @ src2[3:0] @ imm

	CMP {src1:reg}, {src2:reg} => asm {SUB x0, {src1}, {src2}}
	LSH {dst:reg}, {src1:reg} => asm {ADD {dst}, {src1}, {src1}}
	MOV {dst:reg}, {src1:reg} => asm {ADD {dst}, {src1}, x0}
	
}

#bankdef irom
{
	bits = 16
	addr = 0
    size = 1024
	outp=0
}

#bank irom

ldi sp, 0x80
ldi fp, 0x80

ldi a1, 5
cal factorial
hlt

factorial: ;A0 = A1!
	str fp, [sp, -1]
	str s0, [sp, -2]
	str s1, [sp, -3]
	mov fp, sp
	adi sp, -4
	
	;return 1 if a1 is 0
	cmp a1, x0
	brh nz, $+3
	ldi a0, 1
	jmp .return
	
	mov a0, a1
	
	.loop:
		adi a1, -1
		brh z, .return
		mov s0, a1
		mov a2, a0
		cal mul
		mov a0, a3
		mov a1, s0
		jmp .loop
		
	.return:
		lod s1, [sp, 1]
		lod s2, [sp, 2]
		lod fp, [sp, 3]
		adi sp, 4
		ret
		
	

mul: ;A3 = A1 * A2
	ldi a3, 0
	ldi t0, 1
	
	and x0, a2, t0 ; a2[0] = 1?
	brh z, $+2 ; if(a2[0] = 1):
	add a3, a3, a1 ; a3 += r1
	
	lsh a1, a1 ; a1 <<= 1
	lsh t0, t0
	and x0, a2, t0 ; a2[1] = 1?
	brh z, $+2 ;if(a2[1] = 1):
	add a3, a3, a1 ; a3 += r1
	
	lsh a1, a1 ; a1 <<= 1
	lsh t0, t0
	and x0, a2, t0 ; a2[2] = 1?
	brh z, $+2 ;if(a2[2] = 1):
	add a3, a3, a1 ; a3 += r1
	
	lsh a1, a1 ; a1 <<= 1
	lsh t0, t0
	and x0, a2, t0 ; a2[3] = 1?
	brh z, $+2 ;if(a2[3] = 1):
	add a3, a3, a1 ; a3 += r1
	
	lsh a1, a1 ; a1 <<= 1
	lsh t0, t0
	and x0, a2, t0 ; a2[4] = 1?
	brh z, $+2 ;if(a2[4] = 1):
	add a3, a3, a1 ; a3 += r1
	
	lsh a1, a1 ; a1 <<= 1
	lsh t0, t0
	and x0, a2, t0 ; a2[5] = 1?
	brh z, $+2 ;if(a2[5] = 1):
	add a3, a3, a1 ; a3 += r1
	
	lsh a1, a1 ; a1 <<= 1
	lsh t0, t0
	and x0, a2, t0 ; a2[6] = 1?
	brh z, $+2 ;if(a2[6] = 1):
	add a3, a3, a1 ; a3 += r1
	
	lsh a1, a1 ; a1 <<= 1
	lsh t0, t0
	and x0, a2, t0 ; a2[7] = 1?
	brh z, $+2 ;if(a2[7] = 1):
	add a3, a3, a1 ; a3 += r1
	
	ret
	