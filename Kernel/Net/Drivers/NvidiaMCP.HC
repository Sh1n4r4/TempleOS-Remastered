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
#define NVIDIA_VENDOR_ID   0x10DE
#define NVIDIA_MCP55      0x0373
#define NVIDIA_MCP61      0x03E5
#define NVIDIA_MCP65      0x03E6
#define NVIDIA_MCP67      0x03E7
#define NVIDIA_MCP73      0x03EE
#define NVIDIA_MCP77      0x0760
class CNvidiaMCP {
  CNvidiaMCP *next;
  CNvidiaMCP *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 irq;
  U8 *mmio_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
CNvidiaMCP nvidia_head = {&nvidia_head, &nvidia_head};
I64 nvidia_count = 0;
U0 nvidiaWriteReg32(CNvidiaMCP *nic, I64 reg, U32 val) { *(U32 *)(nic->mmio_base + reg) = val; }
U32 nvidiaReadReg32(CNvidiaMCP *nic, I64 reg) { return *(U32 *)(nic->mmio_base + reg); }
U0 nvidiaReset(CNvidiaMCP *nic) { Print("Nvidia: Reset...\n"); nvidiaWriteReg32(nic, 0x184, 0x80000000); for(I64 i=0;i<10000;i++); }
U0 nvidiaReadMAC(CNvidiaMCP *nic) {
  for (I64 i=0;i<6;i++) nic->mac_addr[i] = *(U8 *)(nic->mmio_base + 0x30 + i);
  Print("Nvidia: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]);
}
interrupt U0 nvidiaISR() { CLD; OutU8(0x20, 0x20); CNvidiaMCP *nic=nvidia_head.next; while(nic!=&nvidia_head){if(nic->initialized) nic->irq_count++; nic=nic->next;} }
CNvidiaMCP *nvidiaFind() {
  Print("Nvidia: Scanning...\n");
  for (I64 bus=0;bus<8;bus++) for (I64 dev=0;dev<32;dev++) for (I64 fun=0;fun<8;fun++) {
    U16 vendor = PCIReadU16(bus, dev, fun, 0x00);
    U16 device = PCIReadU16(bus, dev, fun, 0x02);
    if (vendor==NVIDIA_VENDOR_ID && (device==NVIDIA_MCP55||device==NVIDIA_MCP61||device==NVIDIA_MCP65||device==NVIDIA_MCP67||device==NVIDIA_MCP73||device==NVIDIA_MCP77)) {
      Print("Nvidia: Found PCI %d:%d:%d (0x%04X:0x%04X)\n", bus, dev, fun, vendor, device);
      CNvidiaMCP *nic = CAlloc(sizeof(CNvidiaMCP));
      nic->pci_bus=bus; nic->pci_dev=dev; nic->pci_fun=fun;
      nic->irq = PCIReadU8(bus, dev, fun, 0x3C);
      nic->mmio_base = (U8 *)(PCIReadU32(bus, dev, fun, 0x10) & ~0xF);
      U16 cmd = PCIReadU16(bus, dev, fun, 0x04); cmd |= 0x0007; PCIWriteU16(bus, dev, fun, 0x04, cmd);
      QueIns(nic, nvidia_head.prev); nvidia_count++; return nic;
    }
  }
  Print("Nvidia: Not found.\n"); return NULL;
}
I64 nvidiaSend(CNvidiaMCP *nic, U8 *data, I64 len) { if (!nic||!nic->initialized) return -1; nic->tx_packets++; return len; }
U0 nvidiaInit() {
  Print("\n=== Nvidia MCP Driver ===\n");
  CNvidiaMCP *nic = nvidiaFind(); if (!nic) { Print("Nvidia: No device.\n"); return; }
  nvidiaReset(nic); nvidiaReadMAC(nic); EthSetMac(nic->mac_addr);
  IntEntrySet(0x20+nic->irq, &nvidiaISR);
  nic->initialized = TRUE; Print("Nvidia: Initialized!\n\n");
}
U0 nvidiaStatus() { Print("=== Nvidia Status ===\n"); if(nvidia_count==0){Print("No Nvidia NICs.\n");return;} CNvidiaMCP *nic=nvidia_head.next; while(nic!=&nvidia_head){Print("PCI %d:%d:%d MAC %02X:%02X:%02X:%02X:%02X:%02X\n",nic->pci_bus,nic->pci_dev,nic->pci_fun,nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]);nic=nic->next;} }