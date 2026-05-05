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
#define CHELSIO_VENDOR_ID  0x1425
#define CHELSIO_T310      0x3000
#define CHELSIO_T320      0x3010
#define CHELSIO_T420      0x3020
class CChelsio {
  CChelsio *next;
  CChelsio *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 irq;
  U8 *mmio_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
CChelsio chelsio_head = {&chelsio_head, &chelsio_head};
I64 chelsio_count = 0;
U0 chelsioReset(CChelsio *nic) { Print("Chelsio: Reset...\n"); *(U32*)(nic->mmio_base+0x100)=0x80000000; for(I64 i=0;i<10000;i++); }
U0 chelsioReadMAC(CChelsio *nic) { for(I64 i=0;i<6;i++) nic->mac_addr[i]=*(U8*)(nic->mmio_base+0x200+i); Print("Chelsio: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]); }
interrupt U0 chelsioISR() { CLD; OutU8(0x20,0x20); CChelsio *nic=chelsio_head.next; while(nic!=&chelsio_head){if(nic->initialized)nic->irq_count++;nic=nic->next;} }
CChelsio *chelsioFind() {
  Print("Chelsio: Scanning...\n");
  for(I64 bus=0;bus<8;bus++) for(I64 dev=0;dev<32;dev++) for(I64 fun=0;fun<8;fun++) {
    U16 v=PCIReadU16(bus,dev,fun,0x00),d=PCIReadU16(bus,dev,fun,0x02);
    if(v==CHELSIO_VENDOR_ID && (d==CHELSIO_T310||d==CHELSIO_T320||d==CHELSIO_T420)) {
      Print("Chelsio: Found PCI %d:%d:%d\n",bus,dev,fun);
      CChelsio *nic=CAlloc(sizeof(CChelsio)); nic->pci_bus=bus;nic->pci_dev=dev;nic->pci_fun=fun;
      nic->irq=PCIReadU8(bus,dev,fun,0x3C); nic->mmio_base=(U8*)(PCIReadU32(bus,dev,fun,0x10)&~0xF);
      U16 cmd=PCIReadU16(bus,dev,fun,0x04);cmd|=0x0007;PCIWriteU16(bus,dev,fun,0x04,cmd);
      QueIns(nic,chelsio_head.prev); chelsio_count++; return nic;
    }
  } Print("Chelsio: Not found.\n"); return NULL;
}
I64 chelsioSend(CChelsio *nic, U8 *d, I64 l) { if(!nic||!nic->initialized)return -1; nic->tx_packets++; return l; }
U0 chelsioInit() { Print("\n=== Chelsio T3 Driver ===\n"); CChelsio *nic=chelsioFind(); if(!nic){Print("Chelsio: No device.\n");return;} chelsioReset(nic);chelsioReadMAC(nic);EthSetMac(nic->mac_addr);IntEntrySet(0x20+nic->irq,&chelsioISR);nic->initialized=TRUE;Print("Chelsio: Initialized!\n\n"); }
U0 chelsioStatus() { Print("=== Chelsio Status ===\n"); if(chelsio_count==0){Print("No Chelsio NICs.\n");return;} CChelsio *nic=chelsio_head.next; while(nic!=&chelsio_head){Print("PCI %d:%d:%d\n",nic->pci_bus,nic->pci_dev,nic->pci_fun);nic=nic->next;} }