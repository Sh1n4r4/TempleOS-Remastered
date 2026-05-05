U0 TCPStatus()
{
  Print("\n=== TCP Statistics ===\n");
  Print("RX Total: %d\n", tcp_rx_total);
  Print("RX Errors: %d\n", tcp_rx_errors);
  Print("TX Total: %d\n", tcp_tx_total);
  Print("Active opens: %d\n", tcp_conn_active);
  Print("Passive opens: %d\n", tcp_conn_passive);
  Print("Retransmissions: %d\n", tcp_retrans);
  Print("RST received: %d\n", tcp_rst_received);
  Print("\nActive connections: %d\n", tcp_conn_count);
  
  if (tcp_conn_count > 0) {
    Print("\nConnection List:\n");
    Print("Local Address      Remote Address     State\n");
    Print("--------------------------------------------------\n");
    
    CTCPConnection *conn = tcp_conn_head.next;
    while (conn != &tcp_conn_head) {
      IPPrintAddr(conn->local_addr);
      Print(":%-5d ", conn->local_port);
      IPPrintAddr(conn->remote_addr);
      Print(":%-5d ", conn->remote_port);
      
      switch (conn->state) {
        case TCP_STATE_CLOSED:      Print("CLOSED"); break;
        case TCP_STATE_LISTEN:      Print("LISTEN"); break;
        case TCP_STATE_SYN_SENT:    Print("SYN_SENT"); break;
        case TCP_STATE_SYN_RECV:    Print("SYN_RECV"); break;
        case TCP_STATE_ESTABLISHED: Print("ESTABLISHED"); break;
        case TCP_STATE_FIN_WAIT_1:  Print("FIN_WAIT_1"); break;
        case TCP_STATE_FIN_WAIT_2:  Print("FIN_WAIT_2"); break;
        case TCP_STATE_CLOSE_WAIT:  Print("CLOSE_WAIT"); break;
        case TCP_STATE_CLOSING:     Print("CLOSING"); break;
        case TCP_STATE_LAST_ACK:    Print("LAST_ACK"); break;
        case TCP_STATE_TIME_WAIT:   Print("TIME_WAIT"); break;
      }
      Print("\n");
      
      conn = conn->next;
    }
  }
}
