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


#import "NWAll.h"
#import "NWCypher.h"
#import "CypherSymbolsDefs.h"

#define TIE_INCREMENT (pointSize * .125)
#define TIESTART_X (pointSize / 3)
#define TIESTART_X2 (pointSize / 8)
#define TIEEND_X (pointSize / 15)
#define TIEEND_X2 (pointSize / -6)
#define TIESTART_Y ((pointSize / 6) * tieDirection)
#define SHORTTIE_X (pointSize / 4)

/*******************************/
static int tieYOffset = 0;
static int tieYOffset2 = 0;
static int tieHeight = 0;
static int tieStartXOffset = 0;
static int tieEndXOffset = 0;
static int tieDirection = UP;
/*******************************/
#define KEY_OFFSET 7
static int keyStartArray[NUM_KEYS] = { 59, 66, 61, 68, 63, 70, 65, 60, 67, 62, 69, 64, 59, 66, 61};
static int keyStepArray[NUM_KEYS] = { 34, 39, 36, 40, 37, 41, 38, 35, 39, 36, 40, 37, 41, 38, 35};
#define DIATONIC_SCALE 7
static int scaleDiatonic[DIATONIC_SCALE] = {0, 2, 4, 5, 7, 9, 11};
#define STEPS_PER_OCTAVE 7
/*******************************/

/*
 BEAMING OPTIONS
 
 1) just do the beaming during drawing by collecting cyphers that are in the same quarter beat and
 2) create a cyber beam group and add the cypher objects to an array
 - this would mean that copying and pasting and cutting would have to be handled... 
 - however, flexible beaming would be possible
*/
/*******************************/

/*******************************/
/*******************************/

@implementation NWCypher : NWTab

/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
    xOffset = 0.0;
        relDur = DEF_RELDUR;
        inTimeOf = 1;
        tupletValue = 1;
        startsTie = NO;
        endsTie = NO;
        tiedTo = nil;
        tiedFrom = nil;
        tiedToID = NO_IMAGE;
        dottedTie = NO;
    }
    return self;
}
/*******************************/
- (void)drawImage
{
    if (NSIntersectsRect(imageBounds,updateRect)) {
        [self setColor];
        if (cypher) {
            [self drawMainCypher:cypher :x1 :y1];
            if ([cypher scaleDegree] != 0) [self drawOrnamentsAndGift: x1 :y1 :pointSize];
            NSEnumerator *enum1 = [[cypher symbols] objectEnumerator];
            CypherSymbol *sym;
            while ((sym = [enum1 nextObject])) {
                if (sym && [sym type] != NOSYMBOL) {
                    [self drawSymbol: sym];
                }
            }
            if (tupletValue == 3) [self drawCypherTriplet];
            else if (tupletValue == 5) [self drawCypherQuintuplet];
            if (startsTie && tiedTo) {
                [self drawTie];
            }
            if (endsTie && (beatPos == 0.0)) {
                if ([score shouldDrawShortTie:measureNum]) {
                    if (dottedTie) [self drawShortDottedTie];
                    else [self drawShortTie];
                }
            }

        }
        [self drawCP];
    }
}
/*******************************/

- (void)drawCypherTriplet
{
    NSMutableArray *array = [NSMutableArray arrayWithCapacity:3];
    [score findTuplets:3 :array including:self];
    if ([array count]) {
        int value = 3;
        if ([array count] >= 12) value = 12;
        else if ([array count] >= 6) value = 6;
        if ([array objectAtIndex:0] == self) {
            float x1Pos = [[array objectAtIndex:0] x1];
            float x2Pos = [[array lastObject] x1];
            float y1Pos = [staffAssoc y1] + ((steps + 7) * [staffAssoc staffSpace]);
            float numberWidth = ([array count] < DOUBLE_DIGITS ? SINGLE_NUM * CYPHER_TUPLET_SIZE : DOUBLE_NUM * CYPHER_TUPLET_SIZE);
            [DRAWER PSTupletBracketCypher:x1Pos : y1Pos : x2Pos : y1Pos : pointSize * CYPHER_TUPLET_SIZE : numberWidth : UP];
            [DRAWER PSDrawTuplet:(x1Pos + x2Pos) / 2.0 : y1Pos : pointSize * CYPHER_TUPLET_SIZE : value];
        }

    }
    [array removeAllObjects];
}
/*******************************/
- (void)drawCypherQuintuplet
{
    NSMutableArray *array = [NSMutableArray arrayWithCapacity:5];
    [score findTuplets:5 :array including:self];
    if ([array count]) {
        int value = 5;
        if ([array count] >= 20) value = 20;
        else if ([array count] >= 10) value = 10;
        if ([array objectAtIndex:0] == self) {
            float x1Pos = [[array objectAtIndex:0] x1];
            float x2Pos = [[array lastObject] x1];
            float y1Pos = [staffAssoc y1] + ((steps + 7) * [staffAssoc staffSpace]);
            
            
            float numberWidth = ([array count] < DOUBLE_DIGITS ? SINGLE_NUM : DOUBLE_NUM);
            [DRAWER PSTupletBracketCypher:x1Pos : y1Pos : x2Pos : y1Pos : pointSize * CYPHER_TUPLET_SIZE : numberWidth : UP];
            [DRAWER PSDrawTuplet:(x1Pos + x2Pos) / 2.0 : y1Pos : pointSize * CYPHER_TUPLET_SIZE : value];
        }
        
    }
    [array removeAllObjects];
   
}
/*********************************************************************/

