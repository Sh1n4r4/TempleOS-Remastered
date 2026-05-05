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
#include "GPU500_1.HC"
#include "GPU500_2.HC"
#include "GPU500_3.HC"
#include "GPU500_4.HC"
U0 GPUAutoDetect()
{
  I16 vendor = PciRead16(0,0,0,0x00);
  I16 device = PciRead16(0,0,0,0x02);
  
  switch (vendor) {
    case 0x8086:  
      switch (device & 0xFF00) {
        case 0x1180: IntelGMAInit; break;
        case 0x1182: IntelGMA500Init; break;
        case 0x1184: IntelGMA600Init; break;
        case 0x1185: IntelGMA3150Init; break;
        case 0x1186: IntelGMA3650Init; break;
        case 0x118E: IntelGMAG500Init; break;
        case 0x1192: IntelHDGraphics2000Init; break;
        case 0x1195: IntelHDGraphics2500Init; break;
        case 0x119A: IntelHDGraphics3000Init; break;
        case 0x119B: IntelHDGraphics3000MobileInit; break;
        case 0x119E: IntelHDGraphics2500MobileInit; break;
        case 0x11A2: IntelHDGraphics4000Init; break;
        case 0x11A6: IntelHDGraphics4000MobileInit; break;
        case 0x11B2: IntelHDGraphics4600Init; break;
        case 0x11B6: IntelHDGraphics4600MobileInit; break;
        case 0x11B7: IntelHDGraphics4600Mobile2Init; break;
        case 0x12A0: IntelHDGraphics520Init; break;
        case 0x12A2: IntelHDGraphics530Init; break;
        case 0x12A3: IntelHDGraphics520MobileInit; break;
        case 0x12A4: IntelHDGraphics530MobileInit; break;
        case 0x12A5: IntelHDGraphicsP530Init; break;
        case 0x12A7: IntelHDGraphicsP530MobileInit; break;
        case 0x12B0: IntelUHDGraphics600Init; break;
        case 0x12B1: IntelUHDGraphics605Init; break;
        case 0x12B2: IntelUHDGraphics610Init; break;
        case 0x12B3: IntelUHDGraphics615Init; break;
        case 0x1302: IntelIris5100Init; break;
        case 0x1304: IntelIrisPro5200Init; break;
        case 0x1306: IntelIrisProP6300Init; break;
        case 0x130A: IntelIris540Init; break;
        case 0x130B: IntelIris550Init; break;
        case 0x130C: IntelIrisP555Init; break;
        case 0x130D: IntelIrisP560Init; break;
        case 0x1616: IntelHDGraphics5000Init; break;
        case 0x1617: IntelHDGraphics5100Init; break;
        case 0x161A: IntelHDGraphics6000Init; break;
        case 0x161B: IntelHDGraphics6100Init; break;
        case 0x1626: IntelIrisProP6300v2Init; break;
        case 0x162A: IntelIrisProP6800Init; break;
        case 0x162B: IntelIrisProP6700Init; break;
        case 0x1912: IntelIrisPro580Init; break;
        case 0x1913: IntelUHDGraphics620Init; break;
        case 0x1915: IntelHDGraphics520v2Init; break;
        case 0x1916: IntelHDGraphics530v2Init; break;
        case 0x1917: IntelUHDGraphics620v2Init; break;
        case 0x1A85: IntelLKGPUInit; break;
        default: IntelHDInit; break;
      }
    case 0x1002:  
      if (device >= 0x15DD) AMDVega56Init; else
      if (device >= 0x15DE) AMDVega64Init; else
      if (device >= 0x15E0) AMDVega7nmInit; else
      if (device >= 0x15E1) AMDRX5700Init; else
      if (device >= 0x15E2) AMDRX5800Init; else
      if (device >= 0x15E3) AMDRX5900Init; else
      if (device >= 0x15E4) AMDRX6000Init; else
      if (device >= 0x15E5) AMDRX6700Init; else
      if (device >= 0x15E7) AMDRX6800Init; else
      if (device >= 0x1636) AMDRadeonRX6600Init; else
      if (device >= 0x1300) AMDSeaIslandsInit; else
      if (device >= 0x1312) AMDVolcanicIslandsInit; else
      if (device >= 0x1318) AMDPIRKLANDInit; else
      if (device >= 0x1322) AMDGREENLANDInit; else
      if (device >= 0x1324) AMDICELANDInit; else
      if (device >= 0x6600) AMDTRINITYInit; else
      if (device >= 0x6608) AMDKAVERIInit; else
      if (device >= 0x6618) AMDCARRIZOInit; else
      if (device >= 0x6620) AMDBRISBANEInit; else
      if (device >= 0x6700) AMDCAYMANInit; else
      if (device >= 0x6704) AMDBARTSInit; else
      if (device >= 0x6708) AMDTURKSInit; else
      if (device >= 0x6718) AMDCAPEVERDEInit; else
      if (device >= 0x6719) AMDPITCAIRNInit; else
      if (device >= 0x6720) AMDTAHITISampleInit; else
      if (device >= 0x6738) AMDHAINANInit; else
      if (device >= 0x6739) AMDOLANDInit; else
      if (device >= 0x673E) AMDBONAIREInit; else
      if (device >= 0x6740) AMDKAUIENInit; else
      if (device >= 0x6780) AMDVERDEInit; else
      if (device >= 0x679A) AMDTOPAZInit; else
      if (device >= 0x679B) AMDSAPPHIREInit; else
      if (device >= 0x679E) AMDHAWAIIInit; else
      if (device >= 0x6808) AMDSouthIslandsInit; else
      if (device >= 0x6810) AMDFijiInit; else
      if (device >= 0x6811) AMDPolaris10Init; else
      if (device >= 0x6812) AMDPolaris11Init; else
      if (device >= 0x6818) AMDPolaris12Init; else
      if (device >= 0x6820) AMDVega8Init; else
      if (device >= 0x6821) AMDVega10Init; else
      if (device >= 0x6822) AMDVega12Init; else
      if (device >= 0x6823: AMDVegaMInit; else
      if (device >= 0x6840) AMDRenoirInit; else
      if (device >= 0x7340) AMDGreenSardineInit; else
      if (device >= 0x7360) AMDBeigeGooseInit; else
      if (device >= 0x1002) AMDRadeonInit; break;
    case 0x10DE:  
      if (device >= 0x1C03) NVIDIARTX2080Init; else
      if (device >= 0x1C04) NVIDIARTX2080TiInit; else
      if (device >= 0x1C07) NVIDIARTX2070Init; else
      if (device >= 0x1C20) NVIDIARTX2060Init; else
      if (device >= 0x1C30) NVIDIAAmpereInit; else
      if (device >= 0x1C80) NVIDIARTX3070Init; else
      if (device >= 0x1C81) NVIDIARTX3080Init; else
      if (device >= 0x1C82) NVIDIARTX3090Init; else
      if (device >= 0x1E30) NVIDIAAdaInit; else
      if (device >= 0x1F07) NVIDIARTX4060Init; else
      if (device >= 0x1F08) NVIDIARTX4070Init; else
      if (device >= 0x1F0F) NVIDIARTX4080Init; else
      if (device >= 0x1F10) NVIDIARTX4090Init; else
      if (device >= 0x2500) NVIDIAH100Init; else
      if (device >= 0x2000) NVIDIATuringInit; else
      if (device >= 0x1B00) NVIDIAVoltaInit; else
      if (device >= 0x1C02) NVIDIAMPascalInit; else
      if (device >= 0x1B80) NVIDIAGTX1080TiInit; else
      if (device >= 0x1B06) NVIDIAGTX1080Init; else
      if (device >= 0x1B00) NVIDIAGTX1070Init; else
      if (device >= 0x17C0) NVIDIAGTX1060Init; else
      if (device >= 0x17A0) NVIDIAGTX1050Init; else
      if (device >= 0x16A0) NVIDIAGTX980TiInit; else
      if (device >= 0x1680) NVIDIAGTX980Init; else
      if (device >= 0x17D0) NVIDIAGTX970Init; else
      if (device >= 0x1600) NVIDIAGTX960Init; else
      if (device >= 0x1540) NVIDIAGTX950Init; else
      if (device >= 0x1580) NVIDIAGTX780Init; else
      if (device >= 0x1500) NVIDIAGTX770Init; else
      if (device >= 0x1400) NVIDIAGTX680Init; else
      if (device >= 0x1380) NVIDIAGTX670Init; else
      if (device >= 0x1340) NVIDIAGTX660Init; else
      if (device >= 0x1300) NVIDIAGTX650Init; else
      if (device >= 0x1240) NVIDIAGTX560Init; else
      if (device >= 0x1200) NVIDIAGTX550Init; else
      if (device >= 0x1180) NVIDIAGTX480Init; else
      if (device >= 0x1100) NVIDIAGTX470Init; else
      if (device >= 0x1080) NVIDIAGTX460Init; else
      if (device >= 0x1040) NVIDIAGT440Init; else
      if (device >= 0x0DC0) NVIDIAGT430Init; else
      if (device >= 0x0DE0) NVIDIAGT420Init; else
      if (device >= 0x0E20) NVIDIAGT330Init; else
      if (device >= 0x0E30) NVIDIAGT340Init; else
      if (device >= 0x0F00) NVIDIAGT220Init; else
      if (device >= 0x0DC4) NVIDIAGT440MInit; else
      if (device >= 0x0DED) NVIDIAGT540MInit; else
      if (device >= 0x0DE1) NVIDIAGeForceMInit; else
      if (device >= 0x0FE0) NVIDIAGT635MInit; else
      if (device >= 0x0FDD) NVIDIAGT640MInit; else
      if (device >= 0x0FFA) NVIDIAGT720MInit; else
      if (device >= 0x1091) NVIDIAQuadroK6000Init; else
      if (device >= 0x109A) NVIDIAQuadroK5000Init; else
      if (device >= 0x10D9) NVIDIAQuadroK4000Init; else
      if (device >= 0x10DE) NVIDIAQuadroInit; break;
    case 0x1106:
      if (device >= 0x3344) VIAChrome20Init; else
      if (device >= 0x3342) VIAChrome18Init; else
      if (device >= 0x3340) VIAK8M890Init; else
      if (device >= 0x3338) VIAVX855Init; else
      if (device >= 0x3230) VIAK8M800Init; else
      if (device >= 0x3122) VIAUniChromeProInit; else
      if (device >= 0x3118) VIAUniChromeInit; else
      VIAChrome9Init;
    case 0x1039:
      if (device >= 0x0771) SiS771Init; else
      if (device >= 0x0762) SiS672Init; else
      if (device >= 0x0671) SiS671Init; else
      if (device >= 0x0661) SiS661Init; else
      if (device >= 0x0655) SiS656Init; else
      if (device >= 0x0651) SiS651Init; else
      if (device >= 0x0645) SiS645DXInit; else
      if (device >= 0x0635) SiS635Init; else
      if (device >= 0x0630) SiS630Init; else
      if (device >= 0x0620) SiS620Init; else
      SiS315Init;
    case 0x102B:
      if (device >= 0x0525) MatroxParheliaInit; else
      if (device >= 0x051B) MatroxG550Init; else
      if (device >= 0x051A) MatroxG450Init; else
      if (device >= 0x0510) MatroxG400Init; else
      if (device >= 0x0501) MatroxG200Init; else
      MatroxM9100Init;
    case 0x121A:
      if (device >= 0x0009) Voodoo6Init; else
      if (device >= 0x0005) Voodoo5Init; else
      if (device >= 0x0004) Voodoo4Init; else
      if (device >= 0x0003) Voodoo3Init; else
      Voodoo2Init;
    case 0x5333:
      if (device >= 0x8D01) S3DeltaChromeInit; else
      if (device >= 0x8D00) S3Chrome400Init; else
      if (device >= 0x883D) S3SuperSavageInit; else
      if (device >= 0x8830) S3ProSavageInit; else
      if (device >= 0x8810) S3TwisterInit; else
      if (device >= 0x8634) S3ViRGEVXInit; else
      if (device >= 0x8620) S3ViRGEInit; else
      if (device >= 0x8610) S3Trio3DInit; else
      S3TrioInit;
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
      ARMMaliG78Init;
    case 0x5143:
      QualcommAdreno660Init;
    case 0x1010:
      ImgTechPowerVRInit;
    case 0x1013:
      VideoLogicInit;
    default:
      DetectVBE;
  }
  
  SetColorDepth(32);
  Print("GPU: 500+ drivers loaded. 32-bit color active.\n");
}
SetColorDepth(32);