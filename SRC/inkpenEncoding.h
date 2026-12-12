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
void loadInkpenNumbers()
{
	NSFont *font = [NSFont fontWithName:@"Inkpen2Text" size:24.0];
	if (font) {
		CGTuplet0[0] = [font glyphWithName: @"zero"]; 
		CGTuplet1[0] = [font glyphWithName: @"one"];
		CGTuplet2[0] = [font glyphWithName: @"two"];
		CGTuplet3[0] = [font glyphWithName: @"three"];
		CGTuplet4[0] = [font glyphWithName: @"four"];
		CGTuplet5[0] = [font glyphWithName: @"five"]; 
		CGTuplet6[0] = [font glyphWithName: @"six"];
		CGTuplet7[0] = [font glyphWithName: @"seven"]; 
		CGTuplet8[0] = [font glyphWithName: @"eight"]; 
		CGTuplet9[0] = [font glyphWithName: @"nine"];
	}
	else {
		CGTuplet0[0] = INKPEN_tuplet0;	
		CGTuplet1[0] = INKPEN_tuplet1; 
		CGTuplet2[0] = INKPEN_tuplet2; 
		CGTuplet3[0] = INKPEN_tuplet3;
		CGTuplet4[0] = INKPEN_tuplet4; 
		CGTuplet5[0] = INKPEN_tuplet5; 
		CGTuplet6[0] = INKPEN_tuplet6; 
		CGTuplet7[0] = INKPEN_tuplet7;
		CGTuplet8[0] = INKPEN_tuplet8; 
		CGTuplet9[0] = INKPEN_tuplet9; 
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


void newLoadInkpenGlyphs(NSFont *font) 
{
	loadInkpenNumbers();
    CGTS0[0] = [font glyphWithName: @"uniF030"];
    CGTS1[0] = [font glyphWithName: @"uniF031"];
    CGTS2[0] = [font glyphWithName: @"uniF032"];
    CGTS3[0] = [font glyphWithName: @"uniF033"];
    CGTS4[0] = [font glyphWithName: @"uniF034"];
    CGTS5[0] = [font glyphWithName: @"uniF035"]; 
    CGTS6[0] = [font glyphWithName: @"uniF036"]; 
    CGTS7[0] = [font glyphWithName: @"uniF037"];
    CGTS8[0] = [font glyphWithName: @"uniF038"];
    CGTS9[0] = [font glyphWithName: @"uniF039"];
    tSArray[0] = CGTS0[0];
    tSArray[1] = CGTS1[0];
    tSArray[2] = CGTS2[0];
    tSArray[3] = CGTS3[0];
    tSArray[4] = CGTS4[0];
    tSArray[5] = CGTS5[0];
    tSArray[6] = CGTS6[0];
    tSArray[7] = CGTS7[0];
    tSArray[8] = CGTS8[0];
    tSArray[9] = CGTS9[0];
	//ACCIDENTALS	
	CGDSharp[0] = [font glyphWithName: @"uniF02DC"];
    CGSharp[0] = [font glyphWithName: @"uniF023"];
	masterXOffset[CGSharp[0]] = -2.0;
    CGNatural[0] = [font glyphWithName: @"uniF06E"];
 	masterXOffset[CGNatural[0]] = -2.0;
    CGFlat[0] = [font glyphWithName: @"uniF062"];
 	masterXOffset[CGFlat[0]] = -2.0;
    CGDFlat[0] = [font glyphWithName: @"uniF0BA"];
	masterXOffset[CGDFlat[0]] = -2.0;
	
    CGAccBracket[0] = SCR_brLeft;
    CGAccBracket[1] = SCR_space;
    CGAccBracket[2] = SCR_space;
    CGAccBracket[3] = SCR_space;
    CGAccBracket[4] = SCR_brRight;
    CGAccBracketWide[0] = SCR_brLeft;
    CGAccBracketWide[1] = SCR_space;
    CGAccBracketWide[2] = SCR_space;
    CGAccBracketWide[3] = SCR_space;
    CGAccBracketWide[4] = SCR_brRight;
	
	
	//CLEFS
    CGTrebleClef[0] = [font glyphWithName: @"uniF026"];
	masterYOffset[CGTrebleClef[0]] = 6.0;
	
    CGAltoClef[0] = [font glyphWithName: @"uniF042"];
	masterYOffset[CGAltoClef[0]] = 12.0;
	
    CGBassClef[0] =  [font glyphWithName: @"uniF03F"];
	masterYOffset[CGBassClef[0]] = 18.0;
	
    CGAccent[0] = [font glyphWithName: @"uniF03E"];
    CGTenuto[0] = [font glyphWithName: @"uniF02D"];
	
    CGHatA[0] = [font glyphWithName: @"uniF05E"];
	
    CGHatB[0] = [font glyphWithName: @"uniF076"];
	
    CGPlus[0] = [font glyphWithName: @"uniF02B"];
	
    CGHarmonic[0] = [font glyphWithName: @"uniF06F"];;
	
    CGPed[0] = [font glyphWithName: @"uniF0A1"];
    CGPedOff[0] = [font glyphWithName: @"uniF02A"];
	
    CGSigna[0] = [font glyphWithName: @"uniF025"];
	
    CGCoda[0] = [font glyphWithName: @"uniF0DE"];
	masterYOffset[CGCoda[0]] = -6.0;
	
    CGUpBow[0] = [font glyphWithName: @"uniF0B2"];
    CGDownBow[0] = [font glyphWithName: @"uniF0B3"];
	
    CGRepeatSign[0] = [font glyphWithName: @"quoteleft"];
	
    CGComma[0] = [font glyphWithName: @"uniF02C"];
    CGFermataA[0] = [font glyphWithName: @"uniF055"];
    CGFermataB[0] = [font glyphWithName: @"uniF075"];
    CGTurn[0] = [font glyphWithName: @"uniF054"];
    CGMordent[0] = [font glyphWithName: @"uniF06D"];
    CGReverseMordent[0] = [font glyphWithName: @"uniF04D"];
    CGTrill[0] =  [font glyphWithName: @"uniF0D9"];	
    CGWiggle[0] =  [font glyphWithName: @"uniF07E"];
	
    CGOctA[0] = SCR_octA;
    CGOctB[0] = SCR_octB;
    CGArp[0] = SCR_arp; 
	
    CGCommonTime[0] = [font glyphWithName: @"uniF063"];
    CGCutTime[0] = [font glyphWithName: @"uniF043"];
	//DYNAMICS
    CGFFFF[0] = [font glyphWithName: @"uniF020"];
    CGFFF[0] = [font glyphWithName: @"uniF020"];
    CGFF[0] = [font glyphWithName: @"uniF020"];
    CGF[0] = [font glyphWithName: @"uniF020"];
    CGMF[0] = [font glyphWithName: @"uniF020"];
    CGMP[0] = [font glyphWithName: @"uniF020"];
    CGP[0] = [font glyphWithName: @"uniF020"];
    CGPP[0] = [font glyphWithName: @"uniF020"];
    CGPPP[0] = [font glyphWithName: @"uniF020"];	
    CGPPPP[0] = [font glyphWithName: @"uniF020"];
    CGFZ[0] = [font glyphWithName: @"uniF020"];
    CGSF[0] = [font glyphWithName: @"uniF020"];
    CGZ[0] = [font glyphWithName: @"uniF020"];
	
	//NOTES
    CGDoubleWholeNote[0] = [font glyphWithName: @"uniF0DD"];	
    CGWholeNote[0] = [font glyphWithName: @"uniF077"];
    CGHalfNote[0] = [font glyphWithName: @"uniF068"];
    CGQuarterNote[0] = [font glyphWithName: @"uniF071"];
    CGEighthNote[0] = [font glyphWithName: @"uniF065"];
    CGSixteenthNote[0] = [font glyphWithName: @"uniF078"];
    CGThirtyNote[0] = [font glyphWithName: @"uniF078"];
    CGSixtyNote[0] = [font glyphWithName: @"uniF078"];
	
	//HEADS
    CGHalfHead[0] = [font glyphWithName: @"uniF0FA"];	
    CGQuarterHead[0] = [font glyphWithName: @"uniF0CF"];
    CGDiamondHead[0] = [font glyphWithName: @"uniF04F"];
	CGSDiamondHead[0] = [font glyphWithName: @"uniF0E2"];
	CGODiamondHead[0] = [font glyphWithName: @"uniF04F"];
	
	//UP	
    CGEFlagUp[0] = [font glyphWithName: @"uniF06A"];
	masterXOffset[CGEFlagUp[0]] = 7.0;
	masterYOffset[CGEFlagUp[0]] = 18.0;
	
    CGSFlagUp[0] = [font glyphWithName: @"uniF072"];
	masterXOffset[CGSFlagUp[0]] = 7.0;
	masterYOffset[CGSFlagUp[0]] = 18.0;
	
    CGExtFlagUp[0] = [font glyphWithName: @"uniF04B"];
	masterXOffset[CGExtFlagUp[0]] = 7.0;
	masterYOffset[CGExtFlagUp[0]] = 0.0;
	
	//DOWN	
    CGEFlagDown[0] = [font glyphWithName: @"uniF04A"];
	masterYOffset[CGEFlagDown[0]] = -18.0;
	
    CGSFlagDown[0] = [font glyphWithName: @"uniF052"];
	masterYOffset[CGSFlagDown[0]] = -18.0;
	
    CGExtFlagDown[0] = [font glyphWithName: @"uniF0EF"];
	masterXOffset[CGExtFlagDown[0]] = 0.0;
	masterYOffset[CGExtFlagDown[0]] = -2.0;
	
    CGDot[0] = [font glyphWithName: @"uniF02E"];
	
    CGBrackStart[0] = SCR_brLeft;
    CGBrackEnd[0] = SCR_brRight;
	//RESTS	
	CGDoubleWholeRest[0] = SCR_dRest; 
    CGDoubleWholeRest[1] = SCR_dRest; 
    CGWholeRest[0] = [font glyphWithName: @"uniF0B7"];
    CGHalfRest[0] = [font glyphWithName: @"uniF0B7"];
    CGQuarterRest[0] = [font glyphWithName: @"uniF0CE"];
	
    CGEighthRest[0] = [font glyphWithName: @"uniF0E4"];
	masterYOffset[CGEighthRest[0]] = -3.0;
	
    CGSixteenthRest[0] = [font glyphWithName: @"uniF0C5"];
	masterYOffset[CGSixteenthRest[0]] = 3.0;
	
    CGThirtyRest[0] = [font glyphWithName: @"uniF0A8"];
	masterYOffset[CGThirtyRest[0]] = 3.0;
	
    CGSixtyRest[0] = [font glyphWithName: @"uniF0F4"];
	masterYOffset[CGSixtyRest[0]] = 3.0;
	
    CG128Rest[0] = [font glyphWithName: @"uniF0E5"];
	masterYOffset[CG128Rest[0]] = 3.0;
	//OTHER	
    CGQuarterNoteStem[0] = [font glyphWithName: @"uniF071"];
    CGQuarterNoteStem[1] = [font glyphWithName: @"uniF020"];
    CGHalfNoteStem[0] = [font glyphWithName: @"uniF068"];
    CGHalfNoteStem[1] = [font glyphWithName: @"uniF020"];
	//ACCENTS	
	
}
