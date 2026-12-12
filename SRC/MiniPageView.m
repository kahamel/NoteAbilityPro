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

#define BASE_SCALE 4.0
#define MINI_INCH (scale / 72.0)
#define MINI_MUL (measureDiv[measurementUnit] / scale)
#define LEDGER (imageSize / (scale * 4))
#define STAFFHEIGHT (imageSize / scale)
#define BR_WIDTH (imageSize / (scale * 3))
#define KS_WIDTH ((imageSize * 1.0) / scale)
#define REAL_HALFLEDGER (imageSize / 8)
#define REAL_LEDGER (imageSize / 4)
#define CLEF_OFFSET ((imageSize * 1.5 )/ scale)
#define BASE_WIDTH 612.0
#define BASE_HEIGHT 792.0
#define MAX_STAVES 40
#define VIEW_SIZE 208
#define TICKHEIGHT (STAFFHEIGHT * .25)
#define CUT_OFFSET (STAFFHEIGHT /8.0)
extern NSColor *ltYellowColor;
extern int measurementUnit;
//static int clefData[NEW_MAX_STAVES]= {TREBLECLEF,BASSCLEF,0,0,0,0,0,0,0,0,
//    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
//    0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0};

@implementation MiniPageView

/***************************/
- (id)initWithFrame:(NSRect)frameRect
{
    self = [super initWithFrame:frameRect];
    if (self) [self doInit];
    return self;
}
/***************************/
- (void)setMeasureUnit
{
    [self setFrame];
}
/***************************/
- (void)doInit
{
    sPerPage = 5;
    sPerSystem = 2;
    mPerSystem = 3;
    imageSize = 24.0;
    distStaff = 8.0; // was 7.5 now 8.0
    distSystem = 12.0;   // was 8.0 now 12.0
    scale = 4.0;
    paperRect = NSMakeRect(0.0,0.0,612.0/scale, 792.0/scale);
    paperRect.origin.x = (VIEW_SIZE - paperRect.size.width) * .5;
    paperRect.origin.y = (VIEW_SIZE - paperRect.size.height) * .5;
    [systemSlider setIntValue:24];  // should now be 24 was 16
    [staffSlider setIntValue:16]; // should now be 16 was 15
    [self setFrame];
}
/***************************/
- (void)setDefaults
{
    register int i;
    [self doInit];
    clefData[0] = TREBLECLEF;
    clefData[1] = BASSCLEF;
    for (i = 2; i < NEW_MAX_STAVES; i++) clefData[i] = 0;
    //	for(i = 0; i < MAX_STAFF_SPACING; ++i) staffSpacing[i] = DEFAULT_BETWEEN1;
}
/***************************/
- (void)setDimensions
{
    float width = [[[docSetupOutlet pageDataOutlet] cellAtRow:0 column:0] floatValue] *
    measureDiv[measurementUnit];
    float height = [[[docSetupOutlet pageDataOutlet] cellAtRow:1 column:0] floatValue] *
    measureDiv[measurementUnit];
    if (height > width)
        scale = (height / BASE_HEIGHT) * BASE_SCALE;
    else scale = (width / BASE_HEIGHT) * BASE_SCALE;
    paperRect.size = NSMakeSize(width / scale, height / scale);
    paperRect.origin.x = (VIEW_SIZE - paperRect.size.width) * .5;
    paperRect.origin.y = (VIEW_SIZE - paperRect.size.height) * .5;
    [self fitOnPage:self];
    
}
/***************************/
- (void)changeDimensions:sender
{
    float width = [[[docSetupOutlet pageDataOutlet] cellAtRow:0 column:0] floatValue] *
    measureDiv[measurementUnit];
    float height = [[[docSetupOutlet pageDataOutlet] cellAtRow:1 column:0] floatValue] *
    measureDiv[measurementUnit];
    paperRect.size = NSMakeSize(width / scale, height / scale);
    paperRect.origin.x = (VIEW_SIZE - paperRect.size.width) * .5;
    paperRect.origin.y = (VIEW_SIZE - paperRect.size.height) * .5;
    [self fitOnPage:self];
}
/***************************/
// USER has entered their own dimensions - need to set a new scale value since the paper size
- (void)passDimensions:sender
{
    float width = [[[docSetupOutlet pageDataOutlet] cellAtRow:0 column:0] floatValue] *
    measureDiv[measurementUnit];
    float height = [[[docSetupOutlet pageDataOutlet] cellAtRow:1 column:0] floatValue] *
    measureDiv[measurementUnit];
    if (height > width)
        scale = (height / BASE_HEIGHT) * BASE_SCALE;
    else scale = (width / BASE_HEIGHT) * BASE_SCALE;
    paperRect.size = NSMakeSize(width / scale, height / scale);
    paperRect.origin.x = (VIEW_SIZE - paperRect.size.width) * .5;
    paperRect.origin.y = (VIEW_SIZE - paperRect.size.height) * .5;
	[self drawMiniPage:self];
    
}
/***************************/
- (void)setFrameSize:(NSSize)newSize
{
    [super setFrameSize:newSize];
}
/***************************/
- (void)drawMiniPage:sender
{
    sPerPage = [sPPOutlet intValue];
    sPerSystem = [sPSOutlet intValue];
    mPerSystem = [mPSOutlet intValue];
    distSystem = [distSystemOutlet floatValue];
    distStaff = [distStavesOutlet floatValue];
    //    imageSize = [[docSetupOutlet imageSizeOutlet] floatValue];
    imageSize = 24.0;	// always 24
	
    [self display];
}
/***************************/
- (void)drawRect:(NSRect)rects
{
    [[NSColor lightGrayColor] set];
    NSRectFill([self bounds]);
    [ltYellowColor set];
    NSRectFill(paperRect);
    [self setFrame];
    [[NSColor whiteColor] set];
    NSRectFill(marginRect);
    [[NSColor blackColor] set];
    NSFrameRect(paperRect);
    [[NSColor blackColor] set];
    [self drawPage];
}
/***************************/
- (void)setFrame
{
    float mult = measureDiv[measurementUnit] / scale;
	id pageMargin = [docSetupOutlet pageMarginOutlet];
    float ox = paperRect.origin.x + [[pageMargin cellAtRow:2 column:0] floatValue] * mult;
    float oy = paperRect.origin.y + [[pageMargin cellAtRow:1 column:0] floatValue] * mult;
    float width = paperRect.size.width - (([[[docSetupOutlet pageMarginOutlet] cellAtRow:3 column:0] floatValue] * mult) + ([[pageMargin cellAtRow:2 column:0] floatValue] *mult));
    float height = paperRect.size.height - (([[[docSetupOutlet pageMarginOutlet] cellAtRow:0 column:0] floatValue] * mult) + ([[pageMargin cellAtRow:1 column:0] floatValue] * mult));
    marginRect = NSMakeRect(ox, oy, width, height);
}
/***************************/
- (void)drawPage
{
    int i,j;
    float yPos = NSMaxY(marginRect) - (STAFFHEIGHT / 2);
    float x1Pos = NSMinX(marginRect);
    float x2Pos = NSMaxX(marginRect);
    float bStart;
	float ktInset = 0.0;
	float kInset = 0.0;
	float spacing = 0.0;
    [DRAWER setMusicFont:STAFFHEIGHT];
    for (i = 0; i < sPerPage; i++) {
        bStart = yPos + (STAFFHEIGHT / 2);
        [[NSColor lightGrayColor] set];
        [DRAWER drawLineWithWidth:x1Pos : yPos : x2Pos : yPos : STAFFHEIGHT];
        [self drawClef :x1Pos + BR_WIDTH :yPos - (STAFFHEIGHT / 2):0];
		if (i == 0) ktInset = [self drawTSKS :x1Pos + KS_WIDTH :yPos: 0];
		else kInset = [self drawKS :x1Pos + KS_WIDTH :yPos: 0];
		for (j = 1; j < sPerSystem; j++) {
		 	spacing = [docSetupOutlet staffSpacingBelow:j-1];
          	yPos -= (STAFFHEIGHT + (LEDGER * spacing));
            [[NSColor lightGrayColor] set];
            [DRAWER drawLineWithWidth:x1Pos : yPos : x2Pos : yPos : STAFFHEIGHT];
            [self drawClef :x1Pos + BR_WIDTH :yPos - (STAFFHEIGHT / 2):j];
			if (i == 0) ktInset = [self drawTSKS :x1Pos + KS_WIDTH :yPos :j];
			else kInset = [self drawKS :x1Pos + KS_WIDTH :yPos :j];
        }
        [[NSColor blackColor] set];
		[self drawBrace:x1Pos :bStart :yPos - (STAFFHEIGHT / 2)];
        if (i == 0) [self drawMeasures:bStart :yPos - (STAFFHEIGHT / 2) :ktInset];
		else [self drawMeasures:bStart :yPos - (STAFFHEIGHT / 2) :kInset];
        yPos -= (STAFFHEIGHT + (LEDGER * distSystem));
    }
}
/***************************/
#define KS_MULT ((imageSize * .27) / scale)
#define TS_OFF ((imageSize * .25) / scale)
- (float)drawTSKS:(float)x1 :(float)y1 :(int)staffNum
{
	int ks = [docSetupOutlet keySignature];
	int num = [docSetupOutlet numBeats];
	int denom = [docSetupOutlet beatType];
	int clef = clefData[staffNum];
	float offset = 0.0;
    [DRAWER PSDrawKeySig:ks :x1 :y1 :clef :STAFFHEIGHT];
    offset = (abs(ks) * KS_MULT) + TS_OFF;
    x1 += offset;
    if (num == CUT_CODE) {
        [DRAWER setMusicFont:STAFFHEIGHT];
        [DRAWER placeMusicCharCodeAt:CG_CUTTIME :1 :x1 - CUT_OFFSET :y1 :STAFFHEIGHT];
    }
    
    else if (num == COMMON_CODE)    {
        [DRAWER setMusicFont:STAFFHEIGHT];
        [DRAWER placeMusicCharCodeAt:CG_COMMONTIME :1 :x1 - CUT_OFFSET :y1 :STAFFHEIGHT];
    }
    
    else
        [DRAWER PSDrawTS:x1 :y1 :num :denom :STAFFHEIGHT :0];
    return offset;
}
/***************************/
- (float)drawKS:(float)x1 :(float)y1 :(int)staffNum
{
	int ks = [docSetupOutlet keySignature];
	int clef = clefData[staffNum];
	float offset = 0.0;
    [DRAWER PSDrawKeySig:ks :x1 :y1 :clef :STAFFHEIGHT];
	offset = (abs(ks) * KS_MULT);
	return offset;
}
/***************************/
- (void)drawBrace:(float)x1 :(float)y1 :(float)y2
{
	float offset = 0.0;
	int i;
	int bType = [docSetupOutlet	braceType];
    [DRAWER drawRLineWithWidth:x1 :y1 :0.0 :y2-y1 :0.5];
    switch(bType) {
        case PIANO_BRACE:
            [DRAWER PSPianoBrace:x1-1 :y1 :x1-1 :y2 :STAFFHEIGHT]; break;
        case STRAIGHT_BRACE:
            [DRAWER PSBrace:x1-1 :y1 :y2 :STAFFHEIGHT]; break;
        case VOCALPIANO_BRACE:
            if (sPerSystem > 2) {
                for (i = 0; i < sPerSystem - 2; ++i) {
                    offset += STAFFHEIGHT + (LEDGER * distStaff);
                }
                y1 -= offset;
                [DRAWER PSPianoBrace:x1-1 :y1 :x1-1 :y2 :STAFFHEIGHT];
            }
            else [DRAWER PSPianoBrace:x1-1 :y1 :x1-1 :y2 :STAFFHEIGHT];
            break;
		case BL_BRACE:
		case NO_BRACE:
			break;
		case CUSTOM_BRACE:
			[self drawCustomBraces:x1 :y1];
			break;
	}
}
/***************************/
- (int)checkOffsetOf:(int)counter
{
	int br = [docSetupOutlet getBraceDataAt:counter];
	int brData1, brData2;
	register int i;
	int offset = 0;
	for (i = 0; i < counter; i = i + 2) {
		brData1 = [docSetupOutlet getBraceDataAt:i];
		brData2 = [docSetupOutlet getBraceDataAt:i+1];
		if (brData1 <= br && brData2 >= br) offset++;
	}
	return offset;
}
/***************************/
#define OFFSETVALUE (STAFFHEIGHT / 4.0)
#define START_OFFSETVALUE (STAFFHEIGHT / 5.0)

