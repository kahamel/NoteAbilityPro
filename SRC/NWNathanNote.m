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

#import "NWAll.h"
/*******************************/
#define SINGLE_SPACE (pointSize / 8)
#define STEM_ADD (pointSize / 8)
#define DIA_HEIGHT (pointSize * .125)
#define LONG_OFFSET (pointSize * .2396)

#define NOTEWIDTH (.3 * pointSize)
#define NOTEHALFWIDTH (.15 * pointSize)
#define STEMWIDTH (.02  * pointSize)
/*******************************/
//static char dSharp[2] = {180, 0};
//static char natNat[2] = {169,0};
/*******************************/
@implementation NWNathanNote
/*******************************/
- (id)init
{
    self = [super init];
    return self;    
}
/*********************************************/
- (void)setScriabin:(float)pSize
{
    if ([DRAWER musicFont] == OLDSCRIABIN_FONT) [[NSFont fontWithName:@"Scriabin6" size:pSize] set];
	else [[NSFont fontWithName:@"Scriabin" size:pSize] set];
}
/*********************************************/
- (void)drawImage
{
    if (NSIntersectsRect(imageBounds,updateRect)) {    
        [self setColor];
        switch (routineCode) {
            case N_DOUBLEWHOLENOTE: [self drawDoubleWhole]; break;
            case N_WHOLENOTE: [self drawWhole]; break;
            case N_HALFNOTE: [self drawHalf]; break;
            case N_QUARTERNOTE: [self drawQuarter]; break;
            case N_EIGHTHNOTE: [self drawEighth]; break;
            case N_SIXTEENNOTE: [self drawSixteenth]; break;
            case N_THIRTYNOTE: [self drawThirtySecond]; break;
            case N_SIXTYNOTE: [self drawSixtyFourth]; break;
            case N_LONGNOTE: [self drawLong]; break;
        }
		if (drawsDuration) [self drawDuration];
    }
}
/*******************************/
- (void)halveDuration
{
	switch (routineCode) {
		case N_DOUBLEWHOLENOTE: routineCode = N_WHOLENOTE; break;
		case N_WHOLENOTE: routineCode = N_HALFNOTE; break;
		case N_HALFNOTE: routineCode = N_QUARTERNOTE; break;
		case N_QUARTERNOTE: routineCode = N_EIGHTHNOTE; break;
		case N_EIGHTHNOTE: routineCode = N_SIXTEENNOTE; break;
		case N_SIXTEENNOTE: routineCode = N_THIRTYNOTE; break;
		case N_THIRTYNOTE: routineCode = N_SIXTYNOTE; break;
		case N_LONGNOTE: routineCode = N_DOUBLEWHOLENOTE; break;
	}
	[self recalcDuration];
	if (chord) [chord setNADuration:noteDuration];		
}
/*******************************/
- (void)doubleDuration
{
	switch (routineCode) {
		case N_DOUBLEWHOLENOTE: routineCode = N_LONGNOTE; break;
		case N_WHOLENOTE: routineCode = N_DOUBLEWHOLENOTE; break;
		case N_HALFNOTE: routineCode = N_WHOLENOTE; break;
		case N_QUARTERNOTE: routineCode = N_HALFNOTE; break;
		case N_EIGHTHNOTE: routineCode = N_QUARTERNOTE; break;
		case N_SIXTEENNOTE: routineCode = N_EIGHTHNOTE; break;
		case N_THIRTYNOTE: routineCode = N_SIXTEENNOTE; break;
		case N_SIXTYNOTE: routineCode = N_THIRTYNOTE; break;
	}
	[self recalcDuration];
	if (chord) [chord setNADuration:noteDuration];
}

