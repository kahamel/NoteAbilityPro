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

void loadScriabinGlyphs(void);
void loadSonataGlyphs(void);
void loadPetrucciGlyphs(void);
void loadEngraverGlyphs(void);
void loadJazzGlyphs(void);
void loadSwingGlyphs(void);
void loadMaestroGlyphs(void);
void loadMaestroWideGlyphs(void);
void loadOpusGlyphs(void);
void loadInkpenGlyphs(void);
void loadSonataStdGlyphs(void);
void loadInkpenTuplets(void);
void loadOldScriabinGlyphs(void);
void newLoadSonataGlyphs(NSFont *tFont);
void newLoadJazzGlyphs(NSFont *tFont);
void newLoadSwingGlyphs(NSFont *tFont);
void newLoadEngraverGlyphs(NSFont *tFont);
void newLoadPetrucciGlyphs(NSFont *tFont);
void newLoadMaestroGlyphs(NSFont *tFont);
void newLoadMaestroWideGlyphs(NSFont *tFont);
void newLoadOpusGlyphs(NSFont *tFont);
void newLoadInkpenGlyphs(NSFont *tFont);
void newLoadSonataStdGlyphs(NSFont *tFont);
void newLoadBroadwayGlyphs(NSFont *tFont);
void newLoadViennaGlyphs(NSFont *tFont);
void newLoadBravuraGlyphs(NSFont *tFont);

#define ACC_BRACK_OFFSETX (pSize * .25)
#define ACC_BRACK_OFFSETY (pSize / 5.5)
#define BASIC_GLYPH_OFFSET 29
#define CGTuplet0Value 149
#define CGTuplet1Value 153
#define CGTuplet2Value 138
#define CGTuplet3Value 132
#define CGTuplet4Value 131
#define CGTuplet5Value 143
#define CGTuplet6Value 133
#define CGTuplet7Value 134
#define CGTuplet8Value 147
#define CGTuplet9Value 148
#define WIGGLE 96

#import "fontEnums.h"

/** THESE ARE THE ARRAYS OF GLYPH VALUES FOR VARIOUS FONTS  **/
//SONATA FONT ENCODING

/****** GLYPH DEFINITIONS ********/
CGGlyph CGTuplet0[2] = {SCR_tuplet0, 0};
CGGlyph CGTuplet1[2] = {SCR_tuplet1, 0};
CGGlyph CGTuplet2[2] = {SCR_tuplet2, 0};
CGGlyph CGTuplet3[2] = {SCR_tuplet3, 0};
CGGlyph CGTuplet4[2] = {SCR_tuplet4, 0};
CGGlyph CGTuplet5[2] = {SCR_tuplet5, 0};
CGGlyph CGTuplet6[2] = {SCR_tuplet6, 0};
CGGlyph CGTuplet7[2] = {SCR_tuplet7, 0};
CGGlyph CGTuplet8[2] = {SCR_tuplet8, 0};
CGGlyph CGTuplet9[2] = {SCR_tuplet9, 0};
CGGlyph CGTS0[2] = {SCR_0, 0};
CGGlyph CGTS1[2] = {SCR_1, 0};
CGGlyph CGTS2[2] = {SCR_2, 0};
CGGlyph CGTS3[2] = {SCR_3, 0};
CGGlyph CGTS4[2] = {SCR_4, 0};
CGGlyph CGTS5[2] = {SCR_5, 0};
CGGlyph CGTS6[2] = {SCR_6, 0};
CGGlyph CGTS7[2] = {SCR_7, 0};
CGGlyph CGTS8[2] = {SCR_8, 0};
CGGlyph CGTS9[2] = {SCR_9, 0};

CGGlyph tupletArray[10] = {SCR_tuplet0, SCR_tuplet1, SCR_tuplet2, SCR_tuplet3, SCR_tuplet4,
        SCR_tuplet5, SCR_tuplet6, SCR_tuplet7, SCR_tuplet8, SCR_tuplet9};
        
CGGlyph tSArray[10] = {SCR_0, SCR_1, SCR_2, SCR_3, SCR_4, SCR_5, SCR_6, SCR_7, SCR_8, SCR_9};


