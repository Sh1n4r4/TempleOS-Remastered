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
#define NATSEMI_VENDOR_ID 0x100B
#define NATSEMI_DP83815  0x0022
class CNatsemi {
  CNatsemi *next;
  CNatsemi *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 io_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
CNatsemi natsemi_head = {&natsemi_head, &natsemi_head};
I64 natsemi_count = 0;
U0 natsemiReset(CNatsemi *nic) { Print("Natsemi: Reset...\n"); OutU8(nic->io_base+0x37,0x10); for(I64 i=0;i<10000;i++); }
U0 natsemiReadMAC(CNatsemi *nic) { for(I64 i=0;i<6;i++) nic->mac_addr[i]=InU8(nic->io_base+0x55+i); Print("Natsemi: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]); }
interrupt U0 natsemiISR() { CLD; OutU8(0x20,0x20); CNatsemi *nic=natsemi_head.next; while(nic!=&natsemi_head){if(nic->initialized)nic->irq_count++;nic=nic->next;} }
CNatsemi *natsemiFind() {
  Print("Natsemi: Scanning...\n");
  for(I64 bus=0;bus<8;bus++) for(I64 dev=0;dev<32;dev++) for(I64 fun=0;fun<8;fun++) {
    U16 v=PCIReadU16(bus,dev,fun,0x00),d=PCIReadU16(bus,dev,fun,0x02);
    if(v==NATSEMI_VENDOR_ID && d==NATSEMI_DP83815) {
      Print("Natsemi: Found PCI %d:%d:%d\n",bus,dev,fun);
      CNatsemi *nic=CAlloc(sizeof(CNatsemi)); nic->pci_bus=bus;nic->pci_dev=dev;nic->pci_fun=fun;
      nic->irq=PCIReadU8(bus,dev,fun,0x3C); nic->io_base=PCIReadU16(bus,dev,fun,0x10)&~1;
      U16 cmd=PCIReadU16(bus,dev,fun,0x04);cmd|=0x0005;PCIWriteU16(bus,dev,fun,0x04,cmd);
      QueIns(nic,natsemi_head.prev); natsemi_count++; return nic;
    }
  } Print("Natsemi: Not found.\n"); return NULL;
}
I64 natsemiSend(CNatsemi *nic, U8 *d, I64 l) { if(!nic||!nic->initialized)return -1; nic->tx_packets++; return l; }
U0 natsemiInit() { Print("\n=== National DP83815 Driver ===\n"); CNatsemi *nic=natsemiFind(); if(!nic){Print("Natsemi: No device.\n");return;} natsemiReset(nic);natsemiReadMAC(nic);EthSetMac(nic->mac_addr);IntEntrySet(0x20+nic->irq,&natsemiISR);nic->initialized=TRUE;Print("Natsemi: Initialized!\n\n"); }
U0 natsemiStatus() { Print("=== Natsemi Status ===\n"); if(natsemi_count==0){Print("No Natsemi NICs.\n");return;} CNatsemi *nic=natsemi_head.next; while(nic!=&natsemi_head){Print("PCI %d:%d:%d\n",nic->pci_bus,nic->pci_dev,nic->pci_fun);nic=nic->next;} }