- (void)drawCustomBraces:(float)x1 :(float)y1
{
    int brData1, brData2, prevBL;
	int brType;
	float yAdj, yAdjB;
	BOOL shouldContinue = YES;
	int counter = 0;
	int offset = 0;
	float fOffset = 0.0;
	brData1 = brData2 = 0;
	while (shouldContinue && counter < MAX_BRACEDATA) {
		prevBL = brData2;
		brData1 = [docSetupOutlet getBraceDataAt:counter];
		offset = [self checkOffsetOf:counter];
		fOffset = START_OFFSETVALUE + (offset * OFFSETVALUE);
        
		brData2 = [docSetupOutlet getBraceDataAt:counter+1];
		brType = [docSetupOutlet getBraceTypeAt:counter/2];
		if (brData1 == 0 || brData2 == 0) shouldContinue = NO;
		else {
			if (brData1 <= sPerSystem && brData2 <= sPerSystem) {
				yAdj = y1 - ([docSetupOutlet distanceToStaff:brData1 -1] * LEDGER);
 				yAdjB = y1 - (([docSetupOutlet distanceToStaff:brData2 - 1] * LEDGER) + STAFFHEIGHT);
				switch(brType) {
                    case 0:    [DRAWER PSPianoBrace:x1-fOffset :yAdj :x1-fOffset :yAdjB :STAFFHEIGHT]; break;
                      case 1: [DRAWER PSBrace:x1-fOffset :yAdj :yAdjB :STAFFHEIGHT]; break;
                      case 2: [DRAWER PSThinBrace2:1-fOffset :yAdj :yAdjB :STAFFHEIGHT]; break;
				}
			}
		}
		counter += 2;
	}
}
/***************************/
// adjust for keysig and time sig...
- (void)drawMeasures:(float)yPos1 :(float)yPos2 :(float)inset
{
    int i, j, blData1, blData2;
    int counter = 0;
	int blType = [docSetupOutlet barlineType];
	int bType;
	BOOL spatialScore = [docSetupOutlet isSpatialScore];
	BOOL shouldContinue;
	float yAdj, yAdjB;
    float dist = (marginRect.size.width - (CLEF_OFFSET+inset)) / mPerSystem;
    float xPos = NSMinX(marginRect) + CLEF_OFFSET + inset;
    for (i = 0; i < mPerSystem; i++){
		xPos += dist;
		switch(blType) {
			case SYSTEM_BARLINE:
                if (spatialScore) [DRAWER drawRLineWithWidth:xPos :yPos1 :0.0 :TICKHEIGHT :0.5];
                else [DRAWER drawRLineWithWidth:xPos :yPos1 :0.0 :yPos2-yPos1 :0.5];
                break;
			case STAFF_BARLINE:
				yAdj = yPos1;
				for (j = 0; j < sPerSystem; j++) {
                    if (spatialScore) [DRAWER drawRLineWithWidth:xPos :yAdj :0.0 :TICKHEIGHT :0.5];
                    else [DRAWER drawRLineWithWidth:xPos :yAdj :0.0 :-STAFFHEIGHT :0.5];
                    yAdj -= (STAFFHEIGHT + (LEDGER * distStaff));
				}
				break;
			case VOCALPIANO_BARLINE:
                yAdj = yPos1;
                if (sPerSystem > 2) {
                    for (j = 0; j < sPerSystem-2; j++) {
                        if (spatialScore) [DRAWER drawRLineWithWidth:xPos :yAdj :0.0 :TICKHEIGHT :0.5];
                        else [DRAWER drawRLineWithWidth:xPos :yAdj :0.0 :-STAFFHEIGHT :0.5];
                        yAdj -= (STAFFHEIGHT + (LEDGER * distStaff));
                    }
                }
                if (spatialScore) [DRAWER drawRLineWithWidth:xPos :yAdj :0.0 :TICKHEIGHT :0.5];
                else [DRAWER drawRLineWithWidth:xPos :yAdj :0.0 :yPos2-yAdj :0.5];
                break;
			case NO_BARLINE:
				break;
			case DOTTED_BARLINE:
                [DRAWER PSSetDotted:STAFFHEIGHT];
                [DRAWER drawRLineWithWidth:xPos :yPos1 :0.0 :yPos2-yPos1 :0.5];
                [DRAWER PSSetSolid:STAFFHEIGHT];
				break;
			case CUSTOM_BARLINE:
                shouldContinue = YES;
                counter = 0;
                blData1 = blData2 = 0;
                bType = 0;
                while (shouldContinue && counter < MAX_BARLINEDATA) {
                    blData1 = [docSetupOutlet getBarlineDataAt:counter];
                    blData2 = [docSetupOutlet getBarlineDataAt:counter+1];
                    bType = [docSetupOutlet getBarlineTypeAt:counter/2];
                    if (blData1 == 0 || blData2 == 0) shouldContinue = NO;
                    else {
                        if (blData1 <= sPerSystem && blData2 <= sPerSystem) {
                            yAdj = yPos1 - ((blData1 - 1) * (STAFFHEIGHT + (LEDGER * distStaff)));
                            yAdjB = yPos1 - (((blData2 - 1) * (STAFFHEIGHT + (LEDGER * distStaff))) + STAFFHEIGHT);
                            if (bType == 0)
                                if (spatialScore) [DRAWER drawRLineWithWidth:xPos :yAdj :0.0 :TICKHEIGHT :0.5];
                                else [DRAWER drawRLineWithWidth:xPos :yAdj :0.0 :yAdjB-yAdj :0.5];
                            else {
                                [DRAWER PSSetDotted:STAFFHEIGHT];
                                [DRAWER drawRLineWithWidth:xPos :yAdj :0.0 :yAdjB-yAdj :0.5];
                                [DRAWER PSSetSolid:STAFFHEIGHT];
                            }
                        }
                    }
                    counter += 2;
                }
                break;
		}
    }
}