CGGlyph CGDSharp[2] = {SCR_dSharp, 0};
CGGlyph CGSharp[2] = {SCR_sharp, 0};
CGGlyph CGNatural[2] = {SCR_natural, 0};
CGGlyph CGFlat[2] = {SCR_flat, 0};
CGGlyph CGDFlat[2] = {SCR_dFlat, 0};
CGGlyph CGAccBracket[6] = {SCR_brLeft,SCR_space,SCR_space,SCR_brRight, SCR_space, 0};
CGGlyph CGAccBracketWide[6] = {SCR_brLeft,SCR_space,SCR_space, SCR_space, SCR_brRight, 0};

CGGlyph CGTrebleClef[2] = {SCR_treble, 0};
CGGlyph CGAltoClef[2] = {SCR_alto, 0};
CGGlyph CGBassClef[2] = {SCR_bass, 0};

CGGlyph CGRepeatDots[2] = {SCR_repDots, 0};

CGGlyph CGAccent[2] = {SCR_accent, 0};
CGGlyph CGTenuto[2] = {SCR_tenuto, 0};
CGGlyph CGHatA[2] = {SCR_hatA, 0};
CGGlyph CGHatB[2] = {SCR_hatB, 0};
CGGlyph CGPlus[2] = {SCR_plus, 0};
CGGlyph CGHarmonic[2] = {SCR_harm, 0};

CGGlyph CGPed[2] = {SCR_ped, 0};
CGGlyph CGPedOff[2] = {SCR_pedOff, 0};
CGGlyph CGSigna[2] = {SCR_signa, 0};
CGGlyph CGCoda[2] = {SCR_coda, 0};
CGGlyph CGUpBow[2] = {SCR_upBow, 0};
CGGlyph CGDownBow[2] = {SCR_downBow, 0};
CGGlyph CGRepeatSign[2] = {SCR_repeat, 0};
CGGlyph CGComma[2] = {SCR_comma, 0};
CGGlyph CGFermataA[2] = {SCR_fermA, 0};
CGGlyph CGFermataB[2] = {SCR_fermB, 0};
CGGlyph CGTurn[2] = {SCR_turn, 0};
CGGlyph CGMordent[2] = {SCR_mordent, 0};
CGGlyph CGReverseMordent[2] = {SCR_rMord, 0};
CGGlyph CGTrill[2] = {SCR_trill, 0}; 	//!!!!!
CGGlyph CGWiggle[2] = {SCR_wiggle, 0};
CGGlyph CGOctA[2] = {SCR_octA, 0};
CGGlyph CGOctB[2] = {SCR_octB, 0};
CGGlyph CGArp[2] = {SCR_arp, 0};
CGGlyph CGCommonTime[2] = {SCR_common, 0};
CGGlyph CGCutTime[2] = {SCR_cut, 0};
CGGlyph CGFifteen[2] = {SCR_fifteen, 0};

CGGlyph CGFFFF[2] = {SCR_ffff, 0};
CGGlyph CGFFF[2] = {SCR_fff, 0};
CGGlyph CGFF[2] = {SCR_ff, 0};
CGGlyph CGF[2] = {SCR_f, 0};
CGGlyph CGMF[2] = {SCR_mf, 0};
CGGlyph CGMP[2] = {SCR_mp, 0};
CGGlyph CGP[2] = {SCR_p, 0};
CGGlyph CGPP[2] = {SCR_pp, 0};
CGGlyph CGPPP[2] = {SCR_ppp, 0};
CGGlyph CGPPPP[2] = {SCR_pppp, 0};
CGGlyph CGFZ[2] = {SCR_fz, 0};
CGGlyph CGSF[2] = {SCR_sf, 0};
CGGlyph CGZ[2] = {SCR_z, 0};

/*** THESE ARED USED FOR THE DYNAMICS in these font *******/

