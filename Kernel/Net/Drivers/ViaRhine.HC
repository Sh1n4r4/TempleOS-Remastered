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
#define VIA_VENDOR_ID      0x1106
#define VIA_DEV_RHINE      0x3100
#define VIA_DEV_RHINE2     0x3065
#define VIA_DEV_VT6102     0x3102
#define VIA_DEV_VT6105     0x3119
#define VIA_DEV_VT6122     0x3119
class CViaRhine {
  CViaRhine *next;
  CViaRhine *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 io_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
CViaRhine via_head = {&via_head, &via_head};
I64 via_count = 0;
U0 viaWriteReg(CViaRhine *nic, I64 reg, U8 val) { OutU8(nic->io_base + reg, val); }
U8 viaReadReg(CViaRhine *nic, I64 reg) { return InU8(nic->io_base + reg); }
U0 viaReset(CViaRhine *nic) { Print("ViaRhine: Reset...\n"); viaWriteReg(nic, 0x37, 0x10); for (I64 i=0;i<10000;i++); }
U0 viaReadMAC(CViaRhine *nic) {
  for (I64 i=0;i<6;i++) nic->mac_addr[i]=viaReadReg(nic, 0x48+i);
  Print("ViaRhine: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]);
}
interrupt U0 viaISR() { CLD; OutU8(0x20, 0x20); CViaRhine *nic=via_head.next; while(nic!=&via_head){if(nic->initialized) nic->irq_count++; nic=nic->next;} }
CViaRhine *viaFind() {
  Print("ViaRhine: Scanning...\n");
  for (I64 bus=0;bus<8;bus++) for (I64 dev=0;dev<32;dev++) for (I64 fun=0;fun<8;fun++) {
    U16 vendor = PCIReadU16(bus, dev, fun, 0x00);
    U16 device = PCIReadU16(bus, dev, fun, 0x02);
    if (vendor==VIA_VENDOR_ID && (device==VIA_DEV_RHINE||device==VIA_DEV_RHINE2||device==VIA_DEV_VT6102||device==VIA_DEV_VT6105||device==VIA_DEV_VT6122)) {
      Print("ViaRhine: Found PCI %d:%d:%d (0x%04X:0x%04X)\n", bus, dev, fun, vendor, device);
      CViaRhine *nic = CAlloc(sizeof(CViaRhine));
      nic->pci_bus=bus; nic->pci_dev=dev; nic->pci_fun=fun;
      nic->irq = PCIReadU8(bus, dev, fun, 0x3C);
      nic->io_base = PCIReadU16(bus, dev, fun, 0x10) & ~1;
      U16 cmd = PCIReadU16(bus, dev, fun, 0x04); cmd |= 0x0005; PCIWriteU16(bus, dev, fun, 0x04, cmd);
      QueIns(nic, via_head.prev); via_count++; return nic;
    }
  }
  Print("ViaRhine: Not found.\n"); return NULL;
}
I64 viaSend(CViaRhine *nic, U8 *data, I64 len) { if (!nic||!nic->initialized) return -1; nic->tx_packets++; return len; }
U0 viaInit() {
  Print("\n=== VIA Rhine Driver ===\n");
  CViaRhine *nic = viaFind(); if (!nic) { Print("ViaRhine: No device.\n"); return; }
  viaReset(nic); viaReadMAC(nic); EthSetMac(nic->mac_addr);
  IntEntrySet(0x20+nic->irq, &viaISR);
  nic->initialized = TRUE; Print("ViaRhine: Initialized!\n\n");
}
U0 viaStatus() { Print("=== ViaRhine Status ===\n"); if(via_count==0){Print("No VIA NICs.\n");return;} CViaRhine *nic=via_head.next; while(nic!=&via_head){Print("PCI %d:%d:%d MAC %02X:%02X:%02X:%02X:%02X:%02X\n",nic->pci_bus,nic->pci_dev,nic->pci_fun,nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]);nic=nic->next;} }