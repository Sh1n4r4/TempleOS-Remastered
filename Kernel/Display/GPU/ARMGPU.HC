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

U0 ARMMalicGPUInit()
{
  
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("ARM Mali-T GPU initialized\n");
}
U0 ARMMaligGPUInit()
{
  
  gr.vpu = 0xD0000000;
  gr.pitch = 8192;
  gr.width = 4096;
  gr.height = 2160;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("ARM Mali-G GPU initialized\n");
}
U0 QualcommAdrenoInit()
{
  
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("Qualcomm Adreno initialized\n");
}
U0 ImgTechPowerVRInit()
{
  
  gr.vpu = 0xD0000000;
  gr.pitch = 4096;
  gr.width = 1920;
  gr.height = 1080;
  gr.color_depth = 32;
  gr.capabilities = 0xFF;
  Print("PowerVR GPU initialized\n");
}
U0 VideoLogicInit()
{
  
  gr.vpu = 0xC0000000;
  gr.pitch = 2048;
  gr.width = 1280;
  gr.height = 720;
  gr.color_depth = 32;
  gr.capabilities = 0x40;
  Print("VideoLogic GPU initialized\n");
}