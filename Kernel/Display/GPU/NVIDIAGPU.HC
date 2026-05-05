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

U0 NVIDIAGeForceInit()
{
  
  PciWrite32(0x154000, 0x00000001);
  PciWrite32(0x154004, 0x00000010);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities |= GRF_HW_ACCEL | GRF_3D | GRF_TURBO;
  Print("NVIDIA GeForce initialized\n");
}
U0 NVIDIAQuadroInit()
{
  
  PciWrite32(0x154000, 0x00000003);
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 3840;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA Quadro initialized\n");
}
U0 NVIDIATeslaInit()
{
  
  PciWrite32(0x154000, 0x00000002);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 2560;
  gr.height = 1600;
  gr.color_depth = 32;
  gr.capabilities |= GRF_HW_ACCEL | GRF_3D | GRF_COMPUTE;
  Print("NVIDIA Tesla initialized\n");
}
U0 NVIDIARTXInit()
{
  
  PciWrite32(0x1C0308, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 16384;
  gr.width = 7680;
  gr.height = 4320;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA RTX initialized\n");
}
U0 NVIDIAGTXInit()
{
  
  PciWrite32(0x1C0308, 0x00000001);
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 4096;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA GTX initialized\n");
}
U0 NVIDIALegacyInit()
{
  
  PciWrite32(0x100000, 0x00000001);
  gr.vpu = 0xB8000000;
  gr.pitch = 2048;
  gr.width = 1600;
  gr.height = 1200;
  gr.color_depth = 32;
  gr.capabilities |= GRF_HW_ACCEL;
  Print("NVIDIA Legacy initialized\n");
}