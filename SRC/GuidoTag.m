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
CONTENTS OF FILE:
implementation of GuidoTag (subClass of Object)
*************/
/*********************************/
#import "NWAll.h"
#import "RoutineCodes.h"

enum {POINT_UNIT, M_UNIT, MM_UNIT, CM_UNIT, IN_UNIT, PICA_UNIT, HS_UNIT, REL_UNIT};

/*********************************/

@implementation GuidoTag


/*********************************/
- init
{
    self = [super init];
    if (self) {
        int i;
        tagType = NO_TAG;
        numArgs = 0;
        dy = UNDEFINED;
        dx = UNDEFINED;
        staffID = NO_ID;
        instance = 0;
        for (i = 0; i < MAX_GUIDO_ARGS; i++) {
            tagNameArray[i][0] = 0;
            unitArray[i] = HS_UNIT;
        }
    }
    return self;
}
/*********************************/
- (void)setInstance:(int)i { instance = i; }
- (int)instance { return instance; }
/*********************************/
- (int)tagType
{
    return tagType;
}
/*********************************/
/*********************************/
- (int)tagID
{
    return tagID;
}
/*********************************/
-(void)setStringArg:(char *)aString
{
    if (numArgs < MAX_GUIDO_ARGS) {
        strcpy((char *)(strArgArray[numArgs]), aString);
        argType[numArgs] = 's';
        numArgs++;
    }
}
/*********************************/
/*********************************/
- (int)numArgs { return numArgs; }
/*********************************/
/*********************************/
-(void)setIntArg:(int)anInt
{
    if (numArgs < MAX_GUIDO_ARGS) {
        intArgArray[numArgs] = anInt;
        argType[numArgs] = 'i';
        numArgs++;
    }
}
/*********************************/
-(void)setFloatArg:(float)aFloat
{
    if (numArgs < MAX_GUIDO_ARGS) {
        floatArgArray[numArgs] = aFloat;
        argType[numArgs] = 'f';
        numArgs++;
    }
}
/*********************************/
-(char *)getStringAt:(int)index
{
    if (index < numArgs && argType[index] == 's') return (strArgArray[index]);
    else return "";
}
/*********************************/
-(int)getIntAt:(int)index
{
    if (index < numArgs && argType[index] == 'i') return (intArgArray[index]);
    else return 0;
}
/*********************************/
-(float)getFloatAt:(int)index
{
    if (index < numArgs && argType[index] == 'f') return (floatArgArray[index]);
    else return 0.0;
}
/*********************************/
-(void)setTag:(char *)aString :(int)theID :(float)pos :(int)i
{
    tagID = theID;
    durPos = pos;
    strcpy((char *)tagString, aString);
	instance = i;
    tagType = [self findTag];
}
/*********************************/
/*********************************/
float convertToPoints(float value, int unitType)
{
    switch (unitType) {
        case POINT_UNIT: return value; break;
        case HS_UNIT: return (value * 6.0); break;
        case PICA_UNIT: return (value * 12.0); break; 
        case IN_UNIT: return (value * 72.0); break;
        case CM_UNIT: return (value * 28.34646); break;
        case MM_UNIT: return (value * 2.834646); break;
        case M_UNIT: return (value * 2834.646); break;
        case REL_UNIT: return (value); break;
    }
    return value;
}
/*********************************/
-(void)setUnitType:(char *)aString
{
    int unitType = POINT_UNIT;
    if (numArgs < MAX_GUIDO_ARGS) {
        if (!strcmp ("m", (char *)aString)) unitType = M_UNIT;
        else if (!strcmp ("mm", (char *)aString)) unitType = MM_UNIT;
        else if (!strcmp ("cm", (char *)aString)) unitType = CM_UNIT;
        else if (!strcmp ("in", (char *)aString)) unitType = IN_UNIT;
        else if (!strcmp ("pi", (char *)aString)) unitType = PICA_UNIT;
        else if (!strcmp ("pt", (char *)aString)) unitType = POINT_UNIT;
        else if (!strcmp ("hs", (char *)aString)) unitType = HS_UNIT;
        else if (!strcmp ("rl", (char *)aString)) unitType = REL_UNIT;
        unitArray[numArgs] = unitType;
    }
}
        
