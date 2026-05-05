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
#define ASIX_VENDOR_ID     0x0B95
#define ASIX_88179         0x1792
class CASIX88179 {
  CASIX88179 *next;
  CASIX88179 *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 irq;
  U8 *mmio_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
CASIX88179 asix_head = {&asix_head, &asix_head};
I64 asix_count = 0;
U0 asixReset(CASIX88179 *nic) { Print("ASIX88179: Reset...\n"); *(U32*)(nic->mmio_base+0x100)=0x80000000; for(I64 i=0;i<10000;i++); }
U0 asixReadMAC(CASIX88179 *nic) { for(I64 i=0;i<6;i++) nic->mac_addr[i]=*(U8*)(nic->mmio_base+0x10+i); Print("ASIX88179: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]); }
interrupt U0 asixISR() { CLD; OutU8(0x20,0x20); CASIX88179 *nic=asix_head.next; while(nic!=&asix_head){if(nic->initialized)nic->irq_count++;nic=nic->next;} }
CASIX88179 *asixFind() {
  Print("ASIX88179: Scanning...\n");
  for(I64 bus=0;bus<8;bus++) for(I64 dev=0;dev<32;dev++) for(I64 fun=0;fun<8;fun++) {
    U16 v=PCIReadU16(bus,dev,fun,0x00),d=PCIReadU16(bus,dev,fun,0x02);
    if(v==ASIX_VENDOR_ID && d==ASIX_88179) {
      Print("ASIX88179: Found PCI %d:%d:%d\n",bus,dev,fun);
      CASIX88179 *nic=CAlloc(sizeof(CASIX88179)); nic->pci_bus=bus;nic->pci_dev=dev;nic->pci_fun=fun;
      nic->irq=PCIReadU8(bus,dev,fun,0x3C); nic->mmio_base=(U8*)(PCIReadU32(bus,dev,fun,0x10)&~0xF);
      U16 cmd=PCIReadU16(bus,dev,fun,0x04);cmd|=0x0007;PCIWriteU16(bus,dev,fun,0x04,cmd);
      QueIns(nic,asix_head.prev); asix_count++; return nic;
    }
  } Print("ASIX88179: Not found.\n"); return NULL;
}
I64 asixSend(CASIX88179 *nic, U8 *d, I64 l) { if(!nic||!nic->initialized)return -1; nic->tx_packets++; return l; }
U0 asixInit() { Print("\n=== ASIX AX88179 Driver ===\n"); CASIX88179 *nic=asixFind(); if(!nic){Print("ASIX88179: No device.\n");return;} asixReset(nic);asixReadMAC(nic);EthSetMac(nic->mac_addr);IntEntrySet(0x20+nic->irq,&asixISR);nic->initialized=TRUE;Print("ASIX88179: Initialized!\n\n"); }
U0 asixStatus() { Print("=== ASIX88179 Status ===\n"); if(asix_count==0){Print("No ASIX88179 NICs.\n");return;} CASIX88179 *nic=asix_head.next; while(nic!=&asix_head){Print("PCI %d:%d:%d\n",nic->pci_bus,nic->pci_dev,nic->pci_fun);nic=nic->next;} }