/***************************/
#define BASS_NUMBER_OFFSET_X (STAFFHEIGHT * .15)
#define NUMBER_SIZE (STAFFHEIGHT / 2)
#define NUMBER_OFFSET_X (STAFFHEIGHT * .2)
#define NUMBER_OFFSET_Y (STAFFHEIGHT * .7)
#define BASS_NUMBER_OFFSET_Y (STAFFHEIGHT * .4)
#define BASS_NUMBER_OFFSET2_Y (STAFFHEIGHT * 1.2)
#define BASS_NUMBER_OFFSET_X (STAFFHEIGHT * .15)
#define BASS_NUMBER_OFFSET2_X (STAFFHEIGHT * .02)
#define S_NUMBER_SIZE (STAFFHEIGHT / 2)
#define S_NUMBER_OFFSET_X (STAFFHEIGHT * .23)
#define S_NUMBER_OFFSET2_X (STAFFHEIGHT * .12)
#define S_NUMBER_OFFSET_Y (STAFFHEIGHT * 1.35)
#define PERC_DISTANCE (STAFFHEIGHT / 6)
#define PERC_OFFSET (STAFFHEIGHT / 4)
#define PERC_WIDTH (STAFFHEIGHT / 12)
#define PERC_START3 (STAFFHEIGHT * .125)
#define PERC_HEIGHT3 (STAFFHEIGHT * .75)
#define PERC2_LWIDTH (STAFFHEIGHT / 12)
#define PERC2_SCALE 2.5
#define PERC2_WIDTH .125
#define PERC2_START .125
#define PERC2_HEIGHT .75

