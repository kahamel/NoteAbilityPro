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
/*******************************/
/*        Utilities.c		   */
/*******************************/
#import <stdio.h>
#import <objc/objc.h>
#import <math.h>
#import <string.h>
#import "keynums.h"
#import "RoutineCodes.h"
#import "ascii.h"

#define ARR_LEFT 	((unsigned short)0xAC)
#define ARR_UP 	((unsigned short)0xAD)
#define ARR_RIGHT ((unsigned short)0xAE)
#define ARR_DOWN 	((unsigned short)0xAF)
#define MAC_ARR_LEFT 	((unsigned short)63234)
#define MAC_ARR_UP 	((unsigned short)63232)
#define MAC_ARR_RIGHT ((unsigned short)63235)
#define MAC_ARR_DOWN 	((unsigned short)63233)
/********* GLOBAL TABLES AND ARRAYS *************/
int braceConvert[NUM_REAL_BRACES] = {BRACE, CBRACE,THINBRACE,BLBRACE,
    NOBRACE};
/*******************************/
float durTable[NUM_NOTE_TYPES] = {DOUBLEWHOLE_DUR,WHOLE_DUR,HALF_DUR,
    QUARTER_DUR,EIGHTH_DUR,SIXTEEN_DUR,THIRTY_DUR,SIXTY_DUR,ONETWENTY_DUR};
/*******************************/
float durRestTable[NUM_REST_TYPES] = {DOUBLEWHOLE_DUR,WHOLE_DUR,HALF_DUR,
    QUARTER_DUR,EIGHTH_DUR,SIXTEEN_DUR,THIRTY_DUR,SIXTY_DUR,ONETWENTY_DUR, WHOLE_DUR};
/*******************************/
int baseValueTable[NUM_CLEFS]={TREBLE_BASE,BASS_BASE,ALTO_BASE,
    TENOR_BASE,SOPRANO_BASE,T_TENOR_BASE,BASSOCT_BASE,PERC_BASE,TREBLE_BASE,
    D_TREBLE_BASE, D_BASS_BASE, FRENCH_BASE, BARITONE_BASE, CALTO_BASE, CSOPRANO_BASE, BARITONE_BASE, BASSO_BASE, TREBLE_BASE, BASSUP_BASE,
    MEDC1BASE, MEDC2BASE, MEDF1BASE, MEDF2BASE,TREBLE_BASE,TREBLE_BASE, TREBLE_BASE};
/*******************************/
/*******************************/
int stepTable[KEYLOOKUP_SIZE] = {
    0,1,2,2,3,3,4,4,5,6,6,7,
    0,1,1,2,3,3,4,4,5,6,6,7,
    0,1,1,2,3,3,4,4,5,5,6,7,
    0,1,1,2,2,3,4,4,5,5,6,7,
    0,1,1,2,2,3,4,4,5,5,6,6,
    0,1,1,2,2,3,3,4,5,5,6,6,
    0,0,1,2,2,3,3,4,5,5,6,6,
    0,0,1,2,2,3,3,4,4,5,6,6,
    0,0,1,1,2,3,3,4,4,5,6,6,
    0,0,1,1,2,3,3,4,4,5,5,6,
    0,0,1,1,2,2,3,4,4,5,5,6,
    -1,0,1,1,2,2,3,4,4,5,5,6,
    -1,0,1,1,2,2,3,3,4,5,5,6,
    -1,0,0,1,2,2,3,3,4,5,5,6,
    -1,0,0,1,2,2,3,3,4,4,5,6};
/*******************************/
int accTable[KEYLOOKUP_SIZE] = {
    NATURAL,NOACC,DBLFLAT,NOACC,NOACC,NATURAL,NOACC,NATURAL,NOACC,DBLFLAT,NOACC,NOACC,
    NATURAL,NOACC,NATURAL,NOACC,FLAT,NOACC,NOACC,NATURAL,NOACC,DBLFLAT,NOACC,NOACC,
    NOACC,NOACC,NATURAL,NOACC,FLAT,NOACC,NOACC,NATURAL,NOACC,NATURAL,NOACC,FLAT,
    NOACC,NOACC,NATURAL,NOACC,NATURAL,NOACC,FLAT,NOACC,NOACC,NATURAL,NOACC,FLAT,
    NOACC,FLAT,NOACC,NOACC,NATURAL,NOACC,FLAT,NOACC,NOACC,NATURAL,NOACC,NATURAL,
    NOACC,FLAT,NOACC,NOACC,NATURAL,NOACC,SHARP,NOACC,FLAT,NOACC,NOACC,NATURAL,
    NOACC,SHARP,NOACC,FLAT,NOACC,NOACC,SHARP,NOACC,FLAT,NOACC,NOACC,NATURAL,
    NOACC,SHARP,NOACC,FLAT,NOACC,NOACC,SHARP,NOACC,SHARP,NOACC,FLAT,NOACC,
    NOACC,SHARP,NOACC,SHARP,NOACC,NATURAL,NOACC,NOACC,SHARP,NOACC,FLAT,NOACC,
    NATURAL,NOACC,NOACC,SHARP,NOACC,NATURAL,NOACC,NOACC,SHARP,NOACC,SHARP,NOACC,
    NATURAL,NOACC,NOACC,SHARP,NOACC,SHARP,NOACC,NATURAL,NOACC,NOACC,SHARP,NOACC,
    SHARP,NOACC,NATURAL,NOACC,NOACC,SHARP,NOACC,NATURAL,NOACC,NOACC,SHARP,NOACC,
    SHARP,NOACC,NATURAL,NOACC,NOACC,SHARP,NOACC,DBLSHARP,NOACC,NATURAL,NOACC,NOACC,
    SHARP,NOACC,DBLSHARP,NOACC,NATURAL,NOACC,NOACC,DBLSHARP,NOACC,NATURAL,NOACC,NOACC,
    NOACC,NOACC,DBLSHARP,NOACC,NATURAL,NOACC,NOACC,DBLSHARP,NOACC,DBLSHARP,NOACC,NATURAL};
