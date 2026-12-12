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



#ifndef loadGlyphs_h
#define loadGlyphs_h

#define OFFSET_ARRAY_SIZE 2048
/*------------------------------------*/
- (void)clearOffsetArrays
{
    int i;
    for (i = 0; i < OFFSET_ARRAY_SIZE; ++i) {
        masterXOffset[i] = 0.0;
        masterYOffset[i] = 0.0;
    }
}
/*------------------------------------*/
- (void)newLoadFontGlyphs:(int)newFont
{
    NSFont *tempFont = nil;
    [self clearOffsetArrays];
    if (newFont == SCRIABIN_FONT) [self loadScriabinGlyphs];
    else if (newFont == OLDSCRIABIN_FONT) [self loadOldScriabinGlyphs];
    else if (newFont == SONATA_FONT ) {
        tempFont = [NSFont fontWithName:@"Sonata" size:DEFAULT_PTSIZE];
        if (tempFont) [self newLoadSonataGlyphs:tempFont];
        else [self loadSonataGlyphs];
    }
    else if (newFont == SONATASTD_FONT ) {
        tempFont = [NSFont fontWithName:@"SonataStd" size:DEFAULT_PTSIZE];
        if (tempFont) [self newLoadSonataStdGlyphs:tempFont];
        else [self loadSonataStdGlyphs];
    }
    else if (newFont == PETRUCCI_FONT) {
        tempFont = [NSFont fontWithName:@"Petrucci" size:DEFAULT_PTSIZE];
        if (tempFont) [self newLoadPetrucciGlyphs:tempFont];
        else [self loadPetrucciGlyphs];
    }
    else if (newFont == ENGRAVER_FONT) {
        tempFont = [NSFont fontWithName:@"EngraverFontSet" size:DEFAULT_PTSIZE];
        if (tempFont) [self newLoadEngraverGlyphs:tempFont];
        else [self loadEngraverGlyphs];
    }
    else if (newFont == MAESTRO_FONT) {
        tempFont = [NSFont fontWithName:@"Maestro" size:DEFAULT_PTSIZE];
        if (tempFont) [self newLoadMaestroGlyphs:tempFont];
        else [self loadMaestroGlyphs];
    }
    else if (newFont == MAESTROWIDE_FONT) {
        tempFont = [NSFont fontWithName:@"MaestroWide" size:DEFAULT_PTSIZE];
        if (tempFont) [self newLoadMaestroWideGlyphs:tempFont];
        else [self loadMaestroWideGlyphs];
    }
    else if (newFont == JAZZ_FONT) {
        tempFont = [NSFont fontWithName:@"Jazz" size:DEFAULT_PTSIZE];
        if (tempFont) [self newLoadJazzGlyphs:tempFont];
        else [self loadJazzGlyphs];
    }
    else if (newFont == SWING_FONT) {
        tempFont = [NSFont fontWithName:@"Swing" size:DEFAULT_PTSIZE];
        if (tempFont) [self newLoadSwingGlyphs:tempFont];
        else [self loadSwingGlyphs];
    }
    else if (newFont == OPUS_FONT) {
        tempFont = [NSFont fontWithName:@"Opus" size:DEFAULT_PTSIZE];
        if (tempFont) [self newLoadOpusGlyphs:tempFont];
        else [self loadOpusGlyphs];
    }
    else if (newFont == INKPEN_FONT) {
        tempFont = [NSFont fontWithName:@"Inkpen2" size:DEFAULT_PTSIZE];
        if (tempFont) [self newLoadInkpenGlyphs:tempFont];
        else [self loadInkpenGlyphs];
    }
    else if (newFont == BROADWAY_FONT) {
        tempFont = [NSFont fontWithName:@"BroadwayCopyist" size:DEFAULT_PTSIZE];
        if (tempFont) [self newLoadBroadwayGlyphs:tempFont];
        else [self loadPetrucciGlyphs];
    }
    else if (newFont == VIENNA_FONT) {
        tempFont = [NSFont fontWithName:@"Vienna" size:DEFAULT_PTSIZE];
        if (tempFont) [self newLoadViennaGlyphs:tempFont];
        else [self loadPetrucciGlyphs];
    }
    else if (newFont == BRAVURA_FONT) {
        tempFont = [NSFont fontWithName:@"Bravura" size:DEFAULT_PTSIZE];
        if (tempFont) [self newLoadBravuraGlyphs:tempFont];
        else [self loadPetrucciGlyphs];
    }
    
}

- (void)initGlyphs
{
    CGTuplet0[0] = SCR_tuplet0; CGTuplet0[1] = 0;
    CGTuplet1[0] = SCR_tuplet2;  CGTuplet1[1] = 0;
    CGTuplet2[0] = SCR_tuplet1;  CGTuplet1[1] = 0;
    CGTuplet3[0] = SCR_tuplet3;  CGTuplet1[1] = 0;
    CGTuplet4[0] = SCR_tuplet4;  CGTuplet1[1] = 0;
    CGTuplet5[0] = SCR_tuplet5;  CGTuplet1[1] = 0;
    CGTuplet6[0] = SCR_tuplet6;  CGTuplet1[1] = 0;
    CGTuplet7[0] = SCR_tuplet7;  CGTuplet1[1] = 0;
    CGTuplet8[0] = SCR_tuplet8;  CGTuplet1[1] = 0;
    CGTuplet9[0] = SCR_tuplet9;  CGTuplet1[1] = 0;
    CGTS0[0] = SCR_0;  CGTS0[1] = 0;
    CGTS1[0] = SCR_1;  CGTS1[1] = 0;
    CGTS2[0] = SCR_2;  CGTS2[1] = 0;
    CGTS3[0] = SCR_3;  CGTS3[1] = 0;
    CGTS4[0] = SCR_4;  CGTS4[1] = 0;
    CGTS5[0] = SCR_5;  CGTS5[1] = 0;
    CGTS6[0] = SCR_6;  CGTS6[1] = 0;
    CGTS7[0] = SCR_7;  CGTS7[1] = 0;
    CGTS8[0] = SCR_8;  CGTS8[1] = 0;
    CGTS9[0] = SCR_9;  CGTS9[1] = 0;
    tupletArray[0] = SCR_tuplet0;
    tupletArray[1] = SCR_tuplet1;
    tupletArray[2] = SCR_tuplet2;
    tupletArray[3] = SCR_tuplet3;
    tupletArray[4] = SCR_tuplet4;
    tupletArray[5] = SCR_tuplet5;
    tupletArray[6] = SCR_tuplet6;
    tupletArray[7] = SCR_tuplet7;
    tupletArray[8] = SCR_tuplet8;
    tupletArray[9] = SCR_tuplet9;
    tSArray[0] = SCR_0;
    tSArray[1] = SCR_1;
    tSArray[2] = SCR_2;
    tSArray[3] = SCR_3;
    tSArray[4] = SCR_4;
    tSArray[5] = SCR_5;
    tSArray[6] = SCR_6;
    tSArray[7] = SCR_7;
    tSArray[8] = SCR_8;
    tSArray[9] = SCR_9;

    CGDSharp[0] = SCR_dSharp; CGDSharp[1] = 0;
    CGSharp[0] = SCR_sharp; CGSharp[1] = 0;
    CGNatural[0] = SCR_natural;  CGNatural[1] = 0;
    CGFlat[0] = SCR_flat; CGFlat[1] = 0;
    CGDFlat[0] = SCR_dFlat; CGDFlat[1] = 0;
    CGAccBracket[0] = SCR_brLeft;
    CGAccBracket[1] = SCR_space;
    CGAccBracket[2] = SCR_space;
    CGAccBracket[3] = SCR_brRight;
    CGAccBracket[4] = SCR_space;
    CGAccBracket[5] = 0;
    CGAccBracketWide[0] = SCR_brLeft;
    CGAccBracketWide[1] = SCR_space;
    CGAccBracketWide[2] = SCR_space;
    CGAccBracketWide[3] = SCR_space;
    CGAccBracketWide[4] = SCR_brRight;
    CGAccBracketWide[5] = 0;
 
    CGTrebleClef[0] = SCR_treble; CGTrebleClef[1] = 0;
    CGAltoClef[0] = SCR_alto; CGAltoClef[1] = 0;
    CGBassClef[0] = SCR_bass;  CGBassClef[1] = 0;
    CGRepeatDots[0] = SCR_repDots; CGRepeatDots[1] = 0;
    CGAccent[0] = SCR_accent; CGAccent[1] = 0;
    CGTenuto[0] = SCR_tenuto; CGTenuto[1] = 0;
    CGHatA[0] = SCR_hatA; CGHatA[1] = 0;
    CGHatB[0] = SCR_hatB; CGHatB[1] = 0;
    CGPlus[0] = SCR_plus; CGPlus[1] = 0;
    CGHarmonic[0] = SCR_harm; CGHarmonic[1] = 0;

    CGPed[0] = SCR_ped; CGPed[1] = 0;
    CGPedOff[0] = SCR_pedOff; CGPedOff[1] = 0;
    CGSigna[0] = SCR_signa; CGSigna[1] = 0;
    CGCoda[0] = SCR_coda; CGCoda[1] = 0;
    CGUpBow[0] = SCR_upBow; CGUpBow[1] = 0;
    CGDownBow[0] = SCR_downBow; CGDownBow[1] = 0;
    CGRepeatSign[0] = SCR_repeat; CGRepeatSign[1] = 0;
    CGComma[0] = SCR_comma; CGComma[1] = 0;
    CGFermataA[0] = SCR_fermA; CGFermataA[1] = 0;
    CGFermataB[0] = SCR_fermB; CGFermataB[1] = 0;
    CGTurn[0] = SCR_turn; CGTurn[1] = 0;
    CGMordent[0] = SCR_mordent; CGMordent[1] = 0;
    CGReverseMordent[0] = SCR_rMord; CGReverseMordent[1] = 0;
    CGTrill[0] = SCR_trill; CGTrill[1] = 0;
    CGWiggle[0] = SCR_wiggle; CGWiggle[1] = 0;
    CGOctA[0] = SCR_octA; CGOctA[1] = 0;
    CGOctB[0] = SCR_octB; CGOctB[1] = 0;
    CGArp[0] = SCR_arp; CGArp[1] = 0;
    CGCommonTime[0] = SCR_common; CGCommonTime[1] = 0;
    CGCutTime[0] = SCR_cut; CGCutTime[1] = 0;
    CGFifteen[0] = SCR_fifteen; CGFifteen[1] = 0;

    CGFFFF[0] = SCR_ffff; CGFFFF[1] = 0;
    CGFFF[0] = SCR_fff; CGFFF[1] = 0;
    CGFF[0] = SCR_ff; CGFF[1] = 0;
    CGF[0] = SCR_f; CGF[1] = 0;
    CGMF[0] = SCR_mf; CGMF[1] = 0;
    CGMP[0] = SCR_mp; CGMP[1] = 0;
    CGP[0] = SCR_p; CGP[1] = 0;
    CGPP[0] = SCR_pp; CGPP[1] = 0;
    CGPPP[0] = SCR_ppp; CGPPP[1] = 0;
    CGPPPP[0] = SCR_pppp; CGPPPP[1] = 0;
    CGFZ[0] = SCR_fz; CGFZ[1] = 0;
    CGSF[0] = SCR_sf; CGSF[1] = 0;
    CGZ[0] = SCR_z; CGZ[1] = 0;

    CGDoubleWholeNote[0] = SCR_dWhole; CGDoubleWholeNote[1] = 0;
    CGWholeNote[0] = SCR_whole; CGWholeNote[1] = 0;
    CGHalfNote[0] = SCR_hUp; CGHalfNote[1] = 0;
    CGQuarterNote[0] = SCR_qUp; CGQuarterNote[1] = 0;
    CGEighthNote[0] = SCR_eUp; CGEighthNote[1] = 0;
    CGSixteenthNote[0] = SCR_sUp; CGSixteenthNote[1] = 0;
    CGThirtyNote[0] = SCR_tUp; CGThirtyNote[1] = 0;
    CGSixtyNote[0] = SCR_xUp; CGSixtyNote[1] = 0;
    CGHalfHead[0] = SCR_hHead; CGHalfHead[1] = 0;
    CGHalfHead2[0] = SCR_hHead2; CGHalfHead2[1] = 0;
    CGQuarterHead[0] = SCR_qHead; CGQuarterHead[1] = 0;
    CGDiamondHead[0] = SCR_dia; CGDiamondHead[1] = 0;
    CGSDiamondHead[0] = SCR_sDiaHead; CGSDiamondHead[1] = 0;
    CGODiamondHead[0] = SCR_oDiaHead; CGODiamondHead[1] = 0;
    CGEFlagDown[0] = SCR_eFlagDown; CGEFlagDown[1] = 0;
    CGEFlagUp[0] = SCR_eFlagUp; CGEFlagUp[1] = 0;
    CGSFlagDown[0] = SCR_sFlagDown; CGSFlagDown[1] = 0;
    CGSFlagUp[0] = SCR_sFlagUp; CGSFlagUp[1] = 0;
    CGExtFlagDown[0] = SCR_extFlagB; CGExtFlagDown[1] = 0;
    CGExtFlagUp[0] = SCR_extFlagA; CGExtFlagUp[1] = 0;
    CGDot[0] = SCR_dot; CGDot[1] = 0;
    CGBrackStart[0] = SCR_brLeft; CGBrackStart[1] = 0;
    CGBrackEnd[0] = SCR_brRight; CGBrackEnd[1] = 0;
     CGDoubleWholeRest[0] = SCR_dRest; CGDoubleWholeRest[1] = SCR_dRest; CGDoubleWholeRest[2] = 0;
    CGWholeRest[0] = SCR_wRest; CGWholeRest[1] = 0;
    CGHalfRest[0] = SCR_wRest; CGHalfRest[1] = 0;;
    CGQuarterRest[0] = SCR_qRest; CGQuarterRest[1] = 0;
    CGEighthRest[0] = SCR_eRest; CGEighthRest[1] = 0;
    CGSixteenthRest[0] = SCR_sRest; CGSixteenthRest[1] = 0;
    CGThirtyRest[0] = SCR_tRest; CGThirtyRest[1] = 0;
    CGSixtyRest[0] = SCR_xRest; CGSixtyRest[1] = 0;
    CG128Rest[0] = SCR_oRest; CG128Rest[1] = 0;
    CGQuarterNoteStem[0] = SCR_qHead; CGQuarterNoteStem[1] = SCR_qHead; CGQuarterNoteStem[2] = 0;
    CGHalfNoteStem[0] = SCR_hHead; CGHalfNoteStem[1] = SCR_stem; CGHalfNoteStem[2] = 0;

    CGNatLong[0] = SCR_nLong; CGNatLong[1] = 0;
    CGNatWhole[0] = SCR_nWhole; CGNatWhole[1] = 0;
    CGNatQuarterHead[0] = SCR_nQHead; CGNatQuarterHead[1] = 0;
    CGNatHalfHead[0] = SCR_nHHead; CGNatHalfHead[1] = 0;
    CGNatEFlagUp[0] = SCR_nEFlagA; CGNatEFlagUp[1] = 0;
    CGNatEFlagDown[0] = SCR_nEFlagB; CGNatEFlagDown[1] = 0;
    CGNatSFlagUp[0] = SCR_nSFlagA; CGNatSFlagUp[1] = 0;
    CGNatSFlagDown[0] = SCR_nSFlagB; CGNatSFlagDown[1] = 0;
    CGNatDot[0] = SCR_nDot; CGNatDot[1] = 0;
    CGQFlat[0] = SCR_qFlat; CGQFlat[1] = 0;
    CGTQFlat[0] = SCR_tqFlat; CGTQFlat[1] = 0;
    CGQSharp[0] = SCR_qSharp; CGQSharp[1] = 0;;
    CGTQSharp[0] = SCR_tqSharp; CGTQSharp[1] = 0;
    CGNatSharp[0] = SCR_nSharp; CGNatSharp[1] = 0;
    CGNatNatural[0] = SCR_nNat; CGNatNatural[1] = 0;
    CGNatFlat[0] = SCR_nFlat; CGNatFlat[1] = 0;
    CGNatDFlat[0] = SCR_nFlat; CGNatDFlat[1] = SCR_nFlat; CGNatDFlat[2] = 0;
    CGMartinQFlatU[0] = SCR_marFlU; CGMartinQFlatU[1] = 0;
    CGMartinQFlatD[0] = SCR_marFlD; CGMartinQFlatD[1] = 0;
    CGMartinQNatU[0] = SCR_marNatU; CGMartinQNatU[1] = 0;
    CGMartinQNatD[0] = SCR_marNatD; CGMartinQNatD[1] = 0;
    CGMartinQSharpU[0] = SCR_marShU; CGMartinQSharpU[1] = 0;
    CGMartinQSharpD[0] = SCR_marShD; CGMartinQSharpD[1] = 0;

    CGAccentDot[0] = 0; CGAccentDot[1] = 0;
    CGDotAccent[0] = 0; CGDotAccent[1] = 0;
    CGAccentTen[0] = 0; CGAccentTen[1] = 0;
    CGTenAccent[0] = 0; CGTenAccent[1] = 0;
    CGTenutoDot[0] = 0; CGTenutoDot[1] = 0;
    CGDotTenuto[0] = 0; CGDotTenuto[1] = 0;

}
- (void)newLoadPetrucciGlyphs:(NSFont *)font
{
    CGFontRef cgFont = CGFontCreateWithFontName((CFStringRef)font.fontName);
    CGTuplet0[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"ordmasculine");
    CGTuplet1[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"exclamdown");
    CGTuplet2[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"trademark");
    CGTuplet3[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"sterling");
    CGTuplet4[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"cent");
    CGTuplet5[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"infinity");
    CGTuplet6[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"section");
    CGTuplet7[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"paragraph");
    CGTuplet8[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"bullet");
    CGTuplet9[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"ordfeminine");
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
    CGTS0[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"zero");
    CGTS1[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"one");
    CGTS2[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"two");
    CGTS3[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"three");
    CGTS4[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"four");
    CGTS5[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"five");
    CGTS6[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"six");
    CGTS7[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"seven");
    CGTS8[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"eight");
    CGTS9[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"nine");
    tSArray[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"zero");
    tSArray[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"one");
    tSArray[2] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"two");
    tSArray[3] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"three");
    tSArray[4] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"four");
    tSArray[5] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"five");
    tSArray[6] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"six");
    tSArray[7] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"seven");
    tSArray[8] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"eight");
    tSArray[9] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"nine");
    //ACCIDENTALS
    CGDSharp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"guilsinglleft");
    CGSharp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"numbersign");
    masterXOffset[CGSharp[0]] = -1.0;
    CGNatural[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"n");
     masterXOffset[CGNatural[0]] = -1.0;
    CGFlat[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"b");
     masterXOffset[CGFlat[0]] = -1.0;
    CGDFlat[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"integral");
    masterXOffset[CGDFlat[0]] = -2.0;
    
    CGAccBracket[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenleft");
    CGAccBracket[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracket[2] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracket[3] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenright");
    CGAccBracket[4] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenleft");
    CGAccBracketWide[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[2] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[3] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[4] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenright");
    masterXOffset[CGAccBracket[0]] = -1.0;
    
    //CLEFS
    CGTrebleClef[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"ampersand");
    masterYOffset[CGTrebleClef[0]] = 6.0;
    
    CGAltoClef[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"B");
    masterYOffset[CGAltoClef[0]] = 12.0;
    
    CGBassClef[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"question");
    masterYOffset[CGBassClef[0]] = 18.0;
    
    CGAccent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"greater");
    CGTenuto[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"hyphen");
    masterYOffset[CGTenuto[0]] = -0.5;
    
    CGHatA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"asciicircum");
    masterYOffset[CGHatA[0]] = 2.0;
    
    CGHatB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"v");
    masterYOffset[CGHatB[0]] = 2.0;
    
    CGPlus[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"circumflex");
    CGHarmonic[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"o");
    CGPed[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"degree");
    CGPedOff[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"asterisk");
    masterYOffset[CGPedOff[0]] = -1.0;
    
    CGSigna[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"percent");
    masterYOffset[CGSigna[0]] = -8.0;
    
    CGCoda[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"fi");
    masterYOffset[CGCoda[0]] = -6.0;
    
    CGUpBow[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"lessequal");
    CGDownBow[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"greaterequal");
    CGRepeatSign[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"quoteleft");
    CGComma[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"comma");
    CGFermataA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"U");
    CGFermataB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u");
    CGTurn[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"T");
    CGMordent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"m");
    CGReverseMordent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"M");
    CGTrill[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Ydieresis");
    masterYOffset[CGTrill[0]] = 3.0;
    
    CGWiggle[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"asciitilde");
    CGOctA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"radical");
    CGOctB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"lozenge");
    CGArp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"g");
    CGCommonTime[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"c");
    CGCutTime[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"C");
    //DYNAMICS
    CGFFFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Icircumflex");
    CGFFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Idieresis");
    CGFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"florin");
    CGF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"f");
    CGMF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"F");
    CGMP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"P");
    CGP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"p");
    CGPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"pi");
    masterXOffset[CGPP[0]] = 2.0;
    CGPPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"product");
    masterXOffset[CGPPP[0]] = 2.0;
    
    CGPPPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Oslash");
    CGFZ[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Z");
    masterXOffset[CGFZ[0]] = 0.0;
    
    CGSF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"S");
    CGZ[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"z");
    masterXOffset[CGZ[0]] = 1.0;
    
    //NOTES
    CGDoubleWholeNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"W");
    masterYOffset[CGDoubleWholeNote[0]] = 3.0;
    
    CGWholeNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"w");
    CGHalfNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"h");
    CGQuarterNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"q");
    
    CGEighthNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"e");
    CGSixteenthNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"x");
    CGThirtyNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"oe");
    CGSixtyNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"oe");
    
    //HEADS
    CGHalfHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"dotaccent");
    CGQuarterHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"oe");
    CGDiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"O");
    CGSDiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"quotesinglbase");
    CGODiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"periodcentered");
    
    //UP
    CGEFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"j");
    masterXOffset[CGEFlagUp[0]] = 7.0;
    masterYOffset[CGEFlagUp[0]] = 18.0;
    
    CGSFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"r");
    masterXOffset[CGSFlagUp[0]] = 7.0;
    masterYOffset[CGSFlagUp[0]] = 18.0;
    
    CGExtFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"K");
    masterXOffset[CGExtFlagUp[0]] = 7.0;
    masterYOffset[CGExtFlagUp[0]] = -2.0;
    
    //DOWN
    CGEFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"J");
    masterYOffset[CGEFlagDown[0]] = -18.0;
    
    CGSFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"R");
    masterYOffset[CGSFlagDown[0]] = -18.0;
    
    CGExtFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Ocircumflex");
    masterXOffset[CGExtFlagDown[0]] = 0.0;
    masterYOffset[CGExtFlagDown[0]] = -17.0;
    
    CGDot[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"period");
    masterXOffset[CGDot[0]] = 0.0;
    
    CGBrackStart[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenleft");
    CGBrackEnd[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenright");
    //RESTS
    CGDoubleWholeRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"endash");
    CGDoubleWholeRest[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"endash");
    masterYOffset[CGDoubleWholeRest[0]] = 3.0;
    
    CGWholeRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"summation");
    CGHalfRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"summation");
    CGQuarterRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"OE");
    
    CGEighthRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"perthousand");
    masterYOffset[CGEighthRest[0]] = -3.0;
    
    CGSixteenthRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"approxequal");
    masterYOffset[CGSixteenthRest[0]] = 3.0;
    
    CGThirtyRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"registered");
    masterYOffset[CGThirtyRest[0]] = 3.0;
    
    CGSixtyRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Ugrave");
    masterYOffset[CGSixtyRest[0]] = 3.0;
    
    CG128Rest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Acircumflex");
    masterYOffset[CG128Rest[0]] = 3.0;
    //OTHER
    CGQuarterNoteStem[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"oe");
    CGQuarterNoteStem[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"backslash");
    CGHalfNoteStem[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"dotaccent");
    CGHalfNoteStem[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"backslash");
    //ACCENTS
    CGAccentDot[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"breve");
    masterYOffset[CGAccentDot[0]] = 2.0;
    
    CGDotAccent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"fl");
    masterYOffset[CGDotAccent[0]] = -1.0;
    
    CGTenutoDot[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"overscore");
    if (!CGTenutoDot[0]) CGTenutoDot[0] = PET_tenDot;
    masterYOffset[CGTenutoDot[0]] = 3.0;
    
    CGDotTenuto[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"less");
    masterYOffset[CGDotTenuto[0]] = -1.0;
}
- (void)newLoadBroadwayGlyphs:(NSFont *)font
{
    CGFontRef cgFont = CGFontCreateWithFontName((CFStringRef)font.fontName);
    CGTuplet0[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"ordmasculine");
    CGTuplet1[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"exclamdown");
    CGTuplet2[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"trademark");
    CGTuplet3[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"sterling");
    CGTuplet4[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"cent");
    CGTuplet5[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"infinity");
    CGTuplet6[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"section");
    CGTuplet7[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"paragraph");
    CGTuplet8[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"bullet");
    CGTuplet9[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"ordfeminine");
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
    CGTS0[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"zero");
    CGTS1[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"one");
    CGTS2[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"two");
    CGTS3[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"three");
    CGTS4[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"four");
    CGTS5[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"five");
    CGTS6[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"six");
    CGTS7[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"seven");
    CGTS8[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"eight");
    CGTS9[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"nine");
    tSArray[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"zero");
    tSArray[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"one");
    tSArray[2] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"two");
    tSArray[3] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"three");
    tSArray[4] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"four");
    tSArray[5] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"five");
    tSArray[6] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"six");
    tSArray[7] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"seven");
    tSArray[8] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"eight");
    tSArray[9] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"nine");
    //ACCIDENTALS
    CGDSharp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"guilsinglleft");
    CGSharp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"numbersign");
    masterXOffset[CGSharp[0]] = -1.0;
    CGNatural[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"n");
     masterXOffset[CGNatural[0]] = -1.0;
    CGFlat[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"b");
     masterXOffset[CGFlat[0]] = -1.0;
    CGDFlat[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"integral");
    masterXOffset[CGDFlat[0]] = -2.0;
    
    CGAccBracket[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenleft");
    CGAccBracket[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracket[2] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracket[3] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenright");
    CGAccBracket[4] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenleft");
    CGAccBracketWide[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[2] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[3] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[4] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenright");
    masterXOffset[CGAccBracket[0]] = -1.0;
    masterYOffset[CGAccBracket[0]] = 3.0;
    
    //CLEFS
    CGTrebleClef[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"ampersand");
    masterYOffset[CGTrebleClef[0]] = 6.0;
    
    CGAltoClef[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"B");
    masterYOffset[CGAltoClef[0]] = 12.0;
    
    CGBassClef[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"question");
    masterYOffset[CGBassClef[0]] = 18.0;
    
    CGAccent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"greater");
    CGTenuto[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"hyphen");
    masterYOffset[CGTenuto[0]] = -0.5;
    
    CGHatA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"asciicircum");
    masterYOffset[CGHatA[0]] = 2.0;
    
    CGHatB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"v");
    masterYOffset[CGHatB[0]] = 2.0;
    
    CGPlus[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"circumflex");
    CGHarmonic[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"o");
    CGPed[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"degree");
    CGPedOff[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"asterisk");
    masterYOffset[CGPedOff[0]] = -1.0;
    
    CGSigna[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"percent");
    masterYOffset[CGSigna[0]] = -8.0;
    
    CGCoda[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"fi");
    masterYOffset[CGCoda[0]] = -6.0;
    
    CGUpBow[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"lessequal");
    CGDownBow[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"greaterequal");
    CGRepeatSign[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"quoteleft");
    CGComma[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"comma");
    CGFermataA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"U");
    CGFermataB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u");
    CGTurn[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"T");
    CGMordent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"m");
    CGReverseMordent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"M");
    CGTrill[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Ydieresis");
    masterYOffset[CGTrill[0]] = 3.0;
    
    CGWiggle[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"asciitilde");
    CGOctA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"radical");
    CGOctB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"lozenge");
    CGArp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"g");
    CGCommonTime[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"c");
    CGCutTime[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"C");
    //DYNAMICS
    CGFFFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Icircumflex");
    CGFFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Idieresis");
    CGFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"florin");
    CGF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"f");
    CGMF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"F");
    CGMP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"P");
    CGP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"p");
    CGPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"pi");
    masterXOffset[CGPP[0]] = 2.0;
    CGPPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"product");
    masterXOffset[CGPPP[0]] = 2.0;
    
    CGPPPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Oslash");
    CGFZ[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Z");
    masterXOffset[CGFZ[0]] = 0.0;
    
    CGSF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"S");
    CGZ[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"z");
    masterXOffset[CGZ[0]] = 1.0;
    
    //NOTES
    CGDoubleWholeNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"W");
    masterYOffset[CGDoubleWholeNote[0]] = 3.0;
    
    CGWholeNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"w");
    CGHalfNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"h");
    CGQuarterNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"q");
    
    CGEighthNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"e");
    CGSixteenthNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"x");
    CGThirtyNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"oe");
    CGSixtyNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"oe");
    
    //HEADS
    CGHalfHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"dotaccent");
    CGQuarterHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"oe");
    CGDiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"O");
    CGSDiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"quotesinglbase");
    CGODiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"periodcentered");
    
    //UP
    CGEFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"j");
    masterXOffset[CGEFlagUp[0]] = 7.0;
    masterYOffset[CGEFlagUp[0]] = 18.0;
    
    CGSFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"r");
    masterXOffset[CGSFlagUp[0]] = 7.0;
    masterYOffset[CGSFlagUp[0]] = 18.0;
    
    CGExtFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"K");
    masterXOffset[CGExtFlagUp[0]] = 7.0;
    masterYOffset[CGExtFlagUp[0]] = -4.0;
    
    //DOWN
    CGEFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"J");
    masterYOffset[CGEFlagDown[0]] = -18.0;
    
    CGSFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"R");
    masterYOffset[CGSFlagDown[0]] = -18.0;
    
    CGExtFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Ocircumflex");
    masterXOffset[CGExtFlagDown[0]] = 0.0;
    masterYOffset[CGExtFlagDown[0]] = 0.0;
    
    CGDot[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"period");
    masterXOffset[CGDot[0]] = 0.0;
     
    CGBrackStart[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenleft");
    masterYOffset[CGBrackStart[0]] = 3.0;
    
    CGBrackEnd[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenright");
    masterYOffset[CGBrackEnd[0]] = 3.0;
    
    //RESTS
    CGDoubleWholeRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"endash");
    CGDoubleWholeRest[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"endash");
    masterYOffset[CGDoubleWholeRest[0]] = 3.0;
    
    CGWholeRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"summation");
    CGHalfRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"summation");
    CGQuarterRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"OE");
    
    CGEighthRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"perthousand");
    masterYOffset[CGEighthRest[0]] = -3.0;
    
    CGSixteenthRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"approxequal");
    masterYOffset[CGSixteenthRest[0]] = 3.0;
    
    CGThirtyRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"registered");
    masterYOffset[CGThirtyRest[0]] = 3.0;
    
    CGSixtyRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Ugrave");
    masterYOffset[CGSixtyRest[0]] = 3.0;
    
    CG128Rest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Acircumflex");
    masterYOffset[CG128Rest[0]] = 3.0;
    //OTHER
    CGQuarterNoteStem[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"oe");
    CGQuarterNoteStem[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"backslash");
    CGHalfNoteStem[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"dotaccent");
    CGHalfNoteStem[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"backslash");
    //ACCENTS
    CGAccentDot[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"breve");
    masterYOffset[CGAccentDot[0]] = 2.0;
    
    CGDotAccent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"fl");
    masterYOffset[CGDotAccent[0]] = -1.0;
    
    CGTenutoDot[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"overscore");
    if (!CGTenutoDot[0]) CGTenutoDot[0] = 175;
    masterYOffset[CGTenutoDot[0]] = 3.0;
    
    CGDotTenuto[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"less");
    masterYOffset[CGDotTenuto[0]] = -1.0;
    
    CGAccentTen[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"acircumfelx");
    masterYOffset[CGAccentTen[0]] = 0.0;
    
    CGTenAccent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"adieresis");
    masterYOffset[CGTenAccent[0]] = 6.0;
    
}

