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
/*********************************************************************/
/************ 
CONTENTS OF FILE:	code for parsing Control Panel commands
*************/
/*********************************************************************/
#import <stdio.h>
#import "RoutineCodes.h"
#import "ascii.h"

extern char curCom[];

/*****************************************/
int hook(void)
{
	return HOOK;
}
/*****************************************/
int accs(void)
{
	if ((int)(curCom[1]) == 'd') {
		if ((int)(curCom[2]) == 's') return MOVE_DSHARP;
		else return MOVE_DFLAT;
	}
	else if ((int)(curCom[1]) == 's') {
		if ((int)(curCom[2]) == '1') return MOVE_QSHARP;
		else if ((int)(curCom[2]) == '3') return MOVE_TQSHARP;
		else return MOVE_SHARP;
	}
	else if ((int)(curCom[1]) == 'f') {
		if ((int)(curCom[2]) == '1') return MOVE_QFLAT;
		if ((int)(curCom[2]) == '3') return MOVE_TQFLAT;
		else return MOVE_FLAT;
	}
	else if ((int)(curCom[1]) == 'n') return MOVE_NATURAL;
	return 0;
}
/*****************************************/
int nullProc(void)
{
	return 0;
}
/*****************************************/
int smallClefs(void)
{
	if (((int)(curCom[1])) == 'b') {
		if (((int)(curCom[3])) == '8') return MOVEBASSOCTCLEF;
		else if (((int)(curCom[3])) == '1') return MOVEBASSDOUBLECLEF;
		else if (((int)(curCom[3])) == 's') return MOVEBASSOCLEF;
		else if (((int)(curCom[2])) == 'a') {
			if (((int)(curCom[4])) == '2' || ((int)(curCom[5])) == '2') 
				return MOVEBARITONECLEF;
			else return MOVECBARITONECLEF;
		}
		else return MOVEBASSCLEF;
	}
	if (((int)(curCom[1])) == 'a')  return MOVEALTOCLEF;
	if (((int)(curCom[1])) == 't') {
		if (((int)(curCom[2])) == 'n')
			return MOVETENORCLEF;
		else if ((int)(curCom[2]) == 't') return MOVETTREBLECLEF;
		else if ((int)(curCom[3]) == '8') return MOVESOPRANOCLEF;
		else if ((int)(curCom[3]) == '1') return MOVETREBLEDOUBLECLEF;
		else return MOVETREBLECLEF;
	}
	if (((int)(curCom[1])) == 'f') return MOVEFRENCHCLEF;
	if (((int)(curCom[1])) == 'm') return MOVECALTOCLEF;
	if (((int)(curCom[1])) == 's') return MOVECSOPRANOCLEF;
	if (((int)(curCom[1])) == 'p') {
		if (((int)(curCom[2])) == '2' ||
			((int)(curCom[3 ])) == '2') return MOVEPERC2CLEF;
		else return MOVEPERCCLEF;
	}
	return 0;
}
/*****************************************/
int signa(void)
{
	return SIGNA;
}
/*****************************************/
int repeat(void)
{
	return REPEATSIGN;
}
/*****************************************/
int globals(void)
{
	if ((int)(curCom[1]) == 'n') {
		if ((int)(curCom[2]) == 'd') return N_GRACEDOUBLEWHOLENOTE;	
		if ((int)(curCom[2]) == 'w') return N_GRACEWHOLENOTE;	
		if ((int)(curCom[2]) == 'h') return N_GRACEHALFNOTE;	
		if ((int)(curCom[2]) == 'q') return N_GRACEQUARTERNOTE;	
		if ((int)(curCom[2]) == 'e') return N_GRACEEIGHTHNOTE;	
		if ((int)(curCom[2]) == 's') return N_GRACESIXTEENNOTE;
		if ((int)(curCom[2]) == 't') return N_GRACETHIRTYNOTE;	
		if ((int)(curCom[2]) == 'x') return N_GRACESIXTYNOTE;
		if ((int)(curCom[2]) == 'l') return N_GRACELONGNOTE;	
	}	
	else if ((int)(curCom[1]) == 'r') {
		if ((int)(curCom[2]) == 'w') return GRACEWHOLEREST;	
		if ((int)(curCom[2]) == 'h') return GRACEHALFREST;	
		if ((int)(curCom[2]) == 'q') return GRACEQUARTERREST;	
		if ((int)(curCom[2]) == 'e') return GRACEEIGHTHREST;	
		if ((int)(curCom[2]) == 's') return GRACESIXTEENREST;
		if ((int)(curCom[2]) == 't') return GRACETHIRTYREST;	
		if ((int)(curCom[2]) == 'x') return GRACESIXTYREST;
		if ((int)(curCom[2]) == 'z') return GRACEONETWENTYREST;
	}	
	else if ((int)(curCom[1]) == 'd') return GRACEDOUBLEWHOLENOTE;	
	else if ((int)(curCom[1]) == 'w') return GRACEWHOLENOTE;	
	else if ((int)(curCom[1]) == 'h') return GRACEHALFNOTE;	
	else if ((int)(curCom[1]) == 'q') return GRACEQUARTERNOTE;	
	else if ((int)(curCom[1]) == 'e') return GRACEEIGHTHNOTE;	
	else if ((int)(curCom[1]) == 's') return GRACESIXTEENNOTE;
	else if ((int)(curCom[1]) == 't') return GRACETHIRTYNOTE;	
	else if ((int)(curCom[1]) == 'x') return GRACESIXTYNOTE;
	else if ((int)(curCom[1]) == 'z') return GRACEONETWENTYNOTE;
	return 0;
}
/*****************************************/
int oldText(void)
{
	if ((int)(curCom[1]) == _QUOTE) return MOVEART_SPIKER;
	else return MOVEART_SPIKE;
	return 0;
}
/*****************************************/
int pedOff(void)
{
	return PEDOFF;
}
/*****************************************/
int plus(void)
{
	return MOVEART_HNCLOSED;
}
/*****************************************/
int comma(void)
{
	return COMMA;
}
/*****************************************/
int hatProc(void)
{
	return PEDALCHANGE;
}
/*****************************************/
int dot1(void)
{
	if ((int)(curCom[1]) == '_') return MOVEART_DOTTENUTO;
	if ((int)(curCom[1]) == '>') return MOVEART_DOTACCENT;
	if ((int)(curCom[1]) == '|') {
		if ((int)(curCom[2]) == '.') return MOVEREPEATBOTH;
		else return MOVEREPEATEND;
	}
	else return MOVEART_DOT;
}
/*****************************************/
int trem(void)
{
	return TREMOLO;
}
/*****************************************/
int slash(void)
{
	return SYSTEMDIVIDER;
}
/*****************************************/
int numbers(void)
{
	return MOVETIMESIG;
}
/*****************************************/
int luteStaff(void)
{
	return LUTECHAR;
}
/*****************************************/
int luteChars(void)
{
	return LUTECHAR;
}
/*****************************************/
int accent(void)
{
	if ((int)(curCom[1]) == '.') return MOVEART_ACCENTDOT;
	else if ((int)(curCom[1]) == '_') return MOVEART_ACCENTTENUTO;
	else return MOVEART_ACCENT;
}
/*****************************************/
int rehearsal(void)
{
	return 0;
}
/*****************************************/
int hat(void)
{
	if ((int)(curCom[1]) == '^') return MOVEART_HATR;
	else return MOVEART_HAT;
}
/*****************************************/
int tenuto1(void)
{
	if ((int)(curCom[1]) == '.') return MOVEART_TENUTODOT; 
	else if ((int)(curCom[1]) == '>') return MOVEART_TENUTOACCENT; 
	else  return MOVEART_TENUTO;
}
/*****************************************/
int parsea1(void)
{
	if (curCom[1] != 0) {
		return KEYSWITCH;
	}
	return 0;
}
/*****************************************/
int brackLProc(void)
{
	if (curCom[1] != 0) {
		return KEYSWITCH;
	}
	return 0;
}
/*****************************************/
int brackRProc(void)
{
	if (curCom[1] != 0) {
		return CONTROLLERDATA;
	}
	return 0;
}

