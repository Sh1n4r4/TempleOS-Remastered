U0 AsmAndC3()
{
  I64 i;
  for (i=0;i<3;i++) {
    "Meaning of life:";
    MOV	AL,0x41
    STC
    ADC	AL,0 
    CALL	PUT_HEX_U8
    MOV	RCX,cnts.time_stamp_freq>>5 
@@1:	LOOP	@@1
    '\n';
  }
}
AsmAndC3;