- (void)loadScriabinNumbers
{
     tSArray[0] = SCR_0;
     tSArray[1] = SCR_1;
     tSArray[2] = SCR_2;
     tSArray[3] = SCR_3;
     tSArray[4] = SCR_4;
     tSArray[5] = SCR_5;
     tSArray[6] = SCR_6;
     tSArray[7] = SCR_7;
     tSArray[8] = SCR_8;
     tSArray[9] = SCR_9;
     tupletArray[0] = SCR_tuplet0;
     tupletArray[1] = SCR_tuplet1;
     tupletArray[2] = SCR_tuplet2;
     tupletArray[3] = SCR_tuplet3;
     tupletArray[4] = SCR_tuplet4;
     tupletArray[5] = SCR_tuplet5;
     tupletArray[6] = SCR_tuplet6;
     tupletArray[7] = SCR_tuplet7;
     tupletArray[8] = SCR_tuplet8;
     tupletArray[9] = SCR_tuplet9;
}
/*---------------------------------------*/
/*---------------------------------------*/
/*---------------------------------------*/
/*---------------------------------------*/
- (void)newLoadEngraverGlyphs:(NSFont *)font
{
    CGFontRef cgFont = CGFontCreateWithFontName((CFStringRef)font.fontName);
    CGTS0[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"zero");
    CGTS1[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"one");
    CGTS2[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"two");
    CGTS3[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"three");
    CGTS4[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"four");
    CGTS5[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"five");
    CGTS6[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"six");
    CGTS7[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"seven");
    CGTS8[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"eight");
    CGTS9[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"nine");
    tSArray[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"zero");
    tSArray[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"one");
    tSArray[2] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"two");
    tSArray[3] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"three");
    tSArray[4] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"four");
    tSArray[5] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"five");
    tSArray[6] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"six");
    tSArray[7] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"seven");
    tSArray[8] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"eight");
    tSArray[9] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"nine");
    //ACCIDENTALS
    CGDSharp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"guilsinglleft");
    CGSharp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"numbersign");
    masterXOffset[CGSharp[0]] = -2.0;
    
    CGNatural[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"n");
     masterXOffset[CGNatural[0]] = -2.0;
    CGFlat[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"b");
     masterXOffset[CGFlat[0]] = -2.0;
    CGDFlat[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"integral");
    masterXOffset[CGDFlat[0]] = -2.0;
    
    CGAccBracket[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenleft");
    CGAccBracket[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracket[2] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracket[3] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenright");
    CGAccBracket[4] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenleft");
    CGAccBracketWide[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[2] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[3] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[4] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenright");
    masterXOffset[CGAccBracket[0]] = -1.0;
    
    //CLEFS
    CGTrebleClef[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"ampersand");
    masterYOffset[CGTrebleClef[0]] = 6.0;
    
    CGAltoClef[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"B");
    masterYOffset[CGAltoClef[0]] = 12.0;
    
    CGBassClef[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"question");
    masterYOffset[CGBassClef[0]] = 18.0;
    
    CGAccent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"greater");
    CGTenuto[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"hyphen");
    masterYOffset[CGTenuto[0]] = -0.5;
    
    CGHatA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"asciicircum");
    masterYOffset[CGHatA[0]] = 2.0;
    
    CGHatB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"v");
    masterYOffset[CGHatB[0]] = 2.0;
    
    CGPlus[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"circumflex");
    CGHarmonic[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"o");
    CGPed[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"degree");
    CGPedOff[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"asterisk");
    masterYOffset[CGPedOff[0]] = -1.0;
    
    CGSigna[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"percent");
    masterYOffset[CGSigna[0]] = -8.0;
    
    CGCoda[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"fi");
    masterYOffset[CGCoda[0]] = -6.0;
    
    CGUpBow[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"lessequal");
    CGDownBow[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"greaterequal");
    CGRepeatSign[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"quoteleft");
    CGComma[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"comma");
    CGFermataA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"U");
    CGFermataB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u");
    CGTurn[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"T");
    CGMordent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"m");
    CGReverseMordent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"M");
    CGTrill[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Ydieresis");
    masterYOffset[CGTrill[0]] = 3.0;
    
    CGWiggle[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"asciitilde");
    CGOctA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"radical");
    CGOctB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"lozenge");
    CGArp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"g");
    CGCommonTime[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"c");
    CGCutTime[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"C");
    //DYNAMICS
    CGFFFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Icircumflex");
    CGFFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Idieresis");
    CGFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"florin");
    CGF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"f");
    CGMF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"F");
    CGMP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"P");
    CGP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"p");
    CGPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"pi");
    masterXOffset[CGPP[0]] = 2.0;
    CGPPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"product");
    masterXOffset[CGPPP[0]] = 2.0;
    
    CGPPPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Oslash");
    CGFZ[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Z");
    masterXOffset[CGFZ[0]] = 4.0;
    
    CGSF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"S");
    CGZ[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"z");
    masterXOffset[CGZ[0]] = 2.0;
    
    //NOTES
    CGDoubleWholeNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"W");
    masterYOffset[CGDoubleWholeNote[0]] = 3.0;
    
    CGWholeNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"w");
    CGHalfNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"h");
    CGQuarterNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"q");
    
    CGEighthNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"e");
    CGSixteenthNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"x");
    CGThirtyNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"oe");
    CGSixtyNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"oe");
    //HEADS
    CGHalfHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"dotaccent");
    CGQuarterHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"oe");
    CGDiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"O");
    CGSDiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"quotesinglbase");
    CGODiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"periodcentered");
    
    //UP
    CGEFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"j");
    masterXOffset[CGEFlagUp[0]] = 7.5;
    masterYOffset[CGEFlagUp[0]] = 18.0;
    
    CGSFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"r");
    masterXOffset[CGSFlagUp[0]] = 7.5;
    masterYOffset[CGSFlagUp[0]] = 18.0;
    
    CGExtFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"K");
    masterXOffset[CGExtFlagUp[0]] = 7.5;
    masterYOffset[CGExtFlagUp[0]] = -0.5;
    //DOWN
    CGEFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"J");
    masterYOffset[CGEFlagDown[0]] = -18.0;
    
    CGSFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"R");
    masterYOffset[CGSFlagDown[0]] = -18.0;
    
    CGExtFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Ocircumflex");
    masterXOffset[CGExtFlagDown[0]] = 0.0;
    masterYOffset[CGExtFlagDown[0]] = -1.0;
    
    CGDot[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"period");
    masterXOffset[CGDot[0]] = 2.0;
    
    CGBrackStart[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenleft");
    CGBrackEnd[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenright");
    //RESTS
    CGDoubleWholeRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"endash");
    CGDoubleWholeRest[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"endash");
    masterYOffset[CGDoubleWholeRest[0]] = 3.0;
    
    CGWholeRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"summation");
    CGHalfRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"summation");
    CGQuarterRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"OE");
    
    CGEighthRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"perthousand");
    masterYOffset[CGEighthRest[0]] = -3.0;
    
    CGSixteenthRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"approxequal");
    masterYOffset[CGSixteenthRest[0]] = 3.0;
    
    CGThirtyRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"registered");
    masterYOffset[CGThirtyRest[0]] = 3.0;
    
    CGSixtyRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Ugrave");
    masterYOffset[CGSixtyRest[0]] = 3.0;
    
    CG128Rest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Acircumflex");
    masterYOffset[CG128Rest[0]] = 3.0;
    //OTHER
    CGQuarterNoteStem[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"oe");
    CGQuarterNoteStem[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"backslash");
    CGHalfNoteStem[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"dotaccent");
    CGHalfNoteStem[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"backslash");
    //ACCENTS
    CGAccentDot[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"breve");
    masterYOffset[CGAccentDot[0]] = 2.0;
    
    CGDotAccent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"fl");
    masterYOffset[CGDotAccent[0]] = -1.0;
    
    CGAccentTen[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"ring");
    masterYOffset[CGAccentTen[0]] = 0.0;
    
    CGTenAccent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"apple");
    masterYOffset[CGTenAccent[0]] = 6.0;
    
    CGTenutoDot[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"macron");
    if (!CGTenutoDot[0]) CGTenutoDot[0] = ENG_tenDot;
    masterYOffset[CGTenutoDot[0]] = 3.0;
    
    CGDotTenuto[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"less");
    masterYOffset[CGDotTenuto[0]] = -1.0;
    
    [self loadScriabinNumbers];
}
- (void)loadInkpenNumbers
{
    NSFont *font = [NSFont fontWithName:@"Inkpen2Text" size:24.0];
    if (font) {
        CGFontRef cgFont = CGFontCreateWithFontName((CFStringRef)font.fontName);
        CGTuplet0[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"zero");
        CGTuplet1[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"one");
        CGTuplet2[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"two");
        CGTuplet3[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"three");
        CGTuplet4[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"four");
        CGTuplet5[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"five");
        CGTuplet6[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"six");
        CGTuplet7[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"seven");
        CGTuplet8[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"eight");
        CGTuplet9[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"nine");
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


- (void)newLoadInkpenGlyphs:(NSFont *)font
{
    [self loadInkpenNumbers];
    CGFontRef cgFont = CGFontCreateWithFontName((CFStringRef)font.fontName);
    CGTS0[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF030");
    CGTS1[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF031");
    CGTS2[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF032");
    CGTS3[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF033");
    CGTS4[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF034");
    CGTS5[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF035");
    CGTS6[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF036");
    CGTS7[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF037");
    CGTS8[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF038");
    CGTS9[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF039");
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
    CGDSharp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF02DC");
    CGSharp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF023");
    masterXOffset[CGSharp[0]] = -2.0;
    CGNatural[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF06E");
     masterXOffset[CGNatural[0]] = -2.0;
    CGFlat[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF062");
     masterXOffset[CGFlat[0]] = -2.0;
    CGDFlat[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0BA");
    masterXOffset[CGDFlat[0]] = -2.0;
    
    CGAccBracket[0] = SCR_brLeft;
    CGAccBracket[1] = SCR_space;
    CGAccBracket[2] = SCR_space;
    CGAccBracket[3] = SCR_brRight;
    CGAccBracket[4] = SCR_space;
    CGAccBracketWide[0] = SCR_brLeft;
    CGAccBracketWide[1] = SCR_space;
    CGAccBracketWide[2] = SCR_space;
    CGAccBracketWide[3] = SCR_space;
    CGAccBracketWide[4] = SCR_brRight;
    
    
    //CLEFS
    CGTrebleClef[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF026");
    masterYOffset[CGTrebleClef[0]] = 6.0;
    
    CGAltoClef[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF042");
    masterYOffset[CGAltoClef[0]] = 12.0;
    
    CGBassClef[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF03F");
    masterYOffset[CGBassClef[0]] = 18.0;
    
    CGAccent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF03E");
    CGTenuto[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF02D");
    
    CGHatA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF05E");
    
    CGHatB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF076");
    
    CGPlus[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF02B");
    
    CGHarmonic[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF06F");;
    
    CGPed[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0A1");
    CGPedOff[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF02A");
    
    CGSigna[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF025");
    
    CGCoda[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0DE");
    masterYOffset[CGCoda[0]] = -6.0;
    
    CGUpBow[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0B2");
    CGDownBow[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0B3");
    
    CGRepeatSign[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"quoteleft");
    
    CGComma[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF02C");
    CGFermataA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF055");
    CGFermataB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF075");
    CGTurn[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF054");
    CGMordent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF06D");
    CGReverseMordent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF04D");
    CGTrill[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0D9");
    CGWiggle[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF07E");
    
    CGOctA[0] = SCR_octA;
    CGOctB[0] = SCR_octB;
    CGArp[0] = SCR_arp;
    
    CGCommonTime[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF063");
    CGCutTime[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF043");
    //NOTES
    CGDoubleWholeNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0DD");
    CGWholeNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF077");
    CGHalfNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF068");
    CGQuarterNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF071");
    CGEighthNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF065");
    CGSixteenthNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF078");
    CGThirtyNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF078");
    CGSixtyNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF078");
    
    //HEADS
    CGHalfHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0FA");
    CGQuarterHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0CF");
    CGDiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF04F");
    CGSDiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0E2");
    CGODiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF04F");
    
    //UP
    CGEFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF06A");
    masterXOffset[CGEFlagUp[0]] = 7.0;
    masterYOffset[CGEFlagUp[0]] = 18.0;
    
    CGSFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF072");
    masterXOffset[CGSFlagUp[0]] = 7.0;
    masterYOffset[CGSFlagUp[0]] = 18.0;
    
    CGExtFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF04B");
    masterXOffset[CGExtFlagUp[0]] = 7.0;
    masterYOffset[CGExtFlagUp[0]] = 0.0;
    
    //DOWN
    CGEFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF04A");
    masterYOffset[CGEFlagDown[0]] = -18.0;
    
    CGSFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF052");
    masterYOffset[CGSFlagDown[0]] = -18.0;
    
    CGExtFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0EF");
    masterXOffset[CGExtFlagDown[0]] = 0.0;
    masterYOffset[CGExtFlagDown[0]] = -2.0;
    
    CGDot[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF02E");
    
    CGBrackStart[0] = SCR_brLeft;
    CGBrackEnd[0] = SCR_brRight;
    //RESTS
    CGDoubleWholeRest[0] = SCR_dRest;
    CGDoubleWholeRest[1] = SCR_dRest;
    CGWholeRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0B7");
    CGHalfRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0B7");
    CGQuarterRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0CE");
    
    CGEighthRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0E4");
    masterYOffset[CGEighthRest[0]] = -3.0;
    
    CGSixteenthRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0C5");
    masterYOffset[CGSixteenthRest[0]] = 3.0;
    
    CGThirtyRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0A8");
    masterYOffset[CGThirtyRest[0]] = 3.0;
    
    CGSixtyRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0F4");
    masterYOffset[CGSixtyRest[0]] = 3.0;
    
    CG128Rest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0E5");
    masterYOffset[CG128Rest[0]] = 3.0;
    //OTHER
    CGQuarterNoteStem[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF071");
    CGQuarterNoteStem[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF020");
    CGHalfNoteStem[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF068");
    CGHalfNoteStem[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF020");
    //ACCENTS
    
}

- (void)newLoadJazzGlyphs:(NSFont *)font
{
    CGFontRef cgFont = CGFontCreateWithFontName((CFStringRef)font.fontName);
    CGTuplet0[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"ordmasculine");
    CGTuplet1[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"exclamdown");
    CGTuplet2[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"trademark");
    CGTuplet3[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"sterling");
    CGTuplet4[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"cent");
    CGTuplet5[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"infinity");
    CGTuplet6[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"section");
    CGTuplet7[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"paragraph");
    CGTuplet8[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"bullet");
    CGTuplet9[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"ordfeminine");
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
    CGTS0[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"zero");
    CGTS1[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"one");
    CGTS2[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"two");
    CGTS3[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"three");
    CGTS4[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"four");
    CGTS5[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"five");
    CGTS6[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"six");
    CGTS7[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"seven");
    CGTS8[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"eight");
    CGTS9[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"nine");
    tSArray[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"zero");
    tSArray[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"one");
    tSArray[2] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"two");
    tSArray[3] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"three");
    tSArray[4] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"four");
    tSArray[5] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"five");
    tSArray[6] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"six");
    tSArray[7] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"seven");
    tSArray[8] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"eight");
    tSArray[9] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"nine");
    //ACCIDENTALS
    CGDSharp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"guilsinglleft");
    CGSharp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"numbersign");
    masterXOffset[CGSharp[0]] = -1.0;
    CGNatural[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"n");
     masterXOffset[CGNatural[0]] = -1.0;
    CGFlat[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"b");
     masterXOffset[CGFlat[0]] = -1.0;
    CGDFlat[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"integral");
    masterXOffset[CGDFlat[0]] = -1.0;
    
    CGAccBracket[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenleft");
    CGAccBracket[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracket[2] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracket[3] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenright");
    CGAccBracket[4] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenleft");
    CGAccBracketWide[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[2] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[3] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[4] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenright");
    masterXOffset[CGAccBracket[0]] = -1.0;
    
    //CLEFS
    CGTrebleClef[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"ampersand");
    masterYOffset[CGTrebleClef[0]] = 6.0;
    
    CGAltoClef[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"B");
    masterYOffset[CGAltoClef[0]] = 12.0;

    CGBassClef[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"question");
    masterYOffset[CGBassClef[0]] = 18.0;
    
    CGAccent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"greater");
    CGTenuto[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"hyphen");
    masterYOffset[CGTenuto[0]] = -0.5;
    
    CGHatA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"asciicircum");
    masterYOffset[CGHatA[0]] = 2.0;
    
    CGHatB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"v");
    masterYOffset[CGHatB[0]] = 2.0;
    
    CGPlus[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"plus");
    masterYOffset[CGPlus[0]] = -3.0;
    
    CGHarmonic[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"o");
    masterYOffset[CGHarmonic[0]] = -3.0;
    
    CGPed[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"degree");
    CGPedOff[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"asterisk");
    masterYOffset[CGPedOff[0]] = -1.0;
    
    CGSigna[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"percent");
    masterYOffset[CGSigna[0]] = -8.0;
    
    CGCoda[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"fi");
    masterYOffset[CGCoda[0]] = -6.0;
    
    CGUpBow[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"v");
    CGDownBow[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"greaterequal");
    CGRepeatSign[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"quoteleft");
    CGComma[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"comma");
    CGFermataA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"U");
    CGFermataB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u");
    CGTurn[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"T");
    CGMordent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"asciitilde");
    CGReverseMordent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"M");
    CGTrill[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Ydieresis");
    masterYOffset[CGTrill[0]] = 3.0;
    
    CGWiggle[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"asciitilde");
    CGOctA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"radical");
    CGOctB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"lozenge");
    CGArp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"g");
    CGCommonTime[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"c");
    CGCutTime[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"C");
    //DYNAMICS
    CGFFFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Icircumflex");
    CGFFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Idieresis");
    CGFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"florin");
    CGF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"f");
    CGMF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"F");
    CGMP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"P");
    CGP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"p");
    CGPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"pi");
    masterXOffset[CGPP[0]] = 2.0;
    CGPPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"product");
    masterXOffset[CGPPP[0]] = 2.0;
    
    CGPPPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Oslash");
    CGFZ[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Z");
    masterXOffset[CGFZ[0]] = 0.0;
    
    CGSF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"S");
    CGZ[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"z");
    masterXOffset[CGZ[0]] = 1.0;
    
    //NOTES
    CGDoubleWholeNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"W");
    masterYOffset[CGDoubleWholeNote[0]] = 3.0;
    
    CGWholeNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"w");
    CGHalfNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"h");
    CGQuarterNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"q");
    
    CGEighthNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"e");
    CGSixteenthNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"x");
    CGThirtyNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"oe");
    CGSixtyNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"oe");
    
    //HEADS
    CGHalfHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"dotaccent");
    CGQuarterHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"oe");
    CGDiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"yen");
//    CGSDiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"quotesinglbase");
   CGODiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"periodcentered");
    
    //UP
    CGEFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"j");
    masterXOffset[CGEFlagUp[0]] = 7.0;
    masterYOffset[CGEFlagUp[0]] = 18.0;
    
    CGSFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"r");
    masterXOffset[CGSFlagUp[0]] = 7.0;
    masterYOffset[CGSFlagUp[0]] = 18.0;
    
    CGExtFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"K");
    masterXOffset[CGExtFlagUp[0]] = 7.0;
    masterYOffset[CGExtFlagUp[0]] = -3.0;
    
    //DOWN
    CGEFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"J");
    masterYOffset[CGEFlagDown[0]] = -18.0;
    
    CGSFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"R");
    masterYOffset[CGSFlagDown[0]] = -18.0;
    
    CGExtFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Ocircumflex");
    masterXOffset[CGExtFlagDown[0]] = 0.0;
    masterYOffset[CGExtFlagDown[0]] = 0.0;
    
    CGDot[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"period");
    masterXOffset[CGDot[0]] = 0.0;
    
    CGBrackStart[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenleft");
    CGBrackEnd[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenright");
    //RESTS
    CGDoubleWholeRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"quotedblbase");
    CGDoubleWholeRest[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"quotedblbase");
    
    CGWholeRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"summation");
    CGHalfRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"summation");
    CGQuarterRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"OE");
    
    CGEighthRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"perthousand");
    masterYOffset[CGEighthRest[0]] = -3.0;
    
    CGSixteenthRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"approxequal");
    masterYOffset[CGSixteenthRest[0]] = 3.0;
    
    CGThirtyRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"registered");
    masterYOffset[CGThirtyRest[0]] = 3.0;
    
    CGSixtyRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Ugrave");
    masterYOffset[CGSixtyRest[0]] = 3.0;
    
    CG128Rest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Acircumflex");
    masterYOffset[CG128Rest[0]] = 3.0;
    //OTHER
    CGQuarterNoteStem[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"oe");
    CGQuarterNoteStem[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"backslash");
    CGHalfNoteStem[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"dotaccent");
    CGHalfNoteStem[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"backslash");
    //ACCENTS
    CGAccentDot[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"breve");
    masterYOffset[CGAccentDot[0]] = 2.0;
    CGDotAccent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"fl");
    masterYOffset[CGDotAccent[0]] = -1.0;
    
    CGTenutoDot[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"quotesingle");
    CGDotTenuto[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"less");

}
- (void)newLoadMaestroGlyphs:(NSFont *)font
{
    CGFontRef cgFont = CGFontCreateWithFontName((CFStringRef)font.fontName);
    CGTuplet0[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"ordmasculine");
    CGTuplet1[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"exclamdown");
    CGTuplet2[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"trademark");
    CGTuplet3[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"sterling");
    CGTuplet4[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"cent");
    CGTuplet5[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"infinity");
    CGTuplet6[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"section");
    CGTuplet7[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"paragraph");
    CGTuplet8[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"bullet");
    CGTuplet9[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"ordfeminine");
     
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
    CGTS0[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"zero");
    CGTS1[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"one");
    CGTS2[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"two");
    CGTS3[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"three");
    CGTS4[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"four");
    CGTS5[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"five");
    CGTS6[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"six");
    CGTS7[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"seven");
    CGTS8[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"eight");
    CGTS9[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"nine");
    tSArray[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"zero");
    tSArray[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"one");
    tSArray[2] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"two");
    tSArray[3] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"three");
    tSArray[4] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"four");
    tSArray[5] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"five");
    tSArray[6] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"six");
    tSArray[7] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"seven");
    tSArray[8] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"eight");
    tSArray[9] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"nine");
    //ACCIDENTALS
    CGDSharp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"guilsinglleft");
    CGSharp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"numbersign");
    masterXOffset[CGSharp[0]] = -1.0;
    
    CGNatural[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"n");
    CGFlat[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"b");
    CGDFlat[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"integral");
    masterXOffset[CGDFlat[0]] = -2.0;
    
    CGAccBracket[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenleft");
    CGAccBracket[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracket[2] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracket[3] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenright");
    CGAccBracket[4] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenleft");
    CGAccBracketWide[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[2] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[3] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[4] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenright");

    CGTrebleClef[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"ampersand");
    masterYOffset[CGTrebleClef[0]] = 6.0;
    
    CGAltoClef[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"B");
    masterYOffset[CGAltoClef[0]] = 12.0;
    
    CGBassClef[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"question");
    masterYOffset[CGBassClef[0]] = 18.0;
    
    CGAccent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"greater");
    CGTenuto[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"hyphen");
    masterYOffset[CGTenuto[0]] = -0.5;
    
    CGHatA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"asciicircum");
    masterYOffset[CGHatA[0]] = 2.0;
    
    CGHatB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"v");
    masterYOffset[CGHatB[0]] = 2.0;
    
    CGPlus[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"circumflex");
    CGHarmonic[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"L");
    CGPed[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"degree");
    CGPedOff[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"asterisk");
    masterYOffset[CGPedOff[0]] = -1.0;
    
    CGSigna[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"percent");
    masterYOffset[CGSigna[0]] = -8.0;
    
    CGCoda[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"fi");
    masterYOffset[CGCoda[0]] = -6.0;
    
    CGUpBow[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"lessequal");
    CGDownBow[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"greaterequal");
    CGRepeatSign[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"quoteleft");
    CGComma[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"comma");
    CGFermataA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"U");
    CGFermataB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u");
    CGTurn[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"T");
    CGMordent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"m");
    CGReverseMordent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"M");
    CGTrill[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Ydieresis");
    masterYOffset[CGTrill[0]] = 3.0;
    
    CGWiggle[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"asciitilde");
    CGOctA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"radical");
    CGOctB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"lozenge");
    CGArp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"g");
    CGCommonTime[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"c");
    CGCutTime[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"C");
    CGFFFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Icircumflex");
    CGFFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Idieresis");
    CGFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"florin");
    CGF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"f");
    CGMF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"F");
    CGMP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"P");
    CGP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"p");
    CGPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"pi");
    masterXOffset[CGPP[0]] = 2.0;
    CGPPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"product");
    masterXOffset[CGPPP[0]] = 2.0;
    
    CGPPPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Oslash");
    CGFZ[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Z");
    CGSF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"S");
    CGZ[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"z");
    CGDoubleWholeNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"W");
    masterYOffset[CGDoubleWholeNote[0]] = 3.0;
    
    CGWholeNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"w");
    CGHalfNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"h");
    CGQuarterNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"q");
    //    masterYOffset[CGQuarterNote[0]] = -7.0;
    
    CGEighthNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"e");
    CGSixteenthNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"x");
    CGThirtyNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"oe");
    CGSixtyNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"oe");
    CGHalfHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"dotaccent");
    
    CGQuarterHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"oe");
    CGDiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"O");
    CGSDiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"quotesinglbase");
    CGODiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"periodcentered");
    
    CGEFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"J");
    masterYOffset[CGEFlagDown[0]] = -18.0;
    
    CGEFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"j");
    masterXOffset[CGEFlagUp[0]] = 6.5;
    masterYOffset[CGEFlagUp[0]] = 18.0;
    
    CGSFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"R");
    masterYOffset[CGSFlagDown[0]] = -18.0;
    
    CGSFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"r");
    masterXOffset[CGSFlagUp[0]] = 6.5;
    masterYOffset[CGSFlagUp[0]] = 18.0;
    
    CGExtFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"igrave");
    masterXOffset[CGExtFlagDown[0]] = 0.0;
    masterYOffset[CGExtFlagDown[0]] = 2.0;
    
    CGExtFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"edieresis");
    masterXOffset[CGExtFlagUp[0]] = 6.5;
    masterYOffset[CGExtFlagUp[0]] = -2.5;
    
    CGDot[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"period");
    masterXOffset[CGDot[0]] = -1.0;
    
    CGBrackStart[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenleft");
    CGBrackEnd[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenright");
    CGDoubleWholeRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"endash");
    CGDoubleWholeRest[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"endash");
    masterYOffset[CGDoubleWholeRest[0]] = 3.0;
    
    CGWholeRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"summation");
    CGHalfRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"summation");
    CGQuarterRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"OE");
    
    CGEighthRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"perthousand");
    masterYOffset[CGEighthRest[0]] = -3.0;
    
    CGSixteenthRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"approxequal");
    masterYOffset[CGSixteenthRest[0]] = 3.0;
    
    CGThirtyRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"registered");
    masterYOffset[CGThirtyRest[0]] = 3.0;
    
    CGSixtyRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Ugrave");
    masterYOffset[CGSixtyRest[0]] = 3.0;
    
    CG128Rest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Acircumflex");
    masterYOffset[CG128Rest[0]] = 3.0;
    
    CGQuarterNoteStem[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"oe");
    CGQuarterNoteStem[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"backslash");
    CGHalfNoteStem[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"dotaccent");
    CGHalfNoteStem[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"backslash");
    CGAccentDot[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"breve");
    masterYOffset[CGAccentDot[0]] = 2.0;
    
    CGDotAccent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"fl");
    masterYOffset[CGDotAccent[0]] = -3.0;
    
    CGAccentTen[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"adieresis");
    masterYOffset[CGAccentTen[0]] = 0.0;
    
    CGTenAccent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"acircumflex");
    masterYOffset[CGTenAccent[0]] = 0.0;
    
    CGTenutoDot[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"macron");
    masterYOffset[CGDotTenuto[0]] = 2.0;
    
    CGDotTenuto[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"less");
    masterYOffset[CGDotTenuto[0]] = -1.0;
}

