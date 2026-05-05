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
#define CISCO_VENDOR_ID    0x1137
#define CISCO_VIC         0x0011
class CCisco {
  CCisco *next;
  CCisco *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 irq;
  U8 *mmio_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
CCisco cisco_head = {&cisco_head, &cisco_head};
I64 cisco_count = 0;
U0 ciscoReset(CCisco *nic) { Print("Cisco: Reset...\n"); *(U32*)(nic->mmio_base+0x100)=0x80000000; for(I64 i=0;i<10000;i++); }
U0 ciscoReadMAC(CCisco *nic) { for(I64 i=0;i<6;i++) nic->mac_addr[i]=*(U8*)(nic->mmio_base+0x500+i); Print("Cisco: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]); }
interrupt U0 ciscoISR() { CLD; OutU8(0x20,0x20); CCisco *nic=cisco_head.next; while(nic!=&cisco_head){if(nic->initialized)nic->irq_count++;nic=nic->next;} }
CCisco *ciscoFind() {
  Print("Cisco: Scanning...\n");
  for(I64 bus=0;bus<8;bus++) for(I64 dev=0;dev<32;dev++) for(I64 fun=0;fun<8;fun++) {
    U16 v=PCIReadU16(bus,dev,fun,0x00),d=PCIReadU16(bus,dev,fun,0x02);
    if(v==CISCO_VENDOR_ID && d==CISCO_VIC) {
      Print("Cisco: Found PCI %d:%d:%d\n",bus,dev,fun);
      CCisco *nic=CAlloc(sizeof(CCisco)); nic->pci_bus=bus;nic->pci_dev=dev;nic->pci_fun=fun;
      nic->irq=PCIReadU8(bus,dev,fun,0x3C); nic->mmio_base=(U8*)(PCIReadU32(bus,dev,fun,0x10)&~0xF);
      U16 cmd=PCIReadU16(bus,dev,fun,0x04);cmd|=0x0007;PCIWriteU16(bus,dev,fun,0x04,cmd);
      QueIns(nic,cisco_head.prev); cisco_count++; return nic;
    }
  } Print("Cisco: Not found.\n"); return NULL;
}
I64 ciscoSend(CCisco *nic, U8 *d, I64 l) { if(!nic||!nic->initialized)return -1; nic->tx_packets++; return l; }
U0 ciscoInit() { Print("\n=== Cisco VIC Driver ===\n"); CCisco *nic=ciscoFind(); if(!nic){Print("Cisco: No device.\n");return;} ciscoReset(nic);ciscoReadMAC(nic);EthSetMac(nic->mac_addr);IntEntrySet(0x20+nic->irq,&ciscoISR);nic->initialized=TRUE;Print("Cisco: Initialized!\n\n"); }
U0 ciscoStatus() { Print("=== Cisco Status ===\n"); if(cisco_count==0){Print("No Cisco NICs.\n");return;} CCisco *nic=cisco_head.next; while(nic!=&cisco_head){Print("PCI %d:%d:%d\n",nic->pci_bus,nic->pci_dev,nic->pci_fun);nic=nic->next;} }