CGGlyph OPUSFFFF[5] = {OPUS_f,OPUS_f,OPUS_f,OPUS_f,0};
CGGlyph OPUSFFF[4] = {OPUS_f,OPUS_f,OPUS_f,0};
CGGlyph OPUSFF[3] = {OPUS_f,OPUS_f,0};
CGGlyph OPUSF[2] = {OPUS_f,0};
CGGlyph OPUSP[2] = {OPUS_p,0};
CGGlyph OPUSPP[3] = {OPUS_p, OPUS_p,0};
CGGlyph OPUSPPP[4] = {OPUS_p, OPUS_p, OPUS_p, 0};
CGGlyph OPUSPPPP[5] = {OPUS_p, OPUS_p, OPUS_p, OPUS_p, 0};
CGGlyph OPUSMP[3] = {OPUS_m, OPUS_p,0};
CGGlyph OPUSMF[3] = {OPUS_m, OPUS_f,0};
CGGlyph OPUSFZ[3] = {OPUS_f, OPUS_z, 0};
CGGlyph OPUSSF[3] = {OPUS_s, OPUS_f, 0};
CGGlyph OPUSZ[2] = {OPUS_z, 0};
CGGlyph OPUSFP[3] = {OPUS_f, OPUS_p, 0};
CGGlyph OPUSFFP[4] = {OPUS_f, OPUS_f, OPUS_p, 0};
CGGlyph OPUSFFFP[5] = {OPUS_f, OPUS_f, OPUS_f, OPUS_p, 0};
CGGlyph OPUSFPP[4] = {OPUS_f, OPUS_p, OPUS_p, 0};
CGGlyph OPUSFFPP[5] = {OPUS_f, OPUS_f, OPUS_p, OPUS_p, 0};
CGGlyph OPUSFFFPP[6] = {OPUS_f, OPUS_f, OPUS_f, OPUS_p, OPUS_p, 0};
CGGlyph OPUSFPPP[5] = {OPUS_f, OPUS_p, OPUS_p, OPUS_p, 0};
CGGlyph OPUSFFPPP[6] = {OPUS_f, OPUS_f, OPUS_p, OPUS_p, OPUS_p, 0};
CGGlyph OPUSFFFPPP[7] = {OPUS_f, OPUS_f, OPUS_f, OPUS_p, OPUS_p, OPUS_p, 0};
CGGlyph OPUSSFZ[4] = {OPUS_s, OPUS_f, OPUS_z, 0};
CGGlyph OPUSSFP[4] = {OPUS_s, OPUS_f, OPUS_p, 0};
CGGlyph OPUSSFFZ[5] = {OPUS_s, OPUS_f, OPUS_f, OPUS_z, 0};
CGGlyph OPUSSFFP[5] = {OPUS_s, OPUS_f, OPUS_f, OPUS_p, 0};


CGGlyph INKPENFFFF[5] = {INKPEN_f,INKPEN_f,INKPEN_f,INKPEN_f,0};
CGGlyph INKPENFFF[4] = {INKPEN_f,INKPEN_f,INKPEN_f,0};
CGGlyph INKPENFF[3] = {INKPEN_f,INKPEN_f,0};
CGGlyph INKPENF[2] = {INKPEN_f,0};
CGGlyph INKPENP[2] = {INKPEN_p,0};
CGGlyph INKPENPP[3] = {INKPEN_p, INKPEN_p,0};
CGGlyph INKPENPPP[4] = {INKPEN_p, INKPEN_p, INKPEN_p, 0};
CGGlyph INKPENPPPP[5] = {INKPEN_p, INKPEN_p, INKPEN_p, INKPEN_p, 0};
CGGlyph INKPENMP[3] = {INKPEN_m, INKPEN_p,0};
CGGlyph INKPENMF[3] = {INKPEN_m, INKPEN_f,0};
CGGlyph INKPENFZ[3] = {INKPEN_f, INKPEN_z, 0};
CGGlyph INKPENSF[3] = {INKPEN_s, INKPEN_f, 0};
CGGlyph INKPENZ[2] = {INKPEN_z, 0};
CGGlyph INKPENFP[3] = {INKPEN_f, INKPEN_p, 0};
CGGlyph INKPENFFP[4] = {INKPEN_f, INKPEN_f, INKPEN_p, 0};
CGGlyph INKPENFFFP[5] = {INKPEN_f, INKPEN_f, INKPEN_f, INKPEN_p, 0};
CGGlyph INKPENFPP[4] = {INKPEN_f, INKPEN_p, INKPEN_p, 0};
CGGlyph INKPENFFPP[5] = {INKPEN_f, INKPEN_f, INKPEN_p, INKPEN_p, 0};
CGGlyph INKPENFFFPP[6] = {INKPEN_f, INKPEN_f, INKPEN_f, INKPEN_p, INKPEN_p, 0};
CGGlyph INKPENFPPP[5] = {INKPEN_f, INKPEN_p, INKPEN_p, INKPEN_p, 0};
CGGlyph INKPENFFPPP[6] = {INKPEN_f, INKPEN_f, INKPEN_p, INKPEN_p, INKPEN_p, 0};
CGGlyph INKPENFFFPPP[7] = {INKPEN_f, INKPEN_f, INKPEN_f, INKPEN_p, INKPEN_p, INKPEN_p, 0};
CGGlyph INKPENSFZ[4] = {INKPEN_s, INKPEN_f, INKPEN_z, 0};
CGGlyph INKPENSFP[4] = {INKPEN_s, INKPEN_f, INKPEN_p, 0};
CGGlyph INKPENSFFZ[5] = {INKPEN_s, INKPEN_f, INKPEN_f, INKPEN_z, 0};
CGGlyph INKPENSFFP[5] = {INKPEN_s, INKPEN_f, INKPEN_f, INKPEN_p, 0};

