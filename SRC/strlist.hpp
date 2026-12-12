#include "guido.h"

class strlist{
  private:
    char* table[100];

  public:
    int length;

    strlist(void);
    ~strlist(void);
    void addStr(const char *str);
    int findStr(const char *str);
    void clear(void);
};


extern strlist tags11;
extern strlist tags13;
extern strlist tags2;

void initStrLists(void);
void freeStrLists(void);

