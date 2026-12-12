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
#import "NWNoteWriterSlur.h"
extern char guidoString[];

/*******************************/
#define MAX_SLUR (pointSize / 1.5)
#define MIN_SLUR (pointSize / 8)
#define SLUR_DIV 5
/*******************************/

@implementation NWNoteWriterSlur : NWNoteWriterGraphics

/*******************************/
- (id)init
{
    self = [super init];
    if (self) numCP = 3;
	return self;
}
/*******************************/
- (void)drawImage
{
    float thickness;
	float curve;
	int sMethod = [PREFERENCES slurMethod];
    if (NSIntersectsRect(imageBounds,updateRect)) {    
        [self setColor];
        thickness = pointSize * [NSApp slurThickness];
		curve = [PREFERENCES getSlurCurve];
		if (isDashed) {
			if (x3 != x1) {
				[DRAWER PSSetDotted:pointSize];
                if (sMethod == HOOS_SLUR)  [DRAWER PSNewCurve:x1 : y1 : x2 : y2 : x3 : y3 : pointSize/24.0 : curve];
                else [DRAWER PSCurve:x1 :y1 : x2 : y2 : x3 : y3 : pointSize/24.0];
				[DRAWER PSSetSolid:pointSize];
			}
		}
		else {
            if (sMethod == HOOS_SLUR)   [DRAWER PSNewSlurCurve:x1 : y1 : x2 : y2 : x3 : y3 : pointSize : thickness : curve];
            else  [DRAWER PSSlur:x1 : y1 : x2 : y2 : x3 : y3 : pointSize : thickness];
		}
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
- (void)clearCP
{
	NSRect cpRect;
	cpRect = NSMakeRect(x1-CONTROLPOINT_HALFWIDTH, y1-CONTROLPOINT_HALFWIDTH, CONTROLPOINT_WIDTH, CONTROLPOINT_WIDTH);
	NSEraseRect(cpRect);
	cpRect = NSMakeRect(x2-CONTROLPOINT_HALFWIDTH, y2-CONTROLPOINT_HALFWIDTH, CONTROLPOINT_WIDTH, CONTROLPOINT_WIDTH);
	NSEraseRect(cpRect);
	cpRect = NSMakeRect(x3-CONTROLPOINT_HALFWIDTH, y3-CONTROLPOINT_HALFWIDTH, CONTROLPOINT_WIDTH, CONTROLPOINT_WIDTH);
	NSEraseRect(cpRect);
}
/*******************************/
- (void)shiftToNewPoint:(NSPoint)pos
{
	float deltaX1 = x2 - x1;
	float deltaX2 = x3 - x1;
	float deltaY1 = y2 - y1;
	float deltaY2 = y3 - y1;
	x1 = pos.x;
	x2 = x1 + deltaX1;
	x3 = x1 + deltaX2;
	y1 = pos.y;
	y2 = y1 + deltaY1;
	y3 = y1 + deltaY2;
}
/*******************************/
- (void)adjustToStaff
{
	float delta1, delta2;
	delta1 = y2 - y1;
	delta2 = y3 - y1;
	[self sety1:[staffAssoc y1] + (steps * [staffAssoc staffSpace])];
	[self sety2:y1 + delta1];
	[self sety3:y1 + delta2];
	[self getExtendedEraseRect];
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
- (void)adjustToSpine
{
	MSpine *spine = [score spineFromMeasure:measureNum];
	MSpine *spine2 = [score spineFromMeasure:measureNum2];
	MSpine *spine3 = [score spineFromMeasure:measureNum3];
//	[self setx1:[spine getBeatPos:[self beatPos]] + [staffAssoc x1]];
//	[self setx2:[spine2 getBeatPos:[self beatPos2]] + [staffAssoc x1]];
//	[self setx3:[spine3 getBeatPos:[self beatPos3]] + [staffAssoc x1]];
	[self setx1:[spine getBeatPos:[self beatPos]]];
	[self setx2:[spine2 getBeatPos:[self beatPos2]]];
	[self setx3:[spine3 getBeatPos:[self beatPos3]]];
	[score checkThirdPoint:self];
	[self getExtendedEraseRect];

}
/*******************************/
- (void)setX3FromBeatPos
{
	MSpine *spine3 = [score spineFromMeasure:measureNum3];
//	[self setx3:[spine3 getBeatPos:[self beatPos3]] + [staffAssoc x1]];
	[self setx3:[spine3 getBeatPos:[self beatPos3]]];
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
}
/*******************************/
- (void)transposeSteps:(int)newSteps
{
	steps += newSteps;
	steps2 += newSteps;
	steps3 += newSteps;
	[self setY1FromSteps:steps];
	[self setY2FromSteps:steps2];
	[self setY3FromSteps:steps3];
}
/*******************************/
- (void)setY3FromSteps:(int)theSteps
{	
	y3 = (theSteps * [staffAssoc staffSpace]) + [staffAssoc y1];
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
static float getSmallest(float v1, float v2, float v3)
{
	if (v1 <= v2 && v1 <= v3) return v1;
	else if (v2 <= v1 && v2 <= v3) return v2;
	else return v3;
} 
/*******************************/
static float getLargest(float v1, float v2, float v3)
{
	if (v3 >= v1 && v3 >= v2) return v3;
	else if (v2 >= v1 && v2 >= v3) return v2;
	else return v1;
} 
/*******************************/
/*******************************/
- (NSRect)getEraseRect
{
	NSRect theRect;
	float lowest, highest, left, right;
	lowest = getSmallest(y1,y2,y3);
	highest = getLargest(y1,y2,y3);
	left = getSmallest(x1,x2,x3);
	right = getLargest(x1,x2,x3);
	theRect = NSMakeRect(left, lowest-pointSize*.5,  right-left, (highest-lowest) + pointSize);
	return NSInsetRect(theRect, pointSize*-.25, pointSize*-.25);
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
	}
	else {
		[aCoder encodeValuesOfObjCTypes:"ffffii", &x3, &y3, &beatPos3, &deltaBeat3, &measureNum3, &steps3];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
	self = [super initWithCoder:aDecoder];
	if ([CONTROLLER importFromIPad] == YES) {
		x3 = [aDecoder decodeFloatForKey:@"x3"];
		y3 = [aDecoder decodeFloatForKey:@"y3"];
		beatPos3 = [aDecoder decodeFloatForKey:@"beatPos3"];
		deltaBeat3 = [aDecoder decodeFloatForKey:@"deltaBeat3"];
		measureNum3 = [aDecoder decodeIntForKey:@"measureNum3"];
		steps3 = [aDecoder decodeIntForKey:@"steps3"];
	}
	else {
		[aDecoder decodeValuesOfObjCTypes:"ffffii", &x3, &y3, &beatPos3, &deltaBeat3, &measureNum3, &steps3];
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
}
/*******************************/
- (void)setSteps3:(int)s3 { steps3 = s3; }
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
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWNoteWriterSlur *newObj = [[NWNoteWriterSlur allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWNoteWriterSlur\n");
#endif
}
/*******************************/
@end
