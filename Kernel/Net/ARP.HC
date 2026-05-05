U0 ARPAddStatic(U8 *ip_str, U8 *mac_str)
{
  
  U32 ip = 0;
  U8 *p = ip_str;
  for (I64 i = 0; i < 4; i++) {
    U8 val = 0;
    while (*p >= '0' && *p <= '9') {
      val = val * 10 + (*p - '0');
      p++;
    }
    ip = (ip << 8) | val;
    if (*p == '.') p++;
  }
  
  
  U8 mac[6];
  p = mac_str;
  for (I64 i = 0; i < 6; i++) {
    U8 val = 0;
    for (I64 j = 0; j < 2; j++) {
      val = val << 4;
      if (*p >= '0' && *p <= '9')
        val |= *p - '0';
      else if (*p >= 'A' && *p <= 'F')
        val |= *p - 'A' + 10;
      else if (*p >= 'a' && *p <= 'f')
        val |= *p - 'a' + 10;
      p++;
    }
    mac[i] = val;
    if (*p == ':') p++;
  }
  
  
  CARPCacheEntry *entry = ARPFindCache(ip);
  if (!entry) {
    entry = CAlloc(sizeof(CARPCacheEntry));
    entry->ip_addr = ip;
    QueIns(entry, arp_cache_head.prev);
    arp_cache_count++;
  }
  
  EthMacCopy(entry->mac_addr, mac);
  entry->state = ARP_STATE_STATIC;
  entry->last_update = GetTSC();
  
  Print("Added static ARP entry: ");
  ARPPrintIp(ip);
  Print(" -> ");
  EthPrintMac(mac);
  Print("\n");
}
