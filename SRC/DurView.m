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

#import "DurView.h"
#import "NWAll.h"
enum{
	SCR_space=1, SCR_extra3=2, SCR_nHHead, SCR_sharp, SCR_nQHead, SCR_signa, SCR_treble,SCR_brLeft=8, SCR_brRight, 
	SCR_pedOff=10, SCR_plus, SCR_comma, SCR_tenuto, SCR_dot, SCR_oRest, SCR_0, SCR_1=17, SCR_2, SCR_3, 
	SCR_4=20, SCR_5, SCR_6, SCR_7, SCR_8, SCR_9, SCR_ledgerSm, SCR_ledger=27, SCR_nEFlagA, SCR_staff, 
	SCR_accent=30, SCR_bass, SCR_sRest, SCR_nEFlagB, SCR_alto, SCR_cut, SCR_wRest, SCR_hHead=37, SCR_mf, SCR_nSFlagA, 
	SCR_dFlat=40, SCR_nWhole, SCR_eFlagDown, SCR_sFlagDown, SCR_brBot, SCR_rMord, SCR_nDot, SCR_dia=47, SCR_mp, SCR_sDiaHeadSm, 
	SCR_extFlagA=50, SCR_sf, SCR_turn, SCR_fermA, SCR_extFlagB, SCR_dWhole, SCR_qHead, SCR_nSFlagB=57, SCR_fz, SCR_tuplet5, 
	SCR_repStart=60, SCR_hatA, SCR_ledger3, SCR_stemDown, SCR_eRest, SCR_flat, SCR_common, SCR_DS=67, SCR_eUp, SCR_f, 
	SCR_arp=70, SCR_hUp, SCR_dRest, SCR_eFlagUp, SCR_sFlagUp, SCR_xRest, SCR_mordent, SCR_natural=77, SCR_harm, SCR_p, 
	SCR_qUp=80, SCR_tUp, SCR_ffff, SCR_nLong, SCR_fermB, SCR_hatB, SCR_whole, SCR_sUp=87, SCR_nFlat, SCR_z,
	SCR_repDots=90, SCR_nSharp, SCR_repEnd, SCR_wiggle, SCR_tuplet1=94, SCR_tuplet4, SCR_tuplet3, SCR_qRest, SCR_ff, SCR_tuplet6,
	SCR_fff=100, SCR_stemUp, SCR_trill,        SCR_tuplet7=105, SCR_natQuarter2, SCR_nDFlagU2, SCR_fifteen=109,
	SCR_stemUp2=110, SCR_xHead, SCR_repeat, SCR_dSharp, SCR_stem, SCR_marFlU, SCR_marFlD, SCR_marNatU, SCR_marNatD, SCR_hatDotA,
	SCR_marShU=120, SCR_marShD, SCR_nDWhole, SCR_tuplet9, SCR_octB, SCR_tuplet0, SCR_coda, SCR_sRest2, SCR_qHead2, SCR_nMord, 
	SCR_brTop=130, SCR_mordLong, SCR_tuplet2,      SCR_ped=135, SCR_tRest, SCR_nNat, SCR_ppp, SCR_brLeft2,
	SCR_brRight2=140, SCR_extFlagB2, SCR_hHead2, SCR_pppp,     SCR_upBow=147, SCR_downBow, SCR_m, 
	SCR_qFlat=150, SCR_octA, SCR_tqFlat=153, SCR_xUp=157, SCR_qSharp, 
	SCR_tqSharp=160, SCR_exhale, SCR_inhale, SCR_circleHead, SCR_arrowU, SCR_arrowD, SCR_spikeB, SCR_spikeA, SCR_sDiaHead, SCR_triHeadU,	
	SCR_oDiaHead=170, SCR_triHeadD, SCR_pp=173, SCR_tuplet8=175
};

@implementation DurView


extern CGGlyph CGDoubleWholeNote[];
extern CGGlyph CGWholeNote[];
extern CGGlyph CGHalfNote[];
extern CGGlyph CGQuarterNote[];
extern CGGlyph CGEighthNote[];
extern CGGlyph CGSixteenthNote[];
extern CGGlyph CGThirtyNote[];
extern CGGlyph CGSixtyNote[];

