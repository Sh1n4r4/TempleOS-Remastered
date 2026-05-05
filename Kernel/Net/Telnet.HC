U0 TelnetStatus()
{
  if (!g_telnet) {
    Print("No active Telnet session.\n");
    return;
  }
  
  Print("Telnet Session:\n");
  Print("  Server: %s:%d\n", g_telnet->server_addr, g_telnet->server_port);
  Print("  Connected: %s\n", g_telnet->connected ? "YES" : "NO");
  Print("  Terminal: %s (%dx%d)\n", 
        g_telnet->term_type, g_telnet->term_cols, g_telnet->term_rows);
  
  if (g_telnet->conn) {
    Print("  TCP State: ");
    switch (g_telnet->conn->state) {
      case TCP_STATE_CLOSED:      Print("CLOSED"); break;
      case TCP_STATE_SYN_SENT:    Print("SYN_SENT"); break;
      case TCP_STATE_ESTABLISHED: Print("ESTABLISHED"); break;
      case TCP_STATE_FIN_WAIT_1:  Print("FIN_WAIT_1"); break;
      case TCP_STATE_CLOSE_WAIT:  Print("CLOSE_WAIT"); break;
      default:                    Print("UNKNOWN"); break;
    }
    Print("\n");
  }
}
