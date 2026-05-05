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
#define VIRTIO_NET_VENDOR_ID  0x1AF4
#define VIRTIO_NET_DEV_1     0x1000
#define VIRTIO_NET_DEV_1_1   0x1041
#define VIRTIO_PCI_CAP_VNDR  0x00
#define VIRTIO_PCI_CAP_NEXT  0x01
#define VIRTIO_PCI_CAP_LEN   0x02
#define VIRTIO_PCI_CAP_CFG   0x03
#define VIRTIO_PCI_STATUS    0x18
#define VIRTIO_PCI_ISR       0x19
#define VIRTIO_PCI_MSIX     0x20
#define VIRTIO_STATUS_ACK    0x01
#define VIRTIO_STATUS_DRIVER 0x02
#define VIRTIO_STATUS_FEATURES 0x04
#define VIRTIO_STATUS_DRIVER_OK 0x08
#define VIRTIO_STATUS_FAILED 0x80
#define VIRTIO_NET_HDR_SIZE  10
#define VIRTIO_QNUM_RX       1
#define VIRTIO_QNUM_TX       2
#define VIRTIO_F_MAC         0
#define VIRTIO_F_STATUS     1
#define VIRTIO_F_CTRL_VQ    3
#define VIRTIO_F_CTRL_RX    6
#define VIRTIO_NET_S_LINK_UP 1
class CVirtIONetHdr {
  U8 flags;
  U8 gso_type;
  U16 hdr_len;
  U16 gso_size;
  U16 csum_start;
  U16 csum_offset;
};
class CVirtIONetRxDesc {
  U64 addr;
  U32 length;
  U16 flags;
  U16 next;
};
class CVirtIONetTxDesc {
  U64 addr;
  U32 length;
  U16 flags;
  U16 next;
};
class CVirtIONet {
  CVirtIONet *next;
  CVirtIONet *prev;
  
  I64 pci_bus;
  I64 pci_dev;
  I64 pci_fun;
  I64 irq;
  
  U8 mac_addr[6];
  U32 status;
  
  U64 notify_base;
  I64 notify_off_multi;
  
  U64 rx_queue;
  U64 tx_queue;
  CVirtIONetRxDesc *rx_ring;
  CVirtIONetTxDesc *tx_ring;
  U8 *rx_buffers[16];
  U8 *tx_buffers[16];
  I64 rx_idx;
  I64 tx_idx;
  
  I64 rx_packets;
  I64 tx_packets;
  I64 irq_count;
  
