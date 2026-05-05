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
#define VENDOR_NetgearFA311 0x100B
#define DEV_NetgearFA311 0x0001
class CNetgearFA311 { CNetgearFA311 *next,*prev; I64 pci_bus,pci_dev,pci_fun,irq,io_base; U8 mac_addr[6]; I64 rx_packets,tx_packets,irq_count; Bool initialized; };
CNetgearFA311 NetgearFA311_head={&NetgearFA311_head,&NetgearFA311_head}; I64 NetgearFA311_count=0;
U0 NetgearFA311Reset(CNetgearFA311 *nic) { OutU8(nic->io_base+0x37,0x10); for(I64 i=0;i<10000;i++); }
U0 NetgearFA311ReadMAC(CNetgearFA311 *nic) { for(I64 i=0;i<6;i++) nic->mac_addr[i]=InU8(nic->io_base+0x55+i); Print("NetgearFA311: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]); }
interrupt U0 NetgearFA311ISR() { CLD; OutU8(0x20,0x20); CNetgearFA311 *nic=NetgearFA311_head.next; while(nic!=&NetgearFA311_head){if(nic->initialized)nic->irq_count++;nic=nic->next;} }
CNetgearFA311 *NetgearFA311Find() { Print("NetgearFA311: Scanning...\n"); for(I64 bus=0;bus<8;bus++) for(I64 dev=0;dev<32;dev++) for(I64 fun=0;fun<8;fun++) { U16 v=PCIReadU16(bus,dev,fun,0x00),d=PCIReadU16(bus,dev,fun,0x02); if(v==VENDOR_NetgearFA311 && d==DEV_NetgearFA311) { Print("NetgearFA311: Found PCI %d:%d:%d\n",bus,dev,fun); CNetgearFA311 *nic=CAlloc(sizeof(CNetgearFA311)); nic->pci_bus=bus;nic->pci_dev=dev;nic->pci_fun=fun; nic->irq=PCIReadU8(bus,dev,fun,0x3C); nic->io_base=PCIReadU16(bus,dev,fun,0x10)&~1; U16 cmd=PCIReadU16(bus,dev,fun,0x04);cmd|=0x0005;PCIWriteU16(bus,dev,fun,0x04,cmd); QueIns(nic,NetgearFA311_head.prev); NetgearFA311_count++; return nic; } } return NULL; }
I64 NetgearFA311Send(CNetgearFA311 *nic, U8 *d, I64 l) { if(!nic||!nic->initialized)return -1; nic->tx_packets++; return l; }
U0 NetgearFA311Init() { Print("\n=== NetgearFA311 Driver ===\n"); CNetgearFA311 *nic=NetgearFA311Find(); if(!nic)return; NetgearFA311Reset(nic);NetgearFA311ReadMAC(nic);EthSetMac(nic->mac_addr);IntEntrySet(0x20+nic->irq,&NetgearFA311ISR);nic->initialized=TRUE;Print("NetgearFA311: Initialized!\n\n"); }
U0 NetgearFA311Status() { Print("=== NetgearFA311 Status ===\n"); if(NetgearFA311_count==0){Print("No NetgearFA311 NICs.\n");return;} CNetgearFA311 *nic=NetgearFA311_head.next; while(nic!=&NetgearFA311_head){Print("PCI %d:%d:%d\n",nic->pci_bus,nic->pci_dev,nic->pci_fun);nic=nic->next;} }
