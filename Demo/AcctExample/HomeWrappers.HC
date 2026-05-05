#help_index "Cmd Line (Typically)"
#define FILEMASK_OFF_LIMITS "!*/Misc/PCIDevices.DD*;!*/Misc/Bible.TXT*;"\
	"!*/Books?God/Vocab.DD*"
public I64 F(U8 *needle_str,U8 *fu_flags=NULL)
{
  return Find(needle_str,"/*",fu_flags);
}
public I64 F2(U8 *needle_str,U8 *fu_flags=NULL)
{
  return Find(needle_str,"/*;" FILEMASK_OFF_LIMITS,fu_flags);
}
public I64 R(U8 *needle_str,U8 *replace_text=NULL,U8 *fu_flags="+l-i")
{
  return Find(needle_str,"/*;" FILEMASK_OFF_LIMITS,fu_flags,replace_text);
}
public I64 FD(U8 *needle_str,U8 *fu_flags=NULL)
{
  return Find(needle_str,"*",fu_flags);
}
public I64 FD2(U8 *needle_str,U8 *fu_flags=NULL)
{
  return Find(needle_str,"*;" FILEMASK_OFF_LIMITS,fu_flags);
}
public I64 RD(U8 *needle_str,U8 *replace_text=NULL,U8 *fu_flags="+l-i")
{
  return Find(needle_str,"*;" FILEMASK_OFF_LIMITS,fu_flags,replace_text);
}
