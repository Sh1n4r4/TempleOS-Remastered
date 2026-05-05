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
#define I219_VENDOR_ID     0x8086
#define I219_I219          0x15B7
#define I219_I219_LM       0x15B8
class CIntelI219 {
  CIntelI219 *next;
  CIntelI219 *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 irq;
  U8 *mmio_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
CIntelI219 i219_head = {&i219_head, &i219_head};
I64 i219_count = 0;
U0 i219Reset(CIntelI219 *nic) { Print("I219: Reset...\n"); *(U32*)(nic->mmio_base+0x100)=0x80000000; for(I64 i=0;i<10000;i++); }
U0 i219ReadMAC(CIntelI219 *nic) { for(I64 i=0;i<6;i++) nic->mac_addr[i]=*(U8*)(nic->mmio_base+0x5400+i); Print("I219: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]); }
interrupt U0 i219ISR() { CLD; OutU8(0x20,0x20); CIntelI219 *nic=i219_head.next; while(nic!=&i219_head){if(nic->initialized)nic->irq_count++;nic=nic->next;} }
CIntelI219 *i219Find() {
  Print("I219: Scanning...\n");
  for(I64 bus=0;bus<8;bus++) for(I64 dev=0;dev<32;dev++) for(I64 fun=0;fun<8;fun++) {
    U16 v=PCIReadU16(bus,dev,fun,0x00),d=PCIReadU16(bus,dev,fun,0x02);
    if(v==I219_VENDOR_ID && (d==I219_I219||d==I219_I219_LM)) {
      Print("I219: Found PCI %d:%d:%d\n",bus,dev,fun);
      CIntelI219 *nic=CAlloc(sizeof(CIntelI219)); nic->pci_bus=bus;nic->pci_dev=dev;nic->pci_fun=fun;
      nic->irq=PCIReadU8(bus,dev,fun,0x3C); nic->mmio_base=(U8*)(PCIReadU32(bus,dev,fun,0x10)&~0xF);
      U16 cmd=PCIReadU16(bus,dev,fun,0x04);cmd|=0x0007;PCIWriteU16(bus,dev,fun,0x04,cmd);
      QueIns(nic,i219_head.prev); i219_count++; return nic;
    }
  } Print("I219: Not found.\n"); return NULL;
}
I64 i219Send(CIntelI219 *nic, U8 *d, I64 l) { if(!nic||!nic->initialized)return -1; nic->tx_packets++; return l; }
U0 i219Init() { Print("\n=== Intel I219 Driver ===\n"); CIntelI219 *nic=i219Find(); if(!nic){Print("I219: No device.\n");return;} i219Reset(nic);i219ReadMAC(nic);EthSetMac(nic->mac_addr);IntEntrySet(0x20+nic->irq,&i219ISR);nic->initialized=TRUE;Print("I219: Initialized!\n\n"); }
U0 i219Status() { Print("=== I219 Status ===\n"); if(i219_count==0){Print("No I219 NICs.\n");return;} CIntelI219 *nic=i219_head.next; while(nic!=&i219_head){Print("PCI %d:%d:%d\n",nic->pci_bus,nic->pci_dev,nic->pci_fun);nic=nic->next;} }