- (void)drawMainCypher:(CypherStruct *)cypherStruct :(float)xPos :(float)yPos
{
	int numDots = abs([cypherStruct octave]);
	BOOL above = ([cypherStruct octave] > 0 ? YES : NO);
	int numberOfBeams = [self beamsFromType:[cypherStruct noteType]];
	
	int i;
	char lString[4];
    int scaleDegree = [cypherStruct scaleDegree];
    
    
    if (scaleDegree == EXTENDER) {
         [DRAWER PSDrawBeam:xPos - (pointSize * EXTENDER_XOFF) : yPos - (pointSize * EXTENDER_YOFF) : xPos + (pointSize * EXTENDER_XOFF2) : yPos - (pointSize * EXTENDER_YOFF) : pointSize * EXTENDER_THICKNESS];
     }
     else if (scaleDegree == CCPERCUSSIONSYMBOL) {
         sprintf((char *)lString, "X");
         if ([cypher noteSize] == 0) {
             [DRAWER placeNormalCharAt:(char *)lString : xPos - (pointSize * X_CHAR_XOFF) : yPos - (pointSize * CHAR_YOFF) : [NSFont fontWithName:@"Helvetica-Bold" size:pointSize]];
         }
         else {
             [DRAWER placeFatCharAt:(char *)lString : xPos - (pointSize * X_CHAR_XOFF) : yPos - (pointSize * CHAR_YOFF) : [NSFont fontWithName:@"Helvetica-Bold" size:pointSize]];
         }
         
     }
     else {
         sprintf((char *)lString, "%d", [cypherStruct scaleDegree]);
         
         if ([cypher noteSize] == 0) {
             [DRAWER placeNormalCharAt:(char *)lString : xPos - (pointSize * CHAR_XOFF) : yPos - (pointSize * CHAR_YOFF) : [NSFont fontWithName:@"Helvetica-Bold" size:pointSize]];
         }
         else {
             [DRAWER placeFatCharAt:(char *)lString : xPos - (pointSize * CHAR_XOFF) : yPos - (pointSize * CHAR_YOFF) : [NSFont fontWithName:@"Helvetica-Bold" size:pointSize]];
         }
     }
     [self drawDurationFromNoteType:xPos  :yPos  :[cypher noteType] :pointSize];
     sprintf((char *)lString,".");
     float dotPos = yPos;
     if ([cypher noteSize] == 1) dotPos -= (pointSize * DOT_POS_OFF);
     if ([cypher scaleDegree] != 0 && [cypher scaleDegree] < CCPERCUSSIONSYMBOL) {
         
         for (i= 1;i<=numDots;i++) {
             if (above) {
                 [DRAWER placeNormalCharAt:(char *)lString : xPos - (pointSize * REGISTER_DOT_XOFF) : dotPos + (pointSize * REGISTER_DOT_Y_ABOVE)+ (i * (pointSize * DOT_SPACING))  : [NSFont fontWithName:@"Times-Roman" size:(DOT_SIZE * pointSize)]];
             }
             else {
                 [DRAWER placeNormalCharAt:(char *)lString : xPos - (pointSize * REGISTER_DOT_XOFF) : yPos - (pointSize * REGISTER_DOT_Y_BELOW) - ((numberOfBeams * (pointSize * CYPHER_BEAM_DIST)) + (i * (pointSize * DOT_SPACING))) : [NSFont fontWithName:@"Times-Roman" size:(DOT_SIZE * pointSize)]];
             }
         }
         if ([cypher cypherAccidental] != NOACC) {
             if ([cypher noteSize] == 0) {
                 [self drawCypherAcc:xPos :yPos :[cypher cypherAccidental] :[cypher accBracketOn] :pointSize];
             }
             else {
                 [self drawCypherAcc:xPos - (pointSize * CYPHER_ACC_XOFF) :yPos - (pointSize * CYPHER_ACC_YOFF) :[cypher cypherAccidental] :[cypher accBracketOn] :pointSize * CYPHER_POINTSIZE];
             }
         }
     }
}
/**********************************/
#define SYMBOL_GRID 8.0
/**********************************/
- (void)drawSymbol:(CypherSymbol *)symbol
{
	int type = [symbol type];
    NSPoint drawPoint;
	CGGlyph lString[2] = {0,0};
    if (type < NUM_CYPHER_SYMBOLS) {
        NSPoint location = [symbol location];
        drawPoint.x = (location.x * pointSize / SYMBOL_GRID) + x1;
        drawPoint.y = (location.y * pointSize / SYMBOL_GRID) + y1;
        float pSize = pointSize * [symbol relativeSize];
        float offX = (pSize * CYPHER_SYMBOL_MULT * symbolXOffsets[type]);
        float offY = (pSize * CYPHER_SYMBOL_MULT * symbolYOffsets[type]);
        NSFont *erhuFont = [NSFont fontWithName:@"Cypher" size:pSize * CYPHER_SYMBOL_MULT];
        lString[0] = [erhuFont glyphWithName:symbolNames[type]];
        [DRAWER placeCypherCharAt:lString : 1 : drawPoint.x + offX : drawPoint.y + offY :erhuFont];
    }
}
/*********************************************************************/
- (void)drawHook:(float)xPos :(float)yPos :(float)xPos2 :(float)yPos2
{
    float dx = xPos2 - xPos;
    float dy = yPos - yPos2;
    switch ([[cypher orn1] hookType]) {
        case 0:
             [DRAWER PSCurve5:xPos : yPos : xPos : yPos : xPos2 : yPos2 : xPos : yPos2 + (dy * HOOK_CURVE)  : xPos + (dx * HOOK_CURVE) : yPos2 : (pointSize * HOOK_POINTSIZE)];
             break;
         case 1:
             [DRAWER drawSquareHook:xPos : yPos : xPos2 : yPos2 : (pointSize * HOOK_POINTSIZE)];
             break;
         case 2:
             xPos2 -= (pointSize * HOOK_XOFF);
             [DRAWER PSCurve5Arrow:xPos : yPos : xPos : yPos : xPos2 : yPos2 : xPos : yPos2 + (dy * HOOK_CURVE)  : xPos + (dx * HOOK_CURVE) : yPos2 : (pointSize * HOOK_POINTSIZE) : pointSize * HOOK_ARROW];
             break;
         case 3:
             xPos2 -= (pointSize * HOOK_XOFF);
             [DRAWER drawSquareHookArrow:xPos : yPos : xPos2 : yPos2 : (pointSize * HOOK_POINTSIZE) : pointSize * HOOK_ARROW];
             break;
         case 4:
             xPos2 -= (pointSize * HOOK_XOFF);
             [DRAWER drawAngleArrow:xPos : yPos : xPos2 : yPos2 : (pointSize * HOOK_POINTSIZE) : pointSize * HOOK_ARROW];
             break;
         default:
             break;
             
	}
}
/*********************************************************************/
- (void)drawGiftHook:(float)xPos :(float)yPos :(float)xPos2 :(float)yPos2
{
    float dx = xPos2 - xPos;
    float dy = yPos2 - yPos;
    switch ([[cypher gift] hookType]) {
        case 0:
            [DRAWER PSCurve5:xPos : yPos : xPos : yPos : xPos2 : yPos2 : xPos2 - (dx * .3) : yPos  : xPos2 : yPos2 - (dy * HOOK_CURVE) : (pointSize * HOOK_POINTSIZE)];
            break;
        case 1:
            [DRAWER drawSquareGiftHook:xPos : yPos : xPos2 : yPos2 : (pointSize * HOOK_POINTSIZE)];
            break;
    }
}
/*********************************************************************/
- (void)drawOrnamentsAndGift:(float)xPos :(float)yPos :(float)pSize
{
    if ([cypher noteSize] == 1) yPos -= (pSize * ORN_FAT_OFFSET);
    float ornamentY = yPos + (pSize * ORN_YOFFSET);
    float toX, toY;
    toX = xPos - (pSize * ORN_X_OFFSET);
    toY = yPos;
    float relPointSize = pSize * CYPHER_ORN_SIZE;
    
    if ([cypher orn1] && [[cypher orn1] octave] < 0) {
        ornamentY -= [[cypher orn1] octave] * (relPointSize * ORN_DOT_YOFF);
    }
    else if  ([cypher gift] && [[cypher gift] octave] < 0) {
        ornamentY -= [[cypher gift] octave] * (relPointSize * ORN_DOT_YOFF);
    }
    
    if ([cypher scaleDegree] == EXTENDER) toX -= (pSize * ORN_EXTENDER_OFF);
    else if ([cypher hasAccidental]) {
        if ([cypher accBracketOn]) toX -= (pSize * ORN_ACC_BRACK);
        else toX -= (pSize * ORN_ACC);
	}
    float nextXLocation = toX - (pSize * ORN_BACK_X);
    if ([cypher orn1] && [cypher orn2] && [cypher orn3]) nextXLocation += (relPointSize * ORN_BACK3);
    else if ([cypher orn1] && [cypher orn2]) nextXLocation += (relPointSize * ORN_BACK2);
    float endLocation = nextXLocation + (relPointSize * ORN_BACK_ALL);
    float startLocation = endLocation;
    
	if ([cypher orn1]) {
		[self drawOrnCypher:[cypher orn1] :nextXLocation :ornamentY withExtension:NO];
        startLocation -= relPointSize * ORN_START2;
	}
	if ([cypher orn1] && [cypher orn2]) {
        if ([[cypher orn1] hasAccidental]) {
            if ([[cypher orn1] accBracketOn]) startLocation -= (relPointSize * ORN_START2_ACCBRACK);
            else startLocation -= (relPointSize * ORN_START2_ACC);
        }
        else startLocation -=  relPointSize * ORN_START_NONE;
        
        nextXLocation = startLocation + (relPointSize * ORN_BACK_ALL);
		[self drawOrnCypher:[cypher orn2] :nextXLocation :ornamentY withExtension:YES];
        
	}
	if ([cypher orn1] && [cypher orn2] && [cypher orn3]) {
        if ([[cypher orn2] hasAccidental]) {
            if ([[cypher orn2] accBracketOn]) startLocation -= (relPointSize * ORN_START2_ACCBRACK);
            else startLocation -= (relPointSize * ORN_START2_ACC);
        }
        else startLocation -= relPointSize * ORN_START_NONE;
        nextXLocation = startLocation + (relPointSize * ORN_BACK_ALL);
		[self drawOrnCypher:[cypher orn3] :nextXLocation :ornamentY withExtension:YES];
    }
    
    float fromX = (startLocation + endLocation) / 2.0;
    float fromY = ornamentY - (pSize * HOOK_END);
    if ([cypher orn1]) {
        if ([[cypher orn1] octave] < 0) {
            fromY += ([[cypher orn1] octave] * (relPointSize * ORN_DOT_YOFF));
        }
    }
    if ([cypher orn1]) [self drawHook:fromX :fromY :toX :toY];
    
    
    if ([cypher gift]) {
        float giftX = xPos + (pSize * GIFT_XOFF);
        if ([cypher scaleDegree] == EXTENDER) giftX += (pSize * GIFT_EXTENDER_XOFF);
        else if ([cypher hasAugDot]) {
            giftX += (pSize * GIFT_DOT_XOFF);
        }
        [self drawOrnCypher:[cypher gift] :giftX :ornamentY withExtension:NO];
        float giftFromX = giftX - (pSize * GIFT_FROM_X);
        float giftFromY = yPos;
        float giftToX = giftX;
        float giftToY = ornamentY - (pSize * GIFT_TO_Y);
        
        if ([[cypher gift] octave] < 0) {
            giftToY += ([[cypher gift] octave] * (relPointSize * ORN_DOT_YOFF));
        }
        
        [self drawGiftHook:giftFromX :giftFromY :giftToX :giftToY];
    }
}
/*********************************************************************/
- (void)drawOrnCypher:(OrnStruct *)cypherStruct :(float)xPos :(float)yPos withExtension:(BOOL)hasExtension
{
	int numberOfBeams = 2;
	int numDots = abs([cypherStruct octave]);
	BOOL above = ([cypherStruct octave] > 0 ? YES : NO);
	int i;
    
    float pSize = pointSize * CYPHER_ORN_SIZE;
    
	[DRAWER setMusicFont:pSize];
    
    char lString[4];
    int scaleDegree = [cypherStruct scaleDegree];
    if (scaleDegree == EXTENDER) {
        [DRAWER PSDrawBeam:xPos - (pSize * EXTENDER_XOFF) : yPos - (pSize * EXTENDER_YOFF) : xPos + (pSize * EXTENDER_XOFF2) : yPos - (pSize * EXTENDER_YOFF) : pSize * EXTENDER_THICKNESS];
    }
    else if (scaleDegree == CCPERCUSSIONSYMBOL) {
        sprintf((char *)lString, "X");
        [DRAWER placeNormalCharAt:(char *)lString : xPos - (pSize * X_CHAR_XOFF) : yPos - (pSize * CHAR_YOFF) : [NSFont fontWithName:@"Helvetica-Bold" size:pSize]];
    }
    else {
        sprintf((char *)lString, "%d", [cypherStruct scaleDegree]);
        [DRAWER placeNormalCharAt:(char *)lString : xPos - (pSize * CHAR_XOFF) : yPos - (pSize * CHAR_YOFF) : [NSFont fontWithName:@"Helvetica-Bold" size:pSize]];
    }
    if (scaleDegree < EXTENDER) {
        sprintf((char *)lString,".");
        for (i = 1;i <= numDots; i++) {
            if (above) {
                [DRAWER placeNormalCharAt:(char *)lString : xPos - (pSize * REGISTER_DOT_XOFF) : yPos + (pSize * REGISTER_DOT_Y_ABOVE) + (i * (pSize * DOT_SPACING))  : [NSFont fontWithName:@"Times-Roman" size:pSize * DOT_SIZE]];
            }
            else {
                [DRAWER placeNormalCharAt:(char *)lString : xPos - (pSize * REGISTER_DOT_XOFF) : yPos - (pSize * REGISTER_DOT_Y_BELOW) - ((numberOfBeams * (pSize * CYPHER_BEAM_DIST)) + (i * (pSize * DOT_SPACING))) : [NSFont fontWithName:@"Times-Roman" size:pSize * DOT_SIZE]];
            }
        }
        if ([cypherStruct cypherAccidental] != NOACC) {
            [self drawCypherAcc:xPos :yPos :[cypherStruct cypherAccidental] :[cypherStruct accBracketOn] :pSize];
        }
    }
    for (i=1; i <= numberOfBeams;i++){
        if (hasExtension) [DRAWER PSDrawBeam:xPos - (pSize * CYPHER_BEAM_XOFF) : yPos - (pSize * CYPHER_BEAM_YOFF) - (i * pSize * CYPHER_BEAM_DIST) : xPos + (CYPHER_BEAM_EXT_X * pSize) :
                                     yPos - (pSize * CYPHER_BEAM_YOFF) - (i * pSize * CYPHER_BEAM_DIST) : (pSize* CYPHER_BEAM_THICK)];
        else [DRAWER PSDrawBeam:xPos - (pSize * CYPHER_BEAM_XOFF) : yPos - (pSize * CYPHER_BEAM_YOFF) - (i * pSize * CYPHER_BEAM_DIST) : xPos + (CYPHER_BEAM_XOFF2 * pSize) :
                        yPos - (pSize * CYPHER_BEAM_YOFF) - (i * pSize * CYPHER_BEAM_DIST) : (pSize * CYPHER_BEAM_THICK)];
    }
}
/******************************************************************/
- (void)drawDurationFromNoteType:(float)xPos :(float)yPos :(int)noteType :(float)pSize
{
	char lString[4];
	sprintf((char *)lString,".");
  	if (noteType == CYPHER_QDOT || noteType == CYPHER_EDOT || noteType == CYPHER_SDOT)
		[DRAWER placeNormalCharAt:(char *)lString : xPos + (pSize * DOT_XOFFSET) : yPos - (pSize * DOT_TALL_YOFF) :[NSFont fontWithName:@"Times-Roman" size:(DOT_SIZE * pSize)]];
    [self drawCypherBeam:xPos :yPos :noteType :pSize];
}
/******************************************************************/
- (void)drawCypherBeam:(float)xPos :(float)yPos :(int)noteType :(float)pSize
{
    if ([self beamsFromType:noteType] > 0) {
        NSMutableArray *array = [NSMutableArray arrayWithCapacity:4];
        [score collectCyphers:array :measureNum :voiceNum :beatPos including:self];
        if ([array count] && self == [array lastObject]) {
            [self drawBeamGroupIncluding:array :pSize];
        }
        [array removeAllObjects];
    }
}
/******************************************************************/

