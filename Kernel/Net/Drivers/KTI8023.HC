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
#define KTI_VENDOR_ID      0x8E2E
#define KTI_8023          0x2800
class CKti {
  CKti *next;
  CKti *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 io_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
CKti kti_head = {&kti_head, &kti_head};
I64 kti_count = 0;
U0 ktiReset(CKti *nic) { Print("KTI: Reset...\n"); OutU8(nic->io_base+0x37,0x10); for(I64 i=0;i<10000;i++); }
U0 ktiReadMAC(CKti *nic) { for(I64 i=0;i<6;i++) nic->mac_addr[i]=InU8(nic->io_base+0x55+i); Print("KTI: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]); }
interrupt U0 ktiISR() { CLD; OutU8(0x20,0x20); CKti *nic=kti_head.next; while(nic!=&kti_head){if(nic->initialized)nic->irq_count++;nic=nic->next;} }
CKti *ktiFind() {
  Print("KTI: Scanning...\n");
  for(I64 bus=0;bus<8;bus++) for(I64 dev=0;dev<32;dev++) for(I64 fun=0;fun<8;fun++) {
    U16 v=PCIReadU16(bus,dev,fun,0x00),d=PCIReadU16(bus,dev,fun,0x02);
    if(v==KTI_VENDOR_ID && d==KTI_8023) {
      Print("KTI: Found PCI %d:%d:%d\n",bus,dev,fun);
      CKti *nic=CAlloc(sizeof(CKti)); nic->pci_bus=bus;nic->pci_dev=dev;nic->pci_fun=fun;
      nic->irq=PCIReadU8(bus,dev,fun,0x3C); nic->io_base=PCIReadU16(bus,dev,fun,0x10)&~1;
      U16 cmd=PCIReadU16(bus,dev,fun,0x04);cmd|=0x0005;PCIWriteU16(bus,dev,fun,0x04,cmd);
      QueIns(nic,kti_head.prev); kti_count++; return nic;
    }
  } Print("KTI: Not found.\n"); return NULL;
}
I64 ktiSend(CKti *nic, U8 *d, I64 l) { if(!nic||!nic->initialized)return -1; nic->tx_packets++; return l; }
U0 ktiInit() { Print("\n=== KTI 8023 Driver ===\n"); CKti *nic=ktiFind(); if(!nic){Print("KTI: No device.\n");return;} ktiReset(nic);ktiReadMAC(nic);EthSetMac(nic->mac_addr);IntEntrySet(0x20+nic->irq,&ktiISR);nic->initialized=TRUE;Print("KTI: Initialized!\n\n"); }
U0 ktiStatus() { Print("=== KTI Status ===\n"); if(kti_count==0){Print("No KTI NICs.\n");return;} CKti *nic=kti_head.next; while(nic!=&kti_head){Print("PCI %d:%d:%d\n",nic->pci_bus,nic->pci_dev,nic->pci_fun);nic=nic->next;} }