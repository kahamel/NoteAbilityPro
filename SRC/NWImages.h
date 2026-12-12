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
#import "NWdefs.h"

extern int nWGrid(int origPos);
extern int nWXCoord(int nAXCoord);
extern void WriteNWImages(NSMutableData *outStream);
extern void CreateText(void);
extern void StoreNumAsAscii(int Number);
extern void NWNullImage(NSMutableData *outStream);
extern void writeNWStaff(short X1, short Y1, short X2, NSMutableData *outStream);
extern void NWSmallStaff(short X1, short Y1, short X2, NSMutableData *outStream);
extern void writeNWTClef(short X1, short Y1, NSMutableData *outStream);
extern void writeNWAClef(short X1, short Y1, NSMutableData *outStream);
extern void writeNWTNClef(short X1, short Y1, NSMutableData *outStream);
extern void writeNWBClef(short X1, short Y1, NSMutableData *outStream);
extern void writeNWSTClef(short X1, short Y1, NSMutableData *outStream);
extern void writeNWSAClef(short X1, short Y1, NSMutableData *outStream);
extern void writeNWSTNClef(short X1, short Y1, NSMutableData *outStream);
extern void writeNWSBClef(short X1, short Y1, NSMutableData *outStream);
extern void writeNWBarline (short X1, short Y1, short Y2, NSMutableData *outStream);
extern void writeNWDBarline (short X1, short Y1, short Y2, NSMutableData *outStream);
extern void writeNWTimeSig (short X1,short Y1,short Num,short Denom, NSMutableData *outStream);
extern void writeNWCutTime (short X1, short Y1, NSMutableData *outStream);
extern void writeNWCommonTime (short X1, short Y1, NSMutableData *outStream);
extern void writeNWWholeRest (short X1,short Y1, Boolean DotFlag, NSMutableData *outStream);
extern void writeNWHalfRest (short X1,short Y1, Boolean DotFlag, NSMutableData *outStream);
extern void writeNWQuarterRest (short X1, short Y1, Boolean DotFlag, NSMutableData *outStream);
extern void writeNWEighthRest (short X1, short Y1, Boolean DotFlag, NSMutableData *outStream);
extern void writeNWSixteenthRest (short X1, short Y1, Boolean DotFlag, NSMutableData *outStream);
extern void writeNWThirtySecondRest (short X1, short Y1, Boolean DotFlag, NSMutableData *outStream);
extern void writeNWSixtyFourthRest (short X1, short Y1, Boolean DotFlag, NSMutableData *outStream);
extern void writeNWWholeDashRest (short X1, short Y1, Boolean DotFlag, NSMutableData *outStream);
extern void writeNWHalfDashRest(short X1, short Y1, Boolean DotFlag, NSMutableData *outStream);
extern void AllNotes(short X1, short Y1, short Y2, Boolean DotFlag, 
	short AccType, short AccPos,short StaffAssoc, NSMutableData *outStream);
extern void writeNWDWhole(short X1, short Y1, short Y2, Boolean DotFlag, 
	short AccType, short AccPos, short StaffAssoc, NSMutableData *outStream);
extern void writeNWWhole(short X1, short Y1, short Y2, Boolean DotFlag, 
	short AccType, short AccPos, short StaffAssoc, NSMutableData *outStream);
extern void writeNWHalf(short X1, short Y1, short Y2, Boolean DotFlag, 
	short AccType, short AccPos, short StaffAssoc, NSMutableData *outStream);
extern void writeNWQuarter(short X1, short Y1, short Y2, Boolean DotFlag, 
	short AccType, short AccPos, short StaffAssoc, short WasValue, NSMutableData *outStream);
extern void writeNWEighth(short X1, short Y1, short Y2, Boolean DotFlag, 
	short AccType, short AccPos, short StaffAssoc, NSMutableData *outStream);
extern void writeNWSixteenth(short X1, short Y1, short Y2, Boolean DotFlag,
	short AccType,short AccPos, short StaffAssoc, NSMutableData *outStream);
extern void writeNWThirtySecond(short X1, short Y1, short Y2, Boolean DotFlag, 
	short AccType, short AccPos, short StaffAssoc, NSMutableData *outStream);
extern void writeNWSixtyFourth(short X1, short Y1, short Y2, Boolean DotFlag, 
	short AccType, short AccPos, short StaffAssoc, NSMutableData *outStream);
extern void NWXNote(short X1, short Y1, short Y2, Boolean DotFlag, 
	short AccType, short AccPos, short StaffAssoc, NSMutableData *outStream);
