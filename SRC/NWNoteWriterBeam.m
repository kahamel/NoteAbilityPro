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
#import "NWNoteWriterBeam.h"

extern char guidoString[];
extern void buildGraphicFillerRest(NSMutableString*, float);
extern int drawingPage;
#define SHORTBEAM_WIDTH (pointSize * .25)
/*******************************/
/*******************************/
/*******************************/

@implementation NWNoteWriterBeam : NWNoteWriterImage

/*******************************/
- (id)init
{
    self = [super init];
    if (self) numCP = 2;
    return self;
}
/*******************************/
enum {NW_SB_RIGHT=1, NW_SB_LEFT, NW_SB_BOTH };
/*******************************/
- (float)calcIntersectionR:(float)x1Pos :(float)x2Pos :(float)y1Pos :(float)y2Pos
{
	float deltaX = x2Pos - x1Pos;
	float deltaY = y2Pos - y1Pos;
	float newY = y2Pos - (SHORTBEAM_WIDTH * deltaY / deltaX);
	return newY;
}
/*******************************/
- (float)calcIntersectionL:(float)x1Pos :(float)x2Pos :(float)y1Pos :(float)y2Pos
{
	float deltaX = x2Pos - x1Pos;
	float deltaY = y2Pos - y1Pos;
	float newY = y1Pos + (SHORTBEAM_WIDTH * deltaY / deltaX);
	return newY;
}
/*******************************/
- (void)drawImage
{
	float bHeight = [NSApp beamThickness] * pointSize;
    float bDistance = [NSApp beamSpacing] * pointSize * direction;
	float newY1;
	float x1Pos = x1;
	float x2Pos = x2;
	float y1Pos = y1 - bHeight;
	float y2Pos = y2 - bHeight;
	int i;
	if (direction == DOWN) x2Pos += (pointSize/24.0);
 	else if (direction == UP) x1Pos -= (pointSize/24.0);
   if (NSIntersectsRect(imageBounds,updateRect)) {    
        [self setColor];
        for (i = 0; i < numBeams; i++) {
            [DRAWER PSDrawBeam:x1Pos : y1Pos : x2Pos : y2Pos : bHeight];
            y1Pos += bDistance;
            y2Pos += bDistance;
        }
        if (shortBeamFlag) {
            if (shortBeamFlag == NW_SB_RIGHT) {
                newY1 = [self calcIntersectionR:x1Pos :x2Pos :y1Pos :y2Pos];
                [DRAWER PSDrawBeam:x2Pos - SHORTBEAM_WIDTH : newY1 : x2Pos : y2Pos : bHeight];
            }
            else if (shortBeamFlag == NW_SB_LEFT) {
                newY1 = [self calcIntersectionL:x1Pos :x2Pos :y1Pos :y2Pos];
                [DRAWER PSDrawBeam:x1Pos : y1Pos : x1Pos + SHORTBEAM_WIDTH : newY1 : bHeight];
            }
            else if (shortBeamFlag == NW_SB_BOTH) {
                newY1 = [self calcIntersectionL:x1Pos :x2Pos :y1Pos :y2Pos];
                [DRAWER PSDrawBeam:x1Pos : y1Pos : x1Pos + SHORTBEAM_WIDTH : newY1 : bHeight];
                newY1 = [self calcIntersectionR:x1Pos :x2Pos :y1Pos :y2Pos];
                [DRAWER PSDrawBeam:x2Pos - SHORTBEAM_WIDTH : newY1 : x2Pos : y2Pos : bHeight];
            }
        }
		[self drawCP];
    }
}
/*******************************/
- (void)setBeamDirection:(int)dir
{
    direction = dir;
}
/*******************************/
- (int)direction { return direction; }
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
	[self checkBeamClip];
}
/*******************************/
- (void)adjustToNewPoint2:(NSPoint)pos
{
    [self setx2: pos.x];
    [self sety2: pos.y];
	[self checkBeamClip];
}
/*******************************/
- (void)checkBeamClip
{
	Measure *measure = [[[score voices] objectAtIndex: voiceNum] objectAtIndex:measureNum];
	[measure checkNWNoteClip:self];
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
- (void)setNumBeams:(int)num
{
	numBeams = num;
}
/*******************************/
- (int)numBeams { return numBeams; }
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
}
/*******************************/
- (void)setY2FromSteps:(int)theSteps
{
	y2 = (theSteps * [staffAssoc staffSpace]) + [staffAssoc y1];
}
/*******************************/
- (void)setx1:(float)xPos
{
    x1 = xPos;
}
/*******************************/
- (void)setx2:(float)xPos
{
    x2 = xPos;
}
/*******************************/
- (void)sety1:(float)yPos
{
	y1 = yPos;
}
/*******************************/
- (void)sety2:(float)yPos
{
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
- (float)endBeatPos
{
    return beatPos2;
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    int activity = [CONTROLLER activity];
    [super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
		[aCoder encodeFloat:beatPos2 forKey:@"beatPos2"];
		[aCoder encodeFloat:deltaBeat2 forKey:@"deltaBeat2"];
		[aCoder encodeInt:measureNum2 forKey:@"measureNum2"];
		[aCoder encodeInt:steps2 forKey:@"steps2"];
		[aCoder encodeInt:numBeams forKey:@"numBeams"];
		[aCoder encodeInt:direction forKey:@"direction"];
		[aCoder encodeInt:shortBeamFlag forKey:@"shortBeamFlag"];
		if (activity == COPYING || activity == EXTRACTING) {
			[aCoder encodeFloat:savedWidth forKey:@"savedWidth"];
		}    
	}
	else {
		[aCoder encodeValuesOfObjCTypes:"ffiiiii", &beatPos2, &deltaBeat2, &measureNum2, &steps2, &numBeams, 
			&direction, &shortBeamFlag];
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
		beatPos2 = [aDecoder decodeFloatForKey:@"beatPos2"];
		deltaBeat2 = [aDecoder decodeFloatForKey:@"deltaBeat2"];
		measureNum2 = [aDecoder decodeIntForKey:@"measureNum2"];
		steps2 = [aDecoder decodeIntForKey:@"steps2"];
		numBeams = [aDecoder decodeIntForKey:@"numBeams"];
		direction = [aDecoder decodeIntForKey:@"direction"];
		shortBeamFlag = [aDecoder decodeIntForKey:@"shortBeamFlag"];
		if (activity == PASTING || activity == EXACT_PASTING) {
			savedWidth = [aDecoder decodeFloatForKey:@"savedWidth"];
		}
	}
	else {
		[aDecoder decodeValuesOfObjCTypes:"ffiiiii", &beatPos2, &deltaBeat2, &measureNum2, &steps2, &numBeams, 
			&direction, &shortBeamFlag];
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
    [newObj setSavedWidth:savedWidth];
	[newObj setNumBeams:numBeams];
	[newObj setBeamDirection:direction];
	[newObj setShortBeamFlag:shortBeamFlag];
}
/*******************************/
- (void)setSteps2:(int)s2 { steps2 = s2; }
/*******************************/
- (void)setSavedWidth:(float)sw { savedWidth = sw; }
- (void)setShortBeamFlag:(int)sb { shortBeamFlag = sb; }
- (int)shortBeamFlag { return shortBeamFlag; }

/*******************************/

- (id)copyWithZone:(NSZone *)zone
{
    NWNoteWriterBeam *newObj = [[NWNoteWriterBeam allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
/*******************************/
/*******************************/
/*******************************/
- (void)dealloc

{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWGraphic\n");
#endif	

}
/*******************************/
@end