- (void)newLoadMaestroWideGlyphs:(NSFont *)font
{
    CGFontRef cgFont = CGFontCreateWithFontName((CFStringRef)font.fontName);
    CGTuplet0[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"ordmasculine");
    CGTuplet1[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"exclamdown");
    CGTuplet2[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"trademark");
    CGTuplet3[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"sterling");
    CGTuplet4[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"cent");
    CGTuplet5[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"infinity");
    CGTuplet6[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"section");
    CGTuplet7[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"paragraph");
    CGTuplet8[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"bullet");
    CGTuplet9[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"ordfeminine");
     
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
    CGTS0[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"zero");
    CGTS1[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"one");
    CGTS2[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"two");
    CGTS3[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"three");
    CGTS4[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"four");
    CGTS5[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"five");
    CGTS6[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"six");
    CGTS7[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"seven");
    CGTS8[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"eight");
    CGTS9[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"nine");
    tSArray[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"zero");
    tSArray[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"one");
    tSArray[2] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"two");
    tSArray[3] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"three");
    tSArray[4] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"four");
    tSArray[5] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"five");
    tSArray[6] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"six");
    tSArray[7] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"seven");
    tSArray[8] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"eight");
    tSArray[9] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"nine");
    //ACCIDENTALS
    CGDSharp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"guilsinglleft");
    CGSharp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"numbersign");
    masterXOffset[CGSharp[0]] = -1.0;
    
    CGNatural[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"n");
    CGFlat[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"b");
    CGDFlat[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"integral");
    masterXOffset[CGDFlat[0]] = -2.0;
    
    CGAccBracket[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenleft");
    CGAccBracket[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracket[2] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracket[3] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenright");
    CGAccBracket[4] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenleft");
    CGAccBracketWide[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[2] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[3] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[4] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenright");
    masterYOffset[CGAccBracket[0]] = 3.0;
    
    
    CGTrebleClef[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"ampersand");
    masterYOffset[CGTrebleClef[0]] = 6.0;
    
    CGAltoClef[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"B");
    masterYOffset[CGAltoClef[0]] = 12.0;
    
    CGBassClef[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"question");
    masterYOffset[CGBassClef[0]] = 18.0;
    
    CGAccent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"greater");
    CGTenuto[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"hyphen");
    masterYOffset[CGTenuto[0]] = -0.5;
    
    CGHatA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"asciicircum");
    masterYOffset[CGHatA[0]] = 2.0;
    
    CGHatB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"v");
    masterYOffset[CGHatB[0]] = 2.0;
    
    CGPlus[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"circumflex");
    CGHarmonic[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"L");
    CGPed[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"degree");
    CGPedOff[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"asterisk");
    masterYOffset[CGPedOff[0]] = -1.0;
    
    CGSigna[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"percent");
    masterYOffset[CGSigna[0]] = -8.0;
    
    CGCoda[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"fi");
    masterYOffset[CGCoda[0]] = -6.0;
    
    CGUpBow[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"lessequal");
    CGDownBow[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"greaterequal");
    CGRepeatSign[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"quoteleft");
    CGComma[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"comma");
    CGFermataA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"U");
    CGFermataB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u");
    CGTurn[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"T");
    CGMordent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"m");
    CGReverseMordent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"M");
    CGTrill[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Ydieresis");
    masterYOffset[CGTrill[0]] = 3.0;
    
    CGWiggle[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"asciitilde");
    CGOctA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"radical");
    CGOctB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"lozenge");
    CGArp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"g");
    CGCommonTime[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"c");
    CGCutTime[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"C");
    CGFFFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Icircumflex");
    CGFFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Idieresis");
    CGFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"florin");
    CGF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"f");
    CGMF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"F");
    CGMP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"P");
    CGP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"p");
    CGPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"pi");
    masterXOffset[CGPP[0]] = 2.0;
    CGPPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"product");
    masterXOffset[CGPPP[0]] = 2.0;
    
    CGPPPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Oslash");
    CGFZ[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Z");
    CGSF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"S");
    CGZ[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"z");
    CGDoubleWholeNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"W");
    masterYOffset[CGDoubleWholeNote[0]] = 3.0;
    
    CGWholeNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"w");
    CGHalfNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"h");
    CGQuarterNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"q");

    CGEighthNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"e");
    CGSixteenthNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"x");
    CGThirtyNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"oe");
    CGSixtyNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"oe");
    CGHalfHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"dotaccent");
    
    CGQuarterHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"oe");
    CGDiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"O");
    CGSDiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"quotesinglbase");
    CGODiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"periodcentered");
    
    CGEFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"J");
    masterYOffset[CGEFlagDown[0]] = -18.0;
    
    CGEFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"j");
    masterXOffset[CGEFlagUp[0]] = 6.5;
    masterYOffset[CGEFlagUp[0]] = 18.0;
    
    CGSFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"R");
    masterYOffset[CGSFlagDown[0]] = -18.0;
    
    CGSFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"r");
    masterXOffset[CGSFlagUp[0]] = 6.5;
    masterYOffset[CGSFlagUp[0]] = 18.0;
    
    CGExtFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"igrave");
    masterXOffset[CGExtFlagDown[0]] = 0.0;
    masterYOffset[CGExtFlagDown[0]] = 2.0;
    
    CGExtFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"edieresis");
    masterXOffset[CGExtFlagUp[0]] = 6.5;
    masterYOffset[CGExtFlagUp[0]] = -2.5;
    
    CGDot[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"period");
    masterXOffset[CGDot[0]] = -1.0;
    
    CGBrackStart[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenleft");
    masterYOffset[CGBrackStart[0]] = 3.0;
    
    CGBrackEnd[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenright");
    masterYOffset[CGBrackEnd[0]] = 3.0;

    CGDoubleWholeRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"endash");
    CGDoubleWholeRest[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"endash");
    masterYOffset[CGDoubleWholeRest[0]] = 3.0;
    
    CGWholeRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"summation");
    CGHalfRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"summation");
    CGQuarterRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"OE");
    
    CGEighthRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"perthousand");
    masterYOffset[CGEighthRest[0]] = -3.0;
    
    CGSixteenthRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"approxequal");
    masterYOffset[CGSixteenthRest[0]] = 3.0;
    
    CGThirtyRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"registered");
    masterYOffset[CGThirtyRest[0]] = 3.0;
    
    CGSixtyRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Ugrave");
    masterYOffset[CGSixtyRest[0]] = 3.0;
    
    CG128Rest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Acircumflex");
    masterYOffset[CG128Rest[0]] = 3.0;
    
    
    CGQuarterNoteStem[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"oe");
    CGQuarterNoteStem[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"backslash");
    CGHalfNoteStem[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"dotaccent");
    CGHalfNoteStem[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"backslash");

    CGAccentDot[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"breve");
    masterYOffset[CGAccentDot[0]] = 2.0;
    
    CGDotAccent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"fl");
    masterYOffset[CGDotAccent[0]] = -3.0;
    
    CGAccentTen[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"adieresis");
    masterYOffset[CGAccentTen[0]] = 0.0;
    
    CGTenAccent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"acircumflex");
    masterYOffset[CGTenAccent[0]] = 0.0;
    
    CGTenutoDot[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"macron");
    masterYOffset[CGTenutoDot[0]] = 2.0;
    
    CGDotTenuto[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"less");
    masterYOffset[CGDotTenuto[0]] = -1.0;
}

