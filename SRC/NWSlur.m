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

/*******************************/
#define MAX_SLUR (pointSize / 1.5)
#define MIN_SLUR (pointSize / 8)
#define SLUR_DIV 5
/*******************************/

@implementation NWSlur : NWGraphics

//void calcExtraPoint(float x1p, float y1p, float x2p, float y2p, float x3p, float y3p,
//						   float *newX4, float *newY4, float *newX5, float *newY5, float curve);

/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
        numCP = 5;
        x4 = y4 = x5 = y5 = 0.0;
    }
	return self;
}
/*******************************/
- (void)drawImage
{
    float thickness;
	float curve;
	if ([self isNewSlur] && !drawing) {
		[self calcExtraPointsOnNew];
		[self realignMidPoint];
	}
    if (NSIntersectsRect(imageBounds,updateRect)) {
		BOOL isPrinting = (![NSGraphicsContext currentContextDrawingToScreen] ? YES : NO);
        [self setColor];
        thickness = pointSize * [NSApp slurThickness];
		curve = [PREFERENCES getSlurCurve];
		if (dashLineType) {
			if (x3 != x1) {
				NSPoint cp4 = NSMakePoint(x4, y4);
				NSPoint cp5 = NSMakePoint(x5, y5);
                [DRAWER PSSetDotted:pointSize];
                [DRAWER PSNewCurve5Point:x1 :y1 :x2 :y2 :x3 :y3 :cp4 :cp5 :pointSize/24.0 :curve];
                [DRAWER PSSetSolid:pointSize];
			}
		}
		else {
			NSPoint cp4 = NSMakePoint(x4, y4);
			NSPoint cp5 = NSMakePoint(x5, y5);
            if (!drawing) [DRAWER PSNewSlur5Point:x1 :y1 :x2 :y2 :x3 :y3 :cp4 :cp5 :pointSize :thickness];
            else [DRAWER PSNewSlurCurve:x1 :y1 :x2 :y2 :x3 :y3 :pointSize :thickness :curve];
		}
		if (!drawing && !isPrinting && [score whatFlag] == SELECT) [self drawOutline];
        [self drawCP];
    }
}

/*******************************/
- (void)setMeasureNum3:(int)mNum3
{
	measureNum3 = mNum3;
}
/*******************************/
- (void)setx3:(float)x3Pos
{
	x3 = x3Pos;
}
/*******************************/
- (void)sety3:(float)y3Pos
{
	y3 = y3Pos;
}
/*******************************/
- (void)setx2:(float)x2Pos
{
	x2 = x2Pos;
}
/*******************************/
- (void)sety2:(float)y2Pos
{
	y2 = y2Pos;
}
/*******************************/
- (void)setx1:(float)x1Pos
{
	x1 = x1Pos;
}
/*******************************/
- (void)sety1:(float)y1Pos
{
	y1 = y1Pos;
}
/*******************************/
- (float)x3
{
	return x3;
}
/*******************************/
- (float)y3
{
	return y3;
}
/*******************************/
- (void)setBeatPos3:(float)bPos3
{
	beatPos3 = bPos3;
}
/*******************************/
- (float)beatPos3
{
	return beatPos3;
}
/*******************************/
- (int)measureNum3
{
	return measureNum3;
}
/*******************************/
- (void)countSteps3
{
	float baseLine =  [staffAssoc y1];
	float spaceHeight = [staffAssoc pointSize]/ 8;
	steps3 = iRound((y3-baseLine) / spaceHeight);
}
/*******************************/
- (void)setDeltaBeat3:(float)dBeat
{
	deltaBeat3 = dBeat;
}
/*******************************/
- (float)getDeltaBeat3
{
	return deltaBeat3;
}

