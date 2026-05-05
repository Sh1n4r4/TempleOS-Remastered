U0 StructName(U8 *d,U8 *class_name=lastclass)
{
  "%X is a \"%s\".\n",d,class_name;
}
class Student
{
  Student *next;
  I64 age;
  U8 name[32];
} a;
class School
{
  U8 name[32];
  Student *students;
} s;
I64 i;
StructName(Fs);
StructName(&a);
StructName(&s);
StructName(&i);
PressAKey;
ClassRepD(Gs);
PressAKey;
ClassRep(Fs);
