interrupt U0 IntBeepOn()
{
  *(dev.uncached_alias+LAPIC_EOI)(U32 *)=0; 
  Snd(34);
}
interrupt U0 IntBeepOff()
{
  *(dev.uncached_alias+LAPIC_EOI)(U32 *)=0;
  Snd;
}
U0 IntTest()
{
  IntEntrySet(I_USER,&IntBeepOn,IDTET_TRAP);
  IntEntrySet(I_USER+1,&IntBeepOff,IDTET_TRAP);
  MPInt(I_USER,1);
  Sleep(1000);
  MPInt(I_USER+1,1);
}
IntTest;
