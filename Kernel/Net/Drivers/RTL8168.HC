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
#define RTL8168_VENDOR_ID   0x10EC
#define RTL8168_DEV_8111E   0x8168
#define RTL8168_DEV_8111B   0x8168
#define RTL8168_DEV_8105E   0x8105
#define RTL8168_DEV_8111DP  0x8161
#define RTL8168_DEV_8411    0x8411
#define RTL8168_MAX_RX_DESC 16
#define RTL8168_MAX_TX_DESC 16
#define RTL8168_RX_BUF_SIZE 8192
#define RTL8168_TX_BUF_SIZE 8192
#define RTL8168_MAX_FRAME   1518
#define RTL8168_MIN_FRAME   60
#define RTL8168_REG_MAC     0x0000
#define RTL8168_REG_EPHY    0x00D8
#define RTL8168_REG_TNPDS  0x20D8
#define RTL8168_REG_TPD    0x20E0
#define RTL8168_REG_TPPOLL 0x20E4
#define RTL8168_REG_RDSAR   0x28D8
#define RTL8168_REG_RPD     0x28E0
#define RTL8168_REG_RCR    0x28E4
#define RTL8168_CMD_RST     0x10
#define RTL8168_CMD_RE      0x08
#define RTL8168_CMD_TE      0x04
#define RTL8168_RCR_AAP     0x00000001
#define RTL8168_RCR_APM     0x00000002
#define RTL8168_RCR_AM      0x00000004
#define RTL8168_RCR_AB      0x00000008
#define RTL8168_RCR_AR      0x00010000
#define RTL8168_RCR_AER     0x00020000
#define RTL8168_ISR_PUN     0x00000001
#define RTL8168_ISR_TOK     0x00000002
#define RTL8168_ISR_TERR    0x00000004
#define RTL8168_ISR_ROK     0x00000008
#define RTL8168_ISR_RERR    0x00000010
#define RTL8168_ISR_RDU     0x00000020
#define RTL8168_ISR_FOVW    0x00000040
#define RTL8168_ISR_TDU     0x00000080
#define RTL8168_TXD_OWN     0x80000000
#define RTL8168_TXD_EOR     0x40000000
#define RTL8168_TXD_FS      0x20000000
#define RTL8168_TXD_LS      0x10000000
class CRTL8168RxDesc {
  U64 buffer_addr;
  U16 length;
  U16 flags;
  U32 status;
};
class CRTL8168TxDesc {
  U64 buffer_addr;
  U16 length;
  U8 cmd;
  U8 flags;
  U32 status;
};
class CRTL8168 {
  CRTL8168 *next;
  CRTL8168 *prev;
  
  I64 pci_bus;
  I64 pci_dev;
  I64 pci_fun;
  U16 vendor_id;
  U16 device_id;
  I64 irq;
  U32 io_base;
  U8 *mmio_base;
  
  U8 mac_addr[6];
  
  CRTL8168RxDesc *rx_ring;
  U8 *rx_buffers[RTL8168_MAX_RX_DESC];
  I64 rx_head;
  
