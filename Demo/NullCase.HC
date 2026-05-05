U0 NullCase()
{
  I64 i;
  for (i=0;i<20;i++)
    switch (i) {
      case: "Zero\n";	break; 
      case: "One\n";	break; 
      case: "Two\n";	break;
      case: "Three\n";	break;
      case 10: "Ten\n";	break;
      case: "Eleven\n";	break; 
    }
}
NullCase;
