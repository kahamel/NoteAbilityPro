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


#include <malloc.h>
#include <string.h>
#include <stdlib.h>

#include "strlist.hpp"

strlist::strlist() {
  length=0;
}

strlist::~strlist() {
  int i;
  for (i=1; i<=length; i++) {
    free(table[i-1]);
  }
}

void strlist::clear() {
  int i;
  for (i=1; i<=length; i++) {
    free(table[i-1]);
  }
  length=0;
}

void strlist::addStr(const char *str) {
  char* s = (char *) malloc(sizeof(char)*(strlen(str)+1));
  strcpy(s,str);
  table[length]=s;
  length++;
}

int strlist::findStr(const char *str) {
  int i;
  for (i=1; i<=length; i++) {
    if (strcmp(table[i-1],str)==0)
      return(1);
  }
  return(0);
}

strlist tags11;
strlist tags13;
strlist tags2;

void initStrLists(void) {
	strlist_addStr(&tags11,"\\pageFormat");
	strlist_addStr(&tags11,"\\newPage");
	strlist_addStr(&tags11,"\\systemFormat");
	strlist_addStr(&tags11,"\\newSystem");
	strlist_addStr(&tags11,"\\staffFormat");
	strlist_addStr(&tags11,"\\staff");
	strlist_addStr(&tags11,"\\meter");
	strlist_addStr(&tags11,"\\bar");
	strlist_addStr(&tags11,"\\barline");
	strlist_addStr(&tags11,"\\doubleBar");
	strlist_addStr(&tags11,"\\repeatBegin");
	strlist_addStr(&tags11,"\\repeatEnd");
	strlist_addStr(&tags11,"\\repeatBoth");
	strlist_addStr(&tags11,"\\thinDoubleBar");
	strlist_addStr(&tags11,"\\dottedBar");
	strlist_addStr(&tags11,"\\repeatBeginBar");
	strlist_addStr(&tags11,"\\repeatEndBar");
	strlist_addStr(&tags11,"\\repeatBothBar");
	strlist_addStr(&tags11,"\\graphicRepeatBegin");
	strlist_addStr(&tags11,"\\systemMargins");
	strlist_addStr(&tags11,"\\defaultSystemMargins");
	strlist_addStr(&tags11,"\\systemMargins");
	strlist_addStr(&tags11,"\\defaultStaffLayout");
	strlist_addStr(&tags11,"\\staffLayout");
	
	strlist_addStr(&tags13,"\\clef");
	strlist_addStr(&tags13,"\\key");
	strlist_addStr(&tags13,"\\staff");
	strlist_addStr(&tags13,"\\tempo");
	
	strlist_addStr(&tags2,"\\intes");
	strlist_addStr(&tags2,"\\i");
	strlist_addStr(&tags2,"\\cresc");
	strlist_addStr(&tags2,"\\dim");
	strlist_addStr(&tags2,"\\crescBegin");
	strlist_addStr(&tags2,"\\crescEnd");
	strlist_addStr(&tags2,"\\dimBegin");
	strlist_addStr(&tags2,"\\dimEnd");
	strlist_addStr(&tags2,"\\accel");
	strlist_addStr(&tags2,"\\rit");
	strlist_addStr(&tags2,"\\accelBegin");
	strlist_addStr(&tags2,"\\accelEnd");
	strlist_addStr(&tags2,"\\ritBegin");
	strlist_addStr(&tags2,"\\ritEnd");
	strlist_addStr(&tags2,"\\instr");
	strlist_addStr(&tags2,"\\tie");
	strlist_addStr(&tags2,"\\slur");
	strlist_addStr(&tags2,"\\sl");
	strlist_addStr(&tags2,"\\stacc");
	strlist_addStr(&tags2,"\\accent");
	strlist_addStr(&tags2,"\\ten");
	strlist_addStr(&tags2,"\\marcato");
	strlist_addStr(&tags2,"\\trill");
	strlist_addStr(&tags2,"\\mord");
	strlist_addStr(&tags2,"\\turn");
	strlist_addStr(&tags2,"\\trem");
	strlist_addStr(&tags2,"\\tremolo");
	strlist_addStr(&tags2,"\\fermata");
	strlist_addStr(&tags2,"\\grace");
	strlist_addStr(&tags2,"\\cue");
	strlist_addStr(&tags2,"\\repeatBegin");
	strlist_addStr(&tags2,"\\repeatEnd");
	strlist_addStr(&tags2,"\\repeatBoth");
	strlist_addStr(&tags2,"\\thinDoubleBar");
	strlist_addStr(&tags2,"\\dottedBar");
	strlist_addStr(&tags2,"\\repeatBeginBar");
	strlist_addStr(&tags2,"\\repeatEndBar");
	strlist_addStr(&tags2,"\\repeatBothBar");	
	strlist_addStr(&tags2,"\\oct");
	strlist_addStr(&tags2,"\\beam");
	strlist_addStr(&tags2,"\\bm");
	strlist_addStr(&tags2,"\\beamsAuto");
	strlist_addStr(&tags2,"\\beamsOff");
	strlist_addStr(&tags2,"\\stemsAuto");
	strlist_addStr(&tags2,"\\stemsUp");
	strlist_addStr(&tags2,"\\stemsDown");
	strlist_addStr(&tags2,"\\tactus");
	strlist_addStr(&tags2,"\\text");
	strlist_addStr(&tags2,"\\t");
	strlist_addStr(&tags2,"\\title");
	strlist_addStr(&tags2,"\\composer");
	strlist_addStr(&tags2,"\\mark");
	strlist_addStr(&tags2,"\\label");
	strlist_addStr(&tags2,"\\staccmo");
	strlist_addStr(&tags2,"\\accentTen");
	strlist_addStr(&tags2,"\\accentStacc");
	strlist_addStr(&tags2,"\\tenStacc");
	strlist_addStr(&tags2,"\\marcatoStacc");
	strlist_addStr(&tags2,"\\hornOpen");
	strlist_addStr(&tags2,"\\hornClosed");
	strlist_addStr(&tags2,"\\harmonic");
	strlist_addStr(&tags2,"\\lv");
	strlist_addStr(&tags2,"\\accentLv");
	strlist_addStr(&tags2,"\\tenutoLv");
	strlist_addStr(&tags2,"\\marcatoLv");
	strlist_addStr(&tags2,"\\alter");  
	strlist_addStr(&tags2,"\\volta"); 
}


void freeStrLists(void) {
  tags11.clear();
  tags13.clear();
  tags2.clear(); 
}


