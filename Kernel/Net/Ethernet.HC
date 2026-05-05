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

U0 EthernetStatus()
{
  Print("\n=== Ethernet Statistics ===\n");
  Print("Local MAC: ");
  EthPrintMac(g_eth_mac);
  Print("\n\n");
  Print("RX Packets: %d\n", eth_rx_packets);
  Print("RX Bytes: %d\n", eth_rx_bytes);
  Print("RX Errors: %d\n", eth_rx_errors);
  Print("TX Packets: %d\n", eth_tx_packets);
  Print("TX Bytes: %d\n", eth_tx_bytes);
  Print("TX Errors: %d\n", eth_tx_errors);
}
