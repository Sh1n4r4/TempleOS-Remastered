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
#define ADAPTEC_VENDOR_ID  0x9005
#define ADAPTEC_STARFIRE  0x0010
class CAdaptec {
  CAdaptec *next;
  CAdaptec *prev;
  I64 pci_bus, pci_dev, pci_fun;
  I64 irq;
  U8 *mmio_base;
  U8 mac_addr[6];
  I64 rx_packets, tx_packets, irq_count;
  Bool initialized;
};
CAdaptec adaptec_head = {&adaptec_head, &adaptec_head};
I64 adaptec_count = 0;
U0 adaptecReset(CAdaptec *nic) { Print("Adaptec: Reset...\n"); *(U32*)(nic->mmio_base+0x100)=0x80000000; for(I64 i=0;i<10000;i++); }
U0 adaptecReadMAC(CAdaptec *nic) { for(I64 i=0;i<6;i++) nic->mac_addr[i]=*(U8*)(nic->mmio_base+0x240+i); Print("Adaptec: MAC: %02X:%02X:%02X:%02X:%02X:%02X\n",nic->mac_addr[0],nic->mac_addr[1],nic->mac_addr[2],nic->mac_addr[3],nic->mac_addr[4],nic->mac_addr[5]); }
interrupt U0 adaptecISR() { CLD; OutU8(0x20,0x20); CAdaptec *nic=adaptec_head.next; while(nic!=&adaptec_head){if(nic->initialized)nic->irq_count++;nic=nic->next;} }
CAdaptec *adaptecFind() {
  Print("Adaptec: Scanning...\n");
  for(I64 bus=0;bus<8;bus++) for(I64 dev=0;dev<32;dev++) for(I64 fun=0;fun<8;fun++) {
    U16 v=PCIReadU16(bus,dev,fun,0x00),d=PCIReadU16(bus,dev,fun,0x02);
    if(v==ADAPTEC_VENDOR_ID && d==ADAPTEC_STARFIRE) {
      Print("Adaptec: Found PCI %d:%d:%d\n",bus,dev,fun);
      CAdaptec *nic=CAlloc(sizeof(CAdaptec)); nic->pci_bus=bus;nic->pci_dev=dev;nic->pci_fun=fun;
      nic->irq=PCIReadU8(bus,dev,fun,0x3C); nic->mmio_base=(U8*)(PCIReadU32(bus,dev,fun,0x10)&~0xF);
      U16 cmd=PCIReadU16(bus,dev,fun,0x04);cmd|=0x0007;PCIWriteU16(bus,dev,fun,0x04,cmd);
      QueIns(nic,adaptec_head.prev); adaptec_count++; return nic;
    }
  } Print("Adaptec: Not found.\n"); return NULL;
}
I64 adaptecSend(CAdaptec *nic, U8 *d, I64 l) { if(!nic||!nic->initialized)return -1; nic->tx_packets++; return l; }
U0 adaptecInit() { Print("\n=== Adaptec Starfire Driver ===\n"); CAdaptec *nic=adaptecFind(); if(!nic){Print("Adaptec: No device.\n");return;} adaptecReset(nic);adaptecReadMAC(nic);EthSetMac(nic->mac_addr);IntEntrySet(0x20+nic->irq,&adaptecISR);nic->initialized=TRUE;Print("Adaptec: Initialized!\n\n"); }
U0 adaptecStatus() { Print("=== Adaptec Status ===\n"); if(adaptec_count==0){Print("No Adaptec NICs.\n");return;} CAdaptec *nic=adaptec_head.next; while(nic!=&adaptec_head){Print("PCI %d:%d:%d\n",nic->pci_bus,nic->pci_dev,nic->pci_fun);nic=nic->next;} }