- (void)drawBeamGroupIncluding:(NSMutableArray *)array :(float) pSize
{
    NWCypher *current = [array objectAtIndex:0];
    int numberOfBeams = [self beamsFromType:[[current cypher] noteType]];
    int i;
    float startX = [current x1] - (pSize * CYPHER_BEAM_XOFF);
    float startY = [current y1] - (pSize * CYPHER_BEAM_YOFF);
    float endX = [current x1] + (pSize * CYPHER_BEAM_XOFF2);
    float thick = pSize * CYPHER_BEAM_DIST;
    float bThick = pSize * CYPHER_BEAM_THICK;
    if ([array count] == 1) {
        for (i = 1; i <= numberOfBeams; i++) {
            [DRAWER PSDrawBeam:startX : startY - (i * thick) : endX : startY - (i * thick) : bThick];
        }
    }
    else {
        int minBeams = numberOfBeams;
        for (i = 1; i < [array count]; ++i) {
            int nt = [[[array objectAtIndex:i] cypher] noteType];
            int nb = [self beamsFromType:nt];
            if (nb < minBeams) minBeams = nb;
        }
        endX = [[array lastObject] beamEnd];
        int j;
        for (j = 1; j <= minBeams; j++) {
            [DRAWER PSDrawBeam:startX : startY - (j * thick) : endX : startY - (j * thick) : bThick];
        }
        endX = [self beamEnd];
        int cBeams = numberOfBeams;
        for (i = 1; i < [array count]; ++i) {
            int nb = [self beamsFromType:[[[array objectAtIndex:i] cypher] noteType]];
            if (nb < cBeams && cBeams > minBeams) {
                if (cBeams >  minBeams) {
                    for (j = minBeams; j <= cBeams; j++) {
                        [DRAWER PSDrawBeam:startX : startY - (j * thick) : endX : startY - (j * thick) : bThick];
                    }
                }
                startX = [[array objectAtIndex:i] beamStart];
            }
            else if (nb > cBeams) {
                if (cBeams > minBeams) {
                    for (j = minBeams; j <= cBeams; j++) {
                        [DRAWER PSDrawBeam:startX : startY - (j * thick) : endX : startY - (j * thick) : bThick];
                    }
                }
                startX = [[array objectAtIndex:i] beamStart];
            }
            cBeams = nb;
            endX = [[array objectAtIndex:i] beamEnd];
            
        }
        if (cBeams > 1) {
            for (j = 2; j <= cBeams; j++) {
                [DRAWER PSDrawBeam:startX : startY - (j * thick) : endX : startY - (j * thick) : bThick];
            }
        }
    }
}
/******************************************************************/
- (float)beamEnd
{
    return x1 + (pointSize * CYPHER_BEAM_XOFF2);
    
}
/******************************************************************/
- (float)beamStart
{
    return x1 - (pointSize * CYPHER_BEAM_XOFF);
}
/******************************************************************/
- (void)drawCypherAcc:(float) xPosition :(float)yPosition :(int)accType :(BOOL)brackOn :(float)pSize
{
    xPosition -= (pSize * ACC_XPOS);
    yPosition += (pSize * ACC_YPOS);
    
    float bracketXOffset = pSize * ACC_BRACK_XOFF;
    float bracketXExtra = pSize * ACC_BRACK_EXTRA;
    float bracketYOffset = pSize * ACC_BRACK_YOFF;
    
    
    float actualFontSize = pSize;
    float doubleFlatExtra = pSize * ACC_DFL_EXTRA;
    
    float dsExtra = pSize * ACC_DS_EXTRA;
    float shExtra = pSize * ACC_SH_EXTRA;
    float natExtra = pSize * ACC_NAT_EXTRA;
	[DRAWER setMusicFont:actualFontSize];
    switch (accType) {
        case DBLSHARP:
            if (brackOn) {
                [DRAWER placeMusicCharCodeAt:CG_ACCBRACKET : 5 : xPosition-bracketXOffset : yPosition - bracketYOffset : actualFontSize];
                [DRAWER placeMusicCharCodeAt:CG_DSHARP : 1 : xPosition-(bracketXExtra + dsExtra) : yPosition : actualFontSize];
            }
            else [DRAWER placeMusicCharCodeAt:CG_DSHARP : 1 : xPosition-dsExtra : yPosition : actualFontSize];
            break;
        case SHARP:
            if (brackOn) {
                [DRAWER placeMusicCharCodeAt:CG_ACCBRACKET : 5 : xPosition-bracketXOffset : yPosition - bracketYOffset : actualFontSize];
                [DRAWER placeMusicCharCodeAt:CG_SHARP : 1 : xPosition-(bracketXExtra + shExtra) : yPosition : actualFontSize];
            }
            else
                [DRAWER placeMusicCharCodeAt:CG_SHARP : 1 : xPosition-shExtra : yPosition : actualFontSize];
            break;
        case NATURAL:
            if (brackOn) {
                [DRAWER placeMusicCharCodeAt:CG_ACCBRACKET : 5 : xPosition-bracketXOffset : yPosition - bracketYOffset : actualFontSize];
                [DRAWER placeMusicCharCodeAt:CG_NATURAL : 1 : xPosition-(bracketXExtra + natExtra) : yPosition : actualFontSize];
            }
            else
                [DRAWER placeMusicCharCodeAt:CG_NATURAL : 1 :xPosition-natExtra : yPosition : actualFontSize];
            break;
        case FLAT:
            if (brackOn) {
                [DRAWER placeMusicCharCodeAt:CG_ACCBRACKET : 5 : xPosition-bracketXOffset : yPosition - bracketYOffset : actualFontSize];
                [DRAWER placeMusicCharCodeAt:CG_FLAT : 1 : xPosition-bracketXExtra : yPosition : actualFontSize];
            }
            else
                [DRAWER placeMusicCharCodeAt:CG_FLAT :  1 : xPosition : yPosition : actualFontSize];
            break;
        case DBLFLAT:
            if (brackOn) {
                [DRAWER placeMusicCharCodeAt:CG_ACCBRACKET : 5 : xPosition-bracketXOffset : yPosition - bracketYOffset : actualFontSize];
                [DRAWER placeMusicCharCodeAt:CG_DFLAT : 1 : xPosition-(doubleFlatExtra + bracketXExtra) : yPosition : actualFontSize];
            }
            else
                [DRAWER placeMusicCharCodeAt:CG_DFLAT : 1 : xPosition-doubleFlatExtra : yPosition : actualFontSize];
            break;
        default: break;
    }
}