/*********************************************/
- (void)drawDoubleWhole
{
    [self setScriabin:pointSize];
    [DRAWER placeScriabinCharCodeAt:CG_NATWHOLE :1 :x1 :y1 :pointSize];
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (hasArticulation && articulation) [articulation drawImage];
    [self addAccidental];
    [self drawWideLedgers];
//    [self drawLedgers];
    if (tremolo) [self drawTremolo];
    if (glissTo && startsGliss) [self drawGliss];
	if (glissFrom && endsGliss) [self checkCrossPageGliss];
	if (tremoloBeam) [tremoloBeam drawImage];
    [self drawCP];
}
/*********************************************/
- (void)drawWhole
{
    [self setScriabin:pointSize];
    [DRAWER placeScriabinCharCodeAt:CG_NATHALFHEAD :1 :x1 :y1 :pointSize];
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (hasArticulation && articulation) [articulation drawImage];
    [self addAccidental];
    [self drawLedgers];
//    [self drawWideLedgers];
    if (tremolo) [self drawTremolo];
    if (glissTo && startsGliss) [self drawGliss];
	if (glissFrom && endsGliss) [self checkCrossPageGliss];
	if (tremoloBeam) [tremoloBeam drawImage];
    [self drawCP];
}
/*********************************************/
- (void)drawHalf
{
    [self setScriabin:pointSize];
    [DRAWER placeScriabinCharCodeAt:CG_NATHALFHEAD :1 :x1 :y1 :pointSize];
    if (stemOn) {
         if (y1 > y2) {
             [DRAWER drawLineWithWidth:x1 :y1 - DIA_HEIGHT :x1 :y2 :STEMWIDTH];
        }
        else {
             [DRAWER drawLineWithWidth:x1 :y1 + DIA_HEIGHT :x1 :y2 :STEMWIDTH];
        }
        if (isFirstNote && beam) {
            [beam drawImage];
        }
    }
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (hasArticulation && articulation) [articulation drawImage];
    [self checkSlash];
    [self addAccidental];
    [self drawLedgers];
    if (tremolo) [self drawTremolo];
    if (glissTo && startsGliss) [self drawGliss];
	if (glissFrom && endsGliss) [self checkCrossPageGliss];
	if (tremoloBeam) [tremoloBeam drawImage];
    [self drawCP];
}
/*********************************************/
- (void)drawQuarter
{
    [self setScriabin:pointSize];
    [DRAWER placeScriabinCharCodeAt:CG_NATQUARTERHEAD :1 : x1 :y1 :pointSize];
    if (stemOn) {
        if (y1 > y2) {
            [DRAWER drawLineWithWidth:x1 :y1 - DIA_HEIGHT :x1 :y2 :STEMWIDTH];
        }
        else {
            [DRAWER drawLineWithWidth:x1 :y1 + DIA_HEIGHT :x1 :y2 :STEMWIDTH];
        }
        if (isFirstNote && beam) {
            [beam drawImage];
        }
    }
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (hasArticulation && articulation) [articulation drawImage];
    [self checkSlash];
    [self addAccidental];
    [self drawLedgers];
    if (tremolo) [self drawTremolo];
    if (glissTo && startsGliss) [self drawGliss];
	if (glissFrom && endsGliss) [self checkCrossPageGliss];
	if (tremoloBeam) [tremoloBeam drawImage];
    [self drawCP];
}
/*********************************************/
- (void)drawEighth
{
    [self setScriabin:pointSize];
    [DRAWER placeScriabinCharCodeAt:CG_NATQUARTERHEAD :1 :x1 :y1 :pointSize];
    if (stemOn) {
        if (y1 > y2) {
            [DRAWER drawLineWithWidth:x1 :y1 - DIA_HEIGHT :x1 :y2 :STEMWIDTH];
            if (!isBeamed) {
                [self setScriabin:pointSize];
                [DRAWER placeScriabinCharCodeAt:CG_NATEFLAGDOWN :1 :x1 :y2 :pointSize];
            }
        }
        else {
            [DRAWER drawLineWithWidth:x1 :y1 + DIA_HEIGHT :x1 :y2 :STEMWIDTH];
            if (!isBeamed) {
                [self setScriabin:pointSize];
                [DRAWER placeScriabinCharCodeAt:CG_NATEFLAGUP :1 :x1 :y2 :pointSize];
            }
        }
        if (isFirstNote && beam) {
            [beam drawImage];
        }
    }
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (hasArticulation && articulation) [articulation drawImage];
    [self checkSlash];
    [self addAccidental];
    [self drawLedgers];
    if (tremolo) [self drawTremolo];
    if (glissTo && startsGliss) [self drawGliss];
	if (glissFrom && endsGliss) [self checkCrossPageGliss];
	if (tremoloBeam) [tremoloBeam drawImage];
    [self drawCP];
}
/*********************************************/
- (void)drawSixteenth
{
    [self setScriabin:pointSize];
    [DRAWER placeScriabinCharCodeAt:CG_NATQUARTERHEAD :1 :x1 :y1 :pointSize];
    if (stemOn) {
        if (y1 > y2) {
            [DRAWER drawLineWithWidth:x1 :y1 - DIA_HEIGHT :x1 :y2 :STEMWIDTH];
            if (!isBeamed) {
                [self setScriabin:pointSize];
                [DRAWER placeScriabinCharCodeAt:CG_NATSFLAGDOWN :1 :x1 :y2 :pointSize];
             }
        }
        else {
            [DRAWER drawLineWithWidth:x1 :y1 + DIA_HEIGHT :x1 :y2 :STEMWIDTH];
            if (!isBeamed) {
                [self setScriabin:pointSize];
                [DRAWER placeScriabinCharCodeAt:CG_NATSFLAGUP :1 :x1 :y2 :pointSize];
             }
        }
        if (isFirstNote && beam) {
            [beam drawImage];
        }
    }
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (hasArticulation && articulation) [articulation drawImage];
    [self checkSlash];
    [self addAccidental];
    [self drawLedgers];
    if (tremolo) [self drawTremolo];
    if (glissTo && startsGliss) [self drawGliss];
	if (glissFrom && endsGliss) [self checkCrossPageGliss];
	if (tremoloBeam) [tremoloBeam drawImage];
    [self drawCP];
}
/*********************************************/
- (void)drawThirtySecond
{
//   //fprintf(stderr, " Unable to draw Early Music 32nd note\n");
}
/*********************************************/
- (void)drawSixtyFourth
{
//    //fprintf(stderr, "Unable to draw Early Music 64th note\n");
}
/*********************************************/
- (void)drawLong
{
    [self setScriabin:pointSize];
    [DRAWER placeScriabinCharCodeAt:CG_NATLONG :1 :x1 :y1 :pointSize];
    if (stemOn) {
        if (y1 > y2) {
            [DRAWER drawLineWithWidth:x1 + LONG_OFFSET :y1 - DIA_HEIGHT :x1 + LONG_OFFSET :y2 :STEMWIDTH];
        }
        else {
            [DRAWER drawLineWithWidth:x1 + LONG_OFFSET :y1 + DIA_HEIGHT :x1 + LONG_OFFSET :y2 :STEMWIDTH];
        }
    }
    if (drawsTuplet && tupletImage) [tupletImage drawImage];
    if (hasArticulation && articulation) [articulation drawImage];
    [self addAccidental];
	[self drawWideLedgers];
    if (tremolo) [self drawTremolo];
    if (glissTo && startsGliss) [self drawGliss];
	if (glissFrom && endsGliss) [self checkCrossPageGliss];
	if (tremoloBeam) [tremoloBeam drawImage];
    [self drawCP];
}
/*********************************************/
#define N_DOT_CENTRE (pointSize / 48)

