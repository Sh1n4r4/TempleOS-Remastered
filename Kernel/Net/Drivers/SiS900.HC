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
#define SIS_VENDOR_ID      0x1039
#define SIS_DEV_900        0x0900
#define SIS_DEV_7016       0x7016
#define SIS_DEV_190        0x0190
#define SIS_DEV_191        0x0191
class CSiS900 {
  CSiS900 *next;
  CSiS900 *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 io_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
CSiS900 sis_head = {&sis_head, &sis_head};
I64 sis_count = 0;
U0 sisWriteReg(CSiS900 *nic, I64 reg, U16 val) { OutU16(nic->io_base + reg, val); }
U16 sisReadReg(CSiS900 *nic, I64 reg) { return InU16(nic->io_base + reg); }
U0 sisReset(CSiS900 *nic) { Print("SiS900: Reset...\n"); sisWriteReg(nic, 0x37, 0x10); for (I64 i=0;i<10000;i++); }
U0 sisReadMAC(CSiS900 *nic) {
  for (I64 i=0;i<6;i++) nic->mac_addr[i] = InU8(nic->io_base + 0x60 + i);
  Print("SiS900: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]);
}
interrupt U0 sisISR() { CLD; OutU8(0x20, 0x20); CSiS900 *nic=sis_head.next; while(nic!=&sis_head){if(nic->initialized) nic->irq_count++; nic=nic->next;} }
CSiS900 *sisFind() {
  Print("SiS900: Scanning...\n");
  for (I64 bus=0;bus<8;bus++) for (I64 dev=0;dev<32;dev++) for (I64 fun=0;fun<8;fun++) {
    U16 vendor = PCIReadU16(bus, dev, fun, 0x00);
    U16 device = PCIReadU16(bus, dev, fun, 0x02);
    if (vendor==SIS_VENDOR_ID && (device==SIS_DEV_900||device==SIS_DEV_7016||device==SIS_DEV_190||device==SIS_DEV_191)) {
      Print("SiS900: Found PCI %d:%d:%d (0x%04X:0x%04X)\n", bus, dev, fun, vendor, device);
      CSiS900 *nic = CAlloc(sizeof(CSiS900));
      nic->pci_bus=bus; nic->pci_dev=dev; nic->pci_fun=fun;
      nic->irq = PCIReadU8(bus, dev, fun, 0x3C);
      nic->io_base = PCIReadU16(bus, dev, fun, 0x10) & ~1;
      U16 cmd = PCIReadU16(bus, dev, fun, 0x04); cmd |= 0x0005; PCIWriteU16(bus, dev, fun, 0x04, cmd);
      QueIns(nic, sis_head.prev); sis_count++; return nic;
    }
  }
  Print("SiS900: Not found.\n"); return NULL;
}
I64 sisSend(CSiS900 *nic, U8 *data, I64 len) { if (!nic||!nic->initialized) return -1; nic->tx_packets++; return len; }
U0 sisInit() {
  Print("\n=== SiS900 Driver ===\n");
  CSiS900 *nic = sisFind(); if (!nic) { Print("SiS900: No device.\n"); return; }
  sisReset(nic); sisReadMAC(nic); EthSetMac(nic->mac_addr);
  IntEntrySet(0x20+nic->irq, &sisISR);
  nic->initialized = TRUE; Print("SiS900: Initialized!\n\n");
}
U0 sisStatus() { Print("=== SiS900 Status ===\n"); if(sis_count==0){Print("No SiS NICs.\n");return;} CSiS900 *nic=sis_head.next; while(nic!=&sis_head){Print("PCI %d:%d:%d MAC %02X:%02X:%02X:%02X:%02X:%02X\n",nic->pci_bus,nic->pci_dev,nic->pci_fun,nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]);nic=nic->next;} }