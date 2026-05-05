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
#define BCM57XX_VENDOR_ID   0x14E4
#define BCM57XX_DEV_5709    0x1639
#define BCM57XX_DEV_5716    0x1650
#define BCM57XX_DEV_5708    0x1648
#define BCM57XX_DEV_5714    0x1654
#define BCM57XX_DEV_5705    0x1656
#define BCM57XX_DEV_5704    0x164D
#define BCM57XX_DEV_5703    0x1657
#define BCM57XX_DEV_5702    0x1652
#define BCM57XX_DEV_5701    0x1644
#define BCM57XX_DEV_5700    0x1642
#define BCM57XX_MAX_RX_DESC 64
#define BCM57XX_MAX_TX_DESC 64
#define BCM57XX_RX_BUF_SIZE 4096
#define BCM57XX_TX_BUF_SIZE 4096
class CBCM57xxRxDesc {
  U32 length;
  U32 status;
  U64 addr;
  U32 dummy[4];
};
class CBCM57xxTxDesc {
  U32 length;
  U32 status;
  U64 addr;
  U32 control;
};
class CBCM57xx {
  CBCM57xx *next;
  CBCM57xx *prev;
  
  I64 pci_bus;
  I64 pci_dev;
  I64 pci_fun;
  U16 vendor_id;
  U16 device_id;
  I64 irq;
  U32 bar0;
  U8 *base;
  
  U8 mac_addr[6];
  
  CBCM57xxRxDesc *rx_ring;
  U8 *rx_buffers[BCM57XX_MAX_RX_DESC];
  I64 rx_idx;
  
  CBCM57xxTxDesc *tx_ring;
  U8 *tx_buffers[BCM57XX_MAX_TX_DESC];
  I64 tx_prod;
  I64 tx_cons;
  
  I64 rx_packets;
  I64 tx_packets;
  I64 irq_count;
  
