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
#import "NWSlur5.h"
extern char guidoString[];
extern int drawingPage;
/*******************************/
/*******************************/
#define MAX_SLUR (pointSize / 1.5)
#define MIN_SLUR (pointSize / 8)
#define SLUR_DIV 5
#define DRAWSLURWIDTH 4.0
#define DRAWSLURHWIDTH 2.0

/*******************************/

@implementation NWSlur5 : NWSlur

//static void calcExtraPoint(float x1p, float y1p, float x2p, float y2p, float x3p, float y3p, float *x4p, float *y4p, float *x5p, float *y5p);

/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
        numCP = 5;
        eX1 = eX2 = eY1 = eY2 = 0.0;
    }
	return self;
}
/*******************************/
- (void)setDrawing:(BOOL)yesOrNo { drawing = yesOrNo; }

/*******************************/
- (void)drawImage
{
    float thickness;
	float curve;
    if (NSIntersectsRect(imageBounds,updateRect)) {
        [self setColor];
		if (drawing) {
            [DRAWER PSFrameOval:x1 - DRAWSLURHWIDTH :y1 - DRAWSLURHWIDTH :DRAWSLURWIDTH :DRAWSLURWIDTH :pointSize / 24.0];
            [DRAWER PSFrameOval:x2 - DRAWSLURHWIDTH :y2 - DRAWSLURHWIDTH :DRAWSLURWIDTH :DRAWSLURWIDTH :pointSize / 24.0];
             [DRAWER drawLineWithWidth:x1 :y1 :x2 :y2 :pointSize / 24.0];
            if (x3 > x2) {
                [DRAWER PSFrameOval:x3 - DRAWSLURHWIDTH :y3 - DRAWSLURHWIDTH :DRAWSLURWIDTH :DRAWSLURWIDTH :pointSize / 24.0];
                [DRAWER drawLineWithWidth:x2 :y2 :x3 :y3 :pointSize / 24.0 ];
            }
            if (eX1 > x3) {
                [DRAWER PSFrameOval:eX1 - DRAWSLURHWIDTH :eY1 - DRAWSLURHWIDTH :DRAWSLURWIDTH :DRAWSLURWIDTH :pointSize / 24.0];
                [DRAWER drawLineWithWidth:x3 :y3 :eX1 :eY1 :pointSize / 24.0 ];
            }
            if (eX2  > eX1) {
                [DRAWER PSFrameOval:eX2 - DRAWSLURHWIDTH :eY2 - DRAWSLURHWIDTH :DRAWSLURWIDTH :DRAWSLURWIDTH :pointSize / 24.0];
                [DRAWER drawLineWithWidth:eX1 :eY1 :eX2 :eY2 :pointSize / 24.0 ];
            }
        }
		else {
			thickness = pointSize * [NSApp slurThickness];
			curve = [PREFERENCES getSlurCurve];
			
            if (dashLineType) {
                if (eX2 != eX1) {
                    [DRAWER PSSetDotted:pointSize];
                    [DRAWER PSNewCurve5:x1 :y1 :x2 :y2 :x3 :y3 :eX1 :eY1 :eX2 :eY2 :pointSize/24.0 :curve];
                    [DRAWER PSSetSolid:pointSize];
                }
            }
            else {
                [DRAWER PSNewSlur5:x1 :y1 :x2 :y2 :x3 :y3 :eX1 :eY1 :eX2 :eY2 :pointSize :thickness];
            }
			[self drawCP];
		}
	}
}
/*******************************/
- (void)setEx1:(float)x4Pos { eX1 = x4Pos; }
- (void)setEy1:(float)y4Pos { eY1 = y4Pos; }
- (void)setEx2:(float)x5Pos { eX2 = x5Pos; }
- (void)setEy2:(float)y5Pos { eY2 = y5Pos; }
- (float)eX1 { return eX1; }
- (float)eY1 { return eY1; }
- (float)eX2 { return eX2; }
- (float)eY2 { return eY2; }
- (void)setBeatPosE1:(float)bPos4 { beatPosE1 = bPos4; }
- (void)setBeatPosE2:(float)bPos5 { beatPosE2 = bPos5; }
- (float)beatPosE1 { return beatPosE1; }
- (float)beatPosE2 { return beatPosE2; }
- (void)setMeasureNumE1:(int)mNum4 { measureNumE1 = mNum4; }
- (void)setMeasureNumE2:(int)mNum5 { measureNumE2 = mNum5; }
- (int)measureNumE1 { return measureNumE1; }
- (int)measureNumE2 { return measureNumE2; }
- (void)setDeltaBeatE1:(float)dBeat { deltaBeatE1 = dBeat; }
- (void)setDeltaBeatE2:(float)dBeat { deltaBeatE2 = dBeat; }
- (float)getDeltaBeatE1 { return deltaBeatE1; }
- (float)getDeltaBeatE2 { return deltaBeatE2; }
- (void)setStepsE1:(int)s4 { stepsE1 = s4; }
- (void)setStepsE2:(int)s5 { stepsE2 = s5; }
/*******************************/
- (void)countSteps
{
	float baseLine =  [staffAssoc y1];
	float spaceHeight = [staffAssoc pointSize]/ 8;
	steps = iRound((y1-baseLine) / spaceHeight);
}
/*******************************/
- (void)countSteps2
{
	float baseLine =  [staffAssoc y1];
	float spaceHeight = [staffAssoc pointSize]/ 8;
	steps2 = iRound((y2-baseLine) / spaceHeight);
}
/*******************************/
- (void)countSteps3
{
	float baseLine =  [staffAssoc y1];
	float spaceHeight = [staffAssoc pointSize]/ 8;
	steps3 = iRound((y3-baseLine) / spaceHeight);
}
/*******************************/
- (void)countStepsE1
{
	float baseLine =  [staffAssoc y1];
	float spaceHeight = [staffAssoc pointSize]/ 8;
	stepsE1 = iRound((eY1-baseLine) / spaceHeight);
}
/*******************************/
- (void)countStepsE2
{
	float baseLine =  [staffAssoc y1];
	float spaceHeight = [staffAssoc pointSize]/ 8;
	stepsE2 = iRound((eY2-baseLine) / spaceHeight);
}
/*******************************/
/*******************************/
/*******************************/
- (void)clearCP
{
	NSRect cpRect;
	cpRect = NSMakeRect(x1-CONTROLPOINT_HALFWIDTH, y1-CONTROLPOINT_HALFWIDTH, CONTROLPOINT_WIDTH, CONTROLPOINT_WIDTH);
	NSEraseRect(cpRect);
	cpRect = NSMakeRect(x2-CONTROLPOINT_HALFWIDTH, y2-CONTROLPOINT_HALFWIDTH, CONTROLPOINT_WIDTH, CONTROLPOINT_WIDTH);
	NSEraseRect(cpRect);
	cpRect = NSMakeRect(x3-CONTROLPOINT_HALFWIDTH, y3-CONTROLPOINT_HALFWIDTH, CONTROLPOINT_WIDTH, CONTROLPOINT_WIDTH);
	NSEraseRect(cpRect);
	cpRect = NSMakeRect(eX1-CONTROLPOINT_HALFWIDTH, eY1-CONTROLPOINT_HALFWIDTH, CONTROLPOINT_WIDTH, CONTROLPOINT_WIDTH);
	NSEraseRect(cpRect);
	cpRect = NSMakeRect(eX2-CONTROLPOINT_HALFWIDTH, eY2-CONTROLPOINT_HALFWIDTH, CONTROLPOINT_WIDTH, CONTROLPOINT_WIDTH);
	NSEraseRect(cpRect);
}
/*******************************/
- (void)shiftToNewPoint:(NSPoint)pos
{
	float deltaX1 = x2 - x1;
	float deltaX2 = x3 - x1;
	float deltaX3 = eX1 - x1;
	float deltaX4 = eX2 - x1;
	float deltaY1 = y2 - y1;
	float deltaY2 = y3 - y1;
	float deltaY3 = eY1 - y1;
	float deltaY4 = eY2 - y1;
	x1 = pos.x;
	x2 = x1 + deltaX1;
	x3 = x1 + deltaX2;
	eX1 = x1 + deltaX3;
	eX2 = x1 + deltaX4;
	y1 = pos.y;
	y2 = y1 + deltaY1;
	y3 = y1 + deltaY2;
	eY1 = y1 + deltaY3;
	eY2 = y1 + deltaY4;
}
/*******************************/
- (void)adjustToStaff
{
	float delta1, delta2, delta3, delta4;
	delta1 = y2 - y1;
	delta2 = y3 - y1;
	delta3 = eY1 - y1;
	delta4 = eY2 - y1;
	[self sety1:[staffAssoc y1] + (steps * [staffAssoc staffSpace])];
	[self sety2: [staffAssoc y1] + (steps2 * [staffAssoc staffSpace])];
	[self sety3: [staffAssoc y1] + (steps3 * [staffAssoc staffSpace])];
	[self setEy1: [staffAssoc y1] + (stepsE1 * [staffAssoc staffSpace])];
	[self setEy2: [staffAssoc y1] + (stepsE2 * [staffAssoc staffSpace])];
	
	
    //	[self sety2:y1 + delta1];
    //	[self sety3:y1 + delta2];
    //	[self setEy1:y1 + delta3];
    //	[self setEy2:y1 + delta4];
	[self getExtendedEraseRect];
}
/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
    [self setx1: pos.x];
	[self sety1: pos.y];
}

