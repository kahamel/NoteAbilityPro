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
#import "NWImages.h"
#import "NWGlobals.h"
#import "NWCodes.h"
extern char guidoString[];
/*******************************/
/*******************************/
#define TS_WIDTH2 (pointSize * .65)
#define TS_DOUBLEWIDTH (pointSize * .9)
#define TS_HEIGHT (pointSize)
#define TS_XOFFSET2 (pointSize * .25)
#define TS_DOUBLEXOFFSET (pointSize * .375)
#define TS_YOFFSET (pointSize * .5)
#define DOUBLE_DIGIT_ADD (pointSize *.125)
#define BARLINE_XOFFSET (pointSize * .3)
#define BRACE_XOFFSET (pointSize * .3)
#define COFF_X (pointSize / 6)
#define COFF_Y (pointSize / 4)

@implementation NWMoveableTimeSig

/*******************************/
- (id)init
{
    self = [super init];
    if (self) routineCode = MOVETIMESIG;
    return self;
}
/*******************************/
- (void)setx1:(float)x1Pos
{
    x1 = x2 = x1Pos;
}
/*******************************/
- (void)sety1:(float)y1Pos
{
    y1 = y2 = y1Pos;
}
/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
    x1 = x2 = pos.x;
    y1 = y2 = pos.y;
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
}
/*******************************/
- (void)adjustToSpine
{
    MSpine *spine = [score spineFromMeasure:measureNum];
    [self setx1:[spine getBeatPos:[self beatPos]] + [staffAssoc x1]];
    [self getExtendedEraseRect];
}
/*******************************/
- (void)adjustToStaff
{
    [self sety1:[staffAssoc y1] + (steps * [staffAssoc staffSpace])];
    [self getExtendedEraseRect];
}
/*******************************/
- (BOOL)buildQList:(NSMutableString *)stream
{
    if (voiceNum == 0){
         [stream appendFormat:@"\"#X\", \"insert\", \"timesig\", %d, %d, \";\", \";\"", num, type];
         return YES;
     }
     return NO;
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWMoveableTimeSig *newObj = [[NWMoveableTimeSig allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
    return self;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWMoveableTimeSig\n");
#endif	

}

/*******************************/
@end