/*** THESE ARED USED FOR THE DYNAMICS in these font *******/

CGGlyph CGDoubleWholeNote[2] = {SCR_dWhole, 0};
CGGlyph CGWholeNote[2] = {SCR_whole, 0};
CGGlyph CGHalfNote[2] = {SCR_hUp, 0};
CGGlyph CGQuarterNote[2] = {SCR_qUp, 0};
CGGlyph CGEighthNote[2] = {SCR_eUp, 0};
CGGlyph CGSixteenthNote[2] = {SCR_sUp, 0};
CGGlyph CGThirtyNote[2] = {SCR_tUp, 0};
CGGlyph CGSixtyNote[2] = {SCR_xUp, 0};
CGGlyph CGHalfHead[2] = {SCR_hHead, 0};
CGGlyph CGQuarterHead[2] = {SCR_qHead, 0};
CGGlyph CGDiamondHead[2] = {SCR_dia, 0};
CGGlyph CGSDiamondHead[2] = {SCR_sDiaHead, 0};
CGGlyph CGODiamondHead[2] = {SCR_oDiaHead, 0};
CGGlyph CGEFlagDown[2] = {SCR_eFlagDown, 0};
CGGlyph CGEFlagUp[2] = {SCR_eFlagUp, 0};
CGGlyph CGSFlagDown[2] = {SCR_sFlagDown, 0};
CGGlyph CGSFlagUp[2] = {SCR_sFlagUp, 0};
CGGlyph CGExtFlagDown[2] = {SCR_extFlagB, 0};
CGGlyph CGExtFlagUp[2] = {SCR_extFlagA, 0};
CGGlyph CGDot[2] = {SCR_dot, 0};
CGGlyph CGBrackStart[2] = {SCR_brLeft, 0};
CGGlyph CGBrackEnd[2] = {SCR_brRight, 0};

CGGlyph CGDoubleWholeRest[3] = {SCR_dRest, SCR_dRest, 0};
CGGlyph CGWholeRest[2] = {SCR_wRest, 0};
CGGlyph CGHalfRest[2] = {SCR_wRest, 0};
CGGlyph CGQuarterRest[2] = {SCR_qRest, 0};
CGGlyph CGEighthRest[2] = {SCR_eRest, 0};
CGGlyph CGSixteenthRest[2] = {SCR_sRest, 0};
CGGlyph CGThirtyRest[2] = {SCR_tRest, 0};
CGGlyph CGSixtyRest[2] = {SCR_xRest, 0};
CGGlyph CG128Rest[2] = {SCR_oRest, 0};
CGGlyph CGQuarterNoteStem[3] = {SCR_qHead, SCR_stem, 0};
CGGlyph CGHalfNoteStem[3] = {SCR_hHead, SCR_stem, 0};

