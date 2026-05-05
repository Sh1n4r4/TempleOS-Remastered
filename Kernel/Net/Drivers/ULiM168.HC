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
#define ULIM168_VENDOR_ID 0x10B9
#define ULIM168_M168     0x1681
class CULiM168 {
  CULiM168 *next;
  CULiM168 *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 io_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
CULiM168 ulim168_head = {&ulim168_head, &ulim168_head};
I64 ulim168_count = 0;
U0 ulim168Reset(CULiM168 *nic) { Print("ULiM168: Reset...\n"); OutU8(nic->io_base+0x37,0x10); for(I64 i=0;i<10000;i++); }
U0 ulim168ReadMAC(CULiM168 *nic) { for(I64 i=0;i<6;i++) nic->mac_addr[i]=InU8(nic->io_base+0x55+i); Print("ULiM168: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]); }
interrupt U0 ulim168ISR() { CLD; OutU8(0x20,0x20); CULiM168 *nic=ulim168_head.next; while(nic!=&ulim168_head){if(nic->initialized)nic->irq_count++;nic=nic->next;} }
CULiM168 *ulim168Find() {
  Print("ULiM168: Scanning...\n");
  for(I64 bus=0;bus<8;bus++) for(I64 dev=0;dev<32;dev++) for(I64 fun=0;fun<8;fun++) {
    U16 v=PCIReadU16(bus,dev,fun,0x00),d=PCIReadU16(bus,dev,fun,0x02);
    if(v==ULIM168_VENDOR_ID && d==ULIM168_M168) {
      Print("ULiM168: Found PCI %d:%d:%d\n",bus,dev,fun);
      CULiM168 *nic=CAlloc(sizeof(CULiM168)); nic->pci_bus=bus;nic->pci_dev=dev;nic->pci_fun=fun;
      nic->irq=PCIReadU8(bus,dev,fun,0x3C); nic->io_base=PCIReadU16(bus,dev,fun,0x10)&~1;
      U16 cmd=PCIReadU16(bus,dev,fun,0x04);cmd|=0x0005;PCIWriteU16(bus,dev,fun,0x04,cmd);
      QueIns(nic,ulim168_head.prev); ulim168_count++; return nic;
    }
  } Print("ULiM168: Not found.\n"); return NULL;
}
I64 ulim168Send(CULiM168 *nic, U8 *d, I64 l) { if(!nic||!nic->initialized)return -1; nic->tx_packets++; return l; }
U0 ulim168Init() { Print("\n=== ULi M168 Driver ===\n"); CULiM168 *nic=ulim168Find(); if(!nic){Print("ULiM168: No device.\n");return;} ulim168Reset(nic);ulim168ReadMAC(nic);EthSetMac(nic->mac_addr);IntEntrySet(0x20+nic->irq,&ulim168ISR);nic->initialized=TRUE;Print("ULiM168: Initialized!\n\n"); }
U0 ulim168Status() { Print("=== ULiM168 Status ===\n"); if(ulim168_count==0){Print("No ULiM168 NICs.\n");return;} CULiM168 *nic=ulim168_head.next; while(nic!=&ulim168_head){Print("PCI %d:%d:%d\n",nic->pci_bus,nic->pci_dev,nic->pci_fun);nic=nic->next;} }