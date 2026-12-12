/*
 * NoteAbilityPro Music Notation Software
 * Copyright (C) 1992-2026 Keith A. Hamel
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <https://gnu.org>.
 */

#include <string.h>
#include <stdlib.h>

#include "guido.h"
#include "strlist.h"
//using namespace std;


void strlist_init(strlist *s){
	s->length=0;
}

void strlist_free(strlist *s) {
	int i;
	for (i=1; i<=s->length; i++) {
		free(s->table[i-1]);
	}
}

void strlist_addStr(strlist *s, const char *str) {
	char* t = (char *) malloc(sizeof(char)*(strlen(str)+1));
	strcpy(t,str);
	s->table[s->length]=t;
	s->length++;
}

int strlist_findStr(strlist *s, const char *str) {
	int i;
	for (i=1; i<=s->length; i++) {
		if (strcmp(s->table[i-1],str)==0)
			return(1);
	}
	return(0);
}


void strlist_clear(strlist *s){
	int i;
	for (i=1; i<=s->length; i++) {
		free(s->table[i-1]);
	}
	s->length=0;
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
	strlist_addStr(&tags11,"\\instr");
	strlist_addStr(&tags11,"\\abbrev");
	strlist_addStr(&tags11,"\\abbreviation");
	strlist_addStr(&tags11,"\\braceFormat");
	strlist_addStr(&tags11,"\\measureFormat");
//THESE HAVE TO BE ADDED TO KEEP THE DURATIONS CORRECT...
	strlist_addStr(&tags11,"\\grace");	
	strlist_addStr(&tags11,"\\graceBegin");	
	strlist_addStr(&tags11,"\\graceEnd"); 
	strlist_addStr(&tags11,"\\noBarline"); 
	strlist_addStr(&tags11,"\\shortBarline"); 
	strlist_addStr(&tags11,"\\tickBarline"); 
	strlist_addStr(&tags11,"\\staffOn");
	strlist_addStr(&tags11,"\\staffOff");
	strlist_addStr(&tags11,"\\crossStaff");
	strlist_addStr(&tags11,"\\documentScale");
	
	
	strlist_addStr(&tags13,"\\clef");
	strlist_addStr(&tags13,"\\key");
	strlist_addStr(&tags13,"\\staff");
	strlist_addStr(&tags13,"\\tempo");
	strlist_addStr(&tags13,"\\grace");	
	strlist_addStr(&tags13,"\\graceBegin");	
	strlist_addStr(&tags13,"\\graceEnd"); 
	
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
	strlist_addStr(&tags2,"\\stopped");
	strlist_addStr(&tags2,"\\lv");
	strlist_addStr(&tags2,"\\accentLv");
	strlist_addStr(&tags2,"\\tenutoLv");
	strlist_addStr(&tags2,"\\marcatoLv");
	strlist_addStr(&tags2,"\\alter");	
	strlist_addStr(&tags2,"\\volta"); 
	strlist_addStr(&tags2,"\\beamBegin");	
	strlist_addStr(&tags2,"\\beamEnd"); 
	strlist_addStr(&tags2,"\\tremBegin");	
	strlist_addStr(&tags2,"\\tremEnd"); 
	strlist_addStr(&tags2,"\\tupletBegin");	
	strlist_addStr(&tags2,"\\tupletEnd"); 
	strlist_addStr(&tags2,"\\slurBegin");	
	strlist_addStr(&tags2,"\\slurEnd"); 
	strlist_addStr(&tags2,"\\graceBegin");	
	strlist_addStr(&tags2,"\\graceEnd"); 
	strlist_addStr(&tags2,"\\cueBegin");	
	strlist_addStr(&tags2,"\\cueEnd"); 
	strlist_addStr(&tags2,"\\normalHead");
	strlist_addStr(&tags2,"\\slashHead");	
	strlist_addStr(&tags2,"\\filledTriHead");	
	strlist_addStr(&tags2,"\\openTriHead");	
	strlist_addStr(&tags2,"\\filledSquareHead");	
	strlist_addStr(&tags2,"\\openSquareHead");	
	strlist_addStr(&tags2,"\\filledDiaHead");	
	strlist_addStr(&tags2,"\\openDiaHead");	
	strlist_addStr(&tags2,"\\crossHead");	
	strlist_addStr(&tags2,"\\xHead");	
	strlist_addStr(&tags2,"\\circleHead");	
	strlist_addStr(&tags2,"\\circleXHead");	
	strlist_addStr(&tags2,"\\noHead");	
	strlist_addStr(&tags2,"\\stemPos");	
	strlist_addStr(&tags2,"\\arrowUpHead");	
	strlist_addStr(&tags2,"\\arrowDownHead");	
	strlist_addStr(&tags2,"\\hLineBegin");	
	strlist_addStr(&tags2,"\\hLineEnd");	
	strlist_addStr(&tags2,"\\vLineBegin");	
	strlist_addStr(&tags2,"\\vLineEnd");	
	strlist_addStr(&tags2,"\\octBegin");	
	strlist_addStr(&tags2,"\\octEnd");	
	strlist_addStr(&tags2,"\\restPos");	
	strlist_addStr(&tags2,"\\gliss");	
	strlist_addStr(&tags2,"\\glissando");	
	strlist_addStr(&tags2,"\\slide");	
	strlist_addStr(&tags2,"\\glissBegin");	
	strlist_addStr(&tags2,"\\glissandoBegin");	
	strlist_addStr(&tags2,"\\slideBegin");	
	strlist_addStr(&tags2,"\\glissEnd");	
	strlist_addStr(&tags2,"\\glissandoEnd");	
	strlist_addStr(&tags2,"\\slideEnd");	
	strlist_addStr(&tags2,"\\breathMark");	
	strlist_addStr(&tags2,"\\upBow");	
	strlist_addStr(&tags2,"\\downBow");	
	strlist_addStr(&tags2,"\\mordent");	
	strlist_addStr(&tags2,"\\rMordent");	
	strlist_addStr(&tags2,"\\nail");	
	strlist_addStr(&tags2,"\\bartokPizz");	
	strlist_addStr(&tags2,"\\snapPizz");	
	strlist_addStr(&tags2,"\\turn");	
	strlist_addStr(&tags2,"\\symbol");	
	strlist_addStr(&tags2,"\\noSymbol");	
	strlist_addStr(&tags2,"\\fermataSlash");	
	strlist_addStr(&tags2,"\\fermSlash");	
	strlist_addStr(&tags2,"\\fermatalong");	
	strlist_addStr(&tags2,"\\fermLong");	
	strlist_addStr(&tags11,"\\crossStaff");
}

/* standard Basic GUIDO tags:
\intens, \i, \cresc, \dim, \crescBegin, \crescEnd, \dimBegin,
\imEnd, \tempo,\accel, \rit, \accelBegin, \accelEnd,
\ritBegin, \ritEnd, \instr, \tie, \slur, \sl, \stacc, \accent,
\ten, \marcato, \trill, \mord, \turn, \trem, \fermata, \grace,
\cue, \repeatBegin, \repeatEnd, \clef, \meter, \key, \oct,
\staff, \beam, \bm,\beamsAuto, \beamsOff, \stemsAuto,
\stemsUp, \stemsDown, \bar, \doubleBar, \tactus, \text, \t,
\title, \composer,\mark, \label.
*/


void freeStrLists(void) {
	strlist_clear(&tags11);
	strlist_clear(&tags13);
	strlist_clear(&tags2);
}


