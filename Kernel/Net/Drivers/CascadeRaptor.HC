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
#define CASCADE_VENDOR_ID  0x17D5
#define CASCADE_RAPTOR    0x5831
class CCascade {
  CCascade *next;
  CCascade *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 irq;
  U8 *mmio_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
CCascade cascade_head = {&cascade_head, &cascade_head};
I64 cascade_count = 0;
U0 cascadeReset(CCascade *nic) { Print("Cascade: Reset...\n"); *(U32*)(nic->mmio_base+0x100)=0x80000000; for(I64 i=0;i<10000;i++); }
U0 cascadeReadMAC(CCascade *nic) { for(I64 i=0;i<6;i++) nic->mac_addr[i]=*(U8*)(nic->mmio_base+0x240+i); Print("Cascade: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]); }
interrupt U0 cascadeISR() { CLD; OutU8(0x20,0x20); CCascade *nic=cascade_head.next; while(nic!=&cascade_head){if(nic->initialized)nic->irq_count++;nic=nic->next;} }
CCascade *cascadeFind() {
  Print("Cascade: Scanning...\n");
  for(I64 bus=0;bus<8;bus++) for(I64 dev=0;dev<32;dev++) for(I64 fun=0;fun<8;fun++) {
    U16 v=PCIReadU16(bus,dev,fun,0x00),d=PCIReadU16(bus,dev,fun,0x02);
    if(v==CASCADE_VENDOR_ID && d==CASCADE_RAPTOR) {
      Print("Cascade: Found PCI %d:%d:%d\n",bus,dev,fun);
      CCascade *nic=CAlloc(sizeof(CCascade)); nic->pci_bus=bus;nic->pci_dev=dev;nic->pci_fun=fun;
      nic->irq=PCIReadU8(bus,dev,fun,0x3C); nic->mmio_base=(U8*)(PCIReadU32(bus,dev,fun,0x10)&~0xF);
      U16 cmd=PCIReadU16(bus,dev,fun,0x04);cmd|=0x0007;PCIWriteU16(bus,dev,fun,0x04,cmd);
      QueIns(nic,cascade_head.prev); cascade_count++; return nic;
    }
  } Print("Cascade: Not found.\n"); return NULL;
}
I64 cascadeSend(CCascade *nic, U8 *d, I64 l) { if(!nic||!nic->initialized)return -1; nic->tx_packets++; return l; }
U0 cascadeInit() { Print("\n=== Cascade Raptor Driver ===\n"); CCascade *nic=cascadeFind(); if(!nic){Print("Cascade: No device.\n");return;} cascadeReset(nic);cascadeReadMAC(nic);EthSetMac(nic->mac_addr);IntEntrySet(0x20+nic->irq,&cascadeISR);nic->initialized=TRUE;Print("Cascade: Initialized!\n\n"); }
U0 cascadeStatus() { Print("=== Cascade Status ===\n"); if(cascade_count==0){Print("No Cascade NICs.\n");return;} CCascade *nic=cascade_head.next; while(nic!=&cascade_head){Print("PCI %d:%d:%d\n",nic->pci_bus,nic->pci_dev,nic->pci_fun);nic=nic->next;} }