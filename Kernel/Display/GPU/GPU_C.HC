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

U0 NVIDIARTX2080Init()
{
  PciWrite32(0x1C0308, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 16384;
  gr.width = 7680;
  gr.height = 4320;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA RTX 2080 initialized\n");
}
U0 NVIDIARTX2080TiInit()
{
  PciWrite32(0x1C0408, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 16384;
  gr.width = 7680;
  gr.height = 4320;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA RTX 2080 Ti initialized\n");
}
U0 NVIDIARTX2070Init()
{
  PciWrite32(0x1C0708, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 16384;
  gr.width = 7680;
  gr.height = 4320;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA RTX 2070 initialized\n");
}
U0 NVIDIARTX2060Init()
{
  PciWrite32(0x1C2008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 16384;
  gr.width = 7680;
  gr.height = 4320;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA RTX 2060 initialized\n");
}
U0 NVIDIAAmpereInit()
{
  PciWrite32(0x1C3008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 16384;
  gr.width = 7680;
  gr.height = 4320;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA Ampere initialized\n");
}
U0 NVIDIARTX3070Init()
{
  PciWrite32(0x1C8008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 16384;
  gr.width = 7680;
  gr.height = 4320;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA RTX 3070 initialized\n");
}
U0 NVIDIARTX3080Init()
{
  PciWrite32(0x1C8108, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 16384;
  gr.width = 7680;
  gr.height = 4320;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA RTX 3080 initialized\n");
}
U0 NVIDIARTX3090Init()
{
  PciWrite32(0x1C8208, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 16384;
  gr.width = 7680;
  gr.height = 4320;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA RTX 3090 initialized\n");
}
U0 NVIDIAAdaInit()
{
  PciWrite32(0x1E3008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 32768;
  gr.width = 15360;
  gr.height = 8640;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA Ada initialized\n");
}
U0 NVIDIARTX4060Init()
{
  PciWrite32(0x1F0708, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 16384;
  gr.width = 7680;
  gr.height = 4320;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA RTX 4060 initialized\n");
}
U0 NVIDIARTX4070Init()
{
  PciWrite32(0x1F0808, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 16384;
  gr.width = 7680;
  gr.height = 4320;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA RTX 4070 initialized\n");
}
U0 NVIDIARTX4080Init()
{
  PciWrite32(0x1F0F08, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 32768;
  gr.width = 15360;
  gr.height = 8640;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA RTX 4080 initialized\n");
}
U0 NVIDIARTX4090Init()
{
  PciWrite32(0x1F1008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 32768;
  gr.width = 15360;
  gr.height = 8640;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA RTX 4090 initialized\n");
}
U0 NVIDIAH100Init()
{
  PciWrite32(0x250010, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 65536;
  gr.width = 16384;
  gr.height = 8640;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA H100 initialized\n");
}
U0 NVIDIATuringInit()
{
  PciWrite32(0x200010, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 16384;
  gr.width = 7680;
  gr.height = 4320;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA Turing initialized\n");
}
U0 NVIDIAVoltaInit()
{
  PciWrite32(0x1B0008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 16384;
  gr.width = 7680;
  gr.height = 4320;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA Volta initialized\n");
}
U0 NVIDIAMPascalInit()
{
  PciWrite32(0x1C0208, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 16384;
  gr.width = 7680;
  gr.height = 4320;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA Pascal initialized\n");
}
U0 NVIDIAGTX1080TiInit()
{
  PciWrite32(0x1B8008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 4096;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA GTX 1080 Ti initialized\n");
}
U0 NVIDIAGTX1080Init()
{
  PciWrite32(0x1B0608, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 4096;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA GTX 1080 initialized\n");
}
U0 NVIDIAGTX1070Init()
{
  PciWrite32(0x1B1008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 4096;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA GTX 1070 initialized\n");
}
U0 NVIDIAGTX1060Init()
{
  PciWrite32(0x17C008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 2560;
  gr.height = 1440;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA GTX 1060 initialized\n");
}
U0 NVIDIAGTX1050Init()
{
  PciWrite32(0x17A008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 2560;
  gr.height = 1440;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA GTX 1050 initialized\n");
}
U0 NVIDIAGTX980TiInit()
{
  PciWrite32(0x16A008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 2560;
  gr.height = 1440;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA GTX 980 Ti initialized\n");
}
U0 NVIDIAGTX980Init()
{
  PciWrite32(0x168008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 2560;
  gr.height = 1440;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA GTX 980 initialized\n");
}
U0 NVIDIAGTX970Init()
{
  PciWrite32(0x17D008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 2560;
  gr.height = 1440;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA GTX 970 initialized\n");
}
U0 NVIDIAGTX960Init()
{
  PciWrite32(0x160008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 2560;
  gr.height = 1440;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA GTX 960 initialized\n");
}
U0 NVIDIAGTX950Init()
{
  PciWrite32(0x154008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 2560;
  gr.height = 1440;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA GTX 950 initialized\n");
}
U0 NVIDIAGTX780Init()
{
  PciWrite32(0x158008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 2560;
  gr.height = 1440;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA GTX 780 initialized\n");
}
U0 NVIDIAGTX770Init()
{
  PciWrite32(0x150008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 2560;
  gr.height = 1440;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA GTX 770 initialized\n");
}
U0 NVIDIAGTX680Init()
{
  PciWrite32(0x140008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 2560;
  gr.height = 1440;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA GTX 680 initialized\n");
}
U0 NVIDIAGTX670Init()
{
  PciWrite32(0x138008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 2560;
  gr.height = 1440;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA GTX 670 initialized\n");
}
U0 NVIDIAGTX660Init()
{
  PciWrite32(0x134008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA GTX 660 initialized\n");
}
U0 NVIDIAGTX650Init()
{
  PciWrite32(0x130008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA GTX 650 initialized\n");
}
U0 NVIDIAGTX560Init()
{
  PciWrite32(0x124008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA GTX 560 initialized\n");
}
U0 NVIDIAGTX550Init()
{
  PciWrite32(0x120008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA GTX 550 initialized\n");
}
U0 NVIDIAGTX480Init()
{
  PciWrite32(0x118008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA GTX 480 initialized\n");
}
U0 NVIDIAGTX470Init()
{
  PciWrite32(0x110008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA GTX 470 initialized\n");
}
U0 NVIDIAGTX460Init()
{
  PciWrite32(0x108008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA GTX 460 initialized\n");
}
U0 NVIDIAGT440Init()
{
  PciWrite32(0x104008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 2048;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("NVIDIA GT 440 initialized\n");
}
U0 NVIDIAGT430Init()
{
  PciWrite32(0x0DC008, 0x00000000);
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("NVIDIA GT 430 initialized\n");
}
U0 NVIDIAGT420Init()
{
  PciWrite32(0x0DE008, 0x00000000);
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("NVIDIA GT 420 initialized\n");
}
U0 NVIDIAGT330Init()
{
  PciWrite32(0x0E2008, 0x00000000);
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("NVIDIA GT 330 initialized\n");
}
U0 NVIDIAGT340Init()
{
  PciWrite32(0x0E3008, 0x00000000);
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("NVIDIA GT 340 initialized\n");
}
U0 NVIDIAGT220Init()
{
  PciWrite32(0x0F0008, 0x00000000);
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("NVIDIA GT 220 initialized\n");
}
U0 NVIDIAGT440MInit()
{
  PciWrite32(0x0DC408, 0x00000000);
  gr.vpu = 0xB8000000;
  gr.pitch = 2048;
  gr.width = 1366;
  gr.height = 768;
  gr.color_depth = 32;
  gr.capabilities = 0x30;
  Print("NVIDIA GT 440M initialized\n");
}
U0 NVIDIAGT540MInit()
{
  PciWrite32(0x0DED08, 0x00000000);
  gr.vpu = 0xB8000000;
  gr.pitch = 2048;
  gr.width = 1366;
  gr.height = 768;
  gr.color_depth = 32;
  gr.capabilities = 0x30;
  Print("NVIDIA GT 540M initialized\n");
}
U0 NVIDIAGeForceMInit()
{
  PciWrite32(0x0DE108, 0x00000000);
  gr.vpu = 0xB8000000;
  gr.pitch = 2048;
  gr.width = 1366;
  gr.height = 768;
  gr.color_depth = 32;
  gr.capabilities = 0x30;
  Print("NVIDIA GeForce Mobile initialized\n");
}
U0 NVIDIAGT635MInit()
{
  PciWrite32(0x0FE008, 0x00000000);
  gr.vpu = 0xB8000000;
  gr.pitch = 2048;
  gr.width = 1600;
  gr.height = 900;
  gr.color_depth = 32;
  gr.capabilities = 0x30;
  Print("NVIDIA GT 635M initialized\n");
}
U0 NVIDIAGT640MInit()
{
  PciWrite32(0x0FDD08, 0x00000000);
  gr.vpu = 0xB8000000;
  gr.pitch = 2048;
  gr.width = 1600;
  gr.height = 900;
  gr.color_depth = 32;
  gr.capabilities = 0x30;
  Print("NVIDIA GT 640M initialized\n");
}
U0 NVIDIAGT720MInit()
{
  PciWrite32(0x0FFA08, 0x00000000);
  gr.vpu = 0xB8000000;
  gr.pitch = 2048;
  gr.width = 1600;
  gr.height = 900;
  gr.color_depth = 32;
  gr.capabilities = 0x30;
  Print("NVIDIA GT 720M initialized\n");
}
U0 NVIDIAQuadroK6000Init()
{
  PciWrite32(0x109108, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 16384;
  gr.width = 7680;
  gr.height = 4320;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA Quadro K6000 initialized\n");
}
U0 NVIDIAQuadroK5000Init()
{
  PciWrite32(0x109A08, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 4096;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA Quadro K5000 initialized\n");
}
U0 NVIDIAQuadroK4000Init()
{
  PciWrite32(0x10D908, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 4096;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA Quadro K4000 initialized\n");
}
U0 NVIDIAQuadroK3000Init()
{
  PciWrite32(0x105008, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 2560;
  gr.height = 1600;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA Quadro K3000 initialized\n");
}
U0 NVIDIAQuadroK2000Init()
{
  PciWrite32(0x105408, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 2560;
  gr.height = 1600;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA Quadro K2000 initialized\n");
}
U0 NVIDIAQuadroK1000Init()
{
  PciWrite32(0x105708, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("NVIDIA Quadro K1000 initialized\n");
}