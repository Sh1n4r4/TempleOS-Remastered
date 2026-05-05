U0 DNSSetServer(U8 *ip_str)
{
  g_dns_server = IPParseAddr(ip_str);
  Print("DNS server set to ");
  IPPrintAddr(g_dns_server);
  Print("\n");
}
