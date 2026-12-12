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
#import "NWImages.h"
#import "NWGlobals.h"
#import "NWCodes.h"
#import "restDefs.h"
/*******************************/

@implementation NWGraceRest

/*******************************/
- (id)init
{
    self = [super init];
    return self;    
}
/*******************************/
- (void)drawImage
{
    if (NSIntersectsRect(imageBounds,updateRect)) {    
        [self setColor];
        switch (routineCode) {
            case GRACEWHOLEREST: [self drawWhole]; break;
            case GRACEHALFREST: [self drawHalf]; break;
            case GRACEQUARTERREST: [self drawQuarter]; break;
            case GRACEEIGHTHREST: [self drawEighth]; break;
            case GRACESIXTEENREST: [self drawSixteenth]; break;
            case GRACETHIRTYREST: [self drawThirtySecond]; break;
            case GRACESIXTYREST: [self drawSixtyFourth]; break;
            case GRACEONETWENTYREST: [self drawOneTwentyEighth]; break;
        }
    }
}
/*********************************************/
- (void)halveDuration
{
	switch (routineCode) {
		case GRACEWHOLEREST: routineCode = GRACEHALFREST; break;
		case GRACEHALFREST: routineCode = GRACEQUARTERREST; break;
		case GRACEQUARTERREST: routineCode = GRACEEIGHTHREST; break;
		case GRACEEIGHTHREST: routineCode = GRACESIXTEENREST; break;
		case GRACESIXTEENREST: routineCode = GRACETHIRTYREST; break;
		case GRACETHIRTYREST: routineCode = GRACESIXTYREST; break;
		case GRACESIXTYREST: routineCode = GRACEONETWENTYREST; break;
	}
	[self recalcDuration];
}
/*******************************/
- (void)doubleDuration
{
	switch (routineCode) {
		case GRACEHALFREST: routineCode = GRACEWHOLEREST; break;
		case GRACEQUARTERREST: routineCode = GRACEHALFREST; break;
		case GRACEEIGHTHREST: routineCode = GRACEQUARTERREST; break;
		case GRACESIXTEENREST: routineCode = GRACEEIGHTHREST; break;
		case GRACETHIRTYREST: routineCode = GRACESIXTEENREST; break;
		case GRACESIXTYREST: routineCode = GRACETHIRTYREST; break;
		case GRACEONETWENTYREST: routineCode = GRACESIXTYREST; break;
	}
	[self recalcDuration];
}
/*******************************/