- (void)drawDots
{
    register int i;
    float yDot, xDot;
    yDot = ([self onLine] ?  y1 + OFFLINE : y1);
    yDot += dotVert * DOT_VERT_MULT;
    xDot = x1 - NOTEHALFWIDTH + DOT_OFFSET;
    xDot += dotHor * DOT_HOR_MULT;
    for (i = 0; i < dotted; i++) {
        [DRAWER placeScriabinCharCodeAt:CG_NATDOT :1 :xDot :yDot :pointSize];
        xDot += DOT_ADD_X;
    }
}
/*********************************************/
- (void)drawInChord
{
}
/*********************************************/
- (void)drawNatHead
{
}
/*********************************************/
- (float)calcDefaultStem
{
    float length = [CONTROLLER defaultStemLength] * [staffAssoc staffSpace] * .8; //was DEFAULT_STEM;
    if (routineCode == N_THIRTYNOTE) length += STEM_ADD;
    if (routineCode == N_SIXTYNOTE) length += (STEM_ADD * 2);
    return length;
}
/*********************************************/
- (int)minimumSteps
{
    int octSteps = (int)[CONTROLLER defaultStemLength] * .8; //was DEFAULT_STEM;
    if (routineCode < N_THIRTYNOTE) return octSteps;
    else if (routineCode == N_THIRTYNOTE) return octSteps + 1;
    else if (routineCode == N_SIXTYNOTE) return octSteps + 2;
    else return octSteps;
}
/*******************************/
- (void)setRhythm:(int)newRhythm
{
    routineCode = newRhythm + N_WHOLENOTE;
    [self recalcDuration];
    if (chord) [chord setNADuration:noteDuration];
}
/*******************************/
- (void)recalcDuration
{
    float dur;
    if (routineCode == N_LONGNOTE) dur = 8.0;
    else dur = durTable[routineCode-N_DOUBLEWHOLENOTE];
	noteDuration = durRound(dur * ((float)inTimeOf / (float)tuplet) * ((float)inTimeOf2 / (float)tuplet2)* multForDots(dotted));
	if (drawsDuration) [self calculateDuration];
}
/*******************************/
- (void)calcTremoloFrom:(int)maxTrem
{
    if (maxTrem > 4) {
        tremolo = maxTrem;
        if (routineCode > N_EIGHTHNOTE) {
            if (direction == UP) tremOffset = 2;
            else tremOffset = 2;
        }
        else tremOffset = 1;
        return;
    }
    switch (routineCode) {
        case N_DOUBLEWHOLENOTE: tremolo = maxTrem; break;
        case N_WHOLENOTE: tremolo = maxTrem; break;
        case N_HALFNOTE: tremolo = maxTrem; break;
        case N_QUARTERNOTE: tremolo = maxTrem; break;
        case N_EIGHTHNOTE: tremolo = maxTrem - 1; break;
        case N_SIXTEENNOTE: tremolo = maxTrem - 2;
            tremOffset = 1; break;
        case N_THIRTYNOTE: tremolo = maxTrem - 3;
            tremOffset = 2; break;
        case N_SIXTYNOTE: tremolo = maxTrem - 4; tremOffset = 3; break;
        case N_LONGNOTE: tremolo = maxTrem; break;
    }
    if (tremolo < 0) tremolo = 0;
}
/*******************************/
/*******************************/
- (void)drawFictaAcc
{
    float sPointSize = pointSize * .8;
    float xPos = x1 - FICTA_INSET;
    float yPos = [staffAssoc top] + ((accPos + 2) * [staffAssoc staffSpace]);
    if (accBracket) [DRAWER setMusicFont:pointSize];
    else [DRAWER setMusicFont:sPointSize];
    if (accBracket) {
        xPos += FICTA_BRACK;
         switch (accidental) {
             case DBLSHARP:
                 [DRAWER PSBrackDSharp:xPos :yPos :pointSize]; break;
             case SHARP:
                 [DRAWER PSBrackSharpNat:xPos :yPos :pointSize]; break;
             case NATURAL:
                 [DRAWER PSBrackNatNat:xPos :yPos :pointSize]; break;
             case FLAT:
                 [DRAWER PSBrackFlatNat:xPos :yPos :pointSize]; break;
             case DBLFLAT:
                 [DRAWER PSBrackDFlat:xPos :yPos :pointSize]; break;
             case THREEQ_SHARP:
                 [DRAWER PSBrackTQSharp:xPos :yPos :pointSize]; break;
             case ONEQ_SHARP:
                 [DRAWER PSBrackQSharp:xPos :yPos :pointSize]; break;
             case ONEQ_FLAT:
                 [DRAWER PSBrackQFlat:xPos :yPos :pointSize]; break;
             case THREEQ_FLAT:
                 [DRAWER PSBrackTQFlat:xPos :yPos :pointSize]; break;
             default: ;
         }
    }
    else {
        [self setScriabin:pointSize];
        switch (accidental) {
             case DBLSHARP:
                 [DRAWER placeScriabinCharCodeAt:CG_DSHARP :1 :xPos + DSHARP_IN :yPos :pointSize];
             case SHARP:
                 [DRAWER placeScriabinCharCodeAt:CG_NATSHARP :1 :xPos + SHARP_IN :yPos :pointSize]; break;
             case NATURAL:
                 [DRAWER placeScriabinCharCodeAt:CG_NATNATURAL :1 :xPos + NAT_FLAT_IN :yPos :pointSize]; break;
             case FLAT:
                 [DRAWER placeScriabinCharCodeAt:CG_NATFLAT :1 :xPos + NAT_FLAT_IN :yPos :pointSize]; break;
             case DBLFLAT:
                 [DRAWER placeScriabinCharCodeAt:CG_NATDFLAT :2 :xPos + F_DFLAT_OFFSET :yPos :pointSize]; break;
             case THREEQ_SHARP:
                  [DRAWER PSThreeQuarterSharp:xPos + TQSHARP_IN :yPos :pointSize]; break;
             case ONEQ_SHARP:
                  [DRAWER PSQuarterSharp:xPos + QSHARP_IN :yPos :pointSize]; break;
             case ONEQ_FLAT:
                  [DRAWER PSQuarterFlat:xPos + QFLAT_IN :yPos :pointSize]; break;
             case THREEQ_FLAT:
                  [DRAWER PSThreeQuarterFlat:xPos + TQFLAT_IN :yPos :pointSize]; break;
             default: ;
         }
    }
    [DRAWER setMusicFont:pointSize];
}
/*******************************/
- (void)drawNormalAcc
{
    float xPos = x1 - NOTEHALFWIDTH - ((accPos*ACC_MULT) + NACC_OFF);
    float yPos = y1;
    if (shiftFlag == RIGHT) xPos -= (NOTEWIDTH - STEMWIDTH);
    else if (shiftFlag == LEFT) xPos += (NOTEWIDTH - STEMWIDTH);
    else if (routineCode == N_WHOLENOTE || routineCode == N_GRACEWHOLENOTE ||
             routineCode == N_DOUBLEWHOLENOTE ||
             routineCode == N_GRACEDOUBLEWHOLENOTE)
        xPos += WHOLEACC_OFF;
    if (accBracket) {
        switch (accidental) {
            case DBLSHARP:
                [DRAWER PSBrackDSharp:xPos :yPos :pointSize]; break;
            case SHARP:
                 [DRAWER PSBrackSharpNat:xPos :yPos :pointSize]; break;
            case NATURAL:
                  [DRAWER PSBrackNatNat:xPos :yPos :pointSize]; break;
            case FLAT:
                   [DRAWER PSBrackFlatNat:xPos :yPos :pointSize]; break;
            case DBLFLAT:
                    [DRAWER PSBrackDFlatNat:xPos :yPos :pointSize]; break;
            case THREEQ_SHARP:
                [DRAWER PSBrackTQSharp:xPos :yPos :pointSize]; break;
            case ONEQ_SHARP:
                [DRAWER PSBrackQSharp:xPos :yPos :pointSize]; break;
            case ONEQ_FLAT:
                [DRAWER PSBrackQFlat:xPos :yPos :pointSize]; break;
            case THREEQ_FLAT:
                 [DRAWER PSBrackTQFlat:xPos :yPos :pointSize]; break;
            default: ;
        }
    }
    else {
     [self setScriabin:pointSize];
         switch (accidental) {
            case DBLSHARP:
                [DRAWER placeScriabinCharCodeAt:CG_DSHARP :1 :xPos + DSHARP_IN :yPos :pointSize]; break;
            case SHARP:
                [DRAWER placeScriabinCharCodeAt:CG_NATSHARP :1 :xPos + SHARP_IN :yPos :pointSize]; break;
            case NATURAL:
                [DRAWER placeScriabinCharCodeAt:CG_NATNATURAL :1 :xPos + NAT_FLAT_IN :yPos :pointSize]; break;
            case FLAT:
                [DRAWER placeScriabinCharCodeAt:CG_NATFLAT :1 : xPos + NAT_FLAT_IN :yPos :pointSize]; break;
            case DBLFLAT:
                [DRAWER placeScriabinCharCodeAt:CG_NATDFLAT :2 :xPos + DFLAT_OFFSET :yPos :pointSize]; break;
            case THREEQ_SHARP:
                [DRAWER PSThreeQuarterSharp:xPos + TQSHARP_IN :yPos :pointSize ]; break;
            case ONEQ_SHARP:
                [DRAWER PSQuarterSharp:xPos + QSHARP_IN :yPos :pointSize ]; break;
            case ONEQ_FLAT:
                [DRAWER PSQuarterFlat:xPos + QFLAT_IN :yPos :pointSize ]; break;
            case THREEQ_FLAT:
                [DRAWER PSThreeQuarterFlat:xPos + TQFLAT_IN :yPos :pointSize ]; break;
            default: ;
        }
    }
}
/*******************************/
/*******************************/
- (float)stemPos
{
    return x1;
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
    return self;
}
/*******************************/
- (void)copyDataTo:newObj
{
    [super copyDataTo:newObj];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWNathanNote *newObj = [[NWNathanNote allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWNathanNote\n");
#endif	

}
/*******************************/
@end
