Bool SuggestSpelling(U8 *word)
{
  U8 *dict=acd.word_lst,
	*pf=SuggestMatchForm(word),
	*wf;
  I64 len=StrLen(pf),
	num_cols=Fs->win_width/16,
	col=0;
  if (len)
    while (*dict) {
      wf=SuggestMatchForm(dict+1);
      if (!StrNCmp(pf,wf,len)) {
	"%16s",dict+1;
	if (++col>=num_cols) {
	  col=0;
	  '\n';
	}
      }
      Free(wf);
      dict+=StrLen(dict+1)+4;
    }
  Free(pf);
  '\n';
  return ToBool(len);
}
U0 SuggestSpellingDemo()
{
  U8 *w;
  while (TRUE) {
    w=GetStr("Word:");
    if (*w) {
      SuggestSpelling(w);
      Free(w);
    } else
      break;
  }
}
U0 CtrlAltL(I64)
{
  
  if (!TaskValidate(ac.task)) {
    AutoComplete(ON);
    Sleep(500);
  }
  PopUp("if (SuggestSpelling(ac.cur_word)) View;");
}
if (Fs!=adam_task)
  SuggestSpellingDemo;
else {
  CtrlAltCBSet('L',&CtrlAltL,"Cmd /Suggest Spelling");
  "<CTRL-ALT-l> installed\n";
}
