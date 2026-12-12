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
#import "NWNoteWriterMultiBeam.h"
#import "NWNoteWriterSubBeam.h"
extern char guidoString[];
extern void buildGraphicFillerRest(NSMutableString*, float);
extern int drawingPage;
/*******************************/
#define SHORTBEAM_WIDTH (pointSize * .25)
/*******************************/
/*******************************/
/*******************************/

@implementation NWNoteWriterMultiBeam : NWNoteWriterImage

/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
        numCP = 2;
        subBeams = [[NSMutableArray alloc] initWithCapacity:1];
    }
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
- (float)calcMasterIntersection:(float)xPos
{
    float deltaX;
    float newY;
    if (xPos == x1) return y1;
	if (xPos == x2) return y2;
    deltaX = x2 - x1;
    if (deltaX != 0.0) {
        newY =  y1 - (((y1 - y2) / deltaX) * (xPos - x1));
        return newY;
    }
    return y2;
}
/*******************************/
- (void)drawImage
{
	NSEnumerator *bEnum = [subBeams objectEnumerator];
	id sBeam;
	float bHeight = [NSApp beamThickness] * pointSize;
    float bDistance = [NSApp beamSpacing] * pointSize * direction;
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
            [DRAWER PSDrawBeam:x1Pos :y1Pos :x2Pos :y2Pos :bHeight];
			y1Pos += bDistance;
			y2Pos += bDistance;
		}
		while ((sBeam = [bEnum nextObject])) {
			[sBeam drawImage];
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
	if ([subBeams count]) [[subBeams objectAtIndex:0] setx1:pos.x];
	[self checkBeamClip];
}
/*******************************/
- (void)adjustToNewPoint2:(NSPoint)pos
{
    [self setx2: pos.x];
    [self sety2: pos.y];
	if ([subBeams count]) [[subBeams lastObject] setx2:pos.x];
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
	[[subBeams objectAtIndex:0] setx1:x1];
	[[subBeams lastObject] setx2:x2];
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
	NSEnumerator *enum1 = [subBeams objectEnumerator];
	id sBeam;
    deltaBeat2 = dBeat;
    savedWidth = x2 - x1;
	while ((sBeam = [enum1 nextObject])) {
        [sBeam calcDeltaPosFrom:x1 :y1];
    }	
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
- (void)recalcSubBeams
{
	NSEnumerator *enum1 = [subBeams objectEnumerator];
	id sBeam;
	[self adjustToSpine];
	while ((sBeam = [enum1 nextObject])) {
        [sBeam recalcPos:x1 :y1];
    }	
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
		[aCoder encodeObject:subBeams forKey:@"subBeams"];
		if (activity == COPYING || activity == EXTRACTING) {
			[aCoder encodeFloat:savedWidth forKey:@"savedWidth"];
		}
	}
	else {
		[aCoder encodeValuesOfObjCTypes:"ffiiii", &beatPos2, &deltaBeat2, &measureNum2, &steps2, &numBeams, &direction];
		[aCoder encodeObject:subBeams];
		if (activity == COPYING || activity == EXTRACTING) {
			[aCoder encodeValueOfObjCType:"f" at:&savedWidth];
		}
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
//    self = [super initWithCoder:aDecoder];
	NSEnumerator *enum1;
	id sBeam;
    int activity = [CONTROLLER activity];
    self = [super initWithCoder:aDecoder];
	if ([CONTROLLER importFromIPad] == YES) {
		beatPos2 = [aDecoder decodeFloatForKey:@"beatPos2"];
		deltaBeat2 = [aDecoder decodeFloatForKey:@"deltaBeat2"];
		measureNum2 = [aDecoder decodeIntForKey:@"measureNum2"];
		steps2 = [aDecoder decodeIntForKey:@"steps2"];
		numBeams = [aDecoder decodeIntForKey:@"numBeams"];
		direction = [aDecoder decodeIntForKey:@"direction"];
		subBeams = [aDecoder decodeObjectForKey:@"subBeams"];
		if (activity == PASTING || activity == EXACT_PASTING) {
			savedWidth = [aDecoder decodeFloatForKey:@"savedWidth"];
		}
	}
	else {
		[aDecoder decodeValuesOfObjCTypes:"ffiiii", &beatPos2, &deltaBeat2, &measureNum2, &steps2, &numBeams, &direction];
		subBeams = [aDecoder decodeObject];
		if (activity == PASTING || activity == EXACT_PASTING) {
			[aDecoder decodeValueOfObjCType:"f" at:&savedWidth];
		}
	}
    enum1 = [subBeams objectEnumerator]; 
	while ((sBeam = [enum1 nextObject])) {
        [sBeam setMasterBeam:(NWBeam *)self];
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
	[newObj setSubBeams:subBeams];
}
/*******************************/
- (void)setSteps2:(int)s2 { steps2 = s2; }
/*******************************/
- (void)setSavedWidth:(float)sw { savedWidth = sw; }
- (void)setSubBeams:(NSMutableArray *)sB { subBeams = sB; }
/*******************************/
- (void)linkObjects:(ScoreView *)theScore
{
	NSEnumerator *enum1 = [subBeams objectEnumerator];
	id sBeam;
	score = theScore;
	while((sBeam = [enum1 nextObject])) {
		[sBeam setMasterBeam:(NWBeam *)self];
	}
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWNoteWriterMultiBeam *newObj = [[NWNoteWriterMultiBeam allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (NSMutableArray *)subBeams
{
    return subBeams;
}
/*******************************/
- (void)addSubBeam:(NWNoteWriterSubBeam *)sb
{
	[subBeams addObject:sb];
	if ([sb x2] > x2) x2 = [sb x2];
	if ([sb x1] < x1) x1 = [sb x1];
	[sb setMasterBeam:self];
}
/*******************************/
#define MAX_SUBBEAMS 12
static UInt64 cpArray[MAX_SUBBEAMS] = {0, 8, 16, 32, 64, 128, 256, 512, 1024, 2048, 4096, 8192 }; 
/*******************************/
- (id)checkCPAgainstRect:(NSRect)checkRect;
{
    NSRect cPRect;
	NWNoteWriterSubBeam *sb;
	int i;
    selectedCP = SELECT_NONE;
    cPRect = [self getControlRect1];
    if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect))) {
		selectedCP = SELECT_FIRST;
	}
	cPRect = [self getControlRect2];
	if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect)))
		selectedCP += SELECT_SECOND;
    for (i = 1; i < [subBeams count] && i < MAX_SUBBEAMS; i++) {
		sb = [subBeams objectAtIndex:i];
		cPRect = [sb getControlRect1];
		if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect))) {
			selectedCP = cpArray[i];
			return self;
		}			
	}
    if (selectedCP) return self;
    else return nil;
}
/*******************************/
- (float)extraX
{
	if ([subBeams count]) {
		switch (selectedCP) {
			case 8: if ([subBeams count] > 1)  return [[subBeams objectAtIndex:1] x1];
				break;
			case 16: if ([subBeams count] > 2)  return [[subBeams objectAtIndex:2] x1];
				break;
			case 32: if ([subBeams count] > 3)  return [[subBeams objectAtIndex:3] x1];
				break;
			case 64: if ([subBeams count] > 4)  return [[subBeams objectAtIndex:4] x1];
				break;
			case 128: if ([subBeams count] > 5)  return [[subBeams objectAtIndex:5] x1];
				break;
			case 256: if ([subBeams count] > 6)  return [[subBeams objectAtIndex:6] x1];
				break;
			case 512: if ([subBeams count] > 7)  return [[subBeams objectAtIndex:7] x1];
				break;
			case 1024: if ([subBeams count] > 8)  return [[subBeams objectAtIndex:8] x1];
				break;
			case 2048: if ([subBeams count] > 9)  return [[subBeams objectAtIndex:9] x1];
				break;
			case 4096: if ([subBeams count] > 10)  return [[subBeams objectAtIndex:10] x1];
				break;
			case 8192: if ([subBeams count] > 11)  return [[subBeams objectAtIndex:11] x1];
				break;
		}
	}
	return x1;
}
/*******************************/
/*******************************/
- (float)extraY
{
	if ([subBeams count]) {
		switch (selectedCP) {
			case 8: if ([subBeams count] > 1)  return [[subBeams objectAtIndex:1] y1];
				break;
			case 16: if ([subBeams count] > 2)  return [[subBeams objectAtIndex:2] y1];
				break;
			case 32: if ([subBeams count] > 3)  return [[subBeams objectAtIndex:3] y1];
				break;
			case 64: if ([subBeams count] > 4)  return [[subBeams objectAtIndex:4] y1];
				break;
			case 128: if ([subBeams count] > 5)  return [[subBeams objectAtIndex:5] y1];
				break;
			case 256: if ([subBeams count] > 6)  return [[subBeams objectAtIndex:6] y1];
				break;
			case 512: if ([subBeams count] > 7)  return [[subBeams objectAtIndex:7] y1];
				break;
			case 1024: if ([subBeams count] > 8)  return [[subBeams objectAtIndex:8] y1];
				break;
			case 2048: if ([subBeams count] > 9)  return [[subBeams objectAtIndex:9] y1];
				break;
			case 4096: if ([subBeams count] > 10)  return [[subBeams objectAtIndex:10] y1];
				break;
			case 8192: if ([subBeams count] > 11)  return [[subBeams objectAtIndex:11] y1];
				break;
		}
	}
	return y1;
}
/*******************************/
- (void)adjustToNewPointExtra:(NSPoint)newPos
{
	float newX = newPos.x;
	switch (selectedCP) {
		case 8: 
			if ([subBeams count] > 1) {
				[[subBeams objectAtIndex:1] setx1:newX];
				[[subBeams objectAtIndex:0] setx2:newX];
			}
			break;
		case 16: 
			if ([subBeams count] > 2) {
				[[subBeams objectAtIndex:2] setx1:newX];
				[[subBeams objectAtIndex:1] setx2:newX];
			}
			break;
		case 32: 
			if ([subBeams count] > 3) {
				[[subBeams objectAtIndex:3] setx1:newX];
				[[subBeams objectAtIndex:2] setx2:newX];
			}
			break;
		case 64: 
			if ([subBeams count] > 4) {
				[[subBeams objectAtIndex:4] setx1:newX];
				[[subBeams objectAtIndex:3] setx2:newX];
			}
			break;
		case 128: 
			if ([subBeams count] > 5) {
				[[subBeams objectAtIndex:5] setx1:newX];
				[[subBeams objectAtIndex:4] setx2:newX];
			}
			break;
		case 256: 
			if ([subBeams count] > 6) {
				[[subBeams objectAtIndex:6] setx1:newX];
				[[subBeams objectAtIndex:5] setx2:newX];
			}
			break;
		case 512: 
			if ([subBeams count] > 7) {
				[[subBeams objectAtIndex:7] setx1:newX];
				[[subBeams objectAtIndex:6] setx2:newX];
			}
			break;
		case 1024: 
			if ([subBeams count] > 8) {
				[[subBeams objectAtIndex:8] setx1:newX];
				[[subBeams objectAtIndex:7] setx2:newX];
			}
			break;
		case 2048: 
			if ([subBeams count] > 9) {
				[[subBeams objectAtIndex:9] setx1:newX];
				[[subBeams objectAtIndex:8] setx2:newX];
			}
			break;
		case 4096: 
			if ([subBeams count] > 10) {
				[[subBeams objectAtIndex:10] setx1:newX];
				[[subBeams objectAtIndex:9] setx2:newX];
			}
			break;
		case 8192: 
			if ([subBeams count] > 11) {
				[[subBeams objectAtIndex:11] setx1:newX];
				[[subBeams objectAtIndex:10] setx2:newX];
			}
			break;
	}
}
/*******************************/
- (BOOL)gotOtherCP
{
	if (selectedCP >= 8) {
		return YES;
	}
	return YES;
}
/*******************************/
- (void)dealloc

{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NSNoteWriterMultiBeam\n");
#endif	
	[subBeams removeAllObjects];
}
/*******************************/
@end
