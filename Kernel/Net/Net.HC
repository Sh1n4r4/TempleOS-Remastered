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

#compile "CMD"
#cmd "NetInit"
U0 NetInit()
{
  Print("TempleOS Network Stack v1.0\n");
  Print("Copyright (C) 2026 TempleOS Network Project\n");
  Print("Licensed under GNU General Public License v3.0\n\n");
  
  Print("Initializing network drivers...\n");
  
  
  RTL8139Init();
  e1000Init();
  RTL8168Init();
  BCM57xxInit();
  VirtIONetInit();
  PCnetInit();
  
  
  IntelIgbInit();
  IntelX520Init();
  IntelPro100Init();
  NvidiaMCPInit();
  NetXenInit();
  MellanoxInit();
  ChelsioInit();
  SysKonnectInit();
  QLogicInit();
  SunGEMInit();
  
  
  MarvellYukonInit();
  AtherosAr81xxInit();
  AttansicL1Init();
  ViaRhineInit();
  SiS900Init();
  
  
  3Com3c905Init();
  DLinkDL2000Init();
  AcctonEN1207Init();
  DavicomDM9102Init();
  ULiM1563Init();
  
  
  HPNC1100Init();
  IBMeServerInit();
  EmulexLPeInit();
  CiscoVICInit();
  Broadcom57xxInit();
  AdaptecStarfireInit();
  MyricomMonaInit();
  DEC21140Init();
  CabletronE2Init();
  FarallonPHYSInit();
  SMCTulipInit();
  LinksysLNC100Init();
  NetgearGA620Init();
  LucentAgereInit();
  CicadaCS89x0Init();
  
  
  Print("\nInitializing protocol layers...\n");
  Print("Initializing ARP...\n");
  ARPInit();
  
  Print("Initializing IP layer...\n");
  IPInit();
  
  Print("Initializing ICMP...\n");
  ICMPInit();
  
  Print("Initializing UDP...\n");
  UDPInit();
  
  Print("Initializing TCP...\n");
  TCPInit();
  
  Print("Initializing DNS resolver...\n");
  DNSInit();
  
  Print("Initializing socket API...\n");
  SocketInit();
  
  Print("\nNetwork stack initialized successfully!\n");
}
#cmd "NetStatus"
U0 NetStatus()
{
  Print("=== TempleOS Network Status ===\n\n");
  
  
  RTL8139Status();
  e1000Status();
  RTL8168Status();
  BCM57xxStatus();
  VirtIONetStatus();
  PCnetStatus();
  
  
  IntelIgbStatus();
  IntelX520Status();
  IntelPro100Status();
  NvidiaMCPStatus();
  NetXenStatus();
  MellanoxStatus();
  ChelsioStatus();
  SysKonnectStatus();
  QLogicStatus();
  SunGEMStatus();
  
  
  MarvellYukonStatus();
  AtherosAr81xxStatus();
  AttansicL1Status();
  ViaRhineStatus();
  SiS900Status();
  
  
  3Com3c905Status();
  DLinkDL2000Status();
  AcctonEN1207Status();
  DavicomDM9102Status();
  ULiM1563Status();
  
  
  HPNC1100Status();
  IBMeServerStatus();
  EmulexLPeStatus();
  CiscoVICStatus();
  Broadcom57xxStatus();
  AdaptecStarfireStatus();
  MyricomMonaStatus();
  DEC21140Status();
  CabletronE2Status();
  FarallonPHYSStatus();
  SMCTulipStatus();
  LinksysLNC100Status();
  NetgearGA620Status();
  LucentAgereStatus();
  CicadaCS89x0Status();
  
  
  ARPStatus();
  IPStatus();
  TCPStatus();
}
#cmd "NetHelp"
U0 NetHelp()
{
  Print("TempleOS Network Stack Commands:\n\n");
  Print("  NetInit()      - Initialize network stack\n");
  Print("  NetStatus()    - Show network status\n");
  Print("  Ping(ip)       - Send ICMP ping to IP address\n");
  Print("  Telnet(ip,port)- Connect to Telnet server\n");
  Print("  Wget(url)      - Download file from URL\n");
  Print("  NetConfig()    - Configure network settings\n");
  Print("\nSupported 40+ network drivers.\n");
}