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

#use "Kernel/Net/Net.HC"
#use "Kernel/Net/Ethernet.HC"
#use "Kernel/Net/ARP.HC"
#use "Kernel/Net/IP.HC"
#use "Kernel/Net/ICMP.HC"
#use "Kernel/Net/UDP.HC"
#use "Kernel/Net/TCP.HC"
#use "Kernel/Net/DNS.HC"
#use "Kernel/Net/Socket.HC"
#use "Kernel/Net/Drivers/RTL8139.HC"
#use "Kernel/Net/Drivers/e1000.HC"
#use "Kernel/Net/Drivers/RTL8168.HC"
#use "Kernel/Net/Drivers/BCM57xx.HC"
#use "Kernel/Net/Drivers/VirtIONet.HC"
#use "Kernel/Net/Drivers/PCnet.HC"
#use "Kernel/Net/Drivers/IntelIgb.HC"
#use "Kernel/Net/Drivers/MarvellYukon.HC"
#use "Kernel/Net/Drivers/AtherosAr81xx.HC"
#use "Kernel/Net/Drivers/AttansicL1.HC"
#use "Kernel/Net/Drivers/ViaRhine.HC"
#use "Kernel/Net/Drivers/SiS900.HC"
#use "Kernel/Net/Drivers/IntelPro100.HC"
#use "Kernel/Net/Drivers/3Com3c905.HC"
#use "Kernel/Net/Drivers/NvidiaMCP.HC"
#use "Kernel/Net/Drivers/DLinkDL2000.HC"
#use "Kernel/Net/Drivers/AcctonEN1207.HC"
#use "Kernel/Net/Drivers/DavicomDM9102.HC"
#use "Kernel/Net/Drivers/ULiM1563.HC"
#use "Kernel/Net/Drivers/SunGEM.HC"
#use "Kernel/Net/Drivers/QLogicISP.HC"
#use "Kernel/Net/Drivers/SysKonnectSK.HC"
#use "Kernel/Net/Drivers/NetXen.HC"
#use "Kernel/Net/Drivers/IntelX520.HC"
#use "Kernel/Net/Drivers/MellanoxConnectX.HC"
#use "Kernel/Net/Drivers/ChelsioT3.HC"
#use "Kernel/Net/Drivers/HPNC1100.HC"
#use "Kernel/Net/Drivers/IBMeServer.HC"
#use "Kernel/Net/Drivers/EmulexLPe.HC"
#use "Kernel/Net/Drivers/CiscoVIC.HC"
#use "Kernel/Net/Drivers/Broadcom57xx.HC"
#use "Kernel/Net/Drivers/AdaptecStarfire.HC"
#use "Kernel/Net/Drivers/MyricomMona.HC"
#use "Kernel/Net/Drivers/DEC21140.HC"
#use "Kernel/Net/Drivers/CabletronE2.HC"
#use "Kernel/Net/Drivers/FarallonPHYS.HC"
#use "Kernel/Net/Drivers/SMCTulip.HC"
#use "Kernel/Net/Drivers/LinksysLNC100.HC"
#use "Kernel/Net/Drivers/NetgearGA620.HC"
#use "Kernel/Net/Drivers/LucentAgere.HC"
#use "Kernel/Net/Drivers/CicadaCS89x0.HC"