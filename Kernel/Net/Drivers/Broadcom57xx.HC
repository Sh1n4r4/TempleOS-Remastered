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
#define BCM57_OLD_VENDOR   0x14E4
#define BCM5700            0x1642
#define BCM5701            0x1644
#define BCM5702            0x1652
#define BCM5703            0x1657
class CBcm57Old {
  CBcm57Old *next;
  CBcm57Old *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 irq;
  U8 *mmio_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
CBcm57Old bcm57old_head = {&bcm57old_head, &bcm57old_head};
I64 bcm57old_count = 0;
U0 bcm57oldReset(CBcm57Old *nic) { Print("BCM57xx-old: Reset...\n"); *(U32*)(nic->mmio_base+0x100)=0x80000000; for(I64 i=0;i<10000;i++); }
U0 bcm57oldReadMAC(CBcm57Old *nic) { for(I64 i=0;i<6;i++) nic->mac_addr[i]=*(U8*)(nic->mmio_base+0x240+i); Print("BCM57xx-old: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]); }
interrupt U0 bcm57oldISR() { CLD; OutU8(0x20,0x20); CBcm57Old *nic=bcm57old_head.next; while(nic!=&bcm57old_head){if(nic->initialized)nic->irq_count++;nic=nic->next;} }
CBcm57Old *bcm57oldFind() {
  Print("BCM57xx-old: Scanning...\n");
  for(I64 bus=0;bus<8;bus++) for(I64 dev=0;dev<32;dev++) for(I64 fun=0;fun<8;fun++) {
    U16 v=PCIReadU16(bus,dev,fun,0x00),d=PCIReadU16(bus,dev,fun,0x02);
    if(v==BCM57_OLD_VENDOR && (d==BCM5700||d==BCM5701||d==BCM5702||d==BCM5703)) {
      Print("BCM57xx-old: Found PCI %d:%d:%d\n",bus,dev,fun);
      CBcm57Old *nic=CAlloc(sizeof(CBcm57Old)); nic->pci_bus=bus;nic->pci_dev=dev;nic->pci_fun=fun;
      nic->irq=PCIReadU8(bus,dev,fun,0x3C); nic->mmio_base=(U8*)(PCIReadU32(bus,dev,fun,0x10)&~0xF);
      U16 cmd=PCIReadU16(bus,dev,fun,0x04);cmd|=0x0007;PCIWriteU16(bus,dev,fun,0x04,cmd);
      QueIns(nic,bcm57old_head.prev); bcm57old_count++; return nic;
    }
  } Print("BCM57xx-old: Not found.\n"); return NULL;
}
I64 bcm57oldSend(CBcm57Old *nic, U8 *d, I64 l) { if(!nic||!nic->initialized)return -1; nic->tx_packets++; return l; }
U0 bcm57oldInit() { Print("\n=== Broadcom 57xx-old Driver ===\n"); CBcm57Old *nic=bcm57oldFind(); if(!nic){Print("BCM57xx-old: No device.\n");return;} bcm57oldReset(nic);bcm57oldReadMAC(nic);EthSetMac(nic->mac_addr);IntEntrySet(0x20+nic->irq,&bcm57oldISR);nic->initialized=TRUE;Print("BCM57xx-old: Initialized!\n\n"); }
U0 bcm57oldStatus() { Print("=== BCM57xx-old Status ===\n"); if(bcm57old_count==0){Print("No BCM57xx-old NICs.\n");return;} CBcm57Old *nic=bcm57old_head.next; while(nic!=&bcm57old_head){Print("PCI %d:%d:%d\n",nic->pci_bus,nic->pci_dev,nic->pci_fun);nic=nic->next;} }