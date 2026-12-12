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

#import <stdio.h>
#import "NWAll.h"
/******************g*************/
#define STEP ([staffAssoc pointSize] / 8)
#define SHARPSTEP (pointSize / 13)
#define NATSTEP (pointSize / 12)
#define FLATSTEP (pointSize / 11)
#define KS_XOFF (pointSize * .2)
#define KS_YOFF (pointSize * .5)
#define KS_HEIGHT (pointSize * 1.25)
#define MAX_ACC 7
#define ACCWIDTH (pointSize * .27)
#define SHARP_WIDTH (pointSize * .27)
#define FLAT_WIDTH (pointSize * .27)
#define NATWIDTH (pointSize * .27)
#define INSET (pointSize * .1)
#define INSET2 (pointSize * .12)
static int sharpTreble[MAX_ACC] = {4,-3,4,-3,-3,4,-3};
static int sharpAlto[MAX_ACC] = {3,-3,4,-3,-3,4,-3};
static int sharpTenor[MAX_ACC] = {-2,4,-3,4,-3,4,-3};
static int sharpBaritone[MAX_ACC] = {0,-3,4,-3,4,-3,4};
static int sharpBass[MAX_ACC] = {2,-3,4,-3,-3,4,-3};
static int sharpCAlto[MAX_ACC] = {1,-3,4,-3,-3,4,-3};
static int sharpSoprano[MAX_ACC] = {-1,-3,4,-3,4,4,-3};
static int flatTreble[MAX_ACC] = {0,3,-4,3,-4,3,-4};
static int flatAlto[MAX_ACC] = {-1,3,-4,3,-4,3,-4};
static int flatTenor[MAX_ACC] = {1,3,-4,3,-4,3,-4};
static int flatBass[MAX_ACC] = {-2,3,-4,3,-4,3,-4};
static int flatBaritone[MAX_ACC] = {3,-4,3,-4,3,-4,3};
static int flatCAlto[MAX_ACC] = {-3,3,-4,3,3,-4,3};
static int flatSoprano[MAX_ACC] = {2,-4,3,-4,3,3,-4};
/*******************************/

@implementation NWMoveableKeySig

/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
        routineCode = MOVEKEYSIG;
        previousKey = C_MAJOR;
    }
    return self;
}

/*******************************/
- (void)drawImage
{
	float startPos = x1;
    if (NSIntersectsRect(imageBounds,updateRect)) {    
        if (visible && keySig) {
            [self setColor];
            [DRAWER setMusicFont:pointSize];
//			if (previousKey != keySig && keySig) {
//				[self drawCombination:previousKey :cg];
//			}
//			else {
				if (keySig >= NAT_KS_BASE) [self drawNaturals:keySig - NAT_C_MAJOR startingAt:startPos];
 	           else if (keySig > 0) [self drawSharps:keySig startingAt:startPos];
 	           else if (keySig < 0) [self drawFlats:keySig startingAt:startPos];
//			}
            [self drawCP];
        }
    }
}
/*******************************/
- (int)countAccidentals:(int)kSig
{
	return khAbs(kSig);
}
/*******************************/
- (void)drawCombination:(int)pKey
{
    float startPos = x1;
	
	if (keySig > MAX_SHARP || pKey > MAX_SHARP) {
		[self drawNaturals:pKey startingAt:startPos :0];
        startPos += NATWIDTH * [self countAccidentals:pKey];
		if (keySig > C_MAJOR) 
			[self drawSharps:keySig startingAt:startPos + INSET2];
		else if (keySig < C_MAJOR) 
			[self drawFlats:keySig startingAt:startPos + INSET2];
	}
    else if (keySig == C_MAJOR) {
        [self drawNaturals:pKey startingAt:startPos :0];
    }
    else if (keySig < C_MAJOR && pKey > C_MAJOR) {
        [self drawNaturals:pKey startingAt:startPos : 0];
        startPos += NATWIDTH * [self countAccidentals:pKey];
        [self drawFlats:keySig startingAt:startPos + INSET2];
    }
    else if (keySig > C_MAJOR && pKey < C_MAJOR) {
        [self drawNaturals:pKey startingAt:startPos : 0];
        startPos += NATWIDTH * [self countAccidentals:pKey];
        [self drawSharps:keySig startingAt:startPos + INSET2];
     }
    else if (keySig > C_MAJOR) {
        if (keySig > pKey) {
            [self drawSharps:keySig startingAt:startPos];
         }
        else {
            [self drawNaturals:pKey startingAt:startPos :keySig];
            startPos += (NATWIDTH * ([self countAccidentals:pKey] - [self countAccidentals:keySig]));
            [self drawSharps: keySig startingAt:startPos + INSET2];
        }
    }
    else {
        if (keySig < pKey) {
            [self drawFlats:keySig startingAt:startPos];
        }
        else {
            [self drawNaturals:pKey startingAt:startPos :keySig];
            startPos += (NATWIDTH * ([self countAccidentals:pKey] - [self countAccidentals:keySig]));
            [self drawFlats: keySig startingAt:startPos + INSET2];
        }
    }
}

