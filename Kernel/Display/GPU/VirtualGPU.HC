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

U0 VMwareSVGAInit()
{
  
  PciWrite32(0x000040, 0x00000001);
  PciWrite32(0x000044, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities |= GRF_HW_ACCEL | GRF_3D;
  Print("VMware SVGA initialized\n");
}
U0 VirtualBoxGuestInit()
{
  
  PciWrite32(0x050410, 0x00000000);
  gr.vpu = 0xE0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities |= GRF_HW_ACCEL | GRF_CURSOR;
  Print("VirtualBox Guest initialized\n");
}
U0 QEMUVGAInit()
{
  
  PciWrite32(0x000000, 0x00000001);
  gr.vpu = 0xD0000000;
  gr.pitch = 2048;
  gr.width = 1024;
  gr.height = 768;
  gr.color_depth = 32;
  gr.capabilities |= GRF_HW_ACCEL;
  Print("QEMU VGA initialized\n");
}
U0 VirtIOVGAInit()
{
  
  PciWrite32(0x104000, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("VirtIO GPU initialized\n");
}
U0 HyperVVirtualGPUInit()
{
  
  PciWrite32(0x123400, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities |= GRF_HW_ACCEL | GRF_3D;
  Print("Hyper-V Virtual GPU initialized\n");
}