/******************************************************************/
#define CYPHER_GRACE_DUR SIXTY_DUR

- (int)beamsFromType:(int) type
{
    if (![cypher durationBar]) return 0;
	if (type <= CYPHER_Q) return 0;
	else if (type <= CYPHER_E) return 1;
	else if (type <= CYPHER_S) return 2;
	else return 3;
}
/******************************************************************/
- (void)addNotes:(Player *)player :(int)trans :(float)startTime :(float)bMult :(int) vNum :(ScoreView *)theScore
{
    float theDur = [self midiDuration] * .95;
    int p;
    if (pitch > 0 && theDur > 0.0 && tiedFrom == nil) {
        float playAt = startTime + (beatPos * bMult);
        if ([cypher orn1]) {
            p = [[cypher orn1] pitch];
            [player addANote:self :p + trans :CYPHER_GRACE_DUR :DEF_VEL at:playAt-CYPHER_GRACE_DUR inVoice: vNum inScore:theScore];
            if ([cypher orn2]) {
                p = [[cypher orn2] pitch];
                [player addANote:self :p + trans :CYPHER_GRACE_DUR :DEF_VEL at:playAt-(CYPHER_GRACE_DUR * 2) inVoice: vNum inScore:theScore];
                if ([cypher orn3]) {
                    p = [[cypher orn3] pitch];
                    [player addANote:self :p + trans :CYPHER_GRACE_DUR :DEF_VEL at:playAt-(CYPHER_GRACE_DUR * 3) inVoice: vNum inScore:theScore];
                }
            }
        }
        if ([cypher gift]) {
            p = [[cypher gift] pitch];
            [player addANote:self :p + trans :CYPHER_GRACE_DUR :DEF_VEL at:playAt + theDur - CYPHER_GRACE_DUR inVoice: vNum inScore:theScore];
            
        }
        [player addANote:self :pitch + trans :theDur :DEF_VEL at:playAt inVoice: vNum inScore:theScore];
    }
}
/*******************************/
- (float)midiDuration
{
    float theDur = [self fullDuration];
    float addDur = [score checkForExtensionsPast:self];
    return theDur + addDur;
}
/*******************************/
- (float)fullDuration
{
    if (endsTie) return 0.0;
    else if (startsTie) return (noteDuration + [tiedTo addDuration]);
    else return noteDuration;
}
/*******************************/
- (float)addDuration
{
    if (startsTie) return noteDuration + [tiedTo addDuration];
    else if (endsTie) return noteDuration;
    else return 0.0;
}
/*************************************************/