- (void)loadOpusNumbers
{
    NSFont *font = [NSFont fontWithName:@"OpusText" size:24.0];
    if (font) {
        CGFontRef cgFont = CGFontCreateWithFontName((CFStringRef)font.fontName);
        CGTuplet0[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"zero");
        CGTuplet1[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"one");
        CGTuplet2[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"two");
        CGTuplet3[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"three");
        CGTuplet4[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"four");
        CGTuplet5[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"five");
        CGTuplet6[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"six");
        CGTuplet7[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"seven");
        CGTuplet8[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"eight");
        CGTuplet9[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"nine");
    }
    else {
        CGTuplet0[0] = OPUS_tuplet0;
        CGTuplet1[0] = OPUS_tuplet1;
        CGTuplet2[0] = OPUS_tuplet2;
        CGTuplet3[0] = OPUS_tuplet3;
        CGTuplet4[0] = OPUS_tuplet4;
        CGTuplet5[0] = OPUS_tuplet5;
        CGTuplet6[0] = OPUS_tuplet6;
        CGTuplet7[0] = OPUS_tuplet7;
        CGTuplet8[0] = OPUS_tuplet8;
        CGTuplet9[0] = OPUS_tuplet9;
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


- (void)newLoadOpusGlyphs:(NSFont *)font
{
    [self loadOpusNumbers];
    CGFontRef cgFont = CGFontCreateWithFontName((CFStringRef)font.fontName);
    CGTS0[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF030");
    CGTS1[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF031");
    CGTS2[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF032");
    CGTS3[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF033");
    CGTS4[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF034");
    CGTS5[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF035");
    CGTS6[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF036");
    CGTS7[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF037");
    CGTS8[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF038");
    CGTS9[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF039");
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
    CGDSharp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF02DC");
    CGSharp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF023");
    masterXOffset[CGSharp[0]] = -1.0;
    CGNatural[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF06E");
     masterXOffset[CGNatural[0]] = -1.0;
    CGFlat[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF062");
     masterXOffset[CGFlat[0]] = -1.0;
    CGDFlat[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0BA");
    masterXOffset[CGDFlat[0]] = -1.0;
    
    CGAccBracket[0] = SCR_brLeft;
    CGAccBracket[1] = SCR_space;
    CGAccBracket[2] = SCR_space;
    CGAccBracket[3] = SCR_brRight;
    CGAccBracket[4] = SCR_space;
    CGAccBracketWide[0] = SCR_brLeft;
    CGAccBracketWide[1] = SCR_space;
    CGAccBracketWide[2] = SCR_space;
    CGAccBracketWide[3] = SCR_space;
    CGAccBracketWide[4] = SCR_brRight;

    
    //CLEFS
    CGTrebleClef[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF026");
    masterYOffset[CGTrebleClef[0]] = 6.0;
    
    CGAltoClef[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF042");
    masterYOffset[CGAltoClef[0]] = 12.0;
    
    CGBassClef[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF03F");
    masterYOffset[CGBassClef[0]] = 18.0;
    
    CGAccent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF03E");
    CGTenuto[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF02D");
    
    CGHatA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF05E");
    
    CGHatB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF076");
    
    CGPlus[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF02B");
    
    CGHarmonic[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF06F");;
    
    CGPed[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0A1");
    CGPedOff[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF02A");
    
    CGSigna[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF025");
    
    CGCoda[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0DE");
    masterYOffset[CGCoda[0]] = -6.0;
    
    CGUpBow[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0B2");
    CGDownBow[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0B3");
    
    CGRepeatSign[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"quoteleft");
    
    CGComma[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF02C");
    CGFermataA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF055");
    CGFermataB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF075");
    CGTurn[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF054");
    CGMordent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF06D");
    CGReverseMordent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF04D");
    CGTrill[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0D9");
    CGWiggle[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF07E");
    
    CGOctA[0] = SCR_octA;
    CGOctB[0] = SCR_octB;
    CGArp[0] = SCR_arp;

    CGCommonTime[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF063");
    CGCutTime[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF043");
    //DYNAMICS
    CGFFFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF020");
    CGFFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF020");
    CGFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF020");
    CGF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF020");
    CGMF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF020");
    CGMP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF020");
    CGP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF020");
    CGPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF020");
    CGPPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF020");
    CGPPPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF020");
    CGFZ[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF020");
    CGSF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF020");
    CGZ[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF020");
    
    //NOTES
    CGDoubleWholeNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0DD");
    CGWholeNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF077");
    CGHalfNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF068");
    CGQuarterNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF071");
    CGEighthNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF065");
    CGSixteenthNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF078");
    CGThirtyNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF078");
    CGSixtyNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF078");
    
    //HEADS
    CGHalfHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0FA");
    CGQuarterHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0CF");
    CGDiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF04F");
    CGSDiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0E2");
    CGODiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF04F");
    
    //UP
    CGEFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF06A");
    masterXOffset[CGEFlagUp[0]] = 7.0;
    masterYOffset[CGEFlagUp[0]] = 18.0;
    
    CGSFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF072");
    masterXOffset[CGSFlagUp[0]] = 7.0;
    masterYOffset[CGSFlagUp[0]] = 18.0;
    
    CGExtFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF04B");
    masterXOffset[CGExtFlagUp[0]] = 7.0;
    masterYOffset[CGExtFlagUp[0]] = 0.0;
    
    //DOWN
    CGEFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF04A");
    masterYOffset[CGEFlagDown[0]] = -18.0;
    
    CGSFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF052");
    masterYOffset[CGSFlagDown[0]] = -18.0;
    
    CGExtFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0EF");
    masterXOffset[CGExtFlagDown[0]] = 0.0;
    masterYOffset[CGExtFlagDown[0]] = -2.0;
    
    CGDot[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF02E");
    
    CGBrackStart[0] = SCR_brLeft;
    CGBrackEnd[0] = SCR_brRight;
    //RESTS
    CGDoubleWholeRest[0] = SCR_dRest;
    CGDoubleWholeRest[1] = SCR_dRest;
    CGWholeRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0B7");
    CGHalfRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0B7");
    CGQuarterRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0CE");
    
    CGEighthRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0E4");
    masterYOffset[CGEighthRest[0]] = -3.0;
    
    CGSixteenthRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0C5");
    masterYOffset[CGSixteenthRest[0]] = 3.0;
    
    CGThirtyRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0A8");
    masterYOffset[CGThirtyRest[0]] = 3.0;
    
    CGSixtyRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0F4");
    masterYOffset[CGSixtyRest[0]] = 3.0;
    
    CG128Rest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF0E5");
    masterYOffset[CG128Rest[0]] = 3.0;
    //OTHER
    CGQuarterNoteStem[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF071");
    CGQuarterNoteStem[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF020");
    CGHalfNoteStem[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF068");
    CGHalfNoteStem[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uniF020");
    //ACCENTS
    
}
- (void)newLoadSonataGlyphs:(NSFont *)font
{
    CGFontRef cgFont = CGFontCreateWithFontName((CFStringRef)font.fontName);
    CGTuplet0[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"italiczero");
    CGTuplet1[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"italicone");
    CGTuplet2[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"italictwo");
    CGTuplet3[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"italicthree");
    CGTuplet4[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"italicfour");
    CGTuplet5[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"italicfive");
    CGTuplet6[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"italicsix");
    CGTuplet7[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"italicseven");
    CGTuplet8[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"italiceight");
    CGTuplet9[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"italicnine");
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
    CGTS0[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"zero");
    CGTS1[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"one");
    CGTS2[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"two");
    CGTS3[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"three");
    CGTS4[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"four");
    CGTS5[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"five");
    CGTS6[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"six");
    CGTS7[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"seven");
    CGTS8[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"eight");
    CGTS9[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"nine");
    tSArray[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"zero");
    tSArray[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"one");
    tSArray[2] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"two");
    tSArray[3] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"three");
    tSArray[4] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"four");
    tSArray[5] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"five");
    tSArray[6] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"six");
    tSArray[7] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"seven");
    tSArray[8] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"eight");
    tSArray[9] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"nine");
    //ACCIDENTALS
    CGDSharp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"dblsharp");
    CGSharp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"sharp");//
    CGNatural[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"natural");
    CGFlat[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"flat");
    CGDFlat[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"dblflat");
    
    CGAccBracket[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenleft");
    CGAccBracket[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracket[2] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracket[3] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenright");
    CGAccBracket[4] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenleft");
    CGAccBracketWide[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[2] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[3] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[4] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenright");
    
    //CLEFS
    CGTrebleClef[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"trebleclef");
    CGAltoClef[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"cclef");
    CGBassClef[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"bassclef");
    
    CGAccent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"accent");
    CGTenuto[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"tenuto");
    CGHatA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"heavyaccent");
    CGHatB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"wedgedown");
    CGPlus[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"cross");
    CGHarmonic[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"naturalharmonic");
    
    CGPed[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"pedal");
    CGPedOff[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"pedaloff");
    CGSigna[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"segno");
    CGCoda[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"coda");
    CGUpBow[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"upbow");
    CGDownBow[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"downbow");
    CGRepeatSign[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"repsign");
    CGComma[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"pause");
    CGFermataA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"fermata");
    CGFermataB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"fermataup");
    CGTurn[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"turn");
    CGMordent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"mordent");
    CGReverseMordent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"mordentslash");
    CGTrill[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"trillo");
    CGWiggle[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"trillsection");
    CGOctA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"octalta");
    CGOctB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"octbasa1");
    CGArp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"arpeggio");
    CGCommonTime[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"commontime");
    CGCutTime[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"cuttime");
    //DYNAMICS
//    CGFFFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Icircumflex");
    CGFFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"fff");
    CGFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"ff");
    CGF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"forte");
    CGMF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"mezzoforte");
    CGMP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"mezzopiano");
    CGP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"piano");
    CGPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"pp");
    CGPPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"ppp");
 //   CGPPPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Oslash");
    CGFZ[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"forzando");
    CGSF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"sforzando");
    CGZ[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"z");
    //NOTES
    CGDoubleWholeNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"dblwholenote");
    CGWholeNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"wholenote");
    CGHalfNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"halfnoteup");
    CGQuarterNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"quarternoteup");
    CGEighthNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"eighthnoteup");
    CGSixteenthNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"sxnoteup");
    CGThirtyNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"thrtynoteup");
    CGSixtyNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"sxtyfournoteup");
    //HEADS
    CGHalfHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"halfnotehead");
    CGQuarterHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"quarternotehead");
    CGDiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"harmonic");
    CGSDiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"diamondfill");
    CGODiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"diamond");
    //UP
    CGEFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"eighthflagup");
    CGSFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"sxflagup");
    CGExtFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"extendflagup");
    //DOWN
    CGEFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"eighthflagdown");
    CGSFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"sxflagdown");
    CGExtFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"extendflagdown");
    CGDot[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"period");
    CGBrackStart[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenleft");
    CGBrackEnd[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenright");
    //RESTS
    CGDoubleWholeRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"dblwholerest");
    CGDoubleWholeRest[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"dblwholerest");
    CGWholeRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"wholerest");
    CGHalfRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"wholerest");
    CGQuarterRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"quarterrest");
    CGEighthRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"eighthrest");
    CGSixteenthRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"sixteenthrest");
    CGThirtyRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"thrtyscndrest");
    CGSixtyRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"sxtyfourrest");
    CG128Rest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"one28rest");
    //OTHER
    CGQuarterNoteStem[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"quarternotehead");
    CGQuarterNoteStem[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"upstem");
    CGHalfNoteStem[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"halfnotehead");
    CGHalfNoteStem[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"upstem");
    //ACCENTS
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)newLoadSonataStdGlyphs:(NSFont *)font
{
    CGFontRef cgFont = CGFontCreateWithFontName((CFStringRef)font.fontName);
    CGTuplet0[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uni0030.italic");
    CGTuplet1[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uni0031.italic");
    CGTuplet2[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uni0032.italic");
    CGTuplet3[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uni0033.italic");
    CGTuplet4[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uni0034.italic");
    CGTuplet5[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uni0035.italic");
    CGTuplet6[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uni0036.italic");
    CGTuplet7[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uni0037.italic");
    CGTuplet8[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uni0038.italic");
    CGTuplet9[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uni0039.italic");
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
    CGTS0[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"zero");
    CGTS1[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"one");
    CGTS2[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"two");
    CGTS3[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"three");
    CGTS4[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"four");
    CGTS5[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"five");
    CGTS6[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"six");
    CGTS7[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"seven");
    CGTS8[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"eight");
    CGTS9[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"nine");
    tSArray[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"zero");
    tSArray[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"one");
    tSArray[2] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"two");
    tSArray[3] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"three");
    tSArray[4] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"four");
    tSArray[5] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"five");
    tSArray[6] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"six");
    tSArray[7] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"seven");
    tSArray[8] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"eight");
    tSArray[9] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"nine");
    //ACCIDENTALS
    CGDSharp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D12A");
    CGSharp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uni266F");//
    CGNatural[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uni266E");
    CGFlat[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uni266D");
    CGDFlat[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D12B");
    
    CGAccBracket[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenleft");
    CGAccBracket[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracket[2] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracket[3] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenright");
    CGAccBracket[4] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenleft");
    CGAccBracketWide[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[2] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[3] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[4] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenright");
    
    //CLEFS
    CGTrebleClef[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D11E");
    CGAltoClef[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D121");
    CGBassClef[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D122");
    
    CGAccent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"accent");
    CGTenuto[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"tenuto");
    CGHatA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D17F");
    CGHatB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"wedgedown");
    CGPlus[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D144");
    CGHarmonic[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"naturalharmonic");
    
    CGPed[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D1AE");
    CGPedOff[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D1AF");
    CGSigna[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D10B");
    CGCoda[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D10C");
    CGUpBow[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"upbow");
    CGDownBow[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"downbow");
    CGRepeatSign[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D10E");
    CGComma[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D112");
    CGFermataA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D110");
    CGFermataB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D111");
    CGTurn[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D197");
    CGMordent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D19D.alt1");
    CGReverseMordent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D19D.alt2");
    CGTrill[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D196.alt");
    CGWiggle[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D19D");
    CGOctA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D136");
    CGOctB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D137");
    CGArp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D183");
    CGCommonTime[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D134");
    CGCutTime[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D135");
    //DYNAMICS
    //    CGFFFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Icircumflex");
    CGFFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D191_u1D191_u1D191");
    CGFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D191_u1D191");
    CGF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D191");
    CGMF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D190_u1D191");
    CGMP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D190_u1D18F");
    CGP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D18F");
    CGPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D18F_u1D18F");
    CGPPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D18F_u1D18F_u1D18F");
    //   CGPPPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Oslash");
    CGFZ[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D191_u1D18E");
    CGSF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D18D_u1D191");
    CGZ[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D18E");
    //NOTES
    CGDoubleWholeNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D15C");
    CGWholeNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D15D");
    CGHalfNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D15E");
    CGQuarterNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D15F");
    CGEighthNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D160");
    CGSixteenthNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D161");
    CGThirtyNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D162");
    CGSixtyNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D163");
    //HEADS
    CGHalfHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D157");
    CGQuarterHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D158");
    CGDiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D1AC");
    CGSDiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D1BA");
    CGODiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D1B9");
    //UP
    CGEFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"eighthflagup");
    CGSFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"sxflagup");
    CGExtFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D16E");
    //DOWN
    CGEFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"eighthflagdown");
    CGSFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"sxflagdown");
    CGExtFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D16E.extdown");
    CGDot[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"dot");
    CGBrackStart[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenleft");
    CGBrackEnd[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenright");
    //RESTS
    CGDoubleWholeRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D13A");
    CGDoubleWholeRest[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D13A");
    CGWholeRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D13C");
    CGHalfRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D13C");
    CGQuarterRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D13D");
    CGEighthRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D13E");
    CGSixteenthRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D13F");
    CGThirtyRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D140");
    CGSixtyRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D141");
    CG128Rest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D142");
    //OTHER
    CGQuarterNoteStem[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D158");
    CGQuarterNoteStem[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"upstem");
    CGHalfNoteStem[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u1D157");
    CGHalfNoteStem[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"upstem");
    //ACCENTS
}
- (void)newLoadSwingGlyphs:(NSFont *)font
{
    CGFontRef cgFont = CGFontCreateWithFontName((CFStringRef)font.fontName);
    CGTuplet0[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"onequarter");
    CGTuplet1[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Aacute");
    CGTuplet2[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"ordfeminine");
    CGTuplet3[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"sterling");
    CGTuplet4[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"cent");
    CGTuplet5[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"degree");
    CGTuplet6[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u164");
    CGTuplet7[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"brokenbar");
    CGTuplet8[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"yen");
    CGTuplet9[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"guillemotright");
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
    CGTS0[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"zero");
    CGTS1[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"one");
    CGTS2[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"two");
    CGTS3[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"three");
    CGTS4[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"four");
    CGTS5[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"five");
    CGTS6[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"six");
    CGTS7[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"seven");
    CGTS8[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"eight");
    CGTS9[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"nine");
    tSArray[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"zero");
    tSArray[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"one");
    tSArray[2] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"two");
    tSArray[3] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"three");
    tSArray[4] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"four");
    tSArray[5] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"five");
    tSArray[6] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"six");
    tSArray[7] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"seven");
    tSArray[8] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"eight");
    tSArray[9] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"nine");
    //ACCIDENTALS
    CGDSharp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Udieresis");
    CGSharp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"numbersign");
    masterXOffset[CGSharp[0]] = -1.0;
    CGNatural[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"n");
     masterXOffset[CGNatural[0]] = -1.0;
    CGFlat[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"b");
     masterXOffset[CGFlat[0]] = -1.0;
    CGDFlat[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"ordmasculine");
    masterXOffset[CGDFlat[0]] = -1.0;
    
    CGAccBracket[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenleft");
    CGAccBracket[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracket[2] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracket[3] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenright");
    CGAccBracket[4] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    
    CGAccBracketWide[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenleft");
    CGAccBracketWide[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[2] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[3] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"space");
    CGAccBracketWide[4] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenright");
    masterXOffset[CGAccBracket[0]] = -1.0;
    
    //CLEFS
    CGTrebleClef[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"ampersand");
    masterYOffset[CGTrebleClef[0]] = 6.0;
    
    CGAltoClef[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"B");
    int pos = CGAltoClef[0];
    masterYOffset[pos] = 12.0;
    
    CGBassClef[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"question");
    masterYOffset[CGBassClef[0]] = 18.0;
    
    CGAccent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"greater");
    CGTenuto[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"hyphen");
    masterYOffset[CGTenuto[0]] = -0.5;
    
    CGHatA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"asciicircum");
    masterYOffset[CGHatA[0]] = 2.0;
    
    CGHatB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"v");
    masterYOffset[CGHatB[0]] = 2.0;
    
    CGPlus[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"plus");
    masterYOffset[CGPlus[0]] = -3.0;
    
    CGHarmonic[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"o");
    masterYOffset[CGHarmonic[0]] = -3.0;
    
    CGPed[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"exclamdown");
    CGPedOff[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"asterisk");
    masterYOffset[CGPedOff[0]] = -1.0;
    
    CGSigna[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"percent");
    masterYOffset[CGSigna[0]] = -8.0;
    
    CGCoda[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Thorn");
    masterYOffset[CGCoda[0]] = -6.0;
    
    CGUpBow[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"v");
    CGDownBow[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"threesuperior");
    CGRepeatSign[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Ocircumflex");
    CGComma[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"comma");
    CGFermataA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"U");
    CGFermataB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"u");
    CGTurn[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"T");
    CGMordent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"asciitilde");
    CGReverseMordent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"M");
    CGTrill[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Ugrave");
    masterYOffset[CGTrill[0]] = 3.0;
    
    CGWiggle[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"m");
    CGOctA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Atilde");
    CGOctB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"mulitply");
    CGArp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"g");
    CGCommonTime[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"d");
    CGCutTime[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"D");
    //DYNAMICS
    CGFFFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"edieresis");
    CGFFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"igrave");
    CGFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Adieresis");
    CGF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"f");
    CGMF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"F");
    CGMP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"P");
    CGP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"p");
    CGPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"onesuperior");
    masterXOffset[CGPP[0]] = 2.0;
    CGPPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"cedilla");
    masterXOffset[CGPPP[0]] = 2.0;
    
    CGPPPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"macron");
    CGFZ[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Z");
    masterXOffset[CGFZ[0]] = 0.0;
    
    CGSF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"S");
    CGZ[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"z");

    masterXOffset[CGZ[0]] = 1.0;
    
    //NOTES
    CGDoubleWholeNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"W");
    masterYOffset[CGDoubleWholeNote[0]] = 3.0;
    
    CGWholeNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"w");
    CGHalfNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"h");
    CGQuarterNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"q");
    
    CGEighthNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"e");
    CGSixteenthNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"x");
    CGThirtyNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"oe");
    CGSixtyNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"oe");
    
    //HEADS
    CGHalfHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"uacute");
    CGQuarterHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Idieresis");
    CGDiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"O");
    CGODiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"O");
    
    //UP
    CGEFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"j");
    masterXOffset[CGEFlagUp[0]] = 7.0;
    masterYOffset[CGEFlagUp[0]] = 18.0;
    
    CGSFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"r");
    masterXOffset[CGSFlagUp[0]] = 7.0;
    masterYOffset[CGSFlagUp[0]] = 18.0;
    
    CGExtFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"K");
    masterXOffset[CGExtFlagUp[0]] = 7.0;
    masterYOffset[CGExtFlagUp[0]] = -3.0;
    
    //DOWN
    CGEFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"J");
    masterYOffset[CGEFlagDown[0]] = -18.0;
    
    CGSFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"R");
    masterYOffset[CGSFlagDown[0]] = -18.0;
    
    CGExtFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"idieresis");
    masterXOffset[CGExtFlagDown[0]] = 0.0;
    masterYOffset[CGExtFlagDown[0]] = 0.0;
    
    CGDot[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"period");
    masterXOffset[CGDot[0]] = 0.0;
    
    CGBrackStart[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenleft");
    CGBrackEnd[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"parenright");
    //RESTS
    CGDoubleWholeRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"k");
    CGDoubleWholeRest[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"k");
    
    CGWholeRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"periodcentered");
    CGHalfRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"periodcentered");
    CGQuarterRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Icircumflex");
    
    CGEighthRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"adieresis");
    masterYOffset[CGEighthRest[0]] = -3.0;
    
    CGSixteenthRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"Aring");
    masterYOffset[CGSixteenthRest[0]] = 3.0;
    
    CGThirtyRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"dieresis");
    masterYOffset[CGThirtyRest[0]] = 3.0;
    
    CGSixtyRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"ocircumflex");
    masterYOffset[CGSixtyRest[0]] = 3.0;
    
    CG128Rest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"aring");
    masterYOffset[CG128Rest[0]] = 3.0;
    //OTHER
    CGQuarterNoteStem[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"oe");
    CGQuarterNoteStem[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"backslash");
    CGHalfNoteStem[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"dotaccent");
    CGHalfNoteStem[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"backslash");
    //ACCENTS
    CGAccentDot[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"ugrave");
    masterYOffset[CGAccentDot[0]] = 2.0;
    CGDotAccent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"germandbls");
    masterYOffset[CGDotAccent[0]] = -1.0;
    
    CGTenutoDot[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"quotesingle");
    CGDotTenuto[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef) @"less");

}
- (void)newLoadViennaGlyphs:(NSFont *)font
{
    CGFontRef cgFont = CGFontCreateWithFontName((CFStringRef)font.fontName);
    CGTuplet0[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"ordmasculine");
    CGTuplet1[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"exclamdown");
    CGTuplet2[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"trademark");
    CGTuplet3[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"sterling");
    CGTuplet4[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"cent");
    CGTuplet5[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"infinity");
    CGTuplet6[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"section");
    CGTuplet7[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"paragraph");
    CGTuplet8[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"bullet");
    CGTuplet9[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"ordfeminine");
     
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
    CGTS0[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"zero");
    CGTS1[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"one");
    CGTS2[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"two");
    CGTS3[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"three");
    CGTS4[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"four");
    CGTS5[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"five");
    CGTS6[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"six");
    CGTS7[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"seven");
    CGTS8[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"eight");
    CGTS9[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"nine");
    tSArray[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"zero");
    tSArray[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"one");
    tSArray[2] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"two");
    tSArray[3] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"three");
    tSArray[4] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"four");
    tSArray[5] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"five");
    tSArray[6] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"six");
    tSArray[7] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"seven");
    tSArray[8] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"eight");
    tSArray[9] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"nine");
    //ACCIDENTALS
    CGDSharp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"guilsinglleft");
    CGSharp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"numbersign");
    masterXOffset[CGSharp[0]] = -1.0;
    
    CGNatural[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"n");
    CGFlat[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"b");
    CGDFlat[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"integral");
    masterXOffset[CGDFlat[0]] = -2.0;
    
    CGAccBracket[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"parenleft");
    CGAccBracket[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"space");
    CGAccBracket[2] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"space");
    CGAccBracket[3] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"parenright");
    CGAccBracket[4] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"space");
    CGAccBracketWide[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"parenleft");
    CGAccBracketWide[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"space");
    CGAccBracketWide[2] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"space");
    CGAccBracketWide[3] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"space");
    CGAccBracketWide[4] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"parenright");
    masterYOffset[CGAccBracket[0]] = 3.0;

    CGTrebleClef[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"ampersand");
    masterYOffset[CGTrebleClef[0]] = 6.0;
    
    CGAltoClef[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"B");
    masterYOffset[CGAltoClef[0]] = 12.0;
    
    
    CGBassClef[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"question");
    masterYOffset[CGBassClef[0]] = 18.0;
    
    CGAccent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"greater");
    CGTenuto[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"hyphen");
    masterYOffset[CGTenuto[0]] = -0.5;
    
    CGHatA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"asciicircum");
    masterYOffset[CGHatA[0]] = 2.0;
    
    CGHatB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"v");
    masterYOffset[CGHatB[0]] = 2.0;
    
    CGPlus[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"circumflex");
    CGHarmonic[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"L");
    CGPed[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"degree");
    CGPedOff[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"asterisk");
    masterYOffset[CGPedOff[0]] = -1.0;
    
    CGSigna[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"percent");
    masterYOffset[CGSigna[0]] = -8.0;
    
    CGCoda[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"fi");
    masterYOffset[CGCoda[0]] = -6.0;
    
    CGUpBow[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"lessequal");
    CGDownBow[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"greaterequal");
    CGRepeatSign[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"quoteleft");
    CGComma[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"comma");
    CGFermataA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"U");
    CGFermataB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"u");
    CGTurn[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"T");
    CGMordent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"m");
    CGReverseMordent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"M");
    CGTrill[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"Ydieresis");
    masterYOffset[CGTrill[0]] = 3.0;
    
    CGWiggle[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"asciitilde");
    CGOctA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"radical");
    CGOctB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"lozenge");
    CGArp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"g");
    CGCommonTime[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"c");
    CGCutTime[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"C");
    CGFFFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"Icircumflex");
    CGFFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"Idieresis");
    CGFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"florin");
    CGF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"f");
    CGMF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"F");
    CGMP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"P");
    CGP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"p");
    CGPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"pi");
    masterXOffset[CGPP[0]] = 2.0;
    CGPPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"product");
    masterXOffset[CGPPP[0]] = 2.0;
    
    CGPPPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"Oslash");
    CGFZ[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"Z");
    CGSF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"S");
    CGZ[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"z");
    CGDoubleWholeNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"W");
    masterYOffset[CGDoubleWholeNote[0]] = 3.0;
    
    CGWholeNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"w");
    CGHalfNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"h");
    CGQuarterNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"q");
    
    CGEighthNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"e");
    CGSixteenthNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"x");
    CGThirtyNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"oe");
    CGSixtyNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"oe");
    CGHalfHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"dotaccent");
    
    CGQuarterHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"oe");
    CGDiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"O");
    CGSDiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"quotesinglbase");
    CGODiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"periodcentered");
    
    CGEFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"J");
    masterYOffset[CGEFlagDown[0]] = -18.0;
    
    CGEFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"j");
    //    masterXOffset[CGEFlagUp[0]] = 6.5;
    masterXOffset[CGEFlagUp[0]] = 7.2;
    masterYOffset[CGEFlagUp[0]] = 18.0;
    
    CGSFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"R");
    masterYOffset[CGSFlagDown[0]] = -18.0;
    
    CGSFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"r");
    //    masterXOffset[CGSFlagUp[0]] = 6.5;
    masterXOffset[CGSFlagUp[0]] = 7.2;
    masterYOffset[CGSFlagUp[0]] = 18.0;
    
    CGExtFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"igrave");
    masterXOffset[CGExtFlagDown[0]] = 0.0;
    masterYOffset[CGExtFlagDown[0]] = 2.0;
    
    CGExtFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"edieresis");
    //    masterXOffset[CGExtFlagUp[0]] = 6.5;
    masterXOffset[CGExtFlagUp[0]] = 7.2;
    //    masterYOffset[CGExtFlagUp[0]] = -2.5;
    masterYOffset[CGExtFlagUp[0]] = -4.5;
    
    CGDot[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"period");
    masterXOffset[CGDot[0]] = 1.0;
    masterYOffset[CGDot[0]] = -1.0;
    
    CGBrackStart[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"parenleft");
    masterYOffset[CGBrackStart[0]] = 3.0;

    CGBrackEnd[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"parenright");
    masterYOffset[CGBrackEnd[0]] = 3.0;
    
    CGDoubleWholeRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"endash");
    CGDoubleWholeRest[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"endash");
    masterYOffset[CGDoubleWholeRest[0]] = 3.0;
    
    CGWholeRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"summation");
    CGHalfRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"summation");
    CGQuarterRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"OE");
    
    CGEighthRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"perthousand");
    masterYOffset[CGEighthRest[0]] = -3.0;
    
    CGSixteenthRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"approxequal");
    masterYOffset[CGSixteenthRest[0]] = 3.0;
    
    CGThirtyRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"registered");
    masterYOffset[CGThirtyRest[0]] = 3.0;
    
    CGSixtyRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"Ugrave");
    masterYOffset[CGSixtyRest[0]] = 3.0;
    
    CG128Rest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"Acircumflex");
    masterYOffset[CG128Rest[0]] = 3.0;
    
    CGQuarterNoteStem[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"oe");
    CGQuarterNoteStem[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"backslash");
    CGHalfNoteStem[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"dotaccent");
    CGHalfNoteStem[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"backslash");
    CGAccentDot[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"breve");
    masterYOffset[CGAccentDot[0]] = 2.0;
    
    CGDotAccent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"fl");
    masterYOffset[CGDotAccent[0]] = -3.0;
    
    CGAccentTen[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"adieresis");
    masterYOffset[CGAccentTen[0]] = 0.0;
    
    CGTenAccent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"acircumflex");
    masterYOffset[CGTenAccent[0]] = 0.0;
    
    CGTenutoDot[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"macron");
    masterYOffset[CGDotTenuto[0]] = 2.0;
    
    CGDotTenuto[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"less");
    masterYOffset[CGDotTenuto[0]] = -1.0;

}

