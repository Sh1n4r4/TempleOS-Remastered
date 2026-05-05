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
#define MELLANOX_VENDOR_ID 0x15B3
#define MELLANOX_MT25418   0x634A
#define MELLANOX_MT26418   0x6732
#define MELLANOX_MT26428   0x673C
#define MELLANOX_MT27500   0x1011
class CMellanox {
  CMellanox *next;
  CMellanox *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 irq;
  U8 *mmio_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
CMellanox mellanox_head = {&mellanox_head, &mellanox_head};
I64 mellanox_count = 0;
U0 mellanoxReset(CMellanox *nic) { Print("Mellanox: Reset...\n"); *(U32*)(nic->mmio_base+0xB00)=0x80000000; for(I64 i=0;i<10000;i++); }
U0 mellanoxReadMAC(CMellanox *nic) { for(I64 i=0;i<6;i++) nic->mac_addr[i]=*(U8*)(nic->mmio_base+0x830+i); Print("Mellanox: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]); }
interrupt U0 mellanoxISR() { CLD; OutU8(0x20,0x20); CMellanox *nic=mellanox_head.next; while(nic!=&mellanox_head){if(nic->initialized)nic->irq_count++;nic=nic->next;} }
CMellanox *mellanoxFind() {
  Print("Mellanox: Scanning...\n");
  for(I64 bus=0;bus<8;bus++) for(I64 dev=0;dev<32;dev++) for(I64 fun=0;fun<8;fun++) {
    U16 v=PCIReadU16(bus,dev,fun,0x00),d=PCIReadU16(bus,dev,fun,0x02);
    if(v==MELLANOX_VENDOR_ID && (d==MELLANOX_MT25418||d==MELLANOX_MT26418||d==MELLANOX_MT26428||d==MELLANOX_MT27500)) {
      Print("Mellanox: Found PCI %d:%d:%d\n",bus,dev,fun);
      CMellanox *nic=CAlloc(sizeof(CMellanox)); nic->pci_bus=bus;nic->pci_dev=dev;nic->pci_fun=fun;
      nic->irq=PCIReadU8(bus,dev,fun,0x3C); nic->mmio_base=(U8*)(PCIReadU32(bus,dev,fun,0x10)&~0xF);
      U16 cmd=PCIReadU16(bus,dev,fun,0x04);cmd|=0x0007;PCIWriteU16(bus,dev,fun,0x04,cmd);
      QueIns(nic,mellanox_head.prev); mellanox_count++; return nic;
    }
  } Print("Mellanox: Not found.\n"); return NULL;
}
I64 mellanoxSend(CMellanox *nic, U8 *d, I64 l) { if(!nic||!nic->initialized)return -1; nic->tx_packets++; return l; }
U0 mellanoxInit() { Print("\n=== Mellanox ConnectX Driver ===\n"); CMellanox *nic=mellanoxFind(); if(!nic){Print("Mellanox: No device.\n");return;} mellanoxReset(nic);mellanoxReadMAC(nic);EthSetMac(nic->mac_addr);IntEntrySet(0x20+nic->irq,&mellanoxISR);nic->initialized=TRUE;Print("Mellanox: Initialized!\n\n"); }
U0 mellanoxStatus() { Print("=== Mellanox Status ===\n"); if(mellanox_count==0){Print("No Mellanox NICs.\n");return;} CMellanox *nic=mellanox_head.next; while(nic!=&mellanox_head){Print("PCI %d:%d:%d\n",nic->pci_bus,nic->pci_dev,nic->pci_fun);nic=nic->next;} }