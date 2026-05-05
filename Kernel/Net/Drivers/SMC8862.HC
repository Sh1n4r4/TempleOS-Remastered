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
#define VENDOR_SMC8862 0x100B
#define DEV_SMC8862 0x0001
class CSMC8862 { CSMC8862 *next,*prev; I64 pci_bus,pci_dev,pci_fun,irq,io_base; U8 mac_addr[6]; I64 rx_packets,tx_packets,irq_count; Bool initialized; };
CSMC8862 SMC8862_head={&SMC8862_head,&SMC8862_head}; I64 SMC8862_count=0;
U0 SMC8862Reset(CSMC8862 *nic) { OutU8(nic->io_base+0x37,0x10); for(I64 i=0;i<10000;i++); }
U0 SMC8862ReadMAC(CSMC8862 *nic) { for(I64 i=0;i<6;i++) nic->mac_addr[i]=InU8(nic->io_base+0x55+i); Print("SMC8862: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]); }
interrupt U0 SMC8862ISR() { CLD; OutU8(0x20,0x20); CSMC8862 *nic=SMC8862_head.next; while(nic!=&SMC8862_head){if(nic->initialized)nic->irq_count++;nic=nic->next;} }
CSMC8862 *SMC8862Find() { Print("SMC8862: Scanning...\n"); for(I64 bus=0;bus<8;bus++) for(I64 dev=0;dev<32;dev++) for(I64 fun=0;fun<8;fun++) { U16 v=PCIReadU16(bus,dev,fun,0x00),d=PCIReadU16(bus,dev,fun,0x02); if(v==VENDOR_SMC8862 && d==DEV_SMC8862) { Print("SMC8862: Found PCI %d:%d:%d\n",bus,dev,fun); CSMC8862 *nic=CAlloc(sizeof(CSMC8862)); nic->pci_bus=bus;nic->pci_dev=dev;nic->pci_fun=fun; nic->irq=PCIReadU8(bus,dev,fun,0x3C); nic->io_base=PCIReadU16(bus,dev,fun,0x10)&~1; U16 cmd=PCIReadU16(bus,dev,fun,0x04);cmd|=0x0005;PCIWriteU16(bus,dev,fun,0x04,cmd); QueIns(nic,SMC8862_head.prev); SMC8862_count++; return nic; } } return NULL; }
I64 SMC8862Send(CSMC8862 *nic, U8 *d, I64 l) { if(!nic||!nic->initialized)return -1; nic->tx_packets++; return l; }
U0 SMC8862Init() { Print("\n=== SMC8862 Driver ===\n"); CSMC8862 *nic=SMC8862Find(); if(!nic)return; SMC8862Reset(nic);SMC8862ReadMAC(nic);EthSetMac(nic->mac_addr);IntEntrySet(0x20+nic->irq,&SMC8862ISR);nic->initialized=TRUE;Print("SMC8862: Initialized!\n\n"); }
U0 SMC8862Status() { Print("=== SMC8862 Status ===\n"); if(SMC8862_count==0){Print("No SMC8862 NICs.\n");return;} CSMC8862 *nic=SMC8862_head.next; while(nic!=&SMC8862_head){Print("PCI %d:%d:%d\n",nic->pci_bus,nic->pci_dev,nic->pci_fun);nic=nic->next;} }
