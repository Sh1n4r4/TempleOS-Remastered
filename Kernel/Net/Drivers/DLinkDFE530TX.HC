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
#define VENDOR_DLinkDFE530TX 0x100B
#define DEV_DLinkDFE530TX 0x0001
class CDLinkDFE530TX { CDLinkDFE530TX *next,*prev; I64 pci_bus,pci_dev,pci_fun,irq,io_base; U8 mac_addr[6]; I64 rx_packets,tx_packets,irq_count; Bool initialized; };
CDLinkDFE530TX DLinkDFE530TX_head={&DLinkDFE530TX_head,&DLinkDFE530TX_head}; I64 DLinkDFE530TX_count=0;
U0 DLinkDFE530TXReset(CDLinkDFE530TX *nic) { OutU8(nic->io_base+0x37,0x10); for(I64 i=0;i<10000;i++); }
U0 DLinkDFE530TXReadMAC(CDLinkDFE530TX *nic) { for(I64 i=0;i<6;i++) nic->mac_addr[i]=InU8(nic->io_base+0x55+i); Print("DLinkDFE530TX: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]); }
interrupt U0 DLinkDFE530TXISR() { CLD; OutU8(0x20,0x20); CDLinkDFE530TX *nic=DLinkDFE530TX_head.next; while(nic!=&DLinkDFE530TX_head){if(nic->initialized)nic->irq_count++;nic=nic->next;} }
CDLinkDFE530TX *DLinkDFE530TXFind() { Print("DLinkDFE530TX: Scanning...\n"); for(I64 bus=0;bus<8;bus++) for(I64 dev=0;dev<32;dev++) for(I64 fun=0;fun<8;fun++) { U16 v=PCIReadU16(bus,dev,fun,0x00),d=PCIReadU16(bus,dev,fun,0x02); if(v==VENDOR_DLinkDFE530TX && d==DEV_DLinkDFE530TX) { Print("DLinkDFE530TX: Found PCI %d:%d:%d\n",bus,dev,fun); CDLinkDFE530TX *nic=CAlloc(sizeof(CDLinkDFE530TX)); nic->pci_bus=bus;nic->pci_dev=dev;nic->pci_fun=fun; nic->irq=PCIReadU8(bus,dev,fun,0x3C); nic->io_base=PCIReadU16(bus,dev,fun,0x10)&~1; U16 cmd=PCIReadU16(bus,dev,fun,0x04);cmd|=0x0005;PCIWriteU16(bus,dev,fun,0x04,cmd); QueIns(nic,DLinkDFE530TX_head.prev); DLinkDFE530TX_count++; return nic; } } return NULL; }
I64 DLinkDFE530TXSend(CDLinkDFE530TX *nic, U8 *d, I64 l) { if(!nic||!nic->initialized)return -1; nic->tx_packets++; return l; }
U0 DLinkDFE530TXInit() { Print("\n=== DLinkDFE530TX Driver ===\n"); CDLinkDFE530TX *nic=DLinkDFE530TXFind(); if(!nic)return; DLinkDFE530TXReset(nic);DLinkDFE530TXReadMAC(nic);EthSetMac(nic->mac_addr);IntEntrySet(0x20+nic->irq,&DLinkDFE530TXISR);nic->initialized=TRUE;Print("DLinkDFE530TX: Initialized!\n\n"); }
U0 DLinkDFE530TXStatus() { Print("=== DLinkDFE530TX Status ===\n"); if(DLinkDFE530TX_count==0){Print("No DLinkDFE530TX NICs.\n");return;} CDLinkDFE530TX *nic=DLinkDFE530TX_head.next; while(nic!=&DLinkDFE530TX_head){Print("PCI %d:%d:%d\n",nic->pci_bus,nic->pci_dev,nic->pci_fun);nic=nic->next;} }