- (void)drawClef:(float)xPos :(float)yPos :(int)staffNum
{
    NSBezierPath *path;
    int theClef = clefData[staffNum];
    [[NSColor blackColor] set];
    switch (theClef) {
        case TREBLECLEF: [DRAWER placeMusicCharCodeAt:CG_TREBLECLEF :1 :xPos :yPos :STAFFHEIGHT]; break;
        case ALTOCLEF: [DRAWER placeMusicCharCodeAt:CG_ALTOCLEF :1 :xPos :yPos :STAFFHEIGHT]; break;
        case TENORCLEF: [DRAWER placeMusicCharCodeAt:CG_ALTOCLEF :1 :xPos :yPos + LEDGER :STAFFHEIGHT]; break;
        case BASSCLEF: [DRAWER placeMusicCharCodeAt:CG_BASSCLEF :1 :xPos :yPos :STAFFHEIGHT]; break;
        case SOPRANOCLEF:
            [DRAWER placeCharAt:"8" :xPos + S_NUMBER_OFFSET_X :yPos + S_NUMBER_OFFSET_Y :[NSFont fontWithName:@"Helvetica-Oblique" size:S_NUMBER_SIZE]];
            [DRAWER setMusicFont:STAFFHEIGHT];
            [DRAWER placeMusicCharCodeAt:CG_TREBLECLEF :1 :xPos :yPos :STAFFHEIGHT]; break;
        case TTREBLECLEF:
            [DRAWER placeCharAt:"8" :xPos + NUMBER_OFFSET_X :yPos - NUMBER_OFFSET_Y :[NSFont fontWithName:@"Helvetica-Oblique" size:NUMBER_SIZE]];
            [DRAWER setMusicFont:STAFFHEIGHT];
            [DRAWER placeMusicCharCodeAt:CG_TREBLECLEF :1 :xPos :yPos :STAFFHEIGHT];
            break;
        case BASSOCTCLEF:
            [DRAWER placeCharAt:"8" :xPos + BASS_NUMBER_OFFSET_X :yPos - BASS_NUMBER_OFFSET_Y :[NSFont fontWithName:@"Helvetica-Oblique" size:NUMBER_SIZE]];
            [DRAWER setMusicFont:STAFFHEIGHT];
            [DRAWER placeMusicCharCodeAt:CG_BASSCLEF :1 :xPos :yPos :STAFFHEIGHT]; break;
        case TREBLEDOUBLECLEF:
            [DRAWER placeCharAt:"15" :xPos + S_NUMBER_OFFSET2_X :yPos + S_NUMBER_OFFSET_Y :[NSFont fontWithName:@"Helvetica-Oblique" size:S_NUMBER_SIZE]];
            [DRAWER setMusicFont:STAFFHEIGHT];
            [DRAWER placeMusicCharCodeAt:CG_TREBLECLEF :1 :xPos :yPos :STAFFHEIGHT]; break;
        case BASSDOUBLECLEF:
            [DRAWER placeCharAt:"15" :xPos + BASS_NUMBER_OFFSET2_X :yPos - BASS_NUMBER_OFFSET_Y :[NSFont fontWithName:@"Helvetica-Oblique" size:NUMBER_SIZE]];
            [DRAWER setMusicFont:STAFFHEIGHT];
            [DRAWER placeMusicCharCodeAt:CG_BASSCLEF :1 :xPos :yPos :STAFFHEIGHT]; break;
        case FRENCHCLEF: [DRAWER placeMusicCharCodeAt:CG_TREBLECLEF :1 :xPos :yPos - LEDGER :STAFFHEIGHT]; break;
        case CBARITONECLEF: [DRAWER placeMusicCharCodeAt:CG_ALTOCLEF :1 :xPos :yPos + (LEDGER*2) :STAFFHEIGHT]; break;
        case CALTOCLEF: [DRAWER placeMusicCharCodeAt:CG_ALTOCLEF :1 :xPos :yPos - LEDGER :STAFFHEIGHT]; break;
        case CSOPRANOCLEF: [DRAWER placeMusicCharCodeAt:CG_ALTOCLEF :1 :xPos :yPos - (LEDGER*2) :STAFFHEIGHT]; break;
        case BARITONECLEF: [DRAWER placeMusicCharCodeAt:CG_BASSCLEF :1 :xPos :yPos - LEDGER :STAFFHEIGHT]; break;
        case BASSOCLEF: [DRAWER placeMusicCharCodeAt:CG_BASSCLEF :1 :xPos :yPos + LEDGER :STAFFHEIGHT]; break;
        case BASSOCTUPCLEF:
            [DRAWER placeCharAt:"8" :xPos + BASS_NUMBER_OFFSET_X :yPos + BASS_NUMBER_OFFSET2_Y :[NSFont fontWithName:@"Helvetica-Oblique" size:S_NUMBER_SIZE]];
             [DRAWER setMusicFont:STAFFHEIGHT];
            [DRAWER placeMusicCharCodeAt:CG_BASSCLEF :1 :xPos :yPos :STAFFHEIGHT]; break;
        case PERC2CLEF:
        case PERCCLEF:
            path = [NSBezierPath bezierPath];
            [path setLineWidth:PERC_WIDTH];
            [path moveToPoint:CGPointMake(xPos + PERC_OFFSET, yPos + PERC_START3)];
            [path lineToPoint:CGPointMake(xPos + PERC_OFFSET, yPos + PERC_START3 +  PERC_HEIGHT3)];
            [path moveToPoint:CGPointMake(xPos + PERC_DISTANCE, yPos + PERC_START3)];
            [path lineToPoint:CGPointMake(xPos +PERC_DISTANCE, yPos + PERC_START3 +  PERC_HEIGHT3)];
            [path stroke];
            break;
        case MEDC1CLEF:
            [DRAWER PSMedCClef:xPos : yPos + STAFFHEIGHT * .5 : STAFFHEIGHT]; break;
        case MEDC2CLEF:
            [DRAWER PSMedCClef:xPos : yPos + STAFFHEIGHT * .75 : STAFFHEIGHT]; break;
        case MEDF1CLEF:
            [DRAWER PSMedFClef:xPos : yPos + STAFFHEIGHT * .5 : STAFFHEIGHT]; break;
        case MEDF2CLEF:
            [DRAWER PSMedFClef:xPos : yPos + STAFFHEIGHT * .75 : STAFFHEIGHT]; break;
        default: ;
    }
}
//tup8 tdown8 bdown8
//9 tup15 10 bdown15 18 bup8
/***************************/
- (void)fitOnPage:sender
{
    float totalStaves,totalMargin,numLedgers,numSystemLedgers;
    float halfLedgers;
    [self setFrame];
    sPerPage = [sPPOutlet intValue];
    sPerSystem = [sPSOutlet intValue];
    imageSize = 24.0;
    totalStaves = (sPerSystem * sPerPage) * imageSize;
    totalMargin = marginRect.size.height * scale;
    halfLedgers = khRound(((totalMargin - totalStaves) / ((sPerPage * sPerSystem) - 1))
                          / REAL_HALFLEDGER);
    numSystemLedgers = numLedgers = (halfLedgers * 0.5);
	if (sPerPage > 1) {
		if (numLedgers > 8.0) {
			numLedgers = 8.0;
			while (totalStaves + (numLedgers * (sPerSystem-1) * sPerPage * REAL_LEDGER) +
				   ((numSystemLedgers + 0.5) * (sPerPage-1) * REAL_LEDGER) <= totalMargin) {
                numSystemLedgers += 0.5;
			}
		}
	}
    if (sPerPage <= 1) {
        [distSystemOutlet setFloatValue:0];
        [systemSlider setIntValue:0];
    }
    else {
        [distSystemOutlet setFloatValue:numSystemLedgers];
        [systemSlider setIntValue:(int)(numSystemLedgers * 2)];
    }
    if (sPerSystem <= 1) {
        numLedgers = 0;  // KAH added this
        [distStavesOutlet setFloatValue:numLedgers];
        [staffSlider setIntValue:numLedgers];
    }
    else {
        [distStavesOutlet setFloatValue:numLedgers];
        [staffSlider setIntValue:(int)(numLedgers * 2)];
    }
	
	[docSetupOutlet resetStaffSpacing:numLedgers];
    
    [self drawMiniPage:self];
}
/***************************/
- (void)sPerSystemUpdate:sender
{
    if ([sender isKindOfClass:[NSSlider class]]) [sPSFormOutlet setIntValue:[sender intValue]];
    else {
        if ([sender intValue] > [(NSSlider *)sPSOutlet maxValue]) [sPSOutlet setMaxValue:[sender intValue]];
        [sPSOutlet setIntValue:[sender intValue]];
    }
    [self fitOnPage:self];
}
/***************************/
- (void)mPerSystemUpdate:sender
{
    if ([sender isKindOfClass:[NSSlider class]])  [mPSFormOutlet setIntValue:[sender intValue]];
    else {
        if ([sender intValue] > [(NSSlider *)mPSOutlet maxValue]) [mPSOutlet setMaxValue:[sender intValue]];
        [mPSOutlet setIntValue:[sender intValue]];
    }
    [self drawMiniPage:self];
}
/***************************/
- (void)sPerPageUpdate:sender
{
    if ([sender isKindOfClass:[NSSlider class]]) [sPPFormOutlet setIntValue:[sender intValue]];
    else {
        if ([sender intValue] > [(NSSlider *)sPPOutlet maxValue]) [sPPOutlet setMaxValue:[sender intValue]];
        [sPPOutlet setIntValue:[sender intValue]];
    }
    [self fitOnPage:self];
}
/***************************/
- (void)clefDataUpdate:sender
{
    NSInteger item = [(NSButton *)sender selectedTag];
    NSInteger row = [(NSButton *)sender tag];
	if (item == 8) clefData[row] = clefConvert[[docSetupOutlet extraClef]];
    else clefData[row] = clefConvert[item];
    [self display];
    [docSetupOutlet transferClef:sender];
}
/***************************/
- (int)clefAt:(int)index
{
    if (index >= NEW_MAX_STAVES) return 0;
    else return clefData[index];
}
/***************************/
//- (id)reductionOutlet
//{
//    return printSizeOutlet
//    return reductionOutlet;
//}
/***************************/
- (void)transferClef:(NSInteger)clefItem at:(NSInteger)whichClef
{
	if (clefItem == 8) {
		clefData[whichClef] = clefConvert[[docSetupOutlet extraClef]];
	}
    else clefData[whichClef] = clefConvert[clefItem];
}

