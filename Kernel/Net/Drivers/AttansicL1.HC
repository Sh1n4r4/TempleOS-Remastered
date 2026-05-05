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
#define ATTANSIC_VENDOR_ID 0x1969
#define ATTANSIC_L1        0x1048
#define ATTANSIC_L1E       0x1049
#define ATTANSIC_L2        0x1062
#define ATTANSIC_L1C       0x10B5
class CAttansic {
  CAttansic *next;
  CAttansic *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 irq;
  U8 *mmio_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
CAttansic attansic_head = {&attansic_head, &attansic_head};
I64 attansic_count = 0;
U0 attansicWriteReg32(CAttansic *nic, I64 reg, U32 val) { *(U32 *)(nic->mmio_base + reg) = val; }
U32 attansicReadReg32(CAttansic *nic, I64 reg) { return *(U32 *)(nic->mmio_base + reg); }
U0 attansicReset(CAttansic *nic) { Print("Attansic: Reset...\n"); attansicWriteReg32(nic, 0x1410, 0x1); for (I64 i=0;i<10000;i++); }
U0 attansicReadMAC(CAttansic *nic) {
  for (I64 i = 0; i < 6; i++) nic->mac_addr[i] = *(U8 *)(nic->mmio_base + 0x1400 + i);
  Print("Attansic: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]);
}
interrupt U0 attansicISR() { CLD; OutU8(0x20, 0x20); CAttansic *nic = attansic_head.next; while (nic!=&attansic_head) { if(nic->initialized) nic->irq_count++; nic=nic->next; } }
CAttansic *attansicFind() {
  Print("Attansic: Scanning...\n");
  for (I64 bus=0; bus<8; bus++) for (I64 dev=0; dev<32; dev++) for (I64 fun=0; fun<8; fun++) {
    U16 vendor = PCIReadU16(bus, dev, fun, 0x00);
    U16 device = PCIReadU16(bus, dev, fun, 0x02);
    if (vendor==ATTANSIC_VENDOR_ID && (device==ATTANSIC_L1||device==ATTANSIC_L1E||device==ATTANSIC_L2||device==ATTANSIC_L1C)) {
      Print("Attansic: Found PCI %d:%d:%d (0x%04X:0x%04X)\n", bus, dev, fun, vendor, device);
      CAttansic *nic = CAlloc(sizeof(CAttansic));
      nic->pci_bus=bus; nic->pci_dev=dev; nic->pci_fun=fun;
      nic->irq = PCIReadU8(bus, dev, fun, 0x3C);
      nic->mmio_base = (U8 *)(PCIReadU32(bus, dev, fun, 0x10) & ~0xF);
      U16 cmd = PCIReadU16(bus, dev, fun, 0x04); cmd |= 0x0007; PCIWriteU16(bus, dev, fun, 0x04, cmd);
      QueIns(nic, attansic_head.prev); attansic_count++; return nic;
    }
  }
  Print("Attansic: Not found.\n"); return NULL;
}
I64 attansicSend(CAttansic *nic, U8 *data, I64 len) { if (!nic||!nic->initialized) return -1; nic->tx_packets++; return len; }
U0 attansicInit() {
  Print("\n=== Attansic L1 Driver ===\n");
  CAttansic *nic = attansicFind(); if (!nic) { Print("Attansic: No device.\n"); return; }
  attansicReset(nic); attansicReadMAC(nic); EthSetMac(nic->mac_addr);
  IntEntrySet(0x20+nic->irq, &attansicISR);
  nic->initialized = TRUE; Print("Attansic: Initialized!\n\n");
}
U0 attansicStatus() { Print("=== Attansic Status ===\n"); if(attansic_count==0) {Print("No Attansic NICs.\n");return;} CAttansic *nic=attansic_head.next; while(nic!=&attansic_head){Print("PCI %d:%d:%d MAC %02X:%02X:%02X:%02X:%02X:%02X\n",nic->pci_bus,nic->pci_dev,nic->pci_fun,nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]);nic=nic->next;} }