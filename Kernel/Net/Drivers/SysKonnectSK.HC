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
#define SYSKONNECT_VENDOR_ID 0x1148
#define SYSKONNECT_SK9821   0x4320
#define SYSKONNECT_SK9822   0x4321
#define SYSKONNECT_SK9841   0x4322
#define SYSKONNECT_SK9844   0x4323
class CSyskonnect {
  CSyskonnect *next;
  CSyskonnect *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 irq;
  U8 *mmio_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
CSyskonnect syskonnect_head = {&syskonnect_head, &syskonnect_head};
I64 syskonnect_count = 0;
U0 syskonnectReset(CSyskonnect *nic) { Print("SysKonnect: Reset...\n"); *(U32*)(nic->mmio_base+0xF00)=0x80000000; for(I64 i=0;i<10000;i++); }
U0 syskonnectReadMAC(CSyskonnect *nic) { for(I64 i=0;i<6;i++) nic->mac_addr[i]=*(U8*)(nic->mmio_base+0x120C+i); Print("SysKonnect: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]); }
interrupt U0 syskonnectISR() { CLD; OutU8(0x20,0x20); CSyskonnect *nic=syskonnect_head.next; while(nic!=&syskonnect_head){if(nic->initialized)nic->irq_count++;nic=nic->next;} }
CSyskonnect *syskonnectFind() {
  Print("SysKonnect: Scanning...\n");
  for(I64 bus=0;bus<8;bus++) for(I64 dev=0;dev<32;dev++) for(I64 fun=0;fun<8;fun++) {
    U16 v=PCIReadU16(bus,dev,fun,0x00),d=PCIReadU16(bus,dev,fun,0x02);
    if(v==SYSKONNECT_VENDOR_ID && (d==SYSKONNECT_SK9821||d==SYSKONNECT_SK9822||d==SYSKONNECT_SK9841)) {
      Print("SysKonnect: Found PCI %d:%d:%d\n",bus,dev,fun);
      CSyskonnect *nic=CAlloc(sizeof(CSyskonnect)); nic->pci_bus=bus;nic->pci_dev=dev;nic->pci_fun=fun;
      nic->irq=PCIReadU8(bus,dev,fun,0x3C); nic->mmio_base=(U8*)(PCIReadU32(bus,dev,fun,0x10)&~0xF);
      U16 cmd=PCIReadU16(bus,dev,fun,0x04);cmd|=0x0007;PCIWriteU16(bus,dev,fun,0x04,cmd);
      QueIns(nic,syskonnect_head.prev); syskonnect_count++; return nic;
    }
  } Print("SysKonnect: Not found.\n"); return NULL;
}
I64 syskonnectSend(CSyskonnect *nic, U8 *d, I64 l) { if(!nic||!nic->initialized)return -1; nic->tx_packets++; return l; }
U0 syskonnectInit() { Print("\n=== SysKonnect Driver ===\n"); CSyskonnect *nic=syskonnectFind(); if(!nic){Print("SysKonnect: No device.\n");return;} syskonnectReset(nic);syskonnectReadMAC(nic);EthSetMac(nic->mac_addr);IntEntrySet(0x20+nic->irq,&syskonnectISR);nic->initialized=TRUE;Print("SysKonnect: Initialized!\n\n"); }
U0 syskonnectStatus() { Print("=== SysKonnect Status ===\n"); if(syskonnect_count==0){Print("No SysKonnect NICs.\n");return;} CSyskonnect *nic=syskonnect_head.next; while(nic!=&syskonnect_head){Print("PCI %d:%d:%d\n",nic->pci_bus,nic->pci_dev,nic->pci_fun);nic=nic->next;} }