/*******************************/
#define SECOND_ROW 9
int clefConvert[NUM_CLEFS + 1] = {TREBLECLEF,ALTOCLEF,TENORCLEF,BASSCLEF,SOPRANOCLEF,TTREBLECLEF,BASSOCTCLEF,
    PERCCLEF, NULLIMAGE, TREBLEDOUBLECLEF, BASSDOUBLECLEF, FRENCHCLEF, CBARITONECLEF, CALTOCLEF, CSOPRANOCLEF, BARITONECLEF, BASSOCLEF, PERC2CLEF, BASSOCTUPCLEF,
    MEDC1CLEF, MEDC2CLEF, MEDF1CLEF, MEDF2CLEF, LACHCLEF, STRINGCLEF, TABCLEF, NTREBLECLEF, NBASSCLEF, NALTOCLEF, NULLIMAGE};
/*******************************/
int moveClefConvert[NUM_CLEFS + 1] = {MOVETREBLECLEF,MOVEALTOCLEF,MOVETENORCLEF,MOVEBASSCLEF,MOVESOPRANOCLEF,
    MOVETTREBLECLEF,MOVEBASSOCTCLEF,MOVEPERCCLEF,NULLIMAGE,
    MOVETREBLEDOUBLECLEF, MOVEBASSDOUBLECLEF, MOVEFRENCHCLEF, MOVECBARITONECLEF,
    MOVECALTOCLEF, MOVECSOPRANOCLEF, MOVEBARITONECLEF, MOVEBASSOCLEF,
    MOVEPERC2CLEF, MOVEBASSOCTUPCLEF, MOVEMEDC1CLEF, MOVEMEDC2CLEF, MOVEMEDF1CLEF, MOVEMEDF2CLEF, MOVELACHCLEF, MOVESTRINGCLEF,  MOVETABCLEF, MOVENTREBLECLEF,
    MOVENBASSCLEF, MOVENALTOCLEF, NULLIMAGE};

/*******************************/
int keyNoteTable[KEYTABLE_SIZE] =
{c00k,d00k,e00k,f00k,g00k,a00k,b00k,c0k,d0k,e0k,f0k,g0k,a0k,b0k,
    c1k,d1k,e1k,f1k,g1k,a1k,b1k,c2k,d2k,e2k,f2k,g2k,a2k,b2k,
    c3k,d3k,e3k,f3k,g3k,a3k,b3k,c4k,d4k,e4k,f4k,g4k,a4k,b4k,
    c5k,d5k,e5k,f5k,g5k,a5k,b5k,c6k,d6k,e6k,f6k,g6k,a6k,b6k,
    c7k,d7k,e7k,f7k,g7k,a7k,b7k,c8k,d8k,e8k,f8k,g8k,a8k,b8k,
    c9k,d9k,e9k,f9k,g9k};
/*******************************/
int keySigTable[KEYSIGTABLE_SIZE] = {
    -1,-1,-1,-1,-1,-1,-1, 	-1,-1,-1,0,-1,-1,-1,	0,-1,-1,0,-1,-1,-1,
    0,-1,-1,0,0,-1,-1,		0,0,-1,0,0,-1,-1,		0,0,-1,0,0,0,-1,
    0,0,0,0,0,0,-1,			0,0,0,0,0,0,0,			0,0,0,1,0,0,0,
    1,0,0,1,0,0,0,			1,0,0,1,1,0,0,			1,1,0,1,1,0,0,
    1,1,0,1,1,1,0,			1,1,1,1,1,1,0,			1,1,1,1,1,1,1};
/*******************************/
float measureDiv[NUM_UNITS_TYPES] = {72.0, 28.34646, 1.0, 12.0};
/*******************************/
int iRound(float value)
{
    if (value - (int)value > .5)
        return ((int)(value + 1.0));
    else
        return ((int)(value));
}
/*******************************/
int isANumber(char c)
{
    if (c >= 48 && c <= 57) return YES;
    if (c == ':') return YES;
    if (c == '.') return YES;
    return NO;
}