/*********************************/// store the name of the tag...
-(void)setTagName:(char *)aString
{
    if (numArgs < MAX_GUIDO_ARGS) {
        strcpy((char *)(tagNameArray[numArgs]), aString);
    }
}
/*********************************/
- (char)getArgTypeAt:(int)index
{
	if (index < MAX_GUIDO_ARGS) {
		return (argType[index]);
	}
	else return 0;
}
/*********************************/
- (char *)getTagNameAt:(int)index
{
	if (index < numArgs) {
		return ((char *)(tagNameArray[index]));
	}
	else return "";
}
/*********************************/
-(void)setDurPos:(float)pos
{
    durPos = pos;
}
/*********************************/
-(void)setDurPos2:(float)pos
{
    durPos2 = pos;
}
/*********************************/
- (float)durPos
{
    return durPos;
}
/*********************************/
- (float)durPos2
{
    return durPos2;
}
/*********************************/
-(void)setDY:(float)dyvalue
{
    dy = dyvalue;
}
/*********************************/
- (float)getDY
{
    return dy;
}
/*********************************/
- (void)setDX:(float)dxvalue
{
	dx = dxvalue;
}
/*********************************/
- (float)getDX
{
	return dx;
}
/*********************************/
- (void)setID:(int)idvalue
{
	staffID = idvalue;
}
/*********************************/
- (int)getID
{
	return staffID;
}

