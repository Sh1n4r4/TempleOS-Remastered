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
#define PCNET_VENDOR_ID    0x1022
#define PCNET_VENDOR_ID_2  0x1025
#define PCNET_DEV_79C970   0x2000
#define PCNET_DEV_79C970A 0x2001
#define PCNET_DEV_79C971   0x2002
#define PCNET_DEV_79C973   0x2003
#define PCNET_DEV_79C978   0x2004
#define PCNET_RAP          0x14
#define PCNET_RDP          0x10
#define PCNET_RESET        0x15
#define PCNET_REG_BDP      0x00
#define PCNET_REG_CSR      0x01
#define PCNET_REG_STATUS   0x02
#define PCNET_CSR0_INIT    0x01
#define PCNET_CSR0_START   0x02
#define PCNET_CSR0_STOP    0x04
#define PCNET_CSR3_INTENA  0x0080
#define PCNET_STS_BABL     0x8000
#define PCNET_STS_CERR     0x4000
#define PCNET_STS_MISS     0x1000
#define PCNET_STS_RXON     0x0800
#define PCNET_STS_TXON     0x0400
#define PCNET_MODE_PROM    0x8000
#define PCNET_MODE_DXMT2PR 0x4000
#define PCNET_MODE_EMBA    0x2000
#define PCNET_MAX_FRAME    1518
class CPCnet {
  CPCnet *next;
  CPCnet *prev;
  
  I64 pci_bus;
  I64 pci_dev;
  I64 pci_fun;
  I64 io_base;
  U8 *ram_base;
  
  U8 mac_addr[6];
  
  U8 *rx_buffer;
  U8 *tx_buffer;
  I64 rx_len;
  I64 tx_len;
  
  I64 rx_packets;
  I64 tx_packets;
  I64 irq_count;
  