- (void)loadOldScriabinGlyphs
{
    CGTuplet0[0] = OLDSCR_tuplet0;
    CGTuplet1[0] = OLDSCR_tuplet1;
    CGTuplet2[0] = OLDSCR_tuplet2;
    CGTuplet3[0] = OLDSCR_tuplet3;
    CGTuplet4[0] = OLDSCR_tuplet4;
    CGTuplet5[0] = OLDSCR_tuplet5;
    CGTuplet6[0] = OLDSCR_tuplet6;
    CGTuplet7[0] = OLDSCR_tuplet7;
    CGTuplet8[0] = OLDSCR_tuplet8;
    CGTuplet9[0] = OLDSCR_tuplet9;
    CGTS0[0] = OLDSCR_0;
    CGTS1[0] = OLDSCR_1;
    CGTS2[0] = OLDSCR_2;
    CGTS3[0] = OLDSCR_3;
    CGTS4[0] = OLDSCR_4;
    CGTS5[0] = OLDSCR_5;
    CGTS7[0] = OLDSCR_6;
    CGTS8[0] = OLDSCR_7;
    CGTS9[0] = OLDSCR_8;
    tSArray[0] = OLDSCR_0;
    tSArray[1] = OLDSCR_1;
    tSArray[2] = OLDSCR_2;
    tSArray[3] = OLDSCR_3;
    tSArray[4] = OLDSCR_4;
    tSArray[5] = OLDSCR_5;
    tSArray[6] = OLDSCR_6;
    tSArray[7] = OLDSCR_7;
    tSArray[8] = OLDSCR_8;
    tSArray[9] = OLDSCR_9;
    tupletArray[0] = OLDSCR_tuplet0;
    tupletArray[1] = OLDSCR_tuplet1;
    tupletArray[2] = OLDSCR_tuplet2;
    tupletArray[3] = OLDSCR_tuplet3;
    tupletArray[4] = OLDSCR_tuplet4;
    tupletArray[5] = OLDSCR_tuplet5;
    tupletArray[6] = OLDSCR_tuplet6;
    tupletArray[7] = OLDSCR_tuplet7;
    tupletArray[8] = OLDSCR_tuplet8;
    tupletArray[9] = OLDSCR_tuplet9;
    CGDSharp[0] = OLDSCR_dSharp;
    CGSharp[0] = OLDSCR_sharp;
    CGNatural[0] = OLDSCR_natural;
    CGFlat[0] = OLDSCR_flat;
    CGDFlat[0] = OLDSCR_dFlat;
    CGAccBracket[0] = OLDSCR_brLeft;
    CGAccBracket[1] = OLDSCR_space;
    CGAccBracket[2] = OLDSCR_space;
    CGAccBracket[3] = OLDSCR_brRight;
    CGAccBracket[4] = OLDSCR_space;
    CGAccBracketWide[0] = OLDSCR_brLeft;
    CGAccBracketWide[1] = OLDSCR_space;
    CGAccBracketWide[2] = OLDSCR_space;
    CGAccBracketWide[3] = OLDSCR_space;
    CGAccBracketWide[4] = OLDSCR_brRight;
    CGTrebleClef[0] = OLDSCR_treble;
    CGAltoClef[0] = OLDSCR_alto;
    CGBassClef[0] = OLDSCR_bass;
    CGAccent[0] = OLDSCR_accent;
    CGTenuto[0] = OLDSCR_tenuto;
    CGHatA[0] = OLDSCR_hatA;
    CGHatB[0] = OLDSCR_hatB;
    CGPlus[0] = OLDSCR_plus;
    CGHarmonic[0] = OLDSCR_harm;
    CGPed[0] = OLDSCR_ped;
    CGPedOff[0] = OLDSCR_pedOff;
    CGSigna[0] = OLDSCR_signa;
    CGCoda[0] = OLDSCR_coda;
    CGUpBow[0] = OLDSCR_upBow;
    CGDownBow[0] = OLDSCR_downBow;
    CGRepeatSign[0] = OLDSCR_repeat;
    CGComma[0] = OLDSCR_comma;
    CGFermataA[0] = OLDSCR_fermA;
    CGFermataB[0] = OLDSCR_fermB;
    CGTurn[0] = OLDSCR_turn;
    CGMordent[0] = OLDSCR_mordent;
    CGReverseMordent[0] = OLDSCR_rMord;
    CGTrill[0] = OLDSCR_trill;
    CGWiggle[0] = OLDSCR_wiggle;
    CGOctA[0] = OLDSCR_octA;
    CGOctB[0] = OLDSCR_octB;
    CGArp[0] = OLDSCR_arp;
    CGCommonTime[0] = OLDSCR_common;
    CGCutTime[0] = OLDSCR_cut;
    CGFFFF[0] = OLDSCR_ffff;
    CGFFF[0] = OLDSCR_fff;
    CGFF[0] = OLDSCR_ff;
    CGF[0] = OLDSCR_f;
    CGMF[0] = OLDSCR_mf;
    CGMP[0] = OLDSCR_mp;
    CGP[0] = OLDSCR_p;
    CGPP[0] = OLDSCR_pp;
    CGPPP[0] = OLDSCR_ppp;
    CGPPPP[0] = OLDSCR_pppp;
    CGFZ[0] = OLDSCR_fz;
    CGSF[0] = OLDSCR_sf;
    CGZ[0] = OLDSCR_z;
    CGDoubleWholeNote[0] = OLDSCR_dWhole;
    CGWholeNote[0] = OLDSCR_whole;
    CGHalfNote[0] = OLDSCR_hUp;
    CGQuarterNote[0] = OLDSCR_qUp;
    CGEighthNote[0] = OLDSCR_eUp;
    CGSixteenthNote[0] = OLDSCR_sUp;
    CGThirtyNote[0] = OLDSCR_tUp;
    CGSixtyNote[0] = OLDSCR_xUp;
    CGHalfHead[0] = OLDSCR_hHead;
    CGQuarterHead[0] = OLDSCR_qHead;
    CGDiamondHead[0] = OLDSCR_dia;
    CGSDiamondHead[0] = OLDSCR_sDiaHead;
    CGODiamondHead[0] = OLDSCR_oDiaHead;
    CGEFlagDown[0] = OLDSCR_eFlagDown;
    CGEFlagUp[0] = OLDSCR_eFlagUp;
    CGSFlagDown[0] = OLDSCR_sFlagDown;
    CGSFlagUp[0] = OLDSCR_sFlagUp;
    CGExtFlagDown[0] = OLDSCR_extFlagB;
    CGExtFlagUp[0] = OLDSCR_extFlagA;
    CGDot[0] = OLDSCR_dot;
    CGBrackStart[0] = OLDSCR_brLeft;
    CGBrackEnd[0] = OLDSCR_brRight;
    CGDoubleWholeRest[0] = OLDSCR_dRest;
    CGDoubleWholeRest[1] = OLDSCR_dRest;
    CGWholeRest[0] = OLDSCR_wRest;
    CGHalfRest[0] = OLDSCR_wRest;
    CGQuarterRest[0] = OLDSCR_qRest;
    CGEighthRest[0] = OLDSCR_eRest;
    CGSixteenthRest[0] = OLDSCR_sRest;
    CGThirtyRest[0] = OLDSCR_tRest;
    CGSixtyRest[0] = OLDSCR_xRest;
    CG128Rest[0] = OLDSCR_oRest;
    CGQuarterNoteStem[0] = OLDSCR_qHead;
    CGQuarterNoteStem[1] = OLDSCR_stem;
    CGHalfNoteStem[0] = OLDSCR_hHead;
    CGHalfNoteStem[1] = OLDSCR_stem;
//    CGNatLong[0] = OLDSCR_nLong;
//    CGNatWhole[0] = OLDSCR_nWhole;
//    CGNatQuarterHead[0] = OLDSCR_nQHead;
//    CGNatHalfHead[0] = OLDSCR_nHHead;
//    CGNatEFlagUp[0] = OLDSCR_nEFlagA;
//    CGNatEFlagDown[0] = OLDSCR_nEFlagB;
//    CGNatSFlagUp[0] = OLDSCR_nSFlagA;
//    CGNatSFlagDown[0] = OLDSCR_nSFlagB;  // these will use SCRIABIN
    CGNatDot[0] = OLDSCR_nDot;
    CGQFlat[0] = OLDSCR_qFlat;
    CGTQFlat[0] = OLDSCR_tqFlat;
    CGQSharp[0] = OLDSCR_qSharp;
    CGTQSharp[0] = OLDSCR_tqSharp;
    CGNatSharp[0] = OLDSCR_nSharp;
    CGNatNatural[0] = OLDSCR_nNat;
    CGNatFlat[0] = OLDSCR_nFlat;
    CGNatDFlat[0] = OLDSCR_nFlat;
    CGNatDFlat[1] = OLDSCR_nFlat;
    CGRepeatDots[0] = OLDSCR_repDots;
    CGFifteen[0] = OLDSCR_fifteen;
    
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)loadScriabinGlyphs
{
    CGTuplet0[0] = SCR_tuplet0;
    CGTuplet1[0] = SCR_tuplet1;
    CGTuplet2[0] = SCR_tuplet2;
    CGTuplet3[0] = SCR_tuplet3;
    CGTuplet4[0] = SCR_tuplet4;
    CGTuplet5[0] = SCR_tuplet5;
    CGTuplet6[0] = SCR_tuplet6;
    CGTuplet7[0] = SCR_tuplet7;
    CGTuplet8[0] = SCR_tuplet8;
    CGTuplet9[0] = SCR_tuplet9;
    CGTS0[0] = SCR_0;
    CGTS1[0] = SCR_1;
    CGTS2[0] = SCR_2;
    CGTS3[0] = SCR_3;
    CGTS4[0] = SCR_4;
    CGTS5[0] = SCR_5;
    CGTS7[0] = SCR_6;
    CGTS8[0] = SCR_7;
    CGTS9[0] = SCR_8;
    tSArray[0] = SCR_0;
    tSArray[1] = SCR_1;
    tSArray[2] = SCR_2;
    tSArray[3] = SCR_3;
    tSArray[4] = SCR_4;
    tSArray[5] = SCR_5;
    tSArray[6] = SCR_6;
    tSArray[7] = SCR_7;
    tSArray[8] = SCR_8;
    tSArray[9] = SCR_9;
    tupletArray[0] = SCR_tuplet0;
    tupletArray[1] = SCR_tuplet1;
    tupletArray[2] = SCR_tuplet2;
    tupletArray[3] = SCR_tuplet3;
    tupletArray[4] = SCR_tuplet4;
    tupletArray[5] = SCR_tuplet5;
    tupletArray[6] = SCR_tuplet6;
    tupletArray[7] = SCR_tuplet7;
    tupletArray[8] = SCR_tuplet8;
    tupletArray[9] = SCR_tuplet9;
    CGDSharp[0] = SCR_dSharp;
    CGSharp[0] = SCR_sharp;
    CGNatural[0] = SCR_natural;
    CGFlat[0] = SCR_flat;
    CGDFlat[0] = SCR_dFlat;
    CGAccBracket[0] = SCR_brLeft;
    CGAccBracket[1] = SCR_space;
    CGAccBracket[2] = SCR_space;
    CGAccBracket[3] = SCR_brRight;
    CGAccBracket[4] = SCR_space;
    CGAccBracketWide[0] = SCR_brLeft;
    CGAccBracketWide[1] = SCR_space;
    CGAccBracketWide[2] = SCR_space;
    CGAccBracketWide[3] = SCR_space;
    CGAccBracketWide[4] = SCR_brRight;
    CGTrebleClef[0] = SCR_treble;
    CGAltoClef[0] = SCR_alto;
    CGBassClef[0] = SCR_bass;
    CGAccent[0] = SCR_accent;
    CGTenuto[0] = SCR_tenuto;
    CGHatA[0] = SCR_hatA;
    CGHatB[0] = SCR_hatB;
    CGPlus[0] = SCR_plus;
    CGHarmonic[0] = SCR_harm;
    CGPed[0] = SCR_ped;
    CGPedOff[0] = SCR_pedOff;
    CGSigna[0] = SCR_signa;
    CGCoda[0] = SCR_coda;
    CGUpBow[0] = SCR_upBow;
    CGDownBow[0] = SCR_downBow;
    CGRepeatSign[0] = SCR_repeat;
    CGComma[0] = SCR_comma;
    CGFermataA[0] = SCR_fermA;
    CGFermataB[0] = SCR_fermB;
    CGTurn[0] = SCR_turn;
    CGMordent[0] = SCR_mordent;
    CGReverseMordent[0] = SCR_rMord;
    CGTrill[0] = SCR_trill;
    CGWiggle[0] = SCR_wiggle;
    CGOctA[0] = SCR_octA;
    CGOctB[0] = SCR_octB;
    CGArp[0] = SCR_arp;
    CGCommonTime[0] = SCR_common;
    CGCutTime[0] = SCR_cut;
    CGFFFF[0] = SCR_ffff;
    CGFFF[0] = SCR_fff;
    CGFF[0] = SCR_ff;
    CGF[0] = SCR_f;
    CGMF[0] = SCR_mf;
    CGMP[0] = SCR_mp;
    CGP[0] = SCR_p;
    CGPP[0] = SCR_pp;
    CGPPP[0] = SCR_ppp;
    CGPPPP[0] = SCR_pppp;
    CGFZ[0] = SCR_fz;
    CGSF[0] = SCR_sf;
    CGZ[0] = SCR_z;
    CGDoubleWholeNote[0] = SCR_dWhole;
    CGWholeNote[0] = SCR_whole;
    CGHalfNote[0] = SCR_hUp;
    CGQuarterNote[0] = SCR_qUp;
    CGEighthNote[0] = SCR_eUp;
    CGSixteenthNote[0] = SCR_sUp;
    CGThirtyNote[0] = SCR_tUp;
    CGSixtyNote[0] = SCR_xUp;
    CGHalfHead[0] = SCR_hHead;
    CGHalfHead2[0] = SCR_hHead2;
    CGQuarterHead[0] = SCR_qHead;
    CGDiamondHead[0] = SCR_dia;
    CGSDiamondHead[0] = SCR_sDiaHead;
    CGODiamondHead[0] = SCR_oDiaHead;
    CGEFlagDown[0] = SCR_eFlagDown;
    CGEFlagUp[0] = SCR_eFlagUp;
    CGSFlagDown[0] = SCR_sFlagDown;
    CGSFlagUp[0] = SCR_sFlagUp;
    CGExtFlagDown[0] = SCR_extFlagB;
    CGExtFlagUp[0] = SCR_extFlagA;
    CGDot[0] = SCR_dot;
    CGBrackStart[0] = SCR_brLeft;
    CGBrackEnd[0] = SCR_brRight;
    CGDoubleWholeRest[0] = SCR_dRest;
    CGDoubleWholeRest[1] = SCR_dRest;
    CGWholeRest[0] = SCR_wRest;
    CGHalfRest[0] = SCR_wRest;
    CGQuarterRest[0] = SCR_qRest;
    CGEighthRest[0] = SCR_eRest;
    CGSixteenthRest[0] = SCR_sRest;
    CGThirtyRest[0] = SCR_tRest;
    CGSixtyRest[0] = SCR_xRest;
    CG128Rest[0] = SCR_oRest;
    CGQuarterNoteStem[0] = SCR_qHead;
    CGQuarterNoteStem[1] = SCR_stem;
    CGHalfNoteStem[0] = SCR_hHead;
    CGHalfNoteStem[1] = SCR_stem;
    CGNatLong[0] = SCR_nLong;
    CGNatWhole[0] = SCR_nWhole;
    CGNatQuarterHead[0] = SCR_nQHead;
    CGNatHalfHead[0] = SCR_nHHead;
    CGNatEFlagUp[0] = SCR_nEFlagA;
    CGNatEFlagDown[0] = SCR_nEFlagB;
    CGNatSFlagUp[0] = SCR_nSFlagA;
    CGNatSFlagDown[0] = SCR_nSFlagB;
    CGNatDot[0] = SCR_nDot;
    CGQFlat[0] = SCR_qFlat;
    CGTQFlat[0] = SCR_tqFlat;
    CGQSharp[0] = SCR_qSharp;
    CGTQSharp[0] = SCR_tqSharp;
    CGNatSharp[0] = SCR_nSharp;
    CGNatNatural[0] = SCR_nNat;
    CGNatFlat[0] = SCR_nFlat;
    CGNatDFlat[0] = SCR_nFlat;
    CGNatDFlat[1] = SCR_nFlat;
    CGRepeatDots[0] = SCR_repDots;
    CGFifteen[0] = SCR_fifteen;
    
}
- (void)loadSonataGlyphs
{
    CGTuplet0[0] = SON_tuplet0;
    CGTuplet1[0] = SON_tuplet1;
    CGTuplet2[0] = SON_tuplet2;
    CGTuplet3[0] = SON_tuplet3;
    CGTuplet4[0] = SON_tuplet4;
    CGTuplet5[0] = SON_tuplet5;
    CGTuplet6[0] = SON_tuplet6;
    CGTuplet7[0] = SON_tuplet7;
    CGTuplet8[0] = SON_tuplet8;
    CGTuplet9[0] = SON_tuplet9;
    CGTS0[0] = SON_0;
    CGTS1[0] = SON_1;
    CGTS2[0] = SON_2;
    CGTS3[0] = SON_3;
    CGTS4[0] = SON_4;
    CGTS5[0] = SON_5;
    CGTS7[0] = SON_6;
    CGTS8[0] = SON_7;
    CGTS9[0] = SON_8;
    tSArray[0] = SON_0;
    tSArray[1] = SON_1;
    tSArray[2] = SON_2;
    tSArray[3] = SON_3;
    tSArray[4] = SON_4;
    tSArray[5] = SON_5;
    tSArray[6] = SON_6;
    tSArray[7] = SON_7;
    tSArray[8] = SON_8;
    tSArray[9] = SON_9;
    tupletArray[0] = SON_tuplet0;
    tupletArray[1] = SON_tuplet1;
    tupletArray[2] = SON_tuplet2;
    tupletArray[3] = SON_tuplet3;
    tupletArray[4] = SON_tuplet4;
    tupletArray[5] = SON_tuplet5;
    tupletArray[6] = SON_tuplet6;
    tupletArray[7] = SON_tuplet7;
    tupletArray[8] = SON_tuplet8;
    tupletArray[9] = SON_tuplet9;
    CGDSharp[0] = SON_dSharp;
    CGSharp[0] = SON_sharp;
    CGNatural[0] = SON_natural;
    CGFlat[0] = SON_flat;
    CGDFlat[0] = SON_dFlat;
    CGAccBracket[0] = SON_brLeft;
    CGAccBracket[1] = SON_space;
    CGAccBracket[2] = SON_space;
    CGAccBracket[3] = SON_brRight;
    CGAccBracket[4] = SON_space;
    CGAccBracketWide[0] = SON_brLeft;
    CGAccBracketWide[1] = SON_space;
    CGAccBracketWide[2] = SON_space;
    CGAccBracketWide[3] = SON_space;
    CGAccBracketWide[4] = SON_brRight;
    CGTrebleClef[0] = SON_treble;
    CGAltoClef[0] = SON_alto;
    CGBassClef[0] = SON_bass;
    CGRepeatDots[0] = SON_repDots;
    CGAccent[0] = SON_accent;
    CGTenuto[0] = SON_tenuto;
    CGHatA[0] = SON_hatA;
    CGHatB[0] = SON_hatB;
    CGPlus[0] = SON_plus;
    CGHarmonic[0] = SON_harm;
    CGPed[0] = SON_ped;
    CGPedOff[0] = SON_pedOff;
    CGSigna[0] = SON_signa;
    CGCoda[0] = SON_coda;
    CGUpBow[0] = SON_upBow;
    CGDownBow[0] = SON_downBow;
    CGRepeatSign[0] = SON_repeat;
    CGComma[0] = SON_comma;
    CGFermataA[0] = SON_fermA;
    CGFermataB[0] = SON_fermB;
    CGTurn[0] = SON_turn;
    CGMordent[0] = SON_mordent;
    CGReverseMordent[0] = SON_rMord;
    CGTrill[0] = SON_trill;
    CGWiggle[0] = SON_wiggle;
    CGOctA[0] = SON_octA;
    CGOctB[0] = SON_octB;
    CGArp[0] = SON_arp;
    CGCommonTime[0] = SON_common;
    CGCutTime[0] = SON_cut;
    CGFFFF[0] = SON_ff;    // does not exist
    CGFFF[0] = SON_fff;
    CGFF[0] = SON_ff;
    CGF[0] = SON_f;
    CGMF[0] = SON_mf;
    CGMP[0] = SON_mp;
    CGP[0] = SON_p;
    CGPP[0] = SON_pp;
    CGPPP[0] = SON_ppp;
    CGPPPP[0] = SON_pp;    //does not exist
    CGFZ[0] = SON_fz;
    CGSF[0] = SON_sf;
    CGZ[0] = SON_z;
    CGDoubleWholeNote[0] = SON_dWhole;
    CGWholeNote[0] = SON_whole;
    CGHalfNote[0] = SON_hUp;
    CGQuarterNote[0] = SON_qUp;
    CGEighthNote[0] = SON_eUp;
    CGSixteenthNote[0] =SON_sUp;
    CGThirtyNote[0] = SON_tUp;
    CGSixtyNote[0] = SON_xUp;
    CGHalfHead[0] = SON_hHead;
    CGQuarterHead[0] = SON_qHead;
    CGDiamondHead[0] = SON_dia;
    CGSDiamondHead[0] = SON_sDiaHead;
    CGODiamondHead[0] = SON_oDiaHead;
    CGEFlagDown[0] = SON_eFlagDown;
    CGEFlagUp[0] = SON_eFlagUp;
    CGSFlagDown[0] = SON_sFlagDown;
    CGSFlagUp[0] = SON_sFlagUp;
    CGExtFlagDown[0] = SON_extFlagB;
    CGExtFlagUp[0] = SON_extFlagA;
    CGDot[0] = SON_dot;
    CGBrackStart[0] = SON_brLeft;
    CGBrackEnd[0] = SON_brRight;
     CGDoubleWholeRest[0] = SON_dRest;
    CGDoubleWholeRest[1] = SON_dRest;
    CGWholeRest[0] = SON_wRest;
    CGHalfRest[0] = SON_wRest;
    CGQuarterRest[0] = SON_qRest;
    CGEighthRest[0] = SON_eRest;
    CGSixteenthRest[0] = SON_sRest;
    CGThirtyRest[0] = SON_tRest;
    CGSixtyRest[0] = SON_xRest;
    CG128Rest[0] = SON_oRest;
    CGQuarterNoteStem[0] = SON_qHead;
    CGQuarterNoteStem[1] = SON_stem;
    CGHalfNoteStem[0] = SON_hHead;
    CGHalfNoteStem[1] = SON_stem;
}