/*******************************/
- (void)adjustToNewPoint2:(NSPoint)pos
{
    [self setx2: pos.x];
	[self sety2: pos.y];
}
/*******************************/
- (void)adjustToNewPoint3:(NSPoint)pos
{
    [self setx3: pos.x];
	[self sety3: pos.y];
}
/*******************************/
- (void)adjustToNewPointE1:(NSPoint)pos
{
	[self setEx1: pos.x];
	[self setEy1: pos.y];
}
/*******************************/
- (void)adjustToNewPointE2:(NSPoint)pos
{
	[self setEx2: pos.x];
	[self setEy2: pos.y];
}
/*******************************/
- (void)adjustToSpine
{
	MSpine *spine = [score spineFromMeasure:measureNum];
	MSpine *spine2 = [score spineFromMeasure:measureNum2];
	MSpine *spine3 = [score spineFromMeasure:measureNum3];
	MSpine *spine4 = [score spineFromMeasure:measureNumE1];
	MSpine *spine5 = [score spineFromMeasure:measureNumE2];
	[self setx1:[spine getBeatPos:[self beatPos]] + [staffAssoc x1]];
	[self setx2:[spine2 getBeatPos:[self beatPos2]] + [staffAssoc x1]];
	[self setx3:[spine3 getBeatPos:[self beatPos3]] + [staffAssoc x1]];
	[self setEx1:[spine4 getBeatPos:[self beatPosE1]] + [staffAssoc x1]];
	[self setEx2:[spine5 getBeatPos:[self beatPosE2]] + [staffAssoc x1]];
	[score checkThirdPoint:self];
	[score checkFourthPoint:self];
	[score checkFifthPoint:self];
	[self getExtendedEraseRect];
}
/*******************************/
- (void)setEX1FromBeatPos
{
	MSpine *spine4 = [score spineFromMeasure:measureNumE1];
	[self setEx1:[spine4 getBeatPos:[self beatPosE1]] + [staffAssoc x1]];
	[score checkFourthPoint:self];
}
/*******************************/
- (void)setEX2FromBeatPos
{
	MSpine *spine5 = [score spineFromMeasure:measureNumE2];
	[self setEx2:[spine5 getBeatPos:[self beatPosE2]] + [staffAssoc x1]];
	[score checkFifthPoint:self];
}
/*******************************/
- (void)calcOffsetsE1
{
	measureNumE1 = [score findMeasureFromCoords:eX1 :eY1];
	beatPosE1 = [score getBeatPosFromX:eX1 inMeasure:measureNumE1];
	[self countStepsE1];
}
/*******************************/
- (void)calcOffsetsE2
{
	measureNumE2 = [score findMeasureFromCoords:eX2 :eY2];
	beatPosE2 = [score getBeatPosFromX:eX2 inMeasure:measureNumE2];
	[self countStepsE2];
}
/*******************************/
- (void)calcOffsets2
{
	measureNum2 = [score findMeasureFromCoords:x2 :y2];
	beatPos2 = [score getBeatPosFromX:x2 inMeasure:measureNum2];
	[self countSteps2];
}
/*******************************/
- (void)calcOffsets3
{
	measureNum3 = [score findMeasureFromCoords:x3 :y3];
	beatPos3 = [score getBeatPosFromX:x3 inMeasure:measureNum3];
	[self countSteps3];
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
	[self calcOffsets2];
	[self calcOffsets3];
	[self calcOffsetsE1];
	[self calcOffsetsE2];
}
/*******************************/
- (void)transposeSteps:(int)newSteps
{
	steps += newSteps;
	steps2 += newSteps;
	steps3 += newSteps;
	stepsE1 += newSteps;
	stepsE2 += newSteps;
	[self setY1FromSteps:steps];
	[self setY2FromSteps:steps2];
	[self setY3FromSteps:steps3];
	[self setEY1FromSteps:stepsE1];
	[self setEY2FromSteps:stepsE2];
}
/*******************************/
- (void)setEY1FromSteps:(int)theSteps
{
	eY1 = (theSteps * [staffAssoc staffSpace]) + [staffAssoc y1];
}
/*******************************/
- (void)setEY2FromSteps:(int)theSteps
{
	eY2 = (theSteps * [staffAssoc staffSpace]) + [staffAssoc y1];
}
/*******************************/
- (NSRect)getControlRectE1
{
	NSRect theRect = NSMakeRect(eX1-CP_WIDTH, eY1-CP_HEIGHT, CP_WIDTH * 2.0, CP_HEIGHT * 2.0);
	return theRect;
}
/*******************************/
- (NSRect)getControlRectE2
{
	NSRect theRect = NSMakeRect(eX2-CP_WIDTH, eY2-CP_HEIGHT, CP_WIDTH * 2.0, CP_HEIGHT * 2.0);
	return theRect;
}
/*******************************/
- (float)endBeatPos
{
	return beatPosE2;
}
/*******************************/
/*******************************/
- (id)checkCPAgainstPt:(NSPoint)checkPoint
{
    NSRect cPRect;
    selectedCP = SELECT_NONE;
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
	if ([score measure:measureNum3 isOnPage:drawingPage]) {
        cPRect = [self getControlRect3];
		if (NSPointInRect(checkPoint , cPRect))	{
			selectedCP = SELECT_THIRD;
			return self;
		}
	}
	if ([score measure:measureNumE1 isOnPage:drawingPage]) {
        cPRect = [self getControlRectE1];
		if (NSPointInRect(checkPoint , cPRect))	{
			selectedCP = SELECT_FOURTH;
			return self;
		}
	}
	if ([score measure:measureNumE2 isOnPage:drawingPage]) {
        cPRect = [self getControlRectE2];
		if (NSPointInRect(checkPoint , cPRect))	{
			selectedCP = SELECT_FIFTH;
			return self;
		}
	}
    return nil;
}
/*******************************/
- (id)checkCPAgainstNextRect:(NSRect)checkRect;
{
    NSRect cPRect;
	if ([score measure:measureNum isOnPage:drawingPage]) {
		cPRect = [self getControlRect1];
		if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect))) selectedCP = SELECT_FIRST;
	}
	if ([score measure:measureNum2 isOnPage:drawingPage]) {
		cPRect = [self getControlRect2];
		if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect))) selectedCP += SELECT_SECOND;
	}
	if ([score measure:measureNum3 isOnPage:drawingPage]) {
		cPRect = [self getControlRect3];
		if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect))) selectedCP += SELECT_THIRD;
	}
	if ([score measure:measureNumE1 isOnPage:drawingPage]) {
		cPRect = [self getControlRectE1];
		if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect))) selectedCP += SELECT_FOURTH;
	}
	if ([score measure:measureNumE2 isOnPage:drawingPage]) {
		cPRect = [self getControlRectE2];
		if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect))) selectedCP += SELECT_FIFTH;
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
 	if ([score measure:measureNum3 isOnPage:drawingPage]) {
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
 	if ([score measure:measureNumE1 isOnPage:drawingPage]) {
        checkRects = rectList;
        cPRect = [self getControlRectE1];
        for (i = 0; i < count; i++) {
            cRect = NSMakeRect(checkRects->origin.x, checkRects->origin.y, checkRects->size.width, checkRects->size.height);
            if (!NSIsEmptyRect(NSIntersectionRect(cRect, cPRect))) {
                selectedCP += SELECT_FOURTH; break;
            }
            checkRects++;
        }
    }
 	if ([score measure:measureNumE2 isOnPage:drawingPage]) {
        checkRects = rectList;
        cPRect = [self getControlRectE2];
        for (i = 0; i < count; i++) {
            cRect = NSMakeRect(checkRects->origin.x, checkRects->origin.y, checkRects->size.width, checkRects->size.height);
            if (!NSIsEmptyRect(NSIntersectionRect(cRect, cPRect))) {
                selectedCP += SELECT_FIFTH; break;
            }
            checkRects++;
        }
    }
	if (selectedCP) return self;
    else return nil;
}
/*******************************/
/*******************************/
static float getSmallest5(float v1, float v2, float v3, float v4, float v5)
{
	float small = v1;
	if (v2 < small) small = v2;
	if (v3 < small) small = v3;
	if (v4 < small) small = v4;
	if (v5 < small) small = v5;
	return small;
}

