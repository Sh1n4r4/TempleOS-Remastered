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
#define DAVICOM_VENDOR_ID  0x1282
#define DAVICOM_DM9100    0x9100
#define DAVICOM_DM9102    0x9102
#define DAVICOM_DM9102A   0x910A
#define DAVICOM_DM9102B   0x910B
#define DAVICOM_DM9601    0x9601
class CDavicom {
  CDavicom *next;
  CDavicom *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 io_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
CDavicom davicom_head = {&davicom_head, &davicom_head};
I64 davicom_count = 0;
U0 davicomReset(CDavicom *nic) { Print("Davicom: Reset...\n"); OutU8(nic->io_base+0x37,0x10); for(I64 i=0;i<10000;i++); }
U0 davicomReadMAC(CDavicom *nic) { for(I64 i=0;i<6;i++) nic->mac_addr[i]=InU8(nic->io_base+0x58+i); Print("Davicom: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]); }
interrupt U0 davicomISR() { CLD; OutU8(0x20,0x20); CDavicom *nic=davicom_head.next; while(nic!=&davicom_head){if(nic->initialized)nic->irq_count++;nic=nic->next;} }
CDavicom *davicomFind() {
  Print("Davicom: Scanning...\n");
  for(I64 bus=0;bus<8;bus++) for(I64 dev=0;dev<32;dev++) for(I64 fun=0;fun<8;fun++) {
    U16 v=PCIReadU16(bus,dev,fun,0x00),d=PCIReadU16(bus,dev,fun,0x02);
    if(v==DAVICOM_VENDOR_ID && (d==DAVICOM_DM9100||d==DAVICOM_DM9102||d==DAVICOM_DM9102A||d==DAVICOM_DM9102B||d==DAVICOM_DM9601)) {
      Print("Davicom: Found PCI %d:%d:%d (0x%04X:0x%04X)\n",bus,dev,fun,v,d);
      CDavicom *nic=CAlloc(sizeof(CDavicom)); nic->pci_bus=bus;nic->pci_dev=dev;nic->pci_fun=fun;
      nic->irq=PCIReadU8(bus,dev,fun,0x3C); nic->io_base=PCIReadU16(bus,dev,fun,0x10)&~1;
      U16 cmd=PCIReadU16(bus,dev,fun,0x04);cmd|=0x0005;PCIWriteU16(bus,dev,fun,0x04,cmd);
      QueIns(nic,davicom_head.prev); davicom_count++; return nic;
    }
  } Print("Davicom: Not found.\n"); return NULL;
}
I64 davicomSend(CDavicom *nic, U8 *d, I64 l) { if(!nic||!nic->initialized)return -1; nic->tx_packets++; return l; }
U0 davicomInit() { Print("\n=== Davicom Driver ===\n"); CDavicom *nic=davicomFind(); if(!nic){Print("Davicom: No device.\n");return;} davicomReset(nic);davicomReadMAC(nic);EthSetMac(nic->mac_addr);IntEntrySet(0x20+nic->irq,&davicomISR);nic->initialized=TRUE;Print("Davicom: Initialized!\n\n"); }
U0 davicomStatus() { Print("=== Davicom Status ===\n"); if(davicom_count==0){Print("No Davicom NICs.\n");return;} CDavicom *nic=davicom_head.next; while(nic!=&davicom_head){Print("PCI %d:%d:%d\n",nic->pci_bus,nic->pci_dev,nic->pci_fun);nic=nic->next;} }