- (void)loadSonataStdGlyphs
{
    CGTuplet0[0] = SOS_tuplet0;
    CGTuplet1[0] = SOS_tuplet1;
    CGTuplet2[0] = SOS_tuplet2;
    CGTuplet3[0] = SOS_tuplet3;
    CGTuplet4[0] = SOS_tuplet4;
    CGTuplet5[0] = SOS_tuplet5;
    CGTuplet6[0] = SOS_tuplet6;
    CGTuplet7[0] = SOS_tuplet7;
    CGTuplet8[0] = SOS_tuplet8;
    CGTuplet9[0] = SOS_tuplet9;
    CGTS0[0] = SOS_0;
    CGTS1[0] = SOS_1;
    CGTS2[0] = SOS_2;
    CGTS3[0] = SOS_3;
    CGTS4[0] = SOS_4;
    CGTS5[0] = SOS_5;
    CGTS7[0] = SOS_6;
    CGTS8[0] = SOS_7;
    CGTS9[0] = SOS_8;
    tSArray[0] = SOS_0;
    tSArray[1] = SOS_1;
    tSArray[2] = SOS_2;
    tSArray[3] = SOS_3;
    tSArray[4] = SOS_4;
    tSArray[5] = SOS_5;
    tSArray[6] = SOS_6;
    tSArray[7] = SOS_7;
    tSArray[8] = SOS_8;
    tSArray[9] = SOS_9;
    tupletArray[0] = SOS_tuplet0;
    tupletArray[1] = SOS_tuplet1;
    tupletArray[2] = SOS_tuplet2;
    tupletArray[3] = SOS_tuplet3;
    tupletArray[4] = SOS_tuplet4;
    tupletArray[5] = SOS_tuplet5;
    tupletArray[6] = SOS_tuplet6;
    tupletArray[7] = SOS_tuplet7;
    tupletArray[8] = SOS_tuplet8;
    tupletArray[9] = SOS_tuplet9;
    CGDSharp[0] = SOS_dSharp;
    CGSharp[0] = SOS_sharp;
    CGNatural[0] = SOS_natural;
    CGFlat[0] = SOS_flat;
    CGDFlat[0] = SOS_dFlat;
    CGAccBracket[0] = SOS_brLeft;
    CGAccBracket[1] = SOS_space;
    CGAccBracket[2] = SOS_space;
    CGAccBracket[3] = SOS_brRight;
    CGAccBracket[4] = SOS_space;
    CGAccBracketWide[0] = SOS_brLeft;
    CGAccBracketWide[1] = SOS_space;
    CGAccBracketWide[2] = SOS_space;
    CGAccBracketWide[3] = SOS_space;
    CGAccBracketWide[4] = SOS_brRight;
    CGTrebleClef[0] = SOS_treble;
    CGAltoClef[0] = SOS_alto;
    CGBassClef[0] = SOS_bass;
    CGRepeatDots[0] = SOS_repDots;
    CGAccent[0] = SOS_accent;
    CGTenuto[0] = SOS_tenuto;
    CGHatA[0] = SOS_hatA;
    CGHatB[0] = SOS_hatB;
    CGPlus[0] = SOS_plus;
    CGHarmonic[0] = SOS_harm;
    CGPed[0] = SOS_ped;
    CGPedOff[0] = SOS_pedOff;
    CGSigna[0] = SOS_signa;
    CGCoda[0] = SOS_coda;
    CGUpBow[0] = SOS_upBow;
    CGDownBow[0] = SOS_downBow;
    CGRepeatSign[0] = SOS_repeat;
    CGComma[0] = SOS_comma;
    CGFermataA[0] = SOS_fermA;
    CGFermataB[0] = SOS_fermB;
    CGTurn[0] = SOS_turn;
    CGMordent[0] = SOS_mordent;
    CGReverseMordent[0] = SOS_rMord;
    CGTrill[0] = SOS_trill;
    CGWiggle[0] = SOS_wiggle;
    CGOctA[0] = SOS_octA;
    CGOctB[0] = SOS_octB;
    CGArp[0] = SOS_arp;
    CGCommonTime[0] = SOS_common;
    CGCutTime[0] = SOS_cut;
    CGFFFF[0] = SOS_ff;
    CGFFF[0] = SOS_fff;
    CGFF[0] = SOS_ff;
    CGF[0] = SOS_f;
    CGMF[0] = SOS_mf;
    CGMP[0] = SOS_mp;
    CGP[0] = SOS_p;
    CGPP[0] = SOS_pp;
    CGPPP[0] = SOS_ppp;
    CGPPPP[0] = SOS_pp;
    CGFZ[0] = SOS_fz;
    CGSF[0] = SOS_sf;
    CGZ[0] = SOS_z;
    CGDoubleWholeNote[0] = SOS_dWhole;
    CGWholeNote[0] = SOS_whole;
    CGHalfNote[0] = SOS_hUp;
    CGQuarterNote[0] = SOS_qUp;
    CGEighthNote[0] = SOS_eUp;
    CGSixteenthNote[0] =SOS_sUp;
    CGThirtyNote[0] = SOS_tUp;
    CGSixtyNote[0] = SOS_xUp;
    CGHalfHead[0] = SOS_hHead;
    CGQuarterHead[0] = SOS_qHead;
    CGDiamondHead[0] = SOS_dia;
    CGSDiamondHead[0] = SOS_sDiaHead;
    CGODiamondHead[0] = SOS_oDiaHead;
    CGEFlagDown[0] = SOS_eFlagDown;
    CGEFlagUp[0] = SOS_eFlagUp;
    CGSFlagDown[0] = SOS_sFlagDown;
    CGSFlagUp[0] = SOS_sFlagUp;
    CGExtFlagDown[0] = SOS_extFlagB;
    CGExtFlagUp[0] = SOS_extFlagA;
    CGDot[0] = SOS_dot;
    CGBrackStart[0] = SOS_brLeft;
    CGBrackEnd[0] = SOS_brRight;
    CGDoubleWholeRest[0] = SOS_dRest;
    CGDoubleWholeRest[1] = SOS_dRest;
    CGWholeRest[0] = SOS_wRest;
    CGHalfRest[0] = SOS_wRest;
    CGQuarterRest[0] = SOS_qRest;
    CGEighthRest[0] = SOS_eRest;
    CGSixteenthRest[0] = SOS_sRest;
    CGThirtyRest[0] = SOS_tRest;
    CGSixtyRest[0] = SOS_xRest;
    CG128Rest[0] = SOS_oRest;
    CGQuarterNoteStem[0] = SOS_qHead;
    CGQuarterNoteStem[1] = SOS_stem;
    CGHalfNoteStem[0] = SOS_hHead;
    CGHalfNoteStem[1] = SOS_stem;
}

- (void)loadPetrucciGlyphs
{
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
    CGTS0[0] = PET_0;
    CGTS1[0] = PET_1;
    CGTS2[0] = PET_2;
    CGTS3[0] = PET_3;
    CGTS4[0] = PET_4;
    CGTS5[0] = PET_5;
    CGTS7[0] = PET_6;
    CGTS8[0] = PET_7;
    CGTS9[0] = PET_8;
    tSArray[0] = PET_0;
    tSArray[1] = PET_1;
    tSArray[2] = PET_2;
    tSArray[3] = PET_3;
    tSArray[4] = PET_4;
    tSArray[5] = PET_5;
    tSArray[6] = PET_6;
    tSArray[7] = PET_7;
    tSArray[8] = PET_8;
    tSArray[9] = PET_9;
    tupletArray[0] = PET_tuplet0;
    tupletArray[1] = PET_tuplet1;
    tupletArray[2] = PET_tuplet2;
    tupletArray[3] = PET_tuplet3;
    tupletArray[4] = PET_tuplet4;
    tupletArray[5] = PET_tuplet5;
    tupletArray[6] = PET_tuplet6;
    tupletArray[7] = PET_tuplet7;
    tupletArray[8] = PET_tuplet8;
    tupletArray[9] = PET_tuplet9;
    CGDSharp[0] = PET_dSharp;
    CGSharp[0] = PET_sharp;
    CGNatural[0] = PET_natural;
    CGFlat[0] = PET_flat;
    CGDFlat[0] = PET_dFlat;
    CGAccBracket[0] = PET_brLeft;
    CGAccBracket[1] = PET_space;
    CGAccBracket[2] = PET_space;
    CGAccBracket[3] = PET_space;
    CGAccBracket[4] = PET_brRight;
    CGAccBracketWide[0] = PET_brLeft;
    CGAccBracketWide[1] = PET_space;
    CGAccBracketWide[2] = PET_space;
    CGAccBracketWide[3] = PET_space;
    CGAccBracketWide[4] = PET_brRight;
    CGTrebleClef[0] = PET_treble;
    CGAltoClef[0] = PET_alto;
    CGBassClef[0] = PET_bass;
    CGAccent[0] = PET_accent;
    CGTenuto[0] = PET_tenuto;
    CGHatA[0] = PET_hatA;
    CGHatB[0] = PET_hatB;
    CGPlus[0] = PET_plus;
    CGHarmonic[0] = PET_harm;
    CGPed[0] = PET_ped;
    CGPedOff[0] = PET_pedOff;
    CGSigna[0] = PET_signa;
    CGCoda[0] = PET_coda;
    CGUpBow[0] = PET_upBow;
    CGDownBow[0] = PET_downBow;
    CGRepeatSign[0] = PET_repeat;
    CGComma[0] = PET_comma;
    CGFermataA[0] = PET_fermA;
    CGFermataB[0] = PET_fermB;
    CGTurn[0] = PET_turn;
    CGMordent[0] = PET_mordent;
    CGReverseMordent[0] = PET_rMord;
    CGTrill[0] = PET_trill;
    CGWiggle[0] = PET_wiggle;
    CGOctA[0] = PET_octA;
    CGOctB[0] = PET_octB;
    CGArp[0] = PET_arp;
    CGCommonTime[0] = PET_common;
    CGCutTime[0] = PET_cut;
    CGFFFF[0] = PET_ffff;
    CGFFF[0] = PET_fff;
    CGFF[0] = PET_ff;
    CGF[0] = PET_f;
    CGMF[0] = PET_mf;
    CGMP[0] = PET_mp;
    CGP[0] = PET_p;
    CGPP[0] = PET_pp;
    CGPPP[0] = PET_ppp;
    CGPPPP[0] = PET_pppp;
    CGFZ[0] = PET_fz;
    CGSF[0] = PET_sf;
    CGZ[0] = PET_z;
    CGDoubleWholeNote[0] = PET_dWhole;
    CGWholeNote[0] = PET_whole;
    CGHalfNote[0] = PET_hUp;
    CGQuarterNote[0] = PET_qUp;
    CGEighthNote[0] = PET_eUp;
    CGSixteenthNote[0] = PET_sUp;
    CGThirtyNote[0] = PET_sUp;    // does not exist
    CGSixtyNote[0] = PET_sUp;    // does not exist
    CGHalfHead[0] = PET_hHead;
    CGQuarterHead[0] = PET_qHead;
    CGDiamondHead[0] = PET_dia;
    CGSDiamondHead[0] = PET_sDiaHead;
    CGODiamondHead[0] = PET_oDiaHead;
    CGEFlagDown[0] = PET_eFlagDown;
    CGEFlagUp[0] = PET_eFlagUp;
    CGSFlagDown[0] = PET_sFlagDown;
    CGSFlagUp[0] = PET_sFlagUp;
    CGExtFlagDown[0] = PET_eFlagDown;
    CGExtFlagUp[0] = PET_extFlagA;
    CGDot[0] = PET_dot;
    CGBrackStart[0] = PET_brLeft;
    CGBrackEnd[0] = PET_brRight;
    CGDoubleWholeRest[0] = PET_dRest;
    CGDoubleWholeRest[1] = PET_dRest;
    CGWholeRest[0] = PET_wRest;
    CGHalfRest[0] = PET_wRest;
    CGQuarterRest[0] = PET_qRest;
    CGEighthRest[0] = PET_eRest;
    CGSixteenthRest[0] = PET_sRest;
    CGThirtyRest[0] = PET_tRest;
    CGSixtyRest[0] = PET_xRest;
    CG128Rest[0] = PET_oRest;
    CGQuarterNoteStem[0] = PET_qHead;
    CGQuarterNoteStem[1] = PET_stem;
    CGHalfNoteStem[0] = PET_hHead;
    CGHalfNoteStem[1] = PET_stem;
}

- (void)loadEngraverGlyphs
{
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
    tupletArray[0] = PET_tuplet0;
    tupletArray[1] = PET_tuplet1;
    tupletArray[2] = PET_tuplet2;
    tupletArray[3] = PET_tuplet3;
    tupletArray[4] = PET_tuplet4;
    tupletArray[5] = PET_tuplet5;
    tupletArray[6] = PET_tuplet6;
    tupletArray[7] = PET_tuplet7;
    tupletArray[8] = PET_tuplet8;
    tupletArray[9] = PET_tuplet9;
    CGTS0[0] = ENG_0;
    CGTS1[0] = ENG_1;
    CGTS2[0] = ENG_2;
    CGTS3[0] = ENG_3;
    CGTS4[0] = ENG_4;
    CGTS5[0] = ENG_5;
    CGTS7[0] = ENG_6;
    CGTS8[0] = ENG_7;
    CGTS9[0] = ENG_8;
    tSArray[0] = ENG_0;
    tSArray[1] = ENG_1;
    tSArray[2] = ENG_2;
    tSArray[3] = ENG_3;
    tSArray[4] = ENG_4;
    tSArray[5] = ENG_5;
    tSArray[6] = ENG_6;
    tSArray[7] = ENG_7;
    tSArray[8] = ENG_8;
    tSArray[9] = ENG_9;
    CGDSharp[0] = ENG_dSharp;
    CGSharp[0] = ENG_sharp;
    CGNatural[0] = ENG_natural;
    CGFlat[0] = ENG_flat;
    CGDFlat[0] = ENG_dFlat;
    CGAccBracket[0] = ENG_brLeft;
    CGAccBracket[1] = ENG_space;
    CGAccBracket[2] = ENG_space;
    CGAccBracket[3] = ENG_space;
    CGAccBracket[4] = ENG_brRight;
    CGAccBracketWide[0] = ENG_brLeft;
    CGAccBracketWide[1] = ENG_space;
    CGAccBracketWide[2] = ENG_space;
    CGAccBracketWide[3] = ENG_space;
    CGAccBracketWide[4] = ENG_brRight;
    CGTrebleClef[0] = ENG_treble;
    CGAltoClef[0] = ENG_alto;
    CGBassClef[0] = ENG_bass;
    CGAccent[0] = ENG_accent;
    CGTenuto[0] = ENG_tenuto;
    CGHatA[0] = ENG_hatA;
    CGHatB[0] = ENG_hatB;
    CGPlus[0] = ENG_plus;
    CGHarmonic[0] = ENG_harm;
    CGPed[0] = ENG_ped;
    CGPedOff[0] = ENG_pedOff;
    CGSigna[0] = ENG_signa;
    CGCoda[0] = ENG_coda;
    CGUpBow[0] = ENG_upBow;
    CGDownBow[0] = ENG_downBow;
    CGRepeatSign[0] = ENG_repeat;
    CGComma[0] = ENG_comma;
    CGFermataA[0] = ENG_fermA;
    CGFermataB[0] = ENG_fermB;
    CGTurn[0] = ENG_turn;
    CGMordent[0] = ENG_mordent;
    CGReverseMordent[0] = ENG_rMord;
    CGTrill[0] = ENG_trill;
    CGWiggle[0] = ENG_wiggle;
    CGOctA[0] = ENG_octA;
    CGOctB[0] = ENG_octB;
    CGArp[0] = ENG_arp;
    CGCommonTime[0] = ENG_common;
    CGCutTime[0] = ENG_cut;
    CGFFFF[0] = ENG_ffff;
    CGFFF[0] = ENG_fff;
    CGFF[0] = ENG_ff;
    CGF[0] = ENG_f;
    CGMF[0] = ENG_mf;
    CGMP[0] = ENG_mp;
    CGP[0] = ENG_p;
    CGPP[0] = ENG_pp;
    CGPPP[0] = ENG_ppp;
    CGPPPP[0] = ENG_pppp;
    CGFZ[0] = ENG_fz;
    CGSF[0] = ENG_sf;
    CGZ[0] = ENG_z;
    CGDoubleWholeNote[0] = ENG_dWhole;
    CGWholeNote[0] = ENG_whole;
    CGHalfNote[0] = ENG_hHead;     // does not exist
    CGQuarterNote[0] = ENG_qHead; // does not exist
    CGEighthNote[0] = ENG_qHead; // does not exist
    CGSixteenthNote[0] = ENG_qHead; // does not exist
    CGThirtyNote[0] = ENG_qHead; // does not exist
    CGSixtyNote[0] = ENG_qHead;    // does not exist
    CGHalfHead[0] = ENG_hHead;
    CGQuarterHead[0] = ENG_qHead;
    CGDiamondHead[0] = ENG_dia;
    CGSDiamondHead[0] = ENG_sDiaHead;
    CGODiamondHead[0] = ENG_oDiaHead;
    CGEFlagDown[0] = ENG_eFlagDown;
    CGEFlagUp[0] = ENG_eFlagUp;
    CGSFlagDown[0] = ENG_sFlagDown;
    CGSFlagUp[0] = ENG_sFlagUp;
    CGExtFlagDown[0] = ENG_extFlagB;
    CGExtFlagUp[0] = ENG_extFlagA;
    CGDot[0] = ENG_dot;
    CGBrackStart[0] = ENG_brLeft;
    CGBrackEnd[0] = ENG_brRight;
    CGDoubleWholeRest[0] = ENG_dRest;
    CGDoubleWholeRest[1] = ENG_dRest;
    CGWholeRest[0] = ENG_wRest;
    CGHalfRest[0] = ENG_wRest;
    CGQuarterRest[0] = ENG_qRest;
    CGEighthRest[0] = ENG_eRest;
    CGSixteenthRest[0] = ENG_sRest;
    CGThirtyRest[0] = ENG_tRest;
    CGSixtyRest[0] = ENG_xRest;
    CG128Rest[0] = ENG_oRest;
    CGQuarterNoteStem[0] = ENG_qHead;
    CGQuarterNoteStem[1] = ENG_stem;
    CGHalfNoteStem[0] = ENG_hHead;
    CGHalfNoteStem[1] = ENG_stem;
}
- (void)loadOpusGlyphs
{
    CGTuplet0[0] = OPUS_tuplet0;
    CGTuplet1[0] = OPUS_tuplet1;
    CGTuplet2[0] = OPUS_tuplet2;
    CGTuplet3[0] = OPUS_tuplet3;
    CGTuplet4[0] = OPUS_tuplet4;
    CGTuplet5[0] = OPUS_tuplet5;
    CGTuplet6[0] = OPUS_tuplet6;
    CGTuplet7[0] = OPUS_tuplet7;
    CGTuplet8[0] = OPUS_tuplet8;
    CGTuplet9[0] = OPUS_tuplet9;
    CGTS0[0] = OPUS_0;
    CGTS1[0] = OPUS_1;
    CGTS2[0] = OPUS_2;
    CGTS3[0] = OPUS_3;
    CGTS4[0] = OPUS_4;
    CGTS5[0] = OPUS_5;
    CGTS7[0] = OPUS_6;
    CGTS8[0] = OPUS_7;
    CGTS9[0] = OPUS_8;
    tSArray[0] = OPUS_0;
    tSArray[1] = OPUS_1;
    tSArray[2] = OPUS_2;
    tSArray[3] = OPUS_3;
    tSArray[4] = OPUS_4;
    tSArray[5] = OPUS_5;
    tSArray[6] = OPUS_6;
    tSArray[7] = OPUS_7;
    tSArray[8] = OPUS_8;
    tSArray[9] = OPUS_9;
    tupletArray[0] = OPUS_tuplet0;
    tupletArray[1] = OPUS_tuplet1;
    tupletArray[2] = OPUS_tuplet2;
    tupletArray[3] = OPUS_tuplet3;
    tupletArray[4] = OPUS_tuplet4;
    tupletArray[5] = OPUS_tuplet5;
    tupletArray[6] = OPUS_tuplet6;
    tupletArray[7] = OPUS_tuplet7;
    tupletArray[8] = OPUS_tuplet8;
    tupletArray[9] = OPUS_tuplet9;
    CGDSharp[0] = OPUS_dSharp;
    CGSharp[0] = OPUS_sharp;
    CGNatural[0] = OPUS_natural;
    CGFlat[0] = OPUS_flat;
    CGDFlat[0] = OPUS_dFlat;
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
    CGTrebleClef[0] = OPUS_treble;
    CGAltoClef[0] = OPUS_alto;
    CGBassClef[0] = OPUS_bass;
    CGAccent[0] = OPUS_accent;
    CGTenuto[0] = OPUS_tenuto;
    CGHatA[0] = OPUS_hatA;
    CGHatB[0] = OPUS_hatB;
    CGPlus[0] = OPUS_plus;
    CGHarmonic[0] = OPUS_harm;
    CGPed[0] = OPUS_ped;
    CGPedOff[0] = OPUS_pedOff;
    CGSigna[0] = OPUS_signa;
    CGCoda[0] = OPUS_coda;
    CGUpBow[0] = OPUS_upBow;
    CGDownBow[0] = OPUS_downBow;
    CGRepeatSign[0] = OPUS_repeat;
    CGComma[0] = OPUS_comma;
    CGFermataA[0] = OPUS_fermA;
    CGFermataB[0] = OPUS_fermB;
    CGTurn[0] = OPUS_turn;
    CGMordent[0] = OPUS_mordent;
    CGReverseMordent[0] = OPUS_rMord;
    CGTrill[0] = OPUS_trill;
    CGWiggle[0] = OPUS_wiggle;
    CGOctA[0] = SCR_octA;
    CGOctB[0] = SCR_octB;
    CGArp[0] = SCR_arp; //OPUS_arp;
    CGCommonTime[0] = OPUS_common;
    CGCutTime[0] = OPUS_cut;
    CGFFFF[0] = OPUS_space; //OPUS_ffff;
    CGFFF[0] = OPUS_space; //OPUS_fff;
    CGFF[0] = OPUS_space; //OPUS_ff;
    CGF[0] = OPUS_space; //OPUS_f;
    CGMF[0] = OPUS_space; //OPUS_mf;
    CGMP[0] = OPUS_space; //OPUS_mp;
    CGP[0] = OPUS_space; //OPUS_p;
    CGPP[0] = OPUS_space; //OPUS_pp;
    CGPPP[0] = OPUS_space; //OPUS_ppp;
    CGPPPP[0] = OPUS_space; //OPUS_pppp;
    CGFZ[0] = OPUS_space; //OPUS_fz;
    CGSF[0] = OPUS_space; //OPUS_sf;
    CGZ[0] = OPUS_space; //OPUS_z;
    CGDoubleWholeNote[0] = OPUS_dWhole;
    CGWholeNote[0] = OPUS_whole;
    CGHalfNote[0] = OPUS_hUp;
    CGQuarterNote[0] = OPUS_qUp;
    CGEighthNote[0] = OPUS_eUp;
    CGSixteenthNote[0] = OPUS_sUp;
    CGThirtyNote[0] = OPUS_sUp;    // does not exist
    CGSixtyNote[0] = OPUS_sUp;    // does not exist
    CGHalfHead[0] = OPUS_hHead;
    CGQuarterHead[0] = OPUS_qHead;
    CGDiamondHead[0] = OPUS_oDiaHead;
    CGSDiamondHead[0] = OPUS_oDiaHead;    // does not exist
    CGODiamondHead[0] = OPUS_oDiaHead;
    CGEFlagDown[0] = OPUS_eFlagDown;
    CGEFlagUp[0] = OPUS_eFlagUp;
    CGSFlagDown[0] = OPUS_sFlagDown;
    CGSFlagUp[0] = OPUS_sFlagUp;
    CGExtFlagDown[0] = OPUS_extFlagB;
    CGExtFlagUp[0] = OPUS_extFlagA;
    CGDot[0] = OPUS_dot;
    CGBrackStart[0] = SCR_brLeft;
    CGBrackEnd[0] = SCR_brRight;
    CGDoubleWholeRest[0] = SCR_dRest; //OPUS_dRest;
    CGDoubleWholeRest[1] = SCR_dRest; //OPUS_dRest;
    CGWholeRest[0] = OPUS_wRest;
    CGHalfRest[0] = OPUS_wRest;
    CGQuarterRest[0] = OPUS_qRest;
    CGEighthRest[0] = OPUS_eRest;
    CGSixteenthRest[0] = OPUS_sRest;
    CGThirtyRest[0] = OPUS_tRest;
    CGSixtyRest[0] = OPUS_xRest;
    CG128Rest[0] = OPUS_oRest;
    CGQuarterNoteStem[0] =  OPUS_qUp;
    CGQuarterNoteStem[1] = 0;
    CGHalfNoteStem[0] = OPUS_hUp;
    CGHalfNoteStem[1] = 0;
}
- (void)loadInkpenGlyphs
{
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
    CGTS0[0] = INKPEN_0;
    CGTS1[0] = INKPEN_1;
    CGTS2[0] = INKPEN_2;
    CGTS3[0] = INKPEN_3;
    CGTS4[0] = INKPEN_4;
    CGTS5[0] = INKPEN_5;
    CGTS7[0] = INKPEN_6;
    CGTS8[0] = INKPEN_7;
    CGTS9[0] = INKPEN_8;
    tSArray[0] = INKPEN_0;
    tSArray[1] = INKPEN_1;
    tSArray[2] = INKPEN_2;
    tSArray[3] = INKPEN_3;
    tSArray[4] = INKPEN_4;
    tSArray[5] = INKPEN_5;
    tSArray[6] = INKPEN_6;
    tSArray[7] = INKPEN_7;
    tSArray[8] = INKPEN_8;
    tSArray[9] = INKPEN_9;
    tupletArray[0] = INKPEN_tuplet0;
    tupletArray[1] = INKPEN_tuplet1;
    tupletArray[2] = INKPEN_tuplet2;
    tupletArray[3] = INKPEN_tuplet3;
    tupletArray[4] = INKPEN_tuplet4;
    tupletArray[5] = INKPEN_tuplet5;
    tupletArray[6] = INKPEN_tuplet6;
    tupletArray[7] = INKPEN_tuplet7;
    tupletArray[8] = INKPEN_tuplet8;
    tupletArray[9] = INKPEN_tuplet9;
    CGDSharp[0] = INKPEN_dSharp;
    CGSharp[0] = INKPEN_sharp;
    CGNatural[0] = INKPEN_natural;
    CGFlat[0] = INKPEN_flat;
    CGDFlat[0] = INKPEN_dFlat;
    CGAccBracket[0] = SCR_brLeft;
    CGAccBracket[1] = SCR_space;
    CGAccBracket[2] = SCR_space;
    CGAccBracket[3] = SCR_space;
    CGAccBracket[4] = SCR_brRight;
    CGAccBracketWide[0] = SCR_brLeft;
    CGAccBracketWide[1] = SCR_space;
    CGAccBracket[2] = SCR_space;
    CGAccBracketWide[3] = SCR_space;
    CGAccBracketWide[4] = SCR_brRight;
    CGTrebleClef[0] = INKPEN_treble;
    CGAltoClef[0] = INKPEN_alto;
    CGBassClef[0] = INKPEN_bass;
    CGAccent[0] = INKPEN_accent;
    CGTenuto[0] = INKPEN_tenuto;
    CGHatA[0] = INKPEN_hatA;
    CGHatB[0] = INKPEN_hatB;
    CGPlus[0] = INKPEN_plus;
    CGHarmonic[0] = INKPEN_harm;
    CGPed[0] = INKPEN_ped;
    CGPedOff[0] = INKPEN_pedOff;
    CGSigna[0] = INKPEN_signa;
    CGCoda[0] = INKPEN_coda;
    CGUpBow[0] = INKPEN_upBow;
    CGDownBow[0] = INKPEN_downBow;
    CGRepeatSign[0] = INKPEN_repeat;
    CGComma[0] = INKPEN_comma;
    CGFermataA[0] = INKPEN_fermA;
    CGFermataB[0] = INKPEN_fermB;
    CGTurn[0] = INKPEN_turn;
    CGMordent[0] = INKPEN_mordent;
    CGReverseMordent[0] = INKPEN_rMord;
    CGTrill[0] = INKPEN_trill;
    CGWiggle[0] = INKPEN_wiggle;
    CGOctA[0] = SCR_octA;
    CGOctB[0] = SCR_octB;
    CGArp[0] = SCR_arp; //INKPEN_arp;
    CGCommonTime[0] = INKPEN_common;
    CGCutTime[0] = INKPEN_cut;
    CGFFFF[0] = INKPEN_space; //INKPEN_ffff;
    CGFFF[0] = INKPEN_space; //INKPEN_fff;
    CGFF[0] = INKPEN_space; //INKPEN_ff;
    CGF[0] = INKPEN_space; //INKPEN_f;
    CGMF[0] = INKPEN_space; //INKPEN_mf;
    CGMP[0] = INKPEN_space; //INKPEN_mp;
    CGP[0] = INKPEN_space; //INKPEN_p;
    CGPP[0] = INKPEN_space; //INKPEN_pp;
    CGPPP[0] = INKPEN_space; //INKPEN_ppp;
    CGPPPP[0] = INKPEN_space; //INKPEN_pppp;
    CGFZ[0] = INKPEN_space; //INKPEN_fz;
    CGSF[0] = INKPEN_space; //INKPEN_sf;
    CGZ[0] = INKPEN_space; //INKPEN_z;
    CGDoubleWholeNote[0] = INKPEN_dWhole;
    CGWholeNote[0] = INKPEN_whole;
    CGHalfNote[0] = INKPEN_hUp;
    CGQuarterNote[0] = INKPEN_qUp;
    CGEighthNote[0] = INKPEN_eUp;
    CGSixteenthNote[0] = INKPEN_sUp;
    CGThirtyNote[0] = INKPEN_sUp;    // does not exist
    CGSixtyNote[0] = INKPEN_sUp;    // does not exist
    CGHalfHead[0] = INKPEN_hHead;
    CGQuarterHead[0] = INKPEN_qHead;
    CGDiamondHead[0] = INKPEN_oDiaHead;
    CGSDiamondHead[0] = INKPEN_oDiaHead;    // does not exist
    CGODiamondHead[0] = INKPEN_oDiaHead;
    CGEFlagDown[0] = INKPEN_eFlagDown;
    CGEFlagUp[0] = INKPEN_eFlagUp;
    CGSFlagDown[0] = INKPEN_sFlagDown;
    CGSFlagUp[0] = INKPEN_sFlagUp;
    CGExtFlagDown[0] = INKPEN_extFlagB;
    CGExtFlagUp[0] = INKPEN_extFlagA;
    CGDot[0] = INKPEN_dot;
    CGBrackStart[0] = SCR_brLeft;
    CGBrackEnd[0] = SCR_brRight;
    CGDoubleWholeRest[0] = SCR_dRest; //INKPEN_dRest;
    CGDoubleWholeRest[1] = SCR_dRest; //INKPEN_dRest;
    CGWholeRest[0] = INKPEN_wRest;
    CGHalfRest[0] = INKPEN_wRest;
    CGQuarterRest[0] = INKPEN_qRest;
    CGEighthRest[0] = INKPEN_eRest;
    CGSixteenthRest[0] = INKPEN_sRest;
    CGThirtyRest[0] = INKPEN_tRest;
    CGSixtyRest[0] = INKPEN_xRest;
    CG128Rest[0] = INKPEN_oRest;
    CGQuarterNoteStem[0] =  INKPEN_qUp;
    CGQuarterNoteStem[1] = 0;
    CGHalfNoteStem[0] = INKPEN_hUp;
    CGHalfNoteStem[1] = 0;
}

