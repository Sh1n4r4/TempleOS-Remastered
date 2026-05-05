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
#define I100_VENDOR_ID     0x8086
#define I100_DEV_82559     0x1030
#define I100_DEV_82550     0x1031
#define I100_DEV_82551     0x1032
#define I100_DEV_82562     0x1033
class CIntelPro100 {
  CIntelPro100 *next;
  CIntelPro100 *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 io_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
CIntelPro100 i100_head = {&i100_head, &i100_head};
I64 i100_count = 0;
U0 i100WriteReg(CIntelPro100 *nic, I64 reg, U32 val) { OutU32(nic->io_base + reg, val); }
U32 i100ReadReg(CIntelPro100 *nic, I64 reg) { return InU32(nic->io_base + reg); }
U0 i100Reset(CIntelPro100 *nic) { Print("IntelPro100: Reset...\n"); i100WriteReg(nic, 0x00, 0x80000000); for(I64 i=0;i<10000;i++); }
U0 i100ReadMAC(CIntelPro100 *nic) {
  U32 lo = i100ReadReg(nic, 0x20); U32 hi = i100ReadReg(nic, 0x24);
  nic->mac_addr[0]=lo&0xFF; nic->mac_addr[1]=(lo>>8)&0xFF; nic->mac_addr[2]=(lo>>16)&0xFF; nic->mac_addr[3]=(lo>>24)&0xFF;
  nic->mac_addr[4]=hi&0xFF; nic->mac_addr[5]=(hi>>8)&0xFF;
  Print("IntelPro100: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]);
}
interrupt U0 i100ISR() { CLD; OutU8(0x20, 0x20); CIntelPro100 *nic=i100_head.next; while(nic!=&i100_head){if(nic->initialized) nic->irq_count++; nic=nic->next;} }
CIntelPro100 *i100Find() {
  Print("IntelPro100: Scanning...\n");
  for (I64 bus=0;bus<8;bus++) for (I64 dev=0;dev<32;dev++) for (I64 fun=0;fun<8;fun++) {
    U16 vendor = PCIReadU16(bus, dev, fun, 0x00);
    U16 device = PCIReadU16(bus, dev, fun, 0x02);
    if (vendor==I100_VENDOR_ID && (device==I100_DEV_82559||device==I100_DEV_82550||device==I100_DEV_82551||device==I100_DEV_82562)) {
      Print("IntelPro100: Found PCI %d:%d:%d (0x%04X:0x%04X)\n", bus, dev, fun, vendor, device);
      CIntelPro100 *nic = CAlloc(sizeof(CIntelPro100));
      nic->pci_bus=bus; nic->pci_dev=dev; nic->pci_fun=fun;
      nic->irq = PCIReadU8(bus, dev, fun, 0x3C);
      nic->io_base = PCIReadU16(bus, dev, fun, 0x10) & ~1;
      U16 cmd = PCIReadU16(bus, dev, fun, 0x04); cmd |= 0x0005; PCIWriteU16(bus, dev, fun, 0x04, cmd);
      QueIns(nic, i100_head.prev); i100_count++; return nic;
    }
  }
  Print("IntelPro100: Not found.\n"); return NULL;
}
I64 i100Send(CIntelPro100 *nic, U8 *data, I64 len) { if (!nic||!nic->initialized) return -1; nic->tx_packets++; return len; }
U0 i100Init() {
  Print("\n=== Intel PRO/100 Driver ===\n");
  CIntelPro100 *nic = i100Find(); if (!nic) { Print("IntelPro100: No device.\n"); return; }
  i100Reset(nic); i100ReadMAC(nic); EthSetMac(nic->mac_addr);
  IntEntrySet(0x20+nic->irq, &i100ISR);
  nic->initialized = TRUE; Print("IntelPro100: Initialized!\n\n");
}
U0 i100Status() { Print("=== Intel PRO/100 Status ===\n"); if(i100_count==0){Print("No Intel PRO/100 NICs.\n");return;} CIntelPro100 *nic=i100_head.next; while(nic!=&i100_head){Print("PCI %d:%d:%d MAC %02X:%02X:%02X:%02X:%02X:%02X\n",nic->pci_bus,nic->pci_dev,nic->pci_fun,nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]);nic=nic->next;} }