/*****************************************/
int parseb1(void)
{
	if ((int)(curCom[1]) == 'l') {
		if ((int)(curCom[2]) == '-') return MOVEDOTTEDBARLINE;
		else return MOVEBARLINE;
	}
	else if (curCom[1] >= '0' && curCom[1] <= '9') return BANKCHANGE;
	return 0;
}
/*****************************************/
int parsec1(void)
{
	if ((int)(curCom[1]) == 'o') return CODA;	
	if ((int)(curCom[1]) == '/') return CUTTIME;	
	else return COMMONTIME;	
	return 0;
}
/*****************************************/
int parsed1(void)
{
	if ((int)(curCom[1]) == 'b') {
		if ((int)(curCom[2]) == 'l') return MOVEDOUBLEBARLINE; 
		else 	return DOWNBOW;
	} 
	else return DOUBLEWHOLENOTE;
	return 0;
}
/*****************************************/
int parsee1(void)
{
	return EIGHTHNOTE;
}
/*****************************************/
int parsef1(void)
{
	if ((int)(curCom[1]) == 'p') {
		if ((int)(curCom[3]) == 'p') return FPPP;	
		else if ((int)(curCom[2]) == 'p') return FPP;	
		else return FP;
	}	
	if ((int)(curCom[1]) == 'z') return FZ;	
	if ((int)(curCom[1]) == 'e') {
		if ((int)(curCom[3]) == 'u' || (int)(curCom[4]) == 'u') 
			return FERMATABELOW;
		else return FERMATAABOVE;
	}
	if ((int)(curCom[1]) == 'f') {
    	if ((int)(curCom[2]) == 'f') {
			if ((int)(curCom[3]) == 'f') return FFFF;
			else if ((int)(curCom[3]) == 'p') {
				if ((int)(curCom[5]) == 'p') return FFFPPP;
				else if ((int)(curCom[4]) == 'p') return FFFPP;	
				else return FFFP;
			}
			else return FFF;
		}
		else if ((int)(curCom[2]) == 'p') {
			if ((int)(curCom[4]) == 'p') return FFPPP;
			else if ((int)(curCom[3]) == 'p') return FFPP;
			else return FFP;
		}		
		else return FF;
	}
	else return FORTE;}
