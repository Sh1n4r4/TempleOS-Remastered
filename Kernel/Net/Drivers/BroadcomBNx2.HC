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
#define BNX2_VENDOR_ID     0x14E4
#define BNX2_5709         0x1639
#define BNX2_5716         0x1650
class CBnx2 {
  CBnx2 *next;
  CBnx2 *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 irq;
  U8 *mmio_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
CBnx2 bnx2_head = {&bnx2_head, &bnx2_head};
I64 bnx2_count = 0;
U0 bnx2Reset(CBnx2 *nic) { Print("Bnx2: Reset...\n"); *(U32*)(nic->mmio_base+0x100)=0x80000000; for(I64 i=0;i<10000;i++); }
U0 bnx2ReadMAC(CBnx2 *nic) { for(I64 i=0;i<6;i++) nic->mac_addr[i]=*(U8*)(nic->mmio_base+0x240+i); Print("Bnx2: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]); }
interrupt U0 bnx2ISR() { CLD; OutU8(0x20,0x20); CBnx2 *nic=bnx2_head.next; while(nic!=&bnx2_head){if(nic->initialized)nic->irq_count++;nic=nic->next;} }
CBnx2 *bnx2Find() {
  Print("Bnx2: Scanning...\n");
  for(I64 bus=0;bus<8;bus++) for(I64 dev=0;dev<32;dev++) for(I64 fun=0;fun<8;fun++) {
    U16 v=PCIReadU16(bus,dev,fun,0x00),d=PCIReadU16(bus,dev,fun,0x02);
    if(v==BNX2_VENDOR_ID && (d==BNX2_5709||d==BNX2_5716)) {
      Print("Bnx2: Found PCI %d:%d:%d\n",bus,dev,fun);
      CBnx2 *nic=CAlloc(sizeof(CBnx2)); nic->pci_bus=bus;nic->pci_dev=dev;nic->pci_fun=fun;
      nic->irq=PCIReadU8(bus,dev,fun,0x3C); nic->mmio_base=(U8*)(PCIReadU32(bus,dev,fun,0x10)&~0xF);
      U16 cmd=PCIReadU16(bus,dev,fun,0x04);cmd|=0x0007;PCIWriteU16(bus,dev,fun,0x04,cmd);
      QueIns(nic,bnx2_head.prev); bnx2_count++; return nic;
    }
  } Print("Bnx2: Not found.\n"); return NULL;
}
I64 bnx2Send(CBnx2 *nic, U8 *d, I64 l) { if(!nic||!nic->initialized)return -1; nic->tx_packets++; return l; }
U0 bnx2Init() { Print("\n=== Broadcom Bnx2 Driver ===\n"); CBnx2 *nic=bnx2Find(); if(!nic){Print("Bnx2: No device.\n");return;} bnx2Reset(nic);bnx2ReadMAC(nic);EthSetMac(nic->mac_addr);IntEntrySet(0x20+nic->irq,&bnx2ISR);nic->initialized=TRUE;Print("Bnx2: Initialized!\n\n"); }
U0 bnx2Status() { Print("=== Bnx2 Status ===\n"); if(bnx2_count==0){Print("No Bnx2 NICs.\n");return;} CBnx2 *nic=bnx2_head.next; while(nic!=&bnx2_head){Print("PCI %d:%d:%d\n",nic->pci_bus,nic->pci_dev,nic->pci_fun);nic=nic->next;} }