U0 ICMPStatus()
{
  Print("\n=== ICMP Statistics ===\n");
  Print("RX Total: %d\n", icmp_rx_total);
  Print("  Echo Requests: %d\n", icmp_rx_echo_req);
  Print("  Echo Replies: %d\n", icmp_rx_echo_rep);
  Print("  Destination Unreachable: %d\n", icmp_rx_unreach);
  Print("  Time Exceeded: %d\n", icmp_rx_time_exceed);
  Print("TX Total: %d\n", icmp_tx_total);
  Print("  Echo Requests: %d\n", icmp_tx_echo_req);
  Print("  Echo Replies: %d\n", icmp_tx_echo_rep);
  Print("\nPending requests: %d\n", icmp_pending_count);
}