- (CypherStruct *)cypher { return cypher; }
- (void)setCypher:(CypherStruct *)cy { cypher = cy; }

- (void)setPitch:(int)p { pitch = p; }
- (int)pitch { return pitch; }
- (void)setTupletValue:(int)t { tupletValue = t; }
- (void)setInTimeOf:(int)t { inTimeOf = t; }
- (int)tupletValue { return tupletValue; }
- (int)inTimeOf { return inTimeOf; }
- (BOOL)startsTie { return startsTie; }
- (BOOL)endsTie { return endsTie; }
- (BOOL)dottedTie { return dottedTie; }
- (NWCypher *)tiedTo { return tiedTo; }
- (NWCypher *)tiedFrom { return tiedFrom; }
- (void)setStartsTie:(BOOL)yesOrNo { startsTie = yesOrNo; }
- (void)setEndsTie:(BOOL)yesOrNo { endsTie = yesOrNo; }
- (void)setDottedTie:(BOOL)yesOrNo { dottedTie = yesOrNo; }
- (void)setTiedFrom:(NWCypher *)t { tiedFrom = t; }
- (void)setTiedTo:(NWCypher *)t { tiedTo = t; }
- (int)tiedTieID { return tiedToID; }
- (void)setTiedToID:(int)t { tiedToID = t; }