/*****************************************/
int parseg1(void)
{
	if ((int)(curCom[1]) == 'w') return GRACEWHOLENOTE;	
	if ((int)(curCom[1]) == 'h') return GRACEHALFNOTE;	
	if ((int)(curCom[1]) == 'q') return GRACEQUARTERNOTE;	
	if ((int)(curCom[1]) == 'e') return GRACEEIGHTHNOTE;	
	if ((int)(curCom[1]) == 's') return GRACESIXTEENNOTE;
	if ((int)(curCom[1]) == 't') return GRACETHIRTYNOTE;	
	if ((int)(curCom[1]) == 'x') return GRACESIXTYNOTE;
	return 0;
}
/*****************************************/
int parseh1(void)
{
	return HALFNOTE;
}
/*****************************************/
int parsei1(void)
{
    if ((int)(curCom[1]) == '1') return NEUME_BL1;
    else if ((int)(curCom[1]) == '2') return NEUME_BL2;
    else if ((int)(curCom[1]) == '3') return NEUME_BL3;
    else if ((int)(curCom[1]) == '4') return NEUME_BL4;
    else if ((int)(curCom[1]) == '5') return NEUME_BL5;
    else if ((int)(curCom[1]) == '6') return NEUME_BL6;
    else if ((int)(curCom[1]) == '7') return NEUME_BL7;
    else if ((int)(curCom[1]) == '8') return NEUME_BL8;
    else if ((int)(curCom[1]) == '9') return NEUME_BL9;
    else return NEUME_BL0;
}