CGGlyph CGNatLong[2] = {SCR_nLong, 0};
CGGlyph CGNatWhole[2] = {SCR_nWhole, 0};
CGGlyph CGNatQuarterHead[2] = {SCR_nQHead, 0};
CGGlyph CGNatHalfHead[2] = {SCR_nHHead, 0};
CGGlyph CGNatEFlagUp[2] = {SCR_nEFlagA, 0};
CGGlyph CGNatEFlagDown[2] = {SCR_nEFlagB, 0};
CGGlyph CGNatSFlagUp[2] = {SCR_nSFlagA, 0};
CGGlyph CGNatSFlagDown[2] = {SCR_nSFlagB, 0};
CGGlyph CGNatDot[2] = {SCR_nDot, 0};
CGGlyph CGQFlat[2] = {SCR_qFlat, 0};
CGGlyph CGTQFlat[2] = {SCR_tqFlat, 0};
CGGlyph CGQSharp[2] = {SCR_qSharp, 0};
CGGlyph CGTQSharp[2] = {SCR_tqSharp, 0};
CGGlyph CGNatSharp[2] = {SCR_nSharp, 0};
CGGlyph CGNatNatural[2] = {SCR_nNat, 0};
CGGlyph CGNatFlat[2] = {SCR_nFlat, 0};
CGGlyph CGNatDFlat[3] = {SCR_nFlat, SCR_nFlat, 0};
CGGlyph CGMartinQFlatU[2] = {SCR_marFlU, 0};
CGGlyph CGMartinQFlatD[2] = {SCR_marFlD, 0};
CGGlyph CGMartinQNatU[2] = {SCR_marNatU, 0};
CGGlyph CGMartinQNatD[2] = {SCR_marNatD, 0};
CGGlyph CGMartinQSharpU[2] = {SCR_marShU, 0};
CGGlyph CGMartinQSharpD[2] = {SCR_marShD, 0};

CGGlyph CGAccentDot[2] = {0, 0};
CGGlyph CGDotAccent[2] = {0, 0};
CGGlyph CGAccentTen[2] = {0, 0};
CGGlyph CGTenAccent[2] = {0, 0};
CGGlyph CGTenutoDot[2] = {0, 0};
CGGlyph CGDotTenuto[2] = {0, 0};

/******************/
/******************/
/******************/
/******************/
/******************/
/******************/
void loadOldScriabinGlyphs()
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
	CGNatLong[0] = OLDSCR_nLong;
	CGNatWhole[0] = OLDSCR_nWhole;
	CGNatQuarterHead[0] = OLDSCR_nQHead;
	CGNatHalfHead[0] = OLDSCR_nHHead;
	CGNatEFlagUp[0] = OLDSCR_nEFlagA;
	CGNatEFlagDown[0] = OLDSCR_nEFlagB;
	CGNatSFlagUp[0] = OLDSCR_nSFlagA;
	CGNatSFlagDown[0] = OLDSCR_nSFlagB;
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
/*************************/
void loadScriabinGlyphs()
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
void loadSonataGlyphs()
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
    CGFFFF[0] = SON_ff;	// does not exist
    CGFFF[0] = SON_fff;
    CGFF[0] = SON_ff;
    CGF[0] = SON_f;
    CGMF[0] = SON_mf;
    CGMP[0] = SON_mp;
    CGP[0] = SON_p;
    CGPP[0] = SON_pp;
    CGPPP[0] = SON_ppp;
    CGPPPP[0] = SON_pp;	//does not exist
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

void loadSonataStdGlyphs()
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

