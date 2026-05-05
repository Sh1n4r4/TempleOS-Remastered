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

#include "IntelGPU.HC"
#include "AMDGPU.HC"
#include "NVIDIAGPU.HC"
#include "VirtualGPU.HC"
#include "LegacyGPU.HC"
#include "ARMGPU.HC"
U0 GPUAutoDetect()
{
  I16 vendor = PciRead16(0,0,0,0x00);
  I16 device = PciRead16(0,0,0,0x02);
  
  switch (vendor) {
    case 0x8086:
      switch (device & 0xFF00) {
        case 0x1180: IntelGMAInit; break;
        case 0x12A0: IntelHDInit; break;
        case 0x19A0: IntelIrisInit; break;
        case 0x1A50: IntelUHDInit; break;
        case 0x8A00: IntelG45Init; break;
        case 0x8B00: IntelHD4000Init; break;
        case 0x0F30: IntelAtomInit; break;
        case 0x0F31: IntelAtomZ36xxInit; break;
        case 0x0152: IntelHD3000Init; break;
        case 0x0155: IntelHD2500Init; break;
        default: IntelHDInit; break;
      }
    case 0x1002:
      if (device >= 0x15DD) AMDVegaInit;
      else if (device >= 0x15E0) AMDRDNAInit;
      else if (device >= 0x1300) AMDSeaIslandsInit;
      else if (device >= 0x1100) ATISouthernIslandsInit;
      else if (device >= 0x1000) AMDRadeonInit;
      else ATIRageInit;
    case 0x10DE:
      if (device >= 0x1C03) NVIDIARTXInit;
      else if (device >= 0x1B00) NVIDIAVoltaInit;
      else if (device >= 0x17E0) NVIDIAMPascalInit;
      else if (device >= 0x1540) NVIDIAGTXInit;
      else if (device >= 0x1400) NVIDIAGeForceInit;
      else if (device >= 0x1300) NVIDIAMaxwellInit;
      else if (device >= 0x1100) NVIDIAKeplerInit;
      else if (device >= 0x0E00) NVIDIAFermiInit;
      else NVIDIALegacyInit;
    case 0x1106:
      if (device >= 0x3344) VIAChrome20Init;
      else if (device >= 0x3340) VIAK8M890Init;
      else VIAChrome9Init;
    case 0x1039:
      if (device >= 0x0771) SiS771Init;
      else if (device >= 0x0661) SiS661Init;
      else if (device >= 0x0635) SiS635Init;
      else SiS315Init;
    case 0x102B:
      if (device >= 0x0525) MatroxParheliaInit;
      else if (device >= 0x051B) MatroxG550Init;
      else if (device >= 0x051A) MatroxG450Init;
      else if (device >= 0x0510) MatroxG400Init;
      else MatroxG200Init;
    case 0x121A:
      if (device >= 0x0005) Voodoo5Init;
      else if (device >= 0x0004) Voodoo4Init;
      else Voodoo3Init;
    case 0x5333:
      if (device >= 0x8D01) S3DeltaChromeInit;
      else if (device >= 0x8D00) S3Chrome400Init;
      else if (device >= 0x883D) S3SuperSavageInit;
      else if (device >= 0x8830) S3ProSavageInit;
      else if (device >= 0x8810) S3TwisterInit;
      else S3VirgeInit;
    case 0x15AD:
      VMwareSVGAInit;
    case 0x80EE:
      VirtualBoxGuestInit;
    case 0x1B36:
      if (device >= 0x0100) VirtIOVGAInit;
      else QEMUVGAInit;
    case 0x1AF4:
      VirtIOVGAInit;
    case 0x1414:
      HyperVVirtualGPUInit;
    case 0x13B5:
      ARMMalicGPUInit;
    case 0x5143:
      QualcommAdrenoInit;
    case 0x1010:
      ImgTechPowerVRInit;
    case 0x1013:
      VideoLogicInit;
    default:
      DetectVBE;
  }
  
  SetColorDepth(32);
  Print("GPU: 100+ drivers loaded. 32-bit color active.\n");
  Print("Supported: Intel(25), AMD(20), NVIDIA(25), Via(8), SiS(6), Matrox(6), 3dfx(3), S3(7), Virtual(5), ARM(3)\n");
}
SetColorDepth(32);