  Bool initialized;
  Bool link_up;
};
CBCM57xx bcm57xx_head = {&bcm57xx_head, &bcm57xx_head};
I64 bcm57xx_count = 0;
#define BCM57XX_REG_MODE        0x0000
#define BCM57XX_REG_STATUS      0x0008
#define BCM57XX_REG_MISC        0x0100
#define BCM57XX_REG_RX_CONS     0x2000
#define BCM57XX_REG_RX_PROD     0x2004
#define BCM57XX_REG_TX_CONS     0x3000
#define BCM57XX_REG_TX_PROD     0x3004
#define BCM57XX_REG_RX_STD_PROD 0x3404
#define BCM57XX_CMD_RX_EN       0x0002
#define BCM57XX_CMD_TX_EN       0x0001
#define BCM57XX_STS_LINK        0x0001
U0 bcm57xxWriteReg32(CBCM57xx *nic, I64 reg, U32 val)
{
  *(U32 *)(nic->base + reg) = val;
}
U32 bcm57xxReadReg32(CBCM57xx *nic, I64 reg)
{
  return *(U32 *)(nic->base + reg);
}
U0 bcm57xxReset(CBCM57xx *nic)
{
  Print("BCM57xx: Resetting NIC...\n");
  
  U32 mode = bcm57xxReadReg32(nic, BCM57XX_REG_MODE);
  mode |= 0x80000000;
  bcm57xxWriteReg32(nic, BCM57XX_REG_MODE, mode);
  
  for (I64 i = 0; i < 100000; i++)
    ;
  
  Print("BCM57xx: Reset complete.\n");
}
U0 bcm57xxReadMAC(CBCM57xx *nic)
{
  for (I64 i = 0; i < 6; i++) {
    nic->mac_addr[i] = *(U8 *)(nic->base + 0x240 + i);
  }
  
  Print("BCM57xx: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",
        nic->mac_addr[0], nic->mac_addr[1], nic->mac_addr[2],
        nic->mac_addr[3], nic->mac_addr[4], nic->mac_addr[5]);
}
U0 bcm57xxInitRx(CBCM57xx *nic)
{
  Print("BCM57xx: Initializing receive...\n");
  
  I64 ring_size = BCM57XX_MAX_RX_DESC * sizeof(CBCM57xxRxDesc);
  nic->rx_ring = CAlloc(ring_size);
  
  for (I64 i = 0; i < BCM57XX_MAX_RX_DESC; i++) {
    nic->rx_buffers[i] = MAlloc(BCM57XX_RX_BUF_SIZE);
    nic->rx_ring[i].addr = (U64)nic->rx_buffers[i];
    nic->rx_ring[i].status = 0x80000000;
  }
  
  nic->rx_idx = 0;
  
  U64 ring_phys = (U64)nic->rx_ring;
  bcm57xxWriteReg32(nic, 0x5000, ring_phys & 0xFFFFFFFF);
  bcm57xxWriteReg32(nic, 0x5004, (ring_phys >> 32) & 0xFFFFFFFF);
  bcm57xxWriteReg32(nic, 0x5008, ring_size);
  bcm57xxWriteReg32(nic, BCM57XX_REG_RX_CONS, 0);
  bcm57xxWriteReg32(nic, 0x5018, BCM57XX_MAX_RX_DESC - 1);
  
  Print("BCM57xx: RX initialized\n");
}
U0 bcm57xxInitTx(CBCM57xx *nic)
{
  Print("BCM57xx: Initializing transmit...\n");
  
  I64 ring_size = BCM57XX_MAX_TX_DESC * sizeof(CBCM57xxTxDesc);
  nic->tx_ring = CAlloc(ring_size);
  
  for (I64 i = 0; i < BCM57XX_MAX_TX_DESC; i++) {
    nic->tx_buffers[i] = MAlloc(BCM57XX_TX_BUF_SIZE);
    nic->tx_ring[i].addr = (U64)nic->tx_buffers[i];
    nic->tx_ring[i].status = 0;
  }
  
  nic->tx_prod = 0;
  nic->tx_cons = 0;
  
  U64 ring_phys = (U64)nic->tx_ring;
  bcm57xxWriteReg32(nic, 0x6000, ring_phys & 0xFFFFFFFF);
  bcm57xxWriteReg32(nic, 0x6004, (ring_phys >> 32) & 0xFFFFFFFF);
  bcm57xxWriteReg32(nic, 0x6008, ring_size);
  bcm57xxWriteReg32(nic, BCM57XX_REG_TX_CONS, 0);
  bcm57xxWriteReg32(nic, BCM57XX_REG_TX_PROD, 0);
  
  Print("BCM57xx: TX initialized\n");
}
U0 bcm57xxRxInterrupt(CBCM57xx *nic)
{
  while (TRUE) {
    U32 status = nic->rx_ring[nic->rx_idx].status;
    
    if (!(status & 0x80000000))
      break;
    
    U16 length = status & 0x3FFF;
    
    if (length > 0) {
      nic->rx_packets++;
      EthReceive(nic->rx_buffers[nic->rx_idx], length);
    }
    
    nic->rx_ring[nic->rx_idx].status = 0x80000000;
    nic->rx_idx = (nic->rx_idx + 1) % BCM57XX_MAX_RX_DESC;
  }
  
  bcm57xxWriteReg32(nic, BCM57XX_REG_RX_CONS, nic->rx_idx);
}
U0 bcm57xxTxInterrupt(CBCM57xx *nic)
{
  U32 prod = bcm57xxReadReg32(nic, BCM57XX_REG_TX_PROD);
  
  while (nic->tx_cons != (prod & 0xFF)) {
    nic->tx_packets++;
    nic->tx_cons = (nic->tx_cons + 1) % BCM57XX_MAX_TX_DESC;
  }
}
interrupt U0 bcm57xxISR()
{
  CLD;
  OutU8(0x20, 0x20);
  
  CBCM57xx *nic = bcm57xx_head.next;
  while (nic != &bcm57xx_head) {
    if (!nic->initialized) {
      nic = nic->next;
      continue;
    }
    
    U32 status = bcm57xxReadReg32(nic, 0x0508);
    
    if (status == 0 || status == 0xFFFFFFFF) {
      nic = nic->next;
      continue;
    }
    
    nic->irq_count++;
    
    if (status & 0x04)
      bcm57xxRxInterrupt(nic);
    
    if (status & 0x02)
      bcm57xxTxInterrupt(nic);
    
    bcm57xxWriteReg32(nic, 0x0518, status);
    nic = nic->next;
  }
}
CBCM57xx *bcm57xxFind()
{
  Print("BCM57xx: Scanning PCI bus for Broadcom NetXtreme...\n");
  
  for (I64 bus = 0; bus < 8; bus++) {
    for (I64 dev = 0; dev < 32; dev++) {
      for (I64 fun = 0; fun < 8; fun++) {
        U16 vendor = PCIReadU16(bus, dev, fun, 0x00);
        U16 device = PCIReadU16(bus, dev, fun, 0x02);
        
        if (vendor == BCM57XX_VENDOR_ID) {
          if (device == BCM57XX_DEV_5709 || device == BCM57XX_DEV_5716 ||
              device == BCM57XX_DEV_5708 || device == BCM57XX_DEV_5714 ||
              device == BCM57XX_DEV_5705 || device == BCM57XX_DEV_5704 ||
              device == BCM57XX_DEV_5703 || device == BCM57XX_DEV_5700) {
            
            Print("BCM57xx: Found at PCI %d:%d:%d (0x%04X:0x%04X)\n",
                  bus, dev, fun, vendor, device);
            
            CBCM57xx *nic = CAlloc(sizeof(CBCM57xx));
            nic->pci_bus = bus;
            nic->pci_dev = dev;
            nic->pci_fun = fun;
            nic->vendor_id = vendor;
            nic->device_id = device;
            
            nic->irq = PCIReadU8(bus, dev, fun, 0x3C);
            U32 bar0 = PCIReadU32(bus, dev, fun, 0x10);
            nic->base = (U8 *)(bar0 & ~0x0F);
            Print("BCM57xx: IRQ %d, Base 0x%X\n", nic->irq, bar0 & ~0x0F);
            
            U16 cmd = PCIReadU16(bus, dev, fun, 0x04);
            cmd |= 0x0007;
            PCIWriteU16(bus, dev, fun, 0x04, cmd);
            
            QueIns(nic, bcm57xx_head.prev);
            bcm57xx_count++;
            
            return nic;
          }
        }
      }
    }
  }
  
  Print("BCM57xx: No Broadcom NIC found!\n");
  return NULL;
}
I64 bcm57xxSend(CBCM57xx *nic, U8 *data, I64 len)
{
  if (!nic || !nic->initialized)
    return -1;
  
  I64 next = (nic->tx_prod + 1) % BCM57XX_MAX_TX_DESC;
  if (next == nic->tx_cons)
    return -1;
  
  MemCpy(nic->tx_buffers[nic->tx_prod], data, len);
  
  nic->tx_ring[nic->tx_prod].length = len;
  nic->tx_ring[nic->tx_prod].control = 0x00010000 | 0x00020000;
  nic->tx_ring[nic->tx_prod].status = 0x80000000;
  
  nic->tx_prod = next;
  bcm57xxWriteReg32(nic, BCM57XX_REG_TX_PROD, nic->tx_prod);
  
  return len;
}
U0 bcm57xxInit()
{
  Print("\n=== BCM57xx Driver Initialization ===\n");
  
  CBCM57xx *nic = bcm57xxFind();
  if (!nic) {
    Print("BCM57xx: Initialization failed.\n");
    return;
  }
  
  if (!nic->base) {
    Print("BCM57xx: No MMIO base!\n");
    return;
  }
  
  bcm57xxReset(nic);
  bcm57xxReadMAC(nic);
  EthSetMac(nic->mac_addr);
  
  bcm57xxInitRx(nic);
  bcm57xxInitTx(nic);
  
  U32 mode = bcm57xxReadReg32(nic, BCM57XX_REG_MODE);
  mode |= BCM57XX_CMD_RX_EN | BCM57XX_CMD_TX_EN;
  bcm57xxWriteReg32(nic, BCM57XX_REG_MODE, mode);
  
  IntEntrySet(0x20 + nic->irq, &bcm57xxISR);
  
  nic->initialized = TRUE;
  nic->link_up = TRUE;
  
  Print("BCM57xx: Driver initialized!\n");
  Print("========================================\n\n");
}
U0 bcm57xxStatus()
{
  Print("=== BCM57xx Status ===\n");
  
  if (bcm57xx_count == 0) {
    Print("No BCM57xx NICs found.\n");
    return;
  }
  
  CBCM57xx *nic = bcm57xx_head.next;
  while (nic != &bcm57xx_head) {
    Print("\nNIC: PCI %d:%d:%d\n", nic->pci_bus, nic->pci_dev, nic->pci_fun);
    Print("  MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",
          nic->mac_addr[0], nic->mac_addr[1], nic->mac_addr[2],
          nic->mac_addr[3], nic->mac_addr[4], nic->mac_addr[5]);
    Print("  RX: %d packets\n", nic->rx_packets);
    Print("  TX: %d packets\n", nic->tx_packets);
    nic = nic->next;
  }
}