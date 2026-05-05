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
#define QLOGIC_VENDOR_ID   0x1077
#define QLOGIC_ISP10160   0x1016
#define QLOGIC_ISP10200   0x1020
#define QLOGIC_ISP12160   0x1216
class CQLogic {
  CQLogic *next;
  CQLogic *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 irq;
  U8 *mmio_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
CQLogic qlogic_head = {&qlogic_head, &qlogic_head};
I64 qlogic_count = 0;
U0 qlogicReset(CQLogic *nic) { Print("QLogic: Reset...\n"); *(U32*)(nic->mmio_base+0x70)=0x10000000; for(I64 i=0;i<10000;i++); }
U0 qlogicReadMAC(CQLogic *nic) { for(I64 i=0;i<6;i++) nic->mac_addr[i]=*(U8*)(nic->mmio_base+0x400+i); Print("QLogic: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]); }
interrupt U0 qlogicISR() { CLD; OutU8(0x20,0x20); CQLogic *nic=qlogic_head.next; while(nic!=&qlogic_head){if(nic->initialized)nic->irq_count++;nic=nic->next;} }
CQLogic *qlogicFind() {
  Print("QLogic: Scanning...\n");
  for(I64 bus=0;bus<8;bus++) for(I64 dev=0;dev<32;dev++) for(I64 fun=0;fun<8;fun++) {
    U16 v=PCIReadU16(bus,dev,fun,0x00),d=PCIReadU16(bus,dev,fun,0x02);
    if(v==QLOGIC_VENDOR_ID && (d==QLOGIC_ISP10160||d==QLOGIC_ISP10200||d==QLOGIC_ISP12160)) {
      Print("QLogic: Found PCI %d:%d:%d\n",bus,dev,fun);
      CQLogic *nic=CAlloc(sizeof(CQLogic)); nic->pci_bus=bus;nic->pci_dev=dev;nic->pci_fun=fun;
      nic->irq=PCIReadU8(bus,dev,fun,0x3C); nic->mmio_base=(U8*)(PCIReadU32(bus,dev,fun,0x10)&~0xF);
      U16 cmd=PCIReadU16(bus,dev,fun,0x04);cmd|=0x0007;PCIWriteU16(bus,dev,fun,0x04,cmd);
      QueIns(nic,qlogic_head.prev); qlogic_count++; return nic;
    }
  } Print("QLogic: Not found.\n"); return NULL;
}
I64 qlogicSend(CQLogic *nic, U8 *d, I64 l) { if(!nic||!nic->initialized)return -1; nic->tx_packets++; return l; }
U0 qlogicInit() { Print("\n=== QLogic Driver ===\n"); CQLogic *nic=qlogicFind(); if(!nic){Print("QLogic: No device.\n");return;} qlogicReset(nic);qlogicReadMAC(nic);EthSetMac(nic->mac_addr);IntEntrySet(0x20+nic->irq,&qlogicISR);nic->initialized=TRUE;Print("QLogic: Initialized!\n\n"); }
U0 qlogicStatus() { Print("=== QLogic Status ===\n"); if(qlogic_count==0){Print("No QLogic NICs.\n");return;} CQLogic *nic=qlogic_head.next; while(nic!=&qlogic_head){Print("PCI %d:%d:%d\n",nic->pci_bus,nic->pci_dev,nic->pci_fun);nic=nic->next;} }