/*******************************/
/*******************************/
- (void)shiftToNewPoint:(NSPoint)pos
{
	float deltaX1 = x2 - x1;
	float deltaX2 = x3 - x1;
	float deltaY1 = y2 - y1;
	float deltaY2 = y3 - y1;
    float deltaX3 = x4 - x1;
    float deltaY3 = y4 - y1;
    float deltaX4 = x5 - x1;
    float deltaY4 = y5 - y1;
	x1 = pos.x;
	x2 = x1 + deltaX1;
	x3 = x1 + deltaX2;
	x4 = x1 + deltaX3;
	x5 = x1 + deltaX4;
	y1 = pos.y;
	y2 = y1 + deltaY1;
	y3 = y1 + deltaY2;
	y4 = y1 + deltaY3;
	y5 = y1 + deltaY4;
}
/*******************************/
- (void)adjustToStaff
{
	float delta1, delta2, delta3, delta4;
	delta1 = y2 - y1;
	delta2 = y3 - y1;
	delta3 = y4 - y1;
	delta4 = y5 - y1;
	
	[self sety1:[staffAssoc y1] + (steps * [staffAssoc staffSpace])];
	[self sety2:[staffAssoc y1] + (steps2 * [staffAssoc staffSpace])];
	[self sety3:[staffAssoc y1] + (steps3 * [staffAssoc staffSpace])];
	[self sety4:[staffAssoc y1] + (steps4 * [staffAssoc staffSpace])];
	[self sety5:[staffAssoc y1] + (steps5 * [staffAssoc staffSpace])];
    
    
    
    
    //	[self sety3:y1 + delta2];
    //	[self sety4:y1 + delta3];
    //	[self sety5:y1 + delta4];
	[self realignMidPoint];
	[self getExtendedEraseRect];
}
/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
 	if (drawing) {
   		[self setx1:pos.x];
    	[self sety1:pos.y];
	}
	else {
		float deltaX = pos.x - x1;
		float deltaY = pos.y - y1;
   		[self setx1:pos.x];
    	[self sety1:pos.y];
		if (![self gotFourthCP]) {
			x4 += deltaX;
			y4 += deltaY;
		}
		[self realignMidPoint];
	}
}

