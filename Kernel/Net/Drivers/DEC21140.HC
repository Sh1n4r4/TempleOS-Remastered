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
#define DEC_VENDOR_ID      0x1011
#define DEC_21140         0x0009
#define DEC_21142         0x0012
class CDEC {
  CDEC *next;
  CDEC *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 io_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
CDEC dec_head = {&dec_head, &dec_head};
I64 dec_count = 0;
U0 decReset(CDEC *nic) { Print("DEC: Reset...\n"); OutU8(nic->io_base+0x37,0x10); for(I64 i=0;i<10000;i++); }
U0 decReadMAC(CDEC *nic) { for(I64 i=0;i<6;i++) nic->mac_addr[i]=InU8(nic->io_base+0x58+i); Print("DEC: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]); }
interrupt U0 decISR() { CLD; OutU8(0x20,0x20); CDEC *nic=dec_head.next; while(nic!=&dec_head){if(nic->initialized)nic->irq_count++;nic=nic->next;} }
CDEC *decFind() {
  Print("DEC: Scanning...\n");
  for(I64 bus=0;bus<8;bus++) for(I64 dev=0;dev<32;dev++) for(I64 fun=0;fun<8;fun++) {
    U16 v=PCIReadU16(bus,dev,fun,0x00),d=PCIReadU16(bus,dev,fun,0x02);
    if(v==DEC_VENDOR_ID && (d==DEC_21140||d==DEC_21142)) {
      Print("DEC: Found PCI %d:%d:%d\n",bus,dev,fun);
      CDEC *nic=CAlloc(sizeof(CDEC)); nic->pci_bus=bus;nic->pci_dev=dev;nic->pci_fun=fun;
      nic->irq=PCIReadU8(bus,dev,fun,0x3C); nic->io_base=PCIReadU16(bus,dev,fun,0x10)&~1;
      U16 cmd=PCIReadU16(bus,dev,fun,0x04);cmd|=0x0005;PCIWriteU16(bus,dev,fun,0x04,cmd);
      QueIns(nic,dec_head.prev); dec_count++; return nic;
    }
  } Print("DEC: Not found.\n"); return NULL;
}
I64 decSend(CDEC *nic, U8 *d, I64 l) { if(!nic||!nic->initialized)return -1; nic->tx_packets++; return l; }
U0 decInit() { Print("\n=== DEC 21140 Driver ===\n"); CDEC *nic=decFind(); if(!nic){Print("DEC: No device.\n");return;} decReset(nic);decReadMAC(nic);EthSetMac(nic->mac_addr);IntEntrySet(0x20+nic->irq,&decISR);nic->initialized=TRUE;Print("DEC: Initialized!\n\n"); }
U0 decStatus() { Print("=== DEC Status ===\n"); if(dec_count==0){Print("No DEC NICs.\n");return;} CDEC *nic=dec_head.next; while(nic!=&dec_head){Print("PCI %d:%d:%d\n",nic->pci_bus,nic->pci_dev,nic->pci_fun);nic=nic->next;} }