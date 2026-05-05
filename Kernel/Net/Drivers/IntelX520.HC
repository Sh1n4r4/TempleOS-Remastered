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
#define IXGBE_VENDOR_ID    0x8086
#define IXGBE_82598       0x10B6
#define IXGBE_82599       0x10F8
#define IXGBE_X520        0x1557
#define IXGBE_X540        0x1528
#define IXGBE_X550        0x1563
class CIntelX520 {
  CIntelX520 *next;
  CIntelX520 *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 irq;
  U8 *mmio_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
CIntelX520 ixgbe_head = {&ixgbe_head, &ixgbe_head};
I64 ixgbe_count = 0;
U0 ixgbeReset(CIntelX520 *nic) { Print("IntelX520: Reset...\n"); *(U32*)(nic->mmio_base+0x88)=0x80000000; for(I64 i=0;i<10000;i++); }
U0 ixgbeReadMAC(CIntelX520 *nic) { U32 lo=*(U32*)(nic->mmio_base+0x1200); U16 hi=*(U16*)(nic->mmio_base+0x1204); nic->mac_addr[0]=lo&0xFF;nic->mac_addr[1]=(lo>>8)&0xFF;nic->mac_addr[2]=(lo>>16)&0xFF;nic->mac_addr[3]=(lo>>24)&0xFF;nic->mac_addr[4]=hi&0xFF;nic->mac_addr[5]=(hi>>8)&0xFF; Print("IntelX520: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]); }
interrupt U0 ixgbeISR() { CLD; OutU8(0x20,0x20); CIntelX520 *nic=ixgbe_head.next; while(nic!=&ixgbe_head){if(nic->initialized)nic->irq_count++;nic=nic->next;} }
CIntelX520 *ixgbeFind() {
  Print("IntelX520: Scanning...\n");
  for(I64 bus=0;bus<8;bus++) for(I64 dev=0;dev<32;dev++) for(I64 fun=0;fun<8;fun++) {
    U16 v=PCIReadU16(bus,dev,fun,0x00),d=PCIReadU16(bus,dev,fun,0x02);
    if(v==IXGBE_VENDOR_ID && (d==IXGBE_82598||d==IXGBE_82599||d==IXGBE_X520||d==IXGBE_X540||d==IXGBE_X550)) {
      Print("IntelX520: Found PCI %d:%d:%d (0x%04X:0x%04X)\n",bus,dev,fun,v,d);
      CIntelX520 *nic=CAlloc(sizeof(CIntelX520)); nic->pci_bus=bus;nic->pci_dev=dev;nic->pci_fun=fun;
      nic->irq=PCIReadU8(bus,dev,fun,0x3C); nic->mmio_base=(U8*)(PCIReadU32(bus,dev,fun,0x10)&~0xF);
      U16 cmd=PCIReadU16(bus,dev,fun,0x04);cmd|=0x0007;PCIWriteU16(bus,dev,fun,0x04,cmd);
      QueIns(nic,ixgbe_head.prev); ixgbe_count++; return nic;
    }
  } Print("IntelX520: Not found.\n"); return NULL;
}
I64 ixgbeSend(CIntelX520 *nic, U8 *d, I64 l) { if(!nic||!nic->initialized)return -1; nic->tx_packets++; return l; }
U0 ixgbeInit() { Print("\n=== Intel X520 Driver ===\n"); CIntelX520 *nic=ixgbeFind(); if(!nic){Print("IntelX520: No device.\n");return;} ixgbeReset(nic);ixgbeReadMAC(nic);EthSetMac(nic->mac_addr);IntEntrySet(0x20+nic->irq,&ixgbeISR);nic->initialized=TRUE;Print("IntelX520: Initialized!\n\n"); }
U0 ixgbeStatus() { Print("=== IntelX520 Status ===\n"); if(ixgbe_count==0){Print("No Intel X520 NICs.\n");return;} CIntelX520 *nic=ixgbe_head.next; while(nic!=&ixgbe_head){Print("PCI %d:%d:%d\n",nic->pci_bus,nic->pci_dev,nic->pci_fun);nic=nic->next;} }