void loadPetrucciGlyphs()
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
    CGThirtyNote[0] = PET_sUp;	// does not exist
    CGSixtyNote[0] = PET_sUp;	// does not exist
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
void loadEngraverGlyphs()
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
    CGTrebleClef[0] = ENG_treble;
    CGAccBracketWide[0] = ENG_brLeft;
    CGAccBracketWide[1] = ENG_space;
    CGAccBracketWide[2] = ENG_space;
    CGAccBracketWide[3] = ENG_space;
    CGAccBracketWide[4] = ENG_brRight;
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
    CGHalfNote[0] = ENG_hHead; 	// does not exist
    CGQuarterNote[0] = ENG_qHead; // does not exist
    CGEighthNote[0] = ENG_qHead; // does not exist
    CGSixteenthNote[0] = ENG_qHead; // does not exist
    CGThirtyNote[0] = ENG_qHead; // does not exist
    CGSixtyNote[0] = ENG_qHead;	// does not exist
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
void loadOpusGlyphs()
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
    CGThirtyNote[0] = OPUS_sUp;	// does not exist
    CGSixtyNote[0] = OPUS_sUp;	// does not exist
    CGHalfHead[0] = OPUS_hHead;
    CGQuarterHead[0] = OPUS_qHead;
    CGDiamondHead[0] = OPUS_oDiaHead;
    CGSDiamondHead[0] = OPUS_oDiaHead;	// does not exist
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
void loadInkpenGlyphs()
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
    CGThirtyNote[0] = INKPEN_sUp;	// does not exist
    CGSixtyNote[0] = INKPEN_sUp;	// does not exist
    CGHalfHead[0] = INKPEN_hHead;
    CGQuarterHead[0] = INKPEN_qHead;
    CGDiamondHead[0] = INKPEN_oDiaHead;
    CGSDiamondHead[0] = INKPEN_oDiaHead;	// does not exist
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

void loadInkpenTuplets()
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
void loadMaestroGlyphs()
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
	//   CGRepeatDots[0] = MAES_dot;	// FIX - repDots does not exist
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
    CGHalfNote[0] = MAES_hHead; 	// does not exist
    CGQuarterNote[0] = MAES_qHead; // does not exist
    CGEighthNote[0] = MAES_qHead; // does not exist
    CGSixteenthNote[0] = MAES_qHead; // does not exist
    CGThirtyNote[0] = MAES_qHead; // does not exist
    CGSixtyNote[0] = MAES_qHead;	// does not exist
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
void loadMaestroWideGlyphs()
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
	//   CGRepeatDots[0] = MAESW_dot;	// FIX - repDots does not exist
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
    CGHalfNote[0] = MAESW_hHead; 	// does not exist
    CGQuarterNote[0] = MAESW_qHead; // does not exist
    CGEighthNote[0] = MAESW_qHead; // does not exist
    CGSixteenthNote[0] = MAESW_qHead; // does not exist
    CGThirtyNote[0] = MAESW_qHead; // does not exist
    CGSixtyNote[0] = MAESW_qHead;	// does not exist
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

