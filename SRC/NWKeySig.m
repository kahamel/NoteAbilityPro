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
#import "CustomKeySig.h"

/*******************************/

#define POINT_SIZE [staffAssoc pointSize]
#define STEP ([staffAssoc pointSize] / 8)
#define SHARPSTEP ([staffAssoc pointSize] / 13)
#define FLATSTEP ([staffAssoc pointSize] / 11)
#define NATSTEP ([staffAssoc pointSize] / 12)
#define NATWIDTH ([staffAssoc pointSize] * .27)
#define CLEF_OFFSET ([staffAssoc pointSize] *.75)
#define ASHARP 3
#define MAX_ACC 7
#define BARLINE_XOFFSET ([staffAssoc pointSize] * .15)
#define BRACE_XOFFSET ([staffAssoc pointSize] * .75)

#define ACCWIDTH ([staffAssoc pointSize] * .3)
#define SHARP_WIDTH ([staffAssoc pointSize] * .3)
#define FLAT_WIDTH ([staffAssoc pointSize] * .3)
#define NAT_WIDTH ([staffAssoc pointSize] * .3)
#define INSET ([staffAssoc pointSize] * .1)
#define INSET2 ([staffAssoc pointSize] * .12)

/*******************************/
#define NWSTEP 3
#define NWSHARPSTEP 7
#define NWFLATSTEP 6
/*******************************/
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

@implementation NWKeySig

/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
        visible = YES;
        routineCode = KEYSIG;
        useNaturals = NO;
    }
    return self;
}
/*******************************/
- (void)setUseNaturals:(BOOL)yesOrNo
{
    useNaturals = yesOrNo;
}
/*******************************/
- (void)setKSClefType:(int)cType
{
    clefType = cType;
}
/*******************************/
- (void)setStaffAssoc:(id)theStaff
{
    staffAssoc = theStaff;
}
/*******************************/
- (void)setKeySig:(int)theKeySig
{
    keySig = theKeySig;
}
/*******************************/  
- (void)calcWidth
{
    int pKey;
    width = 0.0;
    if (visible && keySig) {
		if (keySig > MAX_SHARP) {
			[self calcCustomWidth];
		}
		else {
			if (useNaturals && measureNum > 0) {
				pKey = [[[score mInfoList] objectAtIndex:measureNum-1]
									keySigOn:[staffAssoc gStaffNum]];
				if (pKey != keySig) {
					if (pKey == C_MAJOR) width = ACCWIDTH * [self countAccidentals:keySig];
					else if (keySig == C_MAJOR) width = ACCWIDTH * [self countAccidentals:pKey];
					else if (keySig < C_MAJOR && pKey > C_MAJOR)
						width = ACCWIDTH * ([self countAccidentals:keySig] + [self countAccidentals:pKey]);
					else if (keySig > C_MAJOR && pKey < C_MAJOR)
						width = ACCWIDTH * ([self countAccidentals:keySig] + [self countAccidentals:pKey]);
					else if (keySig > C_MAJOR) {
						if (keySig > pKey) width = ACCWIDTH * [self countAccidentals:keySig];
						else width = ACCWIDTH * [self countAccidentals:pKey];
					}
					else {
						if (keySig < pKey) width = ACCWIDTH * [self countAccidentals:keySig];
						else width = ACCWIDTH * [self countAccidentals:pKey];
					}
				}
                else width = ACCWIDTH * [self countAccidentals:keySig];
			}
			else width = ACCWIDTH * [self countAccidentals:keySig];
		}
	}
}
/*******************************/
- (void)calcCustomWidth
{
	int pKey;
	CustomKeySig *customKS = nil;
	width = 0.0;
	if (keySig == CUSTOM_1) customKS = [score customKeySig1];
	else customKS = [score customKeySig2];
	if (useNaturals && measureNum > 0) {
		pKey = [[[score mInfoList] objectAtIndex:measureNum-1]
				keySigOn:[staffAssoc gStaffNum]];
		width = ACCWIDTH * [self countAccidentals:pKey];
	}
	if (customKS) {
		width += ACCWIDTH * ([customKS keySigWidth]);
	}
 }

