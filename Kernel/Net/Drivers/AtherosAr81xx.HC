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
#define ATK_VENDOR_ID      0x1969
#define ATK_DEV_AR8121     0x1083
#define ATK_DEV_AR8113     0x1066
#define ATK_DEV_AR8114     0x1067
#define ATK_DEV_AR8131     0x1063
#define ATK_DEV_AR8132     0x1062
#define ATK_DEV_AR8151     0x1073
#define ATK_DEV_AR8152     0x1083
#define ATK_DEV_AR8161     0x1091
#define ATK_DEV_AR8162     0x1090
class CAtheros {
  CAtheros *next;
  CAtheros *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 irq;
  U8 *mmio_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
CAtheros athr_head = {&athr_head, &athr_head};
I64 athr_count = 0;
U0 athrWriteReg32(CAtheros *nic, I64 reg, U32 val) { *(U32 *)(nic->mmio_base + reg) = val; }
U32 athrReadReg32(CAtheros *nic, I64 reg) { return *(U32 *)(nic->mmio_base + reg); }
U0 athrReset(CAtheros *nic) {
  Print("Atheros: Reset...\n");
  athrWriteReg32(nic, 0x100, 0x1); for (I64 i = 0; i < 10000; i++) ;
}
U0 athrReadMAC(CAtheros *nic) {
  for (I64 i = 0; i < 6; i++) nic->mac_addr[i] = *(U8 *)(nic->mmio_base + 0x240 + i);
  Print("Atheros: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]);
}
interrupt U0 athrISR() {
  CLD; OutU8(0x20, 0x20);
  CAtheros *nic = athr_head.next;
  while (nic != &athr_head) {
    if (nic->initialized) { nic->irq_count++; }
    nic = nic->next;
  }
}
CAtheros *athrFind() {
  Print("Atheros: Scanning...\n");
  for (I64 bus = 0; bus < 8; bus++)
    for (I64 dev = 0; dev < 32; dev++)
      for (I64 fun = 0; fun < 8; fun++) {
        U16 vendor = PCIReadU16(bus, dev, fun, 0x00);
        U16 device = PCIReadU16(bus, dev, fun, 0x02);
        if (vendor == ATK_VENDOR_ID && (device==ATK_DEV_AR8121||device==ATK_DEV_AR8113||device==ATK_DEV_AR8114||device==ATK_DEV_AR8131||device==ATK_DEV_AR8132||device==ATK_DEV_AR8151||device==ATK_DEV_AR8152||device==ATK_DEV_AR8161||device==ATK_DEV_AR8162)) {
          Print("Atheros: Found PCI %d:%d:%d (0x%04X:0x%04X)\n", bus, dev, fun, vendor, device);
          CAtheros *nic = CAlloc(sizeof(CAtheros));
          nic->pci_bus=bus; nic->pci_dev=dev; nic->pci_fun=fun;
          nic->irq = PCIReadU8(bus, dev, fun, 0x3C);
          nic->mmio_base = (U8 *)(PCIReadU32(bus, dev, fun, 0x10) & ~0xF);
          U16 cmd = PCIReadU16(bus, dev, fun, 0x04); cmd |= 0x0007; PCIWriteU16(bus, dev, fun, 0x04, cmd);
          QueIns(nic, athr_head.prev); athr_count++; return nic;
        }
      }
  Print("Atheros: Not found.\n"); return NULL;
}
I64 athrSend(CAtheros *nic, U8 *data, I64 len) { if (!nic||!nic->initialized) return -1; nic->tx_packets++; return len; }
U0 athrInit() {
  Print("\n=== Atheros AR81xx Driver ===\n");
  CAtheros *nic = athrFind(); if (!nic) { Print("Atheros: No device.\n"); return; }
  athrReset(nic); athrReadMAC(nic); EthSetMac(nic->mac_addr);
  IntEntrySet(0x20+nic->irq, &athrISR);
  nic->initialized = TRUE; Print("Atheros: Initialized!\n\n");
}
U0 athrStatus() {
  Print("=== Atheros Status ===\n");
  if (athr_count==0) { Print("No Atheros NICs.\n"); return; }
  CAtheros *nic = athr_head.next;
  while (nic!=&athr_head) { Print("PCI %d:%d:%d MAC %02X:%02X:%02X:%02X:%02X:%02X\n",nic->pci_bus,nic->pci_dev,nic->pci_fun,nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]); nic = nic->next; }
}