/*****************************************/
int parsek1(void)
{
	return MOVEKEYSIG;
}
/*****************************************/
int parsel1(void)
{
	if ((int)(curCom[1]) == 'v') {
		if ((int)(curCom[2]) == 'v') return LVDOWN;
		else return LVUP;
	}
	return 0;
}
/*****************************************/
int parsem1(void)
{
	if ((int)(curCom[1]) == 'p')	return MP;
	else if ((int)(curCom[1]) == 'f') return MF;
	else if ((int)(curCom[1]) == 'o') {
		if ((int)(curCom[2]) == 'r') return RMORDENT;
		else return MORDENT;
	}
	return 0;
}	
/*****************************************/
int parsen1(void)
{
	if ((int)(curCom[1]) == 'd') return N_DOUBLEWHOLENOTE;	
	if ((int)(curCom[1]) == 'w') return N_WHOLENOTE;	
	if ((int)(curCom[1]) == 'h') return N_HALFNOTE;	
	if ((int)(curCom[1]) == 'q') return N_QUARTERNOTE;	
	if ((int)(curCom[1]) == 'e') return N_EIGHTHNOTE;	
	if ((int)(curCom[1]) == 's') return N_SIXTEENNOTE;
	if ((int)(curCom[1]) == 't') return N_THIRTYNOTE;	
	if ((int)(curCom[1]) == 'x') return N_SIXTYNOTE;
	if ((int)(curCom[1]) == 'l') return N_LONGNOTE;
	return 0;
}
/*****************************************/
int parseo1(void)
{
	return MOVEART_HNOPEN;
}
/*****************************************/
int parsep1(void)
{	
    if (((int)(curCom[1])) == 'p') {
    	if (((int)(curCom[2])) == 'p') {
			if (((int)(curCom[3])) == 'p') return PPPP;
			else return PPP;
		}
		return PP;
	}
	else if (((int)(curCom[1])) == 'e') return PED;
	else if (curCom[1] >= '0' && curCom[1] <= '9') return PATCHCHANGE;
	else return PIANO;
}
/*****************************************/
int parseq1(void)
{
	return QUARTERNOTE;
}
/*****************************************/
int parser1(void)
{
	switch ((int)(curCom[1])){
		case 'd':
			return DOUBLEWHOLEREST;
		case 'w':
			return WHOLEREST;
		case 'h':
			return HALFREST;
		case 'q':
			return QUARTERREST;
		case 'e':
			return EIGHTHREST;
		case 's':
			return SIXTEENREST;
		case 't':
			return THIRTYREST;
		case 'x':
			return SIXTYREST;
		case 'z':
			return ONETWENTYREST;
		case 'v':
			return FOURBEATREST;
	}
	return 0;
}
/********************/
int parses1(void)
{
	switch ((int)(curCom[1])){
		case 'f':
			if ((int)(curCom[2]) == 'z') return SFZ;
			if ((int)(curCom[2]) == 'f' && (int)(curCom[3]) == 'z') return SFFZ;
			if ((int)(curCom[2]) == 'f' && (int)(curCom[3]) == 'p') return SFFP;
			if ((int)(curCom[2]) == 'p') return SFP;
			else return SF;
	}
	return SIXTEENNOTE;
}
/********************/
int parset1(void)
{
	if ((int)(curCom[1]) == 'u') return TURN; 
	else if ((int)(curCom[1]) == 'r') return TRILLSIMPLE;
        else return THIRTYNOTE;
}
/********************/
int parseu1(void)
{
	if ((int)(curCom[1]) == 'b') return UPBOW; 
	return 0;
}
/********************/
int parsew1(void)
{
	return WHOLENOTE;
}
/********************/
int parsex1(void)
{
	return SIXTYNOTE;
}
/********************/
int parsez1(void)
{
	return ONETWENTYNOTE;
}
/********************/
int piper(void)
{
	if ((int)(curCom[1]) == '.') return MOVEREPEATSTART;
	if ((int)(curCom[1]) == '|') {
		if ((int)(curCom[2]) == '|') return MOVETHINTRIPLEBARLINE;
		else return MOVETHINDOUBLEBARLINE;
	}
	return 0;
}
/********************/
int lyrics(void)
{
	return LYRICS;
}
/********************/
int nathan(void)
{
	if ((int)(curCom[1]) == 'd') return N_DOUBLEWHOLENOTE;	
	if ((int)(curCom[1]) == 'w') return N_WHOLENOTE;	
	if ((int)(curCom[1]) == 'h') return N_HALFNOTE;	
	if ((int)(curCom[1]) == 'q') return N_QUARTERNOTE;	
	if ((int)(curCom[1]) == 'e') return N_EIGHTHNOTE;	
	if ((int)(curCom[1]) == 's') return N_SIXTEENNOTE;
	if ((int)(curCom[1]) == 't') return N_THIRTYNOTE;	
	if ((int)(curCom[1]) == 'x') return N_SIXTYNOTE;
	if ((int)(curCom[1]) == 'l') return N_LONGNOTE;
	return 0;
}
/********************/
int figuredBass(void)
{
	return FIGUREDBASS;
}
/********************/
int brace(void)
{
	if ((int)(curCom[0]) == ')') return BRACEEND;
	else return BRACE;
}
/********************/
int cBrace(void)
{
	if ((int)(curCom[0]) == '}') return CBRACEEND;
	else return CBRACE;
}
/********************/
int parseKeySig(void)
{
	if ((int)(curCom[1]) == 'n') {
		switch ((int)(curCom[2])) {
			case 'c':
				if ((int)(curCom[3]) == 'b') return NAT_Cb_MAJOR;
				else if ((int)(curCom[3]) == '#') return NAT_Cs_MAJOR;
				else return NAT_C_MAJOR;
			case 'g':
				if ((int)(curCom[3]) == 'b') return NAT_Gb_MAJOR;
				else return NAT_G_MAJOR;
			case 'd':
				if ((int)(curCom[3]) == 'b') return NAT_Db_MAJOR;
				else return NAT_D_MAJOR;
			case 'a':
				if ((int)(curCom[3]) == 'b') return NAT_Ab_MAJOR;
				else return NAT_A_MAJOR;		
			case 'e':
				if ((int)(curCom[3]) == 'b') return NAT_Eb_MAJOR;
				else return NAT_E_MAJOR;
			case 'b':
				if ((int)(curCom[3]) == 'b') return NAT_Bb_MAJOR;
				else return NAT_B_MAJOR;
			case 'f':
				if ((int)(curCom[3]) == '#') return NAT_Fs_MAJOR;
				else return NAT_F_MAJOR;
		}
	}
	else {
		switch ((int)(curCom[1])) {
			case 'c':
				if ((int)(curCom[2]) == 'b') return Cb_MAJOR;
				else if ((int)(curCom[2]) == '#') return Cs_MAJOR;
				else return C_MAJOR;
			case 'g':
				if ((int)(curCom[2]) == 'b') return Gb_MAJOR;
				else return G_MAJOR;
			case 'd':
				if ((int)(curCom[2]) == 'b') return Db_MAJOR;
				else return D_MAJOR;
			case 'a':
				if ((int)(curCom[2]) == 'b') return Ab_MAJOR;
				else return A_MAJOR;		
			case 'e':
				if ((int)(curCom[2]) == 'b') return Eb_MAJOR;
				else return E_MAJOR;
			case 'b':
				if ((int)(curCom[2]) == 'b') return Bb_MAJOR;
				else return B_MAJOR;
			case 'f':
				if ((int)(curCom[2]) == '#') return Fs_MAJOR;
				else return F_MAJOR;
		}
	}
	return C_MAJOR;
}
/********************/
int dashProc(void)
{
	switch ((int)(curCom[1])){
		case 's':
			if ((int)(curCom[2]) == 't') return NW_STAFF;
			else return 0;
	}
	return 0;
}
/********************/

