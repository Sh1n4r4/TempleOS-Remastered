U0 BlkDevRep()
{
  I64 i;
  for (i=0;i<BLKDEVS_NUM;i++)
    if (blkdev.blkdevs[i].bd_signature==BD_SIGNATURE_VAL)
      
      ClassRep(&blkdev.blkdevs[i]);
      
      
      
}
BlkDevRep;
