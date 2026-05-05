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
#define AQUANTIA_VENDOR_ID 0x1D6A
#define AQtion_10Gb       0xD100
#define AQtion_5Gb       0xD107
class CAquantia {
  CAquantia *next;
  CAquantia *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 irq;
  U8 *mmio_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
CAquantia aquantia_head = {&aquantia_head, &aquantia_head};
I64 aquantia_count = 0;
U0 aquantiaReset(CAquantia *nic) { Print("Aquantia: Reset...\n"); *(U32*)(nic->mmio_base+0x100)=0x80000000; for(I64 i=0;i<10000;i++); }
U0 aquantiaReadMAC(CAquantia *nic) { for(I64 i=0;i<6;i++) nic->mac_addr[i]=*(U8*)(nic->mmio_base+0x240+i); Print("Aquantia: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]); }
interrupt U0 aquantiaISR() { CLD; OutU8(0x20,0x20); CAquantia *nic=aquantia_head.next; while(nic!=&aquantia_head){if(nic->initialized)nic->irq_count++;nic=nic->next;} }
CAquantia *aquantiaFind() {
  Print("Aquantia: Scanning...\n");
  for(I64 bus=0;bus<8;bus++) for(I64 dev=0;dev<32;dev++) for(I64 fun=0;fun<8;fun++) {
    U16 v=PCIReadU16(bus,dev,fun,0x00),d=PCIReadU16(bus,dev,fun,0x02);
    if(v==AQUANTIA_VENDOR_ID && (d==AQtion_10Gb||d==AQtion_5Gb)) {
      Print("Aquantia: Found PCI %d:%d:%d\n",bus,dev,fun);
      CAquantia *nic=CAlloc(sizeof(CAquantia)); nic->pci_bus=bus;nic->pci_dev=dev;nic->pci_fun=fun;
      nic->irq=PCIReadU8(bus,dev,fun,0x3C); nic->mmio_base=(U8*)(PCIReadU32(bus,dev,fun,0x10)&~0xF);
      U16 cmd=PCIReadU16(bus,dev,fun,0x04);cmd|=0x0007;PCIWriteU16(bus,dev,fun,0x04,cmd);
      QueIns(nic,aquantia_head.prev); aquantia_count++; return nic;
    }
  } Print("Aquantia: Not found.\n"); return NULL;
}
I64 aquantiaSend(CAquantia *nic, U8 *d, I64 l) { if(!nic||!nic->initialized)return -1; nic->tx_packets++; return l; }
U0 aquantiaInit() { Print("\n=== Aquantia AQC Driver ===\n"); CAquantia *nic=aquantiaFind(); if(!nic){Print("Aquantia: No device.\n");return;} aquantiaReset(nic);aquantiaReadMAC(nic);EthSetMac(nic->mac_addr);IntEntrySet(0x20+nic->irq,&aquantiaISR);nic->initialized=TRUE;Print("Aquantia: Initialized!\n\n"); }
U0 aquantiaStatus() { Print("=== Aquantia Status ===\n"); if(aquantia_count==0){Print("No Aquantia NICs.\n");return;} CAquantia *nic=aquantia_head.next; while(nic!=&aquantia_head){Print("PCI %d:%d:%d\n",nic->pci_bus,nic->pci_dev,nic->pci_fun);nic=nic->next;} }