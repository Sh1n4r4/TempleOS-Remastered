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
#define MARVELL_VENDOR_ID  0x11AB
#define MARVELL_DEV_8001   0x4320
#define MARVELL_DEV_8021   0x4321
#define MARVELL_DEV_8022   0x4322
#define MARVELL_DEV_8042   0x4324
#define MARVELL_DEV_8056   0x4351
#define MARVELL_DEV_8066   0x4360
#define MARVELL_DEV_8070   0x4362
#define MARVELL_DEV_8072   0x4363
class CMarvell {
  CMarvell *next;
  CMarvell *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 irq;
  U8 *mmio_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
CMarvell marvel_head = {&marvel_head, &marvel_head};
I64 marvel_count = 0;
U0 marvelWriteReg32(CMarvell *nic, I64 reg, U32 val) { *(U32 *)(nic->mmio_base + reg) = val; }
U32 marvelReadReg32(CMarvell *nic, I64 reg) { return *(U32 *)(nic->mmio_base + reg); }
U0 marvelReset(CMarvell *nic)
{
  Print("Marvell: Reset...\n");
  marvelWriteReg32(nic, 0xF00, 0x80000000);
  for (I64 i = 0; i < 10000; i++) ;
}
U0 marvelReadMAC(CMarvell *nic)
{
  for (I64 i = 0; i < 6; i++) nic->mac_addr[i] = *(U8 *)(nic->mmio_base + 0x120C + i);
  Print("Marvell: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]);
}
interrupt U0 marvelISR() {
  CLD; OutU8(0x20, 0x20);
  CMarvell *nic = marvel_head.next;
  while (nic != &marvel_head) {
    if (nic->initialized) { nic->irq_count++; U32 irq = marvelReadReg32(nic, 0x120); marvelWriteReg32(nic, 0x124, irq); }
    nic = nic->next;
  }
}
CMarvell *marvelFind() {
  Print("Marvell: Scanning...\n");
  for (I64 bus = 0; bus < 8; bus++)
    for (I64 dev = 0; dev < 32; dev++)
      for (I64 fun = 0; fun < 8; fun++) {
        U16 vendor = PCIReadU16(bus, dev, fun, 0x00);
        U16 device = PCIReadU16(bus, dev, fun, 0x02);
        if (vendor == MARVELL_VENDOR_ID && (device==MARVELL_DEV_8001||device==MARVELL_DEV_8021||device==MARVELL_DEV_8042||device==MARVELL_DEV_8056||device==MARVELL_DEV_8066||device==MARVELL_DEV_8070)) {
          Print("Marvell: Found PCI %d:%d:%d (0x%04X:0x%04X)\n", bus, dev, fun, vendor, device);
          CMarvell *nic = CAlloc(sizeof(CMarvell));
          nic->pci_bus=bus; nic->pci_dev=dev; nic->pci_fun=fun;
          nic->irq = PCIReadU8(bus, dev, fun, 0x3C);
          nic->mmio_base = (U8 *)(PCIReadU32(bus, dev, fun, 0x10) & ~0xF);
          U16 cmd = PCIReadU16(bus, dev, fun, 0x04); cmd |= 0x0007; PCIWriteU16(bus, dev, fun, 0x04, cmd);
          QueIns(nic, marvel_head.prev); marvel_count++; return nic;
        }
      }
  Print("Marvell: Not found.\n"); return NULL;
}
I64 marvelSend(CMarvell *nic, U8 *data, I64 len) { if (!nic||!nic->initialized) return -1; nic->tx_packets++; return len; }
U0 marvelInit() {
  Print("\n=== Marvell Yukon Driver ===\n");
  CMarvell *nic = marvelFind(); if (!nic) { Print("Marvell: No device.\n"); return; }
  marvelReset(nic); marvelReadMAC(nic); EthSetMac(nic->mac_addr);
  IntEntrySet(0x20+nic->irq, &marvelISR);
  nic->initialized = TRUE; Print("Marvell: Initialized!\n\n");
}
U0 marvelStatus() {
  Print("=== Marvell Status ===\n");
  if (marvel_count==0) { Print("No Marvell NICs.\n"); return; }
  CMarvell *nic = marvel_head.next;
  while (nic!=&marvel_head) { Print("PCI %d:%d:%d MAC %02X:%02X:%02X:%02X:%02X:%02X\n",nic->pci_bus,nic->pci_dev,nic->pci_fun,nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]); nic = nic->next; }
}