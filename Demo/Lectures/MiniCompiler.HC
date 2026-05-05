#define TK_EOF		0
#define TK_NUM		1
#define TK_OP		2
#define TK_LEFT		3
#define TK_RIGHT	4
#define OP_MUL		1
#define OP_DIV		2
#define OP_ADD		3
#define OP_SUB		4
I64 Lex(U8 **_src,I64 *num)
{
  U8 *src=*_src;
  I64 i;
  while (TRUE) {
    switch (*src) {
      case 0:
      case ';':
	*_src=src;
	return TK_EOF;
      case CH_SPACE:
      case '\r':
      case '\n':
	src++;
	break;
      case '0'...'9':
	i=0;
	do {
	  i=i*10+*src-'0';
	  src++;
	} while ('0'<=*src<='9');
	*num=i;
	*_src=src;
	return TK_NUM;
      case '*':
	*num=OP_MUL;
	*_src=src+1;
	return TK_OP;
      case '/':
	*num=OP_DIV;
	*_src=src+1;
	return TK_OP;
      case '+':
	*num=OP_ADD;
	*_src=src+1;
	return TK_OP;
      case '-':
	*num=OP_SUB;
	*_src=src+1;
	return TK_OP;
      case '(':
	*_src=src+1;
	return TK_LEFT;
      case ')':
	*_src=src+1;
	return TK_RIGHT;
      default:
	throw;
    }
  }
}
#define PREC_EOF	0
#define PREC_TERM	1
#define PREC_MUL	2
#define PREC_ADD	3
#define PREC_PAREN	4
extern I64 Parse(U8 **_src,U8 **_dst);
U0 PrsTerm(U8 **_src,U8 **_dst,I64 prec)
{
  I64 i;
  U8 *src2;
  U8 *dst2;
  if (Parse(_src,_dst)==PREC_TERM) {
    src2=*_src;
    dst2=*_dst;
    while (TRUE) {
      i=Parse(&src2,&dst2);
      if (PREC_MUL<=i<prec) {
	*_src=src2;
	*_dst=dst2;
      } else
	break;
    }
  } else
    throw;
}
I64 Parse(U8 **_src,U8 **_dst)
{
  I64 i;
  U8 *dst=*_dst;
  switch (Lex(_src,&i)) {
    case TK_EOF:
      *dst++=0x58; 
      *dst++=0xC3; 
      *_dst=dst;
      return PREC_EOF;
    case TK_NUM:
      *dst++=0x48; 
      *dst++=0xB8; 
      *dst(I64 *)++=i;
      *dst++=0x50; 
      *_dst=dst;
      return PREC_TERM;
    case TK_LEFT:
      PrsTerm(_src,_dst,PREC_PAREN);
      if (Parse(_src,_dst)!=PREC_PAREN)
	throw;
      return PREC_TERM;
    case TK_RIGHT:
      return PREC_PAREN;
    case TK_OP:
      switch (i) {
	case OP_MUL:
	  PrsTerm(_src,&dst,PREC_MUL);
	  *dst++=0x5A; 
	  *dst++=0x58; 
	  *dst++=0x48; 
	  *dst++=0x0F;
	  *dst++=0xAF; 
	  *dst++=0xC2;
	  *dst++=0x50; 
	  *_dst=dst;
	  return PREC_MUL;
	case OP_DIV:
	  PrsTerm(_src,&dst,PREC_MUL);
	  *dst++=0x5B; 
	  *dst++=0x58; 
	  *dst++=0x33; 
	  *dst++=0xD2;
	  *dst++=0x48; 
	  *dst++=0xF7; 
	  *dst++=0xFB;
	  *dst++=0x50; 
	  *_dst=dst;
	  return PREC_MUL;
	case OP_ADD:
	  PrsTerm(_src,&dst,PREC_ADD);
	  *dst++=0x5A; 
	  *dst++=0x58; 
	  *dst++=0x48; 
	  *dst++=0x03; 
	  *dst++=0xC2;
	  *dst++=0x50; 
	  *_dst=dst;
	  return PREC_ADD;
	case OP_SUB:
	  PrsTerm(_src,&dst,PREC_ADD);
	  *dst++=0x5A; 
	  *dst++=0x58; 
	  *dst++=0x48; 
	  *dst++=0x2B; 
	  *dst++=0xC2;
	  *dst++=0x50; 
	  *_dst=dst;
	  return PREC_ADD;
      }
  }
}
U0 Main()
{
  U8 *src,*src2,*code,*dst;
  
  
  code=MAlloc(512,Fs->code_heap);
  while (TRUE) {
    "This will compile an expression\n"
	  "consisting of ints, parentheses\n"
	  "and the operators +,-,* and /.\n";
    src=GetStr;
    if (*src) {
      src2=src;
      dst=code;
      try {
	PrsTerm(&src2,&dst,PREC_PAREN);
	if (Parse(&src2,&dst)!=PREC_EOF)
	  throw;
	"$$RED$$This code is not efficient, but the compiler is simple.$$FG$$\n";
	Un(code,dst-code); 
	
	"$$LTBLUE$$Answer:%d$$FG$$\n",Call(code);
      } catch {
	"$$RED$$Error$$FG$$\n";
	PutExcept;
      }
      Free(src);
    } else {
      Free(src);
      break;
    }
  }
  Free(code);
}
Main;