  CRTL8168TxDesc *tx_ring;
  U8 *tx_buffers[RTL8168_MAX_TX_DESC];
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
CRTL8168 rtl8168_head = {&rtl8168_head, &rtl8168_head};
I64 rtl8168_count = 0;
U0 rtl8168WriteReg32(CRTL8168 *nic, I64 reg, U32 val)
{
  *(U32 *)(nic->mmio_base + reg) = val;
}
U32 rtl8168ReadReg32(CRTL8168 *nic, I64 reg)
{
  return *(U32 *)(nic->mmio_base + reg);
}
U0 rtl8168Reset(CRTL8168 *nic)
{
  Print("RTL8168: Resetting NIC...\n");
  
  rtl8168WriteReg32(nic, 0x37, RTL8168_CMD_RST);
  for (I64 i = 0; i < 100000; i++)
    ;
  
  Print("RTL8168: Reset complete.\n");
}
U0 rtl8168ReadMAC(CRTL8168 *nic)
{
  for (I64 i = 0; i < 6; i++) {
    nic->mac_addr[i] = *(U8 *)(nic->mmio_base + 0x00 + i);
  }
  
  Print("RTL8168: MAC Address: %02X:%02X:%02X:%02X:%02X:%02X\n",
        nic->mac_addr[0], nic->mac_addr[1], nic->mac_addr[2],
        nic->mac_addr[3], nic->mac_addr[4], nic->mac_addr[5]);
}
U0 rtl8168InitRx(CRTL8168 *nic)
{
  Print("RTL8168: Initializing receive...\n");
  
  I64 ring_size = RTL8168_MAX_RX_DESC * sizeof(CRTL8168RxDesc);
  nic->rx_ring = CAlloc(ring_size);
  
  for (I64 i = 0; i < RTL8168_MAX_RX_DESC; i++) {
    nic->rx_buffers[i] = MAlloc(RTL8168_RX_BUF_SIZE);
    MemSet(nic->rx_buffers[i], 0, RTL8168_RX_BUF_SIZE);
    nic->rx_ring[i].buffer_addr = (U64)nic->rx_buffers[i];
    nic->rx_ring[i].status = 0;
  }
  
  nic->rx_head = 0;
  
  U64 ring_phys = (U64)nic->rx_ring;
  rtl8168WriteReg32(nic, RTL8168_REG_RDSAR, ring_phys & 0xFFFFFFFF);
  rtl8168WriteReg32(nic, RTL8168_REG_RDSAR + 4, (ring_phys >> 32) & 0xFFFFFFFF);
  rtl8168WriteReg32(nic, 0x28E8, RTL8168_MAX_RX_DESC - 1);
  
  U32 rcr = RTL8168_RCR_AB | RTL8168_RCR_AM | RTL8168_RCR_APM;
  rtl8168WriteReg32(nic, RTL8168_REG_RCR, rcr);
  
  Print("RTL8168: RX initialized\n");
}
U0 rtl8168InitTx(CRTL8168 *nic)
{
  Print("RTL8168: Initializing transmit...\n");
  
  I64 ring_size = RTL8168_MAX_TX_DESC * sizeof(CRTL8168TxDesc);
  nic->tx_ring = CAlloc(ring_size);
  
  for (I64 i = 0; i < RTL8168_MAX_TX_DESC; i++) {
    nic->tx_buffers[i] = MAlloc(RTL8168_TX_BUF_SIZE);
    MemSet(nic->tx_buffers[i], 0, RTL8168_TX_BUF_SIZE);
    nic->tx_ring[i].buffer_addr = (U64)nic->tx_buffers[i];
    nic->tx_ring[i].status = 0;
  }
  
  nic->tx_head = 0;
  nic->tx_tail = 0;
  
  U64 ring_phys = (U64)nic->tx_ring;
  rtl8168WriteReg32(nic, 0x10D8, ring_phys & 0xFFFFFFFF);
  rtl8168WriteReg32(nic, 0x10DC, (ring_phys >> 32) & 0xFFFFFFFF);
  
  Print("RTL8168: TX initialized\n");
}
U0 rtl8168EnableInterrupts(CRTL8168 *nic)
{
  rtl8168WriteReg32(nic, 0x3C, 0xFFFFFFFF);
}
U0 rtl8168RxInterrupt(CRTL8168 *nic)
{
  while (TRUE) {
    U32 status = nic->rx_ring[nic->rx_head].status;
    
    if (!(status & 0x80000000))
      break;
    
    U16 length = nic->rx_ring[nic->rx_head].length;
    
    if (length > 0 && length < RTL8168_MAX_FRAME) {
      nic->rx_packets++;
      U8 *pkt_data = nic->rx_buffers[nic->rx_head];
      EthReceive(pkt_data, length);
    } else {
      nic->rx_errors++;
    }
    
    nic->rx_ring[nic->rx_head].status = 0;
    nic->rx_head = (nic->rx_head + 1) % RTL8168_MAX_RX_DESC;
  }
}
U0 rtl8168TxInterrupt(CRTL8168 *nic)
{
  while (nic->tx_tail != nic->tx_head) {
    U32 status = nic->tx_ring[nic->tx_tail].status;
    
    if (!(status & 0x80000000))
      break;
    
    if (status & 0x00020000)
      nic->tx_packets++;
    else
      nic->tx_errors++;
    
    nic->tx_ring[nic->tx_tail].status = 0;
    nic->tx_tail = (nic->tx_tail + 1) % RTL8168_MAX_TX_DESC;
  }
}
interrupt U0 rtl8168ISR()
{
  CLD;
  OutU8(0x20, 0x20);
  
  CRTL8168 *nic = rtl8168_head.next;
  while (nic != &rtl8168_head) {
    if (!nic->initialized) {
      nic = nic->next;
      continue;
    }
    
    U32 isr = rtl8168ReadReg32(nic, 0x3E);
    
    if (isr == 0) {
      nic = nic->next;
      continue;
    }
    
    nic->irq_count++;
    
    if (isr & RTL8168_ISR_ROK)
      rtl8168RxInterrupt(nic);
    
    if (isr & RTL8168_ISR_TOK)
      rtl8168TxInterrupt(nic);
    
    rtl8168WriteReg32(nic, 0x3E, isr);
    nic = nic->next;
  }
}
CRTL8168 *rtl8168Find()
{
  Print("RTL8168: Scanning PCI bus for Realtek RTL8168...\n");
  
  for (I64 bus = 0; bus < 8; bus++) {
    for (I64 dev = 0; dev < 32; dev++) {
      for (I64 fun = 0; fun < 8; fun++) {
        U16 vendor = PCIReadU16(bus, dev, fun, 0x00);
        U16 device = PCIReadU16(bus, dev, fun, 0x02);
        
        if (vendor == RTL8168_VENDOR_ID &&
            (device == RTL8168_DEV_8111E ||
             device == RTL8168_DEV_8111B ||
             device == RTL8168_DEV_8105E ||
             device == RTL8168_DEV_8411)) {
          
          Print("RTL8168: Found device at PCI %d:%d:%d (0x%04X:0x%04X)\n",
                bus, dev, fun, vendor, device);
          
          CRTL8168 *nic = CAlloc(sizeof(CRTL8168));
          nic->pci_bus = bus;
          nic->pci_dev = dev;
          nic->pci_fun = fun;
          nic->vendor_id = vendor;
          nic->device_id = device;
          
          nic->irq = PCIReadU8(bus, dev, fun, 0x3C);
          Print("RTL8168: IRQ: %d\n", nic->irq);
          
          U32 bar0 = PCIReadU32(bus, dev, fun, 0x10);
          nic->mmio_base = (U8 *)(bar0 & ~0x0F);
          Print("RTL8168: MMIO Base: 0x%X\n", bar0 & ~0x0F);
          
          U16 command = PCIReadU16(bus, dev, fun, 0x04);
          command |= 0x0007;
          PCIWriteU16(bus, dev, fun, 0x04, command);
          
          QueIns(nic, rtl8168_head.prev);
          rtl8168_count++;
          
          return nic;
        }
      }
    }
  }
  
  Print("RTL8168: No RTL8168 NIC found!\n");
  return NULL;
}
I64 rtl8168Send(CRTL8168 *nic, U8 *data, I64 len)
{
  if (!nic || !nic->initialized)
    return -1;
  
  if (len > RTL8168_MAX_FRAME)
    return -1;
  
  I64 next_tx = (nic->tx_head + 1) % RTL8168_MAX_TX_DESC;
  if (next_tx == nic->tx_tail)
    return -1;
  
  I64 tx_desc = nic->tx_head;
  
  MemCpy(nic->tx_buffers[tx_desc], data, len);
  
  if (len < RTL8168_MIN_FRAME) {
    MemSet(nic->tx_buffers[tx_desc] + len, 0, RTL8168_MIN_FRAME - len);
    len = RTL8168_MIN_FRAME;
  }
  
  nic->tx_ring[tx_desc].length = len;
  nic->tx_ring[tx_desc].cmd = RTL8168_TXD_FS | RTL8168_TXD_LS;
  nic->tx_ring[tx_desc].status = 0;
  
  nic->tx_head = next_tx;
  rtl8168WriteReg32(nic, 0x20E0, next_tx);
  
  return len;
}
U0 rtl8168Init()
{
  Print("\n=== RTL8168 Driver Initialization ===\n");
  
  CRTL8168 *nic = rtl8168Find();
  if (!nic) {
    Print("RTL8168: Initialization failed.\n");
    return;
  }
  
  if (!nic->mmio_base) {
    Print("RTL8168: No MMIO base!\n");
    return;
  }
  
  rtl8168Reset(nic);
  rtl8168ReadMAC(nic);
  EthSetMac(nic->mac_addr);
  
  rtl8168InitRx(nic);
  rtl8168InitTx(nic);
  
  rtl8168WriteReg32(nic, 0x37, RTL8168_CMD_RE | RTL8168_CMD_TE);
  
  IntEntrySet(0x20 + nic->irq, &rtl8168ISR);
  rtl8168EnableInterrupts(nic);
  
  nic->initialized = TRUE;
  nic->link_up = TRUE;
  
  Print("RTL8168: Driver initialized!\n");
  Print("========================================\n\n");
}
U0 rtl8168Status()
{
  Print("=== RTL8168 Status ===\n");
  
  if (rtl8168_count == 0) {
    Print("No RTL8168 NICs found.\n");
    return;
  }
  
  CRTL8168 *nic = rtl8168_head.next;
  while (nic != &rtl8168_head) {
    Print("\nNIC: PCI %d:%d:%d\n", nic->pci_bus, nic->pci_dev, nic->pci_fun);
    Print("  MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",
          nic->mac_addr[0], nic->mac_addr[1], nic->mac_addr[2],
          nic->mac_addr[3], nic->mac_addr[4], nic->mac_addr[5]);
    Print("  Link: %s\n", nic->link_up ? "UP" : "DOWN");
    Print("  RX: %d packets, %d errors\n", nic->rx_packets, nic->rx_errors);
    Print("  TX: %d packets, %d errors\n", nic->tx_packets, nic->tx_errors);
    nic = nic->next;
  }
}