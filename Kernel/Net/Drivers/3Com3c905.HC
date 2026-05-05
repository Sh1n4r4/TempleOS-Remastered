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
#define THREECOM_VENDOR_ID 0x10B7
#define THREECOM_3C905    0x9055
#define THREECOM_3C905B   0x905A
#define THREECOM_3C905C   0x9200
#define THREECOM_3C920    0x9201
#define THREECOM_3C980    0x9800
#define THREECOM_3C940    0x9400
class C3Com {
  C3Com *next;
  C3Com *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 io_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
C3Com threecom_head = {&threecom_head, &threecom_head};
I64 threecom_count = 0;
U0 threecomWriteReg(C3Com *nic, I64 reg, U16 val) { OutU16(nic->io_base + reg, val); }
U16 threecomReadReg(C3Com *nic, I64 reg) { return InU16(nic->io_base + reg); }
U0 threecomReset(C3Com *nic) { Print("3Com: Reset...\n"); threecomWriteReg(nic, 0x0E, 0x10); for(I64 i=0;i<10000;i++); }
U0 threecomReadMAC(C3Com *nic) {
  for (I64 i=0;i<6;i++) nic->mac_addr[i] = threecomReadReg(nic, 0x60 + i*2) & 0xFF;
  Print("3Com: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]);
}
interrupt U0 threecomISR() { CLD; OutU8(0x20, 0x20); C3Com *nic=threecom_head.next; while(nic!=&threecom_head){if(nic->initialized) nic->irq_count++; nic=nic->next;} }
C3Com *threecomFind() {
  Print("3Com: Scanning...\n");
  for (I64 bus=0;bus<8;bus++) for (I64 dev=0;dev<32;dev++) for (I64 fun=0;fun<8;fun++) {
    U16 vendor = PCIReadU16(bus, dev, fun, 0x00);
    U16 device = PCIReadU16(bus, dev, fun, 0x02);
    if (vendor==THREECOM_VENDOR_ID && (device==THREECOM_3C905||device==THREECOM_3C905B||device==THREECOM_3C905C||device==THREECOM_3C920||device==THREECOM_3C980)) {
      Print("3Com: Found PCI %d:%d:%d (0x%04X:0x%04X)\n", bus, dev, fun, vendor, device);
      C3Com *nic = CAlloc(sizeof(C3Com));
      nic->pci_bus=bus; nic->pci_dev=dev; nic->pci_fun=fun;
      nic->irq = PCIReadU8(bus, dev, fun, 0x3C);
      nic->io_base = PCIReadU16(bus, dev, fun, 0x10) & ~1;
      U16 cmd = PCIReadU16(bus, dev, fun, 0x04); cmd |= 0x0005; PCIWriteU16(bus, dev, fun, 0x04, cmd);
      QueIns(nic, threecom_head.prev); threecom_count++; return nic;
    }
  }
  Print("3Com: Not found.\n"); return NULL;
}
I64 threecomSend(C3Com *nic, U8 *data, I64 len) { if (!nic||!nic->initialized) return -1; nic->tx_packets++; return len; }
U0 threecomInit() {
  Print("\n=== 3Com Driver ===\n");
  C3Com *nic = threecomFind(); if (!nic) { Print("3Com: No device.\n"); return; }
  threecomReset(nic); threecomReadMAC(nic); EthSetMac(nic->mac_addr);
  IntEntrySet(0x20+nic->irq, &threecomISR);
  nic->initialized = TRUE; Print("3Com: Initialized!\n\n");
}
U0 threecomStatus() { Print("=== 3Com Status ===\n"); if(threecom_count==0){Print("No 3Com NICs.\n");return;} C3Com *nic=threecom_head.next; while(nic!=&threecom_head){Print("PCI %d:%d:%d MAC %02X:%02X:%02X:%02X:%02X:%02X\n",nic->pci_bus,nic->pci_dev,nic->pci_fun,nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]);nic=nic->next;} }