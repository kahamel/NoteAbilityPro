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
void newLoadSonataGlyphs(NSFont *font) 
{
	CGTuplet0[0] = [font glyphWithName: @"italiczero"]; 
	CGTuplet1[0] = [font glyphWithName: @"italicone"];
	CGTuplet2[0] = [font glyphWithName: @"italictwo"];
	CGTuplet3[0] = [font glyphWithName: @"italicthree"];
	CGTuplet4[0] = [font glyphWithName: @"italicfour"];
	CGTuplet5[0] = [font glyphWithName: @"italicfive"]; 
	CGTuplet6[0] = [font glyphWithName: @"italicsix"];
	CGTuplet7[0] = [font glyphWithName: @"italicseven"]; 
	CGTuplet8[0] = [font glyphWithName: @"italiceight"]; 
	CGTuplet9[0] = [font glyphWithName: @"italicnine"];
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
	CGDSharp[0] = [font glyphWithName: @"dblsharp"];
    CGSharp[0] = [font glyphWithName: @"sharp"];//
    CGNatural[0] = [font glyphWithName: @"natural"];
    CGFlat[0] = [font glyphWithName: @"flat"];
    CGDFlat[0] = [font glyphWithName: @"dblflat"];
	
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
	
	//CLEFS
    CGTrebleClef[0] = [font glyphWithName: @"trebleclef"];	
    CGAltoClef[0] = [font glyphWithName: @"cclef"];	
    CGBassClef[0] =  [font glyphWithName: @"bassclef"];
	
    CGAccent[0] = [font glyphWithName: @"accent"];
    CGTenuto[0] = [font glyphWithName: @"tenuto"];
    CGHatA[0] = [font glyphWithName: @"heavyaccent"];
    CGHatB[0] = [font glyphWithName: @"wedgedown"];
    CGPlus[0] = [font glyphWithName: @"cross"];
    CGHarmonic[0] = [font glyphWithName: @"naturalharmonic"];
	
    CGPed[0] = [font glyphWithName: @"pedal"];
    CGPedOff[0] = [font glyphWithName: @"pedaloff"];
    CGSigna[0] = [font glyphWithName: @"segno"];
    CGCoda[0] = [font glyphWithName: @"coda"];
    CGUpBow[0] = [font glyphWithName: @"upbow"];
    CGDownBow[0] = [font glyphWithName: @"downbow"];
    CGRepeatSign[0] = [font glyphWithName: @"repsign"];
    CGComma[0] = [font glyphWithName: @"pause"];
    CGFermataA[0] = [font glyphWithName: @"fermata"];
    CGFermataB[0] = [font glyphWithName: @"fermataup"];
    CGTurn[0] = [font glyphWithName: @"turn"];
    CGMordent[0] = [font glyphWithName: @"mordent"];
    CGReverseMordent[0] = [font glyphWithName: @"mordentslash"];
    CGTrill[0] =  [font glyphWithName: @"trillo"];
    CGWiggle[0] =  [font glyphWithName: @"trillsection"];
    CGOctA[0] = [font glyphWithName: @"octalta"];
    CGOctB[0] = [font glyphWithName: @"octbasa1"];
    CGArp[0] = [font glyphWithName: @"arpeggio"];
    CGCommonTime[0] = [font glyphWithName: @"commontime"];
    CGCutTime[0] = [font glyphWithName: @"cuttime"];
	//DYNAMICS
//    CGFFFF[0] = [font glyphWithName: @"Icircumflex"];
    CGFFF[0] = [font glyphWithName: @"fff"];
    CGFF[0] = [font glyphWithName: @"ff"];
    CGF[0] = [font glyphWithName: @"forte"];
    CGMF[0] = [font glyphWithName: @"mezzoforte"];
    CGMP[0] = [font glyphWithName: @"mezzopiano"];
    CGP[0] = [font glyphWithName: @"piano"];
    CGPP[0] = [font glyphWithName: @"pp"];
    CGPPP[0] = [font glyphWithName: @"ppp"];
 //   CGPPPP[0] = [font glyphWithName: @"Oslash"];
    CGFZ[0] = [font glyphWithName: @"forzando"];
    CGSF[0] = [font glyphWithName: @"sforzando"];
    CGZ[0] = [font glyphWithName: @"z"];
	//NOTES
    CGDoubleWholeNote[0] = [font glyphWithName: @"dblwholenote"];
    CGWholeNote[0] = [font glyphWithName: @"wholenote"];
    CGHalfNote[0] = [font glyphWithName: @"halfnoteup"];
    CGQuarterNote[0] = [font glyphWithName: @"quarternoteup"];	
    CGEighthNote[0] = [font glyphWithName: @"eighthnoteup"];
    CGSixteenthNote[0] = [font glyphWithName: @"sxnoteup"];
    CGThirtyNote[0] = [font glyphWithName: @"thrtynoteup"];
    CGSixtyNote[0] = [font glyphWithName: @"sxtyfournoteup"];
	//HEADS
    CGHalfHead[0] = [font glyphWithName: @"halfnotehead"];	
    CGQuarterHead[0] = [font glyphWithName: @"quarternotehead"];
    CGDiamondHead[0] = [font glyphWithName: @"harmonic"];
    CGSDiamondHead[0] = [font glyphWithName: @"diamondfill"];
    CGODiamondHead[0] = [font glyphWithName: @"diamond"];	
	//UP	
    CGEFlagUp[0] = [font glyphWithName: @"eighthflagup"];
    CGSFlagUp[0] = [font glyphWithName: @"sxflagup"];
    CGExtFlagUp[0] = [font glyphWithName: @"extendflagup"];
	//DOWN	
    CGEFlagDown[0] = [font glyphWithName: @"eighthflagdown"];
    CGSFlagDown[0] = [font glyphWithName: @"sxflagdown"];
    CGExtFlagDown[0] = [font glyphWithName: @"extendflagdown"];
    CGDot[0] = [font glyphWithName: @"dot"];
    CGBrackStart[0] = [font glyphWithName: @"parenleft"];
    CGBrackEnd[0] = [font glyphWithName: @"parenright"];
	//RESTS	
    CGDoubleWholeRest[0] = [font glyphWithName: @"dblwholerest"];
    CGDoubleWholeRest[1] = [font glyphWithName: @"dblwholerest"];
    CGWholeRest[0] = [font glyphWithName: @"wholerest"];
    CGHalfRest[0] = [font glyphWithName: @"wholerest"];
    CGQuarterRest[0] = [font glyphWithName: @"quarterrest"];	
    CGEighthRest[0] = [font glyphWithName: @"eighthrest"];
    CGSixteenthRest[0] = [font glyphWithName: @"sixteenthrest"];
    CGThirtyRest[0] = [font glyphWithName: @"thrtyscndrest"];
    CGSixtyRest[0] = [font glyphWithName: @"sxtyfourrest"];
    CG128Rest[0] = [font glyphWithName: @"one28rest"];
	//OTHER	
    CGQuarterNoteStem[0] = [font glyphWithName: @"quarternotehead"];
    CGQuarterNoteStem[1] = [font glyphWithName: @"upstem"];
    CGHalfNoteStem[0] = [font glyphWithName: @"halfnotehead"];
    CGHalfNoteStem[1] = [font glyphWithName: @"upstem"];
	//ACCENTS	
}