/*******************************/
- (int)countAccidentals:(int)kSig
{
	if (kSig > MAX_SHARP) {
		if (kSig == CUSTOM_1) return [[score customKeySig1] keySigWidth];
		else return [[score customKeySig2] keySigWidth];
	}
	return khAbs(kSig);
}
/*******************************/
- (void)drawImage
{
    int pKey = 0;
    float startPos = x1;
    if (visible) {
        [self setColor];
        [DRAWER setMusicFont:[staffAssoc pointSize]];
        if (useNaturals && measureNum > 0) {
            pKey = [[[score mInfoList] objectAtIndex:measureNum-1]
                                keySigOn:[staffAssoc gStaffNum]];
        }
        if (pKey != keySig) {
            [self drawCombination:pKey];
        }
		else {
			if (keySig < 0) [self drawFlats:keySig startingAt:startPos];
			else if (keySig > 0 && keySig <= MAX_SHARP) [self drawSharps:keySig startingAt:startPos];
			else if (keySig > MAX_SHARP) [self drawCustomKeySig:keySig :startPos]; 
		}
    }
}
/*******************************/
#define CUSTOMKEY_YOFFSET (STEP * 5.0)
/*******************************/
- (void)drawCustomKeySig:(int)kSig :(float)startPos
{
	CustomKeySig *customKS = nil;
	CustomAccArray *accArray;
	float yPos = y1 - CUSTOMKEY_YOFFSET;  // moves us to the staff below the bottom line
	if (kSig == CUSTOM_1) customKS = [score customKeySig1];
	else customKS = [score customKeySig2];	
	if (customKS) {
		accArray = [customKS getAccArray];
        [DRAWER PSDrawCustomKeySig:startPos : yPos : clefType : pointSize : accArray];
	}
}
/*******************************/
- (void)drawCustomKeySigNaturals:(int)kSig :(float)startPos
{
	CustomKeySig *customKS = nil;
	CustomAccArray *accArray;
	float yPos = y1 - CUSTOMKEY_YOFFSET; 
	if (kSig == CUSTOM_1) customKS = [score customKeySig1];
	else customKS = [score customKeySig2];	
	if (customKS) {
		accArray = [customKS getAccArray];
        [DRAWER PSDrawCustomKeySigNaturals:startPos : yPos : clefType : pointSize :accArray];
	}
}
/*******************************/
- (void)drawCombination:(int)pKey
{
    float startPos = x1;
	
	if (keySig > MAX_SHARP || pKey > MAX_SHARP) {
		[self drawNaturals:pKey startingAt:startPos :0];
        startPos += NATWIDTH * [self countAccidentals:pKey];
		if (keySig > MAX_SHARP) 
			[self drawCustomKeySig:keySig :startPos + INSET2];
		else if (keySig > C_MAJOR) 
			 [self drawSharps:keySig startingAt:startPos + INSET2];
		else if (keySig < C_MAJOR) 
			 [self drawFlats:keySig startingAt:startPos + INSET2];
		width = ACCWIDTH * ([self countAccidentals:pKey] + [self countAccidentals:keySig]);
	}
    else if (keySig == C_MAJOR) {
        [self drawNaturals:pKey startingAt:startPos :0];
        width = ACCWIDTH * [self countAccidentals:pKey];
    }
    else if (keySig < C_MAJOR && pKey > C_MAJOR) {
        [self drawNaturals:pKey startingAt:startPos : 0];
        startPos += NATWIDTH * [self countAccidentals:pKey];
        [self drawFlats:keySig startingAt:startPos + INSET2];
        width = ACCWIDTH * ([self countAccidentals:keySig] + [self countAccidentals:pKey]);
    }
    else if (keySig > C_MAJOR && pKey < C_MAJOR) {
        [self drawNaturals:pKey startingAt:startPos : 0];
        startPos += NATWIDTH * [self countAccidentals:pKey];
        [self drawSharps:keySig startingAt:startPos + INSET2];
        width = ACCWIDTH * ([self countAccidentals:pKey] + [self countAccidentals:keySig]);
    }
    else if (keySig > C_MAJOR) {
        if (keySig > pKey) {
            [self drawSharps:keySig startingAt:startPos];
            width = ACCWIDTH * [self countAccidentals:keySig];
        }
        else {
            [self drawNaturals:pKey startingAt:startPos :keySig];
            startPos += (NATWIDTH * ([self countAccidentals:pKey] - [self countAccidentals:keySig]));
            [self drawSharps: keySig startingAt:startPos + INSET2];
            width = ACCWIDTH * [self countAccidentals:pKey];
        }
    }
    else {
        if (keySig < pKey) {
            [self drawFlats:keySig startingAt:startPos];
            width = ACCWIDTH * [self countAccidentals:keySig];
        }
        else {
            [self drawNaturals:pKey startingAt:startPos :keySig];
            startPos += (NATWIDTH * ([self countAccidentals:pKey] - [self countAccidentals:keySig]));
            [self drawFlats: keySig startingAt:startPos + INSET2];
            width = ACCWIDTH * [self countAccidentals:pKey];
        }
    }
}
/*******************************/
- (void)drawNaturals:(int)numNat startingAt:(float)startPos :(int)index
{
    int i;
    int (*arrayPtr)[];
    float step = STEP;
    float accStep = NAT_WIDTH;
    float xPos = startPos+INSET;
    float yPos = y1;
    if (clefType != NULLIMAGE && clefType != PERCCLEF && clefType != PERC2CLEF){
		if (numNat > MAX_SHARP) {		
			[self drawCustomKeySigNaturals:numNat :startPos];	
		}
        else if (numNat < C_MAJOR) {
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
                case BASSOCTUPCLEF: arrayPtr = &flatBass; break;
                default: arrayPtr = &flatTreble; break;
            }
            numNat = khAbs(numNat);
            index = khAbs(index);
            for (i = 0; i < index; i++) yPos += (*arrayPtr)[i]*step;
            for (i = index ; i < numNat; i++) {
                yPos += (*arrayPtr)[i]*step;
                [DRAWER placeMusicCharCodeAt:CG_NATURAL : 1 : xPos : yPos : pointSize];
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
            for (i = 0; i < index; i++) yPos += (*arrayPtr)[i]*step;
            for (i = index ; i < numNat; i++) {
                yPos += (*arrayPtr)[i]*step;
                [DRAWER placeMusicCharCodeAt:CG_NATURAL : 1 : xPos : yPos : pointSize];
                xPos += accStep;
            }
        }
    }
}
/*******************************/
- (void)drawSharps:(int)numSharps startingAt:(float)startPos
{
    int i;
    int (*arrayPtr)[];
    float step = STEP;
    float accStep = SHARP_WIDTH;  // CHANGED JULY 15/99
    float xPos = startPos+INSET;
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
              [DRAWER placeMusicCharCodeAt:CG_SHARP : 1 : xPos : yPos : pointSize];
            xPos += accStep;
        }
    }
    width = ACCWIDTH * [self countAccidentals:keySig];
}
/*******************************/
- (void)drawFlats:(int)numFlats startingAt:(float)startPos
{
    int i;
    int (*arrayPtr)[];
    float step = STEP;
    float accStep = FLAT_WIDTH;
    float xPos = startPos+INSET;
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
              [DRAWER placeMusicCharCodeAt:CG_FLAT : 1 : xPos : yPos : pointSize];
            xPos += accStep;
        }
    }
    width = ACCWIDTH *[self countAccidentals:keySig];
}
/*******************************/
- (void)setOffset
{
	if (!barline) xOffset = 0.0;
	else xOffset = ([barline isKindOfClass:[NWSystemBarline class]] ?
		BARLINE_XOFFSET : BRACE_XOFFSET);
}
/*******************************/
- (float)width
{
    return width;
}
/*******************************/
- (int)keySig
{
    return keySig;
}
/*******************************/
- (id)barline
{
    return barline;
}
/*******************************/
- (int)routineCode
{
    return routineCode;
}
/*******************************/
- (void)setSpine:(MSpine *)theSpine
{
    mSpine = theSpine;
}
/*******************************/
- (void)setBarline:(id)theBarline
{
    barline = theBarline;
}
/*******************************/
- (void)setx1:(float)x1Pos
{
	if (!barline) x1 = x2 = x1Pos + xOffset;
    else x1 = x2 = [barline x1] + xOffset;
}
/*******************************/
- (void)sety1:(float)y1Pos
{
    y1 = y2 = [staffAssoc midLine];
}
/*******************************/
- (BOOL)visible
{
    return visible;
}
/*******************************/
- (void)setVisible:(BOOL)yesOrNo
{
    visible = yesOrNo;
}
/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
    if (visible) {
        if (keySig > 0) [self writeNWSharpKS:keySig :outStream];
        else if (keySig < 0) [self writeNWFlatKS:keySig :outStream];
    }
}
/*******************************/
- (void)writeNWSharpKS:(int)numSharps :(NSMutableData *)outStream
{
    int i;
    int xPos = (int)x1;
    int yPos = (int)y1;
    int (*arrayPtr)[];
    switch (clefType){
        case TREBLECLEF: arrayPtr = &sharpTreble; break;
        case ALTOCLEF: arrayPtr = &sharpAlto; break;
        case TENORCLEF: arrayPtr = &sharpTenor; break;
        case BASSCLEF: arrayPtr = &sharpBass; break;
        default: arrayPtr = &sharpTreble; break;
    }
    for (i = 0 ; i < numSharps; i++) {
        xPos += NWSHARPSTEP;
        yPos += (*arrayPtr)[i] * NWSTEP;
        writeNWSharp((short)(nWXCoord(xPos)),
                     (short)(nWGrid([CONVERTER nWYCoord:yPos])), outStream);
    }
}
/*******************************/
- (void)writeNWFlatKS:(int)numFlats :(NSMutableData *)outStream
{
    int i;
    int xPos = (int)x1;
    int yPos = (int)y1;
    int (*arrayPtr)[];
    switch (clefType){
        case TREBLECLEF: arrayPtr = &flatTreble; break;
        case ALTOCLEF: arrayPtr = &flatAlto; break;
        case TENORCLEF: arrayPtr = &flatTenor; break;
        case BASSCLEF: arrayPtr = &flatBass; break;
        default: arrayPtr = &flatTreble; break;
    }
    for (i = 0 ; i > numFlats; i--) {
        xPos += NWFLATSTEP;
        yPos += (*arrayPtr)[-i] * NWSTEP;
        writeNWFlat((short)(nWXCoord(xPos)),
                    (short)(nWGrid([CONVERTER nWYCoord:yPos])), outStream);
    }
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
    int activity = [CONTROLLER activity];
    int rVersion = [CONTROLLER readVersion];
	if ([CONTROLLER importFromIPad] == YES) {
		keySig = [aDecoder decodeIntForKey:@"keySig"];
		clefType = [aDecoder decodeIntForKey:@"clefType"];
		visible = [aDecoder decodeBoolForKey:@"visible"];
		if (activity == OPENING_FILE && rVersion < 121) {
			useNaturals = NO;
			[self calcWidth];
		}
		else {
			useNaturals = [aDecoder decodeBoolForKey:@"useNaturals"];
			width = [aDecoder decodeFloatForKey:@"width"];
		}    
	}
	else {
		[aDecoder decodeValuesOfObjCTypes:"iic", &keySig, &clefType, &visible];
		if (activity == OPENING_FILE && rVersion < 121) {
			useNaturals = NO;
			[self calcWidth];
		}
		else [aDecoder decodeValuesOfObjCTypes:"cf", &useNaturals, &width];
	}
    barline	= nil;
    mSpine = nil;
    score = nil;
    return self;
}
/******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
	    [aCoder encodeInt:keySig forKey:@"keySig"];
 	   [aCoder encodeInt:clefType forKey:@"clefType"];
	    [aCoder encodeBool:visible forKey:@"visible"];
	    [aCoder encodeBool:useNaturals forKey:@"useNaturals"];
	    [aCoder encodeFloat:width forKey:@"width"];
	}
	else {
		[aCoder encodeValuesOfObjCTypes:"iic", &keySig, &clefType, &visible];
		[aCoder encodeValuesOfObjCTypes:"cf", &useNaturals, &width];
	}
}
/*******************************/
- (void)setWidth:(float)w { width = w; }
    /*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect = NSMakeRect(x1 - pointSize * .25, y1 - pointSize, width + (pointSize * .5), pointSize * 2);
    return theRect;
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
    [newObj setVisible:visible];
    [(NWKeySig *)newObj setKeySig:keySig];
    [newObj setKSClefType:clefType];
    [(NWKeySig *)newObj setWidth:width];
    [newObj setBarline:barline];
    [newObj setSpine:mSpine];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWKeySig *newObj = [[NWKeySig allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWKeySig\n");
#endif	

}
/*******************************/

@end
