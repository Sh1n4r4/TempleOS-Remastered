#define STD_DISTRO_DVD_CFG	"TB\nScale2Mem(2048,0x40000)\nT \n\n\n\n"
U0 MakeMyISO(U8 *_out_iso_filename)
{
  U8 *out_iso_filename=FileNameAbs(_out_iso_filename);
  if (!DrvIsWritable) {
    "Drive must be writable.  Install on Hard drive, first.\n";
    return;
  }
  DelTree("/Distro");
  Del(out_iso_filename);
  DirMk("/Distro");
  In(STD_DISTRO_DVD_CFG);
  BootDVDIns;
  Copy("/*","/Distro");
  Del("/Distro/" KERNEL_BIN_C);
  CopyTree(BOOT_DIR,	"/Distro" BOOT_DIR);
  CopyTree("/Home",	"/Distro/Home");
  CopyTree("/Adam",	"/Distro/Adam");
  CopyTree("/Apps",	"/Distro/Apps");
  CopyTree("/Compiler",	"/Distro/Compiler");
  CopyTree("/Demo",	"/Distro/Demo");
  CopyTree("/Doc",	"/Distro/Doc");
  CopyTree("/Kernel",	"/Distro/Kernel");
  CopyTree("/Misc",	"/Distro/Misc");
  
  
  CopyTree("/Downloads","/Distro/Downloads");	  
  DirMk("/Distro/Tmp");
  DirMk("/Distro/Tmp/ScrnShots");
  RedSeaISO(out_iso_filename,"/Distro","/Distro" BOOT_DIR_KERNEL_BIN_C);
  
  
  
  Free(out_iso_filename);
}
MakeMyISO("/Tmp/MyDistro.ISO.C");