- (void)loadInkpenTuplets
{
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
    tupletArray[0] = INKPEN_tuplet0;
    tupletArray[1] = INKPEN_tuplet1;
    tupletArray[2] = INKPEN_tuplet2;
    tupletArray[3] = INKPEN_tuplet3;
    tupletArray[4] = INKPEN_tuplet4;
    tupletArray[5] = INKPEN_tuplet5;
    tupletArray[6] = INKPEN_tuplet6;
    tupletArray[7] = INKPEN_tuplet7;
    tupletArray[8] = INKPEN_tuplet8;
    tupletArray[9] = INKPEN_tuplet9;
    
}
- (void)loadMaestroGlyphs
{
    CGTuplet0[0] = MAES_tuplet0;
    CGTuplet1[0] = MAES_tuplet1;
    CGTuplet2[0] = MAES_tuplet2;
    CGTuplet3[0] = MAES_tuplet3;
    CGTuplet4[0] = MAES_tuplet4;
    CGTuplet5[0] = MAES_tuplet5;
    CGTuplet6[0] = MAES_tuplet6;
    CGTuplet7[0] = MAES_tuplet7;
    CGTuplet8[0] = MAES_tuplet8;
    CGTuplet9[0] = MAES_tuplet9;
    tupletArray[0] = MAES_tuplet0;
    tupletArray[1] = MAES_tuplet1;
    tupletArray[2] = MAES_tuplet2;
    tupletArray[3] = MAES_tuplet3;
    tupletArray[4] = MAES_tuplet4;
    tupletArray[5] = MAES_tuplet5;
    tupletArray[6] = MAES_tuplet6;
    tupletArray[7] = MAES_tuplet7;
    tupletArray[8] = MAES_tuplet8;
    tupletArray[9] = MAES_tuplet9;
    CGTS0[0] = MAES_0;
    CGTS1[0] = MAES_1;
    CGTS2[0] = MAES_2;
    CGTS3[0] = MAES_3;
    CGTS4[0] = MAES_4;
    CGTS5[0] = MAES_5;
    CGTS7[0] = MAES_6;
    CGTS8[0] = MAES_7;
    CGTS9[0] = MAES_8;
    tSArray[0] = MAES_0;
    tSArray[1] = MAES_1;
    tSArray[2] = MAES_2;
    tSArray[3] = MAES_3;
    tSArray[4] = MAES_4;
    tSArray[5] = MAES_5;
    tSArray[6] = MAES_6;
    tSArray[7] = MAES_7;
    tSArray[8] = MAES_8;
    tSArray[9] = MAES_9;
    CGDSharp[0] = MAES_dSharp;
    CGSharp[0] = MAES_sharp;
    CGNatural[0] = MAES_natural;
    CGFlat[0] = MAES_flat;
    CGDFlat[0] = MAES_dFlat;
    CGAccBracket[0] = MAES_brLeft;
    CGAccBracket[1] = MAES_space;
    CGAccBracket[2] = MAES_space;
    CGAccBracket[3] = MAES_space;
    CGAccBracket[4] = MAES_brRight;
    CGAccBracketWide[0] = MAES_brLeft;
    CGAccBracketWide[1] = MAES_space;
    CGAccBracketWide[2] = MAES_space;
    CGAccBracketWide[3] = MAES_space;
    CGAccBracketWide[4] = MAES_brRight;
    CGTrebleClef[0] = MAES_treble;
    CGAltoClef[0] = MAES_alto;
    CGBassClef[0] = MAES_bass;
    //   CGRepeatDots[0] = MAES_dot;    // FIX - repDots does not exist
    CGAccent[0] = MAES_accent;
    CGTenuto[0] = MAES_tenuto;
    CGHatA[0] = MAES_hatA;
    CGHatB[0] = MAES_hatB;
    CGPlus[0] = MAES_plus;
    CGHarmonic[0] = MAES_harm;
    CGPed[0] = MAES_ped;
    CGPedOff[0] = MAES_pedOff;
    CGSigna[0] = MAES_signa;
    CGCoda[0] = MAES_coda;
    CGUpBow[0] = MAES_upBow;
    CGDownBow[0] = MAES_downBow;
    CGRepeatSign[0] = MAES_repeat;
    CGComma[0] = MAES_comma;
    CGFermataA[0] = MAES_fermA;
    CGFermataB[0] = MAES_fermB;
    CGTurn[0] = MAES_turn;
    CGMordent[0] = MAES_mordent;
    CGReverseMordent[0] = MAES_rMord;
    CGTrill[0] = MAES_trill;
    CGWiggle[0] = MAES_wiggle;
    CGOctA[0] = MAES_octA;
    CGOctB[0] = MAES_octB;
    CGArp[0] = MAES_arp;
    CGCommonTime[0] = MAES_common;
    CGCutTime[0] = MAES_cut;
    CGFFFF[0] = MAES_ffff;
    CGFFF[0] = MAES_fff;
    CGFF[0] = MAES_ff;
    CGF[0] = MAES_f;
    CGMF[0] = MAES_mf;
    CGMP[0] = MAES_mp;
    CGP[0] = MAES_p;
    CGPP[0] = MAES_pp;
    CGPPP[0] = MAES_ppp;
    CGPPPP[0] = MAES_pppp;
    CGFZ[0] = MAES_fz;
    CGSF[0] = MAES_sf;
    CGZ[0] = MAES_z;
    CGDoubleWholeNote[0] = MAES_dWhole;
    CGWholeNote[0] = MAES_whole;
    CGHalfNote[0] = MAES_hHead;     // does not exist
    CGQuarterNote[0] = MAES_qHead; // does not exist
    CGEighthNote[0] = MAES_qHead; // does not exist
    CGSixteenthNote[0] = MAES_qHead; // does not exist
    CGThirtyNote[0] = MAES_qHead; // does not exist
    CGSixtyNote[0] = MAES_qHead;    // does not exist
    CGHalfHead[0] = MAES_hHead;
    CGQuarterHead[0] = MAES_qHead;
    CGDiamondHead[0] = MAES_dia;
    CGSDiamondHead[0] = MAES_sDiaHead;
    CGODiamondHead[0] = MAES_oDiaHead;
    CGEFlagDown[0] = MAES_eFlagDown;
    CGEFlagUp[0] = MAES_eFlagUp;
    CGSFlagDown[0] = MAES_sFlagDown;
    CGSFlagUp[0] = MAES_sFlagUp;
    CGExtFlagDown[0] = MAES_extFlagB;
    CGExtFlagUp[0] = MAES_extFlagA;
    CGDot[0] = MAES_dot;
    CGBrackStart[0] = MAES_brLeft;
    CGBrackEnd[0] = MAES_brRight;
    CGDoubleWholeRest[0] = MAES_dRest;
    CGDoubleWholeRest[1] = MAES_dRest;
    CGWholeRest[0] = MAES_wRest;
    CGHalfRest[0] = MAES_wRest;
    CGQuarterRest[0] = MAES_qRest;
    CGEighthRest[0] = MAES_eRest;
    CGSixteenthRest[0] = MAES_sRest;
    CGThirtyRest[0] = MAES_tRest;
    CGSixtyRest[0] = MAES_xRest;
    CG128Rest[0] = MAES_oRest;
    CGQuarterNoteStem[0] = MAES_qHead;
    CGQuarterNoteStem[1] = MAES_stem;
    CGHalfNoteStem[0] = MAES_hHead;
    CGHalfNoteStem[1] = MAES_stem;
}
- (void)loadMaestroWideGlyphs
{
    CGTuplet0[0] = MAESW_tuplet0;
    CGTuplet1[0] = MAESW_tuplet1;
    CGTuplet2[0] = MAESW_tuplet2;
    CGTuplet3[0] = MAESW_tuplet3;
    CGTuplet4[0] = MAESW_tuplet4;
    CGTuplet5[0] = MAESW_tuplet5;
    CGTuplet6[0] = MAESW_tuplet6;
    CGTuplet7[0] = MAESW_tuplet7;
    CGTuplet8[0] = MAESW_tuplet8;
    CGTuplet9[0] = MAESW_tuplet9;
    tupletArray[0] = MAESW_tuplet0;
    tupletArray[1] = MAESW_tuplet1;
    tupletArray[2] = MAESW_tuplet2;
    tupletArray[3] = MAESW_tuplet3;
    tupletArray[4] = MAESW_tuplet4;
    tupletArray[5] = MAESW_tuplet5;
    tupletArray[6] = MAESW_tuplet6;
    tupletArray[7] = MAESW_tuplet7;
    tupletArray[8] = MAESW_tuplet8;
    tupletArray[9] = MAESW_tuplet9;
    CGTS0[0] = MAESW_0;
    CGTS1[0] = MAESW_1;
    CGTS2[0] = MAESW_2;
    CGTS3[0] = MAESW_3;
    CGTS4[0] = MAESW_4;
    CGTS5[0] = MAESW_5;
    CGTS7[0] = MAESW_6;
    CGTS8[0] = MAESW_7;
    CGTS9[0] = MAESW_8;
    tSArray[0] = MAESW_0;
    tSArray[1] = MAESW_1;
    tSArray[2] = MAESW_2;
    tSArray[3] = MAESW_3;
    tSArray[4] = MAESW_4;
    tSArray[5] = MAESW_5;
    tSArray[6] = MAESW_6;
    tSArray[7] = MAESW_7;
    tSArray[8] = MAESW_8;
    tSArray[9] = MAESW_9;
    CGDSharp[0] = MAESW_dSharp;
    CGSharp[0] = MAESW_sharp;
    CGNatural[0] = MAESW_natural;
    CGFlat[0] = MAESW_flat;
    CGDFlat[0] = MAESW_dFlat;
    CGAccBracket[0] = MAESW_brLeft;
    CGAccBracket[1] = MAESW_space;
    CGAccBracket[2] = MAESW_space;
    CGAccBracket[3] = MAESW_space;
    CGAccBracket[4] = MAESW_brRight;
    CGAccBracketWide[0] = MAESW_brLeft;
    CGAccBracketWide[1] = MAESW_space;
    CGAccBracketWide[2] = MAESW_space;
    CGAccBracketWide[3] = MAESW_space;
    CGAccBracketWide[4] = MAESW_brRight;
    CGTrebleClef[0] = MAESW_treble;
    CGAltoClef[0] = MAESW_alto;
    CGBassClef[0] = MAESW_bass;
    //   CGRepeatDots[0] = MAESW_dot;    // FIX - repDots does not exist
    CGAccent[0] = MAESW_accent;
    CGTenuto[0] = MAESW_tenuto;
    CGHatA[0] = MAESW_hatA;
    CGHatB[0] = MAESW_hatB;
    CGPlus[0] = MAESW_plus;
    CGHarmonic[0] = MAESW_harm;
    CGPed[0] = MAESW_ped;
    CGPedOff[0] = MAESW_pedOff;
    CGSigna[0] = MAESW_signa;
    CGCoda[0] = MAESW_coda;
    CGUpBow[0] = MAESW_upBow;
    CGDownBow[0] = MAESW_downBow;
    CGRepeatSign[0] = MAESW_repeat;
    CGComma[0] = MAESW_comma;
    CGFermataA[0] = MAESW_fermA;
    CGFermataB[0] = MAESW_fermB;
    CGTurn[0] = MAESW_turn;
    CGMordent[0] = MAESW_mordent;
    CGReverseMordent[0] = MAESW_rMord;
    CGTrill[0] = MAESW_trill;
    CGWiggle[0] = MAESW_wiggle;
    CGOctA[0] = MAESW_octA;
    CGOctB[0] = MAESW_octB;
    CGArp[0] = MAESW_arp;
    CGCommonTime[0] = MAESW_common;
    CGCutTime[0] = MAESW_cut;
    CGFFFF[0] = MAESW_ffff;
    CGFFF[0] = MAESW_fff;
    CGFF[0] = MAESW_ff;
    CGF[0] = MAESW_f;
    CGMF[0] = MAESW_mf;
    CGMP[0] = MAESW_mp;
    CGP[0] = MAESW_p;
    CGPP[0] = MAESW_pp;
    CGPPP[0] = MAESW_ppp;
    CGPPPP[0] = MAESW_pppp;
    CGFZ[0] = MAESW_fz;
    CGSF[0] = MAESW_sf;
    CGZ[0] = MAESW_z;
    CGDoubleWholeNote[0] = MAESW_dWhole;
    CGWholeNote[0] = MAESW_whole;
    CGHalfNote[0] = MAESW_hHead;     // does not exist
    CGQuarterNote[0] = MAESW_qHead; // does not exist
    CGEighthNote[0] = MAESW_qHead; // does not exist
    CGSixteenthNote[0] = MAESW_qHead; // does not exist
    CGThirtyNote[0] = MAESW_qHead; // does not exist
    CGSixtyNote[0] = MAESW_qHead;    // does not exist
    CGHalfHead[0] = MAESW_hHead;
    CGQuarterHead[0] = MAESW_qHead;
    CGDiamondHead[0] = MAESW_dia;
    CGSDiamondHead[0] = MAESW_sDiaHead;
    CGODiamondHead[0] = MAESW_oDiaHead;
    CGEFlagDown[0] = MAESW_eFlagDown;
    CGEFlagUp[0] = MAESW_eFlagUp;
    CGSFlagDown[0] = MAESW_sFlagDown;
    CGSFlagUp[0] = MAESW_sFlagUp;
    CGExtFlagDown[0] = MAESW_extFlagB;
    CGExtFlagUp[0] = MAESW_extFlagA;
    CGDot[0] = MAESW_dot;
    CGBrackStart[0] = MAESW_brLeft;
    CGBrackEnd[0] = MAESW_brRight;
    CGDoubleWholeRest[0] = MAESW_dRest;
    CGDoubleWholeRest[1] = MAESW_dRest;
    CGWholeRest[0] = MAESW_wRest;
    CGHalfRest[0] = MAESW_wRest;
    CGQuarterRest[0] = MAESW_qRest;
    CGEighthRest[0] = MAESW_eRest;
    CGSixteenthRest[0] = MAESW_sRest;
    CGThirtyRest[0] = MAESW_tRest;
    CGSixtyRest[0] = MAESW_xRest;
    CG128Rest[0] = MAESW_oRest;
    CGQuarterNoteStem[0] = MAESW_qHead;
    CGQuarterNoteStem[1] = MAESW_stem;
    CGHalfNoteStem[0] = MAESW_hHead;
    CGHalfNoteStem[1] = MAESW_stem;
}

