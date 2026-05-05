U8 *tSCB(CDoc *,CDocEntry *,CTask *mem_task)
{
  
  
  U8 *st=MAlloc(64,mem_task);
  CDate cdt=tS*CDATE_FREQ;
  StrPrint(st,"%d=%T",cdt,cdt);
  return st;
}
U8 *CurTimeCB(CDoc *,CDocEntry *,CTask *mem_task)
{
  U8 *st=MAlloc(64,mem_task);
  CDate cdt=Now;
  StrPrint(st,"%D %T",cdt,cdt);
  return st;
}
U0 DoIt()
{
  CDoc *bdoc=DocBorder,*pdoc=DocPut;
  CDocEntry *doc_e;
  DocLock(bdoc);
  DocBottom(bdoc);  
  DocPrint(bdoc,"$$RED$$$$CM+BY+LX,5,-3$$");
  doc_e=DocPrint(bdoc,"$$TX+TC,\" \"$$");
  
  
  
  doc_e->tag_cb=&tSCB;
  DocPrint(bdoc,"$$FG$$");
  DocUnlock(bdoc);
  
  
  
  
  
  DocLock(pdoc);
  DocPrint(pdoc,"$$LTRED$$");
  doc_e=DocPrint(pdoc,"$$TX+TC,\" \"$$");
  doc_e->tag_cb=&CurTimeCB;
  DocPrint(pdoc,"$$FG$$");
  DocUnlock(pdoc);
  
  
  
  '\n';
}
U0 UndoIt()
{
  DocClear(Fs->border_doc);
}
DoIt;