/*******************************/
float khRound64(float value)
{
    return ((float)(iRound(value * 16.0))) / 16.0;
}
/*******************************/
float fAbs(float value)
{
    return (value >= 0.0 ? value : -value);
}
/*******************************/
float fRem(float val1, float val2)
{
    while (val1 >= val2) val1 -= val2;
    return val1;
}
/*******************************/
int khAbs(int value)
{
    return (value >= 0 ? value : -value);
}
/*******************************/
float halfRound(float value)
{
    return ((float)((int)(value * 2))) / 2.0;
}
/*******************************/
float quarterRound(float value)
{
    return ((float)((int)(value * 4))) / 4.0;
}
/*******************************/
float khRound(float value)
{
    if (value < 0.0) {
        if (value - (int)value < -.5)
            return ((float)(int)(value - 1));
        else
            return ((float)(int)(value));
    }
    else {
        if (value - (int)value > .5)
            return ( (float)(int)(value + 1));
        else
            return ((float)(int)(value));
    }
}
/*******************************/
int getBaseValue(int clef)
{
    if (clef <= PERCCLEF) return baseValueTable[clef - TREBLECLEF];
    else if (clef <= TABCLEF) return baseValueTable[clef - TREBLEDOUBLECLEF + SECOND_ROW];
    else return TREBLE_BASE;
}
/*******************************/
float roundFour(float value)
{
    return ((float)(iRound(value * 10000.0))) / 10000.0;
}
/*******************************/
float roundThree(float value)
{
    return ((float)(iRound(value * 1000.0))) / 1000.0;
}
/*******************************/
float roundTempo(float value)
{
    return ((float)(iRound(value * 1000.0))) / 1000.0;
}
/*******************************/

float roundTwo(float value)
{
    return (round(value * 4.0)) / 4.0;
}
/*******************************/
float durRound(float value)
{
    return ((khRound(value * 100000.0))/ 100000.0);
}
/*******************************/
/*  in this case we do a durRound and then we check
 to see if the result should be adjusted to the nearest beat ro subbeat....
 */
float smartDurRound(float value)
{
    float val = ((khRound(value * 100000.0))/ 100000.0);
    float dec = val - (int)val;
    if (dec < .0001) return floor(val);
    else if (dec > .9999) return ceil(val);
    else if (dec < .5001 && dec > .4999) return floor(val) + 0.5;
    else if (dec < .7501 && dec > .7499) return floor(val) + 0.75;
    else if (dec < .2501 && dec > .2499) return floor(val) + 0.25;
    return val;
}

/*******************************/
BOOL isANote(int rCode)
{
    if (rCode >= DOUBLEWHOLENOTE && rCode <= CHORD) return YES;
    return NO;
}
/*******************************/
BOOL isANathanNote(int rCode)
{
    if (rCode >= N_DOUBLEWHOLENOTE && rCode <= N_LONGNOTE) return YES;
    return NO;
}
/*******************************/
BOOL isANathanGraceNote(int rCode)
{
    if (rCode >= N_GRACEDOUBLEWHOLENOTE && rCode <= N_GRACECHORD) return YES;
    return NO;
}
/*******************************/
BOOL isANoteOrNathan(int rCode)
{
    if (isANote(rCode)) return YES;
    if (isANathanNote(rCode)) return YES;
    return NO;
}
/*******************************/
BOOL isAChord(int rCode)
{
    if ((rCode == CHORD) || (rCode == GRACECHORD)) return YES;
    if ((rCode == N_CHORD) || (rCode == N_GRACECHORD)) return YES;
    return NO;
}
/*******************************/
BOOL isARest(int rCode)
{
    if (rCode >= DOUBLEWHOLEREST && rCode <= FOURBEATREST) return YES;
    return NO;
}
/*******************************/
BOOL isANoteOrRest(int rCode)
{
    if (isANote(rCode) || isARest(rCode) || isANathanNote(rCode)) return YES;
    return NO;
}
/*******************************/
BOOL isAGraceNote(int rCode)
{
    if (rCode >= GRACEDOUBLEWHOLENOTE && rCode <= GRACECHORD) return YES;
    return NO;
}
/*******************************/
BOOL isAnyGraceNote(int rCode)
{
    if (isAGraceNote(rCode) || isANathanGraceNote(rCode)) return YES;
    return NO;
}
/*******************************/
BOOL isAnyNote(int rCode)
{
    if (isANote(rCode) || isAGraceNote(rCode) || isANathanNote(rCode) ||
        isANathanGraceNote(rCode)) return YES;
    return NO;
}
/*******************************/
BOOL isAGraceRest(int rCode)
{
    if (rCode >= GRACEWHOLEREST && rCode <= GRACESIXTYREST) return YES;
    return NO;
}
/*******************************/
BOOL isAnyRest(int rCode)
{
    if (isARest(rCode) || isAGraceRest(rCode)) return YES;
    return NO;
}
/*******************************/
BOOL isAGraceImage(int rCode)
{
    if (isAGraceNote(rCode)) return YES;
    if (isANathanGraceNote(rCode)) return YES;
    if (isAGraceRest(rCode)) return YES;
    return NO;
}
/*******************************/
BOOL isAnyNoteOrRest(int rCode)
{
    if (isAnyNote(rCode)) return YES;
    if (isAnyRest(rCode)) return YES;
    return NO;
}

