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
#import "NWNoteWriterGraphics.h"

extern char guidoString[];
extern void buildGraphicFillerRest(NSMutableString*, float);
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
#define ERASE_ONLY 3

/*******************************/
#define UPRIGHT_WIDTH (pointSize / 24)
#define UPRIGHT_OFFSET (pointSize * .25)
#define UPRIGHT_HEIGHT (pointSize * .5)
/*******************************/
/*******************************/

@implementation NWNoteWriterGraphics : NWNoteWriterImage

/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
        numCP = 2;
        lineType = NORMAL_LINE;
        isDashed = NO;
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
            case NW_BRACE1:
               [self drawBrace]; break;
            case NW_CBRACE1:
            case NW_CBRACE2:
            case NW_CBRACE3:
                [self drawCBrace]; break;
            case NW_CRESC:
                [self drawCrescendo]; break;
            case NW_DRAWLINE:
            case NW_DASH:
            case NW_DASHDOT:
            case NW_PIPE:
            case NW_PIPEDOT:
            case NW_BACKSLASH:
            case NW_SLASH:
               [self drawLine];
                break;
            case NW_DRAWRECT:
                if (y2 > y1) theRect = CGRectMake(x1, y1, x2 - x1, y2 - y1);
                else theRect = CGRectMake(x1, y2, x2 - x1, y1 - y2);
                if (fillMethod == FRAME_ONLY) {
                    if (isSelected) [[CONTROLLER selectionColour] set];
                    else [self setLineColor];
                    if (isDashed)  [DRAWER PSFrameDashedRectWithWidth:theRect :lineWidth];
                                    else [DRAWER PSFrameRectWithWidth:theRect :lineWidth];
                }
                else if (fillMethod == FILL_ONLY) {
                    if (isSelected) [[CONTROLLER selectionColour] set];
                    else [[NSColor blackColor] set];
                    if (y2 > y1)
                        [DRAWER PSFillRect:CGRectMake(x1-FILL_OFFSET,y1,(x2-x1)+DFILL_OFFSET,y2-y1)];
                    else
                        [DRAWER PSFillRect:CGRectMake(x1-FILL_OFFSET, y2 ,(x2-x1)+DFILL_OFFSET ,y1-y2)];
                }
                else if (fillMethod == ERASE_ONLY) {
                    if (isSelected) [[CONTROLLER selectionColour] set];
                    else [[NSColor whiteColor] set];
                    if (y2 > y1)
                        [DRAWER PSFillRect:CGRectMake(x1-FILL_OFFSET, y1, (x2-x1)+DFILL_OFFSET,y2-y1)];
                    else
                         [DRAWER PSFillRect:CGRectMake(x1-FILL_OFFSET, y2, (x2-x1)+DFILL_OFFSET, y1-y2)];
                }
                break;
            case NW_DRAWOVAL:
                if (fillMethod == FRAME_ONLY) {
                    if (isSelected) [[CONTROLLER selectionColour] set];
                    else [self setLineColor];
                    if (y2 > y1)
                        if (isDashed)  [DRAWER PSFrameDashedOvalWithWidth:x1 :y1 :x2-x1 : y2-y1 : lineWidth];
                        else [DRAWER PSFrameOval:x1 :y1 :x2-x1 : y2-y1 : lineWidth];
                    else
                        if (isDashed)  [DRAWER PSFrameDashedOvalWithWidth:x1 :y2 :x2-x1 : y1-y2 : lineWidth];
                        [DRAWER PSFrameOval:x1 :y2 :x2-x1 : y1-y2 : lineWidth];
               }
                else if (fillMethod == FILL_ONLY) {
                    if (isSelected) [[CONTROLLER selectionColour] set];
                    else [[NSColor blackColor] set];
                    if (y2 > y1)
                        [DRAWER PSFillOval:x1 :y1 :x2-x1 : y2-y1];
                    else
                        [DRAWER PSFillOval:x1 :y2 :x2-x1 : y1-y2];
                }
                else if (fillMethod == ERASE_ONLY) {
                    if (isSelected) [[CONTROLLER selectionColour] set];
                    else [[NSColor whiteColor] set];
                    [DRAWER PSFillOval:x1 : y1 : x2-x1 : y2-y1];
                }
                break;
            case NW_MEREST:
                 [DRAWER PSMeasureRest:x1 : y1 : x2 : pointSize :drawNumber :  [DRAWER musicFont]];
                break;
            case NW_TRILL:
                [DRAWER PSTrill:x1 : y1 : x2 : pointSize :  [DRAWER musicFont] : 0]; break;
            case NW_OCTA:
                [DRAWER PSOctavaAbove:x1 : y1 : x2 : pointSize :  [DRAWER musicFont]]; break;
            case NW_OCTB:
                [DRAWER PSOctavaBelow:x1 : y1 : x2 : pointSize :  [DRAWER musicFont]]; break;
            case NW_ARP:
                [DRAWER PSArpeggio:x1 : y1 : y2 : pointSize :  [DRAWER musicFont]]; break;
            case NW_X:
            case NW_Y:
            case NW_XY:
                [self drawEraser]; break;
            case NW_BRACKETA:
                [self drawTupletAbove]; break;
            case NW_BRACKETB:
                [self drawTupletBelow]; break;
        }
        [self drawCP];
    }
}
/*******************************/
#define DOUBLE_DIGITS 10
#define SINGLE_NUM (pointSize * .17)
#define DOUBLE_NUM (pointSize * .3)
/*******************************/
- (void)setTupletValue:(int)tValue
{
	tupletValue = tValue;
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawTupletAbove
{
    float centreX,centreY,numberWidth;
     if (tupletValue == 0) {
         [DRAWER PSMTupletAbove:x1 : y1 : x2 : y2 : pointSize];
    }
    else {
        centreX = x1 + ((x2 - x1) / 2);
        centreY = y1 + ((y2 - y1) / 2);
        numberWidth = (tupletValue < DOUBLE_DIGITS ? SINGLE_NUM : DOUBLE_NUM);
        [DRAWER PSTupletBracket:x1 : y1 : x2 : y2 : pointSize : numberWidth : UP];
        [DRAWER PSDrawTuplet:centreX : centreY : pointSize : tupletValue];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawTupletBelow
{
    float centreX,centreY,numberWidth;
    if (tupletValue == 0) {
        [DRAWER PSMTupletBelow:x1 : y1 : x2 : y2 :pointSize];
    }
    else {
        centreX = x1 + ((x2 - x1) / 2);
        centreY = y1 + ((y2 - y1) / 2);
        numberWidth = (tupletValue < DOUBLE_DIGITS ? SINGLE_NUM : DOUBLE_NUM);
        [DRAWER PSTupletBracket:x1 : y1 : x2 : y2 : pointSize : numberWidth : DOWN];
        [DRAWER PSDrawTuplet:centreX : centreY : pointSize : tupletValue];
    }
}
/*******************************/
- (void)drawEraser
{
    if (routineCode == NW_X) [DRAWER PSErase:x1 :y1 :x2 :y1];
    else if (routineCode == NW_Y) [DRAWER PSErase:x1 : y1 : x1 : y2];
    else if (routineCode == NW_XY) [DRAWER PSErase:x1 :y1 :x2 :y2];
}
/*******************************/
- (void)setLineColor
{
    [[NSColor blackColor] set];
}
/*******************************/
- (void)setFillColor
{
    [[NSColor blackColor] set];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawBrace
{
    [DRAWER setMusicFont:pointSize];
    if (y1 > y2) [DRAWER PSBrace:x1 : y1 : y2 : pointSize];
    else [DRAWER PSBrace:x1 : y2 : y1 : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawBraceEnd
{
    [DRAWER setMusicFont:pointSize];
    if (y1 > y2) [DRAWER PSBraceEnd:x1 : y1 : y2 : pointSize];
    else [DRAWER PSBraceEnd:x1 : y2 : y1 : pointSize];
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
    [DRAWER PSReversePianoBrace:x1 :y1 :x1 :y2 :pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawSystemDivider
{
    [DRAWER PSSystemDivider:x1 : y1 : x2 : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawLine
{
    if (isSelected) [[CONTROLLER selectionColour] set];
    else [self setLineColor];
    if (isDashed) [DRAWER PSSetDotted:pointSize];
    switch(lineType) {
        case NORMAL_LINE:
            [DRAWER drawLineWithWidth:x1 : y1 : x2 : y2 : lineWidth]; break;
        case ARROW:
             [DRAWER PSArrowLine:x1 : y1 : x2 : y2 : pointSize : lineWidth]; break;
        case DOUBLE_ARROW:
              [DRAWER PSDoubleArrowLine:x1 : y1 : x2 : y2 : pointSize : lineWidth]; break;
        case BRACKET_SINGLE:
               [DRAWER PSBracketSingle:x1 : y1 : x2 : y2 : pointSize : lineWidth]; break;
        case BRACKET_ABOVE:
            [DRAWER PSBracketAbove:x1 : y1 : x2 : y2 : pointSize : lineWidth]; break;
        case BRACKET_BELOW:
            [DRAWER PSBracketBelow:x1 : y1 : x2 : y2 : pointSize : lineWidth]; break;
        case TUPLET_ABOVE:
            [DRAWER PSTupletAbove:x1 : y1 : x2 : y2 : pointSize : lineWidth]; break;
        case TUPLET_BELOW:
            [DRAWER PSTupletBelow:x1 : y1 : x2 : y2 : pointSize : lineWidth]; break;
        case GLISS_LINE:
            [DRAWER PSGliss:x1 : y1 : x2 : y2 : pointSize :  [DRAWER musicFont]]; break;
        case PED_DOWN_UP:
            [DRAWER PSPianoDownUp:x1 : y1 : x2 : y2 : pointSize : lineWidth]; break;
        case PED_START:
            [DRAWER PSPianoStart:x1 : y1 : x2 : y2 : pointSize : lineWidth]; break;
        case PED_END:
            [DRAWER PSPianoEnd:x1 : y1 : x2 : y2 : pointSize : lineWidth]; break;
        case FIRST_END:
            [DRAWER PSFirstEnding:x1 : y1 : x2 : pointSize :lineWidth]; break;
        case SECOND_END:
            [DRAWER PSSecondEnding:x1 : y1 : x2 : pointSize : lineWidth]; break;
        case NO_END:
            [DRAWER PSNoEnding:x1 : y1 : x2 : pointSize : lineWidth]; break;
        case BRACKET_SINGLE_UP:
            [DRAWER PSBracketSingleUp:x1 : y1 : x2 : y2 : pointSize : lineWidth]; break;
        case EVAN_ABOVE:
            [DRAWER PSEvanAbove:x1 : y1 : x2 : y2 : pointSize : lineWidth]; break;
        case GLISS_ARROW:
            [DRAWER PSGlissArrow:x1 : y1 : x2 : y2 : pointSize :  [DRAWER musicFont]]; break;
        case EVAN_BELOW:
            [DRAWER PSEvanBelow:x1 : y1 : x2 : y2 : pointSize : lineWidth]; break;
        case OTHER_END:
            [DRAWER PSOtherEnding:x1 : y1 : x2 : pointSize : lineWidth]; break;
    }
    if (isDashed) [DRAWER PSSetSolid:pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)setNumber:(int)theNumber
{
    drawNumber = theNumber;
}
/*******************************/
- (void)setLineWidthNW:(int)lWidth
{
	[self setFillMethod:FRAME_ONLY];
	if (lWidth == 0) {
		[self setLineWidth:1.0];
		isDashed = YES;
	}
	else if (lWidth < 8) [self setLineWidth:(float)lWidth];
	else if (lWidth == 8) {
		[self setLineWidth:1.0];	
		[self setFillMethod:ERASE_ONLY];
	}
	else if (lWidth == 9) {
		[self setLineWidth:1.0];	
		[self setFillMethod:FILL_ONLY];
	}
	else if (lWidth == 10) {
		[self setLineWidth:0.25];	
	}
	else if (lWidth == 12) {
		[self setLineWidth:1.0];
		[self setTheLineType:GLISS_LINE];
		[self setPointSize:24.0];
	}
	else if (lWidth == 13) {
		[self setLineWidth:1.0];
		[self setTheLineType:GLISS_LINE];
		[self setPointSize:36.0];
	}
}

/*******************************/
- (void)setLineWidth:(float)lWidth
{
    lineWidth = lWidth;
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
	steps2 = iRound((y2-[staffAssoc y1]) / ([staffAssoc pointSize]/ 8));
}
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect;
    switch(routineCode) {
		case NW_BRACKETA:
		case NW_BRACKETB:
		case NW_X:
		case NW_Y:
		case NW_XY:
		case NW_DASH:
		case NW_DASHDOT:
		case NW_PIPE:
		case NW_PIPEDOT:
		case NW_BACKSLASH:
        case NW_DRAWLINE:
		case NW_SLASH:
        case NW_DRAWOVAL:
        case NW_DRAWRECT:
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
        case NW_TRILL:
            theRect = NSMakeRect(x1, y1-5.0, (x2-x1)+(pointSize * .5), 10.0); break;
        case NW_OCTA:
        case NW_OCTB:
        case NW_MEREST:
            theRect = NSMakeRect(x1, y1-5.0, x2-x1, 10.0); break;
//        case SYSTEMDIVIDER:
//            theRect = NSMakeRect(x1, y1-12.0, x2-x1, 24.0); break;
        case NW_ARP:
        case NW_BRACE1:
        case NW_CBRACE1:
        case NW_CBRACE2:
        case NW_CBRACE3:
//        case BRACEEND:
//        case CBRACEEND:
            if (y2 > y1)
                theRect = NSMakeRect(x1-5.0, y1-12.0, 10.0, y2-y1 + 24.0);
            else
                theRect = NSMakeRect(x1-5.0, y2-12.0, 10.0, y1-y2 + 24.0);
            break;
        case NW_CRESC:
            if (x2 > x1) {
				if (y2 > y1) theRect = NSMakeRect(x1, y1 - (y2-y1), x2-x1, (y2-y1) * 2);
				else theRect = NSMakeRect(x1, y2, x2-x1, (y1-y2) * 2);
			}
			else {
				if (y2 > y1) theRect = NSMakeRect(x2, y1 - (y2-y1), x1-x2, (y2-y1) * 2);
				else theRect = NSMakeRect(x2, y2, x1-x2, (y1-y2) * 2);
			}
            break;
    }
    return NSInsetRect(theRect, pointSize * -.5, pointSize * -.5);
}

/*******************************/
- (void)adjustToStaff
{
    [self sety1:[staffAssoc y1] + (steps * [staffAssoc staffSpace])];
	[self sety2:[staffAssoc y1] + (steps2 * [staffAssoc staffSpace])];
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
}
/*******************************/
- (void)adjustToSpine
{
    MSpine *spine = [score spineFromMeasure:measureNum];
//    [self setx1:[spine getBeatPos:[self beatPos]] + [staffAssoc x1]];
    [self setx1:[spine getBeatPos:[self beatPos]]];
    [self setX2FromBeatPos];
    [self getExtendedEraseRect];
}
/*******************************/
- (void)setX1FromSpine
{
    float width = x2 - x1;
    MSpine *spine = [score spineFromMeasure:measureNum];
//    [self setx1:[spine getBeatPos:[self beatPos]] + [staffAssoc x1]];
    [self setx1:[spine getBeatPos:[self beatPos]]];
    x2 = x1 + width;
}
/*******************************/
- (void)forceX2
{
    float width = x2 - x1;
    MSpine *spine = [score spineFromMeasure:measureNum];
//    [self setx1:[spine getBeatPos:[self beatPos]] + [staffAssoc x1]];
    [self setx1:[spine getBeatPos:[self beatPos]]];
    x2 = x1 + width;
    [self setBeatPosFromX2];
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
//	[self setx2:[spine2 getBeatPos:[self beatPos2]] + [staffAssoc x1]];
	[self setx2:[spine2 getBeatPos:[self beatPos2]]];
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
- (void)calcOffsets
{
	int gNum1;
	gNum1 = [staffAssoc gStaffNum];
    [score checkInSameMeasure:self];
    beatPos = [score getBeatPosFromX:x1 inMeasure:measureNum];
	[self setStaffAssoc:[score closestStaff:y1]];
    [self countSteps];
	[self calcOffsets2];
}
/*******************************/
- (void)calcOffsets2
{
    measureNum2 = [score findMeasureFromCoords:x2 :y2];
    beatPos2 = [score getBeatPosFromX:x2 inMeasure:measureNum2];
    [self countSteps2];
//    if (routineCode == MREST) [self countMeasures];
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
	y2 = (theSteps * [staffAssoc staffSpace]) + [staffAssoc y1];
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
    if (routineCode == NW_ARP || routineCode == NW_BRACE1 ||
        routineCode == NW_CBRACE1 || routineCode == NW_CBRACE2 ||
        routineCode == NW_CBRACE3 || routineCode == NW_PIPE ||
		routineCode == NW_PIPEDOT) {
        if (![self gotSecondCP]) x2 = xPos;
    }
    else {
		if (routineCode != NW_CRESC && routineCode != NW_DRAWLINE &&
			routineCode != NW_BACKSLASH && routineCode != NW_SLASH) {
			if (x1 > x2 && x2 != 0.0) [self swapX];
		}
    }
}
/*******************************/
- (void)setx2:(float)xPos
{
    x2 = xPos;
	if (routineCode == NW_ARP || routineCode == NW_BRACE1 ||
        routineCode == NW_CBRACE1 || routineCode == NW_CBRACE2 ||
        routineCode == NW_CBRACE3 || routineCode == NW_PIPE ||
		routineCode == NW_PIPEDOT) {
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
    if (routineCode == NW_TRILL || routineCode == NW_MEREST ||
        routineCode == NW_OCTA || routineCode == NW_OCTB ||
        routineCode == NW_DASH || routineCode == NW_DASHDOT) {
        y1 = y2 = yPos;
    }
    else if (routineCode == NW_CRESC) {
        y1 = yPos;
        if (![self gotSecondCP]) y2 = y2 + dif;
    }
    else y1 = yPos;
}
/*******************************/
- (void)sety2:(float)yPos
{
//    if (routineCode == NW_TRILL || routineCode == NW_MEREST ||
//        routineCode == NW_OCTA || routineCode == NW_OCTB ||
//        routineCode == NW_DASH || routineCode == NW_DASHDOT) {
//        if (![self gotFirstCP]) y1 = y2 = yPos;
//    }
//    else 
	y2 = yPos;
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
    char gString[128];
    float sTempo = ([[score controller] useScoreTempo] ?
                    [score scoreTempo] : SECONDS);
    float dBeat = [[[score controller] editor] calcDeltaBeat:self];
    float fSec = (dBeat * (SECONDS / sTempo));
    int mSec = (int)(fSec * MSEC);
    BOOL mSecTime = [[[score controller] qlistTimeOutlet] selectedTag];
    guidoString[0] = 0;
    switch (routineCode) {
        case LINE:
            if (mSecTime) sprintf((char *)gString, "\"#X\", \"insert\", \"graphic\", 0, %d, \";\", \";\"", mSec);
            else sprintf((char *)gString, "\"#X\", \"insert\", \"graphic\", 0, %f, \";\", \";\"", fSec);
            break;
        case OVAL:
            if (mSecTime) sprintf((char *)gString, "\"#X\", \"insert\", \"graphic\", 1, %d, \";\", \";\"", mSec);
            else sprintf((char *)gString, "\"#X\", \"insert\", \"graphic\", 1, %f, \";\", \";\"", fSec);
            break;
        case RECTANGLE:
            if (mSecTime) sprintf((char *)gString, "\"#X\", \"insert\", \"graphic\", 2, %d, \";\", \";\"", mSec);
            else sprintf((char *)gString, "\"#X\", \"insert\", \"graphic\", 2, %f, \";\", \";\"", fSec);
            break;
        case NW_CRESC:
            if (x2 > x1) {
                if (mSecTime) sprintf((char *)gString, "\"#X\", \"insert\", \"cresc\", %d, \";\", \";\"", mSec);
                else sprintf((char *)gString, "\"#X\", \"insert\", \"cresc\",  %f, \";\", \";\"", fSec);
            }
            break;
        case TRILL:
            if (mSecTime) sprintf((char *)gString, "\"#X\", \"insert\", \"longsymbol\", 0, %d, \";\", \";\"", mSec);
            else sprintf((char *)gString, "\"#X\", \"insert\", \"longsymbol\", 0, %f, \";\", \";\"", fSec);
            break;
        case OCTAVA:
            if (mSecTime) sprintf((char *)gString, "\"#X\", \"insert\", \"longsymbol\", 1, %d, \";\", \";\"", mSec);
            else sprintf((char *)gString, "\"#X\", \"insert\", \"longsymbol\", 1, %f, \";\", \";\"", fSec);
            break;
        case OCTAVAB:
            if (mSecTime) sprintf((char *)gString, "\"#X\", \"insert\", \"longsymbol\", 2, %d, \";\", \";\"", mSec);
            else sprintf((char *)gString, "\"#X\", \"insert\", \"longsymbol\", 2, %f, \";\", \";\"", fSec);
            break;
        case MREST:
        case MRESTFIXED:
            if (mSecTime) sprintf((char *)gString, "\"#X\", \"insert\", \"longsymbol\", 3, %d, \";\", \";\"", mSec);
            else sprintf((char *)gString, "\"#X\", \"insert\", \"longsymbol\", 3, %f, \";\", \";\"", fSec);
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
        case LINE: writeNWLine(x1Pos,y1Pos,x2Pos,y2Pos,(short)(int)lineWidth, outStream);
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
        case MREST: writeNWMeasuresRest(x1Pos,y1Pos,x2Pos,(short)drawNumber, outStream); break;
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
		[aCoder encodeFloat:beatPos2 forKey:@"beatPos2"];
		[aCoder encodeFloat:deltaBeat2 forKey:@"deltaBeat2"];
		[aCoder encodeInt:fillMethod forKey:@"fillMethod"];
		[aCoder encodeInt:measureNum2 forKey:@"measureNum2"];
		[aCoder encodeInt:steps2 forKey:@"steps2"];
		[aCoder encodeInt:drawNumber forKey:@"drawNumber"];
		[aCoder encodeInt:lineType forKey:@"lineType"];
		[aCoder encodeBool:isDashed forKey:@"isDashed"];
		[aCoder encodeInt:tupletValue forKey:@"tupletValue"];
		if (activity == COPYING || activity == EXTRACTING) {
			[aCoder encodeFloat:savedWidth forKey:@"savedWidth"];
		}
	}
	else {
	   [aCoder encodeValuesOfObjCTypes:"fffiiiiici", &lineWidth,
			&beatPos2, &deltaBeat2, &fillMethod, &measureNum2, &steps2, &drawNumber, &lineType, &isDashed, &tupletValue];
		if (activity == COPYING || activity == EXTRACTING) {
			[aCoder encodeValueOfObjCType:"f" at:&savedWidth];
		}
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
    int activity = [CONTROLLER activity];
	if ([CONTROLLER importFromIPad] == YES) {
		lineWidth = [aDecoder decodeFloatForKey:@"lineWidth"];
		beatPos2 = [aDecoder decodeFloatForKey:@"beatPos2"];
		deltaBeat2 = [aDecoder decodeFloatForKey:@"deltaBeat2"];
		fillMethod = [aDecoder decodeIntForKey:@"fillMethod"];
		measureNum2 = [aDecoder decodeIntForKey:@"measureNum2"];
		steps2 = [aDecoder decodeIntForKey:@"steps2"];
		drawNumber = [aDecoder decodeIntForKey:@"drawNumber"];
		lineType = [aDecoder decodeIntForKey:@"lineType"];
		isDashed = [aDecoder decodeBoolForKey:@"isDashed"];
		tupletValue = [aDecoder decodeIntForKey:@"tupletValue"];
		if (activity == PASTING || activity == EXACT_PASTING) {
			savedWidth = [aDecoder decodeFloatForKey:@"savedWidth"];
		}
	}
	else {
		[aDecoder decodeValuesOfObjCTypes:"fffiiiiici", &lineWidth,
				&beatPos2, &deltaBeat2, &fillMethod, &measureNum2, &steps2, &drawNumber, &lineType, &isDashed,&tupletValue];
		if (activity == PASTING || activity == EXACT_PASTING) {
			[aDecoder decodeValueOfObjCType:"f" at:&savedWidth];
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
    [(NWNoteWriterGraphics *)newObj setNumber:drawNumber];
    [(NWNoteWriterGraphics *)newObj setLineWidth:lineWidth];
    [newObj setSavedWidth:savedWidth];
	[newObj setFillMethod:fillMethod];
	[newObj setIsDashed:isDashed];
	[newObj setTupletValue:tupletValue];
}
/*******************************/
- (void)setIsDashed:(BOOL)yOrN { isDashed = yOrN; }
/*******************************/
- (void)setSteps2:(int)s2 { steps2 = s2; }
/*******************************/
- (void)setSavedWidth:(float)sw { savedWidth = sw; }
/*******************************/

- (id)copyWithZone:(NSZone *)zone
{
    NWNoteWriterGraphics *newObj = [[NWNoteWriterGraphics allocWithZone:zone] init];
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
            sprintf((char *)guidoString,"\\crescBegin ");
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
        if (x2 > x1) sprintf((char *)guidoString,"\\crescBegin ");
        else sprintf((char *)guidoString,"\\dimEnd ");
        [stream appendFormat:@"%s", (char *)guidoString];
    }
}
/*******************************/
- (void)buildGuidoEnd:(NSMutableString * )stream :(int)tagCounter
{
    if (routineCode == CRESC) {
        if (x2 > x1) sprintf((char *)guidoString,"\\crescEnd ");
        else sprintf((char *)guidoString,"\\dimBegin ");
        [stream appendFormat:@"%s", (char *)guidoString];
    }
}
/*******************************/
/*******************************/
/*******************************/
/*******************************/
- (void)drawCrescendo
{
    [DRAWER PSDrawCresc:x1 :y1 :x2 :y2 :pointSize];
}	
/***************************/
- (void)afterUndo
{
//	[self  SecondSystem];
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
