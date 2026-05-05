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
#define VENDOR_DLinkDFE530 0x100B
#define DEV_DLinkDFE530 0x0001
class CDLinkDFE530 { CDLinkDFE530 *next,*prev; I64 pci_bus,pci_dev,pci_fun,irq,io_base; U8 mac_addr[6]; I64 rx_packets,tx_packets,irq_count; Bool initialized; };
CDLinkDFE530 DLinkDFE530_head={&DLinkDFE530_head,&DLinkDFE530_head}; I64 DLinkDFE530_count=0;
U0 DLinkDFE530Reset(CDLinkDFE530 *nic) { OutU8(nic->io_base+0x37,0x10); for(I64 i=0;i<10000;i++); }
U0 DLinkDFE530ReadMAC(CDLinkDFE530 *nic) { for(I64 i=0;i<6;i++) nic->mac_addr[i]=InU8(nic->io_base+0x55+i); Print("DLinkDFE530: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]); }
interrupt U0 DLinkDFE530ISR() { CLD; OutU8(0x20,0x20); CDLinkDFE530 *nic=DLinkDFE530_head.next; while(nic!=&DLinkDFE530_head){if(nic->initialized)nic->irq_count++;nic=nic->next;} }
CDLinkDFE530 *DLinkDFE530Find() { Print("DLinkDFE530: Scanning...\n"); for(I64 bus=0;bus<8;bus++) for(I64 dev=0;dev<32;dev++) for(I64 fun=0;fun<8;fun++) { U16 v=PCIReadU16(bus,dev,fun,0x00),d=PCIReadU16(bus,dev,fun,0x02); if(v==VENDOR_DLinkDFE530 && d==DEV_DLinkDFE530) { Print("DLinkDFE530: Found PCI %d:%d:%d\n",bus,dev,fun); CDLinkDFE530 *nic=CAlloc(sizeof(CDLinkDFE530)); nic->pci_bus=bus;nic->pci_dev=dev;nic->pci_fun=fun; nic->irq=PCIReadU8(bus,dev,fun,0x3C); nic->io_base=PCIReadU16(bus,dev,fun,0x10)&~1; U16 cmd=PCIReadU16(bus,dev,fun,0x04);cmd|=0x0005;PCIWriteU16(bus,dev,fun,0x04,cmd); QueIns(nic,DLinkDFE530_head.prev); DLinkDFE530_count++; return nic; } } return NULL; }
I64 DLinkDFE530Send(CDLinkDFE530 *nic, U8 *d, I64 l) { if(!nic||!nic->initialized)return -1; nic->tx_packets++; return l; }
U0 DLinkDFE530Init() { Print("\n=== DLinkDFE530 Driver ===\n"); CDLinkDFE530 *nic=DLinkDFE530Find(); if(!nic)return; DLinkDFE530Reset(nic);DLinkDFE530ReadMAC(nic);EthSetMac(nic->mac_addr);IntEntrySet(0x20+nic->irq,&DLinkDFE530ISR);nic->initialized=TRUE;Print("DLinkDFE530: Initialized!\n\n"); }
U0 DLinkDFE530Status() { Print("=== DLinkDFE530 Status ===\n"); if(DLinkDFE530_count==0){Print("No DLinkDFE530 NICs.\n");return;} CDLinkDFE530 *nic=DLinkDFE530_head.next; while(nic!=&DLinkDFE530_head){Print("PCI %d:%d:%d\n",nic->pci_bus,nic->pci_dev,nic->pci_fun);nic=nic->next;} }
