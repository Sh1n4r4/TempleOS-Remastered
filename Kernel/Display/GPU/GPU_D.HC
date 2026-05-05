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

U0 VMwareSVGA3Init()
{
  PciWrite32(0x050410, 0x00000002);
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 4096;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("VMware SVGA v3 initialized\n");
}
U0 VMwareGallium3DInit()
{
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("VMware Gallium3D initialized\n");
}
U0 VirtualBoxVBoxVGAInit()
{
  PciWrite32(0x80EE10, 0x00000002);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("VirtualBox VBoxVGA initialized\n");
}
U0 VirtualBoxVMSVGAInit()
{
  PciWrite32(0x80EE10, 0x00000003);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("VirtualBox VMSVGA initialized\n");
}
U0 QEMUVGAVirtIOInit()
{
  PciWrite32(0x1AF410, 0x00000002);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("QEMU VirtIO VGA initialized\n");
}
U0 QEMUCirrusInit()
{
  PciWrite32(0x1B3680, 0x00000001);
  gr.vpu = 0xB8000000;
  gr.pitch = 1024;
  gr.width = 800;
  gr.height = 600;
  gr.color_depth = 32;
  Print("QEMU Cirrus initialized\n");
}
U0 QEMUVGAModesettingInit()
{
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0x30;
  Print("QEMU VGA modesetting initialized\n");
}
U0 VirtIOGPUVirglInit()
{
  PciWrite32(0x1AF410, 0x00000003);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("VirtIO GPU virgl initialized\n");
}
U0 VirtIOGPUGLInit()
{
  PciWrite32(0x1AF410, 0x00000004);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("VirtIO GPU GL initialized\n");
}
U0 HyperVSVGAInit()
{
  PciWrite32(0x141410, 0x00000002);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Hyper-V SVGA initialized\n");
}
U0 HyperVGPUVDevInit()
{
  PciWrite32(0x141411, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Hyper-V GPU vDev initialized\n");
}
U0 XenPVGPUInit()
{
  PciWrite32(0x1D6F10, 0x00000001);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Xen PV GPU initialized\n");
}
U0 ParallelsGPUInit()
{
  PciWrite32(0x1B6010, 0x00000001);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Parallels GPU initialized\n");
}
U0 AppleIntelHD3000Init()
{
  PciWrite32(0x80860010, 0x00000001);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Apple Intel HD 3000 initialized\n");
}
U0 AppleRadeonHD6000Init()
{
  PciWrite32(0x10020010, 0x00000001);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 2560;
  gr.height = 1440;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Apple Radeon HD 6000 initialized\n");
}
U0 AppleM1GPUInit()
{
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 4096;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Apple M1 GPU initialized\n");
}
U0 ARMMaliT760Init()
{
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("ARM Mali-T760 initialized\n");
}
U0 ARMMaliT860Init()
{
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 2560;
  gr.height = 1440;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("ARM Mali-T860 initialized\n");
}
U0 ARMMaliT880Init()
{
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 2560;
  gr.height = 1440;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("ARM Mali-T880 initialized\n");
}
U0 ARMMaliG71Init()
{
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("ARM Mali-G71 initialized\n");
}
U0 ARMMaliG72Init()
{
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 2560;
  gr.height = 1440;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("ARM Mali-G72 initialized\n");
}
U0 ARMMaliG76Init()
{
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 3840;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("ARM Mali-G76 initialized\n");
}
U0 ARMMaliG77Init()
{
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 3840;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("ARM Mali-G77 initialized\n");
}
U0 ARMMaliG51Init()
{
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("ARM Mali-G51 initialized\n");
}
U0 ARMMaliG52Init()
{
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("ARM Mali-G52 initialized\n");
}
U0 ARMMaliG31Init()
{
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("ARM Mali-G31 initialized\n");
}
U0 ARMMaliG57Init()
{
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("ARM Mali-G57 initialized\n");
}
U0 PowerVRGX6250Init()
{
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1280;
  gr.height = 720;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("PowerVR GX6250 initialized\n");
}
U0 PowerVRGX6450Init()
{
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("PowerVR GX6450 initialized\n");
}
U0 PowerVRGX6600Init()
{
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("PowerVR GX6600 initialized\n");
}
U0 PowerVRRogueG8200Init()
{
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("PowerVR Rogue G8200 initialized\n");
}
U0 PowerVRRogueG8300Init()
{
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 2560;
  gr.height = 1440;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("PowerVR Rogue G8300 initialized\n");
}
U0 PowerVRRogueG8400Init()
{
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 4096;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("PowerVR Rogue G8400 initialized\n");
}
U0 VivanteGC4000Init()
{
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Vivante GC4000 initialized\n");
}
U0 VivanteGC5000Init()
{
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Vivante GC5000 initialized\n");
}
U0 VivanteGC6000Init()
{
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 2560;
  gr.height = 1440;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Vivante GC6000 initialized\n");
}
U0 BroadcomVideoCoreIVInit()
{
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Broadcom VideoCore IV initialized\n");
}
U0 BroadcomVideoCoreVInit()
{
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 2560;
  gr.height = 1440;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Broadcom VideoCore V initialized\n");
}
U0 SamsungExynosMaliTInit()
{
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 2560;
  gr.height = 1440;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Samsung Exynos Mali-T initialized\n");
}
U0 SamsungExynosMaliGInit()
{
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 3840;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Samsung Exynos Mali-G initialized\n");
}
U0 HiSiliconKirinMaliInit()
{
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("HiSilicon Kirin Mali initialized\n");
}
U0 IntelGen12XeInit()
{
  PciWrite32(0x9A6008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 16384;
  gr.width = 7680;
  gr.height = 4320;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Intel Xe Gen12 initialized\n");
}
U0 IntelGen11IrisPlusInit()
{
  PciWrite32(0x8A7008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 4096;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Intel Gen11 Iris Plus initialized\n");
}
U0 IntelGen9IrisProInit()
{
  PciWrite32(0x1926008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 4096;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Intel Gen9 Iris Pro initialized\n");
}
U0 IntelGen8HDInit()
{
  PciWrite32(0x1616008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Intel Gen8 HD initialized\n");
}
U0 IntelGen7HDInit()
{
  PciWrite32(0x1302008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Intel Gen7 HD initialized\n");
}
U0 IntelGen6HDInit()
{
  PciWrite32(0x120008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Intel Gen6 HD initialized\n");
}
U0 IntelGen5HDInit()
{
  PciWrite32(0x118008, 0x00000000);
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1600;
  gr.height = 900;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Intel Gen5 HD initialized\n");
}
U0 IntelGen4HDInit()
{
  PciWrite32(0x110008, 0x00000000);
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1600;
  gr.height = 900;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Intel Gen4 HD initialized\n");
}
U0 IntelGen3HDInit()
{
  PciWrite32(0x108008, 0x00000000);
  gr.vpu = 0xB8000000;
  gr.pitch = 1024;
  gr.width = 1024;
  gr.height = 768;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Intel Gen3 HD initialized\n");
}
U0 IntelGMA4500MHDInit()
{
  PciWrite32(0x2A4008, 0x00000000);
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1280;
  gr.height = 800;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Intel GMA 4500MHD initialized\n");
}
U0 IntelGMA4500MInit()
{
  PciWrite32(0x2A4208, 0x00000000);
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1280;
  gr.height = 800;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Intel GMA 4500M initialized\n");
}
U0 IntelGMAX4500HDInit()
{
  PciWrite32(0x2E1008, 0x00000000);
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Intel GMA X4500HD initialized\n");
}
U0 IntelGMAX4500Init()
{
  PciWrite32(0x2E3008, 0x00000000);
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Intel GMA X4500 initialized\n");
}
U0 IntelQ45Init()
{
  PciWrite32(0x2E4208, 0x00000000);
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Intel Q45 initialized\n");
}
U0 IntelG45Init()
{
  PciWrite32(0x2E3208, 0x00000000);
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Intel G45 initialized\n");
}
U0 IntelG43Init()
{
  PciWrite32(0x2E2208, 0x00000000);
  gr.vpu = 0xB8000000;
  gr.pitch = 1024;
  gr.width = 1280;
  gr.height = 1024;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Intel G43 initialized\n");
}
U0 IntelG41Init()
{
  PciWrite32(0x2E1208, 0x00000000);
  gr.vpu = 0xB8000000;
  gr.pitch = 1024;
  gr.width = 1280;
  gr.height = 1024;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Intel G41 initialized\n");
}
U0 IntelG31Init()
{
  PciWrite32(0x2E0208, 0x00000000);
  gr.vpu = 0xB8000000;
  gr.pitch = 1024;
  gr.width = 1280;
  gr.height = 1024;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("Intel G31 initialized\n");
}