/*******************************/
- (void)adjustToNewPoint2:(NSPoint)pos
{
	if (drawing) {
	    [self setx2: pos.x];
    	[self sety2: pos.y];
	}
	else {
		NSPoint orig2 = NSMakePoint(x2, y2);
		float deltaX = pos.x - orig2.x;
		float deltaY = pos.y - orig2.y;
		if (![self gotFourthCP]) {
			x4 += deltaX;
			y4 += deltaY;
		}
		if (![self gotFifthCP]) {
			x5 += deltaX;
			y5 += deltaY;
		}
		[self realignMidPoint];
	}
}
/*******************************/
- (void)adjustToNewPoint3:(NSPoint)pos
{
	if (drawing) {
		[self setx3: pos.x];
		[self sety3: pos.y];
	}
	else {
		float deltaX = pos.x - x3;
		float deltaY = pos.y - y3;
		[self setx3: pos.x];
		[self sety3: pos.y];
		if (![self gotFifthCP]) {
			x5 += deltaX;
			y5 += deltaY;
		}
		[self realignMidPoint];
	}
}
/*******************************/
- (void)adjustToNewPoint4:(NSPoint)pos
{
	[self setx4: pos.x];
	[self sety4: pos.y];
	[self realignMidPoint];
}
/*******************************/
- (void)adjustToNewPoint5:(NSPoint)pos
{
	[self setx5: pos.x];
	[self sety5: pos.y];
	[self realignMidPoint];
}
/*******************************/
- (void)adjustToSpine
{
	MSpine *spine4, *spine5;
	MSpine *spine = [score spineFromMeasure:measureNum];
	MSpine *spine2 = [score spineFromMeasure:measureNum2];
	MSpine *spine3 = [score spineFromMeasure:measureNum3];
	[self setx1:[spine getBeatPos:[self beatPos]] + [staffAssoc x1]];
	[self setx2:[spine2 getBeatPos:[self beatPos2]] + [staffAssoc x1]];
	[self setx3:[spine3 getBeatPos:[self beatPos3]] + [staffAssoc x1]];
	[score checkThirdPoint:self];
	spine4 = [score spineFromMeasure:measureNum4];
	spine5 = [score spineFromMeasure:measureNum5];
	
	[self setx4:[spine4 getBeatPos:[self beatPos4]] + [staffAssoc x1]];
	[self setx5:[spine5 getBeatPos:[self beatPos5]] + [staffAssoc x1]];
	[score checkSlurFourthPoint:self];
	[score checkSlurFifthPoint:self];
	[self getExtendedEraseRect];
    
}
/*******************************/
- (void)setX3FromBeatPos
{
	MSpine *spine3 = [score spineFromMeasure:measureNum3];
	[self setx3:[spine3 getBeatPos:[self beatPos3]] + [staffAssoc x1]];
	[score checkThirdPoint:self];
}
/*******************************/
- (void)calcOffsets3
{
	measureNum3 = [score findMeasureFromCoords:x3 :y3];
	beatPos3 = [score getBeatPosFromX:x3 inMeasure:measureNum3];
	[self countSteps3];
}
/*******************************/
- (void)calcOffsets4
{
	measureNum4 = [score findMeasureFromCoords:x4 :y4];
	beatPos4 = [score getBeatPosFromX:x4 inMeasure:measureNum4];
	[self countSteps4];
}
/*******************************/
- (void)calcOffsets5
{
	measureNum5 = [score findMeasureFromCoords:x5 :y5];
	beatPos5 = [score getBeatPosFromX:x5 inMeasure:measureNum5];
	[self countSteps5];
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
	[self calcOffsets4];
	[self calcOffsets5];
}
/*******************************/
- (void)transposeSteps:(int)newSteps
{
	steps += newSteps;
	steps2 += newSteps;
	steps3 += newSteps;
	steps4 += newSteps;
	steps5 += newSteps;
	[self setY1FromSteps:steps];
	[self setY2FromSteps:steps2];
	[self setY3FromSteps:steps3];
	[self setY4FromSteps:steps4];
	[self setY5FromSteps:steps5];
}
/*******************************/
- (void)setY3FromSteps:(int)theSteps
{
	y3 = (theSteps * [staffAssoc staffSpace]) + [staffAssoc y1];
}
/*******************************/
- (void)setY4FromSteps:(int)theSteps
{
	y4 = (theSteps * [staffAssoc staffSpace]) + [staffAssoc y1];
}
/*******************************/
- (void)setY5FromSteps:(int)theSteps
{
	y5 = (theSteps * [staffAssoc staffSpace]) + [staffAssoc y1];
}
/*******************************/
- (NSRect)getControlRect3
{
	NSRect theRect = NSMakeRect(x3-CP_WIDTH, y3-CP_HEIGHT, CP_WIDTH * 2.0, CP_HEIGHT * 2.0);
	return theRect;
}
/*******************************/
- (float)endBeatPos
{
	return beatPos2;
}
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
	lowest = getSmallest5(y1,y2,y3, y4, y5);
	highest = getLargest5(y1,y2,y3, y4, y5);
	left = getSmallest5(x1,x2,x3, x4, x5);
	right = getLargest5(x1,x2,x3, x4, x5);
	theRect = NSMakeRect(left-(pointSize*.5), lowest-(pointSize*.5),  (right-left) + pointSize, (highest-lowest) + pointSize);
	return NSInsetRect(theRect, pointSize*-.5, pointSize*-.5);
}
/*******************************/
- (void)autoSecondCP
{
	float height = (x3 - x1 / SLUR_DIV);
	if (height < MIN_SLUR) height = MIN_SLUR;
	if (height > MAX_SLUR) height = MAX_SLUR;
	[self setx2:((x3 - x1) / 2) + x1];
	[self adjustToStaff];
}
/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
	short x1Pos = (short)(nWXCoord((int)x1));
	short y1Pos = (short)([CONVERTER nWYCoord:(int)y1]);
	short x2Pos = (short)(nWXCoord((int)x2));
	short y2Pos = (short)([CONVERTER nWYCoord:(int)y2]);
	short x3Pos = (short)(nWXCoord((int)x3));
	short y3Pos = (short)([CONVERTER nWYCoord:(int)y3]);
	writeNWSlur(x1Pos,y1Pos,x2Pos,y2Pos,x3Pos,y3Pos, outStream);
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	[super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {
		[aCoder encodeFloat:x3 forKey:@"x3"];
		[aCoder encodeFloat:y3 forKey:@"y3"];
		[aCoder encodeFloat:beatPos3 forKey:@"beatPos3"];
		[aCoder encodeFloat:deltaBeat3 forKey:@"deltaBeat3"];
		[aCoder encodeInt:measureNum3 forKey:@"measureNum3"];
		[aCoder encodeInt:steps3 forKey:@"steps3"];
		[aCoder encodeFloat:x4 forKey:@"x4"];
		[aCoder encodeFloat:y4 forKey:@"y4"];
		[aCoder encodeFloat:x5 forKey:@"x5"];
		[aCoder encodeFloat:y5 forKey:@"y5"];
		[aCoder encodeFloat:beatPos4 forKey:@"beatPos4"];
		[aCoder encodeFloat:deltaBeat4 forKey:@"deltaBeat4"];
		[aCoder encodeInt:measureNum4 forKey:@"measureNum4"];
		[aCoder encodeInt:steps4 forKey:@"steps4"];
		[aCoder encodeFloat:beatPos5 forKey:@"beatPos5"];
		[aCoder encodeFloat:deltaBeat5 forKey:@"deltaBeat5"];
		[aCoder encodeInt:measureNum5 forKey:@"measureNum5"];
		[aCoder encodeInt:steps5 forKey:@"steps5"];
	}
	else {
		[aCoder encodeValuesOfObjCTypes:"ffffii", &x3, &y3, &beatPos3, &deltaBeat3, &measureNum3, &steps3];
		[aCoder encodeValuesOfObjCTypes:"ffffffiiffii", &x4, &y4, &x5, &y5, &beatPos4, &deltaBeat4, &measureNum4, &steps4,
         &beatPos5, &deltaBeat5, &measureNum5, &steps5];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
	self = [super initWithCoder:aDecoder];
    int activity = [CONTROLLER activity];
    int rVersion = [CONTROLLER readVersion];
	if ([CONTROLLER importFromIPad] == YES) {
		x3 = [aDecoder decodeFloatForKey:@"x3"];    // WAS IOS_MULT
		y3 = [aDecoder decodeFloatForKey:@"y3"];    // WAS IOS_MULT
		beatPos3 = [aDecoder decodeFloatForKey:@"beatPos3"];
		deltaBeat3 = [aDecoder decodeFloatForKey:@"deltaBeat3"];
		measureNum3 = [aDecoder decodeIntForKey:@"measureNum3"];
		steps3 = [aDecoder decodeIntForKey:@"steps3"];
		if (activity == OPENING_FILE && rVersion < 316) {
			x4 = y4 = x5 = y5 = 0.0;
			numCP = 5;
		}
		else {
			x4 = [aDecoder decodeFloatForKey:@"x4"];
			y4 = [aDecoder decodeFloatForKey:@"y4"];
			x5 = [aDecoder decodeFloatForKey:@"x5"];
			y5 = [aDecoder decodeFloatForKey:@"y5"];
			beatPos4 = [aDecoder decodeFloatForKey:@"beatPos4"];
			deltaBeat4 = [aDecoder decodeFloatForKey:@"deltaBeat4"];
			measureNum4 = [aDecoder decodeIntForKey:@"measureNum4"];
			steps4 = [aDecoder decodeIntForKey:@"steps4"];
			beatPos5 = [aDecoder decodeFloatForKey:@"beatPos5"];
			deltaBeat5 = [aDecoder decodeFloatForKey:@"deltaBeat5"];
			measureNum5 = [aDecoder decodeIntForKey:@"measureNum5"];
			steps5 = [aDecoder decodeIntForKey:@"steps5"];
		}
	}
	else {
		[aDecoder decodeValuesOfObjCTypes:"ffffii", &x3, &y3, &beatPos3, &deltaBeat3, &measureNum3, &steps3];
		if (activity == OPENING_FILE && rVersion < 316) {
			x4 = y4 = x5 = y5 = 0.0;
			numCP = 5;
		}
		else {
			[aDecoder decodeValuesOfObjCTypes:"ffffffiiffii", &x4, &y4, &x5, &y5, &beatPos4, &deltaBeat4, &measureNum4, &steps4,
             &beatPos5, &deltaBeat5, &measureNum5, &steps5];
		}
	}
	return self;
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
    [newObj setBeatPos3:beatPos3];
    [newObj setMeasureNum3:measureNum3];
    [newObj setSteps3:steps3];
    [newObj setDeltaBeat3:deltaBeat3];
    [newObj setx3:x3];
    [newObj sety3:y3];
	[newObj setx4:x4];
	[newObj sety4:y4];
	[newObj setx5:x5];
	[newObj sety5:y5];
	[newObj setMeasureNum4:measureNum4];
	[newObj setSteps4:steps4];
	[newObj setBeatPos4:beatPos4];
	[newObj setDeltaBeat4:deltaBeat4];
	[newObj setMeasureNum5:measureNum5];
	[newObj setSteps5:steps5];
	[newObj setBeatPos5:beatPos5];
	[newObj setDeltaBeat5:deltaBeat5];
}
/*******************************/
- (void)buildGuido:(NSMutableString *)stream
{
}
/*******************************/
- (void)buildGuidoStart:(NSMutableString *)stream :(int)tagCounter
{
    if ([[score controller] includeGuidoSlurData]) {
        if (tagCounter)
            sprintf((char *)guidoString, "\\slurBegin:%d<dx1=0.0,dy1=%dhs> ", tagCounter, steps);
        else
            sprintf((char *)guidoString, "\\slurBegin<dx1=0.0,dy1=%dhs> ", steps);
        [stream appendFormat:@"%s", (char *)guidoString];
    }
    else {
        if (tagCounter)
            sprintf((char *)guidoString, "\\slurBegin:%d ", tagCounter);
        else
            sprintf((char *)guidoString, "\\slurBegin ");
        [stream appendFormat:@"%s", (char *)guidoString];
    }
}
/*******************************/
- (void)buildGuidoEnd:(NSMutableString *)stream :(int)tagCounter
{
    float midPoint = (x2 - x1)/(x3 - x1);
    if ([[score controller] includeGuidoSlurData]) {
        if (tagCounter)
            sprintf((char *)guidoString, "\\slurEnd:%d<dx2=0.0,dy2=%dhs,r3=%.2f,dy3=%dhs> ", tagCounter,steps3, midPoint,steps2);
        else
            sprintf((char *)guidoString, "\\slurEnd<dx2=0.0,dy2=%dhs,r3=%.2f,dy3=%dhs> ", steps3, midPoint,steps2);
        [stream appendFormat:@"%s", (char *)guidoString];
    }
    else {
        if (tagCounter)
            sprintf((char *)guidoString, "\\slurEnd:%d ", tagCounter);
        else
            sprintf((char *)guidoString, "\\slurEnd ");
        [stream appendFormat:@"%s", (char *)guidoString];
    }
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWSlur *newObj = [[NWSlur allocWithZone:zone] init];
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
/******************************/
/*******************************/
/******************************/
/*******************************/
- (BOOL)isNewSlur
{
	if (x4 == 0.0 && x5 == 0.0) return YES;
	return NO;
}
/******************************/
- (void)calcExtraPoint:(float)x0p :(float)y0p :(float)xmax :(float)ymax :(float)x3p :(float)y3p :(float *)newX4 :(float *)newY4 :(float *)newX5 :(float *) newY5 :(float)curve
{
	float xr0, yr0, xr1, yr1, xr2, yr2, xr3, yr3;
	float phi, angle, yrmax, xrmax, dxy, mid;
	NSAffineTransform *t = [NSAffineTransform transform];
	xr0 = yr0 = yr3 = 0.0;
	if (x3p - x0p < MIN_SLUR_SIZE) {
		mid = (x3p + x0p) / 2;
		x0p = mid - 1.5;
		x3p = mid + 1.5;
	}
	angle = atan2((y3p-y0p),(x3p-x0p));
	[t translateXBy:x0p yBy:y0p];
	[t rotateByRadians:angle];
	[t concat];
	xr3 = sqrt(pow((y3p - y0p), 2) + pow((x3p - x0p), 2));
	phi = atan2((ymax - y0p),(xmax - x0p)) - angle;
	dxy = sqrt(pow((ymax - y0p), 2) + pow((xmax - x0p), 2));
	yrmax = sin(phi) * dxy;
	xrmax = cos(phi) * dxy;
	yr1 = (yrmax / .75) - (yr0 * 2)  / 5.2;
	yr2 = yr1;
	xr1 = xrmax - ((xrmax - xr0) * curve);
	xr2 = xrmax + ((xr3 - xrmax) * curve);
	
	NSPoint newPoint1 = [t transformPoint:NSMakePoint(xr1, yr1)];
	NSPoint newPoint2 = [t transformPoint:NSMakePoint(xr2, yr2)];
	*newX4 = newPoint1.x;
	*newY4 = newPoint1.y;
	*newX5 = newPoint2.x;
	*newY5 = newPoint2.y;
	[t invert];
	[t concat];
}
/******************************/
- (void)calcExtraPointsOnNew
{
	float curve = [PREFERENCES getSlurCurve];
	[self calcExtraPoint:x1 :y1 :x2 :y2 :x3 :y3 :&x4 :&y4 :&x5 :&y5 :curve];
	System *system = [score findSystemFromMeasure:measureNum];
	measureNum4 = [score findMeasureFrom:x4 onSystem:system];
	measureNum5 = [score findMeasureFrom:x5 onSystem:system];
	beatPos4 = [score getBeatPosFromX:x4 inMeasure:measureNum4];
	beatPos5 = [score getBeatPosFromX:x5 inMeasure:measureNum5];
	[self countSteps4];
	[self countSteps5];
	[self realignMidPoint];
	measureNum3 = [score findMeasureFrom:x3 onSystem:system];
	beatPos3 = [score getBeatPosFromX:x3 inMeasure:measureNum3];
	[self countSteps3];
}
/******************************/
- (NSRect)getControlRect4
{
	NSRect theRect = NSMakeRect(x4-CP_WIDTH, y4-CP_HEIGHT, CP_WIDTH * 2.0, CP_HEIGHT * 2.0);
	return theRect;
}
/******************************/
- (NSRect)getControlRect5
{
	NSRect theRect = NSMakeRect(x5-CP_WIDTH, y5-CP_HEIGHT, CP_WIDTH * 2.0, CP_HEIGHT * 2.0);
	return theRect;
}
/******************************/
- (void)drawExtraPoints
{
	if (x4 > 0.0 && x5 > 0.0) {
		[[NSColor grayColor] set];
        [DRAWER PSFillOval:x1-CONTROLPOINT_HALFWIDTH :y1-CONTROLPOINT_HALFWIDTH :CONTROLPOINT_WIDTH :CONTROLPOINT_WIDTH];
        [DRAWER PSFillOval:x2-CONTROLPOINT_HALFWIDTH :y2-CONTROLPOINT_HALFWIDTH :CONTROLPOINT_WIDTH :CONTROLPOINT_WIDTH];
        [DRAWER PSFillOval:x3-CONTROLPOINT_HALFWIDTH :y3-CONTROLPOINT_HALFWIDTH :CONTROLPOINT_WIDTH :CONTROLPOINT_WIDTH];
        [DRAWER PSFillOval:x4-CONTROLPOINT_HALFWIDTH :y4-CONTROLPOINT_HALFWIDTH :CONTROLPOINT_WIDTH :CONTROLPOINT_WIDTH];
        [DRAWER PSFillOval:x5-CONTROLPOINT_HALFWIDTH :y5-CONTROLPOINT_HALFWIDTH :CONTROLPOINT_WIDTH :CONTROLPOINT_WIDTH];
	}
}
/******************************/
- (void)adjustExtraCP:(int)whichCP to:(NSPoint)newPos
{
	if (whichCP == 4) {
		x4 = newPos.x;
		y4 = newPos.y;
	}
	else if (whichCP == 5) {
		x5 = newPos.x;
		y5 = newPos.y;
	}
}
/*******************************/
- (void)drawOutline
{
	if (x4 != 0.0 && x5 != 0.0) {
		NSPoint p1 = NSMakePoint(x1, y1);
		NSPoint p2 = NSMakePoint(x2, y2);
		NSPoint p3 = NSMakePoint(x3, y3);
		NSPoint p4 = NSMakePoint(x4, y4);
		NSPoint p5 = NSMakePoint(x5, y5);
        [DRAWER PSSlurOutlet:p1 :p2 :p3 :p4 :p5 :pointSize];
		[self drawExtraPoints];
	}
}
/*******************************/
- (int)steps3 { return steps3; }
- (void)setSteps3:(int)s3 { steps3 = s3; }
- (int)steps4 { return steps4; }
- (void)setSteps4:(int)s { steps4 = s; }
- (int)measureNum4 { return measureNum4; }
- (void)setMeasureNum4:(int)mNum { measureNum4 = mNum; }
- (float)beatPos4 { return beatPos4; }
- (void)setBeatPos4:(float)bPos { beatPos4 = bPos; }
- (float)deltaBeat4 { return deltaBeat4; }
- (void)setDeltaBeat4:(float)bPos { deltaBeat4 = bPos; }
- (int)steps5 { return steps5; }
- (void)setSteps5:(int)s { steps5 = s; }
- (int)measureNum5 { return measureNum5; }
- (void)setMeasureNum5:(int)mNum { measureNum5 = mNum; }
- (float)beatPos5 { return beatPos5; }
- (void)setBeatPos5:(float)bPos { beatPos5 = bPos; }
- (float)deltaBeat5 { return deltaBeat5; }
- (void)setDeltaBeat5:(float)bPos { deltaBeat5 = bPos; }
/*******************************/
- (void)countSteps4
{
	float baseLine =  [staffAssoc y1];
	float spaceHeight = [staffAssoc pointSize]/ 8;
	steps4 = iRound((y4-baseLine) / spaceHeight);
}
/*******************************/
- (void)countSteps5
{
	float baseLine =  [staffAssoc y1];
	float spaceHeight = [staffAssoc pointSize]/ 8;
	steps5 = iRound((y5-baseLine) / spaceHeight);
}
/*******************************/
- (void)setx4:(float)xPos { x4 = xPos; }
- (void)sety4:(float)yPos { y4 = yPos; }
- (void)setx5:(float)xPos { x5 = xPos; }
- (void)sety5:(float)yPos { y5 = yPos; }
- (BOOL)drawing { return drawing; }
- (void)setDrawing:(BOOL)yesOrNo { drawing = yesOrNo; }
- (float)x4 { return x4; }
- (float)y4 { return y4; }
- (float)x5 { return x5; }
- (float)y5 { return y5; }
/*******************************/
- (void)realignMidPoint
{
	x2 = (x4 + x5) / 2.0;
	y2 = (y4 + y5) / 2.0;
}
/*******************************/
- (void)setX4FromBeatPos
{
	MSpine *spine4 = [score spineFromMeasure:measureNum3];
	[self setx4:[spine4 getBeatPos:[self beatPos4]] + [staffAssoc x1]];
	[score checkSlurFourthPoint:self];
}
/*******************************/
- (void)setX5FromBeatPos
{
	MSpine *spine5 = [score spineFromMeasure:measureNum3];
	[self setx5:[spine5 getBeatPos:[self beatPos5]] + [staffAssoc x1]];
	[score checkSlurFifthPoint:self];
}
/*******************************/

@end
