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

U0 AMDRadeonInit()
{
  PciWrite32(0x100200, 0x00000001);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("AMD Radeon HD initialized\n");
}
U0 AMDVegaInit()
{
  PciWrite32(0x15DD10, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 4096;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("AMD Vega initialized\n");
}
U0 AMDRDNAInit()
{
  PciWrite32(0x15E010, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 10240;
  gr.width = 5120;
  gr.height = 2880;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("AMD RDNA (RX 5000) initialized\n");
}
U0 AMDSeaIslandsInit()
{
  PciWrite32(0x130010, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 3840;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("AMD Sea Islands initialized\n");
}
U0 ATISouthernIslandsInit()
{
  PciWrite32(0x110010, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 2560;
  gr.height = 1440;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("ATI Southern Islands initialized\n");
}
U0 ATIRadeonInit()
{
  PciWrite32(0x100200, 0x00000001);
  gr.vpu = 0xB0000000;
  gr.pitch = 2048;
  gr.width = 1600;
  gr.height = 900;
  gr.color_depth = 32;
  gr.capabilities = 0x30;
  Print("ATI Radeon initialized\n");
}
U0 ATIRageInit()
{
  PciWrite32(0x475000, 0x00000001);
  gr.vpu = 0xB8000000;
  gr.pitch = 1024;
  gr.width = 800;
  gr.height = 600;
  gr.color_depth = 16;
  Print("ATI Rage initialized\n");
}
U0 FireGLInit()
{
  PciWrite32(0x100200, 0x00000003);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 2560;
  gr.height = 1600;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("FireGL initialized\n");
}
U0 FireProInit()
{
  PciWrite32(0x15D010, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 4096;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("FirePro initialized\n");
}
U0 AMDMobileInit()
{
  PciWrite32(0x100200, 0x00000002);
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1366;
  gr.height = 768;
  gr.color_depth = 32;
  gr.capabilities = 0x50;
  Print("AMD Mobile GPU initialized\n");
}