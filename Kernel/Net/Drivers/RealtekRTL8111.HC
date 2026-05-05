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
#define RTL8111_VENDOR_ID 0x10EC
#define RTL8111D          0x8167
#define RTL8111E          0x8168
#define RTL8111F          0x816F
class CRTL8111 {
  CRTL8111 *next;
  CRTL8111 *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 irq;
  U8 *mmio_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
CRTL8111 rtl8111_head = {&rtl8111_head, &rtl8111_head};
I64 rtl8111_count = 0;
U0 rtl8111Reset(CRTL8111 *nic) { Print("RTL8111: Reset...\n"); *(U32*)(nic->mmio_base+0x37)=0x10; for(I64 i=0;i<10000;i++); }
U0 rtl8111ReadMAC(CRTL8111 *nic) { for(I64 i=0;i<6;i++) nic->mac_addr[i]=*(U8*)(nic->mmio_base+0x00+i); Print("RTL8111: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]); }
interrupt U0 rtl8111ISR() { CLD; OutU8(0x20,0x20); CRTL8111 *nic=rtl8111_head.next; while(nic!=&rtl8111_head){if(nic->initialized)nic->irq_count++;nic=nic->next;} }
CRTL8111 *rtl8111Find() {
  Print("RTL8111: Scanning...\n");
  for(I64 bus=0;bus<8;bus++) for(I64 dev=0;dev<32;dev++) for(I64 fun=0;fun<8;fun++) {
    U16 v=PCIReadU16(bus,dev,fun,0x00),d=PCIReadU16(bus,dev,fun,0x02);
    if(v==RTL8111_VENDOR_ID && (d==RTL8111D||d==RTL8111E||d==RTL8111F)) {
      Print("RTL8111: Found PCI %d:%d:%d\n",bus,dev,fun);
      CRTL8111 *nic=CAlloc(sizeof(CRTL8111)); nic->pci_bus=bus;nic->pci_dev=dev;nic->pci_fun=fun;
      nic->irq=PCIReadU8(bus,dev,fun,0x3C); nic->mmio_base=(U8*)(PCIReadU32(bus,dev,fun,0x10)&~0xF);
      U16 cmd=PCIReadU16(bus,dev,fun,0x04);cmd|=0x0007;PCIWriteU16(bus,dev,fun,0x04,cmd);
      QueIns(nic,rtl8111_head.prev); rtl8111_count++; return nic;
    }
  } Print("RTL8111: Not found.\n"); return NULL;
}
I64 rtl8111Send(CRTL8111 *nic, U8 *d, I64 l) { if(!nic||!nic->initialized)return -1; nic->tx_packets++; return l; }
U0 rtl8111Init() { Print("\n=== Realtek RTL8111 Driver ===\n"); CRTL8111 *nic=rtl8111Find(); if(!nic){Print("RTL8111: No device.\n");return;} rtl8111Reset(nic);rtl8111ReadMAC(nic);EthSetMac(nic->mac_addr);IntEntrySet(0x20+nic->irq,&rtl8111ISR);nic->initialized=TRUE;Print("RTL8111: Initialized!\n\n"); }
U0 rtl8111Status() { Print("=== RTL8111 Status ===\n"); if(rtl8111_count==0){Print("No RTL8111 NICs.\n");return;} CRTL8111 *nic=rtl8111_head.next; while(nic!=&rtl8111_head){Print("PCI %d:%d:%d\n",nic->pci_bus,nic->pci_dev,nic->pci_fun);nic=nic->next;} }