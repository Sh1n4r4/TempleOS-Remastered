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
#define E1000_VENDOR_ID    0x8086
#define E1000_DEV_82540EM  0x100E
#define E1000_DEV_82541EI 0x101E
#define E1000_DEV_82541ER 0x107C
#define E1000_DEV_82544GC 0x1004
#define E1000_DEV_82545EM 0x100F
#define E1000_DEV_82546EB 0x1010
#define E1000_MAX_RX_DESC  8
#define E1000_MAX_TX_DESC  8
#define E1000_RX_BUF_SIZE 8192
#define E1000_TX_BUF_SIZE 8192
#define E1000_MAX_FRAME   1518
#define E1000_MIN_FRAME   60
#define E1000_REG_CTRL    0x0000
#define E1000_REG_STATUS  0x0008
#define E1000_REG_EERD    0x0014
#define E1000_REG_MDIC   0x001C
#define E1000_REG_ICR    0x00C0
#define E1000_REG_IMS    0x00D0
#define E1000_REG_IMC    0x00D8
#define E1000_REG_RCTL   0x0100
#define E1000_REG_TCTL   0x0400
#define E1000_REG_TIPG   0x0410
#define E1000_REG_RDBAL   0x2800
#define E1000_REG_RDBAH   0x2804
#define E1000_REG_RDLEN   0x2808
#define E1000_REG_RDH     0x2810
#define E1000_REG_RDT     0x2818
#define E1000_REG_TDBAL   0x3800
#define E1000_REG_TDBAH   0x3804
#define E1000_REG_TDLEN   0x3808
#define E1000_REG_TDH     0x3810
#define E1000_REG_TDT     0x3818
#define E1000_CTRL_FD        0x00000001
#define E1000_CTRL_LRST      0x00000008
#define E1000_CTRL_ASDE      0x00000020
#define E1000_CTRL_SLU       0x00000040
#define E1000_CTRL_ILOS      0x00000080
#define E1000_CTRL_RST       0x00008000
#define E1000_CTRL_PHY_RST   0x80000000
#define E1000_STATUS_LU      0x00000002
#define E1000_RCTL_EN        0x00000002
#define E1000_RCTL_UPE       0x00000008
#define E1000_RCTL_MPE       0x00000010
#define E1000_RCTL_LPE       0x00000020
#define E1000_RCTL_BAM       0x00008000
#define E1000_RCTL_BSE       0x00010000
#define E1000_RCTL_SZ_2048   0x00000000
#define E1000_RCTL_SZ_4096   0x00010000
#define E1000_RCTL_SZ_8192   0x00020000
#define E1000_TCTL_EN        0x00000002
#define E1000_TCTL_PSP       0x00000008
#define E1000_TCTL_CT        0x00000FF0
#define E1000_TCTL_COLD      0x003FF000
#define E1000_IMS_RXDW       0x00000001
#define E1000_IMS_RXSEQ      0x00000002
#define E1000_IMS_LSC        0x00000004
#define E1000_IMS_RXO        0x00000040
#define E1000_IMS_RXT        0x00000080
#define E1000_IMS_TXQE       0x00000008
#define E1000_IMS_TXDW       0x00000010
#define E1000_ICR_TXDW       0x00000010
#define E1000_ICR_LSC        0x00000004
#define E1000_ICR_RXSEQ      0x00000002
#define E1000_RXD_CMD_EOP    0x00000001
#define E1000_RXD_CMD_IFCS   0x00000002
#define E1000_RXD_CMD_IC     0x00000004
#define E1000_RXD_CMD_VLAN   0x00000008
#define E1000_RXD_CMD_DD     0x00000001
#define E1000_RXD_CMD_EOM    0x00000002
#define E1000_TXD_CMD_EOP    0x00000001
#define E1000_TXD_CMD_IFCS   0x00000002
#define E1000_TXD_CMD_RS     0x00000008
#define E1000_TXD_DD         0x00000001
#define E1000_TXD_EOP        0x00000001
#define E1000_IOPORT_DATA    0x00
#define E1000_IOPORT_CMD     0x01
class Ce1000RxDesc {
  U64 buffer_addr;
  U16 length;
  U16 csum;
  U8 status;
  U8 errors;
  U16 special;
};
class Ce1000TxDesc {
  U64 buffer_addr;
  U16 length;
  U8 csum_offset;
  U8 cmd;
  U8 status;
  U8 css;
  U16 special;
};
class Ce1000 {
  Ce1000 *next;
  Ce1000 *prev;
  
