RegDft("DemoCompany/Game1","F64 best_score=1.23;\n");
RegDft("DemoCompany/Game1/SimpleVal","1234;\n");
RegExe("DemoCompany/Game1");
U0 Game()
{
  I64 i=RegExe("DemoCompany/Game1/SimpleVal");
  "High Score:%6.5f\n",best_score;
  "Val:%d\n",i;
  i++;
  best_score=tS;
  
  RegWrite("DemoCompany/Game1","F64 best_score=%9.5f;\n",best_score);
  RegWrite("DemoCompany/Game1/SimpleVal","%d;\n",i);
}
Game;
