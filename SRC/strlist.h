//#include "guidoNew.h"

typedef struct{
  char* table[200];
  int length;
} strlist;


void strlist_init(strlist *s);
void strlist_free(strlist *s);
void strlist_addStr(strlist *s, const char *str);
int strlist_findStr(strlist *s, const char *str);
void strlist_clear(strlist *s);

extern strlist tags11;
extern strlist tags13;
extern strlist tags2;

void initStrLists(void);
void freeStrLists(void);