/*******************************/
- (void)drawNaturals:(int)numNat startingAt:(float)startPos
{
    int i;
    int (*arrayPtr)[];
    float step = STEP;
    float accStep = NATWIDTH;
    float xPos = startPos + INSET;
    float yPos = y1;
    if (numNat < C_MAJOR) {
        numNat = khAbs(numNat);
        switch (clefType) {
            case TREBLECLEF: arrayPtr = &flatTreble; break;
            case BASSCLEF: arrayPtr = &flatBass; break;
            case ALTOCLEF: arrayPtr = &flatAlto; break;
            case TENORCLEF: arrayPtr = &flatTenor; break;
            case SOPRANOCLEF: arrayPtr = &flatTreble; break;
            case TTREBLECLEF: arrayPtr = &flatTreble; break;
            case BASSOCTCLEF: arrayPtr = &flatBass; break;
            case TREBLEDOUBLECLEF: arrayPtr = &flatTreble; break;
            case BASSDOUBLECLEF: arrayPtr = &flatBass; break;
            case FRENCHCLEF: arrayPtr = &flatBass; break;
            case CALTOCLEF: arrayPtr = &flatCAlto; break;
            case CSOPRANOCLEF: arrayPtr = &flatSoprano; break;
            case CBARITONECLEF: arrayPtr = &flatBaritone; break;
            case BARITONECLEF: arrayPtr = &flatBaritone; break;
            case BASSOCLEF: arrayPtr = &flatTreble; break;
            default: arrayPtr = &flatTreble; break;
        }
        numNat = khAbs(numNat);
        for (i = 0 ; i < numNat; i++) {
           yPos += (*arrayPtr)[i]*step;
            [DRAWER placeMusicCharCodeAt:CG_NATURAL :1 :xPos :yPos :pointSize];
           xPos += accStep;
        }
    }
    else {
        switch (clefType) {
            case TREBLECLEF: arrayPtr = &sharpTreble; break;
            case BASSCLEF: arrayPtr = &sharpBass; break;
            case ALTOCLEF: arrayPtr = &sharpAlto; break;
            case TENORCLEF: arrayPtr = &sharpTenor; break;
            case SOPRANOCLEF: arrayPtr = &sharpTreble; break;
            case TTREBLECLEF: arrayPtr = &sharpTreble; break;
            case BASSOCTCLEF: arrayPtr = &sharpBass; break;
            case TREBLEDOUBLECLEF: arrayPtr = &sharpTreble; break;
            case BASSDOUBLECLEF: arrayPtr = &sharpBass; break;
            case FRENCHCLEF: arrayPtr = &sharpBass; break;
            case CALTOCLEF: arrayPtr = &sharpCAlto; break;
            case CSOPRANOCLEF: arrayPtr = &sharpSoprano; break;
            case CBARITONECLEF: arrayPtr = &sharpBaritone; break;
            case BARITONECLEF: arrayPtr = &sharpBaritone; break;
            case BASSOCLEF: arrayPtr = &sharpTreble; break;
            default: arrayPtr = &sharpTreble; break;
        }
        for (i = 0 ; i < numNat; i++) {
            yPos += (*arrayPtr)[i]*step;
            [DRAWER placeMusicCharCodeAt:CG_NATURAL :1 :xPos :yPos :pointSize];
            xPos += accStep;
        }
    }
}
/*******************************/
- (void)drawSharps:(int)numSharps startingAt:(float)startPos
{
    int i;
    int (*arrayPtr)[];
    float step = STEP;
    float accStep = SHARP_WIDTH;
    float xPos = startPos + INSET;
    float yPos = y1;
    if (clefType != NULLIMAGE && clefType != PERCCLEF && clefType != PERC2CLEF){
        switch (clefType){
            case TREBLECLEF: arrayPtr = &sharpTreble; break;
            case BASSCLEF: arrayPtr = &sharpBass; break;
            case ALTOCLEF: arrayPtr = &sharpAlto; break;
            case TENORCLEF: arrayPtr = &sharpTenor; break;
            case SOPRANOCLEF: arrayPtr = &sharpTreble; break;
            case TTREBLECLEF: arrayPtr = &sharpTreble; break;
            case BASSOCTCLEF: arrayPtr = &sharpBass; break;
            case TREBLEDOUBLECLEF: arrayPtr = &sharpTreble; break;
            case BASSDOUBLECLEF: arrayPtr = &sharpBass; break;
            case FRENCHCLEF: arrayPtr = &sharpBass; break;
            case CALTOCLEF: arrayPtr = &sharpCAlto; break;
            case CSOPRANOCLEF: arrayPtr = &sharpSoprano; break;
            case CBARITONECLEF: arrayPtr = &sharpBaritone; break;
            case BARITONECLEF: arrayPtr = &sharpBaritone; break;
            case BASSOCLEF: arrayPtr = &sharpTreble; break;
            case BASSOCTUPCLEF: arrayPtr = &sharpBass; break;
            default: arrayPtr = &sharpTreble; break;
        }
        for (i = 0 ; i < numSharps; i++) {
            yPos += (*arrayPtr)[i]*step;
            [DRAWER placeMusicCharCodeAt:CG_SHARP :1 :xPos :yPos :pointSize];
            xPos += accStep;
        }
    }
}
/*******************************/
- (void)drawFlats:(int)numFlats startingAt:(float)startPos
{
    int i;
    int (*arrayPtr)[];
    float step = STEP;
    float accStep = FLAT_WIDTH;
    float xPos = startPos + INSET;
    float yPos = y1;
    if (clefType != NULLIMAGE && clefType != PERCCLEF && clefType != PERC2CLEF){
        switch (clefType){
            case TREBLECLEF: arrayPtr = &flatTreble; break;
            case BASSCLEF: arrayPtr = &flatBass; break;
            case ALTOCLEF: arrayPtr = &flatAlto; break;
            case TENORCLEF: arrayPtr = &flatTenor; break;
            case SOPRANOCLEF: arrayPtr = &flatTreble; break;
            case TTREBLECLEF: arrayPtr = &flatTreble; break;
            case BASSOCTCLEF: arrayPtr = &flatBass; break;
            case TREBLEDOUBLECLEF: arrayPtr = &flatTreble; break;
            case BASSDOUBLECLEF: arrayPtr = &flatBass; break;
            case FRENCHCLEF: arrayPtr = &flatBass; break;
            case CALTOCLEF: arrayPtr = &flatCAlto; break;
            case CSOPRANOCLEF: arrayPtr = &flatSoprano; break;
            case CBARITONECLEF: arrayPtr = &flatBaritone; break;
            case BARITONECLEF: arrayPtr = &flatBaritone; break;
            case BASSOCLEF: arrayPtr = &flatTreble; break;
            case BASSOCTUPCLEF: arrayPtr = &flatBass; break;
            default: arrayPtr = &flatTreble; break;
        }
        for (i = 0 ; i > numFlats; i--) {
            yPos += (*arrayPtr)[-i]*step;
            [DRAWER placeMusicCharCodeAt:CG_FLAT :1 :xPos :yPos :pointSize];
            xPos += accStep;
        }
    }
}
/*******************************/

