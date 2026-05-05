I64 glbl_ona=Freq2Ona(400),glbl_ona_step=10,glbl_ona_base=Freq2Ona(100);
asm {
JIFFIES_MSG:	DU8 "Jiffies:",0;
_BEEPS2::
	PUSH	RBP
	MOV	RBP,RSP
	MOV	RCX,U64 SF_ARG1[RBP] 
	PUSH	U64 [&cnts.jiffies]
@@05:	PUSH	RCX
	PUSH	FALSE	
	PUSH	U64 [&glbl_ona]	
	CALL	&Beep
	POP	RCX
	LOOP	@@05
	PUSH	RSI	
	MOV	RSI,JIFFIES_MSG
	CALL	PUT_STR
	POP	RSI
	POP	RAX
	SUB	RAX,U64 [&cnts.jiffies]
	NEG	RAX
	CALL	PUT_HEX_U64
	MOV	RAX,'\n'
	CALL	PUT_CHARS
	POP	RBP
	RET1	8
}
_extern _BEEPS2 U0 Beeps2(I64 cnt);
U0 AsmAndC2()
{
  I64 reg R15 i;
  i=GetI64("$$PURPLE$$\n\nNum of beeps 1-5 (%d):$$FG$$",3,1,5);
  Beeps2(i);
  asm {
    LIST
    MOV	RCX,R15 
    @@05:	PUSH	RCX
    MOV	RAX,RCX	
    IMUL2	RAX,glbl_ona_step 
    ADD	RAX,U64 [&glbl_ona_base]  
    PUSH	RAX
    CALL	&Snd	
    MOV	RCX,cnts.time_stamp_freq>>3 
@@10:	LOOP	@@10
    POP	RCX
    LOOP	@@05
  }
  Snd;
}
AsmAndC2;
