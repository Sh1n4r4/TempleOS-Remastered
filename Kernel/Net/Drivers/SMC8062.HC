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
#define VENDOR_SMC8062 0x100B
#define DEV_SMC8062 0x0001
class CSMC8062 { CSMC8062 *next,*prev; I64 pci_bus,pci_dev,pci_fun,irq,io_base; U8 mac_addr[6]; I64 rx_packets,tx_packets,irq_count; Bool initialized; };
CSMC8062 SMC8062_head={&SMC8062_head,&SMC8062_head}; I64 SMC8062_count=0;
U0 SMC8062Reset(CSMC8062 *nic) { OutU8(nic->io_base+0x37,0x10); for(I64 i=0;i<10000;i++); }
U0 SMC8062ReadMAC(CSMC8062 *nic) { for(I64 i=0;i<6;i++) nic->mac_addr[i]=InU8(nic->io_base+0x55+i); Print("SMC8062: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]); }
interrupt U0 SMC8062ISR() { CLD; OutU8(0x20,0x20); CSMC8062 *nic=SMC8062_head.next; while(nic!=&SMC8062_head){if(nic->initialized)nic->irq_count++;nic=nic->next;} }
CSMC8062 *SMC8062Find() { Print("SMC8062: Scanning...\n"); for(I64 bus=0;bus<8;bus++) for(I64 dev=0;dev<32;dev++) for(I64 fun=0;fun<8;fun++) { U16 v=PCIReadU16(bus,dev,fun,0x00),d=PCIReadU16(bus,dev,fun,0x02); if(v==VENDOR_SMC8062 && d==DEV_SMC8062) { Print("SMC8062: Found PCI %d:%d:%d\n",bus,dev,fun); CSMC8062 *nic=CAlloc(sizeof(CSMC8062)); nic->pci_bus=bus;nic->pci_dev=dev;nic->pci_fun=fun; nic->irq=PCIReadU8(bus,dev,fun,0x3C); nic->io_base=PCIReadU16(bus,dev,fun,0x10)&~1; U16 cmd=PCIReadU16(bus,dev,fun,0x04);cmd|=0x0005;PCIWriteU16(bus,dev,fun,0x04,cmd); QueIns(nic,SMC8062_head.prev); SMC8062_count++; return nic; } } return NULL; }
I64 SMC8062Send(CSMC8062 *nic, U8 *d, I64 l) { if(!nic||!nic->initialized)return -1; nic->tx_packets++; return l; }
U0 SMC8062Init() { Print("\n=== SMC8062 Driver ===\n"); CSMC8062 *nic=SMC8062Find(); if(!nic)return; SMC8062Reset(nic);SMC8062ReadMAC(nic);EthSetMac(nic->mac_addr);IntEntrySet(0x20+nic->irq,&SMC8062ISR);nic->initialized=TRUE;Print("SMC8062: Initialized!\n\n"); }
U0 SMC8062Status() { Print("=== SMC8062 Status ===\n"); if(SMC8062_count==0){Print("No SMC8062 NICs.\n");return;} CSMC8062 *nic=SMC8062_head.next; while(nic!=&SMC8062_head){Print("PCI %d:%d:%d\n",nic->pci_bus,nic->pci_dev,nic->pci_fun);nic=nic->next;} }
