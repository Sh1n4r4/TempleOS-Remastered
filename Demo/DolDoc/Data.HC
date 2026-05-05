I16 i=0;
U8 buf[8];
U0 UpdateGlblTask(I64)
{
  while (TRUE) {
    i++;
    Sleep(1);
  }
}
U0 DataDemo()
{
  CDocEntry *doc_e;
  
  CDoc *doc=DocPut;
  
  
  Bool unlock=DocLock(doc);
  
  
  
  Spawn(&UpdateGlblTask,NULL,"Update Glbl",,Fs);
  "Enter editor overstrike mode\n"
	"and you can modify the val.\n"
	"However, changes happen immediately,\n"
	"so it's tricky.\n\n";
  doc_e=DocPrint(doc,"$$DA-TRM+RD+UD,RT=I16,A=\"%%7d\"$$\n");
  doc_e->data=&i;
  StrCpy(buf,"Terry");
  doc_e=DocPrint(doc,"$$DA-P+RD+UD,LEN=7,A=\"Str:%%s\"$$\n");
  doc_e->data=buf;
  if (unlock)
    DocUnlock(doc);
}
DataDemo;
