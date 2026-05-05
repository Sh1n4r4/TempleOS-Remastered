U0 CursorMovementDemo()
{
  I64 i;
  for (i=0;i<100;i++) {
    "%03d ",i;
    "$$CM,-4,1$$";
    if (i%10==9)
      "$$CM,4,-10$$";
  }
  
  
  
  "$$CM+LX,0,+10$$\n";
}
CursorMovementDemo;