extern void writeNWGraceNote(short X1, short Y1, short Y2, Boolean DotFlag, 
	short AccType, short AccPos, short StaffAssoc, NSMutableData *outStream);
extern void NWDiamond(short X1, short Y1, short Y2, Boolean DotFlag, 
	short AccType, short AccPos, short StaffAssoc, NSMutableData *outStream);
extern void NWSDiamond(short X1, short Y1, short Y2, Boolean DotFlag, 
	short AccType, short AccPos, short StaffAssoc, NSMutableData *outStream);
extern void writeNWGBNote(short X1, short Y1, short Y2, Boolean DotFlag, 
	short AccType, short AccPos, short StaffAssoc, NSMutableData *outStream);
extern void NWSingleFlag(short X1, short Y1, short Y2, NSMutableData *outStream);
extern void NWDoubleFlag(short X1, short Y1, short Y2, NSMutableData *outStream);
extern void NWTripleFlag(short X1, short Y1, short Y2, NSMutableData *outStream);
extern void NWQuadrupleFlag(short X1, short Y1, short Y2, NSMutableData *outStream);
extern void NWStem(short X1, short Y1, short Y2, NSMutableData *outStream);
extern void writeNWFFFF(short X1,short Y1, NSMutableData *outStream);
extern void writeNWFFF(short X1,short Y1, NSMutableData *outStream);
extern void writeNWFF(short X1,short Y1, NSMutableData *outStream);
extern void writeNWF(short X1,short Y1, NSMutableData *outStream);
extern void writeNWMF(short X1,short Y1, NSMutableData *outStream);
extern void writeNWMP(short X1,short Y1, NSMutableData *outStream);
extern void writeNWP(short X1,short Y1, NSMutableData *outStream);
extern void writeNWPP(short X1,short Y1, NSMutableData *outStream);
extern void writeNWPPP(short X1,short Y1, NSMutableData *outStream);
extern void writeNWPPPP(short X1,short Y1, NSMutableData *outStream);
extern void writeNWFP(short X1,short Y1, NSMutableData *outStream);
extern void writeNWSFZ(short X1,short Y1, NSMutableData *outStream);
extern void writeNWSF(short X1,short Y1, NSMutableData *outStream);
extern void writeNWSlur(short X1, short Y1, short X2, short Y2, short X3, short Y3, NSMutableData *outStream);
extern void writeNWTie(short X1, short Y1, short X3, int tDir, NSMutableData *outStream);
extern void writeNWDSharp(short X1, short Y1, NSMutableData *outStream);
extern void writeNWSharp(short X1, short Y1, NSMutableData *outStream);
extern void writeNWNatural(short X1, short Y1, NSMutableData *outStream);
extern void writeNWFlat(short X1, short Y1, NSMutableData *outStream);
extern void writeNWDFlat(short X1, short Y1, NSMutableData *outStream);
extern void NWGraceDSharp(short X1, short Y1, NSMutableData *outStream);
extern void NWGraceSharp(short X1, short Y1, NSMutableData *outStream);
extern void NWGraceNatural(short X1, short Y1, NSMutableData *outStream);
extern void NWGraceFlat(short X1, short Y1, NSMutableData *outStream);
extern void NWGraceDFlat(short X1, short Y1, NSMutableData *outStream);
extern void writeNWQuarterFlat(short X1, short Y1, NSMutableData *outStream);
extern void writeNWQuarterSharp(short X1, short Y1, NSMutableData *outStream);
extern void writeNWThreeQuarterSharp(short X1, short Y1, NSMutableData *outStream);
extern void NWSmallDSharp(short X1, short Y1, NSMutableData *outStream);
extern void NWSmallSharp(short X1, short Y1, NSMutableData *outStream);
extern void NWSmallNatural(short X1, short Y1, NSMutableData *outStream);
extern void NWSmallFlat(short X1, short Y1, NSMutableData *outStream);
extern void NWSmallDFlat(short X1, short Y1, NSMutableData *outStream);
extern void writeNWText (short x1, short y1, short x2, short y2, short tSize,
	short tLength, short tFont, short tFace, short tJust, NSMutableData *outStream);
