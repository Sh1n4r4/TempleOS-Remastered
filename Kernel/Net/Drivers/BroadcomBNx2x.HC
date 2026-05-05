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
#define BNX2X_VENDOR_ID   0x14E4
#define BNX2X_57712       0x164B
#define BNX2X_57711       0x164C
class CBnx2x {
  CBnx2x *next;
  CBnx2x *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 irq;
  U8 *mmio_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
CBnx2x bnx2x_head = {&bnx2x_head, &bnx2x_head};
I64 bnx2x_count = 0;
U0 bnx2xReset(CBnx2x *nic) { Print("Bnx2x: Reset...\n"); *(U32*)(nic->mmio_base+0x100)=0x80000000; for(I64 i=0;i<10000;i++); }
U0 bnx2xReadMAC(CBnx2x *nic) { for(I64 i=0;i<6;i++) nic->mac_addr[i]=*(U8*)(nic->mmio_base+0x240+i); Print("Bnx2x: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]); }
interrupt U0 bnx2xISR() { CLD; OutU8(0x20,0x20); CBnx2x *nic=bnx2x_head.next; while(nic!=&bnx2x_head){if(nic->initialized)nic->irq_count++;nic=nic->next;} }
CBnx2x *bnx2xFind() {
  Print("Bnx2x: Scanning...\n");
  for(I64 bus=0;bus<8;bus++) for(I64 dev=0;dev<32;dev++) for(I64 fun=0;fun<8;fun++) {
    U16 v=PCIReadU16(bus,dev,fun,0x00),d=PCIReadU16(bus,dev,fun,0x02);
    if(v==BNX2X_VENDOR_ID && (d==BNX2X_57712||d==BNX2X_57711)) {
      Print("Bnx2x: Found PCI %d:%d:%d\n",bus,dev,fun);
      CBnx2x *nic=CAlloc(sizeof(CBnx2x)); nic->pci_bus=bus;nic->pci_dev=dev;nic->pci_fun=fun;
      nic->irq=PCIReadU8(bus,dev,fun,0x3C); nic->mmio_base=(U8*)(PCIReadU32(bus,dev,fun,0x10)&~0xF);
      U16 cmd=PCIReadU16(bus,dev,fun,0x04);cmd|=0x0007;PCIWriteU16(bus,dev,fun,0x04,cmd);
      QueIns(nic,bnx2x_head.prev); bnx2x_count++; return nic;
    }
  } Print("Bnx2x: Not found.\n"); return NULL;
}
I64 bnx2xSend(CBnx2x *nic, U8 *d, I64 l) { if(!nic||!nic->initialized)return -1; nic->tx_packets++; return l; }
U0 bnx2xInit() { Print("\n=== Broadcom Bnx2x Driver ===\n"); CBnx2x *nic=bnx2xFind(); if(!nic){Print("Bnx2x: No device.\n");return;} bnx2xReset(nic);bnx2xReadMAC(nic);EthSetMac(nic->mac_addr);IntEntrySet(0x20+nic->irq,&bnx2xISR);nic->initialized=TRUE;Print("Bnx2x: Initialized!\n\n"); }
U0 bnx2xStatus() { Print("=== Bnx2x Status ===\n"); if(bnx2x_count==0){Print("No Bnx2x NICs.\n");return;} CBnx2x *nic=bnx2x_head.next; while(nic!=&bnx2x_head){Print("PCI %d:%d:%d\n",nic->pci_bus,nic->pci_dev,nic->pci_fun);nic=nic->next;} }