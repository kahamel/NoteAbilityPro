/********************************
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
********************************/
/************ 
CONTENTS OF FILE:	external defines for parsing Control Panel commands
*************/
/*********************************************************************/
/*******************************/
extern int nullProc(void);
extern int smallClefs(void);
extern int signa(void);
extern int repeat(void);
extern int globals(void);
extern int oldText(void);
extern int pedOff(void);
extern int plus(void);
extern int comma(void);
extern int dot1(void);
extern int trem(void);
extern int numbers(void);
extern int luteStaff(void);
extern int luteChars(void);
extern int accent(void);
extern int rehearsal(void);
extern int hat(void);
extern int tenuto1(void);
extern int parsea1(void);
extern int parseb1(void);
extern int parsec1(void);
extern int parsed1(void);
extern int parsee1(void);
extern int parsef1(void);
extern int parseg1(void);
extern int parseh1(void);
extern int parsek1(void);
extern int parsel1(void);
extern int parsem1(void);
extern int parsen1(void);
extern int parseo1(void);
extern int parsep1(void);
extern int parseq1(void);
extern int parser1(void);
extern int parses1(void);
extern int parset1(void);
extern int parseu1(void);
extern int parsew1(void);
extern int parsex1(void);
extern int piper(void);
extern int lyrics(void);
extern int figuredBass(void);
extern int brace(void);
extern int cBrace(void);
extern int slash(void);
extern int accs(void);
extern int nathan(void);
extern int parsez1(void);
extern int parseKeySig(void);
extern int hatProc(void);
extern int dashProc(void);
extern int hook(void);
extern int brackLProc(void);
extern int brackRProc(void);
extern int parsei1(void);
/*******************************************/
#define CLICKARRAYSIZE 96

/*******************************************/
static int (*click1Array[CLICKARRAYSIZE])(void) = {
	nullProc,smallClefs,nullProc,nullProc,signa,repeat,globals,oldText,
	brace,brace,pedOff,plus,comma,dashProc,dot1,slash,
	numbers,numbers,numbers,numbers,numbers,numbers,numbers,numbers,numbers,numbers,
	luteStaff,luteChars,nullProc,nullProc,accent,hook,accs,nullProc,nullProc,
	nullProc,nullProc,nullProc,figuredBass,nullProc,nullProc,nullProc,nullProc,
	nullProc,lyrics,nullProc,nathan,nullProc,nullProc,nullProc,rehearsal,
	nullProc,nullProc,nullProc,nullProc,nullProc,nullProc,nullProc,nullProc,
	brackLProc,trem,brackRProc,hat,tenuto1,nullProc,parsea1,parseb1,parsec1,parsed1,parsee1,
	parsef1,parseg1,parseh1,parsei1,nullProc,parsek1,parsel1,parsem1,parsen1,parseo1,parsep1,parseq1,parser1,parses1,parset1,parseu1,
	nullProc,parsew1,parsex1,nullProc,parsez1,cBrace,piper,cBrace,hatProc,nullProc};

/*******************************************/
