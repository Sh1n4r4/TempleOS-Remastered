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

U0 IntelGMAInit()
{
  PciWrite32(0x118008, 0x00000000);
  gr.vpu = 0xA0000;
  gr.pitch = 2048;
  gr.width = 1024;
  gr.height = 768;
  gr.color_depth = 32;
  Print("Intel GMA 900/950 initialized\n");
}
U0 IntelHDInit()
{
  PciWrite32(0x18C008, 0x00000000);
  gr.vpu = 0xE0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("Intel HD Graphics initialized\n");
}
U0 IntelIrisInit()
{
  PciWrite32(0x19C008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 5120;
  gr.width = 2560;
  gr.height = 1440;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("Intel Iris initialized\n");
}
U0 IntelUHDInit()
{
  PciWrite32(0x1A5008, 0x00000000);
  gr.vpu = 0xC0000000;
  gr.pitch = 7680;
  gr.width = 3840;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("Intel UHD 6000 initialized\n");
}
U0 IntelG45Init()
{
  PciWrite32(0x2E008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("Intel G45 initialized\n");
}
U0 IntelHD4000Init()
{
  PciWrite32(0x2E008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("Intel HD 4000 initialized\n");
}
U0 IntelAtomInit()
{
  PciWrite32(0x0F008, 0x00000000);
  gr.vpu = 0xB8000000;
  gr.pitch = 1024;
  gr.width = 1024;
  gr.height = 768;
  gr.color_depth = 32;
  gr.capabilities = 0x10;
  Print("Intel Atom GMA 3150 initialized\n");
}
U0 IntelAtomZ36xxInit()
{
  PciWrite32(0x0F008, 0x00000000);
  gr.vpu = 0xB8000000;
  gr.pitch = 2048;
  gr.width = 1280;
  gr.height = 800;
  gr.color_depth = 32;
  gr.capabilities = 0x20;
  Print("Intel Atom Z36xx initialized\n");
}
U0 IntelHD3000Init()
{
  PciWrite32(0x150008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("Intel HD 3000 initialized\n");
}
U0 IntelHD2500Init()
{
  PciWrite32(0x150008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xF0;
  Print("Intel HD 2500 initialized\n");
}