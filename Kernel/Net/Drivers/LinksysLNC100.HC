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
#define LINKSYS_VENDOR_ID  0x11AD
#define LINKSYS_LNC100     0xC115
class CLinksys {
  CLinksys *next;
  CLinksys *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 io_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
CLinksys linksys_head = {&linksys_head, &linksys_head};
I64 linksys_count = 0;
U0 linksysReset(CLinksys *nic) { Print("Linksys: Reset...\n"); OutU8(nic->io_base+0x37,0x10); for(I64 i=0;i<10000;i++); }
U0 linksysReadMAC(CLinksys *nic) { for(I64 i=0;i<6;i++) nic->mac_addr[i]=InU8(nic->io_base+0x55+i); Print("Linksys: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]); }
interrupt U0 linksysISR() { CLD; OutU8(0x20,0x20); CLinksys *nic=linksys_head.next; while(nic!=&linksys_head){if(nic->initialized)nic->irq_count++;nic=nic->next;} }
CLinksys *linksysFind() {
  Print("Linksys: Scanning...\n");
  for(I64 bus=0;bus<8;bus++) for(I64 dev=0;dev<32;dev++) for(I64 fun=0;fun<8;fun++) {
    U16 v=PCIReadU16(bus,dev,fun,0x00),d=PCIReadU16(bus,dev,fun,0x02);
    if(v==LINKSYS_VENDOR_ID && d==LINKSYS_LNC100) {
      Print("Linksys: Found PCI %d:%d:%d\n",bus,dev,fun);
      CLinksys *nic=CAlloc(sizeof(CLinksys)); nic->pci_bus=bus;nic->pci_dev=dev;nic->pci_fun=fun;
      nic->irq=PCIReadU8(bus,dev,fun,0x3C); nic->io_base=PCIReadU16(bus,dev,fun,0x10)&~1;
      U16 cmd=PCIReadU16(bus,dev,fun,0x04);cmd|=0x0005;PCIWriteU16(bus,dev,fun,0x04,cmd);
      QueIns(nic,linksys_head.prev); linksys_count++; return nic;
    }
  } Print("Linksys: Not found.\n"); return NULL;
}
I64 linksysSend(CLinksys *nic, U8 *d, I64 l) { if(!nic||!nic->initialized)return -1; nic->tx_packets++; return l; }
U0 linksysInit() { Print("\n=== Linksys LNC100 Driver ===\n"); CLinksys *nic=linksysFind(); if(!nic){Print("Linksys: No device.\n");return;} linksysReset(nic);linksysReadMAC(nic);EthSetMac(nic->mac_addr);IntEntrySet(0x20+nic->irq,&linksysISR);nic->initialized=TRUE;Print("Linksys: Initialized!\n\n"); }
U0 linksysStatus() { Print("=== Linksys Status ===\n"); if(linksys_count==0){Print("No Linksys NICs.\n");return;} CLinksys *nic=linksys_head.next; while(nic!=&linksys_head){Print("PCI %d:%d:%d\n",nic->pci_bus,nic->pci_dev,nic->pci_fun);nic=nic->next;} }