  I64 pci_bus;
  I64 pci_dev;
  I64 pci_fun;
  U16 vendor_id;
  U16 device_id;
  I64 irq;
  I64 base_addr;
  U8 *mmio_base;
  
  U8 mac_addr[6];
  
  Ce1000RxDesc *rx_ring;
  U8 *rx_buffers[E1000_MAX_RX_DESC];
  I64 rx_head;
  I64 rx_tail;
  
  Ce1000TxDesc *tx_ring;
  U8 *tx_buffers[E1000_MAX_TX_DESC];
  I64 tx_head;
  I64 tx_tail;
  
  I64 rx_packets;
  I64 rx_errors;
  I64 tx_packets;
  I64 tx_errors;
  I64 irq_count;
  
  Bool initialized;
  Bool link_up;
};
Ce1000 e1000_head = {&e1000_head, &e1000_head};
I64 e1000_count = 0;
U0 e1000WriteReg32(Ce1000 *nic, I64 reg, U32 val)
{
  *(U32 *)(nic->mmio_base + reg) = val;
}
U32 e1000ReadReg32(Ce1000 *nic, I64 reg)
{
  return *(U32 *)(nic->mmio_base + reg);
}
U0 e1000WriteReg8(Ce1000 *nic, I64 reg, U8 val)
{
  *(U8 *)(nic->mmio_base + reg) = val;
}
U8 e1000ReadReg8(Ce1000 *nic, I64 reg)
{
  return *(U8 *)(nic->mmio_base + reg);
}
U0 e1000Reset(Ce1000 *nic)
{
  Print("e1000: Resetting NIC...\n");
  
  U32 ctrl = e1000ReadReg32(nic, E1000_REG_CTRL);
  ctrl |= E1000_CTRL_RST;
  e1000WriteReg32(nic, E1000_REG_CTRL, ctrl);
  
  for (I64 i = 0; i < 100000; i++)
    ;
  
  ctrl = e1000ReadReg32(nic, E1000_REG_CTRL);
  while (ctrl & E1000_CTRL_RST) {
    for (I64 i = 0; i < 10000; i++)
      ;
    ctrl = e1000ReadReg32(nic, E1000_REG_CTRL);
  }
  
  Print("e1000: Reset complete.\n");
}
U0 e1000ReadMAC(Ce1000 *nic)
{
  U32 mac_low = e1000ReadReg32(nic, 0x5400);
  U16 mac_high = e1000ReadReg16(nic, 0x5404);
  
  nic->mac_addr[0] = mac_low & 0xFF;
  nic->mac_addr[1] = (mac_low >> 8) & 0xFF;
  nic->mac_addr[2] = (mac_low >> 16) & 0xFF;
  nic->mac_addr[3] = (mac_low >> 24) & 0xFF;
  nic->mac_addr[4] = mac_high & 0xFF;
  nic->mac_addr[5] = (mac_high >> 8) & 0xFF;
  
  Print("e1000: MAC Address: %02X:%02X:%02X:%02X:%02X:%02X\n",
        nic->mac_addr[0], nic->mac_addr[1], nic->mac_addr[2],
        nic->mac_addr[3], nic->mac_addr[4], nic->mac_addr[5]);
}
U0 e1000InitRx(Ce1000 *nic)
{
  Print("e1000: Initializing receive...\n");
  
  I64 ring_size = E1000_MAX_RX_DESC * sizeof(Ce1000RxDesc);
  nic->rx_ring = CAlloc(ring_size);
  
  for (I64 i = 0; i < E1000_MAX_RX_DESC; i++) {
    nic->rx_buffers[i] = MAlloc(E1000_RX_BUF_SIZE);
    MemSet(nic->rx_buffers[i], 0, E1000_RX_BUF_SIZE);
    nic->rx_ring[i].buffer_addr = (U64)nic->rx_buffers[i];
    nic->rx_ring[i].status = 0;
  }
  
  nic->rx_head = 0;
  nic->rx_tail = 0;
  
  U64 ring_phys = (U64)nic->rx_ring;
  e1000WriteReg32(nic, E1000_REG_RDBAL, ring_phys & 0xFFFFFFFF);
  e1000WriteReg32(nic, E1000_REG_RDBAH, (ring_phys >> 32) & 0xFFFFFFFF);
  e1000WriteReg32(nic, E1000_REG_RDLEN, ring_size);
  e1000WriteReg32(nic, E1000_REG_RDH, 0);
  e1000WriteReg32(nic, E1000_REG_RDT, E1000_MAX_RX_DESC - 1);
  
  U32 rctl = E1000_RCTL_EN | E1000_RCTL_BAM | E1000_RCTL_SZ_2048;
  e1000WriteReg32(nic, E1000_REG_RCTL, rctl);
  
  Print("e1000: RX initialized\n");
}
U0 e1000InitTx(Ce1000 *nic)
{
  Print("e1000: Initializing transmit...\n");
  
  I64 ring_size = E1000_MAX_TX_DESC * sizeof(Ce1000TxDesc);
  nic->tx_ring = CAlloc(ring_size);
  
  for (I64 i = 0; i < E1000_MAX_TX_DESC; i++) {
    nic->tx_buffers[i] = MAlloc(E1000_TX_BUF_SIZE);
    MemSet(nic->tx_buffers[i], 0, E1000_TX_BUF_SIZE);
    nic->tx_ring[i].buffer_addr = (U64)nic->tx_buffers[i];
    nic->tx_ring[i].status = 0;
    nic->tx_ring[i].cmd = 0;
  }
  
  nic->tx_head = 0;
  nic->tx_tail = 0;
  
  U64 ring_phys = (U64)nic->tx_ring;
  e1000WriteReg32(nic, E1000_REG_TDBAL, ring_phys & 0xFFFFFFFF);
  e1000WriteReg32(nic, E1000_REG_TDBAH, (ring_phys >> 32) & 0xFFFFFFFF);
  e1000WriteReg32(nic, E1000_REG_TDLEN, ring_size);
  e1000WriteReg32(nic, E1000_REG_TDH, 0);
  e1000WriteReg32(nic, E1000_REG_TDT, 0);
  
  U32 tipg = 0x60200;
  e1000WriteReg32(nic, E1000_REG_TIPG, tipg);
  
  U32 tctl = E1000_TCTL_EN | E1000_TCTL_PSP | (0x10 << 4) | (0x40 << 12);
  e1000WriteReg32(nic, E1000_REG_TCTL, tctl);
  
  Print("e1000: TX initialized\n");
}
U0 e1000EnableInterrupts(Ce1000 *nic)
{
  e1000WriteReg32(nic, E1000_REG_IMS, 
    E1000_IMS_LSC | E1000_IMS_TXQE | E1000_IMS_TXDW | 
    E1000_IMS_RXDW | E1000_IMS_RXO);
}
U0 e1000RxInterrupt(Ce1000 *nic)
{
  I64 rx_pos = nic->rx_head;
  
  while (TRUE) {
    U8 status = nic->rx_ring[rx_pos].status;
    
    if (!(status & E1000_RXD_CMD_DD))
      break;
    
    U16 length = nic->rx_ring[rx_pos].length;
    
    if (length > 0 && length < E1000_MAX_FRAME) {
      nic->rx_packets++;
      
      U8 *pkt_data = nic->rx_buffers[rx_pos];
      EthReceive(pkt_data, length);
    } else {
      nic->rx_errors++;
    }
    
    nic->rx_ring[rx_pos].status = 0;
    nic->rx_ring[rx_pos].length = 0;
    
    rx_pos = (rx_pos + 1) % E1000_MAX_RX_DESC;
    nic->rx_head = rx_pos;
    
    e1000WriteReg32(nic, E1000_REG_RDT, (rx_pos - 1 + E1000_MAX_RX_DESC) % E1000_MAX_RX_DESC);
  }
}
U0 e1000TxInterrupt(Ce1000 *nic)
{
  while (nic->tx_tail != nic->tx_head) {
    U8 status = nic->tx_ring[nic->tx_tail].status;
    
    if (!(status & E1000_TXD_DD))
      break;
    
    if (status & E1000_TXD_EOP)
      nic->tx_packets++;
    else
      nic->tx_errors++;
    
    nic->tx_ring[nic->tx_tail].status = 0;
    nic->tx_ring[nic->tx_tail].cmd = 0;
    
    nic->tx_tail = (nic->tx_tail + 1) % E1000_MAX_TX_DESC;
  }
}
interrupt U0 e1000ISR()
{
  CLD;
  
  OutU8(0x20, 0x20);
  
  Ce1000 *nic = e1000_head.next;
  while (nic != &e1000_head) {
    if (!nic->initialized) {
      nic = nic->next;
      continue;
    }
    
    U32 icr = e1000ReadReg32(nic, E1000_REG_ICR);
    
    if (icr == 0 || icr == 0xFFFFFFFF) {
      nic = nic->next;
      continue;
    }
    
    nic->irq_count++;
    
    if (icr & E1000_ICR_LSC) {
      U32 status = e1000ReadReg32(nic, E1000_REG_STATUS);
      nic->link_up = (status & E1000_STATUS_LU) ? TRUE : FALSE;
      Print("e1000: Link %s\n", nic->link_up ? "UP" : "DOWN");
    }
    
    if (icr & E1000_ICR_TXDW)
      e1000TxInterrupt(nic);
    
    if (icr & E1000_ICR_RXDW)
      e1000RxInterrupt(nic);
    
    nic = nic->next;
  }
}
Ce1000 *e1000Find()
{
  Print("e1000: Scanning PCI bus for Intel e1000...\n");
  
  I64 bus, dev, fun;
  
  for (bus = 0; bus < 8; bus++) {
    for (dev = 0; dev < 32; dev++) {
      for (fun = 0; fun < 8; fun++) {
        U16 vendor = PCIReadU16(bus, dev, fun, 0x00);
        U16 device = PCIReadU16(bus, dev, fun, 0x02);
        
        if (vendor == E1000_VENDOR_ID &&
            (device == E1000_DEV_82540EM ||
             device == E1000_DEV_82541EI ||
             device == E1000_DEV_82541ER ||
             device == E1000_DEV_82544GC ||
             device == E1000_DEV_82545EM ||
             device == E1000_DEV_82546EB)) {
          
          Print("e1000: Found device at PCI %d:%d:%d (VID: 0x%04X, DID: 0x%04X)\n",
                bus, dev, fun, vendor, device);
          
          Ce1000 *nic = CAlloc(sizeof(Ce1000));
          nic->pci_bus = bus;
          nic->pci_dev = dev;
          nic->pci_fun = fun;
          nic->vendor_id = vendor;
          nic->device_id = device;
          
          nic->irq = PCIReadU8(bus, dev, fun, 0x3C);
          Print("e1000: IRQ: %d\n", nic->irq);
          
          U32 bar0 = PCIReadU32(bus, dev, fun, 0x10);
          
          if (bar0 & 0x01) {
            nic->base_addr = bar0 & ~0x01;
            nic->mmio_base = NULL;
            Print("e1000: I/O Base: 0x%X\n", nic->base_addr);
          } else {
            nic->base_addr = 0;
            nic->mmio_base = (U8 *)(bar0 & ~0x0F);
            Print("e1000: MMIO Base: 0x%X\n", bar0 & ~0x0F);
          }
          
          U16 command = PCIReadU16(bus, dev, fun, 0x04);
          command |= 0x0007;
          PCIWriteU16(bus, dev, fun, 0x04, command);
          
          QueIns(nic, e1000_head.prev);
          e1000_count++;
          
          return nic;
        }
      }
    }
  }
  
  Print("e1000: No e1000 NIC found!\n");
  return NULL;
}
I64 e1000Send(Ce1000 *nic, U8 *data, I64 len)
{
  if (!nic || !nic->initialized)
    return -1;
  
  if (len > E1000_MAX_FRAME || len < E1000_MIN_FRAME)
    return -1;
  
  I64 next_tx = (nic->tx_head + 1) % E1000_MAX_TX_DESC;
  if (next_tx == nic->tx_tail)
    return -1;
  
  I64 tx_desc = nic->tx_head;
  
  MemCpy(nic->tx_buffers[tx_desc], data, len);
  
  if (len < E1000_MIN_FRAME) {
    MemSet(nic->tx_buffers[tx_desc] + len, 0, E1000_MIN_FRAME - len);
    len = E1000_MIN_FRAME;
  }
  
  nic->tx_ring[tx_desc].length = len;
  nic->tx_ring[tx_desc].cmd = E1000_TXD_CMD_EOP | E1000_TXD_CMD_RS;
  nic->tx_ring[tx_desc].status = 0;
  
  nic->tx_head = next_tx;
  e1000WriteReg32(nic, E1000_REG_TDT, next_tx);
  
  return len;
}
U0 e1000Init()
{
  Print("\n=== e1000 Driver Initialization ===\n");
  
  Ce1000 *nic = e1000Find();
  if (!nic) {
    Print("e1000: Initialization failed - no hardware found.\n");
    return;
  }
  
  if (!nic->mmio_base) {
    Print("e1000: No MMIO base - cannot initialize!\n");
    return;
  }
  
  e1000Reset(nic);
  
  e1000ReadMAC(nic);
  
  EthSetMac(nic->mac_addr);
  
  e1000InitRx(nic);
  e1000InitTx(nic);
  
  U32 ctrl = e1000ReadReg32(nic, E1000_REG_CTRL);
  ctrl |= E1000_CTRL_SLU | E1000_CTRL_FD;
  e1000WriteReg32(nic, E1000_REG_CTRL, ctrl);
  
  IntEntrySet(0x20 + nic->irq, &e1000ISR);
  
  e1000EnableInterrupts(nic);
  
  nic->initialized = TRUE;
  nic->link_up = TRUE;
  
  Print("e1000: Driver initialized successfully!\n");
  Print("==========================================\n\n");
}
U0 e1000Status()
{
  Print("=== e1000 Status ===\n");
  
  if (e1000_count == 0) {
    Print("No e1000 NICs found.\n");
    return;
  }
  
  Ce1000 *nic = e1000_head.next;
  I64 i = 0;
  
  while (nic != &e1000_head) {
    Print("\nNIC #%d:\n", i++);
    Print("  PCI Location: %d:%d:%d\n", nic->pci_bus, nic->pci_dev, nic->pci_fun);
    Print("  Device ID: 0x%04X:0x%04X\n", nic->vendor_id, nic->device_id);
    Print("  MAC Address: %02X:%02X:%02X:%02X:%02X:%02X\n",
          nic->mac_addr[0], nic->mac_addr[1], nic->mac_addr[2],
          nic->mac_addr[3], nic->mac_addr[4], nic->mac_addr[5]);
    Print("  MMIO Base: 0x%X\n", nic->base_addr);
    Print("  IRQ: %d\n", nic->irq);
    Print("  Link: %s\n", nic->link_up ? "UP" : "DOWN");
    Print("  Initialized: %s\n", nic->initialized ? "YES" : "NO");
    Print("\nStatistics:\n");
    Print("  RX Packets: %d\n", nic->rx_packets);
    Print("  RX Errors: %d\n", nic->rx_errors);
    Print("  TX Packets: %d\n", nic->tx_packets);
    Print("  TX Errors: %d\n", nic->tx_errors);
    Print("  IRQ Count: %d\n", nic->irq_count);
    
    nic = nic->next;
  }
}
U0 e1000Free(Ce1000 *nic)
{
  if (!nic)
    return;
  
  for (I64 i = 0; i < E1000_MAX_RX_DESC; i++) {
    if (nic->rx_buffers[i])
      Free(nic->rx_buffers[i]);
  }
  
  for (I64 i = 0; i < E1000_MAX_TX_DESC; i++) {
    if (nic->tx_buffers[i])
      Free(nic->tx_buffers[i]);
  }
  
  if (nic->rx_ring)
    Free(nic->rx_ring);
  if (nic->tx_ring)
    Free(nic->tx_ring);
  
  QueRem(nic);
  e1000_count--;
  Free(nic);
}