/***************************/
- (void)setStaffDistance:sender
{
    float value = 8.0;
    if ([sender isKindOfClass:[NSSlider class]]) {
        value = (float)[sender intValue] * 0.5;
        [distStavesOutlet setFloatValue:value];
    }
    else {
        value = halfRound([sender floatValue]);
        [distStavesOutlet setFloatValue:value];
        [staffSlider setFloatValue:(value * 2.0)];
    }
	[docSetupOutlet resetStaffSpacing:value];
    [self drawMiniPage:self];
}
/***************************/
- (void)setSystemDistance:sender
{
    float value;
    if ([sender isKindOfClass:[NSSlider class]]) {
        value = (float)[sender intValue] * 0.5;
        [distSystemOutlet setFloatValue:value];
    }
    else {
        value = halfRound([sender floatValue]);
        [distSystemOutlet setFloatValue:value];
        [systemSlider setFloatValue:(value * 2.0)];
    }
	
    [self drawMiniPage:self];
}
/***************************/
- (id)sPPFormOutlet {	return sPPFormOutlet; }
- (id)mPSFormOutlet {	return mPSFormOutlet; }
- (id)sPSFormOutlet {	return sPSFormOutlet; }
- (id)distSystemOutlet { return distSystemOutlet; }
- (id)distStavesOutlet { return distStavesOutlet; }
- (id)staffSlider { return staffSlider;}
- (id)systemSlider { return systemSlider; }
- (id)sPPOutlet { return sPPOutlet; }
- (id)sPSOutlet { return sPSOutlet; }
- (id)mPSOutlet { return mPSOutlet; }
- (int)sPerPage { return sPerPage; }
- (int)sPerSystem { return sPerSystem; }
- (int)mPerSystem { return mPerSystem; }
- (float)distStaff { return distStaff; }
- (float)distSystem { return distSystem; }

/***************************/
- (void)transferRealClef:(int)clefType at:(int)whichClef
{
	clefData[whichClef] = clefType;
    //	NSLog(@"clefData at %d is %d", whichClef, clefData[whichClef]);
}
/***************************/
@end
