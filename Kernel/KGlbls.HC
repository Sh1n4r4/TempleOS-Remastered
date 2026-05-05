CJob sys_macro_head;
CTask *sys_macro_task;
CDoc *sys_clip_doc;
CTask *adam_task;
I64 sys_num_spawned_tasks;
CTask *sys_winmgr_task,*sys_task_being_scrn_updated;
U8 *rev_bits_table, 
   *set_bits_table; 
CDate local_time_offset;
F64	*pow10_I64,
	sys_os_version=5.030;
CAutoCompleteDictGlbls acd;
CAutoCompleteGlbls ac;
CBlkDevGlbls	blkdev;
CCntsGlbls	cnts={1,0,2676302000,2676302,2676302000,0,0,0,FALSE};
CDbgGlbls	dbg;
CDevGlbls	dev;
CGridGlbls	ms_grid; 
CMsStateGlbls	ms,ms_last;
CKbdStateGlbls	kbd;
CKeyDevGlbls	keydev;
CMsHardStateGlbls ms_hard,ms_hard_last;
CScrnCastGlbls	scrncast;
CTextGlbls	text;
U8  *(*fp_getstr2)(I64 flags=0);
U0 (*fp_update_ctrls)(CTask *task);
CDoc *(*fp_doc_put)(CTask *task=NULL);
U0 (*fp_set_std_palette)();
