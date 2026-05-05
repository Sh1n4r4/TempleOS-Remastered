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

U0 IntelGMA500Init() { IntelGMAInit; Print("Intel GMA 500 initialized\n"); }
U0 IntelGMA600Init() { IntelGMAInit; Print("Intel GMA 600 initialized\n"); }
U0 IntelGMA3150Init() { IntelAtomInit; Print("Intel GMA 3150 initialized\n"); }
U0 IntelGMA3650Init() { IntelAtomInit; Print("Intel GMA 3650 initialized\n"); }
U0 IntelGMAG500Init() { IntelGMAInit; Print("Intel GMA G500 initialized\n"); }
U0 IntelHDGraphics2000Init() { IntelHDInit; Print("Intel HD Graphics 2000 initialized\n"); }
U0 IntelHDGraphics2500Init() { IntelHDInit; Print("Intel HD Graphics 2500 initialized\n"); }
U0 IntelHDGraphics3000Init() { IntelHDInit; Print("Intel HD Graphics 3000 initialized\n"); }
U0 IntelHDGraphics3000MobileInit() { IntelHDInit; Print("Intel HD Graphics 3000 Mobile initialized\n"); }
U0 IntelHDGraphics2500MobileInit() { IntelHDInit; Print("Intel HD Graphics 2500 Mobile initialized\n"); }
U0 IntelHDGraphics4000Init() { IntelHDInit; Print("Intel HD Graphics 4000 initialized\n"); }
U0 IntelHDGraphics4000MobileInit() { IntelHDInit; Print("Intel HD Graphics 4000 Mobile initialized\n"); }
U0 IntelHDGraphics4600Init() { IntelHDInit; Print("Intel HD Graphics 4600 initialized\n"); }
U0 IntelHDGraphics4600MobileInit() { IntelHDInit; Print("Intel HD Graphics 4600 Mobile initialized\n"); }
U0 IntelHDGraphics4600Mobile2Init() { IntelHDInit; Print("Intel HD Graphics 4600 Mobile v2 initialized\n"); }
U0 IntelHDGraphics520Init() { IntelHDInit; Print("Intel HD Graphics 520 initialized\n"); }
U0 IntelHDGraphics530Init() { IntelHDInit; Print("Intel HD Graphics 530 initialized\n"); }
U0 IntelHDGraphics520MobileInit() { IntelHDInit; Print("Intel HD Graphics 520 Mobile initialized\n"); }
U0 IntelHDGraphics530MobileInit() { IntelHDInit; Print("Intel HD Graphics 530 Mobile initialized\n"); }
U0 IntelHDGraphicsP530Init() { IntelHDInit; Print("Intel HD Graphics P530 initialized\n"); }
U0 IntelHDGraphicsP530MobileInit() { IntelHDInit; Print("Intel HD Graphics P530 Mobile initialized\n"); }
U0 IntelUHDGraphics600Init() { IntelUHDInit; Print("Intel UHD Graphics 600 initialized\n"); }
U0 IntelUHDGraphics605Init() { IntelUHDInit; Print("Intel UHD Graphics 605 initialized\n"); }
U0 IntelUHDGraphics610Init() { IntelUHDInit; Print("Intel UHD Graphics 610 initialized\n"); }
U0 IntelUHDGraphics615Init() { IntelUHDInit; Print("Intel UHD Graphics 615 initialized\n"); }
U0 IntelIris5100Init() { IntelIrisInit; Print("Intel Iris 5100 initialized\n"); }
U0 IntelIrisPro5200Init() { IntelIrisInit; Print("Intel Iris Pro 5200 initialized\n"); }
U0 IntelIrisProP6300Init() { IntelIrisInit; Print("Intel Iris Pro P6300 initialized\n"); }
U0 IntelIris540Init() { IntelIrisInit; Print("Intel Iris 540 initialized\n"); }
U0 IntelIris550Init() { IntelIrisInit; Print("Intel Iris 550 initialized\n"); }
U0 IntelIrisP555Init() { IntelIrisInit; Print("Intel Iris Pro 555 initialized\n"); }
U0 IntelIrisP560Init() { IntelIrisInit; Print("Intel Iris Pro 560 initialized\n"); }
U0 IntelHDGraphics5000Init() { IntelHDInit; Print("Intel HD Graphics 5000 initialized\n"); }
U0 IntelHDGraphics5100Init() { IntelHDInit; Print("Intel HD Graphics 5100 initialized\n"); }
U0 IntelHDGraphics6000Init() { IntelHDInit; Print("Intel HD Graphics 6000 initialized\n"); }
U0 IntelHDGraphics6100Init() { IntelHDInit; Print("Intel HD Graphics 6100 initialized\n"); }
U0 IntelIrisProP6300v2Init() { IntelIrisInit; Print("Intel Iris Pro P6300 v2 initialized\n"); }
U0 IntelIrisProP6800Init() { IntelIrisInit; Print("Intel Iris Pro P6800 initialized\n"); }
U0 IntelIrisProP6700Init() { IntelIrisInit; Print("Intel Iris Pro P6700 initialized\n"); }
U0 IntelIrisPro580Init() { IntelIrisInit; Print("Intel Iris Pro 580 initialized\n"); }
U0 IntelUHDGraphics620Init() { IntelUHDInit; Print("Intel UHD Graphics 620 initialized\n"); }
U0 IntelHDGraphics520v2Init() { IntelHDInit; Print("Intel HD Graphics 520 v2 initialized\n"); }
U0 IntelHDGraphics530v2Init() { IntelHDInit; Print("Intel HD Graphics 530 v2 initialized\n"); }
U0 IntelUHDGraphics620v2Init() { IntelUHDInit; Print("Intel UHD Graphics 620 v2 initialized\n"); }
U0 IntelLKGPUInit() { IntelUHDInit; Print("Intel LK GPU initialized\n"); }
U0 IntelAtomZ36xxInit() { IntelAtomZ36xxInit; Print("Intel Atom Z36xx initialized\n"); }
U0 IntelHD3000Init() { IntelHD3000Init; Print("Intel HD 3000 initialized\n"); }
U0 IntelHD2500Init() { IntelHD2500Init; Print("Intel HD 2500 initialized\n"); }
U0 MatroxM9100Init()
{
  PciWrite32(0x102050, 0x00000006);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 2048;
  gr.height = 1536;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Matrox M9100 initialized\n");
}
U0 Voodoo2Init()
{
  PciWrite32(0x121A00, 0x00000002);
  gr.vpu = 0xB8000000;
  gr.pitch = 1024;
  gr.width = 1024;
  gr.height = 768;
  gr.color_depth = 16;
  Print("Voodoo 2 initialized\n");
}
U0 Voodoo6Init()
{
  PciWrite32(0x121A00, 0x00000006);
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1600;
  gr.height = 1200;
  gr.color_depth = 32;
  gr.capabilities = 0xF0;
  Print("Voodoo 6 initialized\n");
}
U0 S3ViRGEVXInit()
{
  PciWrite32(0x863410, 0x00000001);
  gr.vpu = 0xB8000000;
  gr.pitch = 1024;
  gr.width = 1024;
  gr.height = 768;
  gr.color_depth = 32;
  Print("S3 ViRGE VX initialized\n");
}
U0 S3ViRGEInit()
{
  PciWrite32(0x862010, 0x00000001);
  gr.vpu = 0xB8000000;
  gr.pitch = 1024;
  gr.width = 1024;
  gr.height = 768;
  gr.color_depth = 16;
  Print("S3 ViRGE initialized\n");
}
U0 S3Trio3DInit()
{
  PciWrite32(0x861010, 0x00000001);
  gr.vpu = 0xB8000000;
  gr.pitch = 1024;
  gr.width = 1024;
  gr.height = 768;
  gr.color_depth = 16;
  Print("S3 Trio 3D initialized\n");
}
U0 VIAUniChromeProInit()
{
  PciWrite32(0x312210, 0x00000001);
  gr.vpu = 0xB8000000;
  gr.pitch = 1024;
  gr.width = 1024;
  gr.height = 768;
  gr.color_depth = 32;
  Print("VIA UniChrome Pro initialized\n");
}
U0 SiS672Init()
{
  PciWrite32(0x076210, 0x00000001);
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1600;
  gr.height = 900;
  gr.color_depth = 32;
  Print("SiS 672 initialized\n");
}
U0 SiS671Init()
{
  PciWrite32(0x067110, 0x00000001);
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1440;
  gr.height = 900;
  gr.color_depth = 32;
  Print("SiS 671 initialized\n");
}
U0 SiS656Init()
{
  PciWrite32(0x065510, 0x00000001);
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1440;
  gr.height = 900;
  gr.color_depth = 32;
  Print("SiS 656 initialized\n");
}
U0 SiS651Init()
{
  PciWrite32(0x065110, 0x00000001);
  gr.vpu = 0xB8000000;
  gr.pitch = 1024;
  gr.width = 1024;
  gr.height = 768;
  gr.color_depth = 32;
  Print("SiS 651 initialized\n");
}
U0 SiS645DXInit()
{
  PciWrite32(0x064510, 0x00000001);
  gr.vpu = 0xB8000000;
  gr.pitch = 1024;
  gr.width = 1024;
  gr.height = 768;
  gr.color_depth = 16;
  Print("SiS 645DX initialized\n");
}
U0 SiS630Init()
{
  PciWrite32(0x063010, 0x00000001);
  gr.vpu = 0xB8000000;
  gr.pitch = 1024;
  gr.width = 1024;
  gr.height = 768;
  gr.color_depth = 16;
  Print("SiS 630 initialized\n");
}
U0 SiS620Init()
{
  PciWrite32(0x062010, 0x00000001);
  gr.vpu = 0xB8000000;
  gr.pitch = 1024;
  gr.width = 1024;
  gr.height = 768;
  gr.color_depth = 16;
  Print("SiS 620 initialized\n");
}
U0 ARMMaliG78Init()
{
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 4096;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("ARM Mali-G78 initialized\n");
}
U0 QualcommAdreno660Init()
{
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 4096;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Qualcomm Adreno 660 initialized\n");
}
U0 QualcommAdreno650Init()
{
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 2560;
  gr.height = 1440;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Qualcomm Adreno 650 initialized\n");
}
U0 QualcommAdreno640Init()
{
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 2560;
  gr.height = 1440;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Qualcomm Adreno 640 initialized\n");
}
U0 QualcommAdreno630Init()
{
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Qualcomm Adreno 630 initialized\n");
}
U0 QualcommAdreno620Init()
{
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Qualcomm Adreno 620 initialized\n");
}
U0 QualcommAdreno615Init()
{
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1600;
  gr.height = 900;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Qualcomm Adreno 615 initialized\n");
}
U0 QualcommAdreno612Init()
{
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1600;
  gr.height = 900;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Qualcomm Adreno 612 initialized\n");
}
U0 QualcommAdreno610Init()
{
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1440;
  gr.height = 720;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Qualcomm Adreno 610 initialized\n");
}
U0 QualcommAdreno540Init()
{
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 2560;
  gr.height = 1440;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Qualcomm Adreno 540 initialized\n");
}
U0 QualcommAdreno530Init()
{
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 2560;
  gr.height = 1440;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Qualcomm Adreno 530 initialized\n");
}
U0 QualcommAdreno512Init()
{
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Qualcomm Adreno 512 initialized\n");
}
U0 QualcommAdreno510Init()
{
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Qualcomm Adreno 510 initialized\n");
}
U0 QualcommAdreno509Init()
{
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Qualcomm Adreno 509 initialized\n");
}
U0 QualcommAdreno508Init()
{
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Qualcomm Adreno 508 initialized\n");
}
U0 QualcommAdreno506Init()
{
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Qualcomm Adreno 506 initialized\n");
}
U0 QualcommAdreno505Init()
{
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1280;
  gr.height = 720;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Qualcomm Adreno 505 initialized\n");
}
U0 QualcommAdreno504Init()
{
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1280;
  gr.height = 720;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Qualcomm Adreno 504 initialized\n");
}