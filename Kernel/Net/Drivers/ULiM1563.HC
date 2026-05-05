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
#define ULIVENDOR_ID      0x10B9
#define ULI_DEV_M1563     0x1563
class CULi {
  CULi *next;
  CULi *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 io_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
CULi uli_head = {&uli_head, &uli_head};
I64 uli_count = 0;
U0 uliReset(CULi *nic) { Print("ULi: Reset...\n"); OutU8(nic->io_base+0x37,0x10); for(I64 i=0;i<10000;i++); }
U0 uliReadMAC(CULi *nic) { for(I64 i=0;i<6;i++) nic->mac_addr[i]=InU8(nic->io_base+0x55+i); Print("ULi: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]); }
interrupt U0 uliISR() { CLD; OutU8(0x20,0x20); CULi *nic=uli_head.next; while(nic!=&uli_head){if(nic->initialized)nic->irq_count++;nic=nic->next;} }
CULi *uliFind() {
  Print("ULi: Scanning...\n");
  for(I64 bus=0;bus<8;bus++) for(I64 dev=0;dev<32;dev++) for(I64 fun=0;fun<8;fun++) {
    U16 v=PCIReadU16(bus,dev,fun,0x00),d=PCIReadU16(bus,dev,fun,0x02);
    if(v==ULIVENDOR_ID && d==ULI_DEV_M1563) {
      Print("ULi: Found PCI %d:%d:%d\n",bus,dev,fun);
      CULi *nic=CAlloc(sizeof(CULi)); nic->pci_bus=bus;nic->pci_dev=dev;nic->pci_fun=fun;
      nic->irq=PCIReadU8(bus,dev,fun,0x3C); nic->io_base=PCIReadU16(bus,dev,fun,0x10)&~1;
      U16 cmd=PCIReadU16(bus,dev,fun,0x04);cmd|=0x0005;PCIWriteU16(bus,dev,fun,0x04,cmd);
      QueIns(nic,uli_head.prev); uli_count++; return nic;
    }
  } Print("ULi: Not found.\n"); return NULL;
}
I64 uliSend(CULi *nic, U8 *d, I64 l) { if(!nic||!nic->initialized)return -1; nic->tx_packets++; return l; }
U0 uliInit() { Print("\n=== ULi Driver ===\n"); CULi *nic=uliFind(); if(!nic){Print("ULi: No device.\n");return;} uliReset(nic);uliReadMAC(nic);EthSetMac(nic->mac_addr);IntEntrySet(0x20+nic->irq,&uliISR);nic->initialized=TRUE;Print("ULi: Initialized!\n\n"); }
U0 uliStatus() { Print("=== ULi Status ===\n"); if(uli_count==0){Print("No ULi NICs.\n");return;} CULi *nic=uli_head.next; while(nic!=&uli_head){Print("PCI %d:%d:%d\n",nic->pci_bus,nic->pci_dev,nic->pci_fun);nic=nic->next;} }