  Bool initialized;
  Bool link_up;
};
CPCnet pcnet_head = {&pcnet_head, &pcnet_head};
I64 pcnet_count = 0;
U0 pcnetOut(CPCnet *nic, I64 port, U16 val)
{
  OutU16(nic->io_base + port, val);
}
U16 pcnetIn(CPCnet *nic, I64 port)
{
  return InU16(nic->io_base + port);
}
U0 pcnetWriteReg(CPCnet *nic, U8 reg, U16 val)
{
  pcnetOut(nic, PCNET_RAP, reg);
  pcnetOut(nic, PCNET_RDP, val);
}
U16 pcnetReadReg(CPCnet *nic, U8 reg)
{
  pcnetOut(nic, PCNET_RAP, reg);
  return pcnetIn(nic, PCNET_RDP);
}
U0 pcnetReset(CPCnet *nic)
{
  Print("PCnet: Resetting NIC...\n");
  
  pcnetOut(nic, PCNET_RESET, 0);
  for (I64 i = 0; i < 1000; i++)
    ;
  
  Print("PCnet: Reset complete.\n");
}
U0 pcnetReadMAC(CPCnet *nic)
{
  pcnetWriteReg(nic, 0x88, 0x00);
  
  for (I64 i = 0; i < 6; i++) {
    pcnetOut(nic, PCNET_RAP, 0x80 + i);
    nic->mac_addr[i] = pcnetIn(nic, PCNET_RDP) & 0xFF;
  }
  
  pcnetWriteReg(nic, 0x88, 0x00);
  
  Print("PCnet: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",
        nic->mac_addr[0], nic->mac_addr[1], nic->mac_addr[2],
        nic->mac_addr[3], nic->mac_addr[4], nic->mac_addr[5]);
}
interrupt U0 pcnetISR()
{
  CLD;
  OutU8(0x20, 0x20);
  
  CPCnet *nic = pcnet_head.next;
  while (nic != &pcnet_head) {
    if (!nic->initialized) {
      nic = nic->next;
      continue;
    }
    
    U16 status = pcnetReadReg(nic, 0);
    
    if (status == 0 || status == 0xFFFF) {
      nic = nic->next;
      continue;
    }
    
    nic->irq_count++;
    
    if (status & PCNET_STS_BABL || status & PCNET_STS_CERR) {
      pcnetWriteReg(nic, 0, status);
    }
    
    nic = nic->next;
  }
}
CPCnet *pcnetFind()
{
  Print("PCnet: Scanning PCI bus for AMD PCnet...\n");
  
  for (I64 bus = 0; bus < 8; bus++) {
    for (I64 dev = 0; dev < 32; dev++) {
      for (I64 fun = 0; fun < 8; fun++) {
        U16 vendor = PCIReadU16(bus, dev, fun, 0x00);
        U16 device = PCIReadU16(bus, dev, fun, 0x02);
        
        if ((vendor == PCNET_VENDOR_ID || vendor == PCNET_VENDOR_ID_2) &&
            (device == PCNET_DEV_79C970 || device == PCNET_DEV_79C970A ||
             device == PCNET_DEV_79C971 || device == PCNET_DEV_79C973 ||
             device == PCNET_DEV_79C978)) {
          
          Print("PCnet: Found at PCI %d:%d:%d (0x%04X:0x%04X)\n",
                bus, dev, fun, vendor, device);
          
          CPCnet *nic = CAlloc(sizeof(CPCnet));
          nic->pci_bus = bus;
          nic->pci_dev = dev;
          nic->pci_fun = fun;
          
          nic->irq = PCIReadU8(bus, dev, fun, 0x3C);
          nic->io_base = PCIReadU16(bus, dev, fun, 0x10) & ~1;
          
          Print("PCnet: IRQ %d, I/O Base 0x%X\n", nic->irq, nic->io_base);
          
          U16 cmd = PCIReadU16(bus, dev, fun, 0x04);
          cmd |= 0x0005;
          PCIWriteU16(bus, dev, fun, 0x04, cmd);
          
          QueIns(nic, pcnet_head.prev);
          pcnet_count++;
          
          return nic;
        }
      }
    }
  }
  
  Print("PCnet: No AMD PCnet found!\n");
  return NULL;
}
I64 pcnetSend(CPCnet *nic, U8 *data, I64 len)
{
  if (!nic || !nic->initialized)
    return -1;
  
  if (len > PCNET_MAX_FRAME || len < 60)
    return -1;
  
  for (I64 i = 0; i < len; i++) {
    OutU8(nic->io_base + 0x10, data[i]);
  }
  
  OutU8(nic->io_base + 0x00, 0x08);
  OutU8(nic->io_base + 0x02, len);
  
  for (I64 i = 0; i < 1000; i++) {
    U8 stat = InU8(nic->io_base + 0x00);
    if (stat == 0x04)
      break;
  }
  
  nic->tx_packets++;
  return len;
}
U0 pcnetInit()
{
  Print("\n=== PCnet Driver Initialization ===\n");
  
  CPCnet *nic = pcnetFind();
  if (!nic) {
    Print("PCnet: No device found.\n");
    return;
  }
  
  pcnetReset(nic);
  pcnetReadMAC(nic);
  EthSetMac(nic->mac_addr);
  
  pcnetWriteReg(nic, 3, 0);
  pcnetWriteReg(nic, 4, 0x0940);
  pcnetWriteReg(nic, 0, PCNET_CSR0_INIT);
  
  for (I64 i = 0; i < 1000; i++)
    ;
  
  pcnetWriteReg(nic, 4, PCNET_MODE_DXMT2PR | PCNET_MODE_EMBA);
  pcnetWriteReg(nic, 0, PCNET_CSR0_START);
  pcnetWriteReg(nic, 3, PCNET_CSR3_INTENA);
  
  IntEntrySet(0x20 + nic->irq, &pcnetISR);
  
  nic->initialized = TRUE;
  nic->link_up = TRUE;
  
  Print("PCnet: Driver initialized!\n");
  Print("======================================\n\n");
}
U0 pcnetStatus()
{
  Print("=== PCnet Status ===\n");
  
  if (pcnet_count == 0) {
    Print("No AMD PCnet NICs found.\n");
    return;
  }
  
  CPCnet *nic = pcnet_head.next;
  while (nic != &pcnet_head) {
    Print("\nNIC: PCI %d:%d:%d\n", nic->pci_bus, nic->pci_dev, nic->pci_fun);
    Print("  MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",
          nic->mac_addr[0], nic->mac_addr[1], nic->mac_addr[2],
          nic->mac_addr[3], nic->mac_addr[4], nic->mac_addr[5]);
    Print("  I/O: 0x%X\n", nic->io_base);
    Print("  TX: %d packets\n", nic->tx_packets);
    nic = nic->next;
  }
}