void loadJazzGlyphs()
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
    CGAccBracketWide[1] = JAZ_space;
    CGAccBracketWide[2] = JAZ_space;
    CGAccBracketWide[3] = JAZ_space;
    CGAccBracketWide[4] = JAZ_brRight;
    CGTrebleClef[0] = JAZ_treble;
    CGAltoClef[0] = JAZ_alto;
    CGBassClef[0] = JAZ_bass;
	//    CGRepeatDots[0] = JAZ_dot;	// FIX - does not exist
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
    CGUpBow[0] = JAZ_hatB;	// FIX - upBow does not exist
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
    CGThirtyNote[0] = JAZ_sUp;	// does not exist
    CGSixtyNote[0] = JAZ_sUp;	// does not exist
    CGHalfHead[0] = JAZ_hHead;
    CGQuarterHead[0] = JAZ_qHead;
    CGDiamondHead[0] = JAZ_dia;
    CGSDiamondHead[0] = JAZ_oDiaHead;	// does not exist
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
void loadSwingGlyphs()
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
	//    CGRepeatDots[0] = SWI_dot;	// FIX - does not exist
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
    CGUpBow[0] = SWI_hatB;	// FIX - upBow does not exist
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
    CGThirtyNote[0] = SWI_sUp;	// does not exist
    CGSixtyNote[0] = SWI_sUp;	// does not exist
    CGHalfHead[0] = SWI_hHead;
    CGQuarterHead[0] = SWI_qHead;
    CGDiamondHead[0] = SWI_dia;
    CGSDiamondHead[0] = SWI_oDiaHead;	// does not exist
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
/******************************/
#define OFFSET_ARRAY_SIZE 256
void clearOffsetArrays()
{
	int i;
	for (i = 0; i < OFFSET_ARRAY_SIZE; ++i) {
		masterXOffset[i] = 0.0;
		masterYOffset[i] = 0.0;
	}
}
/******************************/
void newLoadFontGlyphs(int newFont)
{
	NSFont *tempFont = nil;
	clearOffsetArrays();
    if (newFont == SCRIABIN_FONT) loadScriabinGlyphs();
    else if (newFont == OLDSCRIABIN_FONT) loadOldScriabinGlyphs();
    else if (newFont == SONATA_FONT ) {
		tempFont = [NSFont fontWithName:@"Sonata" size:24.0];
		if (tempFont) newLoadSonataGlyphs(tempFont);
		else loadSonataGlyphs();
	}	
	else if (newFont == SONATASTD_FONT ) {
		tempFont = [NSFont fontWithName:@"SonataStd" size:24.0];
		if (tempFont) newLoadSonataStdGlyphs(tempFont);
		else loadSonataStdGlyphs();
	}			
    else if (newFont == PETRUCCI_FONT) {
		tempFont = [NSFont fontWithName:@"Petrucci" size:24.0];
		if (tempFont) newLoadPetrucciGlyphs(tempFont);
		else loadPetrucciGlyphs();
	}			
    else if (newFont == ENGRAVER_FONT) {
		tempFont = [NSFont fontWithName:@"EngraverFontSet" size:24.0];
		if (tempFont) newLoadEngraverGlyphs(tempFont);
		else loadEngraverGlyphs();
	}		
	else if (newFont == MAESTRO_FONT) {
		tempFont = [NSFont fontWithName:@"Maestro" size:24.0];
		if (tempFont) newLoadMaestroGlyphs(tempFont);
		else loadMaestroGlyphs();
	}
	else if (newFont == MAESTROWIDE_FONT) {
		tempFont = [NSFont fontWithName:@"MaestroWide" size:24.0];
		if (tempFont) newLoadMaestroWideGlyphs(tempFont);
		else loadMaestroWideGlyphs();
	}
	else if (newFont == JAZZ_FONT) {
		tempFont = [NSFont fontWithName:@"Jazz" size:24.0];
		if (tempFont) newLoadJazzGlyphs(tempFont);
		else loadJazzGlyphs();
	}	
    else if (newFont == SWING_FONT) {
		tempFont = [NSFont fontWithName:@"Swing" size:24.0];
		if (tempFont) newLoadSwingGlyphs(tempFont);
		else loadSwingGlyphs();
	}		
    else if (newFont == OPUS_FONT) {
		tempFont = [NSFont fontWithName:@"Opus" size:24.0];
		if (tempFont) newLoadOpusGlyphs(tempFont);
		else loadOpusGlyphs();
	}		
	else if (newFont == INKPEN_FONT) {
		tempFont = [NSFont fontWithName:@"Inkpen2" size:24.0];
		if (tempFont) newLoadInkpenGlyphs(tempFont);
		else loadInkpenGlyphs();
	}	
	else if (newFont == BROADWAY_FONT) {
		tempFont = [NSFont fontWithName:@"Broadway Copyist" size:24.0];
		if (tempFont) newLoadBroadwayGlyphs(tempFont);
		else loadPetrucciGlyphs();
	}		
	else if (newFont == VIENNA_FONT) {
		tempFont = [NSFont fontWithName:@"Vienna" size:24.0];
		if (tempFont) newLoadViennaGlyphs(tempFont);
		else loadPetrucciGlyphs();
	}
    else if (newFont == BRAVURA_FONT) {
        tempFont = [NSFont fontWithName:@"Bravura" size:24.0];
        if (tempFont) newLoadBravuraGlyphs(tempFont);
        else loadPetrucciGlyphs();
    }

}	
/*******************************/
/*******************************/
/*******************************/
#import "petrucciEncoding.h"
#import "engraverEncoding.h"
#import "maestroEncoding.h"
#import "maestroWideEncoding.h"
#import "sonataEncoding.h"
#import "sonataStdEncoding.h"
#import "jazzEncoding.h"
#import "swingEncoding.h"
#import "opusEncoding.h"
#import "inkpenEncoding.h"
#import "broadwayEncoding.h"
#import "viennaEncoding.h"
#import "bravuraEncoding.h"