/*******************************/
- (void)setKSClefType:(int)cType
{
    clefType = cType;
}
/*******************************/
- (void)setStaffAssoc:(NWStaff *)theStaff
{
    staffAssoc = theStaff;
}
/*******************************/
- (void)setKeySig:(int)theKeySig
{
    keySig = theKeySig;
}
/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
    [self setx1:pos.x];
    [self sety1:pos.y];
}
/*******************************/
- (void)calcValuesInMove
{
    [self calcOffsets];
}
/*******************************/
- (void)calcOffsets
{
    [score checkInSameMeasure:self];
    beatPos = [score getBeatPosFromX:x1 inMeasure:measureNum];
    [self setStaffAssoc:[score closestStaff:y1]];
    [self countSteps];
    clefType = [[[score mInfoList] objectAtIndex:measureNum]
                clefOn:[staffAssoc gStaffNum] at:beatPos];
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
}
/*******************************/
- (void)setPreviousKey:(int)pKey
{
	previousKey = pKey;
}
/*******************************/
- (int)previousKey { return previousKey; }
/*******************************/
- (NSRect)getEraseRect
{
    float theWidth;
    NSRect theRect;
    if (keySig >= 0) theWidth = (keySig + 1) * SHARP_WIDTH;
    else theWidth = (-keySig + 1) * FLAT_WIDTH;
    theRect = NSMakeRect(x1 - (pointSize * .2), y1 - (pointSize * .75), theWidth + (pointSize*.4), (pointSize * 2.0));
    return theRect;
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
	[newObj setPreviousKey:previousKey];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWMoveableKeySig *newObj = [[NWMoveableKeySig allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
    int activity = [CONTROLLER activity];
    int rVersion = [CONTROLLER readVersion];
	if ([CONTROLLER importFromIPad] == YES) {
		if (activity == OPENING_FILE && rVersion < 298) {
			previousKey = C_MAJOR;
		}
		else previousKey = [aDecoder decodeIntForKey:@"previousKey"];
	}
	else {
		if (activity == OPENING_FILE && rVersion < 298) {
			previousKey = C_MAJOR;
		}
		else [aDecoder decodeValuesOfObjCTypes:"i", &previousKey]; 
	}
    return self;
}
/******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
	    [aCoder encodeInt:previousKey forKey:@"previousKey"];
	}
	else {
	    [aCoder encodeValuesOfObjCTypes:"i", &previousKey];
	}
}
/******************************/
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWMoveableKeySig\n");
#endif	

}
/*******************************/
@end
