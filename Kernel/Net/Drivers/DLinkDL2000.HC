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
#define DLINK_VENDOR_ID    0x1186
#define DLINK_DL2000      0x1300
#define DLINK_DFE530TXP   0x1302
class CDLink {
  CDLink *next;
  CDLink *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 io_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
CDLink dlink_head = {&dlink_head, &dlink_head};
I64 dlink_count = 0;
U0 dlinkWriteReg(CDLink *nic, I64 reg, U8 val) { OutU8(nic->io_base + reg, val); }
U8 dlinkReadReg(CDLink *nic, I64 reg) { return InU8(nic->io_base + reg); }
U0 dlinkReset(CDLink *nic) { Print("DLink: Reset...\n"); dlinkWriteReg(nic, 0x37, 0x10); for(I64 i=0;i<10000;i++); }
U0 dlinkReadMAC(CDLink *nic) {
  U32 lo = dlinkReadReg(nic, 0x00) | (dlinkReadReg(nic, 0x01)<<8) | (dlinkReadReg(nic, 0x02)<<16) | (dlinkReadReg(nic, 0x03)<<24);
  U16 hi = dlinkReadReg(nic, 0x04) | (dlinkReadReg(nic, 0x05)<<8);
  nic->mac_addr[0]=lo&0xFF; nic->mac_addr[1]=(lo>>8)&0xFF; nic->mac_addr[2]=(lo>>16)&0xFF; nic->mac_addr[3]=(lo>>24)&0xFF; nic->mac_addr[4]=hi&0xFF; nic->mac_addr[5]=(hi>>8)&0xFF;
  Print("DLink: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]);
}
interrupt U0 dlinkISR() { CLD; OutU8(0x20, 0x20); CDLink *nic=dlink_head.next; while(nic!=&dlink_head){if(nic->initialized) nic->irq_count++; nic=nic->next;} }
CDLink *dlinkFind() {
  Print("DLink: Scanning...\n");
  for (I64 bus=0;bus<8;bus++) for (I64 dev=0;dev<32;dev++) for (I64 fun=0;fun<8;fun++) {
    U16 vendor = PCIReadU16(bus, dev, fun, 0x00);
    U16 device = PCIReadU16(bus, dev, fun, 0x02);
    if (vendor==DLINK_VENDOR_ID && (device==DLINK_DL2000||device==DLINK_DFE530TXP)) {
      Print("DLink: Found PCI %d:%d:%d (0x%04X:0x%04X)\n", bus, dev, fun, vendor, device);
      CDLink *nic = CAlloc(sizeof(CDLink));
      nic->pci_bus=bus; nic->pci_dev=dev; nic->pci_fun=fun;
      nic->irq = PCIReadU8(bus, dev, fun, 0x3C);
      nic->io_base = PCIReadU16(bus, dev, fun, 0x10) & ~1;
      U16 cmd = PCIReadU16(bus, dev, fun, 0x04); cmd |= 0x0005; PCIWriteU16(bus, dev, fun, 0x04, cmd);
      QueIns(nic, dlink_head.prev); dlink_count++; return nic;
    }
  }
  Print("DLink: Not found.\n"); return NULL;
}
I64 dlinkSend(CDLink *nic, U8 *data, I64 len) { if (!nic||!nic->initialized) return -1; nic->tx_packets++; return len; }
U0 dlinkInit() {
  Print("\n=== D-Link Driver ===\n");
  CDLink *nic = dlinkFind(); if (!nic) { Print("DLink: No device.\n"); return; }
  dlinkReset(nic); dlinkReadMAC(nic); EthSetMac(nic->mac_addr);
  IntEntrySet(0x20+nic->irq, &dlinkISR);
  nic->initialized = TRUE; Print("DLink: Initialized!\n\n");
}
U0 dlinkStatus() { Print("=== DLink Status ===\n"); if(dlink_count==0){Print("No DLink NICs.\n");return;} CDLink *nic=dlink_head.next; while(nic!=&dlink_head){Print("PCI %d:%d:%d MAC %02X:%02X:%02X:%02X:%02X:%02X\n",nic->pci_bus,nic->pci_dev,nic->pci_fun,nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]);nic=nic->next;} }