/*********************************/
- (int)getDynamicType
{
    if (!strcmp ("p", (char *)strArgArray[0])) return PIANO;
    if (!strcmp ("pp", (char *)strArgArray[0])) return PP;
    if (!strcmp ("ppp", (char *)strArgArray[0])) return PPP;
    if (!strcmp ("pppp", (char *)strArgArray[0])) return PPPP;
    if (!strcmp ("f", (char *)strArgArray[0])) return FORTE;
    if (!strcmp ("ff", (char *)strArgArray[0])) return FF;
    if (!strcmp ("fff", (char *)strArgArray[0])) return FFF;
    if (!strcmp ("ffff", (char *)strArgArray[0])) return FFFF;
    if (!strcmp ("fp", (char *)strArgArray[0])) return FP;
    if (!strcmp ("mp", (char *)strArgArray[0])) return MP;
    if (!strcmp ("mf", (char *)strArgArray[0])) return MF;
    if (!strcmp ("sfz", (char *)strArgArray[0])) return SFZ;
	if (!strcmp ("sffz", (char *)strArgArray[0])) return SFFZ;
    if (!strcmp ("sf", (char *)strArgArray[0])) return SF;
    if (!strcmp ("fz", (char *)strArgArray[0])) return FZ;
    if (!strcmp ("sfp", (char *)strArgArray[0])) return SFP;
    if (!strcmp ("fpp", (char *)strArgArray[0])) return FPP;
    if (!strcmp ("fppp", (char *)strArgArray[0])) return FPPP;
    if (!strcmp ("ffp", (char *)strArgArray[0])) return FFP;
    if (!strcmp ("ffpp", (char *)strArgArray[0])) return FFPP;
    if (!strcmp ("ffppp", (char *)strArgArray[0])) return FFPPP;
    if (!strcmp ("fffp", (char *)strArgArray[0])) return FFFP;
    if (!strcmp ("fffpp", (char *)strArgArray[0])) return FFFPP;
    if (!strcmp ("fffppp", (char *)strArgArray[0])) return FFFPPP;
    return 0;
}
/*********************************/
- (int)findTag
{
    if (!strcmp	("\\intens", tagString)) return GD_INTENS;
    if (!strcmp	("\\i", tagString)) return GD_INTENS;
    if (!strcmp	("\\cresc", tagString)) return GD_CRESC;
    if (!strcmp	("\\dim", tagString)) return GD_DIM;
    if (!strcmp	("\\crescBegin", tagString)) return GD_CRESCBEGIN;
    if (!strcmp	("\\crescEnd", tagString)) return GD_CRESCEND;
    if (!strcmp	("\\dimBegin", tagString)) return GD_DIMBEGIN;
    if (!strcmp	("\\dimEnd", tagString)) return GD_DIMEND;
    if (!strcmp	("\\tempo", tagString)) return GD_TEMPO;
    if (!strcmp	("\\accel", tagString)) return GD_ACCEL;
    if (!strcmp	("\\rit", tagString)) return GD_RIT;
    if (!strcmp	("\\accelBegin", tagString)) return GD_ACCELBEGIN;
    if (!strcmp	("\\accelEnd", tagString)) return GD_ACCELEND;
    if (!strcmp	("\\ritBegin", tagString)) return GD_RITBEGIN;
    if (!strcmp	("\\ritEnd", tagString)) return GD_RITEND;
    if (!strcmp	("\\instr", tagString)) return GD_INSTR;
    if (!strcmp	("\\tie", tagString)) return GD_TIE;
    if (!strcmp	("\\slur", tagString)) return GD_SLUR;
    if (!strcmp	("\\sl", tagString)) return GD_SLUR;
    if (!strcmp	("\\stacc", tagString)) return GD_STACC;
    if (!strcmp	("\\ten", tagString)) return GD_TENUTO;
    if (!strcmp	("\\tenuto", tagString)) return GD_TENUTO;
    if (!strcmp	("\\marcato", tagString)) return GD_MARCATO;
    if (!strcmp	("\\accent", tagString)) return GD_ACCENT;
    if (!strcmp	("\\trill", tagString)) return GD_TRILL;
    if (!strcmp	("\\mord", tagString)) return GD_MORDENT;
    if (!strcmp	("\\orn", tagString)) return GD_ORNAMENT;
    if (!strcmp	("\\trem", tagString)) return GD_TREMOLO;
    if (!strcmp	("\\orn", tagString)) return GD_FERMATA;
    if (!strcmp	("\\fermata", tagString)) return GD_FERMATA;
    if (!strcmp	("\\grace", tagString)) return GD_GRACENOTE;
    if (!strcmp	("\\cue", tagString)) return GD_CUENOTE;
    if (!strcmp	("\\cueBegin", tagString)) return GD_CUEBEGIN;
    if (!strcmp	("\\cueEnd", tagString)) return GD_CUEEND;
    if (!strcmp	("\\repeatBegin", tagString)) return GD_REPEATBEGIN;
    if (!strcmp	("\\repeatEnd", tagString)) return GD_REPEATEND;
	if (!strcmp ("\\repeatBoth", tagString)) return GD_REPEATBOTH;
	if (!strcmp	("\\repeatBeginBar", tagString)) return GD_REPEATBEGIN;
    if (!strcmp	("\\repeatEndBar", tagString)) return GD_REPEATEND;
	if (!strcmp ("\\repeatBothBar", tagString)) return GD_REPEATBOTH;
	if (!strcmp	("\\thinDoubleBar", tagString)) return GD_THINDOUBLEBAR;
	if (!strcmp ("\\dottedBar", tagString)) return GD_DOTTEDBAR;
	if (!strcmp	("\\clef", tagString)) return GD_CLEF;
    if (!strcmp	("\\meter", tagString)) return GD_METER;
    if (!strcmp	("\\key", tagString)) return GD_KEYSIG;
    if (!strcmp	("\\oct", tagString)) return GD_OCTAVA;
    if (!strcmp	("\\staff", tagString)) return GD_STAFF;
    if (!strcmp	("\\beam", tagString)) return GD_BEAM;
    if (!strcmp	("\\bm", tagString)) return GD_BEAM;
    if (!strcmp	("\\beamBegin", tagString)) return GD_BEAMBEGIN;
    if (!strcmp	("\\bmBegin", tagString)) return GD_BEAMBEGIN;
	if (!strcmp	("\\beamEnd", tagString)) return GD_BEAMEND;
    if (!strcmp	("\\bmEnd", tagString)) return GD_BEAMEND;
    if (!strcmp	("\\beamsAuto", tagString)) return GD_BEAMSAUTO;
    if (!strcmp	("\\beamsOff", tagString)) return GD_BEAMSOFF;
    if (!strcmp	("\\stemsAuto", tagString)) return GD_STEMSAUTO;
    if (!strcmp	("\\stemsUp", tagString)) return GD_STEMSUP;
    if (!strcmp	("\\stemsDown", tagString)) return GD_STEMSDOWN;
    if (!strcmp	("\\bar", tagString)) return GD_BARLINE;
    if (!strcmp	("\\barline", tagString)) return GD_BARLINE;
    if (!strcmp	("\\doubleBar", tagString)) return GD_DOUBLEBARLINE;
    if (!strcmp	("\\tactus", tagString)) return GD_TACTUS;
    if (!strcmp	("\\text", tagString)) return GD_TEXT;
    if (!strcmp	("\\t", tagString)) return GD_TEXT;
    if (!strcmp	("\\title", tagString)) return GD_TITLE;
    if (!strcmp	("\\composer", tagString)) return GD_COMPOSER;
    if (!strcmp	("\\mark", tagString)) return GD_MARK;
    if (!strcmp	("\\label", tagString)) return GD_LABEL;
    if (!strcmp	("\\space", tagString)) return GD_SPACER;
    if (!strcmp	("\\tieBegin", tagString)) return GD_TIEBEGIN;
    if (!strcmp	("\\tieEnd", tagString)) return GD_TIEEND;
    if (!strcmp	("\\slurBegin", tagString)) return GD_SLURBEGIN;
    if (!strcmp	("\\slurEnd", tagString)) return GD_SLUREND;
    if (!strcmp	("\\slBegin", tagString)) return GD_SLURBEGIN;
    if (!strcmp	("\\slEnd", tagString)) return GD_SLUREND;
    if (!strcmp	("\\lyric", tagString)) return GD_LYRIC;
    if (!strcmp	("\\lyrics", tagString)) return GD_LYRIC;
    if (!strcmp	("\\figuredBass", tagString)) return GD_FIGUREDBASS;
    if (!strcmp	("\\figure", tagString)) return GD_FIGUREDBASS;
	if (!strcmp	("\\staccmo", tagString)) return GD_STACCMO;
	if (!strcmp	("\\staccimissio", tagString)) return GD_STACCMO;
    if (!strcmp	("\\accentTen", tagString)) return GD_ACCENTTEN;
    if (!strcmp	("\\accentStacc", tagString)) return GD_ACCENTSTACC;
    if (!strcmp	("\\tenStacc", tagString)) return GD_TENSTACC;
    if (!strcmp	("\\marcatoStacc", tagString)) return GD_MARCATOSTACC;
    if (!strcmp	("\\hornOpen", tagString)) return GD_HORNOPEN;
    if (!strcmp	("\\hornClosed", tagString)) return GD_HORNCLOSED;
    if (!strcmp	("\\stopped", tagString)) return GD_HORNCLOSED;
    if (!strcmp	("\\harmonic", tagString)) return GD_HARMONIC;
    if (!strcmp	("\\lv", tagString)) return GD_LV;
    if (!strcmp	("\\accentLv", tagString)) return GD_ACCENTLV;
    if (!strcmp	("\\tenutoLv", tagString)) return GD_TENUTOLV;
    if (!strcmp	("\\marcatoLv", tagString)) return GD_MARCATOLV;	
	if (!strcmp	("\\pageFormat", tagString)) return GD_PFORMAT;
	if (!strcmp	("\\newPage", tagString)) return GD_NEWPAGE;
	if (!strcmp	("\\systemFormat", tagString)) return GD_SYSFORMAT;
	if (!strcmp	("\\newSystem", tagString)) return GD_NEWSYSTEM;
	if (!strcmp	("\\staffFormat", tagString)) return GD_STFORMAT;
	if (!strcmp	("\\alter", tagString)) return GD_ALTER;
	if (!strcmp	("\\pageText", tagString)) return GD_PAGETEXT;
	if (!strcmp	("\\volta", tagString)) return GD_VOLTA;
	if (!strcmp	("\\graphicRepeatBegin", tagString)) return GD_GRAPHICREPEAT;	
	if (!strcmp	("\\systemMargins", tagString)) return GD_SYSTEMMARGINS;
	if (!strcmp	("\\defaultSystemMargins", tagString)) return GD_DEFSYSTEMMARGINS;
	if (!strcmp	("\\defaultPageMargins", tagString)) return GD_DEFPAGEMARGINS;
	if (!strcmp	("\\defaultStaffLayout", tagString)) return GD_DEFSTAFFLAYOUT;
	if (!strcmp	("\\staffLayout", tagString)) return GD_STAFFLAYOUT;
	if (!strcmp	("\\alterBegin", tagString)) return GD_ALTERBEGIN;
	if (!strcmp	("\\alterEnd", tagString)) return GD_ALTEREND;
	if (!strcmp	("\\tuplet", tagString)) return GD_TUPLET;
	if (!strcmp	("\\tupletBegin", tagString)) return GD_TUPLETBEGIN;
	if (!strcmp	("\\tupletEnd", tagString)) return GD_TUPLETEND;
	if (!strcmp	("\\trill", tagString)) return GD_TRILL;
	if (!strcmp	("\\trillBegin", tagString)) return GD_TRILLBEGIN;
	if (!strcmp	("\\trillEnd", tagString)) return GD_TRILLEND;
	if (!strcmp	("\\tremBegin", tagString)) return GD_TREMOLOBEGIN;
	if (!strcmp	("\\tremEnd", tagString)) return GD_TREMOLOEND;
	if (!strcmp	("\\noteFormat", tagString)) return GD_NOTEFORMAT;
	if (!strcmp	("\\graceBegin", tagString)) return GD_GRACEBEGIN;
	if (!strcmp	("\\graceEnd", tagString)) return GD_GRACEEND;
	if (!strcmp	("\\crossStaff", tagString)) return GD_CROSSSTAFF;
	if (!strcmp ("\\normalHead", tagString)) return GD_NORMALHEAD;
	if (!strcmp ("\\slashHead", tagString)) return GD_SLASHHEAD;
	if (!strcmp ("\\filledTriHead", tagString)) return GD_FILLEDTRIHEAD;
	if (!strcmp ("\\openTriHead", tagString)) return GD_OPENTRIHEAD;
	if (!strcmp ("\\filledSquareHead", tagString)) return GD_FILLEDSQUAREHEAD;
	if (!strcmp ("\\openSquareHead", tagString)) return GD_OPENSQUAREHEAD;
	if (!strcmp ("\\filledDiaHead", tagString)) return GD_FILLEDDIAHEAD;
	if (!strcmp ("\\openDiaHead", tagString)) return GD_OPENDIAHEAD;
	if (!strcmp ("\\crossHead", tagString)) return GD_CROSSHEAD;
	if (!strcmp ("\\xHead", tagString)) return GD_XHEAD;
	if (!strcmp ("\\circleHead", tagString)) return GD_CIRCLEHEAD;
	if (!strcmp ("\\circleXHead", tagString)) return GD_CIRCLEXHEAD;
	if (!strcmp ("\\noHead", tagString)) return GD_NOHEAD;
    if (!strcmp	("\\noArtic", tagString)) return GD_NOARTIC;
    if (!strcmp	("\\articulation", tagString)) return GD_ARTICULATION;
    if (!strcmp	("\\stemPos", tagString)) return GD_STEMPOS;
	if (!strcmp ("\\arrowUpHead", tagString)) return GD_ARROWUPHEAD;
	if (!strcmp ("\\arrowDownHead", tagString)) return GD_ARROWDOWNHEAD;
	if (!strcmp ("\\hLineBegin", tagString)) return GD_HLINEBEGIN;
	if (!strcmp ("\\hLineEnd", tagString)) return GD_HLINEEND;
	if (!strcmp ("\\vLineBegin", tagString)) return GD_VLINEBEGIN;
	if (!strcmp ("\\vLineEnd", tagString)) return GD_VLINEEND;
	if (!strcmp ("\\octBegin", tagString)) return GD_OCTBEGIN;
	if (!strcmp ("\\octEnd", tagString)) return GD_OCTEND;
	if (!strcmp ("\\braceFormat", tagString)) return GD_BRACEFORMAT;
	if (!strcmp ("\\restPos", tagString)) return GD_RESTPOS;
	if (!strcmp ("\\arpeggio", tagString)) return GD_ARPEGGIO;	
	if (!strcmp ("\\arp", tagString)) return GD_ARPEGGIO;		
	if (!strcmp ("\\rehearsal", tagString)) return GD_REHEARSAL;	
	if (!strcmp ("\\measureFormat", tagString)) return GD_MEASUREFORMAT;
	if (!strcmp ("\\measure", tagString)) return GD_MEASUREFORMAT;
	if (!strcmp ("\\noBarline", tagString)) return GD_NOBAR;
	if (!strcmp ("\\tickBarline", tagString)) return GD_TICKBAR;
	if (!strcmp ("\\shortBarline", tagString)) return GD_SHORTBAR;
	if (!strcmp ("\\glissando", tagString)) return GD_GLISS;
	if (!strcmp ("\\gliss", tagString)) return GD_GLISS;
	if (!strcmp ("\\slide", tagString)) return GD_SLIDE;
	if (!strcmp ("\\glissandoBegin", tagString)) return GD_GLISSBEGIN;
	if (!strcmp ("\\glissBegin", tagString)) return GD_GLISSBEGIN;
	if (!strcmp ("\\slideBegin", tagString)) return GD_SLIDEBEGIN;
	if (!strcmp ("\\glissandoEnd", tagString)) return GD_GLISSEND;
	if (!strcmp ("\\glissEnd", tagString)) return GD_GLISSEND;
	if (!strcmp ("\\slideEnd", tagString)) return GD_SLIDEEND;
	if (!strcmp("\\breathMark", tagString)) return GD_BREATHMARK;
	if (!strcmp("\\upBow", tagString)) return GD_UPBOW;
	if (!strcmp("\\downBow", tagString)) return GD_DOWNBOW;
	if (!strcmp("\\fingeredTrem", tagString)) return GD_FINGEREDTREM;
	if (!strcmp("\\fingeredTremBegin", tagString)) return GD_FINGEREDTREMBEGIN;
	if (!strcmp("\\fingeredTremEnd", tagString)) return GD_FINGEREDTREMEND;
	if (!strcmp("\\abbrev", tagString)) return GD_ABBREV;
	if (!strcmp("\\abbreviation", tagString)) return GD_ABBREV;
	if (!strcmp("\\bracket", tagString)) return GD_BRACKET;
	if (!strcmp("\\bracketBegin", tagString)) return GD_BRACKETBEGIN;
	if (!strcmp("\\bracketEnd", tagString)) return GD_BRACKETEND;
	if (!strcmp("\\turn", tagString)) return GD_TURN;
	if (!strcmp("\\mordent", tagString)) return GD_MORDENT;
	if (!strcmp("\\rMordent", tagString)) return GD_RMORDENT;
	if (!strcmp("\\iMordent", tagString)) return GD_RMORDENT;
	if (!strcmp("\\nail", tagString)) return GD_NAIL;
	if (!strcmp("\\bartokPizz", tagString)) return GD_BARTOKPIZZ;
	if (!strcmp("\\snapPizz", tagString)) return GD_BARTOKPIZZ;
	if (!strcmp("\\symbol", tagString)) return GD_SYMBOL;
	if (!strcmp("\\noSymbol", tagString)) return GD_NOSYMBOL;
	if (!strcmp("\\fermataSlash", tagString)) return GD_FERMATASLASH;
	if (!strcmp("\\fermataLong", tagString)) return GD_FERMATALONG;
	if (!strcmp("\\fermSlash", tagString)) return GD_FERMATASLASH;
	if (!strcmp("\\fermLong", tagString)) return GD_FERMATALONG;
	if (!strcmp("\\staffOn", tagString)) return GD_STAFFON;
	if (!strcmp("\\staffOff", tagString)) return GD_STAFFOFF;
	if (!strcmp("\\documentScale", tagString)) return GD_DOCSCALE;	
	if (!strcmp("\\fermataAngled", tagString)) return GD_FERMATAANGLED;	
	return NO_TAG;
}
/*********************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC GudioTag\n");
#endif	
}
/*********************************/

@end
