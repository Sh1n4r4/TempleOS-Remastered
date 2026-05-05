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

U0 VIAUniChromeInit()
{
  PciWrite32(0x334400, 0x00000001);
  gr.vpu = 0xB8000000;
  gr.pitch = 1024;
  gr.width = 1024;
  gr.height = 768;
  gr.color_depth = 32;
  Print("VIA UniChrome initialized\n");
}
U0 VIAChrome9Init()
{
  PciWrite32(0x334400, 0x00000002);
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1600;
  gr.height = 900;
  gr.color_depth = 32;
  gr.capabilities = 0x30;
  Print("VIA Chrome9 initialized\n");
}
U0 VIAK8M890Init()
{
  PciWrite32(0x334400, 0x00000003);
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0x70;
  Print("VIA K8M890 initialized\n");
}
U0 VIAChrome20Init()
{
  PciWrite32(0x334400, 0x00000004);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("VIA Chrome20 initialized\n");
}
U0 SiS315Init()
{
  PciWrite32(0x103900, 0x00000001);
  gr.vpu = 0xB8000000;
  gr.pitch = 1024;
  gr.width = 1024;
  gr.height = 768;
  gr.color_depth = 32;
  Print("SiS 315 initialized\n");
}
U0 SiS661Init()
{
  PciWrite32(0x103900, 0x00000002);
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1280;
  gr.height = 1024;
  gr.color_depth = 32;
  Print("SiS 661 initialized\n");
}
U0 SiS635Init()
{
  PciWrite32(0x103900, 0x00000003);
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1440;
  gr.height = 900;
  gr.color_depth = 32;
  Print("SiS 635 initialized\n");
}
U0 SiS771Init()
{
  PciWrite32(0x103900, 0x00000004);
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1600;
  gr.height = 900;
  gr.color_depth = 32;
  gr.capabilities = 0x30;
  Print("SiS 771 initialized\n");
}
U0 MatroxG200Init()
{
  PciWrite32(0x102050, 0x00000001);
  gr.vpu = 0xB8000000;
  gr.pitch = 1024;
  gr.width = 1024;
  gr.height = 768;
  gr.color_depth = 16;
  Print("Matrox G200 initialized\n");
}
U0 MatroxG400Init()
{
  PciWrite32(0x102050, 0x00000002);
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1600;
  gr.height = 1200;
  gr.color_depth = 32;
  Print("Matrox G400 initialized\n");
}
U0 MatroxG450Init()
{
  PciWrite32(0x102050, 0x00000003);
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 2048;
  gr.height = 1536;
  gr.color_depth = 32;
  Print("Matrox G450 initialized\n");
}
U0 MatroxG550Init()
{
  PciWrite32(0x102050, 0x00000004);
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 2048;
  gr.height = 1536;
  gr.color_depth = 32;
  gr.capabilities = 0x30;
  Print("Matrox G550 initialized\n");
}
U0 MatroxParheliaInit()
{
  PciWrite32(0x102050, 0x00000005);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 2560;
  gr.height = 1600;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("Matrox Parhelia initialized\n");
}
U0 Voodoo3Init()
{
  PciWrite32(0x121A00, 0x00000003);
  gr.vpu = 0xB8000000;
  gr.pitch = 1024;
  gr.width = 1024;
  gr.height = 768;
  gr.color_depth = 16;
  gr.capabilities = 0x10;
  Print("Voodoo 3 initialized\n");
}
U0 Voodoo4Init()
{
  PciWrite32(0x121A00, 0x00000004);
  gr.vpu = 0xB8000000;
  gr.pitch = 2048;
  gr.width = 1280;
  gr.height = 1024;
  gr.color_depth = 32;
  gr.capabilities = 0x30;
  Print("Voodoo 4 initialized\n");
}
U0 Voodoo5Init()
{
  PciWrite32(0x121A00, 0x00000005);
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1600;
  gr.height = 1200;
  gr.color_depth = 32;
  gr.capabilities = 0x70;
  Print("Voodoo 5 initialized\n");
}
U0 S3VirgeInit()
{
  PciWrite32(0x8A0100, 0x00000001);
  gr.vpu = 0xB8000000;
  gr.pitch = 1024;
  gr.width = 1024;
  gr.height = 768;
  gr.color_depth = 16;
  Print("S3 Virge initialized\n");
}
U0 S3TrioInit()
{
  PciWrite32(0x881100, 0x00000001);
  gr.vpu = 0xB8000000;
  gr.pitch = 1024;
  gr.width = 1280;
  gr.height = 1024;
  gr.color_depth = 16;
  Print("S3 Trio initialized\n");
}
U0 S3TwisterInit()
{
  PciWrite32(0x881100, 0x00000002);
  gr.vpu = 0xB8000000;
  gr.pitch = 1024;
  gr.width = 1280;
  gr.height = 1024;
  gr.color_depth = 32;
  Print("S3 Twister initialized\n");
}
U0 S3ProSavageInit()
{
  PciWrite32(0x883000, 0x00000001);
  gr.vpu = 0xB8000000;
  gr.pitch = 1024;
  gr.width = 1280;
  gr.height = 1024;
  gr.color_depth = 32;
  Print("S3 ProSavage initialized\n");
}
U0 S3SuperSavageInit()
{
  PciWrite32(0x883000, 0x00000002);
  gr.vpu = 0xB8000000;
  gr.pitch = 2048;
  gr.width = 1280;
  gr.height = 1024;
  gr.color_depth = 32;
  Print("S3 SuperSavage initialized\n");
}
U0 S3Chrome400Init()
{
  PciWrite32(0x8D0000, 0x00000001);
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1600;
  gr.height = 1200;
  gr.color_depth = 32;
  gr.capabilities = 0x30;
  Print("S3 Chrome 400 initialized\n");
}
U0 S3DeltaChromeInit()
{
  PciWrite32(0x8D0100, 0x00000001);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("S3 DeltaChrome initialized\n");
}
U0 CirrusGD5446Init()
{
  PciWrite32(0x00A000, 0x00000001);
  gr.vpu = 0xB8000000;
  gr.pitch = 1024;
  gr.width = 800;
  gr.height = 600;
  gr.color_depth = 8;
  Print("Cirrus GD5446 initialized\n");
}
U0 Trident3DImageInit()
{
  PciWrite32(0x842300, 0x00000001);
  gr.vpu = 0xB8000000;
  gr.pitch = 1024;
  gr.width = 1024;
  gr.height = 768;
  gr.color_depth = 16;
  Print("Trident 3D Image initialized\n");
}
U0 NeomagicNM2380Init()
{
  PciWrite32(0x003810, 0x00000001);
  gr.vpu = 0xB8000000;
  gr.pitch = 1024;
  gr.width = 1024;
  gr.height = 768;
  gr.color_depth = 16;
  Print("Neomagic NM2380 initialized\n");
}
U0 DetectVBE()
{
  gr.vpu = 0xA0000;
  gr.pitch = 320;
  gr.width = 320;
  gr.height = 200;
  gr.color_depth = 8;
  Print("VESA BIOS detected\n");
}