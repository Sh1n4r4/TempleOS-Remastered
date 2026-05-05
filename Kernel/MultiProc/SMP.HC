#define MAX_CPUS 256
#compile "SMPInit"
#cmd "SMPInit"
U0 SMPInit()
{
  I64 cpu_count = 0;
  
  Print("Detecting CPUs...\n");
  
  DetectLocalAPIC;
  cpu_count = DetectAllCPUs;
  
  if (cpu_count > 1)
  {
    Print("Found %d CPUs\n", cpu_count);
    InitAPIC;
    StartAPICs;
    SetupSchedulerMP;
  }
  else
    Print("Single CPU mode\n");
}
I64 DetectAllCPUs()
{
  I64 count = 1;
  count = ParseMADT;
  if (count == 1)
    count = ParseMPTables;
  return count;
}
U0 InitAPIC()
{
  WriteMSR(0x1B, ReadMSR(0x1B) | 0x800);
  WriteAPICReg(0x80, 0);
  WriteAPICReg(0xF0, ReadAPICReg(0xF0) | 0x100);
}
U0 StartAPICs()
{
  I64 cpu;
  for (cpu = 1; cpu < GetCPUCount; cpu++)
    StartCPU(cpu);
}
U0 SetupSchedulerMP()
{
  I64 i;
  for (i = 0; i < GetCPUCount; i++)
    run_queues[i].next = run_queues[i].last = NULL;
  EnableSMPCbalancing;
}