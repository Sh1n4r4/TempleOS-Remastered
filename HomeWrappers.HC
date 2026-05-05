#help_index "Cmd Line (Typically)"
public I64 F(U8 *needle_str,U8 *fu_flags=NULL)
{
  return Find(needle_str,"/*",fu_flags);
}
public I64 R(U8 *needle_str,U8 *replace_text=NULL,U8 *fu_flags="+l-i")
{
  return Find(needle_str,"/*",fu_flags,replace_text);
}
public I64 FD(U8 *needle_str,U8 *fu_flags=NULL)
{
  return Find(needle_str,"*",fu_flags);
}
public I64 RD(U8 *needle_str,U8 *replace_text=NULL,U8 *fu_flags="+l-i")
{
  return Find(needle_str,"*",fu_flags,replace_text);
}
