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
#define TI_VENDOR_ID       0x104C
#define TI_AR7            0xAC50
class CTiAR7 {
  CTiAR7 *next;
  CTiAR7 *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 irq;
  U8 *mmio_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
CTiAR7 ti_head = {&ti_head, &ti_head};
I64 ti_count = 0;
U0 tiReset(CTiAR7 *nic) { Print("TiAR7: Reset...\n"); *(U32*)(nic->mmio_base+0x100)=0x80000000; for(I64 i=0;i<10000;i++); }
U0 tiReadMAC(CTiAR7 *nic) { for(I64 i=0;i<6;i++) nic->mac_addr[i]=*(U8*)(nic->mmio_base+0x240+i); Print("TiAR7: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]); }
interrupt U0 tiISR() { CLD; OutU8(0x20,0x20); CTiAR7 *nic=ti_head.next; while(nic!=&ti_head){if(nic->initialized)nic->irq_count++;nic=nic->next;} }
CTiAR7 *tiFind() {
  Print("TiAR7: Scanning...\n");
  for(I64 bus=0;bus<8;bus++) for(I64 dev=0;dev<32;dev++) for(I64 fun=0;fun<8;fun++) {
    U16 v=PCIReadU16(bus,dev,fun,0x00),d=PCIReadU16(bus,dev,fun,0x02);
    if(v==TI_VENDOR_ID && d==TI_AR7) {
      Print("TiAR7: Found PCI %d:%d:%d\n",bus,dev,fun);
      CTiAR7 *nic=CAlloc(sizeof(CTiAR7)); nic->pci_bus=bus;nic->pci_dev=dev;nic->pci_fun=fun;
      nic->irq=PCIReadU8(bus,dev,fun,0x3C); nic->mmio_base=(U8*)(PCIReadU32(bus,dev,fun,0x10)&~0xF);
      U16 cmd=PCIReadU16(bus,dev,fun,0x04);cmd|=0x0007;PCIWriteU16(bus,dev,fun,0x04,cmd);
      QueIns(nic,ti_head.prev); ti_count++; return nic;
    }
  } Print("TiAR7: Not found.\n"); return NULL;
}
I64 tiSend(CTiAR7 *nic, U8 *d, I64 l) { if(!nic||!nic->initialized)return -1; nic->tx_packets++; return l; }
U0 tiInit() { Print("\n=== TI AR7 Driver ===\n"); CTiAR7 *nic=tiFind(); if(!nic){Print("TiAR7: No device.\n");return;} tiReset(nic);tiReadMAC(nic);EthSetMac(nic->mac_addr);IntEntrySet(0x20+nic->irq,&tiISR);nic->initialized=TRUE;Print("TiAR7: Initialized!\n\n"); }
U0 tiStatus() { Print("=== TiAR7 Status ===\n"); if(ti_count==0){Print("No TiAR7 NICs.\n");return;} CTiAR7 *nic=ti_head.next; while(nic!=&ti_head){Print("PCI %d:%d:%d\n",nic->pci_bus,nic->pci_dev,nic->pci_fun);nic=nic->next;} }