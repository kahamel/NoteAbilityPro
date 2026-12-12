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
/*******************************/
/*******************************/
void loadPetrucciNumbers()
{
	NSFont *font = [NSFont fontWithName:@"Petrucci" size:24.0];
	if (font) {
		CGTuplet0[0] = [font glyphWithName: @"ordmasculine"]; 
		CGTuplet1[0] = [font glyphWithName: @"exclamdown"];
		CGTuplet2[0] = [font glyphWithName: @"trademark"];
		CGTuplet3[0] = [font glyphWithName: @"sterling"];
		CGTuplet4[0] = [font glyphWithName: @"cent"];
		CGTuplet5[0] = [font glyphWithName: @"infinity"]; 
		CGTuplet6[0] = [font glyphWithName: @"section"];
		CGTuplet7[0] = [font glyphWithName: @"paragraph"]; 
		CGTuplet8[0] = [font glyphWithName: @"bullet"]; 
		CGTuplet9[0] = [font glyphWithName: @"ordfeminine"];
	}
	else {
		CGTuplet0[0] = PET_tuplet0;	
		CGTuplet1[0] = PET_tuplet1; 
		CGTuplet2[0] = PET_tuplet2; 
		CGTuplet3[0] = PET_tuplet3;
		CGTuplet4[0] = PET_tuplet4; 
		CGTuplet5[0] = PET_tuplet5; 
		CGTuplet6[0] = PET_tuplet6; 
		CGTuplet7[0] = PET_tuplet7;
		CGTuplet8[0] = PET_tuplet8; 
		CGTuplet9[0] = PET_tuplet9; 
	}
	tupletArray[0] = CGTuplet0[0];
	tupletArray[1] = CGTuplet1[0];
	tupletArray[2] = CGTuplet2[0];
	tupletArray[3] = CGTuplet3[0];
	tupletArray[4] = CGTuplet4[0];
	tupletArray[5] = CGTuplet5[0];
	tupletArray[6] = CGTuplet6[0];
	tupletArray[7] = CGTuplet7[0];
	tupletArray[8] = CGTuplet8[0];
	tupletArray[9] = CGTuplet9[0];			
}
/*******************************/
/*******************************/
void newLoadEngraverGlyphs(NSFont *font) 
{
	
    CGTS0[0] = [font glyphWithName: @"zero"];
    CGTS1[0] = [font glyphWithName: @"one"];
    CGTS2[0] = [font glyphWithName: @"two"];
    CGTS3[0] = [font glyphWithName: @"three"];
    CGTS4[0] = [font glyphWithName: @"four"];
    CGTS5[0] = [font glyphWithName: @"five"]; 
    CGTS6[0] = [font glyphWithName: @"six"]; 
    CGTS7[0] = [font glyphWithName: @"seven"];
    CGTS8[0] = [font glyphWithName: @"eight"];
    CGTS9[0] = [font glyphWithName: @"nine"];
    tSArray[0] = [font glyphWithName: @"zero"];
    tSArray[1] = [font glyphWithName: @"one"];
    tSArray[2] = [font glyphWithName: @"two"];
    tSArray[3] = [font glyphWithName: @"three"];
    tSArray[4] = [font glyphWithName: @"four"];
    tSArray[5] = [font glyphWithName: @"five"];
    tSArray[6] = [font glyphWithName: @"six"];
    tSArray[7] = [font glyphWithName: @"seven"];
    tSArray[8] = [font glyphWithName: @"eight"];
    tSArray[9] = [font glyphWithName: @"nine"];
	//ACCIDENTALS
    CGDSharp[0] = [font glyphWithName: @"guilsinglleft"];
    CGSharp[0] = [font glyphWithName: @"numbersign"];
	masterXOffset[CGSharp[0]] = -2.0;
	
    CGNatural[0] = [font glyphWithName: @"n"];
 	masterXOffset[CGNatural[0]] = -2.0;
    CGFlat[0] = [font glyphWithName: @"b"];
 	masterXOffset[CGFlat[0]] = -2.0;
    CGDFlat[0] = [font glyphWithName: @"integral"];
	masterXOffset[CGDFlat[0]] = -2.0;
	
    CGAccBracket[0] = [font glyphWithName: @"parenleft"];
    CGAccBracket[1] = [font glyphWithName: @"space"];
    CGAccBracket[2] = [font glyphWithName: @"space"];
    CGAccBracket[3] = [font glyphWithName: @"space"];
    CGAccBracket[4] = [font glyphWithName: @"parenright"];
    CGAccBracketWide[0] = [font glyphWithName: @"parenleft"];
    CGAccBracketWide[1] = [font glyphWithName: @"space"];
    CGAccBracketWide[2] = [font glyphWithName: @"space"];
    CGAccBracketWide[3] = [font glyphWithName: @"space"];
    CGAccBracketWide[4] = [font glyphWithName: @"parenright"];
	masterXOffset[CGAccBracket[0]] = -1.0;
	
	//CLEFS
    CGTrebleClef[0] = [font glyphWithName: @"ampersand"];
	masterYOffset[CGTrebleClef[0]] = 6.0;
	
    CGAltoClef[0] = [font glyphWithName: @"B"];
	masterYOffset[CGAltoClef[0]] = 12.0;
	
    CGBassClef[0] =  [font glyphWithName: @"question"];
	masterYOffset[CGBassClef[0]] = 18.0;
	
    CGAccent[0] = [font glyphWithName: @"greater"];
    CGTenuto[0] = [font glyphWithName: @"hyphen"];
	masterYOffset[CGTenuto[0]] = -0.5;
	
    CGHatA[0] = [font glyphWithName: @"asciicircum"];
	masterYOffset[CGHatA[0]] = 2.0;
	
    CGHatB[0] = [font glyphWithName: @"v"];
	masterYOffset[CGHatB[0]] = 2.0;
	
    CGPlus[0] = [font glyphWithName: @"circumflex"];
    CGHarmonic[0] = [font glyphWithName: @"o"];
    CGPed[0] = [font glyphWithName: @"degree"];
    CGPedOff[0] = [font glyphWithName: @"asterisk"];
	masterYOffset[CGPedOff[0]] = -1.0;
	
    CGSigna[0] = [font glyphWithName: @"percent"];
	masterYOffset[CGSigna[0]] = -8.0;
	
    CGCoda[0] = [font glyphWithName: @"fi"];
	masterYOffset[CGCoda[0]] = -6.0;
	
    CGUpBow[0] = [font glyphWithName: @"lessequal"];
    CGDownBow[0] = [font glyphWithName: @"greaterequal"];
    CGRepeatSign[0] = [font glyphWithName: @"quoteleft"];
    CGComma[0] = [font glyphWithName: @"comma"];
    CGFermataA[0] = [font glyphWithName: @"U"];
    CGFermataB[0] = [font glyphWithName: @"u"];
    CGTurn[0] = [font glyphWithName: @"T"];
    CGMordent[0] = [font glyphWithName: @"m"];
    CGReverseMordent[0] = [font glyphWithName: @"M"];
    CGTrill[0] =  [font glyphWithName: @"Ydieresis"];
	masterYOffset[CGTrill[0]] = 3.0;
	
    CGWiggle[0] =  [font glyphWithName: @"asciitilde"];
    CGOctA[0] = [font glyphWithName: @"radical"];
    CGOctB[0] = [font glyphWithName: @"lozenge"];
    CGArp[0] = [font glyphWithName: @"g"];
    CGCommonTime[0] = [font glyphWithName: @"c"];
    CGCutTime[0] = [font glyphWithName: @"C"];
	//DYNAMICS
    CGFFFF[0] = [font glyphWithName: @"Icircumflex"];
    CGFFF[0] = [font glyphWithName: @"Idieresis"];
    CGFF[0] = [font glyphWithName: @"florin"];
    CGF[0] = [font glyphWithName: @"f"];
    CGMF[0] = [font glyphWithName: @"F"];
    CGMP[0] = [font glyphWithName: @"P"];
    CGP[0] = [font glyphWithName: @"p"];
    CGPP[0] = [font glyphWithName: @"pi"];
	masterXOffset[CGPP[0]] = 2.0;
    CGPPP[0] = [font glyphWithName: @"product"];
	masterXOffset[CGPPP[0]] = 2.0;
	
    CGPPPP[0] = [font glyphWithName: @"Oslash"];
    CGFZ[0] = [font glyphWithName: @"Z"];
	masterXOffset[CGFZ[0]] = 4.0;
	
    CGSF[0] = [font glyphWithName: @"S"];
    CGZ[0] = [font glyphWithName: @"z"];
	masterXOffset[CGZ[0]] = 2.0;
	
	//NOTES
    CGDoubleWholeNote[0] = [font glyphWithName: @"W"];
	masterYOffset[CGDoubleWholeNote[0]] = 3.0;
	
    CGWholeNote[0] = [font glyphWithName: @"w"];
    CGHalfNote[0] = [font glyphWithName: @"h"];
    CGQuarterNote[0] = [font glyphWithName: @"q"];
	
    CGEighthNote[0] = [font glyphWithName: @"e"];
    CGSixteenthNote[0] = [font glyphWithName: @"x"];
    CGThirtyNote[0] = [font glyphWithName: @"oe"];
    CGSixtyNote[0] = [font glyphWithName: @"oe"];
	//HEADS
    CGHalfHead[0] = [font glyphWithName: @"dotaccent"];	
    CGQuarterHead[0] = [font glyphWithName: @"oe"];
    CGDiamondHead[0] = [font glyphWithName: @"O"];
    CGSDiamondHead[0] = [font glyphWithName: @"quotesinglbase"];
    CGODiamondHead[0] = [font glyphWithName: @"periodcentered"];
	
	//UP	
    CGEFlagUp[0] = [font glyphWithName: @"j"];
	masterXOffset[CGEFlagUp[0]] = 7.5;
	masterYOffset[CGEFlagUp[0]] = 18.0;
	
    CGSFlagUp[0] = [font glyphWithName: @"r"];
	masterXOffset[CGSFlagUp[0]] = 7.5;
	masterYOffset[CGSFlagUp[0]] = 18.0;
	
    CGExtFlagUp[0] = [font glyphWithName: @"K"];
	masterXOffset[CGExtFlagUp[0]] = 7.5;
	masterYOffset[CGExtFlagUp[0]] = -0.5;
	//DOWN	
    CGEFlagDown[0] = [font glyphWithName: @"J"];
	masterYOffset[CGEFlagDown[0]] = -18.0;
	
    CGSFlagDown[0] = [font glyphWithName: @"R"];
	masterYOffset[CGSFlagDown[0]] = -18.0;
	
    CGExtFlagDown[0] = [font glyphWithName: @"Ocircumflex"];
	masterXOffset[CGExtFlagDown[0]] = 0.0;
	masterYOffset[CGExtFlagDown[0]] = -1.0;
	
    CGDot[0] = [font glyphWithName: @"period"];
	masterXOffset[CGDot[0]] = 2.0;
	
    CGBrackStart[0] = [font glyphWithName: @"parenleft"];
    CGBrackEnd[0] = [font glyphWithName: @"parenright"];
	//RESTS	
    CGDoubleWholeRest[0] = [font glyphWithName: @"endash"];
    CGDoubleWholeRest[1] = [font glyphWithName: @"endash"];
	masterYOffset[CGDoubleWholeRest[0]] = 3.0;
	
    CGWholeRest[0] = [font glyphWithName: @"summation"];
    CGHalfRest[0] = [font glyphWithName: @"summation"];
    CGQuarterRest[0] = [font glyphWithName: @"OE"];
	
    CGEighthRest[0] = [font glyphWithName: @"perthousand"];
	masterYOffset[CGEighthRest[0]] = -3.0;
	
    CGSixteenthRest[0] = [font glyphWithName: @"approxequal"];
	masterYOffset[CGSixteenthRest[0]] = 3.0;
	
    CGThirtyRest[0] = [font glyphWithName: @"registered"];
	masterYOffset[CGThirtyRest[0]] = 3.0;
	
    CGSixtyRest[0] = [font glyphWithName: @"Ugrave"];
	masterYOffset[CGSixtyRest[0]] = 3.0;
	
    CG128Rest[0] = [font glyphWithName: @"Acircumflex"];
	masterYOffset[CG128Rest[0]] = 3.0;
	//OTHER	
    CGQuarterNoteStem[0] = [font glyphWithName: @"oe"];
    CGQuarterNoteStem[1] = [font glyphWithName: @"backslash"];
    CGHalfNoteStem[0] = [font glyphWithName: @"dotaccent"];
    CGHalfNoteStem[1] = [font glyphWithName: @"backslash"];
	//ACCENTS	
	CGAccentDot[0] = [font glyphWithName: @"breve"];
	masterYOffset[CGAccentDot[0]] = 2.0;
	
	CGDotAccent[0] = [font glyphWithName: @"fl"];
	masterYOffset[CGDotAccent[0]] = -1.0;
	
	CGAccentTen[0] = [font glyphWithName: @"ring"];
	masterYOffset[CGAccentTen[0]] = 0.0;
	
	CGTenAccent[0] = [font glyphWithName: @"apple"];
	masterYOffset[CGTenAccent[0]] = 6.0;
	
	CGTenutoDot[0] = [font glyphWithName: @"macron"];
	if (!CGTenutoDot[0]) CGTenutoDot[0] = ENG_tenDot;
	masterYOffset[CGTenutoDot[0]] = 3.0;
	
	CGDotTenuto[0] = [font glyphWithName: @"less"];
	masterYOffset[CGDotTenuto[0]] = -1.0;
	
	loadPetrucciNumbers();
}
/*******************************/
/*******************************/
/*******************************/

