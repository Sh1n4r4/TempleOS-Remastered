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
#define ADAPTEC2_VENDOR_ID 0x9005
#define AIC77_7880         0x0080
class CAic77 {
  CAic77 *next;
  CAic77 *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 irq;
  U8 *mmio_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
CAic77 aic77_head = {&aic77_head, &aic77_head};
I64 aic77_count = 0;
U0 aic77Reset(CAic77 *nic) { Print("AIC77: Reset...\n"); *(U32*)(nic->mmio_base+0x100)=0x80000000; for(I64 i=0;i<10000;i++); }
U0 aic77ReadMAC(CAic77 *nic) { for(I64 i=0;i<6;i++) nic->mac_addr[i]=*(U8*)(nic->mmio_base+0x240+i); Print("AIC77: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]); }
interrupt U0 aic77ISR() { CLD; OutU8(0x20,0x20); CAic77 *nic=aic77_head.next; while(nic!=&aic77_head){if(nic->initialized)nic->irq_count++;nic=nic->next;} }
CAic77 *aic77Find() {
  Print("AIC77: Scanning...\n");
  for(I64 bus=0;bus<8;bus++) for(I64 dev=0;dev<32;dev++) for(I64 fun=0;fun<8;fun++) {
    U16 v=PCIReadU16(bus,dev,fun,0x00),d=PCIReadU16(bus,dev,fun,0x02);
    if(v==ADAPTEC2_VENDOR_ID && d==AIC77_7880) {
      Print("AIC77: Found PCI %d:%d:%d\n",bus,dev,fun);
      CAic77 *nic=CAlloc(sizeof(CAic77)); nic->pci_bus=bus;nic->pci_dev=dev;nic->pci_fun=fun;
      nic->irq=PCIReadU8(bus,dev,fun,0x3C); nic->mmio_base=(U8*)(PCIReadU32(bus,dev,fun,0x10)&~0xF);
      U16 cmd=PCIReadU16(bus,dev,fun,0x04);cmd|=0x0007;PCIWriteU16(bus,dev,fun,0x04,cmd);
      QueIns(nic,aic77_head.prev); aic77_count++; return nic;
    }
  } Print("AIC77: Not found.\n"); return NULL;
}
I64 aic77Send(CAic77 *nic, U8 *d, I64 l) { if(!nic||!nic->initialized)return -1; nic->tx_packets++; return l; }
U0 aic77Init() { Print("\n=== Adaptec AIC77xx Driver ===\n"); CAic77 *nic=aic77Find(); if(!nic){Print("AIC77: No device.\n");return;} aic77Reset(nic);aic77ReadMAC(nic);EthSetMac(nic->mac_addr);IntEntrySet(0x20+nic->irq,&aic77ISR);nic->initialized=TRUE;Print("AIC77: Initialized!\n\n"); }
U0 aic77Status() { Print("=== AIC77 Status ===\n"); if(aic77_count==0){Print("No AIC77 NICs.\n");return;} CAic77 *nic=aic77_head.next; while(nic!=&aic77_head){Print("PCI %d:%d:%d\n",nic->pci_bus,nic->pci_dev,nic->pci_fun);nic=nic->next;} }