/*******************************/
- (void)setRhythm:(int)newRhythm
{
    routineCode = newRhythm + GRACEWHOLEREST;
    [self recalcDuration];
}
/*******************************/
- (NSRect)getImageRect
{
    NSRect theRect;
    switch (routineCode) {
        case GRACEWHOLEREST:
            theRect = NSMakeRect(x1 - WR_XOFFSET, y1 -
                                 WR_YOFFSET, WR_WIDTH, WR_HEIGHT);
            break;
        case GRACEHALFREST:
            theRect = NSMakeRect(x1 - HR_XOFFSET, y1 -
                                 HR_YOFFSET, HR_WIDTH, HR_HEIGHT);
            break;
        case GRACEQUARTERREST:
            theRect = NSMakeRect(x1 - QR_XOFFSET, y1 -
                                 QR_YOFFSET, QR_WIDTH, QR_HEIGHT);
            break;
        case GRACEEIGHTHREST:
            theRect = NSMakeRect(x1 - ER_XOFFSET, y1 -
                                 ER_YOFFSET, ER_WIDTH, ER_HEIGHT);
            break;
        case GRACESIXTEENREST:
            theRect = NSMakeRect(x1 - SR_XOFFSET, y1 -
                                 SR_YOFFSET, SR_WIDTH, SR_HEIGHT);
            break;
        case GRACETHIRTYREST:
            theRect = NSMakeRect(x1 - TR_XOFFSET, y1 -
                                 TR_YOFFSET, TR_WIDTH, TR_HEIGHT);
            break;
        case GRACESIXTYREST:
		case GRACEONETWENTYREST:
            theRect = NSMakeRect(x1 - SFR_XOFFSET, y1 -
                                 SFR_YOFFSET, SFR_WIDTH, SFR_HEIGHT);
            break;
        default: theRect = NSMakeRect(0,0,0,0);
    }
    return theRect;
}
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect;
    switch (routineCode) {
        case GRACEWHOLEREST:
            theRect = NSMakeRect(x1 - WR_XOFFSET, y1 -
                                 WR_YOFFSET, WR_WIDTH, WR_HEIGHT);
            break;
        case GRACEHALFREST:
            theRect = NSMakeRect(x1 - HR_XOFFSET, y1 -
                                 HR_YOFFSET, HR_WIDTH, HR_HEIGHT);
            break;
        case GRACEQUARTERREST:
            theRect = NSMakeRect(x1 - QR_XOFFSET, y1 -
                                 QR_YOFFSET, QR_WIDTH, QR_HEIGHT);
            break;
        case GRACEEIGHTHREST:
            theRect = NSMakeRect(x1 - ER_XOFFSET, y1 -
                                 ER_YOFFSET, ER_WIDTH, ER_HEIGHT);
            break;
        case GRACESIXTEENREST:
            theRect = NSMakeRect(x1 - SR_XOFFSET, y1 -
                                 SR_YOFFSET, SR_WIDTH, SR_HEIGHT);
            break;
        case GRACETHIRTYREST:
            theRect = NSMakeRect(x1 - TR_XOFFSET, y1 -
                                 TR_YOFFSET, TR_WIDTH, TR_HEIGHT);
            break;
        case GRACESIXTYREST:
        case GRACEONETWENTYREST:
            theRect = NSMakeRect(x1 - SFR_XOFFSET, y1 -
                                 SFR_YOFFSET, SFR_WIDTH, SFR_HEIGHT);
            break;
        default: theRect = NSMakeRect(0,0,0,0);
    }
    return theRect;
}
/*******************************/
- (float)noteWidth
{
    switch (routineCode) {
        case GRACEWHOLEREST: return WR_WIDTH;
        case GRACEHALFREST: return HR_WIDTH;
        case GRACEQUARTERREST: return QR_WIDTH;
        case GRACEEIGHTHREST: return ER_WIDTH;
        case GRACESIXTEENREST: return SR_WIDTH;
        case GRACETHIRTYREST: return TR_WIDTH;
        case GRACESIXTYREST: return SFR_WIDTH;
        case GRACEONETWENTYREST: return SFR_WIDTH;
    }
    return DEF_WIDTH;
}
/*******************************/
- (BOOL)onLine
{
    if (steps % 2 == 0) return YES;
    else return NO;
}
/*******************************/
- (float)endBeatPos
{
    return beatPos + noteDuration;
}
/*******************************/
- (void)setNADuration:(float)dur
{
    noteDuration = dur;
}
/*******************************/
- (float)noteDuration
{
    return noteDuration;
}
/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
    float height = y2 - y1;
    x1 = x2 = pos.x;
    y1 = pos.y;
    y2 = y1 + height;
}
/*******************************/
- (void)adjustToNewPoint2:(NSPoint)pos
{
    [self sety2:pos.y];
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
- (void)setx1:(float)x1Pos
{
    x1 = x2 = x1Pos;
}
/*******************************/
- (void)sety1:(float)y1Pos
{
    y1 = y1Pos;
}
/*******************************/
- (void)adjustToStaff
{
    float height = y2 - y1;
    [self sety1:[staffAssoc y1] + (steps * [staffAssoc staffSpace])];
    [self sety2:y1 + height];
    [self getExtendedEraseRect];
}
/*******************************/
- (void)adjustToSpine
{
    id spine = [score spineFromMeasure:measureNum];
    [self setx1:[spine getBeatPos:beatPos] + [staffAssoc x1]];
    [self getExtendedEraseRect];
}
/*******************************/
- (void)saveXPos
{
}
/*******************************/
- (void)restrainMove:(NSPoint *)newPos;
{
}
/*******************************/
- (void)buildGuido:(NSMutableString *)stream
{
	// DO NOT INCLUDE GRACE RESTS FOR NOW....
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
- (void)copyDataTo:newObj
{
    [super copyDataTo:newObj];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWGraceRest *newObj = [[NWGraceRest allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWGraceRest\n");
#endif	

}

/*******************************/

@end
