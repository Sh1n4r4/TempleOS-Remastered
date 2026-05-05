asm {
	IMPORT	Beep;
_BEEPS::
	PUSH	RBP
	MOV	RBP,RSP
	MOV	RCX,U64 SF_ARG1[RBP]  
@@05:	PUSH	RCX
	PUSH	FALSE	
	PUSH	62	
	CALL	Beep
	POP	RCX
	LOOP	@@05
	POP	RBP
	RET1	8	
}
_extern _BEEPS U0 Beeps(I64 cnt);
I64 AsmAndC1()
{
  I64 noreg i;	
  i=GetI64("Num of beeps 1-5 (%d):",3,1,5);
  Beeps(i);
  asm {
    IMPORT	Snd; 
    MOV		RCX,&i[RBP] 
		
@@05:	PUSH	RCX
		
    MOV		RAX,RCX	
    IMUL2	RAX,10 
		
		
    ADD		RAX,40
    PUSH	RAX
    CALL	Snd
    MOV		RCX,cnts.time_stamp_freq>>3 
@@10:	LOOP	@@10
    POP		RCX
    LOOP	@@05
  }
  Snd;
  return i;
}
"Beeps:%d\n",AsmAndC1;
