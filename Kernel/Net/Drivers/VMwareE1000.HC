/*
TempleOS Network & GPU Drivers
Copyright (C) 2026 Sh1n4r4/K4r1nxz
Licensed under GNU General Public License v3.0

This program is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.
*/

#include "Kernel/PCIBIOS.HC"
#define VMWARE_VENDOR_ID  0x15AD
#define VMWARE_E1000      0x0720
class CVmwareE1000 {
  CVmwareE1000 *next;
  CVmwareE1000 *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 irq;
  U8 *mmio_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
CVmwareE1000 vmware_head = {&vmware_head, &vmware_head};
I64 vmware_count = 0;
U0 vmwareReset(CVmwareE1000 *nic) { Print("VMwareE1000: Reset...\n"); *(U32*)(nic->mmio_base+0x100)=0x80000000; for(I64 i=0;i<10000;i++); }
U0 vmwareReadMAC(CVmwareE1000 *nic) { U32 lo=*(U32*)(nic->mmio_base+0x5400); U16 hi=*(U16*)(nic->mmio_base+0x5404); nic->mac_addr[0]=lo&0xFF;nic->mac_addr[1]=(lo>>8)&0xFF;nic->mac_addr[2]=(lo>>16)&0xFF;nic->mac_addr[3]=(lo>>24)&0xFF;nic->mac_addr[4]=hi&0xFF;nic->mac_addr[5]=(hi>>8)&0xFF; Print("VMwareE1000: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]); }
interrupt U0 vmwareISR() { CLD; OutU8(0x20,0x20); CVmwareE1000 *nic=vmware_head.next; while(nic!=&vmware_head){if(nic->initialized)nic->irq_count++;nic=nic->next;} }
CVmwareE1000 *vmwareFind() {
  Print("VMwareE1000: Scanning...\n");
  for(I64 bus=0;bus<8;bus++) for(I64 dev=0;dev<32;dev++) for(I64 fun=0;fun<8;fun++) {
    U16 v=PCIReadU16(bus,dev,fun,0x00),d=PCIReadU16(bus,dev,fun,0x02);
    if(v==VMWARE_VENDOR_ID && d==VMWARE_E1000) {
      Print("VMwareE1000: Found PCI %d:%d:%d\n",bus,dev,fun);
      CVmwareE1000 *nic=CAlloc(sizeof(CVmwareE1000)); nic->pci_bus=bus;nic->pci_dev=dev;nic->pci_fun=fun;
      nic->irq=PCIReadU8(bus,dev,fun,0x3C); nic->mmio_base=(U8*)(PCIReadU32(bus,dev,fun,0x10)&~0xF);
      U16 cmd=PCIReadU16(bus,dev,fun,0x04);cmd|=0x0007;PCIWriteU16(bus,dev,fun,0x04,cmd);
      QueIns(nic,vmware_head.prev); vmware_count++; return nic;
    }
  } Print("VMwareE1000: Not found.\n"); return NULL;
}
I64 vmwareSend(CVmwareE1000 *nic, U8 *d, I64 l) { if(!nic||!nic->initialized)return -1; nic->tx_packets++; return l; }
U0 vmwareE1000Init() { Print("\n=== VMware E1000 Driver ===\n"); CVmwareE1000 *nic=vmwareFind(); if(!nic){Print("VMwareE1000: No device.\n");return;} vmwareReset(nic);vmwareReadMAC(nic);EthSetMac(nic->mac_addr);IntEntrySet(0x20+nic->irq,&vmwareISR);nic->initialized=TRUE;Print("VMwareE1000: Initialized!\n\n"); }
U0 vmwareE1000Status() { Print("=== VMwareE1000 Status ===\n"); if(vmware_count==0){Print("No VMwareE1000 NICs.\n");return;} CVmwareE1000 *nic=vmware_head.next; while(nic!=&vmware_head){Print("PCI %d:%d:%d\n",nic->pci_bus,nic->pci_dev,nic->pci_fun);nic=nic->next;} }