- (void)loadJazzGlyphs
{
    CGTuplet0[0] = JAZ_tuplet0;
    CGTuplet1[0] = JAZ_tuplet1;
    CGTuplet2[0] = JAZ_tuplet2;
    CGTuplet3[0] = JAZ_tuplet3;
    CGTuplet4[0] = JAZ_tuplet4;
    CGTuplet5[0] = JAZ_tuplet5;
    CGTuplet6[0] = JAZ_tuplet6;
    CGTuplet7[0] = JAZ_tuplet7;
    CGTuplet8[0] = JAZ_tuplet8;
    CGTuplet9[0] = JAZ_tuplet9;
    CGTS0[0] = JAZ_0;
    CGTS1[0] = JAZ_1;
    CGTS2[0] = JAZ_2;
    CGTS3[0] = JAZ_3;
    CGTS4[0] = JAZ_4;
    CGTS5[0] = JAZ_5;
    CGTS7[0] = JAZ_6;
    CGTS8[0] = JAZ_7;
    CGTS9[0] = JAZ_8;
    tSArray[0] = JAZ_0;
    tSArray[1] = JAZ_1;
    tSArray[2] = JAZ_2;
    tSArray[3] = JAZ_3;
    tSArray[4] = JAZ_4;
    tSArray[5] = JAZ_5;
    tSArray[6] = JAZ_6;
    tSArray[7] = JAZ_7;
    tSArray[8] = JAZ_8;
    tSArray[9] = JAZ_9;
    tupletArray[0] = JAZ_tuplet0;
    tupletArray[1] = JAZ_tuplet1;
    tupletArray[2] = JAZ_tuplet2;
    tupletArray[3] = JAZ_tuplet3;
    tupletArray[4] = JAZ_tuplet4;
    tupletArray[5] = JAZ_tuplet5;
    tupletArray[6] = JAZ_tuplet6;
    tupletArray[7] = JAZ_tuplet7;
    tupletArray[8] = JAZ_tuplet8;
    tupletArray[9] = JAZ_tuplet9;
    CGDSharp[0] = JAZ_dSharp;
    CGSharp[0] = JAZ_sharp;
    CGNatural[0] = JAZ_natural;
    CGFlat[0] = JAZ_flat;
    CGDFlat[0] = JAZ_dFlat;
    CGAccBracket[0] = JAZ_brLeft;
    CGAccBracket[1] = JAZ_space2;
    CGAccBracket[2] = JAZ_space2;
    CGAccBracket[3] = JAZ_space2;
    CGAccBracket[4] = JAZ_brRight;
    CGAccBracketWide[0] = JAZ_brLeft;
    CGAccBracketWide[1] = JAZ_space2;
    CGAccBracketWide[2] = JAZ_space2;
    CGAccBracketWide[3] = JAZ_space2;
    CGAccBracketWide[4] = JAZ_brRight;
    CGTrebleClef[0] = JAZ_treble;
    CGAltoClef[0] = JAZ_alto;
    CGBassClef[0] = JAZ_bass;
    //    CGRepeatDots[0] = JAZ_dot;    // FIX - does not exist
    CGAccent[0] = JAZ_accent;
    CGTenuto[0] = JAZ_tenuto;
    CGHatA[0] = JAZ_hatA;
    CGHatB[0] = JAZ_hatB;
    CGPlus[0] = JAZ_plus;
    CGHarmonic[0] = JAZ_harm;
    CGPed[0] = JAZ_ped;
    CGPedOff[0] = JAZ_pedOff;
    CGSigna[0] = JAZ_signa;
    CGCoda[0] = JAZ_coda;
    CGUpBow[0] = JAZ_hatB;    // FIX - upBow does not exist
    CGDownBow[0] = JAZ_downBow;
    CGRepeatSign[0] = JAZ_repeat;
    CGComma[0] = JAZ_comma;
    CGFermataA[0] = JAZ_fermA;
    CGFermataB[0] = JAZ_fermB;
    CGTurn[0] = JAZ_turn;
    CGMordent[0] = JAZ_mordent;
    CGReverseMordent[0] = JAZ_rMord;
    CGTrill[0] = JAZ_trill;
    CGWiggle[0] = JAZ_wiggle;
    CGOctA[0] = JAZ_octA;
    CGOctB[0] = JAZ_octB;
    CGArp[0] = JAZ_arp;
    CGCommonTime[0] = JAZ_common;
    CGCutTime[0] = JAZ_cut;
    CGFFFF[0] = JAZ_ffff;
    CGFFF[0] = JAZ_fff;
    CGFF[0] = JAZ_ff;
    CGF[0] = JAZ_f;
    CGMF[0] = JAZ_mf;
    CGMP[0] = JAZ_mp;
    CGP[0] = JAZ_p;
    CGPP[0] = JAZ_pp;
    CGPPP[0] = JAZ_ppp;
    CGPPPP[0] = JAZ_pppp;
    CGFZ[0] = JAZ_fz;
    CGSF[0] = JAZ_sf;
    CGZ[0] = JAZ_z;
    CGDoubleWholeNote[0] = JAZ_dWhole;
    CGWholeNote[0] = JAZ_whole;
    CGHalfNote[0] = JAZ_hUp;
    CGQuarterNote[0] = JAZ_qUp;
    CGEighthNote[0] = JAZ_eUp;
    CGSixteenthNote[0] = JAZ_sUp;
    CGThirtyNote[0] = JAZ_sUp;    // does not exist
    CGSixtyNote[0] = JAZ_sUp;    // does not exist
    CGHalfHead[0] = JAZ_hHead;
    CGQuarterHead[0] = JAZ_qHead;
    CGDiamondHead[0] = JAZ_dia;
    CGSDiamondHead[0] = JAZ_oDiaHead;    // does not exist
    CGODiamondHead[0] = JAZ_oDiaHead;
    CGEFlagDown[0] = JAZ_eFlagDown;
    CGEFlagUp[0] = JAZ_eFlagUp;
    CGSFlagDown[0] = JAZ_sFlagDown;
    CGSFlagUp[0] = JAZ_sFlagUp;
    CGExtFlagDown[0] = JAZ_extFlagB;
    CGExtFlagUp[0] = JAZ_extFlagA;
    CGDot[0] = JAZ_dot;
    CGBrackStart[0] = JAZ_brLeft;
    CGBrackEnd[0] = JAZ_brRight;
     CGDoubleWholeRest[0] = JAZ_dRest;
    CGDoubleWholeRest[1] = JAZ_dRest;
    CGWholeRest[0] = JAZ_wRest;
    CGHalfRest[0] = JAZ_wRest;
    CGQuarterRest[0] = JAZ_qRest;
    CGEighthRest[0] = JAZ_eRest;
    CGSixteenthRest[0] = JAZ_sRest;
    CGThirtyRest[0] = JAZ_tRest;
    CGSixtyRest[0] = JAZ_xRest;
    CG128Rest[0] = JAZ_oRest;
    CGQuarterNoteStem[0] =  JAZ_qUp;
    CGQuarterNoteStem[1] = 0;
    CGHalfNoteStem[0] = JAZ_hUp;
    CGHalfNoteStem[1] = 0;
}

- (void)loadSwingGlyphs
{
    CGTuplet0[0] = SWI_tuplet0;
    CGTuplet1[0] = SWI_tuplet1;
    CGTuplet2[0] = SWI_tuplet2;
    CGTuplet3[0] = SWI_tuplet3;
    CGTuplet4[0] = SWI_tuplet4;
    CGTuplet5[0] = SWI_tuplet5;
    CGTuplet6[0] = SWI_tuplet6;
    CGTuplet7[0] = SWI_tuplet7;
    CGTuplet8[0] = SWI_tuplet8;
    CGTuplet9[0] = SWI_tuplet9;
    CGTS0[0] = SWI_0;
    CGTS1[0] = SWI_1;
    CGTS2[0] = SWI_2;
    CGTS3[0] = SWI_3;
    CGTS4[0] = SWI_4;
    CGTS5[0] = SWI_5;
    CGTS7[0] = SWI_6;
    CGTS8[0] = SWI_7;
    CGTS9[0] = SWI_8;
    tSArray[0] = SWI_0;
    tSArray[1] = SWI_1;
    tSArray[2] = SWI_2;
    tSArray[3] = SWI_3;
    tSArray[4] = SWI_4;
    tSArray[5] = SWI_5;
    tSArray[6] = SWI_6;
    tSArray[7] = SWI_7;
    tSArray[8] = SWI_8;
    tSArray[9] = SWI_9;
    tupletArray[0] = SWI_tuplet0;
    tupletArray[1] = SWI_tuplet1;
    tupletArray[2] = SWI_tuplet2;
    tupletArray[3] = SWI_tuplet3;
    tupletArray[4] = SWI_tuplet4;
    tupletArray[5] = SWI_tuplet5;
    tupletArray[6] = SWI_tuplet6;
    tupletArray[7] = SWI_tuplet7;
    tupletArray[8] = SWI_tuplet8;
    tupletArray[9] = SWI_tuplet9;
    CGDSharp[0] = SWI_dSharp;
    CGSharp[0] = SWI_sharp;
    CGNatural[0] = SWI_natural;
    CGFlat[0] = SWI_flat;
    CGDFlat[0] = SWI_dFlat;
    CGAccBracket[0] = SWI_brLeft;
    CGAccBracket[1] = SWI_space2;
    CGAccBracket[2] = SWI_space2;
    CGAccBracket[3] = SWI_space2;
    CGAccBracket[4] = SWI_brRight;
    CGAccBracketWide[0] = SWI_brLeft;
    CGAccBracketWide[1] = SWI_space2;
    CGAccBracketWide[2] = SWI_space2;
    CGAccBracketWide[3] = SWI_space2;
    CGAccBracketWide[4] = SWI_brRight;
    CGTrebleClef[0] = SWI_treble;
    CGAltoClef[0] = SWI_alto;
    CGBassClef[0] = SWI_bass;
    //    CGRepeatDots[0] = SWI_dot;    // FIX - does not exist
    CGAccent[0] = SWI_accent;
    CGTenuto[0] = SWI_tenuto;
    CGHatA[0] = SWI_hatA;
    CGHatB[0] = SWI_hatB;
    CGPlus[0] = SWI_plus;
    CGHarmonic[0] = SWI_harm;
    CGPed[0] = SWI_ped;
    CGPedOff[0] = SWI_pedOff;
    CGSigna[0] = SWI_signa;
    CGCoda[0] = SWI_coda;
    CGUpBow[0] = SWI_hatB;    // FIX - upBow does not exist
    CGDownBow[0] = SWI_downBow;
    CGRepeatSign[0] = SWI_repeat;
    CGComma[0] = SWI_comma;
    CGFermataA[0] = SWI_fermA;
    CGFermataB[0] = SWI_fermB;
    CGTurn[0] = SWI_turn;
    CGMordent[0] = SWI_mordent;
    CGReverseMordent[0] = SWI_rMord;
    CGTrill[0] = SWI_trill;
    CGWiggle[0] = SWI_wiggle;
    CGOctA[0] = SWI_octA;
    CGOctB[0] = SWI_octB;
    CGArp[0] = SWI_arp;
    CGCommonTime[0] = SWI_common;
    CGCutTime[0] = SWI_cut;
    CGFFFF[0] = SWI_ffff;
    CGFFF[0] = SWI_fff;
    CGFF[0] = SWI_ff;
    CGF[0] = SWI_f;
    CGMF[0] = SWI_mf;
    CGMP[0] = SWI_mp;
    CGP[0] = SWI_p;
    CGPP[0] = SWI_pp;
    CGPPP[0] = SWI_ppp;
    CGPPPP[0] = SWI_pppp;
    CGFZ[0] = SWI_fz;
    CGSF[0] = SWI_sf;
    CGZ[0] = SWI_z;
    CGDoubleWholeNote[0] = SWI_dWhole;
    CGWholeNote[0] = SWI_whole;
    CGHalfNote[0] = SWI_hUp;
    CGQuarterNote[0] = SWI_qUp;
    CGEighthNote[0] = SWI_eUp;
    CGSixteenthNote[0] = SWI_sUp;
    CGThirtyNote[0] = SWI_sUp;    // does not exist
    CGSixtyNote[0] = SWI_sUp;    // does not exist
    CGHalfHead[0] = SWI_hHead;
    CGQuarterHead[0] = SWI_qHead;
    CGDiamondHead[0] = SWI_dia;
    CGSDiamondHead[0] = SWI_oDiaHead;    // does not exist
    CGODiamondHead[0] = SWI_oDiaHead;
    CGEFlagDown[0] = SWI_eFlagDown;
    CGEFlagUp[0] = SWI_eFlagUp;
    CGSFlagDown[0] = SWI_sFlagDown;
    CGSFlagUp[0] = SWI_sFlagUp;
    CGExtFlagDown[0] = SWI_extFlagB;
    CGExtFlagUp[0] = SWI_extFlagA;
    CGDot[0] = SWI_dot;
    CGBrackStart[0] = SWI_brLeft;
    CGBrackEnd[0] = SWI_brRight;
    CGDoubleWholeRest[0] = SWI_dRest;
    CGDoubleWholeRest[1] = SWI_dRest;
    CGWholeRest[0] = SWI_wRest;
    CGHalfRest[0] = SWI_wRest;
    CGQuarterRest[0] = SWI_qRest;
    CGEighthRest[0] = SWI_eRest;
    CGSixteenthRest[0] = SWI_sRest;
    CGThirtyRest[0] = SWI_tRest;
    CGSixtyRest[0] = SWI_xRest;
    CG128Rest[0] = SWI_oRest;
    CGQuarterNoteStem[0] =  SWI_qUp;
    CGQuarterNoteStem[1] = 0;
    CGHalfNoteStem[0] = SWI_hUp;
    CGHalfNoteStem[1] = 0;
}
- (void)newLoadBravuraGlyphs:(NSFont *)font
{
    CGFontRef cgFont = CGFontCreateWithFontName((CFStringRef)font.fontName);
    CGTuplet0[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE880");
    CGTuplet1[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE881");
    CGTuplet2[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE882");
    CGTuplet3[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE883");
    CGTuplet4[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE884");
    CGTuplet5[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE885");
    CGTuplet6[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE886");
    CGTuplet7[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE887");
    CGTuplet8[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE888");
    CGTuplet9[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE889");
     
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
    CGTS0[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE080");
    CGTS1[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE081");
    CGTS2[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE082");
    CGTS3[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE083");
    CGTS4[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE084");
    CGTS5[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE085");
    CGTS6[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE086");
    CGTS7[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE087");
    CGTS8[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE088");
    CGTS9[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE089");
    tSArray[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE080");
    tSArray[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE081");
    tSArray[2] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE082");
    tSArray[3] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE083");
    tSArray[4] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE084");
    tSArray[5] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE085");
    tSArray[6] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE086");
    tSArray[7] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE087");
    tSArray[8] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE088");
    tSArray[9] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE089");
    //ACCIDENTALS
    CGDSharp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE263");
    CGSharp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE262");
    if (CGSharp[0] < OFFSET_ARRAY_SIZE) masterXOffset[CGSharp[0]] = -1.0;
    
    CGNatural[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE261");
    CGFlat[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE260");
    CGDFlat[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE264");
    CGAccBracket[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE26A");
    CGAccBracket[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"space");
    CGAccBracket[2] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"space");
    CGAccBracket[3] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE26B");
    CGAccBracket[4] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"space");
    CGAccBracketWide[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE26A");
    CGAccBracketWide[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"space");
    CGAccBracketWide[2] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"space");
    CGAccBracketWide[3] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"space");
    CGAccBracketWide[4] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE26B");
    if (CGAccBracket[0] < OFFSET_ARRAY_SIZE) masterYOffset[CGAccBracket[0]] = 4.0;
    if (CGAccBracket[3] < OFFSET_ARRAY_SIZE) masterYOffset[CGAccBracket[3]] = 4.0;

    
    CGTrebleClef[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE050");
    if (CGTrebleClef[0] < OFFSET_ARRAY_SIZE) masterYOffset[CGTrebleClef[0]] = 6.0;
    
    CGAltoClef[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE05C");
    if (CGAltoClef[0] < OFFSET_ARRAY_SIZE) masterYOffset[CGAltoClef[0]] = 12.0;
    
    CGBassClef[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE062");
    if (CGBassClef[0] < OFFSET_ARRAY_SIZE) masterYOffset[CGBassClef[0]] = 18.0;
    

    CGPed[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE650");
    if (CGPed[0] < OFFSET_ARRAY_SIZE) {
        masterYOffset[CGPed[0]] = -3.0;
        masterXOffset[CGPed[0]] = -6.0;
    }
    else NSLog(@"ERROR");
    CGPedOff[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE655");
    if (CGPedOff[0] < OFFSET_ARRAY_SIZE) masterYOffset[CGPedOff[0]] = -1.0;
    
    CGSigna[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE047");
    if (CGSigna[0] < OFFSET_ARRAY_SIZE) masterYOffset[CGSigna[0]] = -8.0;
    
    CGCoda[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE048");
    if (CGCoda[0] < OFFSET_ARRAY_SIZE) {
        masterYOffset[CGCoda[0]] = -5.0;
        masterXOffset[CGCoda[0]] = -3.0;
    }
    CGUpBow[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE612");
    CGDownBow[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE610");
    CGRepeatSign[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE500");
    if (CGRepeatSign[0] < OFFSET_ARRAY_SIZE) masterYOffset[CGRepeatSign[0]] = 3.0;

    CGComma[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE4CE");
    if (CGComma[0] < OFFSET_ARRAY_SIZE) masterYOffset[CGRepeatSign[0]] = 0.5;

    CGFermataA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE4C0");
    CGFermataB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE4C1");
    CGTurn[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE567");
    CGMordent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE56C");
    CGReverseMordent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE56D");
    if (CGReverseMordent[0] < OFFSET_ARRAY_SIZE) masterYOffset[CGReverseMordent[0]] = -1.0;

    CGTrill[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE566");
    
    CGWiggle[0] =  CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE59D");
    CGOctA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE511");
    if (CGOctA[0] < OFFSET_ARRAY_SIZE) masterXOffset[CGOctA[0]] = -2.0;

    CGOctB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE51C");
    if (CGOctB[0] < OFFSET_ARRAY_SIZE) masterXOffset[CGOctB[0]] = -2.0;

    CGArp[0] = SCR_arp;
    
    CGCommonTime[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE08A");
    CGCutTime[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE08B");
    
    CGFFFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE531");
    if (CGFFFF[0] < OFFSET_ARRAY_SIZE) {
         masterXOffset[CGFFFF[0]] = -1.0;
         masterYOffset[CGFFFF[0]] = 1.0;
     }
    CGFFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE530");
    if (CGFFF[0] < OFFSET_ARRAY_SIZE) {
        masterXOffset[CGFFF[0]] = -1.0;
    }
    CGFF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE52F");
    if (CGFF[0] < OFFSET_ARRAY_SIZE) {
        masterXOffset[CGFF[0]] = -1.0;
        masterYOffset[CGFFFF[0]] = 1.0;
    }
    CGF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE522");
    if (CGF[0] < OFFSET_ARRAY_SIZE) masterXOffset[CGF[0]] = -1.0;
    
    CGMF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE52D");
    if (CGMF[0] < OFFSET_ARRAY_SIZE) masterYOffset[CGMF[0]] = -0.5;

    CGMP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE52C");

    CGP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE520");
    CGPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE52B");
    CGPPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE52A");
    CGPPPP[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE529");
    if (CGPPPP[0] < OFFSET_ARRAY_SIZE) {
        masterYOffset[CGPPPP[0]] = 0.0;
        masterXOffset[CGPPPP[0]] = 0.0;
    }
    CGFZ[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE535");
    if (CGFZ[0] < OFFSET_ARRAY_SIZE) masterXOffset[CGFZ[0]] = 2.5;

    CGSF[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE536");
    CGZ[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE525");
    if (CGZ[0] < OFFSET_ARRAY_SIZE) masterXOffset[CGZ[0]] = 0.5;

    CGDoubleWholeNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE1D0");
    CGDoubleWholeNote[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE1D0");
 
    CGWholeNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE1D2");

    CGHalfNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE1D3");

    CGQuarterNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE1D5");
 
    CGEighthNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE1D7");
    
    CGSixteenthNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE1D9");

    CGThirtyNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE1DB");

    CGSixtyNote[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE1DD");

    CGHalfHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE0A3");
    
    CGQuarterHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE0A4");

    CGDiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE0D9");
    if (CGDiamondHead[0] < OFFSET_ARRAY_SIZE) masterXOffset[CGDiamondHead[0]] = 1.5;
    CGSDiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE0DB");
    if (CGSDiamondHead[0] < OFFSET_ARRAY_SIZE) masterXOffset[CGSDiamondHead[0]] = 1.5;
    CGODiamondHead[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE0DD");
    if (CGODiamondHead[0] < OFFSET_ARRAY_SIZE) masterXOffset[CGODiamondHead[0]] = 1.5;

    CGEFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE241");
    if (CGEFlagDown[0] < OFFSET_ARRAY_SIZE) masterYOffset[CGEFlagDown[0]] = -18.0;
    
    CGEFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE240");
    if (CGEFlagUp[0] < OFFSET_ARRAY_SIZE) {
        masterXOffset[CGEFlagUp[0]] = 7.2;
        masterYOffset[CGEFlagUp[0]] = 18.0;
    }
    CGSFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE243");
     if (CGSFlagDown[0] < OFFSET_ARRAY_SIZE) masterYOffset[CGSFlagDown[0]] = -18.0;
    
    CGSFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE242");
    if (CGSFlagUp[0] < OFFSET_ARRAY_SIZE) {
        masterXOffset[CGSFlagUp[0]] = 7.2;
        masterYOffset[CGSFlagUp[0]] = 18.0;
    }
    CGExtFlagDown[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE251");
    if (CGExtFlagDown[0] < OFFSET_ARRAY_SIZE) {
        masterXOffset[CGExtFlagDown[0]] = 0.0;
        masterYOffset[CGExtFlagDown[0]] = -1.0;
    }
    CGExtFlagUp[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE250");
    if (CGExtFlagUp[0] < OFFSET_ARRAY_SIZE) {
        masterXOffset[CGExtFlagUp[0]] = 7.2;
        masterYOffset[CGExtFlagUp[0]] = 0.0;
    }
    
    CGDot[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE1E7");
    masterXOffset[CGDot[0]] = 0.0;
    masterYOffset[CGDot[0]] = -1.0;
    
    CGBrackStart[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE26A");

    CGBrackEnd[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE26B");
    
    CGDoubleWholeRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE4E2");
    CGDoubleWholeRest[1] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE4E2");
 
    
    CGWholeRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE4E3");
    if (CGWholeRest[0] < OFFSET_ARRAY_SIZE) masterYOffset[CGWholeRest[0]] = 6.0;
    
    CGHalfRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE4E4");
    if (CGHalfRest[0] < OFFSET_ARRAY_SIZE) masterYOffset[CGHalfRest[0]] = 6.0;
    
    CGQuarterRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE4E5");
    if (CGQuarterRest[0] < OFFSET_ARRAY_SIZE) masterYOffset[CGQuarterRest[0]] = 1.0;

    CGEighthRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE4E6");
    if (CGEighthRest[0] < OFFSET_ARRAY_SIZE) masterYOffset[CGEighthRest[0]] = -2.0;
    
    CGSixteenthRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE4E7");
     if (CGSixteenthRest[0] < OFFSET_ARRAY_SIZE) masterYOffset[CGSixteenthRest[0]] = 4.0;

    CGThirtyRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE4E8");
    if (CGThirtyRest[0] < OFFSET_ARRAY_SIZE) masterYOffset[CGThirtyRest[0]] = 4.0;
    
    CGSixtyRest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE4E9");
     if (CGSixtyRest[0] < OFFSET_ARRAY_SIZE) masterYOffset[CGSixtyRest[0]] = 9.0;

    CG128Rest[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE4EA");
    if (CG128Rest[0] < OFFSET_ARRAY_SIZE) masterYOffset[CG128Rest[0]] = 9.0;

    CGQuarterNoteStem[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE1D5");
    CGQuarterNoteStem[1] = 0;
    CGHalfNoteStem[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE1D3");
    CGHalfNoteStem[1] = 0;
        
    CGAccent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE4A0");
    if (CGAccent[0] < OFFSET_ARRAY_SIZE) masterYOffset[CGAccent[0]] = -1.0;

    CGTenuto[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE4A4");
    if (CGTenuto[0] < OFFSET_ARRAY_SIZE) masterYOffset[CGTenuto[0]] = -1.0;
    
    CGHatA[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE4AC");
    if (CGHatA[0] < OFFSET_ARRAY_SIZE) masterYOffset[CGHatA[0]] = 2.0;
    
    CGHatB[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE4AD");
    if (CGHatB[0] < OFFSET_ARRAY_SIZE) masterYOffset[CGHatB[0]] = 6.0;

    CGPlus[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE2ED");
    if (CGPlus[0] < OFFSET_ARRAY_SIZE) masterYOffset[CGPlus[0]] = -1.0;
    CGHarmonic[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE614");
    if (CGHarmonic[0] < OFFSET_ARRAY_SIZE) {
    masterYOffset[CGHarmonic[0]] = -1.5;
    masterXOffset[CGHarmonic[0]] = -0.5;
    }
//    CGAccentDot[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE4B0");
//    if (CGAccentDot[0] < OFFSET_ARRAY_SIZE) masterYOffset[CGAccentDot[0]] = -2.0;
        
//    CGDotAccent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE4B1");
//    if (CGDotAccent[0] < OFFSET_ARRAY_SIZE) masterYOffset[CGDotAccent[0]] = 8.0;
        
        
//    CGTenutoDot[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE4B4");
//     if (CGTenutoDot[0] < OFFSET_ARRAY_SIZE) masterYOffset[CGTenutoDot[0]] = 10.0;
    
//    CGDotTenuto[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE4B5");
//    if (CGDotTenuto[0] < OFFSET_ARRAY_SIZE) masterYOffset[CGDotTenuto[0]] = 20.0;

//    CGAccentTen[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE4B2");
//    if (CGAccentTen[0] < OFFSET_ARRAY_SIZE) masterYOffset[CGAccentTen[0]] = -16.0;
    
//    CGTenAccent[0] = CGFontGetGlyphWithGlyphName(cgFont, (CFStringRef)@"uniE4B3");
//    if (CGTenAccent[0] < OFFSET_ARRAY_SIZE) masterYOffset[CGTenAccent[0]] = -5.0;
    

}



#endif /* loadGlyphs_h */