/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
    x1 = x2 = pos.x;
    y1 = y2 = pos.y;
    
}
/*******************************/
- (void)calcValuesInMove
{
    [self calcOffsets];
}
/*******************************/
- (void)adjustToSpine
{
    MSpine *spine = [score spineFromMeasure:measureNum];
    [self setx1:[spine getBeatPos:beatPos] + [staffAssoc x1] + xOffset];
}

/*******************************/
- (void)calcOffsets
{
    MSpine *spine = [score spineFromMeasure:measureNum];
    xOffset = x1 - ([spine getBeatPos:beatPos] + [staffAssoc x1]);
    [self countSteps];
    [self adjustToStaff];
}
/*******************************/
- (void)setx1:(float)x1Pos
{
    x1 = x2 = x1Pos;
}
/*******************************/
- (void)sety1:(float)y1Pos
{
    y1 = y2 = y1Pos;
}
/*******************************/
- (void)adjustToStaff
{
    [self sety1:[staffAssoc y1] + (steps * [staffAssoc staffSpace])];
    [self getExtendedEraseRect];
}
/*******************************/
- (float)getLeftEdge
{
    float leftEdge = (x1 + xOffset) - (pointSize * CYPHER_LEFT_OFF);
    if ([cypher cypherAccidental] != NOACC) {
        if ([cypher accBracketOn]) {
            leftEdge -= pointSize * CYPHER_LEFTACCBR_OFF;
        }
        else leftEdge -= pointSize * CYPHER_LEFTACC_OFF;
    }
    if ([cypher orn1]) {
        if ([cypher orn2]) {
            if ([cypher orn3]) {
                if ([[cypher orn3] hasAccidental]) leftEdge -= pointSize * CYPHER_LEFT_ORN3ACC;
                else leftEdge -= pointSize * CYPHER_LEFT_ORN3;
            }
            if ([[cypher orn2] hasAccidental]) leftEdge -= pointSize * CYPHER_LEFT_ORN2ACC;
            else leftEdge -= pointSize * CYPHER_LEFT_ORN2;
        }
        if ([[cypher orn1] hasAccidental]) leftEdge -= pointSize * CYPHER_LEFT_ORN1ACC;
        else leftEdge -= pointSize * CYPHER_LEFT_ORN1;
    }
    return leftEdge;
}
// this is called by the formatter - treat the ornament as if it is an accidental since it is offset to the left
// of the main image - and it should work the same way as an accidental...
/*******************************/
- (float)accidentalWidth
{
    float noteLeft = (x1 + xOffset) - (pointSize * CYPHER_ACC_WIDTH);
    float l = [self getLeftEdge];
    return (noteLeft - l);
    
}
/*******************************/
- (float)getRightEdge
{
    float rightEdge = (x1 + xOffset) + (pointSize * CYPHER_ACC_WIDTH);
    if ([cypher gift]) rightEdge += pointSize * CYPHER_RIGHT;
    return rightEdge;
}
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect = NSMakeRect(x1 - pointSize * CYPHER_ERASE_LEFT, y1 - pointSize * CYPHER_ERASE_BOTTOM, pointSize * CYPHER_ERASE_WIDTH, pointSize * CYPHER_ERASE_HEIGHT);
    return theRect;
}