  Bool initialized;
  Bool link_up;
};
CVirtIONet virtio_head = {&virtio_head, &virtio_head};
I64 virtio_count = 0;
I64 notify_base;
I64 VirtIOPciRead8(CVirtIONet *nic, I64 offset)
{
  return *(U8 *)(nic->pci_bus * 0x10000 + offset);
}
U32 virtioRead32(CVirtIONet *nic, I64 offset)
{
  return *(U32 *)(nic->notify_base + offset);
}
U0 virtioWrite32(CVirtIONet *nic, I64 offset, U32 val)
{
  *(U32 *)(nic->notify_base + offset) = val;
}
U0 virtioNotify(CVirtIONet *nic, I64 qidx)
{
  I64 off = qidx * nic->notify_off_multi;
  *(U32 *)(nic->notify_base + off) = 0;
}
U0 virtioReset(CVirtIONet *nic)
{
  Print("VirtIO: Resetting...\n");
  virtioWrite32(nic, VIRTIO_PCI_STATUS, 0);
}
U0 virtioSetupQueues(CVirtIONet *nic)
{
  Print("VirtIO: Setting up queues...\n");
  
  I64 rx_ring_size = 16 * sizeof(CVirtIONetRxDesc);
  nic->rx_ring = CAlloc(rx_ring_size);
  
  for (I64 i = 0; i < 16; i++) {
    nic->rx_buffers[i] = MAlloc(4096);
    nic->rx_ring[i].addr = (U64)nic->rx_buffers[i];
    nic->rx_ring[i].flags = 0x02;
    nic->rx_ring[i].length = 4096;
  }
  
  nic->rx_idx = 0;
  
  I64 tx_ring_size = 16 * sizeof(CVirtIONetTxDesc);
  nic->tx_ring = CAlloc(tx_ring_size);
  
  for (I64 i = 0; i < 16; i++) {
    nic->tx_buffers[i] = MAlloc(4096);
    nic->tx_ring[i].addr = (U64)nic->tx_buffers[i];
    nic->tx_ring[i].flags = 0;
  }
  
  nic->tx_idx = 0;
  nic->tx_idx = 0;
  
  Print("VirtIO: Queues ready\n");
}
interrupt U0 virtioISR()
{
  CLD;
  OutU8(0x20, 0x20);
  
  CVirtIONet *nic = virtio_head.next;
  while (nic != &virtio_head) {
    if (!nic->initialized) {
      nic = nic->next;
      continue;
    }
    
    nic->irq_count++;
    
    for (I64 i = 0; i < 16; i++) {
      if (nic->rx_ring[i].flags & 0x02) {
        I64 len = nic->rx_ring[i].length;
        if (len > 10) {
          nic->rx_packets++;
          U8 *data = nic->rx_buffers[i] + VIRTIO_NET_HDR_SIZE;
          EthReceive(data, len - VIRTIO_NET_HDR_SIZE);
        }
        nic->rx_ring[i].flags = 0x02;
        nic->rx_ring[i].length = 4096;
      }
    }
    
    virtioNotify(nic, VIRTIO_QNUM_RX);
    
    nic = nic->next;
  }
}
CVirtIONet *virtioFind()
{
  Print("VirtIO: Scanning PCI bus for VirtIO network...\n");
  
  for (I64 bus = 0; bus < 8; bus++) {
    for (I64 dev = 0; dev < 32; dev++) {
      for (I64 fun = 0; fun < 8; fun++) {
        U16 vendor = PCIReadU16(bus, dev, fun, 0x00);
        U16 device = PCIReadU16(bus, dev, fun, 0x02);
        
        if (vendor == VIRTIO_NET_VENDOR_ID &&
            (device == VIRTIO_NET_DEV_1 || device == VIRTIO_NET_DEV_1_1)) {
          
          Print("VirtIO: Found at PCI %d:%d:%d (0x%04X:0x%04X)\n",
                bus, dev, fun, vendor, device);
          
          CVirtIONet *nic = CAlloc(sizeof(CVirtIONet));
          nic->pci_bus = bus;
          nic->pci_dev = dev;
          nic->pci_fun = fun;
          
          nic->irq = PCIReadU8(bus, dev, fun, 0x3C);
          U32 bar0 = PCIReadU32(bus, dev, fun, 0x10);
          nic->notify_base = bar0 & ~0x0F;
          nic->notify_off_multi = 0x40;
          
          Print("VirtIO: IRQ %d, Base 0x%X\n", nic->irq, bar0 & ~0x0F);
          
          U16 cmd = PCIReadU16(bus, dev, fun, 0x04);
          cmd |= 0x0007;
          PCIWriteU16(bus, dev, fun, 0x04, cmd);
          
          for (I64 i = 0; i < 6; i++)
            nic->mac_addr[i] = 0;
          nic->mac_addr[0] = 0x52;
          nic->mac_addr[1] = 0x54;
          nic->mac_addr[2] = 0x00;
          nic->mac_addr[3] = 0x12;
          nic->mac_addr[4] = 0x34;
          nic->mac_addr[5] = 0x56;
          
          QueIns(nic, virtio_head.prev);
          virtio_count++;
          
          return nic;
        }
      }
    }
  }
  
  Print("VirtIO: No VirtIO network device found!\n");
  return NULL;
}
I64 virtioSend(CVirtIONet *nic, U8 *data, I64 len)
{
  if (!nic || !nic->initialized)
    return -1;
  
  I64 idx = nic->tx_idx;
  
  MemCpy(nic->tx_buffers[idx] + VIRTIO_NET_HDR_SIZE, data, len);
  
  CVirtIONetHdr *hdr = (CVirtIONetHdr *)nic->tx_buffers[idx];
  hdr->flags = 0;
  hdr->gso_type = 0;
  hdr->hdr_len = 0;
  hdr->gso_size = 0;
  hdr->csum_start = 0;
  hdr->csum_offset = 0;
  
  nic->tx_ring[idx].addr = (U64)nic->tx_buffers[idx];
  nic->tx_ring[idx].length = len + VIRTIO_NET_HDR_SIZE;
  nic->tx_ring[idx].flags = 0x06;
  
  nic->tx_idx = (nic->tx_idx + 1) % 16;
  virtioNotify(nic, VIRTIO_QNUM_TX);
  
  nic->tx_packets++;
  return len;
}
U0 virtioInit()
{
  Print("\n=== VirtIO Net Driver Initialization ===\n");
  
  CVirtIONet *nic = virtioFind();
  if (!nic) {
    Print("VirtIO: No device found.\n");
    return;
  }
  
  virtioReset(nic);
  
  virtioWrite32(nic, VIRTIO_PCI_STATUS, VIRTIO_STATUS_ACK);
  virtioWrite32(nic, VIRTIO_PCI_STATUS, VIRTIO_STATUS_ACK | VIRTIO_STATUS_DRIVER);
  
  virtioSetupQueues(nic);
  
  EthSetMac(nic->mac_addr);
  
  Print("VirtIO: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",
        nic->mac_addr[0], nic->mac_addr[1], nic->mac_addr[2],
        nic->mac_addr[3], nic->mac_addr[4], nic->mac_addr[5]);
  
  IntEntrySet(0x20 + nic->irq, &virtioISR);
  
  virtioWrite32(nic, VIRTIO_PCI_STATUS, VIRTIO_STATUS_ACK | VIRTIO_STATUS_DRIVER | VIRTIO_STATUS_DRIVER_OK);
  
  nic->initialized = TRUE;
  nic->link_up = TRUE;
  
  Print("VirtIO: Driver initialized!\n");
  Print("==========================================\n\n");
}
U0 virtioStatus()
{
  Print("=== VirtIO Status ===\n");
  
  if (virtio_count == 0) {
    Print("No VirtIO network devices found.\n");
    return;
  }
  
  CVirtIONet *nic = virtio_head.next;
  while (nic != &virtio_head) {
    Print("\nNIC: PCI %d:%d:%d\n", nic->pci_bus, nic->pci_dev, nic->pci_fun);
    Print("  MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",
          nic->mac_addr[0], nic->mac_addr[1], nic->mac_addr[2],
          nic->mac_addr[3], nic->mac_addr[4], nic->mac_addr[5]);
    Print("  Link: %s\n", nic->link_up ? "UP" : "DOWN");
    Print("  RX: %d packets\n", nic->rx_packets);
    Print("  TX: %d packets\n", nic->tx_packets);
    nic = nic->next;
  }
}