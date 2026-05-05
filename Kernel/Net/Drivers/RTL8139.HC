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

U0 RTL8139Free(CRTL8139 *nic)
{
  if (!nic)
    return;
  
  RTL8139DisableInterrupts(nic);
  
  
  if (nic->rx_buffer)
    Free(nic->rx_buffer);
  
  for (I64 i = 0; i < RTL8139_TX_RING_SIZE; i++) {
    if (nic->tx_buffers[i])
      Free(nic->tx_buffers[i]);
  }
  
  
  QueRem(nic);
  rtl8139_count--;
  
  
  Free(nic);
}