/*******************************/
- (NSRect)getImageRect
{
    float l = [self getLeftEdge];
    float r = [self getRightEdge];
    NSRect theRect = NSMakeRect(l, y1 - pointSize * CYPHER_IMAGE_OFFX, r - l, pointSize);
    return theRect;
}

/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
    
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    tiedToID = ((startsTie && tiedTo) ? [tiedTo imageID] : NO_IMAGE);

    [super encodeWithCoder:aCoder];
 	if ([CONTROLLER activity] == EXPORTING_IPAD) {
        [aCoder encodeObject:cypher forKey:@"cypher"];
        [aCoder encodeInt:tupletValue forKey:@"tupletValue"];
        [aCoder encodeInt:inTimeOf forKey:@"inTimeOf"];
        [aCoder encodeBool:startsTie forKey:@"startsTie"];
        [aCoder encodeBool:endsTie forKey:@"endsTie"];
        [aCoder encodeInt:tiedToID forKey:@"tiedToID"];
	}
	else {
        [aCoder encodeObject:cypher];
        [aCoder encodeValuesOfObjCTypes:"ii", &tupletValue, &inTimeOf];
        [aCoder encodeValuesOfObjCTypes:"ccci", &startsTie, &endsTie, &dottedTie, &tiedToID];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    int activity = [CONTROLLER activity];
    int rVersion = [CONTROLLER readVersion];
    self = [super initWithCoder:aDecoder];
	if ([CONTROLLER importFromIPad] == YES) {
        cypher = [aDecoder decodeObjectForKey:@"cypher"];
        tupletValue = [aDecoder decodeIntForKey:@"tupletValue"];
        inTimeOf = [aDecoder decodeIntForKey:@"inTimeOf"];
        if (activity == OPENING_FILE && rVersion < 337) {
            startsTie = NO;
            endsTie = NO;
            dottedTie = NO;
            tiedToID = NO_IMAGE;
        }
        else {
            startsTie = [aDecoder decodeBoolForKey:@"startsTie"];
            endsTie = [aDecoder decodeBoolForKey:@"endsTie"];
            dottedTie = [aDecoder decodeBoolForKey:@"dottedTie"];
            tiedToID = [aDecoder decodeIntForKey:@"tiedToID"];
        }
    }
    else {
        cypher = [aDecoder decodeObject];
		[aDecoder decodeValuesOfObjCTypes:"ii", &tupletValue, &inTimeOf];
        if (activity == OPENING_FILE && rVersion < 337) {
            startsTie = NO;
            endsTie = NO;
            dottedTie = NO;
            tiedToID = NO_IMAGE;
        }
        else {
            [aDecoder decodeValuesOfObjCTypes:"ccci", &startsTie, &endsTie, &dottedTie, &tiedToID];
        }
    }
    return self;
}

/*******************************/
- (int)direction { return DOWN; }  // this is needed for slurs...
/*******************************/
- (float)slurTop
{
    float pos = y1 + (pointSize * CYPHER_SLUR_TOP);
	BOOL above = ([cypher octave] > 0 ? YES : NO);
    if (above) pos += [cypher octave] * (pointSize * CYPHER_SLUR_DOT);
    return pos;
}
/*******************************/
- (float)tieTop
{
    float pos = y1 + (pointSize * CYPHER_TIE_TOP);
    return pos;
}

/*******************************/
- (float)slurBottom
{
    return y1 - (pointSize * CYPHER_SLUR_BOTTOM);
}

/*******************************/
- (void)copyDataTo:(NWCypher *)newObj
{
    [super copyDataTo:newObj];
    [newObj setCypher:[cypher copy]];
    [newObj setTupletValue:tupletValue];
    [newObj setInTimeOf:inTimeOf];
    [newObj setStartsTie:startsTie];
    [newObj setEndsTie:endsTie];
    [newObj setDottedTie:dottedTie];
    [newObj setTiedFrom:tiedFrom];
    [newObj setTiedTo:tiedTo];
  
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWCypher *newObj = [[NWCypher allocWithZone:zone] init];
    [self copyDataTo:newObj];

    return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWCypher");
#endif	

}

/*******************************/
- (void)createExtenderCypherFrom:(id)note inKey:(int)key
{
    cypher = [[CypherStruct alloc] init];
    [cypher setAccBracketOn:NO];
    [cypher setCypherAccidental:NOACC];
    [cypher setNoteType:3];
    [cypher setScaleDegree:EXTENDER];
    [cypher setKey:key];
    [cypher setPitch:-1];
}
/*******************************/
- (void)createCypherFrom:(id)note inKey:(int)key
{
    int p = 0;
    if (isANote([note routineCode])) {
        p = [note keyNote];
    }
    float dur = [note noteDuration];
    int noteSteps = [note steps];
    cypher = [[CypherStruct alloc] init];
    [cypher setAccBracketOn:NO];
    [cypher setCypherAccidental:NOACC];
    [cypher setKey:key];
    [cypher setPitch:p];
    float realDur = dur;
    if ([note tuplet] == 3) realDur = durRound(dur * 3.0 / 2.0);
    else if ([note tuplet] == 5) realDur = durRound(dur * 5.0 / 4.0);
    if (realDur == 1.5) [cypher setNoteType:3];
    else if (realDur == 1.0) [cypher setNoteType:4];
    else if (realDur == 0.75) [cypher setNoteType:5];
    else if (realDur == 0.5) [cypher setNoteType:6];
    else if (realDur == 0.375) [cypher setNoteType:7];
    else if (realDur == 0.25) [cypher setNoteType:8];
    else if (realDur == 0.125) [cypher setNoteType:9];
    if (isARest([note routineCode])) {
        [cypher setScaleDegree:0];
    }
    else {
        int clef = [note clef];
        int index = noteSteps;
        if (clef == 0) clef = TREBLECLEF;
        index += getBaseValue(clef);
        int keyBase = keyStepArray[key + KEY_OFFSET];
        int oct = 0;
        int number = (index - keyBase) + 1;
        while (number <= 0) {
            number += STEPS_PER_OCTAVE;
            oct--;
        }
        while (number >= 8) {
            number -= STEPS_PER_OCTAVE;
            oct++;
        }
        [cypher setScaleDegree:number];
        [cypher setOctave:oct];
        int calcPitch = [self getPitch:number :oct :keyStartArray[key + KEY_OFFSET] :NOACC];
        int diff = p - calcPitch;
        int keySigAccidental = keySigTable[((key+FLAT_KEYS)*STEPS_PER_OCTAVE)+
                                           (index % STEPS_PER_OCTAVE)];
        if (diff) [cypher setCypherAccidental:keySigAccidental + diff];
    }
}
/**********************************************/
- (int)getPitch:(int)scaleDegree :(int)octave :(int)keyPitch :(int)acc
{
    if (scaleDegree == CCPERCUSSIONSYMBOL || scaleDegree == 0) return 0;
    else if (scaleDegree == EXTENDER) return -1;
    else {
        int baseNote = scaleDiatonic[scaleDegree-1];
        int p = keyPitch + baseNote + (octave * SEMITONES_PER_OCTAVE);
        if (acc != NOACC) p += acc;
        return p;
    }
}
/**********************************************/

