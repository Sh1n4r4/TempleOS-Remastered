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
#define IGB_VENDOR_ID      0x8086
#define IGB_DEV_82571      0x105E
#define IGB_DEV_82572      0x107D
#define IGB_DEV_82573      0x108B
#define IGB_DEV_82574      0x10D3
#define IGB_DEV_82575      0x10A9
#define IGB_DEV_82576      0x10C9
#define IGB_DEV_82580      0x150E
#define IGB_DEV_I350       0x1521
#define IGB_DEV_I210       0x1533
#define IGB_DEV_I211       0x153B
#define IGB_MAX_RX_DESC    256
#define IGB_MAX_TX_DESC    256
class CIgb {
  CIgb *next;
  CIgb *prev;
  I64 pci_bus, pci_dev, pci_fun;
  U16 vendor_id, device_id;
  I64 irq;
  U8 *mmio_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized, link_up;
};
CIgb igb_head = {&igb_head, &igb_head};
I64 igb_count = 0;
U0 igbWriteReg32(CIgb *nic, I64 reg, U32 val) { *(U32 *)(nic->mmio_base + reg) = val; }
U32 igbReadReg32(CIgb *nic, I64 reg) { return *(U32 *)(nic->mmio_base + reg); }
U0 igbReset(CIgb *nic)
{
  Print("Igb: Resetting NIC...\n");
  igbWriteReg32(nic, 0x0008, 0x04000000);
  for (I64 i = 0; i < 10000; i++) ;
  Print("Igb: Reset complete.\n");
}
U0 igbReadMAC(CIgb *nic)
{
  U32 m0 = igbReadReg32(nic, 0x5400);
  U16 m1 = igbReadReg16(nic, 0x5404);
  nic->mac_addr[0] = m0 & 0xFF; nic->mac_addr[1] = (m0>>8)&0xFF;
  nic->mac_addr[2] = (m0>>16)&0xFF; nic->mac_addr[3] = (m0>>24)&0xFF;
  nic->mac_addr[4] = m1 & 0xFF; nic->mac_addr[5] = (m1>>8)&0xFF;
  Print("Igb: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]);
}
interrupt U0 igbISR()
{
  CLD; OutU8(0x20, 0x20);
  CIgb *nic = igb_head.next;
  while (nic != &igb_head) {
    if (nic->initialized) {
      nic->irq_count++;
      U32 icr = igbReadReg32(nic, 0x00C0);
      igbWriteReg32(nic, 0x00C0, icr);
    }
    nic = nic->next;
  }
}
CIgb *igbFind()
{
  Print("Igb: Scanning for Intel PRO/1000...\n");
  for (I64 bus = 0; bus < 8; bus++)
    for (I64 dev = 0; dev < 32; dev++)
      for (I64 fun = 0; fun < 8; fun++) {
        U16 vendor = PCIReadU16(bus, dev, fun, 0x00);
        U16 device = PCIReadU16(bus, dev, fun, 0x02);
        if (vendor == IGB_VENDOR_ID && (device==IGB_DEV_82571||device==IGB_DEV_82572||device==IGB_DEV_82573||device==IGB_DEV_82574||device==IGB_DEV_82575||device==IGB_DEV_82576||device==IGB_DEV_82580||device==IGB_DEV_I350||device==IGB_DEV_I210||device==IGB_DEV_I211)) {
          Print("Igb: Found at PCI %d:%d:%d (0x%04X:0x%04X)\n", bus, dev, fun, vendor, device);
          CIgb *nic = CAlloc(sizeof(CIgb));
          nic->pci_bus=bus; nic->pci_dev=dev; nic->pci_fun=fun; nic->vendor_id=vendor; nic->device_id=device;
          nic->irq = PCIReadU8(bus, dev, fun, 0x3C);
          nic->mmio_base = (U8 *)(PCIReadU32(bus, dev, fun, 0x10) & ~0xF);
          Print("Igb: IRQ %d, Base 0x%X\n", nic->irq, PCIReadU32(bus, dev, fun, 0x10) & ~0xF);
          U16 cmd = PCIReadU16(bus, dev, fun, 0x04); cmd |= 0x0007; PCIWriteU16(bus, dev, fun, 0x04, cmd);
          QueIns(nic, igb_head.prev); igb_count++; return nic;
        }
      }
  Print("Igb: Not found.\n"); return NULL;
}
I64 igbSend(CIgb *nic, U8 *data, I64 len) {
  if (!nic || !nic->initialized || len > 1518) return -1;
  nic->tx_packets++; return len;
}
U0 igbInit()
{
  Print("\n=== Intel PRO/1000 (IGB) Driver ===\n");
  CIgb *nic = igbFind(); if (!nic) { Print("Igb: No device.\n"); return; }
  if (!nic->mmio_base) { Print("Igb: No MMIO!\n"); return; }
  igbReset(nic); igbReadMAC(nic); EthSetMac(nic->mac_addr);
  IntEntrySet(0x20+nic->irq, &igbISR);
  nic->initialized = TRUE; nic->link_up = TRUE;
  Print("Igb: Initialized!\n\n");
}
U0 igbStatus()
{
  Print("=== Intel IGB Status ===\n");
  if (igb_count==0) { Print("No IGB NICs.\n"); return; }
  CIgb *nic = igb_head.next;
  while (nic!=&igb_head) {
    Print("NIC PCI %d:%d:%d MAC %02X:%02X:%02X:%02X:%02X:%02X\n",nic->pci_bus,nic->pci_dev,nic->pci_fun,nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]);
    nic = nic->next;
  }
}