/*******************************/
BOOL isAnyNoteOrLuteCharOrPChange(int rCode)
{
    if (isAnyNote(rCode)) return YES;
    if (rCode == LUTECHAR) return YES;
    if (rCode == TABCHAR) return YES;
    if (rCode == PATCHCHANGE) return YES;
    if (rCode == BANKCHANGE) return YES;
    return NO;
}
/*******************************/
BOOL isAnyNoteOrLuteChar(int rCode)
{
    if (isAnyNote(rCode)) return YES;
    if (rCode == LUTECHAR) return YES;
    if (rCode == TABCHAR) return YES;
    return NO;
}
/*******************************/
BOOL isANoteOrRestNotWhole(int rCode)
{
    if (rCode == WHOLEREST || rCode == DOUBLEWHOLEREST) return NO;
    if (isANoteOrRest(rCode)) return YES;
    return NO;
}
/*******************************/
BOOL isAnyNoteOrRestOrLyric(int rCode)
{
    if (isAnyNoteOrRest(rCode)) return YES;
    if (rCode == LYRICS) return YES;
    if (rCode == FIGUREDBASS) return YES;
    return NO;
}
/*******************************/
BOOL isANoteOrRestOrLyric(int rCode)
{
    if (isANoteOrRest(rCode)) return YES;
    if (rCode == LYRICS) return YES;
    if (rCode == FIGUREDBASS) return YES;
    if (rCode == CYPHER) return YES;  //KAH added this
    if (rCode == ANCIENT) return YES;  //KAH added this
    return NO;
}
/*******************************/
BOOL isANoteWriterImage (int rCode)
{
    if (rCode > NW_BASE) return YES;
    return NO;
}
/*******************************/
BOOL isANoteWriterNote(int rCode)
{
    switch(rCode) {
        case NW_DW:
        case NW_W:
        case NW_HALF:
        case NW_Q:
        case NW_E:
        case NW_SI:
        case NW_TSEC:
        case NW_SFT:
        case NW_XNOTE:
        case NW_GFS:
        case NW_GFD:
        case NW_GFT:
        case NW_DIA:
        case NW_GBNOTE:
        case NW_GRACE:
        case NW_SDIA:
        case NW_QFLAG:
        case NW_DFLAG:
        case NW_SFLAG:
        case NW_TFLAG:
        case NW_STEM:
            return YES;
    }
    return NO;
}
/*******************************/
BOOL isANoteWriterRest(int rCode)
{
    switch(rCode) {
        case NW_RW:
        case NW_RH:
        case NW_RQ:
        case NW_RE:
        case NW_RSI:
        case NW_RTS:
        case NW_RSF:
        case NW_RWD:
        case NW_RHD:
            return YES;
    }
    return NO;
}
/*******************************/
BOOL isANoteWriterNoteOrRest(int rCode)
{
    if (isANoteWriterNote(rCode)) return YES;
    if (isANoteWriterRest(rCode)) return YES;
    return NO;
}
/*******************************/
BOOL isANoteWriterBeam(int rCode)
{
    switch (rCode) {
        case NW_MULTBEAM:
        case NW_BEAMU:
            return YES;
            break;
    }
    return NO;
}
/*******************************/
BOOL isANoteWriterGraphic(int rCode)
{
    switch (rCode) {
        case NW_BRACE1:
        case NW_CBRACE1:
        case NW_CBRACE2:
        case NW_CBRACE3:
        case NW_CRESC:
        case NW_DRAWLINE:
        case NW_DASH:
        case NW_DASHDOT:
        case NW_PIPE:
        case NW_PIPEDOT:
        case NW_BACKSLASH:
        case NW_SLASH:
        case NW_DRAWRECT:
        case NW_DRAWOVAL:
        case NW_MEREST:
        case NW_TRILL:
        case NW_OCTA:
        case NW_OCTB:
        case NW_ARP:
        case NW_X:
        case NW_Y:
        case NW_XY:
        case NW_BRACKETA:
        case NW_BRACKETB:
        case NW_MULTBEAM:
        case NW_SLUR:
        case NW_CURVE:
        case NW_BEAMU:
            return YES;
            break;
    }
    return NO;
}
/*******************************/
BOOL isAGraphic(int rCode)
{
    if (rCode >= LINEHOR && rCode <= BRACEEND) return YES;
    if (rCode == BRACE || rCode == CBRACE) return YES;
    if (rCode == NW_STAFF) return YES;
    if (isANoteWriterGraphic(rCode)) return YES;
    if (rCode == IMPORT_BPF) return YES;
    if (rCode == DOUBLESLUR) return YES;
    if (rCode == FREEGRAPHIC) return YES;
    if (rCode == EXTENDED_PEDAL) return YES;
    return NO;
}
/*******************************/
BOOL isASlur(int rCode)
{
    if (rCode == SLUR || rCode == CURVE || rCode == NW_SLUR || rCode == NW_CURVE || rCode == DOUBLESLUR) return YES;
    return NO;
}
/*******************************/
BOOL isALine(int rCode)
{
    if (rCode == LINE || rCode == LINEHOR ||rCode == CURVE) return YES;
    return NO;
}
/*******************************/
BOOL isADrawGraphic(int rCode)
{
    if (rCode >= LINE && rCode <= RECTANGLE) return YES;
    if (rCode == CURVE) return YES;
    if (rCode == LINEHOR) return YES;
    if (rCode == FREEGRAPHIC) return YES;
    if (rCode == EXTENDED_PEDAL) return YES;
    return NO;
}
/*******************************/
BOOL isADrawOrImportGraphic(int rCode)
{
    if (isADrawGraphic(rCode)) return YES;
    if (rCode == IMPORT_GRAPHIC) return YES;
    return NO;
}
/*******************************/
BOOL isAnASText(int rCode)
{
    if (rCode == AS_FWDTEXT || rCode == AS_PFWDTEXT || rCode == AS_GFWDTEXT || rCode == AS_LFWDTEXT || rCode == AS_KILLFWDTEXT) return YES;
    return NO;
}
/*******************************/
BOOL isATextImage(int rCode)
{
    if (rCode == TEXT || rCode == DIMTEXT || rCode == MAXTEXT || rCode == AS_FWDTEXT || rCode == AS_PFWDTEXT || rCode == AS_GFWDTEXT || rCode == AS_LFWDTEXT || rCode == AS_KILLFWDTEXT || rCode == TEMPO_TEXT) return YES;
    return NO;
}
/*******************************/
BOOL isTextOrLyric(int rCode)
{
    if (isATextImage(rCode) || rCode == LYRICS || rCode == FIGUREDBASS) return YES;
    return NO;
}
/*******************************/
BOOL isALyric(int rCode)
{
    if (rCode == LYRICS || rCode == FIGUREDBASS) return YES;
    return NO;
}
/*******************************/
BOOL isADynamic(int rCode)
{
    if (rCode >= SFFP && rCode <= FFFPPP) return YES;
    return NO;
}
/*******************************/
BOOL isAnArticulation(int rCode)
{
    if (rCode >= ART_ACCENT && rCode <= ART_HNOPEN) return YES;
    if (rCode >= ART_LV && rCode <= ART_HATLV) return YES;
    return NO;
}
/*******************************/
BOOL isAFermata(int rCode)
{
    if (rCode >= FERMSLASH && rCode <= FERMPLUS) return YES;
    if (rCode >= SYMBOLTURN && rCode <= SYMBOLEXTRA) return YES;
    if (rCode >= SYMBOLBARTOK && rCode <= SYMBOLNAILPIZZ) return YES;
    if (rCode == FERMANGLED) return YES;
    return NO;
}
/*******************************/
BOOL isAMoveAcc(int rCode)
{
    if (rCode >= MOVE_DSHARP && rCode <= MOVE_TQFLAT) return YES;
    return NO;
}
/*******************************/
BOOL isATuplet(int rCode)
{
    if (rCode == TUPLET) return YES;
    return NO;
}
/*******************************/
BOOL isAMoveArtic(int rCode)
{
    if (rCode >= MOVEART_ACCENT && rCode <= MOVEART_HNOPEN) return YES;
    return NO;
}
/*******************************/
BOOL isAClef(int rCode)
{
    if (rCode >= TREBLECLEF && rCode <= PERCCLEF) return YES;
    if (rCode >= TREBLEDOUBLECLEF && rCode <= NALTOCLEF) return YES;
    return NO;
}
/*******************************/
BOOL isAnOrnament(int rCode)
{
    if (rCode >= SIGNA && rCode <= TRILLSIMPLE) return YES;
    else if (rCode == LVUP || rCode == LVDOWN) return YES;
    else if (rCode == TREMOLO) return YES;
    else if (rCode == HOOK) return YES;
    else if (rCode >= NEUME_BL0 && rCode <= NEUME_BL9) return YES;
    return NO;
}
/*******************************/
BOOL isAMoveableClef(int rCode)
{
    if (rCode >= MOVETREBLECLEF && rCode <= MOVEPERCCLEF) return YES;
    if (rCode >= MOVETREBLEDOUBLECLEF && rCode <= MOVENALTOCLEF) return YES;
    return NO;
}
/*******************************/
BOOL isABeamedNote(int rCode)
{
    if (rCode >= EIGHTHNOTE && rCode <= ONETWENTYNOTE) return YES;
    if (rCode >= GRACEEIGHTHNOTE && rCode <= GRACEONETWENTYNOTE) return YES;
    return NO;
}
/*******************************/
BOOL isABrace(int rCode)
{
    if (rCode == BRACE || rCode == BRACEEND || rCode == CBRACE ||
        rCode == CBRACEEND) return YES;
    return NO;
}
/*******************************/
BOOL isAMoveBarline(int rCode)
{
    if (rCode >= MOVEBARLINE && rCode <= MOVENOBARLINE) return YES;
    if (rCode == MOVETHINTRIPLEBARLINE) return YES;
    return NO;
}
/*******************************/
BOOL isAColorGraphic(int rCode)
{
    if (isADrawGraphic(rCode) || isATextImage(rCode)) return YES;
    return NO;
}
/*******************************/
BOOL shouldTranspose(int rCode)
{
    if (rCode == SLUR) return YES;
    else if (isAMoveArtic(rCode)) return YES;
    else if (rCode == ARPEGGIO) return YES;
    else if (rCode == TRILL) return YES;
    else if (rCode == OCTAVA) return YES;
    else if (rCode == OCTAVAB) return YES;
    else if (rCode == MOVEBEAM) return YES;
    else if (rCode == MOVETUPLET) return YES;
    else if (rCode == STACCATO) return YES;
    else if (rCode == FERMATAABOVE) return YES;
    else if (rCode == FERMATABELOW) return YES;
    else if (rCode == TURN) return YES;
    else if (rCode == MORDENT) return YES;
    else if (rCode == RMORDENT) return YES;
    else if (rCode == UPBOW) return YES;
    else if (rCode == DOWNBOW) return YES;
    else return NO;
}
/*******************************/
float multForDots(int dCount)
{
    switch(dCount){
        case 0: return 1.0;
        case 1: return 1.5;
        case 2: return 1.75;
        case 3: return 1.875;
        case 4: return 1.9375;
        default: return 1.0;
    }
}
/*******************************/
int calcDots (float dur, float baseDur)
{
    if (durRound(dur * 2.0) == durRound(baseDur * 3.0)) return 1;
    else if (durRound(dur * 4.0) == durRound(baseDur * 7.0)) return 2;
    else if (durRound(dur * 8.0) == durRound(baseDur * 15.0)) return 3;
    else if (durRound(dur * 16.0) == durRound(baseDur * 31.0)) return 4;
    else return 0;
}
/*******************************/
float max(float x, float y)
{
    return (x > y ? x : y);
}
/*******************************/
float min(float x, float y)
{
    return (x < y ? x : y);
}
/**************************/
int khlog2(float base, float *inValue)
{
    int i;
    if (*inValue <= base) {
        *inValue = 0.0;
        return 1;
    }
    for (i = 1; i < 20; i++) {
        if (pow(base, (float)i) > *inValue) {
            *inValue -= pow(base, (float)i-1);
            *inValue = *inValue / pow(base, (float)i-1);
            return i-1;
        }
    }
    *inValue = 0.0;
    return MAX_LOG;
}
/**************************/
int clefItemFromCode(int rCode)
{
    switch (rCode) {
        case TREBLECLEF: return TREBLE_ITEM;
        case ALTOCLEF: return ALTO_ITEM;
        case TENORCLEF: return TENOR_ITEM;
        case BASSCLEF: return BASS_ITEM;
        case SOPRANOCLEF: return SOPRANO_ITEM;
        case TTREBLECLEF: return TTREBLE_ITEM;
        case BASSOCTCLEF: return BASSOCT_ITEM;
        case PERCCLEF: return PERC_ITEM;
        case TREBLEDOUBLECLEF: return TREBLED_ITEM;
        case BASSDOUBLECLEF: return BASSD_ITEM;
        case FRENCHCLEF: return FRENCH_ITEM;
        case CBARITONECLEF: return CBAR_ITEM;
        case CALTOCLEF: return CALTO_ITEM;
        case CSOPRANOCLEF: return CSOP_ITEM;
        case BARITONECLEF: return BAR_ITME;
        case BASSOCLEF: return BASSO_ITEM;
        case PERC2CLEF: return PERC2_ITEM;
        case BASSOCTUPCLEF: return BASSOCTUP_ITEM;
        case MEDC1CLEF: return MEDC1_ITEM;
        case MEDC2CLEF: return MEDC2_ITEM;
        case MEDF1CLEF: return MEDF1_ITEM;
        case MEDF2CLEF: return MEDF2_ITEM;
        case LACHCLEF: return LACH_ITEM;
        case STRINGCLEF: return STRING_ITEM;
        case TABCLEF: return TAB_ITEM;
}
    return NOCLEF_ITEM;
}
/**************************/
BOOL isAnArrowKey(int cCode)
{
    if (cCode == MAC_ARR_LEFT || cCode == MAC_ARR_RIGHT || cCode == MAC_ARR_UP ||
        cCode == MAC_ARR_DOWN) return YES;
    if (cCode == ARR_LEFT || cCode == ARR_RIGHT || cCode == ARR_UP ||
        cCode == ARR_DOWN) return YES;
    else return NO;
}
/**************************/
int whichArrowKey(int cCode)
{
    if (cCode == ARR_UP) return KEYARROW_UP;
    else if (cCode == ARR_DOWN) return KEYARROW_DOWN;
    else if (cCode == ARR_LEFT) return KEYARROW_LEFT;
    else if (cCode == ARR_RIGHT) return KEYARROW_RIGHT;
    else if (cCode == MAC_ARR_UP) return KEYARROW_UP;
    else if (cCode == MAC_ARR_DOWN) return KEYARROW_DOWN;
    else if (cCode == MAC_ARR_LEFT) return KEYARROW_LEFT;
    else if (cCode == MAC_ARR_RIGHT) return KEYARROW_RIGHT;
    else return KEYARROW_NONE;
}
/**************************/
void reduceGuidoDur(int *durN, int *durD)
{
    while (*durN % 2 == 0 && *durD % 2 == 0) {
        *durN = *durN / 2;
        *durD = *durD / 2;
    }
    while (*durN % 3 == 0 && *durD % 3 == 0) {
        *durN = *durN / 3;
        *durD = *durD / 3;
    }
    while (*durN % 5 == 0 && *durD % 5 == 0) {
        *durN = *durN / 5;
        *durD = *durD / 5;
    }
    while (*durN % 7 == 0 && *durD % 7 == 0) {
        *durN = *durN / 7;
        *durD = *durD / 7;
    }
    while (*durN % 11 == 0 && *durD % 11 == 0) {
        *durN = *durN / 11;
        *durD = *durD / 11;
    }
    while (*durN % 13 == 0 && *durD % 13 == 0) {
        *durN = *durN / 13;
        *durD = *durD / 13;
    }
    while (*durN % 17 == 0 && *durD % 17 == 0) {
        *durN = *durN / 17;
        *durD = *durD / 17;
    }
}
/**************************/
int thirtyMap(int code)
{
    switch (code) {
        case 1:	return 32;
        case 2: return 16;
        case 4: return 8;
        case 8: return 4;
        case 16: return 2;
        case 32: return 1;
    }
    return 4;
}
/**************************/
int meterFromCode(int nCode, int dCode)
{
    int n1, n2, n3, n4, n5, n6, de1, de2, de3, de4, de5, de6, n32;
    de6 = dCode / TSSIX_MULT;
    dCode = dCode % TSSIX_MULT;
    de5 = dCode / TSFIVE_MULT;
    dCode = dCode % TSFIVE_MULT;
    de4 = dCode / TSFOUR_MULT;
    dCode = dCode % TSFOUR_MULT;
    de3 = dCode / TSTHREE_MULT;
    dCode = dCode % TSTHREE_MULT;
    de2 = dCode / TSTWO_MULT;
    dCode = dCode % TSTWO_MULT;
    de1 = dCode;
    n6 = nCode / TSSIX_MULT;
    nCode = nCode % TSSIX_MULT;
    n5 = nCode / TSFIVE_MULT;
    nCode = nCode % TSFIVE_MULT;
    n4 = nCode / TSFOUR_MULT;
    nCode = nCode % TSFOUR_MULT;
    n3 = nCode / TSTHREE_MULT;
    nCode = nCode % TSTHREE_MULT;
    n2 = nCode / TSTWO_MULT;
    nCode = nCode % TSTWO_MULT;
    n1 = nCode;
    n32 = (thirtyMap(de6) * n6) + (thirtyMap(de5) * n5) + (thirtyMap(de4) * n4) + (thirtyMap(de3) * n3) + (thirtyMap(de2) * n2) + (thirtyMap(de1) * n1);
    return n32;
}
/**************************/
int denomSlider(int value)
{
    switch(value) {
        case 0: return -1;
        case 1: return 0;
        case 2: return 1;
        case 4: return 2;
        case 8: return 3;
        case 16: return 4;
        case 32: return 5;
    }
    return 2;
}
/*******************************/
BOOL isAQuickKey(int kCode)
{
    switch (kCode) {
        case 65:
        case 67:
        case 69:
        case 75:
        case 76:
        case 78:
        case 81:
        case 82:
        case 83:
        case 84:
        case 85:
        case 86:
        case 87:
        case 88:
        case 89:
        case 91:
        case 92: return YES;
    }
    return NO;
}
/**************************/
void transferString(char *outS, char *inS)
{
    register int i = 0;
    register int j = 0;
    char aChar;
    BOOL leadingSpace = YES;
    while (inS[i] != 0 && i < QT_NAME_LENGTH) {
        aChar = inS[i];
        if (aChar > 32) {
            outS[j++] = aChar;
            leadingSpace = NO;
        }
        else if (leadingSpace == NO) {
            outS[j++] = aChar;
        }
        i++;
    }
    outS[j] = 0;
}
/**************************/
void hexEncode(char *inBuf, char *outBuf)
{
    int inCount = 0;
    int outCount = 0;
    unsigned char c, char1, char2;
    long len = strlen(inBuf);
    while (inCount < len) {
        c = inBuf[inCount++];
        char1 = c / 16;
        char2 = c % 16;
        if (c == 10) {}
        else if (c == ';') {
            outBuf[outCount++] = 'f';
            outBuf[outCount++] = '7';
            outBuf[outCount++] = ',';
            outBuf[outCount++] = 'f';
            outBuf[outCount++] = '0';
            outBuf[outCount++] = ',';
        }
        else {
            switch(char1) {
                case 0: outBuf[outCount++] = '0'; break;
                case 1: outBuf[outCount++] = '1'; break;
                case 2: outBuf[outCount++] = '2'; break;
                case 3: outBuf[outCount++] = '3'; break;
                case 4: outBuf[outCount++] = '4'; break;
                case 5: outBuf[outCount++] = '5'; break;
                case 6: outBuf[outCount++] = '6'; break;
                case 7: outBuf[outCount++] = '7'; break;
                case 8: outBuf[outCount++] = '8'; break;
                case 9: outBuf[outCount++] = '9'; break;
                case 10: outBuf[outCount++] = 'a'; break;
                case 11: outBuf[outCount++] = 'b'; break;
                case 12: outBuf[outCount++] = 'c'; break;
                case 13: outBuf[outCount++] = 'd'; break;
                case 14: outBuf[outCount++] = 'e'; break;
                case 15: outBuf[outCount++] = 'f'; break;
            }
            switch(char2) {
                case 0: outBuf[outCount++] = '0'; break;
                case 1: outBuf[outCount++] = '1'; break;
                case 2: outBuf[outCount++] = '2'; break;
                case 3: outBuf[outCount++] = '3'; break;
                case 4: outBuf[outCount++] = '4'; break;
                case 5: outBuf[outCount++] = '5'; break;
                case 6: outBuf[outCount++] = '6'; break;
                case 7: outBuf[outCount++] = '7'; break;
                case 8: outBuf[outCount++] = '8'; break;
                case 9: outBuf[outCount++] = '9'; break;
                case 10: outBuf[outCount++] = 'a'; break;
                case 11: outBuf[outCount++] = 'b'; break;
                case 12: outBuf[outCount++] = 'c'; break;
                case 13: outBuf[outCount++] = 'd'; break;
                case 14: outBuf[outCount++] = 'e'; break;
                case 15: outBuf[outCount++] = 'f'; break;
            }
            outBuf[outCount++] = ',';
        }
    }
    outBuf[outCount] = 0;
}
int tempoSliderFromValue(int value)
{
    if (value <= TEMPO_1) return (value - TEMPO_0) / TEMPO_MUL_0;
    else if (value <= TEMPO_2) return ((value - TEMPO_1) / TEMPO_MUL_1 ) + TEMPO_BREAK_1;
    else if (value <= TEMPO_3) return ((value - TEMPO_2) / TEMPO_MUL_2) + TEMPO_BREAK_2;
    else return ((value - TEMPO_3) / TEMPO_MUL_3) + TEMPO_BREAK_3;
}