CGGlyph CG8[2] = {SCR_dWhole, 0};
CGGlyph CG7[2] = {SCR_whole, 0};
CGGlyph CG6[2] = {SCR_hHead, 0};
CGGlyph CG5[2] = {SCR_qUp, 0};
CGGlyph CG4[2] = {SCR_eUp, 0};
CGGlyph CG3[2] = {SCR_sUp, 0};
CGGlyph CG2[2] = {SCR_tUp, 0};
CGGlyph CG1[2] = {SCR_xUp, 0};
CGGlyph CG0[2] = {SCR_xUp, 0};
CGGlyph CGExtra[2] = {SCR_extFlagA, 0};
#define MAX_NOTE_TYPES 9
//static int noteArray[MAX_NOTE_TYPES] = { ONETWENTYNOTE, SIXTYNOTE, THIRTYNOTE, SIXTEENNOTE, EIGHTHNOTE, QUARTERNOTE, HALFNOTE, WHOLENOTE, DOUBLEWHOLENOTE };
//static int durArray[MAX_NOTE_TYPES] = { 0.03125, 0.0625, 0.125, 0.25, 0.5, 1.0, 2.0, 4.0, 8.0 };
static int typeArray[MAX_NOTE_TYPES] = { 32, 64, 128, 256, 512, 1024, 2048, 4096, 8192 };

/**********************************/
/**********************************/
- (id)initWithFrame:(NSRect)frameRect
{
	if ((self = [super initWithFrame:frameRect]) != nil) {
		pSize = 24.0;
		currentNoteDuration = 0.5;
		currentNoteType = 4;
	}
	return self;
}
/**********************************/
- (void)incrementDuration
{
	if (currentNoteType < MAX_NOTE_TYPES-1) currentNoteType++;
	[self display];	
}
/**********************************/
- (void)decrementDuration
{
	if (currentNoteType > 0) currentNoteType--;
	[self display];
}
/**********************************/
- (void)drawRect:(NSRect)rects
{
    float midX,midY;
     [[NSColor whiteColor] set];
    NSRectFill([self bounds]);
    [[NSColor blackColor] set];
    NSFrameRectWithWidth([self bounds], 1.0);
    midX = NSMidX([self bounds]) - (pSize * .25);
    midY = NSMidY([self bounds]);
    [[NSFont fontWithName:@"Scriabin" size:pSize] set];
	switch (currentNoteType) {
		case 0: 
            [DRAWER placeScriabinCharAt:CG0 : 1 : midX : midY-(pSize/3) : pSize];
            [DRAWER placeScriabinCharAt:CGExtra : 1 : midX : midY-(pSize/3) + (pSize * .35) : pSize];
			break;
		case 1: [DRAWER placeScriabinCharAt:CG1 : 1 : midX : midY-(pSize/3) : pSize]; break;
		case 2: [DRAWER placeScriabinCharAt:CG2 : 1 : midX : midY-(pSize/3) : pSize]; break;
		case 3: [DRAWER placeScriabinCharAt:CG3 : 1 : midX : midY-(pSize/3) : pSize]; break;
		case 4: [DRAWER placeScriabinCharAt:CG4 : 1 : midX : midY-(pSize/3) : pSize]; break;
		case 5: [DRAWER placeScriabinCharAt:CG5 : 1 : midX : midY-(pSize/3) : pSize]; break;
		case 6: 
			[DRAWER placeScriabinCharAt:CG6 : 1 : midX : midY-(pSize/3) : pSize];
			[DRAWER drawRLineWithWidth:midX + (pSize * .3) : midY-(pSize/3) : 0.0 : 20.0 : 0.75];
			break;
		case 7: [DRAWER placeScriabinCharAt:CG7 : 1 : midX : midY-(pSize/3) : pSize]; break;
        case 8: [DRAWER PSDrawBreve:midX+(pSize * .5) : midY-(pSize/3) : 24.0]; break;
	}
}
- (int)currentDuration { return typeArray[currentNoteType]; }
/**********************************/
- (void)setNewDuration:(int)newDur
{
	int i;
	for (i = 0; i < MAX_NOTE_TYPES; i++) {
		if (typeArray[i] == newDur) {
			currentNoteType = i;
		}
	}
	[self display];
}
/**********************************/
- (IBAction)alterDuration:(id)sender
{
}
/**********************************/


@end
