/*
	GUIDO Library
	Copyright (C) 2002  Holger Hoos, Juergen Kilian, Kai Renz

	This library is free software; you can redistribute it and/or
	modify it under the terms of the GNU Lesser General Public
	License as published by the Free Software Foundation; either
	version 2.1 of the License, or (at your option) any later version.

	This library is distributed in the hope that it will be useful,
	but WITHOUT ANY WARRANTY; without even the implied warranty of
	MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
	Lesser General Public License for more details.

	You should have received a copy of the GNU Lesser General Public
	License along with this library; if not, write to the Free Software
	Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307  USA

*/
#ifndef __STRLIST_HPP
#define __STRLIST_HPP

class strlist{
  private:
    char* table[200];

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

#endif
