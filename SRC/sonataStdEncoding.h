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
void newLoadSonataStdGlyphs(NSFont *font)
{
	CGTuplet0[0] = [font glyphWithName: @"uni0030.italic"]; 
	CGTuplet1[0] = [font glyphWithName: @"uni0031.italic"];
	CGTuplet2[0] = [font glyphWithName: @"uni0032.italic"];
	CGTuplet3[0] = [font glyphWithName: @"uni0033.italic"];
	CGTuplet4[0] = [font glyphWithName: @"uni0034.italic"];
	CGTuplet5[0] = [font glyphWithName: @"uni0035.italic"]; 
	CGTuplet6[0] = [font glyphWithName: @"uni0036.italic"];
	CGTuplet7[0] = [font glyphWithName: @"uni0037.italic"]; 
	CGTuplet8[0] = [font glyphWithName: @"uni0038.italic"]; 
	CGTuplet9[0] = [font glyphWithName: @"uni0039.italic"];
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
	CGDSharp[0] = [font glyphWithName: @"u1D12A"];
    CGSharp[0] = [font glyphWithName: @"uni266F"];//
    CGNatural[0] = [font glyphWithName: @"uni266E"];
    CGFlat[0] = [font glyphWithName: @"uni266D"];
    CGDFlat[0] = [font glyphWithName: @"u1D12B"];
	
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
    CGTrebleClef[0] = [font glyphWithName: @"u1D11E"];	
    CGAltoClef[0] = [font glyphWithName: @"u1D121"];	
    CGBassClef[0] =  [font glyphWithName: @"u1D122"];
	
    CGAccent[0] = [font glyphWithName: @"accent"];
    CGTenuto[0] = [font glyphWithName: @"tenuto"];
    CGHatA[0] = [font glyphWithName: @"u1D17F"];
    CGHatB[0] = [font glyphWithName: @"wedgedown"];
    CGPlus[0] = [font glyphWithName: @"u1D144"];
    CGHarmonic[0] = [font glyphWithName: @"naturalharmonic"];
	
    CGPed[0] = [font glyphWithName: @"u1D1AE"];
    CGPedOff[0] = [font glyphWithName: @"u1D1AF"];
    CGSigna[0] = [font glyphWithName: @"u1D10B"];
    CGCoda[0] = [font glyphWithName: @"u1D10C"];
    CGUpBow[0] = [font glyphWithName: @"upbow"];
    CGDownBow[0] = [font glyphWithName: @"downbow"];
    CGRepeatSign[0] = [font glyphWithName: @"u1D10E"];
    CGComma[0] = [font glyphWithName: @"u1D112"];
    CGFermataA[0] = [font glyphWithName: @"u1D110"];
    CGFermataB[0] = [font glyphWithName: @"u1D111"];
    CGTurn[0] = [font glyphWithName: @"u1D197"];
    CGMordent[0] = [font glyphWithName: @"u1D19D.alt1"];
    CGReverseMordent[0] = [font glyphWithName: @"u1D19D.alt2"];
    CGTrill[0] =  [font glyphWithName: @"u1D196.alt"];
    CGWiggle[0] =  [font glyphWithName: @"u1D19D"];
    CGOctA[0] = [font glyphWithName: @"u1D136"];
    CGOctB[0] = [font glyphWithName: @"u1D137"];
    CGArp[0] = [font glyphWithName: @"u1D183"];
    CGCommonTime[0] = [font glyphWithName: @"u1D134"];
    CGCutTime[0] = [font glyphWithName: @"u1D135"];
	//DYNAMICS
	//    CGFFFF[0] = [font glyphWithName: @"Icircumflex"];
    CGFFF[0] = [font glyphWithName: @"u1D191_u1D191_u1D191"];
    CGFF[0] = [font glyphWithName: @"u1D191_u1D191"];
    CGF[0] = [font glyphWithName: @"u1D191"];
    CGMF[0] = [font glyphWithName: @"u1D190_u1D191"];
    CGMP[0] = [font glyphWithName: @"u1D190_u1D18F"];
    CGP[0] = [font glyphWithName: @"u1D18F"];
    CGPP[0] = [font glyphWithName: @"u1D18F_u1D18F"];
    CGPPP[0] = [font glyphWithName: @"u1D18F_u1D18F_u1D18F"];
	//   CGPPPP[0] = [font glyphWithName: @"Oslash"];
    CGFZ[0] = [font glyphWithName: @"u1D191_u1D18E"];
    CGSF[0] = [font glyphWithName: @"u1D18D_u1D191"];
    CGZ[0] = [font glyphWithName: @"u1D18E"];
	//NOTES
    CGDoubleWholeNote[0] = [font glyphWithName: @"u1D15C"];
    CGWholeNote[0] = [font glyphWithName: @"u1D15D"];
    CGHalfNote[0] = [font glyphWithName: @"u1D15E"];
    CGQuarterNote[0] = [font glyphWithName: @"u1D15F"];	
    CGEighthNote[0] = [font glyphWithName: @"u1D160"];
    CGSixteenthNote[0] = [font glyphWithName: @"u1D161"];
    CGThirtyNote[0] = [font glyphWithName: @"u1D162"];
    CGSixtyNote[0] = [font glyphWithName: @"u1D163"];
	//HEADS
    CGHalfHead[0] = [font glyphWithName: @"u1D157"];	
    CGQuarterHead[0] = [font glyphWithName: @"u1D158"];
    CGDiamondHead[0] = [font glyphWithName: @"u1D1AC"];
    CGSDiamondHead[0] = [font glyphWithName: @"u1D1BA"];
    CGODiamondHead[0] = [font glyphWithName: @"u1D1B9"];	
	//UP	
    CGEFlagUp[0] = [font glyphWithName: @"eighthflagup"];
    CGSFlagUp[0] = [font glyphWithName: @"sxflagup"];
    CGExtFlagUp[0] = [font glyphWithName: @"u1D16E"];
	//DOWN	
    CGEFlagDown[0] = [font glyphWithName: @"eighthflagdown"];
    CGSFlagDown[0] = [font glyphWithName: @"sxflagdown"];
    CGExtFlagDown[0] = [font glyphWithName: @"u1D16E.extdown"];
    CGDot[0] = [font glyphWithName: @"dot"];
    CGBrackStart[0] = [font glyphWithName: @"parenleft"];
    CGBrackEnd[0] = [font glyphWithName: @"parenright"];
	//RESTS	
    CGDoubleWholeRest[0] = [font glyphWithName: @"u1D13A"];
    CGDoubleWholeRest[1] = [font glyphWithName: @"u1D13A"];
    CGWholeRest[0] = [font glyphWithName: @"u1D13C"];
    CGHalfRest[0] = [font glyphWithName: @"u1D13C"];
    CGQuarterRest[0] = [font glyphWithName: @"u1D13D"];	
    CGEighthRest[0] = [font glyphWithName: @"u1D13E"];
    CGSixteenthRest[0] = [font glyphWithName: @"u1D13F"];
    CGThirtyRest[0] = [font glyphWithName: @"u1D140"];
    CGSixtyRest[0] = [font glyphWithName: @"u1D141"];
    CG128Rest[0] = [font glyphWithName: @"u1D142"];
	//OTHER	
    CGQuarterNoteStem[0] = [font glyphWithName: @"u1D158"];
    CGQuarterNoteStem[1] = [font glyphWithName: @"upstem"];
    CGHalfNoteStem[0] = [font glyphWithName: @"u1D157"];
    CGHalfNoteStem[1] = [font glyphWithName: @"upstem"];
	//ACCENTS	
}