/**********************************************/
- (void)drawTie
{
	System *nextSystem;
	System *thisSystem;
	int tieLocation = [PREFERENCES tieLocation];
    float thick = [NSApp slurThickness] * pointSize;
    float addHeight = TIE_INCREMENT * tieHeight;
    float addY = TIE_INCREMENT * tieYOffset;
    float addY2 = TIE_INCREMENT * tieYOffset2;
    float addStart = TIE_INCREMENT * tieStartXOffset;
    float addEnd = TIE_INCREMENT * tieEndXOffset;
	float tieStartX = (tieLocation ? TIESTART_X2 : TIESTART_X);
	float tieEndX = (tieLocation ? TIEEND_X2 : TIEEND_X);
	float x1Pos, x2Pos;
	BOOL fixed = [PREFERENCES uniformTieHeight];
	x1Pos = x1;
    float y1Pos = [self tieTop];
	nextSystem = [score findSystemFromMeasure:[tiedTo measureNum]];
	thisSystem = [score findSystemFromMeasure: measureNum];
	if (thisSystem != nextSystem) {
		x2Pos = [thisSystem lastBarlineOnSystem];
        if (dottedTie) [DRAWER PSDrawDottedTie:x1Pos - NOTEHALFWIDTH + tieStartX + addStart :
									   y1Pos + TIESTART_Y + addY : x2Pos : y1Pos + TIESTART_Y + addY :
									   pointSize : (float)tieDirection : addHeight : thick : fixed];
        else [DRAWER PSDrawTie:x1Pos - NOTEHALFWIDTH + tieStartX + addStart :
					   y1Pos + TIESTART_Y + addY : x2Pos : y1Pos + TIESTART_Y + addY :
					   pointSize : (float)tieDirection : addHeight : thick : fixed];
        if ([score findPageOfMeasure:[tiedTo measureNum]] == [score findPageOfMeasure:measureNum]) {
            if (dottedTie) [tiedTo drawShortDottedTie];
            else [tiedTo drawShortTie];
        }
    }
    else {
        x2Pos = [tiedTo x1];
        float y2Pos = [tiedTo tieTop];
        if (dottedTie) [DRAWER PSDrawDottedTie:x1Pos - NOTEHALFWIDTH + tieStartX + addStart :
                                       y1Pos + TIESTART_Y + addY :
                                       x2Pos - NOTEHALFWIDTH - tieEndX + addEnd :
                                       y2Pos + TIESTART_Y + addY2 :
                                       pointSize : (float)tieDirection : addHeight : thick : fixed];
        else [DRAWER PSDrawTie:x1Pos - NOTEHALFWIDTH + tieStartX + addStart :
                       y1Pos + TIESTART_Y + addY :
                       x2Pos - NOTEHALFWIDTH - tieEndX + addEnd :
                       y2Pos + TIESTART_Y + addY2 :
                       pointSize : (float)tieDirection : addHeight : thick : fixed];
		}
}
/*******************************/
- (void)drawShortTie
{
	float x1Pos = x1;
	float tieEndX = ([PREFERENCES tieLocation] ? TIEEND_X2 : TIEEND_X);
    float thick = [NSApp slurThickness] * pointSize;
    float addHeight = TIE_INCREMENT * tieHeight;
    [DRAWER PSDrawTie:[[score spineFromMeasure:measureNum] startMeasure] :
			  [self tieTop] + TIESTART_Y : x1Pos - NOTEHALFWIDTH - tieEndX : [self tieTop] + TIESTART_Y :
			  pointSize : (float)tieDirection : addHeight : thick : [PREFERENCES uniformTieHeight]];
}
/*******************************/
- (void)drawShortDottedTie
{
	float x1Pos = x1;
	float tieEndX = ([PREFERENCES tieLocation] ? TIEEND_X2 : TIEEND_X);
    float thick = [NSApp slurThickness] * pointSize;
    float addHeight = TIE_INCREMENT * tieHeight;
    [DRAWER PSDrawDottedTie:[[score spineFromMeasure:measureNum] startMeasure] :
					[self tieTop] + TIESTART_Y : x1Pos - NOTEHALFWIDTH - tieEndX : [self tieTop] + TIESTART_Y :
					pointSize : (float)tieDirection : addHeight : thick : [PREFERENCES uniformTieHeight]];
}
/*******************************/
- (void)findTies
{
    NWCypher *foundImage;
    if (tiedToID != NO_IMAGE) {
        foundImage = [score findNoteImageWithID:tiedToID beginningAt:measureNum];
        if (foundImage) {
            [self setTiedTo:foundImage];
            [foundImage setTiedFrom:self];
			[self getExtendedEraseRect];
        }
    }
}
- (BOOL)isExtendedNote { return NO; }
- (int)tuningValue { return 0; }  // always 0

@end
