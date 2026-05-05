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
#define EMULEX_VENDOR_ID   0x10DF
#define EMULEX_LPE11000    0xFC00
#define EMULEX_LPE11500    0xFC10
class CEmulex {
  CEmulex *next;
  CEmulex *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 irq;
  U8 *mmio_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
CEmulex emulex_head = {&emulex_head, &emulex_head};
I64 emulex_count = 0;
U0 emulexReset(CEmulex *nic) { Print("Emulex: Reset...\n"); *(U32*)(nic->mmio_base+0x100)=0x80000000; for(I64 i=0;i<10000;i++); }
U0 emulexReadMAC(CEmulex *nic) { for(I64 i=0;i<6;i++) nic->mac_addr[i]=*(U8*)(nic->mmio_base+0x280+i); Print("Emulex: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]); }
interrupt U0 emulexISR() { CLD; OutU8(0x20,0x20); CEmulex *nic=emulex_head.next; while(nic!=&emulex_head){if(nic->initialized)nic->irq_count++;nic=nic->next;} }
CEmulex *emulexFind() {
  Print("Emulex: Scanning...\n");
  for(I64 bus=0;bus<8;bus++) for(I64 dev=0;dev<32;dev++) for(I64 fun=0;fun<8;fun++) {
    U16 v=PCIReadU16(bus,dev,fun,0x00),d=PCIReadU16(bus,dev,fun,0x02);
    if(v==EMULEX_VENDOR_ID && (d==EMULEX_LPE11000||d==EMULEX_LPE11500)) {
      Print("Emulex: Found PCI %d:%d:%d\n",bus,dev,fun);
      CEmulex *nic=CAlloc(sizeof(CEmulex)); nic->pci_bus=bus;nic->pci_dev=dev;nic->pci_fun=fun;
      nic->irq=PCIReadU8(bus,dev,fun,0x3C); nic->mmio_base=(U8*)(PCIReadU32(bus,dev,fun,0x10)&~0xF);
      U16 cmd=PCIReadU16(bus,dev,fun,0x04);cmd|=0x0007;PCIWriteU16(bus,dev,fun,0x04,cmd);
      QueIns(nic,emulex_head.prev); emulex_count++; return nic;
    }
  } Print("Emulex: Not found.\n"); return NULL;
}
I64 emulexSend(CEmulex *nic, U8 *d, I64 l) { if(!nic||!nic->initialized)return -1; nic->tx_packets++; return l; }
U0 emulexInit() { Print("\n=== Emulex Driver ===\n"); CEmulex *nic=emulexFind(); if(!nic){Print("Emulex: No device.\n");return;} emulexReset(nic);emulexReadMAC(nic);EthSetMac(nic->mac_addr);IntEntrySet(0x20+nic->irq,&emulexISR);nic->initialized=TRUE;Print("Emulex: Initialized!\n\n"); }
U0 emulexStatus() { Print("=== Emulex Status ===\n"); if(emulex_count==0){Print("No Emulex NICs.\n");return;} CEmulex *nic=emulex_head.next; while(nic!=&emulex_head){Print("PCI %d:%d:%d\n",nic->pci_bus,nic->pci_dev,nic->pci_fun);nic=nic->next;} }