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
#import "NWNoteWriterStaff.h"

extern char guidoString[];
extern NSColor *keithColor;
/*******************************/
/*******************************/

@implementation NWNoteWriterStaff : NWNoteWriterImage

/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
        routineCode = NW_STAFF;
        numCP = 2;
    }
	return self;
}
/*******************************/
- (void)drawImage
{
    if (NSIntersectsRect(imageBounds,updateRect)) {    
        [self setColor];
        if (routineCode == SIX_LINE_STAFF)
            [DRAWER PSSixStaff:x1 : y1- (pointSize * 1.25) : x2 : pointSize];
        else
            [DRAWER PSStaff:x1 : y1-pointSize : x2 : pointSize];
        [self drawCP];
//		[self drawLabels];
        [self drawReference];
	}
}
/*******************************/
- (void)drawReference
{
    char theNum[4];
    if ([NSGraphicsContext currentContextDrawingToScreen]) {
        sprintf((char *)theNum,"%d", staffNum + 1);
    [DRAWER placeColouredCharAt:(char *)theNum : x2 + REFNUM_OFFSET_H : y1 - pointSize +  (pointSize * REFNUM_OFFSET_V) : [NSFont fontWithName:@"Helvetica" size:pointSize * REFNUM_SIZE] : keithColor];	}
}
/*******************************/
- (void)calcOffsets
{
    [score checkInSameMeasure:self];
    beatPos = [score getBeatPosFromX:x1 inMeasure:measureNum];
    [self setStaffAssoc:[score topStaffOnPage:measureNum]];  // keep staff fixed to top of page...
    [self countSteps];
    xOffset = y1 - ([staffAssoc y1] + (steps * [staffAssoc staffSpace]));
}
/****************************/
- (float)staffSpace
{
    return pointSize / 8;
}
/****************************/
- (float)staffLine
{
    return pointSize / 4;
}
/****************************/
- (void)setStaffNum:(int)theNum
{
    staffNum = theNum;
}
/****************************/
- (int)staffNum
{
    return staffNum;
}
/****************************/
- (void)setGStaffNum:(int)theNum
{
    
}
/****************************/
- (void)setNWIndex:(int)ind { index = ind; }
- (int)index { return index; }
/****************************/
- (int)gStaffNum
{
    return 0;
}
/*******************************/
- (void)setMeasureNum2:(int)mNum2
{
    measureNum2 = mNum2;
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
- (int)steps2
{
    return steps2;
}
/*******************************/
- (void)countSteps2
{
	steps2 = iRound((y2-[staffAssoc y1]) / ([staffAssoc pointSize]/ 8));
}
/*******************************/
- (void)calcOffsets2
{
	measureNum2 = [score findMeasureFromCoords:x2 :y2];
	beatPos2 = [score getBeatPosFromX:x2 inMeasure:measureNum2];
	[self countSteps2];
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
- (void)adjustToNewPoint:(NSPoint)pos
{
    [self setx1:pos.x];
    [self sety1:pos.y];
	[self calcOffsets];
}
/*******************************/
- (void)adjustToNewPoint2:(NSPoint)pos
{
    [self setx2:pos.x];
    [self sety2:pos.y];
	[self calcOffsets2];
}
/*******************************/
- (void)afterMove
{
	[[[[score voices] objectAtIndex:voiceNum] objectAtIndex:measureNum] adjustImagesToStaff];
}
/*******************************/
- (void)adjustToStaff
{
    [self sety1:[staffAssoc y1] + (steps * [staffAssoc staffSpace]) + xOffset];
}
/*******************************/
- (void)sety1:(float)y1Pos
{
    y1 = y2 = y1Pos;
    [self getExtendedEraseRect];
}
/*******************************/
- (void)sety2:(float)y2Pos
{
    y1 = y2 = y2Pos;
    [self getExtendedEraseRect];
}
/*******************************/
// FOR PASTE NEED TO CREATE A NEW staffNum
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
 	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
		[aCoder encodeInt:measureNum2 forKey:@"measureNum2"];
		[aCoder encodeInt:steps2 forKey:@"steps2"];
		[aCoder encodeInt:staffNum forKey:@"staffNum"];
		[aCoder encodeFloat:beatPos2 forKey:@"beatPos2"];
		[aCoder encodeFloat:deltaBeat2 forKey:@"deltaBeat2"];
		[aCoder encodeFloat:savedWidth forKey:@"savedWidth"];
		[aCoder encodeInt:index forKey:@"index"];
	}
	else {
	   [aCoder encodeValuesOfObjCTypes:"iiifffi", &measureNum2, &steps2, &staffNum, &beatPos2, &deltaBeat2, &savedWidth, &index];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
	if ([CONTROLLER importFromIPad] == YES) {
		measureNum2 = [aDecoder decodeIntForKey:@"measureNum2"];
		steps2 = [aDecoder decodeIntForKey:@"steps2"];
		staffNum = [aDecoder decodeIntForKey:@"staffNum"];
		beatPos2 = [aDecoder decodeFloatForKey:@"beatPos2"];
		deltaBeat2 = [aDecoder decodeFloatForKey:@"deltaBeat2"];
		savedWidth = [aDecoder decodeFloatForKey:@"savedWidth"];
		index = [aDecoder decodeIntForKey:@"index"];
	}
	else {

		[aDecoder decodeValuesOfObjCTypes:"iiifffi", &measureNum2, &steps2, &staffNum, &beatPos2, &deltaBeat2, &savedWidth, &index];
	}
    return self;
}
/*******************************/
- (void)linkObjects:(ScoreView *)theScore
{
	score = theScore;
	[[[score pageList] objectAtIndex:measureNum] addNWStaff:self];
}
/****************************/
- (float)top
{
    switch (routineCode) {
        case STAFF: return (y1 - pointSize + pointSize);
        case ONE_LINE_STAFF: return (y1 - pointSize + (pointSize * .75));
        case TWO_LINE_STAFF: return (y1 - pointSize + pointSize);
        case THREE_LINE_STAFF: return (y1 - pointSize + pointSize);
        case FOUR_LINE_STAFF: return (y1 - pointSize + pointSize * .75);
        case SIX_LINE_STAFF: return (y1 - pointSize + (pointSize * 1.25));
        case ONE_SIX_STAFF: return (y1 - pointSize + (pointSize * 1.25));
		case ONE_FIVE_STAFF: return (y1 - pointSize + pointSize);
		case ONE_FOUR_STAFF: return (y1 - pointSize + pointSize * .75);
		case TWO_FOUR_STAFF: return (y1 - pointSize + pointSize);
		case ONE_THREE_FIVE_STAFF: return (y1 - pointSize + pointSize);
		case ONE_TWO_FIVE_STAFF: return (y1 - pointSize + pointSize);
		case ONE_FOUR_FIVE_STAFF: return (y1 - pointSize + pointSize);
		case ONE_TWO_THREE_FIVE_STAFF: return (y1 - pointSize + pointSize);
		case ONE_TWO_FOUR_FIVE_STAFF: return (y1 - pointSize + pointSize);
		case ONE_THREE_FOUR_FIVE_STAFF: return (y1 - pointSize + pointSize);
		case ONE_THREE_FIVE_SEVEN_STAFF: return (y1 - pointSize + (pointSize * 1.5));
		case SOUND_STAFF: return (y1 - pointSize + (pointSize * 1.5));
		default: return (y1 - pointSize + pointSize);
    }
    return (y1 - pointSize + pointSize);
}
/*******************************/
- (float)bottom
{
    switch (routineCode) {
        case STAFF: return y1;
        case ONE_LINE_STAFF: return (y1 - pointSize + (pointSize * .25));
        case TWO_LINE_STAFF: return (y1  - pointSize+ (pointSize * .25));
        case THREE_LINE_STAFF: return y1 - pointSize;
        case FOUR_LINE_STAFF: return y1 - pointSize;
        case SIX_LINE_STAFF: return y1 - pointSize;
        case ONE_SIX_STAFF: return y1 - pointSize;
		case ONE_FIVE_STAFF: return y1 - pointSize;
		case ONE_FOUR_STAFF: return y1 - pointSize;
		case TWO_FOUR_STAFF: return y1 - pointSize;
		case ONE_THREE_FIVE_STAFF: return y1 - pointSize;
		case ONE_TWO_FIVE_STAFF: return y1 - pointSize;
		case ONE_FOUR_FIVE_STAFF: return y1 - pointSize;
		case ONE_TWO_THREE_FIVE_STAFF: return y1 - pointSize;
		case ONE_TWO_FOUR_FIVE_STAFF: return y1 - pointSize;
		case ONE_THREE_FOUR_FIVE_STAFF: return y1 - pointSize;
		case ONE_THREE_FIVE_SEVEN_STAFF: return y1 - pointSize;
		case SOUND_STAFF: return y1 - pointSize;
        default: return y1 - pointSize;
    }
    return y1 - pointSize;
}
/****************************/
- (float)midLine
{
    switch (routineCode) {
        case STAFF: return (y1 - pointSize + (pointSize *.5));
        case ONE_LINE_STAFF: return (y1 - pointSize + (pointSize * .5));
        case TWO_LINE_STAFF: return (y1 - pointSize + (pointSize * .5));
        case THREE_LINE_STAFF: return (y1 - pointSize + (pointSize * .5));
        case FOUR_LINE_STAFF: return (y1 - pointSize + (pointSize * .5));
        case SIX_LINE_STAFF: return (y1 - pointSize + (pointSize * .5));
        case ONE_SIX_STAFF: return (y1 - pointSize + (pointSize * .5));
		case ONE_FIVE_STAFF: return (y1 - pointSize + (pointSize * .5));
		case ONE_FOUR_STAFF: return (y1 - pointSize + (pointSize * .5));
		case TWO_FOUR_STAFF: return (y1 - pointSize + (pointSize * .5));
		case ONE_THREE_FIVE_STAFF: return (y1 - pointSize + (pointSize * .5));
		case ONE_TWO_FIVE_STAFF: return (y1 - pointSize + (pointSize * .5));
		case ONE_FOUR_FIVE_STAFF: return (y1 - pointSize + (pointSize * .5));
		case ONE_TWO_THREE_FIVE_STAFF: return (y1 - pointSize + (pointSize * .5));
		case ONE_TWO_FOUR_FIVE_STAFF: return (y1 - pointSize + (pointSize * .5));
		case ONE_THREE_FOUR_FIVE_STAFF: return (y1 - pointSize + (pointSize * .5));
		case ONE_THREE_FIVE_SEVEN_STAFF: return (y1 - pointSize + (pointSize * .625));
 		case SOUND_STAFF: return (y1 - pointSize + (pointSize * .625));
		default: return (y1 - pointSize + (pointSize * .5));
    }
    return (y1 - pointSize + (pointSize *.5));
}
/*******************************/
- (void)setSteps2:(int)s2 { steps2 = s2; }
/*******************************/
- (void)setSavedWidth:(float)sw { savedWidth = sw; }
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
    [newObj setBeatPos2:beatPos2];
    [newObj setMeasureNum2:measureNum2];
    [newObj setSteps2:steps2];
    [newObj setDeltaBeat2:deltaBeat2];
    [newObj setSavedWidth:savedWidth];
    [newObj setStaffNum:staffNum];
    [newObj setGStaffNum:gStaffNum];
	[newObj setNWIndex:index];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWNoteWriterStaff *newObj = [[NWNoteWriterStaff allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect = NSMakeRect(x1 - (pointSize * .1), y1 - (pointSize * 1.15), (x2 - x1) + (pointSize * 2.2), pointSize * 1.2);
    return theRect;
}
/*******************************/
- (NSRect)getExtendedEraseRect
{
    imageBounds = NSMakeRect(x1 - (pointSize * .1), y1 - (pointSize * 1.15), (x2 - x1) + (pointSize * 2.2), pointSize * 1.2);
    return imageBounds;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NoteWriterStaff\n");
#endif	

}
/*******************************/

@end
