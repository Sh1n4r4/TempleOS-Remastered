class Test
{
  I32 time;
  U8 name[8];
};
Test g1[]={
  {10,"Name1"},
  {(tS%10.0)*100,"Name2"}, 
  {30,"Name3"}
};
D(g1,sizeof(g1));
"Time 1:%d\n",g1[1].time;
U0 Main1()
{
  static Test s1[]={
  {10,"Static1"},
	{(tS%10.0)*100,"Static2"}, 
	{30,"Static3"}
  };
  D(s1,sizeof(s1));
  "Time 2:%d\n",s1[1].time;
}
Main1;
#ifjit
#exe {Option(OPTf_GLBLS_ON_DATA_HEAP,ON);};
Test g2[]={
  {10,"name1"},
  {(tS%10.0)*100,"name2"}, 
  {30,"name3"}
};
D(g2,sizeof(g2));
"Time 3:%d\n",g2[1].time;
U0 Main2()
{
  static Test s2[]={
  {10,"static1"},
	{(tS%10.0)*100,"static2"}, 
	{30,"static3"}
  };
  D(s2,sizeof(s2));
  "Time 4:%d\n",s2[1].time;
}
Main2;
#exe {Option(OPTf_GLBLS_ON_DATA_HEAP,ON);};
#endif
'\n';
