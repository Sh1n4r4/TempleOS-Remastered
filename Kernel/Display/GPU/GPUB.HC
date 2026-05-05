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

U0 AMDVega56Init()
{
  PciWrite32(0x15DD10, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 4096;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("AMD Vega 56 initialized\n");
}
U0 AMDVega64Init()
{
  PciWrite32(0x15DE10, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 4096;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("AMD Vega 64 initialized\n");
}
U0 AMDVega7nmInit()
{
  PciWrite32(0x15E010, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 10240;
  gr.width = 5120;
  gr.height = 2880;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("AMD Vega 7nm initialized\n");
}
U0 AMDRX5700Init()
{
  PciWrite32(0x15E110, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 3840;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("AMD RX 5700 initialized\n");
}
U0 AMDRX5800Init()
{
  PciWrite32(0x15E210, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 4096;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("AMD RX 5800 initialized\n");
}
U0 AMDRX5900Init()
{
  PciWrite32(0x15E310, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 4096;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("AMD RX 5900 initialized\n");
}
U0 AMDRX6000Init()
{
  PciWrite32(0x15E410, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 16384;
  gr.width = 7680;
  gr.height = 4320;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("AMD RX 6000 initialized\n");
}
U0 AMDRX6700Init()
{
  PciWrite32(0x15E510, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 16384;
  gr.width = 7680;
  gr.height = 4320;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("AMD RX 6700 initialized\n");
}
U0 AMDRX6800Init()
{
  PciWrite32(0x15E710, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 16384;
  gr.width = 7680;
  gr.height = 4320;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("AMD RX 6800 initialized\n");
}
U0 AMDRadeonRX6600Init()
{
  PciWrite32(0x163610, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 3840;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("AMD RX 6600 initialized\n");
}
U0 AMDSeaIslandsInit()
{
  PciWrite32(0x130010, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 3840;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("AMD Sea Islands initialized\n");
}
U0 AMDVolcanicIslandsInit()
{
  PciWrite32(0x131210, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 3840;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("AMD Volcanic Islands initialized\n");
}
U0 AMDPIRKLANDInit()
{
  PciWrite32(0x131810, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 3840;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("AMD Pirkl and initialized\n");
}
U0 AMDGREENLANDInit()
{
  PciWrite32(0x132410, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 3840;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("AMD Greenland initialized\n");
}
U0 AMDICELANDInit()
{
  PciWrite32(0x132410, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 3840;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("AMD Iceland initialized\n");
}
U0 AMDTRINITYInit()
{
  PciWrite32(0x660010, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("AMD Trinity initialized\n");
}
U0 AMDKAVERIInit()
{
  PciWrite32(0x660810, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("AMD Kaveri initialized\n");
}
U0 AMDCARRIZOInit()
{
  PciWrite32(0x661810, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("AMD Carrizo initialized\n");
}
U0 AMDBRISBANEInit()
{
  PciWrite32(0x662010, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("AMD Brisbane initialized\n");
}
U0 AMDCAYMANInit()
{
  PciWrite32(0x670010, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("AMD Cayman initialized\n");
}
U0 AMDBARTSInit()
{
  PciWrite32(0x670410, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("AMD Barts initialized\n");
}
U0 AMDTURKSInit()
{
  PciWrite32(0x670810, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("AMD Turks initialized\n");
}
U0 AMDCAPEVERDEInit()
{
  PciWrite32(0x671810, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("AMD Cape Verde initialized\n");
}
U0 AMDPITCAIRNInit()
{
  PciWrite32(0x671910, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("AMD Pitcairn initialized\n");
}
U0 AMDTAHITISampleInit()
{
  PciWrite32(0x672010, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("AMD Tahiti initialized\n");
}
U0 AMDHAINANInit()
{
  PciWrite32(0x673810, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("AMD Hainan initialized\n");
}
U0 AMDOLANDInit()
{
  PciWrite32(0x673910, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("AMD Oland initialized\n");
}
U0 AMDBONAIREInit()
{
  PciWrite32(0x673E10, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("AMD Bonaire initialized\n");
}
U0 AMDKAUIENInit()
{
  PciWrite32(0x674010, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("AMD Kauien initialized\n");
}
U0 AMDVERDEInit()
{
  PciWrite32(0x678010, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("AMD Verde initialized\n");
}
U0 AMDTOPAZInit()
{
  PciWrite32(0x679A10, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("AMD Topaz initialized\n");
}
U0 AMDSAPPHIREInit()
{
  PciWrite32(0x679B10, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("AMD Sapphire initialized\n");
}
U0 AMDHAWAIIInit()
{
  PciWrite32(0x679E10, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("AMD Hawaii initialized\n");
}
U0 AMDSouthIslandsInit()
{
  PciWrite32(0x684010, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("AMD South Islands initialized\n");
}
U0 AMDFijiInit()
{
  PciWrite32(0x681010, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 4096;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("AMD Fiji initialized\n");
}
U0 AMDPolaris10Init()
{
  PciWrite32(0x681110, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("AMD Polaris 10 initialized\n");
}
U0 AMDPolaris11Init()
{
  PciWrite32(0x681210, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("AMD Polaris 11 initialized\n");
}
U0 AMDPolaris12Init()
{
  PciWrite32(0x681810, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("AMD Polaris 12 initialized\n");
}
U0 AMDVega8Init()
{
  PciWrite32(0x682010, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("AMD Vega 8 initialized\n");
}
U0 AMDVega10Init()
{
  PciWrite32(0x682110, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 4096;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("AMD Vega 10 initialized\n");
}
U0 AMDVega12Init()
{
  PciWrite32(0x682210, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 4096;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("AMD Vega 12 initialized\n");
}
U0 AMDVegaMInit()
{
  PciWrite32(0x682310, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("AMD Vega M initialized\n");
}
U0 AMDRenoirInit()
{
  PciWrite32(0x684010, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("AMD Renoir initialized\n");
}
U0 AMDGreenSardineInit()
{
  PciWrite32(0x734010, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("AMD Green Sardine initialized\n");
}
U0 AMDBeigeGooseInit()
{
  PciWrite32(0x736010, 0x00000000);
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = -1;
  Print("AMD Beige Goose initialized\n");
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