U0 IPStatus()
{
  Print("\n=== IP Statistics ===\n");
  Print("RX Packets: %d\n", ip_rx_packets);
  Print("RX Bytes: %d\n", ip_rx_bytes);
  Print("RX Errors: %d\n", ip_rx_errors);
  Print("RX Dropped: %d\n", ip_rx_dropped);
  Print("TX Packets: %d\n", ip_tx_packets);
  Print("TX Bytes: %d\n", ip_tx_bytes);
  Print("TX Errors: %d\n", ip_tx_errors);
  Print("\nFragmentation:\n");
  Print("  Fragments received: %d\n", ip_frag_rx);
  Print("  Fragments sent: %d\n", ip_frag_tx);
  Print("  Reassembly OK: %d\n", ip_reassembly_ok);
  Print("  Reassembly failed: %d\n", ip_reassembly_fail);
  Print("  Active reassemblies: %d\n", ip_frag_count);
  
  Print("\n=== IP Configuration ===\n");
  Print("IP Address: ");
  IPPrintAddr(g_ip_address);
  Print("\nNetmask: ");
  IPPrintAddr(g_netmask);
  Print("\nGateway: ");
  IPPrintAddr(g_gateway);
  Print("\nBroadcast: ");
  IPPrintAddr(g_broadcast);
  Print("\nDNS Server: ");
  IPPrintAddr(g_dns_server);
  Print("\n");
}
