U0 SerializeTree()
{
  CDirEntry *tmpde=FilesFind("/Demo/*.DD*",FUF_RECURSE);
  I64 size;
  U8 *ptr;
  CArcCompress *arc;
  LineRep1(tmpde); 
  LineRep2(DocPut,tmpde);
  "$$GREEN$$***************$$FG$$\n";
  ptr=DirTreeSerialize(tmpde,&size);
  DirTreeDel(tmpde);
  D(ptr,size);
  "$$GREEN$$***************:%7d$$FG$$\n",size;
  arc=CompressBuf(ptr,size);
  Free(ptr);
  D(arc,arc->compressed_size);
  "$$GREEN$$***************:%7d$$FG$$\n",size;
  ptr=ExpandBuf(arc);
  size=arc->expanded_size;
  Free(arc);
  D(ptr,size);
  "$$GREEN$$***************:%7d$$FG$$\n",size;
  tmpde=DirTreeUnserialize(ptr);
  LineRep2(DocPut,tmpde); 
  DirTreeDel(tmpde);
}
SerializeTree;
