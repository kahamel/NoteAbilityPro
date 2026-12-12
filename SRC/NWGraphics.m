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

extern char guidoString[];
extern void buildGraphicFillerRest(NSMutableString *, float);
extern int drawingPage;
/*******************************/
/*******************************/
#define CRESC_WIDTH (pointSize / 48)
#define X_OFF (lineWidth * 2)
#define Y_OFF (lineWidth * 2)
#define MIN_HEIGHT (lineWidth * 4)
#define MIN_WIDTH (lineWidth * 4)
#define MR_WIDTH (pointSize * .25)
#define NUMBER_POS (pointSize * .5)
#define MREST_NUM_SIZE 6
#define ADD_HEIGHT (pointSize * .5)

/*******************************/
#define UPRIGHT_WIDTH (pointSize / 24)
#define UPRIGHT_OFFSET (pointSize * .25)
#define UPRIGHT_HEIGHT (pointSize * .5)
/*******************************/
// use the dashLineType also to store info on trill accidentals

/*******************************/
/*******************************/

@implementation NWGraphics : NWImage

/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
        numCP = 2;
        lineType = NORMAL_LINE;
        isDotted = NO;
        forceSize = YES;
        lineColor = [NSColor blackColor] ;
        fillColor = [NSColor whiteColor];
        hasNiente = NO;
        isSplit = NO_SPLIT;
        dashLineType = 0;
        atFront = YES;
    }
    return self;
}
/*******************************/
#define FILL_OFFSET (.9)
#define DFILL_OFFSET (1.75)
/*******************************/
- (void)drawImage
{
    NSRect theRect;
    if (NSIntersectsRect(imageBounds,updateRect)) {
        [self setColor];
        switch (routineCode) {
            case LINE:
                [self drawLine];
                break;
            case LINEHOR:
                [self drawHorLine];
                break;
            case RECTANGLE:
                if (y2 > y1) theRect = CGRectMake(x1, y1, x2 - x1, y2 - y1);
                else theRect = CGRectMake(x1, y2, x2 - x1, y1 - y2);
                if (fillMethod == FRAME_ONLY) {
                    if (dashLineType == DASH1) [DRAWER PSSetDotted:pointSize];
                    else if (dashLineType == DASH2) [DRAWER PSSetDotted:pointSize/2];
                    else if (dashLineType == DASH3) [DRAWER PSSetDotted:pointSize*2];
                    if (isSelected)  [self drawCP];
                    [self setLineColor];
                    [DRAWER PSFrameRectWithWidth:theRect :lineWidth];
                    if (dashLineType == DASH1) [DRAWER PSSetSolid:pointSize];
                    else if (dashLineType == DASH2) [DRAWER PSSetSolid:pointSize/2];
                    else if (dashLineType == DASH3) [DRAWER PSSetSolid:pointSize*2];
                }
                else if (fillMethod == FILL_ONLY) {
                    if (isSelected) [self drawCP];
                    [self setFillColor];
                    [DRAWER PSFillRect:CGRectMake(x1-FILL_OFFSET, y1, (x2-x1)+DFILL_OFFSET, y2-y1)];
                }
                else if (fillMethod == FRAME_AND_FILL) {
                    if (isSelected)
                        [self drawCP];
                    [self setFillColor];
                    [DRAWER PSFillRect:CGRectMake(x1, y1, x2-x1,y2-y1)];
                    if (isSelected) [[CONTROLLER selectionColour] set];
                    else [self setLineColor];
                    if (dashLineType == DASH1) [DRAWER PSSetDotted:pointSize];
                    else if (dashLineType == DASH2) [DRAWER PSSetDotted:pointSize/2];
                    else if (dashLineType == DASH3) [DRAWER PSSetDotted:pointSize*2];
                    [DRAWER PSFrameRectWithWidth:theRect :lineWidth];
                    if (dashLineType == DASH1) [DRAWER PSSetSolid:pointSize];
                    else if (dashLineType == DASH2) [DRAWER PSSetSolid:pointSize/2];
                    else if (dashLineType == DASH3) [DRAWER PSSetSolid:pointSize*2];
                }
                break;
            case OVAL:
                if (fillMethod == FRAME_ONLY) {
                    if (isSelected) [self drawCP];  //[[CONTROLLER selectionColour] set];
                    [self setLineColor];
                    if (dashLineType == DASH1) [DRAWER PSSetDotted:pointSize];
                    else if (dashLineType == DASH2) [DRAWER PSSetDotted:pointSize/2];
                    else if (dashLineType == DASH3) [DRAWER PSSetDotted:pointSize*2];
                    [DRAWER PSFrameOval:x1 :y1 :x2-x1 :y2-y1 :lineWidth];
                    if (dashLineType == DASH1) [DRAWER PSSetSolid:pointSize];
                    else if (dashLineType == DASH2) [DRAWER PSSetSolid:pointSize/2];
                    else if (dashLineType == DASH3) [DRAWER PSSetSolid:pointSize*2];
                }
                else if (fillMethod == FILL_ONLY) {
                    if (isSelected)  [self drawCP];  // [[CONTROLLER selectionColour] set];
                    [self setFillColor];
                    [DRAWER PSFillOval:x1 :y1 :x2-x1 :y2-y1];
                }
                else if (fillMethod == FRAME_AND_FILL) {
                    if (isSelected)  [self drawCP];  // [[CONTROLLER selectionColour] set];
                    [self setFillColor];
                    [DRAWER PSFillOval:x1 :y1 :x2-x1 :y2-y1];

                    if (isSelected) [[CONTROLLER selectionColour] set];
                    [self setLineColor];
                    if (dashLineType == DASH1) [DRAWER PSSetDotted:pointSize];
                    else if (dashLineType == DASH2) [DRAWER PSSetDotted:pointSize/2];
                    else if (dashLineType == DASH3) [DRAWER PSSetDotted:pointSize*2];
                    [DRAWER PSFrameOval:x1 : y1 : x2-x1 : y2-y1 : lineWidth];
                    if (dashLineType == DASH1) [DRAWER PSSetSolid:pointSize];
                    else if (dashLineType == DASH2) [DRAWER PSSetSolid:pointSize/2];
                    else if (dashLineType == DASH3) [DRAWER PSSetSolid:pointSize*2];
                }
                break;
            case CRESC:
                [self drawCrescendo]; break;
            case MREST:
            case MRESTFIXED:
                [DRAWER PSMeasureRest:x1 :y1 :x2 :pointSize :drawNumber :[DRAWER musicFont]];
                break;
            case TRILL:
                [self drawTrill]; break;
             case OCTAVA:
                [self drawOctava]; break;
             case OCTAVAB:
                [self drawOctavaBasso]; break;
            case ARPEGGIO:
                [DRAWER PSArpeggio:x1 + xOffset :y1 :y2 :pointSize :[DRAWER musicFont]]; break;
            case SYSTEMDIVIDER:
                [self drawSystemDivider]; break;
            case BRACE:
                [self drawBrace]; break;
            case BRACEEND:
                [self drawBraceEnd]; break;
            case CBRACE:
                [self drawCBrace]; break;
            case CBRACEEND:
                [self drawCBraceEnd]; break;
        }
        [self drawCP];
    }
    
}
/*******************************/
- (void)setLineColor
{
    [lineColor set];
}
/*******************************/
- (void)setFillColor
{
    [fillColor set];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawBrace
{
    [DRAWER setMusicFont:pointSize];
    if (y1 > y2) [DRAWER PSBrace:x1 :y1 :y2 :pointSize];
    else [DRAWER PSBrace:x1 :y2 :y1 :pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawBraceEnd
{
    [DRAWER setMusicFont:pointSize];
    if (y1 > y2) [DRAWER PSBraceEnd:x1 :y1 :y2 :pointSize];
    else [DRAWER PSBraceEnd:x1 :y2 :y1 :pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawCBrace
{
    [DRAWER PSPianoBrace:x1 :y1 :x1 :y2 :pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawCBraceEnd
{
    [DRAWER PSReversePianoBrace:x1 :y1 :x1 :y2 :pointSize ];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawSystemDivider
{
    [DRAWER PSSystemDivider:x1 :y1 :x2 :pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawHorLine
{
	if (measureNum2 != measureNum) {
		if ([self crossesSystemCres]) {
			[self drawSplitLine];
			return;
		}
	}
	[self drawLine];
}
/*******************************/
/*******************************/
/*******************************/
- (void)drawSplitLine;
{
	float xStart = x1;
	float yStart = y1;
	float xEnd = x2;
	float yEnd = y2;
	MSpine *mSpine;
	System *nextSys;
	System *system = [score findSystemFromMeasure:measureNum];
	System *system2 = [score findSystemFromMeasure:measureNum2];
	if (system != system2) {
		mSpine = [[system systemSpine] lastObject];
		xEnd = [[mSpine barline] x1];
		if ([score measure:measureNum isOnPage:drawingPage]) {
			[self drawLineSplitStart:xStart :yStart :xEnd :yStart];
		}
		nextSys = [score nextSystem:system];
		while (nextSys && nextSys != system2) {
			[self drawLineSplitMiddle:nextSys :[staffAssoc gStaffNum] :steps];
			nextSys = [score nextSystem:nextSys];
		}
		xStart = [[[system2 systemSpine] objectAtIndex:0] startMeasure];
		xEnd = x2;
		if ([score measure:measureNum2 isOnPage:drawingPage]) {
			[self drawLineSplitEnd:xStart:yEnd :xEnd :yEnd];
		}
	}
	else [self drawLine];
}

/*********************************/
/*
 float totalDur = [editor calcDurFrom:measureNum :beatPos to:measureNum2 :beatPos2 inScore:score];
 float partialDur = [editor calcDurFrom:measureNum :beatPos to:[mSpine measureNum] :(float)[mSpine numBeats] inScore:score];
 float ratio = partialDur / totalDur;
 */
/*********************************/
- (void)drawLineSplitStart:(float)x1Pos :(float)y1Pos :(float)x2Pos :(float)y2Pos
{
    if (isSelected) [[CONTROLLER selectionColour] set];
    else [self setLineColor];
    if (dashLineType == DASH1) [DRAWER PSSetDotted:pointSize];
    else if (dashLineType == DASH2) [DRAWER PSSetDotted:pointSize/2];
    else if (dashLineType == DASH3) [DRAWER PSSetDotted:pointSize*2];
    switch(lineType) {
        case NORMAL_LINE:
            [DRAWER drawLineWithWidth:x1Pos :y1Pos :x2Pos :y2Pos :lineWidth]; break;
        case ARROW:
            [DRAWER drawLineWithWidth:x1Pos :y1Pos :x2Pos :y2Pos :lineWidth]; break;
        case DOUBLE_ARROW:
            [DRAWER PSRevArrowLine:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :lineWidth]; break;
        case BRACKET_SINGLE:
            [DRAWER drawLineWithWidth:x1Pos :y1Pos :x2Pos :y2Pos :lineWidth]; break;
        case BRACKET_SINGLE_LEFT:
            [DRAWER PSBracketSingleLeft:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :lineWidth]; break;
       case BRACKET_ABOVE:
            [DRAWER PSBracketAboveStart:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :lineWidth]; break;
        case BRACKET_BELOW:
            [DRAWER PSBracketBelowStart:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :lineWidth]; break;
        case TUPLET_ABOVE:
            [DRAWER PSTupletAboveStart:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :lineWidth]; break;
        case TUPLET_BELOW:
            [DRAWER PSTupletBelowStart:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :lineWidth]; break;
        case GLISS_LINE:
             [DRAWER PSGliss:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :[DRAWER musicFont]]; break;
        case PED_DOWN_UP:
              [DRAWER PSPianoDownUpStart:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :lineWidth]; break;
        case PED_START:
              [DRAWER PSPianoStart:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :lineWidth]; break;
        case PED_END:
            [DRAWER drawLineWithWidth:x1Pos :y1Pos :x2Pos :y2Pos : lineWidth]; break;
        case PED_MID_END:
            [DRAWER PSPianoStart:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :lineWidth]; break;
       case FIRST_END:
            [DRAWER PSFirstEndingStart:x1Pos :y1Pos :x2Pos :pointSize :lineWidth]; break;
        case SECOND_END:
            [DRAWER PSSecondEnding:x1Pos :y1Pos :x2Pos :pointSize :lineWidth]; break;
        case NO_END:
             [DRAWER PSNoEnding:x1Pos :y1Pos :x2Pos :pointSize :lineWidth]; break;
        case BRACKET_SINGLE_UP:
            [DRAWER drawLineWithWidth:x1Pos :y1Pos :x2Pos :y2Pos :lineWidth]; break;
        case EVAN_ABOVE:
             [DRAWER PSEvanAboveStart:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :lineWidth]; break;
        case GLISS_ARROW:
              [DRAWER PSGliss:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :[DRAWER musicFont]]; break;
        case EVAN_BELOW:
             [DRAWER PSEvanBelowStart:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :lineWidth]; break;
        case OTHER_END:
             [DRAWER PSNoEnding:x1Pos :y1Pos :x2Pos :pointSize :lineWidth]; break;
        case EIGHT_ABOVE:
             [DRAWER PSOctavaAboveStart:x1Pos :y1Pos :x2Pos :pointSize :[DRAWER musicFont]]; break;
        case EIGHT_BELOW:
             [DRAWER PSOctavaBelowStart:x1Pos :y1Pos :x2Pos :pointSize :[DRAWER musicFont]]; break;
        case FIFTEEN_ABOVE:
             [DRAWER PSFifteenAboveStart:x1Pos :y1Pos :x2Pos :pointSize :[DRAWER musicFont]]; break;
        case FIFTEEN_BELOW:
             [DRAWER PSFifteenBelowStart:x1Pos :y1Pos :x2Pos :pointSize :[DRAWER musicFont]]; break;
        case SQUIGGLE1:
        case SQUIGGLE2:
        case SQUIGGLE3:
        case SQUIGGLE4:
        case SQUIGGLE5:
             [DRAWER PSSquiggle:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :lineWidth :lineType]; break;
        case SQUIGGLE6:
              [DRAWER PSSquiggle6Start:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :lineWidth :lineType]; break;
    }
    if (dashLineType == DASH1) [DRAWER PSSetSolid:pointSize];
    else if (dashLineType == DASH2) [DRAWER PSSetSolid:pointSize/2];
    else if (dashLineType == DASH3) [DRAWER PSSetSolid:pointSize*2];

}
/*********************************/
- (void)drawLineSplitMiddle:(System *)sys :(int)gNum :(int)localSteps
{
	float yPos, xStart, xEnd;
	MSpine *mSpine;
	NWStaff *staff;
	if ([score measure:[sys firstMeasure] isOnPage:drawingPage]) {
		staff = [sys findStaffObjIfPresentWithGNum:gNum];
		if (staff) {
			yPos = [staff y1] + localSteps * [staff staffSpace];
			xStart = [[[sys systemSpine] objectAtIndex:0] startMeasure];
			mSpine = [[sys systemSpine] lastObject];
			xEnd = [[mSpine barline] x1];
			[self drawLineSplitMid:xStart :yPos :xEnd :yPos];
		}
	}
}
/*********************************/
- (void)drawLineSplitMid:(float)x1Pos :(float)y1Pos :(float)x2Pos :(float)y2Pos
{
    if (isSelected) [[CONTROLLER selectionColour] set];
    else [self setLineColor];
    if (dashLineType == DASH1) [DRAWER PSSetDotted:pointSize];
    else if (dashLineType == DASH2) [DRAWER PSSetDotted:pointSize/2];
    else if (dashLineType == DASH3) [DRAWER PSSetDotted:pointSize*2];
    switch(lineType) {
        case NORMAL_LINE:
            [DRAWER drawLineWithWidth:x1Pos :y1Pos :x2Pos :y2Pos :lineWidth]; break;
        case ARROW:
            [DRAWER drawLineWithWidth:x1Pos :y1Pos :x2Pos :y2Pos :lineWidth]; break;
        case DOUBLE_ARROW:
            [DRAWER drawLineWithWidth:x1Pos :y1Pos :x2Pos :y2Pos :lineWidth]; break;
        case BRACKET_SINGLE:
            [DRAWER drawLineWithWidth:x1Pos :y1Pos :x2Pos :y2Pos :lineWidth]; break;
        case BRACKET_SINGLE_LEFT:
            [DRAWER drawLineWithWidth:x1Pos :y1Pos :x2Pos :y2Pos :lineWidth]; break;
        case BRACKET_ABOVE:
            [DRAWER drawLineWithWidth:x1Pos :y1Pos :x2Pos :y2Pos :lineWidth]; break;
        case BRACKET_BELOW:
            [DRAWER drawLineWithWidth:x1Pos :y1Pos :x2Pos :y2Pos :lineWidth]; break;
        case TUPLET_ABOVE:
            [DRAWER drawLineWithWidth:x1Pos :y1Pos :x2Pos :y2Pos :lineWidth]; break;
        case TUPLET_BELOW:
            [DRAWER drawLineWithWidth:x1Pos :y1Pos :x2Pos :y2Pos :lineWidth]; break;
        case GLISS_LINE:
            [DRAWER PSGliss:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :[DRAWER musicFont]]; break;
        case PED_DOWN_UP:
            [DRAWER drawLineWithWidth:x1Pos :y1Pos :x2Pos :y2Pos :lineWidth]; break;
        case PED_START:
            [DRAWER drawLineWithWidth:x1Pos :y1Pos :x2Pos :y2Pos :lineWidth]; break;
        case PED_MID_END:
            [DRAWER drawLineWithWidth:x1Pos :y1Pos :x2Pos :y2Pos :lineWidth]; break;
       case PED_END:
            [DRAWER drawLineWithWidth:x1Pos :y1Pos :x2Pos :y2Pos :lineWidth]; break;
        case FIRST_END:
            [DRAWER drawLineWithWidth:x1Pos :y1Pos :x2Pos :y2Pos :lineWidth]; break;
        case SECOND_END:
            [DRAWER drawLineWithWidth:x1Pos :y1Pos :x2Pos :y2Pos :lineWidth]; break;
        case NO_END:
            [DRAWER drawLineWithWidth:x1Pos :y1Pos :x2Pos :y2Pos :lineWidth]; break;
        case BRACKET_SINGLE_UP:
            [DRAWER drawLineWithWidth:x1Pos :y1Pos :x2Pos :y2Pos :lineWidth]; break;
        case EVAN_ABOVE:
            break;
        case GLISS_ARROW:
            [DRAWER PSGliss:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :[DRAWER musicFont]]; break;
        case EVAN_BELOW:
            break;
        case OTHER_END:
            [DRAWER PSNoEnding:x1Pos :y1Pos :x2Pos :pointSize :lineWidth]; break;
        case EIGHT_ABOVE:
            [DRAWER PSOctavaMiddle:x1Pos :y1Pos :x2Pos :pointSize]; break;
        case EIGHT_BELOW:
            [DRAWER PSOctavaMiddle:x1Pos :y1Pos :x2Pos :pointSize]; break;
        case FIFTEEN_ABOVE:
             [DRAWER PSOctavaMiddle:x1Pos :y1Pos :x2Pos :pointSize]; break;
        case FIFTEEN_BELOW:
             [DRAWER PSOctavaMiddle:x1Pos :y1Pos :x2Pos :pointSize]; break;
         case SQUIGGLE1:
        case SQUIGGLE2:
        case SQUIGGLE3:
        case SQUIGGLE4:
        case SQUIGGLE5:
           [DRAWER PSSquiggle:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :lineWidth :lineType]; break;
        case SQUIGGLE6:
           [DRAWER PSSquiggle6Middle:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :lineWidth :lineType]; break;
    }
    if (dashLineType == DASH1) [DRAWER PSSetSolid:pointSize];
    else if (dashLineType == DASH2) [DRAWER PSSetSolid:pointSize/2];
    else if (dashLineType == DASH3) [DRAWER PSSetSolid:pointSize*2];

}
/*********************************/
- (void)drawLineSplitEnd:(float)x1Pos :(float)y1Pos :(float)x2Pos :(float)y2Pos
{
    if (isSelected) [[CONTROLLER selectionColour] set];
    else [self setLineColor];
                     if (dashLineType == DASH1) [DRAWER PSSetDotted:pointSize];
    else if (dashLineType == DASH2) [DRAWER PSSetDotted:pointSize/2];
    else if (dashLineType == DASH3) [DRAWER PSSetDotted:pointSize*2];
    switch(lineType) {
        case NORMAL_LINE:
            [DRAWER drawLineWithWidth:x1Pos :y1Pos :x2Pos :y2Pos :lineWidth]; break;
        case ARROW:
             [DRAWER PSArrowLine:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :lineWidth]; break;
        case DOUBLE_ARROW:
              [DRAWER PSArrowLine:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :lineWidth]; break;
        case BRACKET_SINGLE:
            [DRAWER PSBracketSingle:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :lineWidth]; break;
        case BRACKET_SINGLE_LEFT:
            [DRAWER drawLineWithWidth:x1Pos :y1Pos :x2Pos :y2Pos :lineWidth]; break;
       case BRACKET_ABOVE:
            [DRAWER PSBracketAboveEnd:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :lineWidth]; break;
        case BRACKET_BELOW:
            [DRAWER PSBracketBelowEnd:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :lineWidth]; break;
        case TUPLET_ABOVE:
            [DRAWER PSTupletAboveEnd:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :lineWidth]; break;
        case TUPLET_BELOW:
            [DRAWER PSTupletBelowEnd:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :lineWidth]; break;
        case GLISS_LINE:
            [DRAWER PSGliss:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :[DRAWER musicFont]]; break;
        case PED_DOWN_UP:
            [DRAWER PSPianoDownUpEnd:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :lineWidth]; break;
        case PED_START:
            [DRAWER drawLineWithWidth:x1Pos :y1Pos :x2Pos :y2Pos :lineWidth]; break;
        case PED_MID_END:
            [DRAWER PSBracketSingleUp:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :lineWidth]; break;
        case PED_END:
            [DRAWER PSPianoEnd:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :lineWidth]; break;
        case FIRST_END:
            [DRAWER PSFirstEndingEnd:x1Pos :y1Pos :x2Pos :pointSize :lineWidth]; break;
        case SECOND_END:
            [DRAWER drawLineWithWidth:x1Pos :y1Pos :x2Pos :y2Pos :lineWidth]; break;
        case NO_END:
            [DRAWER drawLineWithWidth:x1Pos :y1Pos :x2Pos :y2Pos :lineWidth]; break;
        case BRACKET_SINGLE_UP:
            [DRAWER PSBracketSingleUp:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :lineWidth]; break;
        case EVAN_ABOVE:
            [DRAWER PSEvanAboveEnd:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :lineWidth]; break;
        case GLISS_ARROW:
            [DRAWER PSGlissArrow:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :[DRAWER musicFont]]; break;
        case EVAN_BELOW:
            [DRAWER PSEvanBelowEnd:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :lineWidth]; break;
        case OTHER_END:
            [DRAWER PSFirstEndingEnd:x1Pos :y1Pos :x2Pos :pointSize :lineWidth]; break;
        case EIGHT_ABOVE:
            [DRAWER PSOctavaAboveEnd:x1Pos :y1Pos :x2Pos :pointSize]; break;
        case EIGHT_BELOW:
            [DRAWER PSOctavaBelowEnd:x1Pos :y1Pos :x2Pos :pointSize]; break;
        case FIFTEEN_ABOVE:
            [DRAWER PSFifteenAboveEnd:x1Pos :y1Pos :x2Pos :pointSize]; break;
        case FIFTEEN_BELOW:
            [DRAWER PSFifteenBelowEnd:x1Pos :y1Pos :x2Pos :pointSize]; break;
        case SQUIGGLE1:
        case SQUIGGLE2:
        case SQUIGGLE3:
        case SQUIGGLE4:
        case SQUIGGLE5:
            [DRAWER PSSquiggle:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :lineWidth :lineType]; break;
        case SQUIGGLE6:
            [DRAWER PSSquiggle6End:x1Pos :y1Pos :x2Pos :y2Pos :pointSize :lineWidth :lineType]; break;
    }
    if (dashLineType == DASH1) [DRAWER PSSetSolid:pointSize];
    else if (dashLineType == DASH2) [DRAWER PSSetSolid:pointSize/2];
    else if (dashLineType == DASH3) [DRAWER PSSetSolid:pointSize*2];
}
/*******************************/
- (void)drawLine
{
    if (isSelected) [[CONTROLLER selectionColour] set];
    else [self setLineColor];
                     if (dashLineType == DASH1) [DRAWER PSSetDotted:pointSize];
    else if (dashLineType == DASH2) [DRAWER PSSetDotted:pointSize/2];
    else if (dashLineType == DASH3) [DRAWER PSSetDotted:pointSize*2];
    switch(lineType) {
        case NORMAL_LINE:
            [DRAWER drawLineWithWidth:x1 :y1 :x2 :y2 :lineWidth]; break;
        case ARROW:
            [DRAWER PSArrowLine:x1 :y1 :x2 :y2 :pointSize :lineWidth]; break;
        case DOUBLE_ARROW:
            [DRAWER PSDoubleArrowLine:x1 :y1 :x2 :y2 :pointSize :lineWidth]; break;
        case BRACKET_SINGLE:
            [DRAWER PSBracketSingle:x1 :y1 :x2 :y2 :pointSize :lineWidth]; break;
        case BRACKET_SINGLE_LEFT:
            [DRAWER PSBracketSingleLeft:x1 :y1 :x2 :y2 :pointSize :lineWidth]; break;
        case BRACKET_ABOVE:
            [DRAWER PSBracketAbove:x1 :y1 :x2 :y2 :pointSize :lineWidth]; break;
        case BRACKET_BELOW:
            [DRAWER PSBracketBelow:x1 :y1 :x2 :y2 :pointSize :lineWidth]; break;
        case TUPLET_ABOVE:
            [DRAWER PSTupletAbove:x1 :y1 :x2 :y2 :pointSize :lineWidth]; break;
        case TUPLET_BELOW:
            [DRAWER PSTupletBelow:x1 :y1 :x2 :y2 :pointSize :lineWidth]; break;
        case GLISS_LINE:
            [DRAWER PSGliss:x1 :y1 :x2 :y2 :pointSize :[DRAWER musicFont]]; break;
        case PED_DOWN_UP:
            [DRAWER PSPianoDownUp:x1 :y1 :x2 :y2 :pointSize :lineWidth]; break;
        case PED_START:
            [DRAWER PSPianoStart:x1 :y1 :x2 :y2 :pointSize :lineWidth]; break;
         case PED_MID_END:
            [DRAWER PSPianoMidEnd:x1 :y1 :x2 :y2 :pointSize :lineWidth]; break;
        case PED_END:
            [DRAWER PSPianoEnd:x1 :y1 :x2 :y2 :pointSize :lineWidth]; break;
        case FIRST_END:
            [DRAWER PSFirstEnding:x1 :y1 :x2 :pointSize :lineWidth]; break;
        case SECOND_END:
            [DRAWER PSSecondEnding:x1 :y1 :x2 :pointSize :lineWidth]; break;
        case NO_END:
            [DRAWER PSNoEnding:x1 :y1 :x2 :pointSize :lineWidth]; break;
        case BRACKET_SINGLE_UP:
            [DRAWER PSBracketSingleUp:x1 :y1 :x2 :y2 :pointSize :lineWidth]; break;
        case EVAN_ABOVE:
            [DRAWER PSEvanAbove:x1 :y1 :x2 :y2 :pointSize :lineWidth]; break;
        case GLISS_ARROW:
            [DRAWER PSGlissArrow:x1 :y1 :x2 :y2 :pointSize :[DRAWER musicFont]]; break;
        case EVAN_BELOW:
            [DRAWER PSEvanBelow:x1 :y1 :x2 :y2 :pointSize :lineWidth]; break;
        case OTHER_END:
            [DRAWER PSOtherEnding:x1 :y1 :x2 :pointSize :lineWidth]; break;
        case EIGHT_ABOVE:
            [DRAWER PSOctavaAbove:x1 :y1 :x2 :pointSize :[DRAWER musicFont]]; break;
        case EIGHT_BELOW:
            [DRAWER PSOctavaBelow:x1 :y1 :x2 :pointSize :[DRAWER musicFont]]; break;
        case FIFTEEN_ABOVE:
            [DRAWER PSFifteenAbove:x1 :y1 :x2 :pointSize :[DRAWER musicFont]]; break;
        case FIFTEEN_BELOW:
            [DRAWER PSFifteenBelow:x1 :y1 :x2 :pointSize :[DRAWER musicFont]]; break;
        case SQUIGGLE1:
        case SQUIGGLE2:
        case SQUIGGLE3:
        case SQUIGGLE4:
        case SQUIGGLE5:
        case SQUIGGLE6:
            [DRAWER PSSquiggle:x1 :y1 :x2 :y2 :pointSize :lineWidth :lineType]; break;
    }
    if (dashLineType == DASH1) [DRAWER PSSetSolid:pointSize];
    else if (dashLineType == DASH2) [DRAWER PSSetSolid:pointSize/2];
    else if (dashLineType == DASH3) [DRAWER PSSetSolid:pointSize*2];
}
/*******************************/
- (void)setNumber:(int)theNumber
{
    drawNumber = theNumber;
}
/*******************************/
- (void)setLineWidth:(float)lWidth
{
    lineWidth = lWidth;
}
/*******************************/
- (void)setLineColor:(NSColor *)color
{
    lineColor = [color copy];
}
/*******************************/
- (void)setFillColor:(NSColor *)color
{
    fillColor = [color copy];
}
/*******************************/
- (NSColor *)fillColor
{
    return fillColor;
}
/*******************************/
- (NSColor *)lineColor
{
    return lineColor;
}
/*******************************/
- (void)setFillGray:(float)gScale
{
    fillGray = gScale;
}
/*******************************/
- (void)setLineGray:(float)gScale
{
    lineGray = gScale;
}
/*******************************/
- (void)setFillMethod:(int)fMethod
{
    fillMethod = fMethod;
}
/*******************************/
- (int)fillMethod
{
    return fillMethod;
}
/*******************************/
- (float)lineWidth
{
    return lineWidth;
}
/*******************************/
- (float)fillGray
{
    return fillGray;
}
/*******************************/
- (float)lineGray
{
    return lineGray;
}
/*******************************/
- (void)setMeasureNum2:(int)mNum2
{
    measureNum2 = mNum2;
}
/*******************************/
- (void)setBeatPos2:(float)bPos2
{
    beatPos2 = bPos2;
}
/*******************************/
- (int)measureNum2
{
    return measureNum2;
}
/*******************************/
- (float)beatPos2
{
    return beatPos2;
}
/*******************************/
- (void)countSteps2
{
	if ([self isSplitGraphic])
		steps2 = iRound((y2-[staffAssoc2 y1]) / ([staffAssoc2 pointSize]/ 8));
	else steps2 = iRound((y2-[staffAssoc y1]) / ([staffAssoc pointSize]/ 8));
}
/*******************************/
- (void)setTrillAccidental:(int)trillAcc
{
 	dashLineType = trillAcc;
}
/*******************************/
float max3 (float val1, float val2, float val3)
{
	if (val1 >= val2 && val1 >= val3) return val1;
	if (val2 >= val1 && val2 >= val3) return val2;
	if (val3 >= val1 && val3 >= val2) return val3;
	return val1;
}
float min3 (float val1, float val2, float val3)
{
	if (val1 <= val2 && val1 <= val3) return val1;
	if (val2 <= val1 && val2 <= val3) return val2;
	if (val3 <= val1 && val3 <= val2) return val3;
	return val1;
}
/*******************************/
- (NSRect)calcSplitDecrescEraseRect
{
	NSRect theRect;
	System *system, *system2, *nextSys;
	float theMax, theMin, lowest, highest;
	NWStaff *staff;
	int gNum = [staffAssoc gStaffNum];
	int aboveSteps, belowSteps;
	if (crescMidY < y2) {
		aboveSteps = (steps > steps2 ? steps : steps2) + 1;
		belowSteps = (steps < steps2 ? steps : steps2) - (((y2 - crescMidY) * 2.0) / [staffAssoc staffSpace]) - 1;
	}
	else {
		aboveSteps = (steps > steps2 ? steps : steps2) + (((crescMidY - y2) * 2.0) / [staffAssoc staffSpace]) + 1;
		belowSteps = (steps < steps2 ? steps : steps2) - 1;
	}
	if ([score findPageOfMeasure:measureNum] != [score findPageOfMeasure:measureNum2]) {
		lowest = [staffAssoc y1] + (belowSteps * [staffAssoc staffSpace]);
		highest = [staffAssoc y1] + (aboveSteps * [staffAssoc staffSpace]);
		system = [score findSystemFromMeasure:measureNum];
		system2 = [score findSystemFromMeasure:measureNum2];
		nextSys = [score previousSystem:system];
		while (nextSys && nextSys != system2) {
			staff = [nextSys findStaffObjIfPresentWithGNum:gNum];
			if (staff) {
				theMax = [staff y1] + (aboveSteps * [staffAssoc staffSpace]);
				theMin = [staff y1] + (belowSteps * [staffAssoc staffSpace]);
				if (theMax > highest) highest = theMax;
				if (theMin < lowest) lowest = theMin;
			}
			nextSys = [score previousSystem:nextSys];
		}
		theMax = [staffAssoc2 y1] + (aboveSteps * [staffAssoc2 staffSpace]);
		theMin = [staffAssoc2 y1] + (belowSteps * [staffAssoc2 staffSpace]);
		if (theMax > highest) highest = theMax;
		if (theMin < lowest) lowest = theMin;
		theRect = NSMakeRect([staffAssoc x1], lowest, [staffAssoc2 x2] - [staffAssoc x1], highest - lowest);
	}
	else {
		lowest = [staffAssoc y1] + (belowSteps * [staffAssoc staffSpace]);
		highest = [staffAssoc2 y1] + (aboveSteps * [staffAssoc2 staffSpace]);
		theRect = NSMakeRect([staffAssoc x1], lowest, [staffAssoc2 x2] - [staffAssoc x1], highest - lowest);
	}
	return theRect;
}
/*******************************/
- (NSRect)calcSplitCrescEraseRect
{
	NSRect theRect;
	System *system, *system2, *nextSys;
	float theMax, theMin, lowest, highest;
	NWStaff *staff;
	int gNum = [staffAssoc gStaffNum];
	int aboveSteps, belowSteps;
	if (crescMidY < y2) {
		aboveSteps = (steps > steps2 ? steps : steps2) + 1;
		belowSteps = (steps < steps2 ? steps : steps2) - (((y2 - crescMidY) * 2.0) / [staffAssoc staffSpace]) - 1;
	}
	else {
		aboveSteps = (steps > steps2 ? steps : steps2) + (((crescMidY - y2) * 2.0) / [staffAssoc staffSpace]) + 1;
		belowSteps = (steps < steps2 ? steps : steps2) - 1;
	}
	if ([score findPageOfMeasure:measureNum] != [score findPageOfMeasure:measureNum2]) {
		lowest = [staffAssoc y1] + (belowSteps * [staffAssoc staffSpace]);
		highest = [staffAssoc y1] + (aboveSteps * [staffAssoc staffSpace]);
		system = [score findSystemFromMeasure:measureNum];
		system2 = [score findSystemFromMeasure:measureNum2];
		nextSys = [score nextSystem:system];
		while (nextSys && nextSys != system2) {
			staff = [nextSys findStaffObjIfPresentWithGNum:gNum];
			if (staff) {
				theMax = [staff y1] + (aboveSteps * [staffAssoc staffSpace]);
				theMin = [staff y1] + (belowSteps * [staffAssoc staffSpace]);
				if (theMax > highest) highest = theMax;
				if (theMin < lowest) lowest = theMin;
			}
			nextSys = [score nextSystem:nextSys];
		}
		theMax = [staffAssoc2 y1] + (aboveSteps * [staffAssoc2 staffSpace]);
		theMin = [staffAssoc2 y1] + (belowSteps * [staffAssoc2 staffSpace]);
		if (theMax > highest) highest = theMax;
		if (theMin < lowest) lowest = theMin;
		theRect = NSMakeRect([staffAssoc x1], lowest, [staffAssoc2 x2] - [staffAssoc x1], highest - lowest);
	}
	else {
		lowest = [staffAssoc2 y1] + (belowSteps * [staffAssoc2 staffSpace]);
		highest = [staffAssoc y1] + (aboveSteps * [staffAssoc staffSpace]);
		theRect = NSMakeRect([staffAssoc2 x1], lowest, [staffAssoc x2] - [staffAssoc2 x1], highest - lowest);
	}
	return theRect;
}
/*******************************/
- (NSRect)calcSplitEraseRect
{
	float lowest, highest;
	NSRect theRect;
	System *system, *system2, *nextSys;
	
	float yPos;
	NWStaff *staff;
	int gNum = [staffAssoc gStaffNum];
	if ([score findPageOfMeasure:measureNum] != [score findPageOfMeasure:measureNum2]) {
		lowest = y1;
		highest = y1;
		system = [score findSystemFromMeasure:measureNum];
		system2 = [score findSystemFromMeasure:measureNum2];
		nextSys = [score nextSystem:system];
		while (nextSys && nextSys != system2) {
			staff = [nextSys findStaffObjIfPresentWithGNum:gNum];
			if (staff) {
				yPos = [staff y1] + steps * [staff staffSpace];
				if (yPos > highest) highest = yPos;
				if (yPos < lowest) lowest = yPos;
			}
			nextSys = [score nextSystem:nextSys];
		}
		if (y2 > highest) highest = y2;
		if (y2 < lowest) lowest = y2;
		theRect = NSMakeRect([staffAssoc x1], lowest - (pointSize * .5), [staffAssoc2 x2] - [staffAssoc x1], (highest - lowest) + pointSize);
	}
	else {
		lowest = [staffAssoc2 y1] + (steps2 * [staffAssoc2 staffSpace]) - (pointSize * .5);
		highest = [staffAssoc y1] + (steps * [staffAssoc staffSpace]) + (pointSize * .5);
		theRect = NSMakeRect([staffAssoc2 x1], lowest, [staffAssoc x2] - [staffAssoc2 x1], highest - lowest);
	}
	return theRect;
}
/*******************************/
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect;
    switch(routineCode) {
        case LINE:
        case OVAL:
        case RECTANGLE:
            if (x2 > x1) {
                if (y2 > y1)
                    theRect = NSMakeRect(x1, y1, x2 - x1, y2 - y1);
                else theRect = NSMakeRect(x1, y2, x2 - x1, y1 - y2);
            }
            else {
                if (y2 > y1)
                    theRect = NSMakeRect(x2, y1, x1 - x2, y2 - y1);
                else theRect = NSMakeRect(x2, y2, x1 - x2, y1 - y2);
            }
            break;
		case LINEHOR:
			if (isSplit == SPLIT_LINE && staffAssoc2) {
				theRect = [self calcSplitEraseRect];
			}
            else theRect = NSMakeRect(x1 - (pointSize * .25) , y1 - (pointSize * .5), (x2-x1)+(pointSize * .5), pointSize);
			break;
        case TRILL:
			if (isSplit == SPLIT_TRILL && staffAssoc2) {
				theRect = [self calcSplitEraseRect];
			}
            else theRect = NSMakeRect(x1, y1 - (pointSize * .25), (x2-x1)+(pointSize * .5), (pointSize * .5));
			break;
        case OCTAVA:
        case OCTAVAB:
			if ((isSplit == SPLIT_OCT || isSplit == SPLIT_OCTB) && staffAssoc2) {
				theRect = [self calcSplitEraseRect];
			}
            else theRect = NSMakeRect(x1, y1 - (pointSize * .25), (x2-x1)+(pointSize * .5), (pointSize * .5));
			break;
        case MREST:
        case MRESTFIXED:
            theRect = NSMakeRect(x1, y1-5.0, x2-x1, 10.0); break;
        case SYSTEMDIVIDER:
            theRect = NSMakeRect(x1, y1-12.0, x2-x1, 24.0); break;
        case ARPEGGIO:
        case BRACE:
        case BRACEEND:
        case CBRACE:
        case CBRACEEND:
            if (y2 > y1)
                theRect = NSMakeRect(x1-5.0, y1, 10.0, y2-y1);
            else
                theRect = NSMakeRect(x1-5.0, y2, 10.0, y1-y2);
            break;
        case CRESC:
			if (isSplit == SPLIT_CRESC && staffAssoc2) {
				theRect = [self calcSplitCrescEraseRect];
			}
			else if (isSplit == SPLIT_DECRESC && staffAssoc2) {
				theRect = [self calcSplitDecrescEraseRect];
			}
			else {
				float otherLeg = y2 - ((y2 - crescMidY) * 2.0);
				float min = min3(y1, y2, otherLeg);
				float max = max3(y1, y2, otherLeg);
	          	if (x2 > x1) theRect = NSMakeRect(x1, min, x2, max - min);
				else theRect = NSMakeRect(x2, min, x1, max - min);
			}
            break;
    }
	if (theRect.size.height < 0.0) {
		theRect = NSMakeRect(theRect.origin.x, theRect.origin.y + theRect.size.height, theRect.size.width, -theRect.size.height);
	}
	return NSInsetRect(theRect, (pointSize * -0.5), (pointSize * -0.5));
}

/*******************************/
- (void)adjustToStaff
{
	float dif = crescMidY - y2;
    [self sety1:[staffAssoc y1] + (steps * [staffAssoc staffSpace])];
	if ([self isSplitGraphic]) {
		[self sety2:[staffAssoc2 y1] + (steps2 * [staffAssoc2 staffSpace])];
	}
	else [self sety2:[staffAssoc y1] + (steps2 * [staffAssoc staffSpace])];
	if (routineCode == CRESC) {
		if (crescMidY == 0.0) [self calcDefaultMid];
		else crescMidY = y2 + dif;
	}
    [self getExtendedEraseRect];
}
/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
    [self setx1:pos.x];
    [self sety1:pos.y];
}
/*******************************/
- (void)adjustToNewPoint2:(NSPoint)pos
{
    [self setx2: pos.x];
    [self sety2: pos.y];
	if ((routineCode == LINE || routineCode == LINEHOR) && ![self isSplitLine] && [self gotSecondCP] && [self gotFirstCP]) {
		if (abs (steps2 - steps) < 2) y2 = y1;
	}
	if ([self isSplitTrill] || [self isSplitLine] || [self isSplitOctava] || [self isSplitPedal]) [self setY2FromSteps:steps2];
	if ([self isSplitGraphic]) [self calcOffsets2];
}
/*******************************/
- (void)adjustToSpine
{
    float width = x2 - x1;
    MSpine *spine = [score spineFromMeasure:measureNum];
    [self setx1:[spine getBeatPos:[self beatPos]] + [staffAssoc x1]];
    if ((routineCode == OVAL || routineCode == RECTANGLE) && forceSize) [self forceWidth:width];
    else [self setX2FromBeatPos];
    [self getExtendedEraseRect];
}
/*******************************/
- (void)setX1FromSpine
{
    float width = x2 - x1;
    MSpine *spine = [score spineFromMeasure:measureNum];
    [self setx1:[spine getBeatPos:[self beatPos]] + [staffAssoc x1]];
    x2 = x1 + width;
}
/*******************************/
- (void)forceX2
{
    float width = x2 - x1;
    MSpine *spine = [score spineFromMeasure:measureNum];
    [self setx1:[spine getBeatPos:[self beatPos]] + [staffAssoc x1]];
    x2 = x1 + width;
    [self setBeatPosFromX2];
}
/*******************************/
- (void)forceWidth:(float)fWidth  /* with rectangle or oval - keep the width */
{
    x2 = x1 + fWidth;
    [self setBeatPosFromX2];
}
/*******************************/
- (void)setForceSize:(BOOL)yesOrNo;
{
    forceSize = yesOrNo;
}
/*******************************/
- (BOOL)forceSize
{
    return forceSize;
}
/*******************************/
- (float)savedWidth
{
    return savedWidth;
}
/*******************************/
- (void)setX2FromBeatPos
{
    MSpine *spine2 = [score spineFromMeasure:measureNum2];
	if ([self isSplitGraphic]) {
		[self setx2:[spine2 getBeatPos:[self beatPos2]] + [staffAssoc2 x1]];
	}
	else [self setx2:[spine2 getBeatPos:[self beatPos2]] + [staffAssoc x1]];
    [score checkSecondPoint:self];
}
/*******************************/
- (void)setBeatPosFromX2
{
    measureNum2 = [score findMeasureFromCoords:x2 :y2];
    beatPos2 = [score getBeatPosFromX:x2 inMeasure:measureNum2];
}
/*******************************/
- (void)calcValuesInMove
{
    [self calcOffsets];
}
/*******************************/
// in fact if it is a split object, the positions are adjusted in checkInSameMeasure method -- so gNum1 will
// always be equal to gNum2 and the staffAssoc2 is never calculated....
- (void)calcOffsets
{
	int gNum1, gNum2;
	gNum1 = [staffAssoc gStaffNum];
	if ((routineCode == LINE || routineCode == LINEHOR) && (lineType == PED_DOWN_UP || lineType == PED_START || lineType == PED_END || lineType == BRACKET_SINGLE_UP || lineType == BRACKET_SINGLE_LEFT || lineType == PED_MID_END))
		[score checkInSameMeasureRestrictSystem:self];
	else if ([self isSplitGraphic])
		[score checkInSameMeasureRestrictSystem:self];
	else if (routineCode == CRESC) [score checkInSameMeasureRestrictSystemNotStaff:self];
	else [score checkInSameMeasure:self];
    beatPos = [score getBeatPosFromX:x1 inMeasure:measureNum];
	if ([self isSplitGraphic]) {
		gNum2 = [staffAssoc gStaffNum];
		if (gNum1 != gNum2) {
            staffAssoc2 = [[score findSystemFromMeasure:measureNum2] findGlobalStaff:gNum1];
		}
	}
	// the staff association should already have been set by checkInSameMeasure...
    /*	else {
     if (routineCode == CRESC) [self setStaffAssoc:[score closestStaffAbove:y1]];
     else if (routineCode == LINE || routineCode == LINEHOR) {
     if (lineType == PED_DOWN_UP || lineType == PED_START || lineType == PED_END || lineType == BRACKET_SINGLE_UP || lineType == BRACKET_SINGLE_LEFT)
     [self setStaffAssoc:[score closestStaffAbove:y1]];
     else [self setStaffAssoc:[score closestStaff:y1]];
     }
     else [self setStaffAssoc:[score closestStaff:y1]];
     }
     */
    [self countSteps];
	if ([self isSplitTrill] || [self isSplitLine] || [self isSplitOctava] || [self isSplitPedal]) {
		gNum2 = [staffAssoc2 gStaffNum];
		if (gNum1 != gNum2) {
            staffAssoc2 = [[score findSystemFromMeasure:measureNum2] findGlobalStaff:gNum1];
			steps2 = steps;
			[self setY2FromSteps:steps2];
		}
	}
	[self calcOffsets2];
}
/*******************************/
- (void)setAtFront:(BOOL)yesOrNo
{
    atFront = yesOrNo;
}
/*******************************/
- (BOOL)atFront
{
    return atFront;
}
/*******************************/
- (void)calcOffsets2
{
	if ([self isSplitGraphic])
		measureNum2 = [score findMeasureSameSystemFromCoords:measureNum2 :x2 :y2];
	else if ((routineCode == LINE || routineCode == LINEHOR) && (lineType == PED_DOWN_UP || lineType == PED_START || lineType == PED_END || lineType == BRACKET_SINGLE_UP || lineType == BRACKET_SINGLE_LEFT  || lineType == PED_MID_END))
		measureNum2 = [score findMeasureSameSystemFromCoords:measureNum2 :x2 :y2];
	else if (routineCode == CRESC) measureNum2 = [score findMeasureSameSystemFromCoords:measureNum2 :x2 :y2];
	else measureNum2 = [score findMeasureFromCoords:x2 :y2];
    beatPos2 = [score getBeatPosFromX:x2 inMeasure:measureNum2];
    [self countSteps2];
    if (routineCode == MREST) [self countMeasures];
    
}
/*******************************/
- (void)transposeSteps:(int)newSteps
{
    steps += newSteps;
    steps2 += newSteps;
    [self setY1FromSteps:steps];
    [self setY2FromSteps:steps2];
}
/*******************************/
- (void)setY2FromSteps:(int)theSteps
{
	float dif = y2 - crescMidY;
	if ([self isSplitGraphic])
		y2 = (theSteps * [staffAssoc2 staffSpace]) + [staffAssoc2 y1];
	else  y2 = (theSteps * [staffAssoc staffSpace]) + [staffAssoc y1];
	if (routineCode == CRESC) {
		if (crescMidY == 0.0) [self calcDefaultMid];
		else crescMidY = y2 - dif;
	}
}
/*******************************/
- (void)countMeasures
{
    drawNumber = (measureNum2 - measureNum) + 1;
}
/*******************************/
- (void)setx1:(float)xPos
{
    x1 = xPos;
    if (routineCode == ARPEGGIO || routineCode == BRACE ||
        routineCode == BRACEEND || routineCode == CBRACE ||
        routineCode == CBRACEEND) {
        if (![self gotSecondCP]) x2 = xPos;
    }
    else if (x1 > x2 && x2 != 0.0) {
		if (routineCode == CRESC || routineCode == LINE || [self isSplitTrill] || [self isSplitOctava] || [self isSplitLine] || [self isSplitPedal]) {}
        else [self swapX];
    }
}
/*******************************/
- (void)setx2:(float)xPos
{
    x2 = xPos;
    if (routineCode == ARPEGGIO || routineCode == BRACE ||
        routineCode == BRACEEND || routineCode == CBRACE ||
        routineCode == CBRACEEND) {
        if (![self gotFirstCP]) x1 = xPos;
    }
}
/*******************************/
- (void)setCoords:(float)x1Pos :(float)y1Pos :(float)x2Pos :(float)y2Pos
{
    x1 = x1Pos;
    x2 = x2Pos;
    y1 = y1Pos;
    y2 = y2Pos;
}
/*******************************/
- (void)sety1:(float)yPos
{
    float dif = yPos - y1;
	if (routineCode == LINE) {
		if (lineType == EIGHT_ABOVE || lineType == EIGHT_BELOW || lineType == FIFTEEN_ABOVE || lineType == FIFTEEN_BELOW) y1 = y2 = yPos;
		else y1 = yPos;
	}
	else if (routineCode == LINEHOR) {
		if ([self isSplitLine]) {
			y1 = yPos;
			if (![self gotSecondCP]) y2 = y2 + dif;
		}
		else y1 = y2 = yPos;
	}
	else if (routineCode == OCTAVA) {
		if ([self isSplitOctava]) {
			y1 = yPos;
			if (![self gotSecondCP]) y2 = y2 + dif;
		}
		else y1 = y2 = yPos;
	}
	else if (routineCode == OCTAVAB) {
		if ([self isSplitOctava]) {
			y1 = yPos;
			if (![self gotSecondCP]) y2 = y2 + dif;
		}
		else y1 = y2 = yPos;
	}
	else if (routineCode == TRILL) {
		if ([self isSplitTrill]) {
			y1 = yPos;
			if (![self gotSecondCP]) y2 = y2 + dif;
		}
		else y1 = y2 = yPos;
	}
    else if (routineCode == EXTENDED_PEDAL) {
		if ([self isSplitPedal]) {
			y1 = yPos;
			if (![self gotSecondCP]) y2 = y2 + dif;
		}
		else y1 = y2 = yPos;
    }
    else if (routineCode == CRESC) {
        y1 = yPos;
        if (![self gotSecondCP]) y2 = y2 + dif;
		if (![self gotThirdCP]) crescMidY = crescMidY + dif;
    }
    else if (routineCode == MREST || routineCode == MRESTFIXED || routineCode == SYSTEMDIVIDER) y1 = y2 = yPos;
    else y1 = yPos;
}
/*******************************/
- (void)sety2:(float)yPos
{
	if (routineCode == LINE) {
		if (![self gotFirstCP] && (lineType == EIGHT_ABOVE || lineType == EIGHT_BELOW || lineType == FIFTEEN_ABOVE || lineType == FIFTEEN_BELOW)) y1 = y2 = yPos;
		else y2 = yPos;
	}
	else if (routineCode == LINEHOR) {
		if ([self isSplitLine]) {
			y2 = yPos;
		}
		else if (![self gotFirstCP]) y1 = y2 = yPos;
		else y2 = yPos;
	}
	else if (routineCode == OCTAVA) {
		if ([self isSplitOctava]) {
			y2 = yPos;
		}
		else if (![self gotFirstCP]) y1 = y2 = yPos;
		else y2 = yPos;
	}
	else if (routineCode == OCTAVAB) {
		if ([self isSplitOctava]) {
			y2 = yPos;
		}
		else if (![self gotFirstCP]) y1 = y2 = yPos;
		else y2 = yPos;
	}
	else if (routineCode == TRILL) {
		if ([self isSplitTrill]) {
			y2 = yPos;
		}
		else if (![self gotFirstCP]) y1 = y2 = yPos;
		else y2 = yPos;
	}
	else if (routineCode == EXTENDED_PEDAL) {
		if ([self isSplitPedal]) {
			y2 = yPos;
		}
		else if (![self gotFirstCP]) y1 = y2 = yPos;
		else y2 = yPos;
	}
	else if (routineCode == CRESC) {
		y2 = yPos;
	}
	else if (routineCode == MREST || routineCode == MRESTFIXED || routineCode == SYSTEMDIVIDER) {
        if (![self gotFirstCP]) y1 = y2 = yPos;
    }
    else y2 = yPos;
}

/*******************************/
- (void)setIsDottedLine:(int)dashType
{
    dashLineType = dashType;
}
/*******************************/
- (int)dashLineType
{
    return dashLineType;
}
/*******************************/
- (BOOL)isDottedLine;
{
    return isDotted;
}
/*******************************/
- (void)setDeltaBeat2:(float)dBeat
{
    deltaBeat2 = dBeat;
    savedWidth = x2 - x1;
}
/*******************************/
- (float)getDeltaBeat2
{
    return deltaBeat2;
}
/*******************************/
- (void)swapX
{
    float temp = x1;
    x1 = x2;
    x2 = temp;
}
/*******************************/
- (void)setTheLineType:(int)lType;
{
    lineType = lType;
}
/*******************************/
- (int)lineType
{
    return lineType;
}
/*******************************/
- (float)endBeatPos
{
    return beatPos2;
}
/*******************************/
- (BOOL)buildQList:(NSMutableString *)stream
{
    float sTempo = ([[score controller] useScoreTempo] ? [score scoreTempo] :SECONDS);
    float dBeat = [[[score controller] editor] calcDeltaBeat:self];
    float fSec = (dBeat * (SECONDS / sTempo));
    int mSec = (int)(fSec * MSEC);
    BOOL mSecTime = [[[score controller] qlistTimeOutlet] selectedTag];
    char gString[128];
    gString[0] = 0;
    switch (routineCode) {
        case LINE:
        case LINEHOR:
            if (mSecTime) sprintf((char *)gString, "\"#X\", \"insert\", \"graphic\", 0, %d, \";\", \";\"",mSec);
            else sprintf((char *)gString, "\"#X\", \"insert\", \"graphic\", 0, %f, \";\", \";\"",fSec);
            break;
        case OVAL:
            if (mSecTime) sprintf((char *)gString, "\"#X\", \"insert\", \"graphic\", 1, %d, \";\", \";\"",mSec);
            else sprintf((char *)gString, "\"#X\", \"insert\", \"graphic\", 1, %f, \";\", \";\"",fSec);
            break;
        case RECTANGLE:
            if (mSecTime) sprintf((char *)gString, "\"#X\", \"insert\", \"graphic\", 2, %d, \";\", \";\"",mSec);
            else sprintf((char *)gString, "\"#X\", \"insert\", \"graphic\", 2, %f, \";\", \";\"",fSec);
            break;
        case CRESC:
            if (x2 > x1) {
                if (mSecTime) sprintf((char *)gString, "\"#X\", \"insert\", \"cresc\", %d, \";\", \";\"",mSec);
                else sprintf((char *)gString, "\"#X\", \"insert\", \"cresc\", %f, \";\", \";\"",fSec);
            }
            break;
        case TRILL:
            if (mSecTime) sprintf((char *)gString, "\"#X\", \"insert\", \"longsymbol\", 0, %d, \";\", \";\"",mSec);
            else sprintf((char *)gString, "\"#X\", \"insert\", \"longsymbol\", 0, %f, \";\", \";\"",fSec);
            break;
        case OCTAVA:
            if (mSecTime) sprintf((char *)gString, "\"#X\", \"insert\", \"longsymbol\", 1, %d, \";\", \";\"",mSec);
            else sprintf((char *)gString, "\"#X\", \"insert\", \"longsymbol\", 1, %f, \";\", \";\"",fSec);
            break;
        case OCTAVAB:
            if (mSecTime) sprintf((char *)gString, "\"#X\", \"insert\", \"longsymbol\", 2, %d, \";\", \";\"",mSec);
            else sprintf((char *)gString, "\"#X\", \"insert\", \"longsymbol\", 2, %f, \";\", \";\"",fSec);
            break;
        case MREST:
        case MRESTFIXED:
            if (mSecTime) sprintf((char *)gString, "\"#X\", \"insert\", \"longsymbol\", 3, %d, \";\", \";\"",mSec);
            else sprintf((char *)gString, "\"#X\", \"insert\", \"longsymbol\", 3, %f, \";\", \";\"",fSec);
            break;
        case ARPEGGIO:
            sprintf((char *)gString, "\"#X\", \"insert\", \"symbol\", 40, \";\", \";\""); break;
        default: break;
    }
    [stream appendFormat:@"%s", (char *)gString];
    return YES;
}
/*******************************/

- (void)writeNWImage:(NSMutableData *)outStream
{
    short x1Pos = (short)(nWXCoord((int)x1));
    short y1Pos = (short)([CONVERTER nWYCoord:(int)y1]);
    short x2Pos = (short)(nWXCoord((int)x2));
    short y2Pos = (short)([CONVERTER nWYCoord:(int)y2]);
    short height = (x2Pos - x1Pos) / 4;
    switch(routineCode) {
        case LINE:
        case LINEHOR:
			writeNWLine(x1Pos,y1Pos,x2Pos,y2Pos,(short)(int)lineWidth, outStream);
            break;
        case OVAL: writeNWOval(x1Pos,y2Pos,x2Pos,y1Pos,(short)(int)lineWidth, outStream);
            break;
        case RECTANGLE: writeNWRect(x1Pos,y2Pos,x2Pos,y1Pos,
                                    (short)(int)lineWidth, outStream); break;
        case CRESC: writeNWCrescendo(x1Pos,y1Pos,x2Pos,y2Pos, outStream); break;
        case TRILL: writeNWTrill(x1Pos,y1Pos,x2Pos, outStream); break;
        case OCTAVA: writeNWOctaveAbove(x1Pos,y1Pos,x2Pos, outStream); break;
        case OCTAVAB: writeNWOctaveBelow(x1Pos,y1Pos,x2Pos, outStream); break;
        case ARPEGGIO: writeNWArpeggio(x1Pos,y2Pos,y1Pos, outStream); break;
        case MREST:
        case MRESTFIXED: writeNWMeasuresRest(x1Pos,y1Pos,x2Pos,(short)drawNumber, outStream); break;
        case CBRACE: writeNWCurlyBrace(x1Pos, y1Pos, y2Pos, outStream); break;
        case BRACE: writeNWStraightBrace(x1Pos, y1Pos, y2Pos, outStream); break;
        case SYSTEMDIVIDER: writeNWSingleBeam(x1Pos, y1Pos-height,
                                              x2Pos, y2Pos+height, 2, 1, outStream); break;
    }
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    int activity = [CONTROLLER activity];
    [super encodeWithCoder:aCoder];
	
	if ([CONTROLLER activity] == EXPORTING_IPAD) {
		[aCoder encodeFloat:lineWidth forKey:@"lineWidth"];
		[aCoder encodeFloat:lineGray forKey:@"lineGray"];
		[aCoder encodeFloat:fillGray forKey:@"fillGray"];
		[aCoder encodeFloat:beatPos2 forKey:@"beatPos2"];
		[aCoder encodeFloat:deltaBeat2 forKey:@"deltaBeat2"];
		[aCoder encodeInt:fillMethod forKey:@"fillMethod"];
		[aCoder encodeInt:measureNum2 forKey:@"measureNum2"];
		[aCoder encodeInt:steps2 forKey:@"steps2"];
		[aCoder encodeInt:drawNumber forKey:@"drawNumber"];
		[aCoder encodeInt:lineType forKey:@"lineType"];
		[aCoder encodeBool:isDotted forKey:@"isDotted"];
		[aCoder encodeBool:forceSize forKey:@"forceSize"];
		if (isADrawGraphic(routineCode)) {
			CGFloat r, b, g, a;
            NSColor *saveLine = [lineColor colorUsingColorSpace:[NSColorSpace sRGBColorSpace]];
 			[saveLine getRed:&r green:&g blue:&b alpha:&a];
            float r1 = (float)r;
            float g1 = (float)g;
            float b1 = (float)b;
            float al1 = (float)a;
          
			[aCoder encodeFloat:r1 forKey:@"lineColor.r"];
			[aCoder encodeFloat:g1 forKey:@"lineColor.g"];
			[aCoder encodeFloat:b1 forKey:@"lineColor.b"];
			[aCoder encodeFloat:al1 forKey:@"lineColor.a"];
			NSColor *saveFill = [fillColor colorUsingColorSpace:[NSColorSpace sRGBColorSpace]];
			[saveFill getRed:&r green:&g blue:&b alpha:&a];
            r1 = (float)r;
            g1 = (float)g;
            b1 = (float)b;
            al1 = (float)a;
            [aCoder encodeFloat:r1 forKey:@"fillColor.r"];
			[aCoder encodeFloat:g1 forKey:@"fillColor.g"];
			[aCoder encodeFloat:b1 forKey:@"fillColor.b"];
			[aCoder encodeFloat:al1 forKey:@"fillColor.a"];
            //        [aCoder encodeObject:lineColor forKey:@"lineColor"];
            //        [aCoder encodeObject:fillColor forKey:@"fillColor"];
		}
		[aCoder encodeInt:dashLineType forKey:@"dashLineType"];
		[aCoder encodeBool:hasNiente forKey:@"hasNiente"];
		[aCoder encodeInt:isSplit forKey:@"isSplit"];
		[aCoder encodeFloat:crescMidY forKey:@"crescMidY"];
		[aCoder encodeBool:atFront forKey:@"atFront"];
		if (activity == COPYING || activity == EXTRACTING) {
			[aCoder encodeFloat:savedWidth forKey:@"savedWidth"];
		}
	}
	else {
        
		[aCoder encodeValuesOfObjCTypes:"fffffiiiiicc", &lineWidth, &lineGray, &fillGray,
         &beatPos2, &deltaBeat2, &fillMethod, &measureNum2, &steps2,
         &drawNumber, &lineType, &isDotted, &forceSize];
		if (isADrawGraphic(routineCode)) {
			[aCoder encodeObject:lineColor];
			[aCoder encodeObject:fillColor];
		}
		[aCoder encodeValueOfObjCType:"i" at:&dashLineType]; // version 204
		[aCoder encodeValueOfObjCType:"c" at:&hasNiente]; // version 204
		[aCoder encodeValueOfObjCType:"i" at:&isSplit];
		[aCoder encodeValueOfObjCType:"f" at:&crescMidY]; // version 204
		[aCoder encodeValueOfObjCType:"c" at:&atFront];  // version 294
		if (activity == COPYING || activity == EXTRACTING) {
			[aCoder encodeValueOfObjCType:"f" at:&savedWidth];
		}
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
    NSColor *color;
    int activity = [CONTROLLER activity];
    int rVersion = [CONTROLLER readVersion];
	if ([CONTROLLER importFromIPad] == YES) {
		if (activity == OPENING_FILE && rVersion <= 51) {
			lineWidth = [aDecoder decodeFloatForKey:@"lineWidth"];
			lineGray = [aDecoder decodeFloatForKey:@"lineGray"];
			fillGray = [aDecoder decodeFloatForKey:@"fillGray"];
			beatPos2 = [aDecoder decodeFloatForKey:@"beatPos2"];
			deltaBeat2 = [aDecoder decodeFloatForKey:@"deltaBeat2"];
			fillMethod = [aDecoder decodeIntForKey:@"fillMethod"];
			measureNum2 = [aDecoder decodeIntForKey:@"measureNum2"];
			steps2 = [aDecoder decodeIntForKey:@"steps2"];
			drawNumber = [aDecoder decodeIntForKey:@"drawNumber"];
			lineType = 0;
			isDotted = NO;
			forceSize = YES;
		}
		else if (activity == OPENING_FILE && rVersion <= 55) {
			lineWidth = [aDecoder decodeFloatForKey:@"lineWidth"];
			lineGray = [aDecoder decodeFloatForKey:@"lineGray"];
			fillGray = [aDecoder decodeFloatForKey:@"fillGray"];
			beatPos2 = [aDecoder decodeFloatForKey:@"beatPos2"];
			deltaBeat2 = [aDecoder decodeFloatForKey:@"deltaBeat2"];
			fillMethod = [aDecoder decodeIntForKey:@"fillMethod"];
			measureNum2 = [aDecoder decodeIntForKey:@"measureNum2"];
			steps2 = [aDecoder decodeIntForKey:@"steps2"];
			drawNumber = [aDecoder decodeIntForKey:@"drawNumber"];
			lineType = [aDecoder decodeIntForKey:@"lineType"];
			isDotted = NO;
			forceSize = YES;
		}
		else if (activity == OPENING_FILE && rVersion <= 80) {
			lineWidth = [aDecoder decodeFloatForKey:@"lineWidth"];
			lineGray = [aDecoder decodeFloatForKey:@"lineGray"];
			fillGray = [aDecoder decodeFloatForKey:@"fillGray"];
			beatPos2 = [aDecoder decodeFloatForKey:@"beatPos2"];
			deltaBeat2 = [aDecoder decodeFloatForKey:@"deltaBeat2"];
			fillMethod = [aDecoder decodeIntForKey:@"fillMethod"];
			measureNum2 = [aDecoder decodeIntForKey:@"measureNum2"];
			steps2 = [aDecoder decodeIntForKey:@"steps2"];
			drawNumber = [aDecoder decodeIntForKey:@"drawNumber"];
			lineType = [aDecoder decodeIntForKey:@"lineType"];
			isDotted = [aDecoder decodeBoolForKey:@"isDotted"];
			forceSize = YES;
		}
		else {
			lineWidth = [aDecoder decodeFloatForKey:@"lineWidth"];
			lineGray = [aDecoder decodeFloatForKey:@"lineGray"];
			fillGray = [aDecoder decodeFloatForKey:@"fillGray"];
			beatPos2 = [aDecoder decodeFloatForKey:@"beatPos2"];
			deltaBeat2 = [aDecoder decodeFloatForKey:@"deltaBeat2"];
			fillMethod = [aDecoder decodeIntForKey:@"fillMethod"];
			measureNum2 = [aDecoder decodeIntForKey:@"measureNum2"];
			steps2 = [aDecoder decodeIntForKey:@"steps2"];
			drawNumber = [aDecoder decodeIntForKey:@"drawNumber"];
			lineType = [aDecoder decodeIntForKey:@"lineType"];
			isDotted = [aDecoder decodeBoolForKey:@"isDotted"];
			forceSize = [aDecoder decodeBoolForKey:@"forceSize"];
		}
		if (isADrawGraphic(routineCode)) {
			if (activity == OPENING_FILE && rVersion <= 118) {
				color = [NSColor colorWithCalibratedWhite:lineGray alpha:1.0];
				[self setLineColor:color];
				color = [NSColor colorWithCalibratedWhite:fillGray alpha:1.0];
				[self setFillColor:color];
			}
			else {
				float r = [aDecoder decodeFloatForKey:@"lineColor.r"];
				float g = [aDecoder decodeFloatForKey:@"lineColor.g"];
				float b = [aDecoder decodeFloatForKey:@"lineColor.b"];
				float a = [aDecoder decodeFloatForKey:@"lineColor.a"];
				lineColor = [NSColor colorWithCalibratedRed:r green:g blue:b alpha:a];
				r = [aDecoder decodeFloatForKey:@"fillColor.r"];
				g = [aDecoder decodeFloatForKey:@"fillColor.g"];
				b = [aDecoder decodeFloatForKey:@"fillColor.b"];
				a = [aDecoder decodeFloatForKey:@"fillColor.a"];
				fillColor = [NSColor colorWithCalibratedRed:r green:g blue:b alpha:a];
			}
		}
		if (activity == OPENING_FILE && rVersion < 204) dashLineType = isDotted;
		else dashLineType = [aDecoder decodeIntForKey:@"dashLineType"];
		if (activity == OPENING_FILE && rVersion < 206) hasNiente = NO;
		else hasNiente = [aDecoder decodeBoolForKey:@"hasNiente"];
		if (activity == OPENING_FILE && rVersion < 238) {
			isSplit = NO_SPLIT;
			staffAssoc2 = nil;
		}
		else {
			isSplit = [aDecoder decodeIntForKey:@"isSplit"];
			staffAssoc2 = nil;
		}
		if (activity == OPENING_FILE && rVersion < 290) {
			crescMidY = 0.0;
		}
		else [aDecoder decodeFloatForKey:@"crescMidY"];
		if (activity == OPENING_FILE && rVersion < 294) {
			atFront = YES;
		}
		else atFront = [aDecoder decodeBoolForKey:@"atFront"];
		if (activity == PASTING || activity == EXACT_PASTING) {
			savedWidth = [aDecoder decodeFloatForKey:@"savedWidth"];
		}
	}
	else {
		if (activity == OPENING_FILE && rVersion <= 51) {
			[aDecoder decodeValuesOfObjCTypes:"fffffiiii", &lineWidth, &lineGray, &fillGray,
             &beatPos2, &deltaBeat2, &fillMethod, &measureNum2, &steps2, &drawNumber];
			lineType = 0;
			isDotted = NO;
			forceSize = YES;
		}
		else if (activity == OPENING_FILE && rVersion <= 55) {
			[aDecoder decodeValuesOfObjCTypes:"fffffiiiii", &lineWidth, &lineGray, &fillGray,
             &beatPos2, &deltaBeat2, &fillMethod, &measureNum2, &steps2, &drawNumber,
             &lineType];
			isDotted = NO;
			forceSize = YES;
		}
		else if (activity == OPENING_FILE && rVersion <= 64) {
			[aDecoder decodeValuesOfObjCTypes:"fffffiiiiic", &lineWidth, &lineGray, &fillGray,
             &beatPos2, &deltaBeat2, &fillMethod, &measureNum2, &steps2, &drawNumber,
             &lineType, &isDotted];
			forceSize = YES;
		}
		else if (activity == OPENING_FILE && rVersion <= 80) {
			[aDecoder decodeValuesOfObjCTypes:"fffffiiiiic", &lineWidth, &lineGray, &fillGray,
             &beatPos2, &deltaBeat2, &fillMethod, &measureNum2, &steps2, &drawNumber,
             &lineType, &isDotted];
			forceSize = YES;
		}
		else {
			[aDecoder decodeValuesOfObjCTypes:"fffffiiiiicc", &lineWidth, &lineGray, &fillGray,
             &beatPos2, &deltaBeat2, &fillMethod, &measureNum2, &steps2, &drawNumber,
             &lineType, &isDotted, &forceSize];
		}
		if (isADrawGraphic(routineCode)) {
			if (activity == OPENING_FILE && rVersion <= 118) {
				color = [NSColor colorWithCalibratedWhite:lineGray alpha:1.0];
				[self setLineColor:color];
				color = [NSColor colorWithCalibratedWhite:fillGray alpha:1.0];
				[self setFillColor:color];
			}
			else {
				lineColor = [aDecoder decodeObject];
				fillColor = [aDecoder decodeObject];
			}
		}
		if (activity == OPENING_FILE && rVersion < 204) dashLineType = isDotted;
		else [aDecoder decodeValueOfObjCType:"i" at:&dashLineType];
		if (activity == OPENING_FILE && rVersion < 206) hasNiente = NO;
		else [aDecoder decodeValueOfObjCType:"c" at:&hasNiente];
#ifdef SMART_CRESC
		if (activity == OPENING_FILE && rVersion < 238) {
			isSplit = NO_SPLIT;
			staffAssoc2 = nil;
		}
		else {
			[aDecoder decodeValueOfObjCType:"i" at:&isSplit];
			staffAssoc2 = nil;
		}
		if (activity == OPENING_FILE && rVersion < 290) {
			crescMidY = 0.0;  // this will be recalculated later....
		}
		else [aDecoder decodeValueOfObjCType:"f" at:&crescMidY];
#endif
		if (activity == OPENING_FILE && rVersion < 294) {
			atFront = YES;
		}
		else [aDecoder decodeValueOfObjCType:"c" at:&atFront];
		
		if (activity == PASTING || activity == EXACT_PASTING) {
			[aDecoder decodeValueOfObjCType:"f" at:&savedWidth];
		}
	}
	if (activity == PASTING || activity == EXACT_PASTING || activity == UNDO) {
		if (routineCode == EXTENDED_PEDAL || isSplit != NO_SPLIT) {
			score = SCORE;
			[score addSplitGraphic:self];
		}
	}
    return self;
}
/*******************************/
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
    [newObj setBeatPos2:beatPos2];
    [newObj setMeasureNum2:measureNum2];
    [newObj setSteps2:steps2];
    [newObj setDeltaBeat2:deltaBeat2];
    [(NWGraphics *)newObj setNumber:drawNumber];
    [(NWGraphics *)newObj setLineWidth:lineWidth];
    [newObj setLineGray:lineGray];
    [newObj setFillGray:fillGray];
    [newObj setSavedWidth:savedWidth];
    [newObj setFillMethod:fillMethod];
    [newObj setIsDottedLine:dashLineType];  // altered from isDotted (to support multiple dash line types
    [newObj setForceSize:forceSize];
    [newObj setLineColor:lineColor];
    [newObj setFillColor:fillColor];
	[newObj setHasNiente:hasNiente];
#ifdef SMART_CRESC
	[newObj setIsSplit:isSplit];
	[newObj setStaffAssoc2:staffAssoc2];
	[newObj setCrescMidY: crescMidY];
#endif
}
/*******************************/
- (void)setSteps2:(int)s2 { steps2 = s2; }
/*******************************/
- (void)setSavedWidth:(float)sw { savedWidth = sw; }
/*******************************/
- (void)setIsDotted:(BOOL)yesOrNo { isDotted = yesOrNo; }
/*******************************/

- (id)copyWithZone:(NSZone *)zone
{
    NWGraphics *newObj = [[NWGraphics allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)buildGuido:(NSMutableString * )stream
{
    float dBeat;
    if (routineCode == CRESC) {
        dBeat = [EDITOR calcDeltaBeat:self];
        if (dBeat > 0.0) {
            sprintf((char *)guidoString,"\\crescBegin <dy=\"%dhs\", height=\"%dhs\"> ", steps, steps2-steps);
            [stream appendFormat:@"%s", (char *)guidoString];
            buildGraphicFillerRest(stream, dBeat);
            sprintf((char *)guidoString,"\\crescEnd ");
            [stream appendFormat:@"%s", (char *)guidoString];
        }
    }
}
/*******************************/
- (void)buildGuidoStart:(NSMutableString *)stream :(int)tagCounter
{
    if (routineCode == CRESC) {
        if (x2 > x1) sprintf((char *)guidoString,"\\crescBegin:%d<dy=\"%dhs\", height=\"%dhs\"> ", tagCounter, steps, steps2-steps);
        else sprintf((char *)guidoString,"\\dimEnd:%d ", tagCounter);
        [stream appendFormat:@"%s", (char *)guidoString];
    }
}
/*******************************/
- (void)buildGuidoEnd:(NSMutableString * )stream :(int)tagCounter
{
    if (routineCode == CRESC) {
        if (x2 > x1) sprintf((char *)guidoString,"\\crescEnd:%d ", tagCounter);
        else sprintf((char *)guidoString,"\\dimBegin:%d<dy=\"%dhs\", height=\"%dhs\"> ", tagCounter, steps, steps2-steps);
        [stream appendFormat:@"%s", (char *)guidoString];
    }
}
/*******************************/
- (void)setHasNiente:(BOOL)yesOrNo
{
	hasNiente = yesOrNo;
}
/*******************************/
- (void)drawTrill
{
	if (measureNum2 != measureNum) {
		if ([self crossesSystemCres]) {
			[self drawSplitTrill];
			return;
		}
	}
    [DRAWER PSTrill:x1 :y1 :x2 :pointSize :[DRAWER musicFont] :dashLineType];
}
/*******************************/
- (void)drawSplitTrill
{
    float xStart = x1;
    float yStart = y1;
    float xEnd = x2;
    float yEnd = y2;
    MSpine *mSpine;
    System *nextSys;
    System *system = [score findSystemFromMeasure:measureNum];
    System *system2 = [score findSystemFromMeasure:measureNum2];
    if (system != system2) {
        mSpine = [[system systemSpine] lastObject];
        xEnd = [[mSpine barline] x1];
        if ([score measure:measureNum isOnPage:drawingPage]) {
            [DRAWER PSTrill:xStart :yStart :xEnd :pointSize :[DRAWER musicFont] :dashLineType];
        }
        nextSys = [score nextSystem:system];
        while (nextSys && nextSys != system2) {
            [self drawTrillSplitMiddle:nextSys :[staffAssoc gStaffNum] :steps];
            nextSys = [score nextSystem:nextSys];
        }
        xStart = [[[system2 systemSpine] objectAtIndex:0] startMeasure];
        xEnd = x2;
        if ([score measure:measureNum2 isOnPage:drawingPage]) {
            NWStaff *staff = [system2 findStaffObjIfPresentWithGNum:[staffAssoc gStaffNum]];
            if (staff) {
                yEnd = [staff y1] + steps * [staff staffSpace];
                [DRAWER PSTrillEnd:xStart :yEnd :xEnd :pointSize :[DRAWER musicFont]];
            }
        }
    }
    else [DRAWER PSTrill:xStart :yStart :xEnd :pointSize :[DRAWER musicFont] :dashLineType];
}
/*********************************/
- (void)drawTrillSplitMiddle:(System *)sys :(int)gNum :(int)localSteps
{
    float yPos, xStart, xEnd;
    MSpine *mSpine;
    NWStaff *staff;
    if ([score measure:[sys firstMeasure] isOnPage:drawingPage]) {
        staff = [sys findStaffObjIfPresentWithGNum:gNum];
        if (staff) {
            yPos = [staff y1] + localSteps * [staff staffSpace];
            xStart = [[[sys systemSpine] objectAtIndex:0] startMeasure];
            mSpine = [[sys systemSpine] lastObject];
            xEnd = [[mSpine barline] x1];
            [DRAWER PSTrillEnd:xStart :yPos :xEnd :pointSize :[DRAWER musicFont]];
        }
    }
}
/*******************************/
- (void)drawOctavaBasso
{
	if (measureNum2 != measureNum) {
		if ([self crossesSystemCres]) {
			[self drawSplitOctavaBasso];
			return;
		}
	}
    [DRAWER PSOctavaBelow:x1 :y1 :x2 :pointSize :[DRAWER musicFont]];
}
/*******************************/
- (void)drawSplitOctavaBasso
{
    float xStart = x1;
    float yStart = y1;
    float xEnd = x2;
    float yEnd = y2;
    MSpine *mSpine;
    System *nextSys;
    System *system = [score findSystemFromMeasure:measureNum];
    System *system2 = [score findSystemFromMeasure:measureNum2];
    if (system != system2) {
        mSpine = [[system systemSpine] lastObject];
        xEnd = [[mSpine barline] x1];
        if ([score measure:measureNum isOnPage:drawingPage]) {
            [DRAWER PSOctavaBelowStart:xStart :yStart :xEnd :pointSize :[DRAWER musicFont]];
        }
        nextSys = [score nextSystem:system];
        while (nextSys && nextSys != system2) {
            [self drawOctBSplitMiddle:nextSys :[staffAssoc gStaffNum] :steps];
            nextSys = [score nextSystem:nextSys];
        }
        xStart = [[[system2 systemSpine] objectAtIndex:0] startMeasure];
        xEnd = x2;
        if ([score measure:measureNum2 isOnPage:drawingPage]) {
            [DRAWER PSOctavaBelowEnd:xStart :yEnd :xEnd :pointSize];
        }
    }
    else [DRAWER PSOctavaBelow:xStart :yStart :xEnd :pointSize :[DRAWER musicFont]];
}
/*********************************/
- (void)drawOctBSplitMiddle:(System *)sys :(int)gNum :(int)localSteps
{
    float yPos, xStart, xEnd;
    MSpine *mSpine;
    NWStaff *staff;
    if ([score measure:[sys firstMeasure] isOnPage:drawingPage]) {
        staff = [sys findStaffObjIfPresentWithGNum:gNum];
        if (staff) {
            yPos = [staff y1] + localSteps * [staff staffSpace];
            xStart = [[[sys systemSpine] objectAtIndex:0] startMeasure];
            mSpine = [[sys systemSpine] lastObject];
            xEnd = [[mSpine barline] x1];
            [DRAWER PSOctavaMiddle:xStart :yPos :xEnd :pointSize];
        }
    }
}
/*******************************/
- (void)drawOctava
{
	if (measureNum2 != measureNum) {
		if ([self crossesSystemCres]) {
			[self drawSplitOctava];
			return;
		}
	}
    [DRAWER PSOctavaAbove:x1 :y1 :x2 :pointSize :[DRAWER musicFont]];
}
/*******************************/
- (void)drawSplitOctava
{
    float xStart = x1;
    float yStart = y1;
    float xEnd = x2;
    float yEnd = y2;
    MSpine *mSpine;
    System *nextSys;
    System *system = [score findSystemFromMeasure:measureNum];
    System *system2 = [score findSystemFromMeasure:measureNum2];
    if (system != system2) {
        mSpine = [[system systemSpine] lastObject];
        xEnd = [[mSpine barline] x1];
        if ([score measure:measureNum isOnPage:drawingPage]) {
            [DRAWER PSOctavaAboveStart:xStart :yStart :xEnd :pointSize :[DRAWER musicFont]];
        }
        nextSys = [score nextSystem:system];
        while (nextSys && nextSys != system2) {
            [self drawOctASplitMiddle:nextSys :[staffAssoc gStaffNum] :steps];
            nextSys = [score nextSystem:nextSys];
        }
        xStart = [[[system2 systemSpine] objectAtIndex:0] startMeasure];
        xEnd = x2;
        if ([score measure:measureNum2 isOnPage:drawingPage]) {
            [DRAWER PSOctavaAboveEnd:xStart :yEnd :xEnd :pointSize];
        }
    }
    else [DRAWER PSOctavaAbove:xStart :yStart :xEnd :pointSize :[DRAWER musicFont]];
}
/*********************************/
- (void)drawOctASplitMiddle:(System *)sys :(int)gNum :(int)localSteps
{
	float yPos, xStart, xEnd;
	MSpine *mSpine;
	NWStaff *staff;
	if ([score measure:[sys firstMeasure] isOnPage:drawingPage]) {
		staff = [sys findStaffObjIfPresentWithGNum:gNum];
		if (staff) {
			yPos = [staff y1] + localSteps * [staff staffSpace];
			xStart = [[[sys systemSpine] objectAtIndex:0] startMeasure];
			mSpine = [[sys systemSpine] lastObject];
			xEnd = [[mSpine barline] x1];
            [DRAWER PSOctavaMiddle:xStart :yPos :xEnd :pointSize];
		}
	}
}
/*******************************/
- (void)calcDefaultMid
{
	if (routineCode == CRESC && isSplit) crescMidY = [staffAssoc2 y1] + (steps * [staffAssoc2 staffSpace]);
	else crescMidY = y1;
}
/*---------------------------------------*/
//- (void)drawComplex
//{
/*
 if ([self hasCresc] && [self hasDecresc]) complexType = 2;
    else if ([self hasCresc]) complexType = 0;
    else if ([self hasDecresc]) complexType = 1;
    else complexType = -1;
    switch(complexType) {
        case 0: [DRAWER PSDrawCresc:x1 :y1 :x2 :y2 :pointSize with:enteringRCode]; break;
        case 1: [DRAWER PSDrawDecresc:x1 :y1 :x2 :y2 :pointSize with:enteringRCode]; break;
        case 2: [DRAWER PSDrawCrescDecresc:x1 :y1 :x2 :y2 :pointSize with:enteringRCode]; break;
    }
}
- (int)complexType {return complexType;}
 */
/*---------------------------------------*/
/*---------------------------------------*/
//- (BOOL)hasCresc
//{
//    for (int i = 0; i < MAX_COMPLEX_DYNAMICS; ++i) if (enteringRCode[i] == CRESC) return YES;
//   return NO;
//}
/*---------------------------------------*/
/*---------------------------------------*/
//- (BOOL)hasDecresc
//{
 //   for (int i = 0; i < MAX_COMPLEX_DYNAMICS; ++i) if (enteringRCode[i] == DECRESC) return YES;
//    return NO;
//}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)drawCrescendo
{
	if (crescMidY == 0.0) [self calcDefaultMid];
#ifdef SMART_CRESC
	if (measureNum2 > measureNum) {
		if ([self crossesSystemCres]) {
			[self drawSplitCresc];
			return;
		}
	}
	else if (measureNum > measureNum2) {
		if ([self crossesSystemCres]) {
			[self drawSplitDecresc];
			return;
		}
	}
#endif
    if (hasNiente) [DRAWER PSDrawCrescNienteNew:x1 :y1 :x2 :y2 :crescMidY :pointSize];
    else {
        [DRAWER PSDrawCrescNew:x1 :y1 :x2 :y2 :crescMidY :pointSize];
    }
}

- (float)x3 { return x2; } // this is used only when adjusting the crescMidY;
- (float)y3 { return crescMidY; } // this is used only when adjusting the crescMidY;

/***************************/
- (void)setCrescMidY:(float)newPos
{
	crescMidY = newPos;
}
/***************************/
- (float)crescMidY { return crescMidY; }
/*******************************/
- (void)adjustToNewPoint3:(NSPoint)pos
{
    //	[self setx3: pos.x];
    //	[self sety3: pos.y];
	float dif = y2 - crescMidY;
	crescMidY = pos.y;
	if (![self gotSecondCP]) {
		y2 = crescMidY + dif;
		[self countSteps2];
	}
}

/***************************/
- (void)afterUndo
{
    
}
/***************************/
/***************************/
- (void)drawSplitDecresc
{
	MSpine *mSpine;
	Editor *editor = [[score controller] editor];
	float xStart = x1;
	float yStart = y1;
	float xEnd = x2;
	float yEnd = y2;
	int stepDif;
	float stepDif2;
	float endSteps, startSteps, midStart, midEnd;
	float midYSteps = (crescMidY - [staffAssoc2 y1]) / [staffAssoc2 staffSpace];
	float totalDur, partialDur, endPartialDur, yStart1, yStart2, yEnd1, yEnd2;
	NWStaff *staff;
	System *nextSys;
	System *system = [score findSystemFromMeasure:measureNum];
	System *system2 = [score findSystemFromMeasure:measureNum2];
	if (system != system2) {
		mSpine = [[system systemSpine] objectAtIndex:0];
		xEnd = [mSpine startMeasure];
		stepDif = steps2 - steps;
		stepDif2 = midYSteps - steps;
		totalDur = [editor calcDurFrom:measureNum :beatPos
									to:measureNum2 :beatPos2 inScore:score];
		partialDur = [editor calcDurFrom:measureNum :beatPos
									  to:[mSpine measureNum] :0.0 inScore:score];
		if (totalDur == partialDur) {
			if (stepDif > 1 ) endSteps = steps2 - 1;
			else if (stepDif < -1) endSteps = steps2 + 1;
			else endSteps = steps2;
		}
		else  {
			endSteps = steps + (stepDif * (partialDur/totalDur));
		}
		yEnd = [staffAssoc y1] + (endSteps * [staffAssoc staffSpace]);
		midEnd = [staffAssoc y1] + ((steps + (stepDif2 * (partialDur/totalDur))) * [staffAssoc staffSpace]);
		if ([score measure:measureNum isOnPage:drawingPage]) {
            if (hasNiente) [DRAWER PSDrawCrescNienteNew:xStart :yStart :xEnd :yEnd :midEnd :pointSize];
            else [DRAWER PSDrawCrescNew:xStart :yStart :xEnd :yEnd :midEnd :pointSize];
		}
		
		startSteps = endSteps;
		nextSys = [score previousSystem:system];
		while (nextSys && nextSys != system2) {
			mSpine = [[nextSys systemSpine] objectAtIndex:0];
			endPartialDur = [editor calcDurFrom:measureNum :beatPos
											 to:[mSpine measureNum] :0.0 inScore:score];
			endSteps = steps + (stepDif * (endPartialDur/totalDur));
			if ([score measure:[nextSys firstMeasure] isOnPage:drawingPage]) {
				staff = [nextSys findStaffObjIfPresentWithGNum:[staffAssoc gStaffNum]];
				if (staff) {
					xStart = [[[[nextSys systemSpine] lastObject] barline] x1];
					xEnd = [[[nextSys systemSpine] objectAtIndex:0] startMeasure];
					midEnd = [staff y1] + ((steps + (stepDif2 * (endPartialDur/totalDur))) * [staff staffSpace]);
					midStart = [staff y1] + ((steps + (stepDif2 * (partialDur/totalDur))) * [staff staffSpace]);
					yStart1 = [staff y1] + ([staff staffSpace] * startSteps);
					yStart2 = yStart1 - ((yStart1 - midStart) * 2.0);
					yEnd1 = [staff y1] + ([staff staffSpace] * endSteps);
					yEnd2 = yEnd1 - ((yEnd1 - midEnd) * 2.0);
                    [DRAWER PSDrawHalfCrescNew:xStart :yStart1 :yEnd1 :xEnd :yStart2 :yEnd2 :pointSize];
				}
			}
			partialDur = endPartialDur;
			startSteps = endSteps;
			nextSys = [score previousSystem:nextSys];
		}
		
		xStart = [[[[system2 systemSpine] lastObject] barline] x1];
		xEnd = x2;
		midEnd = [staffAssoc2 y1] + ((steps + (stepDif2 * (partialDur/totalDur))) * [staffAssoc2 staffSpace]);
		float yStart1 = [staffAssoc2 y1] + ([staffAssoc2 staffSpace] * endSteps);
		float yStart2 = yStart1 - ((yStart1 - midEnd) * 2.0);
		float yEnd1 = [staffAssoc2 y1] + ([staffAssoc2 staffSpace] * steps2);
		float yEnd2 = y2 - ((y2 - crescMidY) * 2.0);
		if ([score measure:measureNum2 isOnPage:drawingPage]) {
            [DRAWER PSDrawHalfCrescNew:xStart :yStart1 :yEnd1 :xEnd :yStart2 :yEnd2 :pointSize];

		}
	}
}
/***************************/
- (void)drawSplitCresc
{
	MSpine *mSpine;
	Editor *editor = [[score controller] editor];
	float xStart = x1;
	float yStart = y1;
	float xEnd = x2;
	float yEnd = y2;
	int stepDif;
	float stepDif2;
	float endSteps, startSteps, midStart, midEnd;
	float midYSteps = (crescMidY - [staffAssoc2 y1]) / [staffAssoc2 staffSpace];
	float totalDur, partialDur, endPartialDur, yStart1, yStart2, yEnd1, yEnd2;
	NWStaff *staff;
	System *nextSys;
	System *system = [score findSystemFromMeasure:measureNum];
	System *system2 = [score findSystemFromMeasure:measureNum2];
	if (system != system2) {
		mSpine = [[system systemSpine] lastObject];
		xEnd = [[mSpine barline] x1];
		stepDif = steps2 - steps;
		stepDif2 = midYSteps - steps;
		totalDur = [editor calcDurFrom:measureNum :beatPos
									to:measureNum2 :beatPos2 inScore:score];
		partialDur = [editor calcDurFrom:measureNum :beatPos
									  to:[mSpine measureNum] :(float)[mSpine numBeats] inScore:score];
		if (totalDur == partialDur) {
			if (stepDif > 1 ) endSteps = steps2 - 1;
			else if (stepDif < -1) endSteps = steps2 + 1;
			else endSteps = steps2;
		}
		else  {
			endSteps = steps + (stepDif * (partialDur/totalDur));
		}
		yEnd = [staffAssoc y1] + (endSteps * [staffAssoc staffSpace]);
		midEnd = [staffAssoc y1] + ((steps + (stepDif2 * (partialDur/totalDur))) * [staffAssoc staffSpace]);
		
		if ([score measure:measureNum isOnPage:drawingPage]) {
            if (hasNiente) [DRAWER PSDrawCrescNienteNew:xStart :yStart :xEnd :yEnd :midEnd :pointSize];
            [DRAWER PSDrawCrescNew:xStart :yStart :xEnd :yEnd :midEnd :pointSize];
		}
		
		startSteps = endSteps;
		nextSys = [score nextSystem:system];
		while (nextSys && nextSys != system2) {
			mSpine = [[nextSys systemSpine] lastObject];
			endPartialDur = [editor calcDurFrom:measureNum :beatPos
											 to:[mSpine measureNum] :(float)[mSpine numBeats] inScore:score];
			endSteps = steps + (stepDif * (endPartialDur/totalDur));
			if ([score measure:[nextSys firstMeasure] isOnPage:drawingPage]) {
				staff = [nextSys findStaffObjIfPresentWithGNum:[staffAssoc gStaffNum]];
				if (staff) {
					xStart = [[[nextSys systemSpine] objectAtIndex:0] startMeasure];
					xEnd = [[[[nextSys systemSpine] lastObject] barline] x1];
					midStart = [staff y1] + ((steps + (stepDif2 * (partialDur/totalDur))) * [staff staffSpace]);
					midEnd = [staff y1] + ((steps + (stepDif2 * (endPartialDur/totalDur))) * [staff staffSpace]);
					yStart1 = [staff y1] + ([staff staffSpace] * startSteps);
					yStart2 = yStart1 - ((yStart1 - midStart) * 2.0);
					yEnd1 = [staff y1] + ([staff staffSpace] * endSteps);
					yEnd2 = yEnd1 - ((yEnd1 - midEnd) * 2.0);
                    [DRAWER PSDrawHalfCrescNew:xStart :yStart1 :yEnd1 :xEnd :yStart2 :yEnd2 :pointSize];
				}
			}
			partialDur = endPartialDur;
			startSteps = endSteps;
			nextSys = [score nextSystem:nextSys];
		}
		xStart = [[[system2 systemSpine] objectAtIndex:0] startMeasure];
		xEnd = x2;
		midStart = [staffAssoc2 y1] + ((steps + (stepDif2 * (partialDur/totalDur))) * [staffAssoc2 staffSpace]);
		yStart1 = [staffAssoc2 y1] + ([staffAssoc2 staffSpace] * endSteps);
		yStart2 = yStart1 - ((yStart1 - midStart) * 2.0);
		yEnd1 = [staffAssoc2 y1] + ([staffAssoc2 staffSpace] * steps2);
		yEnd2 = y2 - ((y2 - crescMidY) * 2.0);
		if ([score measure:measureNum2 isOnPage:drawingPage]) {
            [DRAWER PSDrawHalfCrescNew:xStart :yStart1 :yEnd1 :xEnd :yStart2 :yEnd2 :pointSize];
		}
	}
}

/***************************/
- (void)checkSecondSystem
{
    int max = (int)[[score mInfoList] count];
    if (measureNum >= max) measureNum = max - 1;
    if (measureNum2 >= max) measureNum2 = max =-1;

	System *system1 = [score findSystemFromMeasure:measureNum];
	System *system2 = [score findSystemFromMeasure:measureNum2];
    int gStaff = [staffAssoc gStaffNum];
    if (system1 != system2) {
        if (measureNum2 > measureNum) {
			isSplit = SPLIT_CRESC;
            staffAssoc2 = [system2 findGlobalStaff:gStaff];
			[self setSplitCrescCoords];
        }
        else {
            staffAssoc2 = [system2 findGlobalStaff:gStaff];
			isSplit = SPLIT_DECRESC;
			[self setSplitCrescCoords];
        }
		[score addSplitGraphic:self];
    }
	else {
		staffAssoc2 = staffAssoc;
		isSplit = NO_SPLIT;
		[score removeFromSplitGraphicList:self];
	}
	if (routineCode == CRESC && crescMidY == 0.0) [self calcDefaultMid];
}
/***************************/
- (void)checkSecondSystemTrillLine
{
//    NSLog(@"SECOND TRILL measureNum %d measureNum2 %d", measureNum, measureNum2);
//   if (measureNum2 == 365) measureNum2 = 364;
   
    int max = (int)[[score mInfoList] count];
    if (measureNum >= max) measureNum = max - 1;
    if (measureNum2 >= max) measureNum2 = max =-1;
    
	System *system1 = [score findSystemFromMeasure:measureNum];
	System *system2 = [score findSystemFromMeasure:measureNum2];
    int gStaff = [staffAssoc gStaffNum];
    
    if (system1 != system2) {
        if (routineCode == TRILL) {
			isSplit = SPLIT_TRILL;
            staffAssoc2 = [system2 findGlobalStaff:gStaff];
			[self setSplitTrillLineCoords];
        }
        else if (routineCode == OCTAVA) {
            staffAssoc2 = [system2 findGlobalStaff:gStaff];
			isSplit = SPLIT_OCT;
			[self setSplitTrillLineCoords];
        }
        else if (routineCode == OCTAVAB) {
            staffAssoc2 = [system2 findGlobalStaff:gStaff];
			isSplit = SPLIT_OCTB;
			[self setSplitTrillLineCoords];
        }
        else if (routineCode == LINEHOR) {
            staffAssoc2 = [system2 findGlobalStaff:gStaff];
			isSplit = SPLIT_LINE;
			[self setSplitTrillLineCoords];
        }
        else if (routineCode == EXTENDED_PEDAL) {
            staffAssoc2 = [system2 findGlobalStaff:gStaff];
			isSplit = SPLIT_PEDAL;
			[self setSplitTrillLineCoords];
        }
		[score addSplitGraphic:self];
    }
	else {
		staffAssoc2 = staffAssoc;
		if (routineCode == EXTENDED_PEDAL) [score addSplitGraphic:self];
		else {
			isSplit = NO_SPLIT;
			[score removeFromSplitGraphicList:self];
		}
	}
}
/***************************/
- (void)checkSystemBreak:(id)system1 :(id)system2
{
    int gStaff = [staffAssoc gStaffNum];
    if (system1 != system2) {
        if (measureNum2 > measureNum) {
			if (isSplit == NO_SPLIT) [score addSplitGraphic:self];
			isSplit = SPLIT_CRESC;
            staffAssoc2 = [system2 findGlobalStaff:gStaff];
			[self setSplitCrescCoords];
        }
        else {
			if (isSplit == NO_SPLIT) [score addSplitGraphic:self];
            staffAssoc2 = [system2 findGlobalStaff:gStaff];
			isSplit = SPLIT_DECRESC;
			[self setSplitCrescCoords];
        }
    }
	else {
		if (staffAssoc2) {
			[self adjustToStaff];
		}
		if (isSplit != NO_SPLIT) [score removeFromSplitGraphicList:self];
		staffAssoc2 = staffAssoc;
		isSplit = NO_SPLIT;
	}
}
/***************************/
- (void)checkSystemBreakLineTrill:(id)system1 :(id)system2
{
	int gStaff = [staffAssoc gStaffNum];
	if (system1 != system2) {
		if (routineCode == TRILL) {
			if (isSplit == NO_SPLIT) [score addSplitGraphic:self];
			isSplit = SPLIT_TRILL;
			staffAssoc2 = [system2 findGlobalStaff:gStaff];
			[self setSplitTrillLineCoords];
		}
		else if (routineCode == LINEHOR) {
			if (isSplit == NO_SPLIT) [score addSplitGraphic:self];
			isSplit = SPLIT_LINE;
			staffAssoc2 = [system2 findGlobalStaff:gStaff];
			[self setSplitTrillLineCoords];
		}
		else if (routineCode == OCTAVA) {
			if (isSplit == NO_SPLIT) [score addSplitGraphic:self];
			isSplit = SPLIT_OCT;
			staffAssoc2 = [system2 findGlobalStaff:gStaff];
			[self setSplitTrillLineCoords];
		}
		else if (routineCode == OCTAVAB) {
			if (isSplit == NO_SPLIT) [score addSplitGraphic:self];
			isSplit = SPLIT_OCTB;
			staffAssoc2 = [system2 findGlobalStaff:gStaff];
			[self setSplitTrillLineCoords];
		}
		else if (routineCode == EXTENDED_PEDAL) {
			[score addSplitGraphic:self];
			isSplit = SPLIT_PEDAL;
			staffAssoc2 = [system2 findGlobalStaff:gStaff];
			[self setSplitTrillLineCoords];
		}
	}
	else {
		if (staffAssoc2) {
			[self adjustToStaff];
		}
		staffAssoc2 = staffAssoc;
		if (routineCode == EXTENDED_PEDAL) [score addSplitGraphic:self];
		else {
			if (isSplit != NO_SPLIT) [score removeFromSplitGraphicList:self];
			isSplit = NO_SPLIT;
		}
	}
}
/***************************/
- (void)setSplitCrescCoords
{
	float dif = y2 - crescMidY;
	y2 = (steps2 * [staffAssoc2 staffSpace]) + [staffAssoc2 y1];
	crescMidY = y2 - dif;
}
/***************************/
- (void)setSplitTrillLineCoords
{
	y2 = (steps2 * [staffAssoc2 staffSpace]) + [staffAssoc2 y1];
}
/***************************/
// override this routine for smart_cresc
- (void)setStaffAssoc:(NWStaff *)staff
{
	staffAssoc = staff;
    //	staffAssoc2 = staff;
}
/***************************/
// override this routine for smart_cresc
- (void)setStaffAssocOnly:(NWStaff *)staff
{
	staffAssoc = staff;
}
/***************************/
- (void)setStaffAssoc2:(NWStaff *)staff
{
	staffAssoc2 = staff;
}
/***************************/
- (BOOL)crossesSystemCres
{
	System *system = [score findSystemFromMeasure:measureNum];
	System *system2 = [score findSystemFromMeasure:measureNum2];
	if (system != system2) return YES;
	else return NO;
}
/*******************************/
- (int)isSplit { return isSplit; }
- (void)setIsSplit:(int)split { isSplit = split; }
- (NWStaff *)staffAssoc2 { return staffAssoc2; }
/*******************************/
- (BOOL)isSplitGraphic
{
	if ([self isSplitCresc]) return YES;
	if ([self isSplitLine]) return YES;
	if ([self isSplitTrill]) return YES;
	if ([self isSplitOctava]) return YES;
	if ([self isSplitPedal]) return YES;
	return NO;
}
/*******************************/
- (BOOL)isSplitCresc
{
	if (isSplit == SPLIT_CRESC || isSplit == SPLIT_DECRESC) return YES;
	return NO;
}
/*******************************/
- (BOOL)isSplitLine
{
	if (routineCode == LINEHOR && isSplit == SPLIT_LINE) return YES;
	return NO;
}
/*******************************/
- (BOOL)isSplitTrill
{
	if (routineCode == TRILL && isSplit == SPLIT_TRILL) return YES;
	return NO;
}
/*******************************/
- (BOOL)isSplitOctava
{
	if (routineCode == OCTAVA && isSplit == SPLIT_OCT) return YES;
	if (routineCode == OCTAVAB && isSplit == SPLIT_OCTB) return YES;
	return NO;
}
/*******************************/
- (id)checkCPAgainstRect:(NSRect)checkRect;
{
    NSRect cPRect;
    selectedCP = SELECT_NONE;
	if (![self isSplitCresc]) return [super checkCPAgainstRect:checkRect];
	if ([score measure:measureNum isOnPage:drawingPage]) {
		cPRect = [self getControlRect1];
		if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect))) {
			selectedCP = SELECT_FIRST;
		}
	}
	if ([score measure:measureNum2 isOnPage:drawingPage]) {
        cPRect = [self getControlRect2];
        if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect)))
            selectedCP += SELECT_SECOND;
    }
	if ([score measure:measureNum2 isOnPage:drawingPage] &&  routineCode == CRESC && ![score isCrescLocked]) {
        cPRect = [self getControlRect3];
        if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect)))
            selectedCP += SELECT_THIRD;
    }
    if (selectedCP) return self;
    else return nil;
}
/*******************************/
- (NSRect)getControlRect3
{
    NSRect theRect = NSMakeRect(x2-CP_WIDTH, crescMidY-CP_HEIGHT, CP_WIDTH * 2.0, CP_HEIGHT * 2.0);
    return theRect;
}
/*******************************/
- (id)checkCPAgainstPt:(NSPoint)checkPoint
{
    NSRect cPRect;
    selectedCP = SELECT_NONE;
	if (![self isSplitCresc]) return [super checkCPAgainstPt:checkPoint];
	if ([score measure:measureNum isOnPage:drawingPage]) {
		cPRect = [self getControlRect1];
		if (NSPointInRect(checkPoint , cPRect)) {
			selectedCP = SELECT_FIRST;
			return self;
		}
	}
	if ([score measure:measureNum2 isOnPage:drawingPage]) {
		cPRect = [self getControlRect2];
		if (NSPointInRect(checkPoint , cPRect))	{
			selectedCP = SELECT_SECOND;
			return self;
		}
    }
	if ([score measure:measureNum2 isOnPage:drawingPage] &&  routineCode == CRESC && ![score isCrescLocked]) {
        cPRect = [self getControlRect3];
		if (NSPointInRect(checkPoint , cPRect))	{
			selectedCP = SELECT_THIRD;
			return self;
		}
	}
    return nil;
}
/*******************************/
- (id)checkCPAgainstNextRect:(NSRect)checkRect;
{
    NSRect cPRect;
	if (![self isSplitCresc]) return [super checkCPAgainstNextRect:checkRect];
	if ([score measure:measureNum isOnPage:drawingPage]) {
		cPRect = [self getControlRect1];
		if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect))) selectedCP = SELECT_FIRST;
	}
	if ([score measure:measureNum2 isOnPage:drawingPage]) {
		cPRect = [self getControlRect2];
		if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect))) selectedCP += SELECT_SECOND;
	}
	if ([score measure:measureNum2 isOnPage:drawingPage] && routineCode == CRESC && ![score isCrescLocked]) {
		cPRect = [self getControlRect3];
		if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect))) selectedCP += SELECT_THIRD;
	}
    if (selectedCP) return self;
    else return nil;
}
/*******************************/
- (id)checkCPAgainstRects:(const NSRect *)rectList :(int)count
{
    register int i;
    const NSRect *checkRects = rectList;
    NSRect cPRect, cRect;
    selectedCP = SELECT_NONE;
	if (![self isSplitCresc]) return [super checkCPAgainstRects:rectList :count];
    cPRect = [self getControlRect1];
	if ([score measure:measureNum isOnPage:drawingPage]) {
		for (i = 0; i < count; i++) {
			cRect = NSMakeRect(checkRects->origin.x, checkRects->origin.y, checkRects->size.width, checkRects->size.height);
			if (!NSIsEmptyRect(NSIntersectionRect(cRect, cPRect))) {
				selectedCP = SELECT_FIRST; break;
			}
			checkRects++;
		}
	}
	if ([score measure:measureNum2 isOnPage:drawingPage]) {
        checkRects = rectList;
        cPRect = [self getControlRect2];
        for (i = 0; i < count; i++) {
            cRect = NSMakeRect(checkRects->origin.x, checkRects->origin.y, checkRects->size.width, checkRects->size.height);
            if (!NSIsEmptyRect(NSIntersectionRect(cRect, cPRect))) {
                selectedCP += SELECT_SECOND; break;
            }
            checkRects++;
        }
    }
 	if ([score measure:measureNum2 isOnPage:drawingPage] && routineCode == CRESC && ![score isCrescLocked]) {
        checkRects = rectList;
        cPRect = [self getControlRect3];
        for (i = 0; i < count; i++) {
            cRect = NSMakeRect(checkRects->origin.x, checkRects->origin.y, checkRects->size.width, checkRects->size.height);
            if (!NSIsEmptyRect(NSIntersectionRect(cRect, cPRect))) {
                selectedCP += SELECT_THIRD; break;
            }
            checkRects++;
        }
    }
	if (selectedCP) return self;
    else return nil;
}
/*******************************/
- (void)linkObjects:(ScoreView *)theScore
{
	score = theScore;
	if (isSplit != NO_SPLIT) [theScore addSplitGraphic:self];
}
/*******************************/
- (BOOL)hasNiente { return hasNiente; }
- (int)steps2 { return steps2; }
/*******************************/
extern int tabCount;
/*******************************/
- (void)writeCrescStart:(float)bStart :(int)voice :(int)staff to:(NSMutableString *)stream
{
	float bDif;
	int xOff, yOff;
	int staffInPart = ([staffAssoc gStaffNum] - staff) + 1;
	if (routineCode == CRESC) {
		bDif = beatPos - bStart;
		xOff = iRound([[[score mInfoList] objectAtIndex:measureNum] beatMultiplier] * bDif * QUARTER_DIVISION);
		yOff = iRound((steps - XML_TOPLINE_STEPS) * STEPS2TENTHS);
		if (steps > XML_MIDLINE) [score append:@"<direction placement=\"above\">\n" to:stream];
		else [score append:@"<direction placement=\"below\">\n" to:stream];
		tabCount++;
		[score append:@"<direction-type>\n" to:stream];
		tabCount++;
		[score append:[NSString stringWithFormat:@"<wedge default-y=\"%d\" spread=\"0\" type=\"crescendo\"/>\n", yOff] to:stream];
		tabCount--;
		[score append:@"</direction-type>\n" to:stream];
		tabCount--;
		[score append:[NSString stringWithFormat:@"<offset>%d</offset>\n", xOff] to:stream];
		[score append:[NSString stringWithFormat:@"<staff>%d</staff>\n", staffInPart] to:stream];
		[score append:@"</direction>\n" to:stream];
	}
}
/*******************************/
- (void)writeCrescEnd:(float)bStart :(int)voice :(int)staff to:(NSMutableString *)stream
{
	float bDif;
	int xOff, width;
	int staffInPart = ([staffAssoc gStaffNum] - staff) + 1;
	if (routineCode == CRESC) {
		bDif = beatPos2 - bStart;
		width = iRound(fabs((steps2 - steps) * 2.0 * STEPS2TENTHS));
		xOff = iRound([[[score mInfoList] objectAtIndex:measureNum2] beatMultiplier] * bDif * QUARTER_DIVISION);
		[score append:@"<direction>\n" to:stream];
		tabCount++;
		[score append:@"<direction-type>\n" to:stream];
		tabCount++;
		[score append:[NSString stringWithFormat:@"<wedge spread=\"%d\" type=\"stop\"/>\n", width] to:stream];
		tabCount--;
		[score append:@"</direction-type>\n" to:stream];
		tabCount--;
		[score append:[NSString stringWithFormat:@"<offset>%d</offset>\n", xOff] to:stream];
		[score append:[NSString stringWithFormat:@"<staff>%d</staff>\n", staffInPart] to:stream];
		[score append:@"</direction>\n" to:stream];
	}
}
/*******************************/
- (void)writeDimStart:(float)bStart :(int)voice :(int)staff to:(NSMutableString *)stream
{
	float bDif;
	int xOff, yOff, width;
	int staffInPart = ([staffAssoc gStaffNum] - staff) + 1;
	if (routineCode == CRESC) {
		width = iRound(fabs((steps2 - steps) * 2.0 * STEPS2TENTHS));
		bDif = beatPos2 - bStart;
		xOff = iRound([[[score mInfoList] objectAtIndex:measureNum2] beatMultiplier] * bDif * QUARTER_DIVISION);
		yOff = iRound((steps - XML_TOPLINE_STEPS) * STEPS2TENTHS);
		if (steps > XML_MIDLINE) [score append:@"<direction placement=\"above\">\n" to:stream];
		else [score append:@"<direction placement=\"below\">\n" to:stream];
		tabCount++;
		[score append:@"<direction-type>\n" to:stream];
		tabCount++;
		[score append:[NSString stringWithFormat:@"<wedge default-y=\"%d\" spread=\"%d\" type=\"diminuendo\"/>\n", yOff, width] to:stream];
		tabCount--;
		[score append:@"</direction-type>\n" to:stream];
		tabCount--;
		[score append:[NSString stringWithFormat:@"<offset>%d</offset>\n", xOff] to:stream];
		[score append:[NSString stringWithFormat:@"<staff>%d</staff>\n", staffInPart] to:stream];
		[score append:@"</direction>\n" to:stream];
	}
}
/*******************************/
- (void)writeDimEnd:(float)bStart :(int)voice :(int)staff to:(NSMutableString *)stream
{
	float bDif = beatPos - bStart;
	int xOff = iRound([[[score mInfoList] objectAtIndex:measureNum] beatMultiplier] * bDif * QUARTER_DIVISION);
	int staffInPart = ([staffAssoc gStaffNum] - staff) + 1;
	if (routineCode == CRESC) {
		[score append:@"<direction>\n" to:stream];
		tabCount++;
		[score append:@"<direction-type>\n" to:stream];
		tabCount++;
		[score append:@"<wedge spread=\"0\" type=\"stop\"/>\n" to:stream];
		tabCount--;
		[score append:@"</direction-type>\n" to:stream];
		tabCount--;
		[score append:[NSString stringWithFormat:@"<offset>%d</offset>\n", xOff] to:stream];
		[score append:[NSString stringWithFormat:@"<staff>%d</staff>\n", staffInPart] to:stream];
		[score append:@"</direction>\n" to:stream];
	}
}
/*******************************/
// only write this one if both points are in the same measure...
- (void)writeXMLCrescDim:(float)bStart :(int)voice :(int)staff to:(NSMutableString *)stream
{
	float bDif, bDif2;
	int xOff, xOff2, yOff, width;
	int staffInPart = ([staffAssoc gStaffNum] - staff) + 1;
	if (routineCode == CRESC) {
		width = iRound(fabs((steps2 - steps) * 2.0 * STEPS2TENTHS));
		if (measureNum == measureNum2) {
			if (beatPos2 > beatPos) { // a crescendo
				bDif = beatPos - bStart;
				bDif2 = [[CONTROLLER editor] calcDurFrom:measureNum :bStart to:measureNum2 :beatPos2 inScore:score];
				xOff = iRound([[[score mInfoList] objectAtIndex:measureNum] beatMultiplier] * bDif * QUARTER_DIVISION);
				yOff = iRound((steps - XML_TOPLINE_STEPS) * STEPS2TENTHS);
				xOff2 = iRound([[[score mInfoList] objectAtIndex:measureNum2] beatMultiplier] * bDif2 * QUARTER_DIVISION);
				if (steps > XML_MIDLINE) [score append:@"<direction placement=\"above\">\n" to:stream];
				else [score append:@"<direction placement=\"below\">\n" to:stream];
				tabCount++;
				[score append:@"<direction-type>\n" to:stream];
				tabCount++;
				[score append:[NSString stringWithFormat:@"<wedge default-y=\"%d\" spread=\"0\" type=\"crescendo\"/>\n", yOff] to:stream];
				tabCount--;
				[score append:@"</direction-type>\n" to:stream];
				tabCount--;
				[score append:[NSString stringWithFormat:@"<offset>%d</offset>\n", xOff] to:stream];
				[score append:[NSString stringWithFormat:@"<staff>%d</staff>\n", staffInPart] to:stream];
				[score append:@"</direction>\n" to:stream];
				
				[score append:@"<direction>\n" to:stream];
				tabCount++;
				[score append:@"<direction-type>\n" to:stream];
				tabCount++;
				[score append:[NSString stringWithFormat:@"<wedge spread=\"%d\" type=\"stop\"/>\n", width] to:stream];
				tabCount--;
				[score append:@"</direction-type>\n" to:stream];
				tabCount--;
				[score append:[NSString stringWithFormat:@"<offset>%d</offset>\n", xOff2] to:stream];
				[score append:[NSString stringWithFormat:@"<staff>%d</staff>\n", staffInPart] to:stream];
				[score append:@"</direction>\n" to:stream];
			}
			else {  // diminuendo
				bDif = beatPos - bStart;
				bDif2 = [[CONTROLLER editor] calcDurFrom:measureNum :bStart to:measureNum2 :beatPos2 inScore:score];
				xOff = iRound([[[score mInfoList] objectAtIndex:measureNum] beatMultiplier] * bDif * QUARTER_DIVISION);
				yOff = iRound((steps - XML_TOPLINE_STEPS) * STEPS2TENTHS);
				xOff2 = iRound([[[score mInfoList] objectAtIndex:measureNum2] beatMultiplier] * bDif2 * QUARTER_DIVISION);
				if (steps > XML_MIDLINE) [score append:@"<direction placement=\"above\">\n" to:stream];
				else [score append:@"<direction placement=\"below\">\n" to:stream];
				tabCount++;
				[score append:@"<direction-type>\n" to:stream];
				tabCount++;
				[score append:[NSString stringWithFormat:@"<wedge default-y=\"%d\" spread=\"%d\" type=\"diminuendo\"/>\n", yOff, width] to:stream];
				tabCount--;
				[score append:@"</direction-type>\n" to:stream];
				tabCount--;
				[score append:[NSString stringWithFormat:@"<offset>%d</offset>\n", xOff2] to:stream];
				[score append:[NSString stringWithFormat:@"<staff>%d</staff>\n", staffInPart] to:stream];
				[score append:@"</direction>\n" to:stream];
				
				[score append:@"<direction>\n" to:stream];
				tabCount++;
				[score append:@"<direction-type>\n" to:stream];
				tabCount++;
				[score append:@"<wedge spread=\"0\" type=\"stop\"/>\n" to:stream];
				tabCount--;
				[score append:@"</direction-type>\n" to:stream];
				tabCount--;
				[score append:[NSString stringWithFormat:@"<offset>%d</offset>\n", xOff] to:stream];
				[score append:[NSString stringWithFormat:@"<staff>%d</staff>\n", staffInPart] to:stream];
				[score append:@"</direction>\n" to:stream];
			}
		}
	}
}
/*******************************/
- (void)drawSelectedCP1
{
	if ([score measure:measureNum isOnPage:drawingPage]) [super drawSelectedCP1];
}
/*******************************/
- (void)drawSelectedCP2
{
	if ([score measure:measureNum2 isOnPage:drawingPage]) [super drawSelectedCP2];
}
/*******************************/
- (void)drawSelectedCP3
{
	if ((routineCode == CRESC && [score measure:measureNum2 isOnPage:drawingPage]) || routineCode == EXTENDED_PEDAL || routineCode == FREEGRAPHIC
        || isASlur(routineCode) || routineCode == SMARTSLUR || routineCode == EXTENDEDSLUR) [super drawSelectedCP3];
}
/*******************************/
- (void)straightenCresc
{
	float height = y2 - crescMidY;
	if (isSplit == NO_SPLIT) {
		crescMidY = y1;
		y2 = y1 + height;
	}
	else if (isSplit == SPLIT_CRESC || isSplit == SPLIT_DECRESC) {
		crescMidY = [staffAssoc2 y1] + (steps * [staffAssoc2 staffSpace]);
		y2 = crescMidY + height;
	}
	[self countSteps2];
}
/*******************************/
- (void)dealloc

{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWGraphic\n");
#endif	

}
/*******************************/
@end