extern void writeNWOldText (short x1,short y1, short pSize, int Number, NSMutableData *outStream);
extern void writeNWTimeSigNumbers(short X1, short Y1, short Number, NSMutableData *outStream);
extern void writeNWMeasuresRest(short X1, short Y1, short X2, short Number, NSMutableData *outStream);
extern void writeNWSigna(short X1, short Y1, NSMutableData *outStream);
extern void writeNWRepeat(short X1, short Y1, NSMutableData *outStream);
extern void writeNWComma(short X1, short Y1, NSMutableData *outStream);
extern void writeNWPedOff(short X1, short Y1, NSMutableData *outStream);
extern void NWTremSingle(short X1, short Y1, NSMutableData *outStream);
extern void NWTremDouble(short X1, short Y1, NSMutableData *outStream);
extern void NWTremTriple(short X1, short Y1, NSMutableData *outStream);
extern void writeNWAccent(short X1, short Y1, NSMutableData *outStream);
extern void writeNWHatAccentAbove(short X1, short Y1, NSMutableData *outStream);
extern void writeNWHatAccentBelow(short X1, short Y1, NSMutableData *outStream);
extern void writeNWTenuto(short X1, short Y1, NSMutableData *outStream);
extern void writeNWDotTenuto(short X1, short Y1, NSMutableData *outStream);
extern void writeNWTenutoDot(short X1, short Y1, NSMutableData *outStream);
extern void writeNWCoda(short X1, short Y1, NSMutableData *outStream);
extern void writeNWDownBow(short X1, short Y1, NSMutableData *outStream);
extern void writeNWFermataAbove(short X1, short Y1, NSMutableData *outStream);
extern void writeNWFermataBelow(short X1, short Y1, NSMutableData *outStream);
extern void NWGraceFlag(short X1, short Y1, NSMutableData *outStream);
extern void NWGraceInBrackets(short X1, short Y1, NSMutableData *outStream);
extern void NWGuitarTab(short X1, short Y1, NSMutableData *outStream);
extern void NWLaisserVib(short X1, short Y1, NSMutableData *outStream);
extern void writeNWMordent(short X1, short Y1, NSMutableData *outStream);
extern void writeNWHarmonic(short X1, short Y1, NSMutableData *outStream);
extern void writeNWPedal(short X1, short Y1, NSMutableData *outStream);
extern void writeNWUpBow(short X1, short Y1, NSMutableData *outStream);
extern void writeNWTurn(short X1, short Y1, NSMutableData *outStream);
extern void writeNWDots(short X1, short Y1, short NumDots, NSMutableData *outStream);
extern void NWLedgersUp(short X1, short Y1, short NumLedgers, NSMutableData *outStream);
extern void NWLedgersDown(short X1, short Y1, short NumLedgers, NSMutableData *outStream);
extern void writeNWRepeatStart(short X1, short Y1, short Y2, NSMutableData *outStream);
extern void writeNWRepeatEnd(short X1, short Y1, short Y2, NSMutableData *outStream);
extern void writeNWCurlyBrace(short X1, short Y1, short Y2, NSMutableData *outStream);
extern void writeNWStraightBrace(short X1, short Y1, short Y2, NSMutableData *outStream);
extern void writeNWArpeggio(short X1, short Y1, short Y2, NSMutableData *outStream);
extern void writeNWTrill(short X1, short Y1, short X2, NSMutableData *outStream);
extern void NWSlash(short X1, short Y1, short X2, short Y2, NSMutableData *outStream);
extern void writeNWCrescendo(short X1,short Y1, short X2,short Y2, NSMutableData *outStream);
extern void writeNWOctaveAbove(short X1,short Y1,short X2, NSMutableData *outStream);
extern void writeNWOctaveBelow(short X1,short Y1,short X2, NSMutableData *outStream);
extern void writeNWBracketAbove(short X1,short Y1,short X2,short Y2,
	short Number, NSMutableData *outStream);
extern void writeNWBracketBelow(short X1, short Y1, short X2, short Y2, 
	short Number, NSMutableData *outStream);
extern void writeNWCurve(short X1, short Y1, short X2, short Y2, short X3, short Y3, 
	short Thickness, NSMutableData *outStream);
extern void writeNWLine(short X1, short Y1, short X2, short Y2, 
	short Thickness, NSMutableData *outStream);
extern void writeNWOval(short X1, short Y1, short X2, short Y2, short Thickness, NSMutableData *outStream);
extern void writeNWRect(short X1, short Y1, short X2, short Y2, short Thickness, NSMutableData *outStream);
extern void writeNWSingleBeam(short X1, short Y1, short X2, short Y2, 
	short num, short dir, NSMutableData *outStream);
extern void writeNWMasterBeam(short X1, short Y1, short X2, short Y2,
	short num, short dir, NSMutableData *outStream);
extern void writeNWSubBeam(short X1, short Y1, short X2, short Y2, 
	short num, short dir, NSMutableData *outStream);
void writeNWGraceBeam(short X1, short Y1, short X2, short Y2, short num, 
	short dir, NSMutableData *outStream);