/**************************************/
int convertRoutineCodeToGraphic(int inCode)
{
    switch (inCode) {
        case DOUBLEWHOLENOTE: return GRACEDOUBLEWHOLENOTE; break;
        case WHOLENOTE: return GRACEWHOLENOTE; break;
        case HALFNOTE: return GRACEHALFNOTE; break;
        case QUARTERNOTE: return GRACEQUARTERNOTE; break;
        case EIGHTHNOTE: return GRACEEIGHTHNOTE; break;
        case SIXTEENNOTE: return GRACESIXTEENNOTE; break;
        case THIRTYNOTE: return GRACETHIRTYNOTE; break;
        case SIXTYNOTE: return GRACESIXTYNOTE; break;
        case ONETWENTYNOTE: return GRACEONETWENTYNOTE; break;
        case CHORD: return GRACECHORD; break;
        case WHOLEREST: return GRACEWHOLEREST; break;
        case HALFREST: return GRACEHALFREST; break;
        case QUARTERREST: return GRACEQUARTERREST; break;
        case EIGHTHREST: return GRACEEIGHTHREST; break;
        case SIXTEENREST: return GRACESIXTEENREST; break;
        case THIRTYREST: return GRACETHIRTYREST; break;
        case SIXTYREST: return GRACESIXTYREST; break;
        case ONETWENTYREST: return GRACEONETWENTYREST; break;
    }
    return inCode;
}
/**************************/
int convertRoutineCodeToRegular(int inCode)
{
    switch (inCode) {
        case GRACEDOUBLEWHOLENOTE: return DOUBLEWHOLENOTE; break;
        case GRACEWHOLENOTE: return WHOLENOTE; break;
        case GRACEHALFNOTE: return HALFNOTE; break;
        case GRACEQUARTERNOTE: return QUARTERNOTE; break;
        case GRACEEIGHTHNOTE: return EIGHTHNOTE; break;
        case GRACESIXTEENNOTE: return SIXTEENNOTE; break;
        case GRACETHIRTYNOTE: return THIRTYNOTE; break;
        case GRACESIXTYNOTE: return SIXTYNOTE; break;
        case GRACEONETWENTYNOTE: return ONETWENTYNOTE; break;
        case GRACECHORD: return CHORD; break;
        case GRACEWHOLEREST: return WHOLEREST; break;
        case GRACEHALFREST: return HALFREST; break;
        case GRACEQUARTERREST: return QUARTERREST; break;
        case GRACEEIGHTHREST: return EIGHTHREST; break;
        case GRACESIXTEENREST: return SIXTEENREST; break;
        case GRACETHIRTYREST: return THIRTYREST; break;
        case GRACESIXTYREST: return SIXTYREST; break;
        case GRACEONETWENTYREST: return ONETWENTYREST; break;
    }
    return inCode;
}
/**************************************/
float getBaseDuration(int inCode)
{
    switch (inCode) {
        case GRACEDOUBLEWHOLENOTE:
        case DOUBLEWHOLENOTE:
        case GRACEWHOLENOTE:
        case WHOLENOTE:
        case GRACEHALFNOTE:
        case HALFNOTE:
        case GRACEQUARTERNOTE:
        case QUARTERNOTE:
            return 1.0;
        case GRACEEIGHTHNOTE:
        case EIGHTHNOTE:
            return 0.5;
        case GRACESIXTEENNOTE:
        case SIXTEENNOTE:
            return 0.25;
        case GRACETHIRTYNOTE:
        case THIRTYNOTE:
            return 0.125;
        case GRACESIXTYNOTE:
        case SIXTYNOTE:
            return 0.0625;
        case ONETWENTYNOTE:
        case GRACEONETWENTYNOTE:
            return 0.03125;
    }
    return 1.0;
}
/*******************************/
BOOL isAnyNoteOrRestOrCypher(int rCode)
{
    if (isAnyNote(rCode)) return YES;
    if (isAnyRest(rCode)) return YES;
    if (rCode == CYPHER) return YES;
    if (rCode == ANCIENT) return YES;
    return NO;
}
/*******************************/
BOOL isANoteOrRestOrCypher(int rCode)
{
    if (isANote(rCode) || isARest(rCode) || isANathanNote(rCode)) return YES;
    if (rCode == CYPHER || rCode == ANCIENT) return YES;
    return NO;
}
/*******************************/
BOOL isAnyNoteOrRestNotWhole(int rCode)
{
    if (rCode == WHOLEREST || rCode == DOUBLEWHOLEREST) return NO;
    if (isAnyNoteOrRest(rCode)) return YES;
    if (rCode == CYPHER) return YES;
    if (rCode == ANCIENT) return YES;
    return NO;
}
/*******************************/
BOOL isAnyNoteOrCypher(int rCode)
{
    if (isAnyNote(rCode)) return YES;
    if (rCode == CYPHER) return YES;
    if (rCode == ANCIENT) return YES;
    return NO;
}
/*******************************/
/*******************************/
BOOL isADynamicOrCresc(int rCode)
{
    if (rCode >= SFFP && rCode <= FFFPPP) return YES;
    if (rCode == CRESC) return YES;
    return NO;
}
/*******************************/
/*******************************/
double khRoundDuration(double inValue, float durationValue)
{
    int mult = khRound(1.0 / durationValue);

    if (durationValue == 2.0) inValue = (round(inValue * .5)) * 2.0;
    else inValue = (round(inValue * mult)) / mult;
    return inValue;
}
/*******************************/
/*******************************/
