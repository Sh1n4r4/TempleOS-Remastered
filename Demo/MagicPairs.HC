  if (1+n==target_sf) {
    while (i++<sqrt_primes) {
      k=0;
      while (!(n%p->prime)) {
	n/=p->prime;
	k++;
      }
      if (k) {
	pp=p->pp+(k-1);
	if (ModU64(&target_sf,pp->sumfact))
	  return FALSE;
	if (n==1) {
	  if (target_sf==1)
	    return TRUE;
	  else
	    return FALSE;
	}
      }
      p++;
    }
    if (1+n==target_sf)
      return TRUE;
    else
      return FALSE;
  }
  k=Sqrt(n);
  if (k*k==n) {
    if (1+k+n==target_sf)
      return TRUE;
    else
      return FALSE;
  } else {
    
    
    
    
    
    
    
    
    
    b=n+1-target_sf;
    disc=b*b-4*n;
    if (disc<0)
      return FALSE;
    x1=(-b-Sqrt(disc))/2;
    if (x1<=1)
      return FALSE;
    x2=n/x1;
    if (x2>1 && x1*x2==n)
      return TRUE;
    else
      return FALSE;
  }
}
U0 PutFactors(I64 n) 
{
  I64 i,k,sqrt=Ceil(Sqrt(n));
  for (i=2;i<=sqrt;i++) {
    k=0;
    while (!(n%i)) {
      k++;
      n/=i;
    }
    if (k) {
      "%d",i;
      if (k>1)
	"^%d",k;
      '' CH_SPACE;
    }
  }
  if (n!=1)
    "%d ",n;
}
class RangeJob
{
  CDoc *doc;
  I64 num,lo,hi,N,sqrt_primes,cbrt_primes;
  Prime *primes;
  CJob *cmd;
} rj[mp_cnt];
I64 TestCoreSubRange(RangeJob *r)
{
  I64 i,j,m,n,n2,sf,res=0,range=r->hi-r->lo,
	*sumfacts=MAlloc(range*sizeof(I64)),
	*residue =MAlloc(range*sizeof(I64));
  U16 *pow_cnt =MAlloc(range*sizeof(U16));
  Prime *p=r->primes;
  PowPrime *pp;
  MemSetI64(sumfacts,1,range);
  for (n=r->lo;n<r->hi;n++)
    residue[n-r->lo]=n;
  for (j=0;j<r->sqrt_primes;j++) {
    MemSet(pow_cnt,0,range*sizeof(U16));
    m=1;
    for (i=0;i<p->pow_cnt;i++) {
      m*=p->prime;
      n=m-r->lo%m;
      while (n<range) {
	pow_cnt[n]++;
	n+=m;
      }
    }
    for (n=0;n<range;n++)
      if (i=pow_cnt[n]) {
	pp=&p->pp[i-1];
	sumfacts[n]*=pp->sumfact;
	residue [n]/=pp->n;
      }
    p++;
  }
  for (n=0;n<range;n++)
    if (residue[n]!=1)
      sumfacts[n]*=1+residue[n];
  for (n=r->lo;n<r->hi;n++) {
    sf=sumfacts[n-r->lo];
    n2=sf-n-1;
    if (n<n2<r->N) {
      if (r->lo<=n2<r->hi && sumfacts[n2-r->lo]-n2-1==n ||
	    TestSumFact(n2,sf,r->sqrt_primes,r->cbrt_primes,r->primes)) {
	DocPrint(r->doc,"%u:%u\n",n,sf-n-1);
	res++;
      }
    }
  }
  Free(pow_cnt);
  Free(residue);
  Free(sumfacts);
  return res;
}
#define CORE_SUB_RANGE	0x1000
I64 TestCoreRange(RangeJob *r)
{
  I64 i,n,res=0;
  RangeJob rj;
  MemCpy(&rj,r,sizeof(RangeJob));
  for (i=r->lo;i<r->hi;i+=CORE_SUB_RANGE) {
    rj.lo=i;
    rj.hi=i+CORE_SUB_RANGE;
    if (rj.hi>r->hi)
      rj.hi=r->hi;
    res+=TestCoreSubRange(&rj);
    n=rj.hi-rj.lo;
    lock {progress1+=n;}
    Yield;
  }
  return res;
}
I64 MagicPairs(I64 N)
{
  F64 t0=tS;
  I64 res=0;
  I64 sqrt_primes,cbrt_primes,num_powprimes,
	i,k,n=(N-1)/mp_cnt+1;
  Prime *primes=PrimesNew(N,&sqrt_primes,&cbrt_primes);
  PowPrime *powprimes=PowPrimesNew(N,sqrt_primes,primes,&num_powprimes);
  "N:%u SqrtPrimes:%u CbrtPrimes:%u PowersOfPrimes:%u\n",
	N,sqrt_primes,cbrt_primes,num_powprimes;
  progress1=0;
  *progress1_desc=0;
  progress1_max=N;
  k=2;
  for (i=0;i<mp_cnt;i++) {
    rj[i].doc=DocPut;
    rj[i].num=i;
    rj[i].lo=k;
    k+=n;
    if (k>N) k=N;
    rj[i].hi=k;
    rj[i].N=N;
    rj[i].sqrt_primes=sqrt_primes;
    rj[i].cbrt_primes=cbrt_primes;
    rj[i].primes=primes;
    rj[i].cmd=JobQue(&TestCoreRange,&rj[i],mp_cnt-1-i,0);
  }
  for (i=0;i<mp_cnt;i++)
    res+=JobResGet(rj[i].cmd);
  Free(powprimes);
  Free(primes);
  "Found:%u Time:%9.4f\n",res,tS-t0;
  progress1=progress1_max=0;
  return res;
}
MagicPairs(1000000);