/*******************************/
static float getLargest5(float v1, float v2, float v3, float v4, float v5)
{
	float large = v1;
	if (v2 > large) large = v2;
	if (v3 > large) large = v3;
	if (v4 > large) large = v4;
	if (v5 > large) large = v5;
	return large;
}
/*******************************/
- (NSRect)getEraseRect
{
	NSRect theRect;
	float lowest, highest, left, right;
	lowest = getSmallest5(y1,y2,y3,eY1,eY2);
	highest = getLargest5(y1,y2,y3,eY1,eY2);
	left = getSmallest5(x1,x2,x3,eX1, eX2);
	right = getLargest5(x1,x2,x3,eX1, eX2);
	theRect = NSMakeRect(left, lowest-pointSize*.5,  right-left, (highest-lowest) + pointSize);
	return NSInsetRect(theRect, pointSize*-.5, pointSize*-.5);
}
/*******************************/
- (void)autoSecondCP
{
    float height = (x3 - x1 / SLUR_DIV);
	if (height < MIN_SLUR) height = MIN_SLUR;
	if (height > MAX_SLUR) height = MAX_SLUR;
	[self setx2:((x3 - x1) / 2) + x1];
    float delta1 = y2 - y1;
	[self sety2:y1 + delta1];
	[self adjustToStaff];
    
}
/*******************************/
- (void)autoFourthCP
{
    float height = (eX2 - x3 / SLUR_DIV);
	if (height < MIN_SLUR) height = MIN_SLUR;
	if (height > MAX_SLUR) height = MAX_SLUR;
	[self setEx1:((eX2 - x3) / 2) + x3];
	[self adjustToStaff];
}
/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	[super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {
		[aCoder encodeFloat:eX1 forKey:@"eX1"];
		[aCoder encodeFloat:eY1 forKey:@"eY1"];
		[aCoder encodeFloat:beatPosE1 forKey:@"beatPosE1"];
		[aCoder encodeFloat:deltaBeatE1 forKey:@"deltaBeatE1"];
		[aCoder encodeInt:measureNumE1 forKey:@"measureNumE1"];
		[aCoder encodeInt:stepsE1 forKey:@"stepsE1"];
		[aCoder encodeFloat:eX2 forKey:@"eX2"];
		[aCoder encodeFloat:eY2 forKey:@"eY2"];
		[aCoder encodeFloat:beatPosE2 forKey:@"beatPosE2"];
		[aCoder encodeFloat:deltaBeatE2 forKey:@"deltaBeatE2"];
		[aCoder encodeInt:measureNumE2 forKey:@"measureNumE2"];
		[aCoder encodeInt:stepsE2 forKey:@"stepsE2"];
	}
	else {
		[aCoder encodeValuesOfObjCTypes:"ffffii", &eX1, &eY1, &beatPosE1, &deltaBeatE1, &measureNumE1, &stepsE1];
		[aCoder encodeValuesOfObjCTypes:"ffffii", &eX2, &eY2, &beatPosE2, &deltaBeatE2, &measureNumE2, &stepsE2];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
	self = [super initWithCoder:aDecoder];
	if ([CONTROLLER importFromIPad] == YES) {
		eX1 = [aDecoder decodeFloatForKey:@"eX1"];    // WAS IOS_MULT
		eY1 = [aDecoder decodeFloatForKey:@"eY1"];    // WAS IOS_MULT
		beatPosE1 = [aDecoder decodeFloatForKey:@"beatPosE1"];
		deltaBeatE1 = [aDecoder decodeFloatForKey:@"deltaBeatE1"];
		measureNumE1 = [aDecoder decodeIntForKey:@"measureNumE1"];
		stepsE1 = [aDecoder decodeIntForKey:@"stepsE1"];
		eX2 = [aDecoder decodeFloatForKey:@"eX2"];    // WAS IOS_MULT
		eY2 = [aDecoder decodeFloatForKey:@"eY2"];    // WAS IOS_MULT
		beatPosE2 = [aDecoder decodeFloatForKey:@"beatPosE2"];
		deltaBeatE2 = [aDecoder decodeFloatForKey:@"deltaBeatE2"];
		measureNumE2 = [aDecoder decodeIntForKey:@"measureNumE2"];
		stepsE2 = [aDecoder decodeIntForKey:@"stepsE2"];
	}
	else {
		[aDecoder decodeValuesOfObjCTypes:"ffffii", &eX1, &eY1, &beatPosE1, &deltaBeatE1, &measureNumE1, &stepsE1];
		[aDecoder decodeValuesOfObjCTypes:"ffffii", &eX2, &eY2, &beatPosE2, &deltaBeatE2, &measureNumE2, &stepsE2];
	}
	return self;
}
- (int)stepsE1 { return stepsE1; }
- (int)stepsE2 { return stepsE2; }
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
    [newObj setBeatPosE1:beatPosE1];
    [newObj setMeasureNumE1:measureNumE1];
    [newObj setStepsE1:stepsE1];
    [newObj setDeltaBeatE1:deltaBeatE1];
    [newObj setEx1:eX1];
    [newObj setEy1:eY1];
    [newObj setBeatPosE2:beatPosE2];
    [newObj setMeasureNumE2:measureNumE2];
    [newObj setStepsE2:stepsE2];
    [newObj setDeltaBeatE2:deltaBeatE2];
    [newObj setEy2:eX2];
    [newObj setEy2:eX2];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWSlur5 *newObj = [[NWSlur5 allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWSlur\n");
#endif
}
/*******************************/
@end
