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
#import "NWNoteWriterBarline.h"
/*******************************/
/*******************************/

/*******************************/
#define BARLINE_WIDTH (pointSize / 48)
#define BL_DOUBLE_WIDTH (pointSize / 8)
#define REPEAT_WIDTH (pointSize * .12)
#define DOUBLE_BARLINE_WIDTH (pointSize * .18)
#define NW_DOUBLE_BARLINE_WIDTH (pointSize * .14)
#define DOUBLE_BARLINE_OFFSET (pointSize * .28)
#define BACK_BARLINE_OFFSET (pointSize * .2)
#define RBACK_BARLINE_OFFSET (pointSize * .24)
#define REP_OFFSET (pointSize * .5)
#define NW_REP_OFFSET (pointSize * .35)
#define REP_START_OFFSET (pointSize * .1)
#define NW_THIN_OFFSET 3
#define RFOR_BARLINE_OFFSET (pointSize * .032)
#define BL_XOFFSET (pointSize * .25)
#define BL_YOFFSET (pointSize * .2)
#define BL_WIDTH (pointSize * .5)
#define BL_HEIGHT (pointSize * .4)
#define REPEAT_START_IN (pointSize * .125)

@implementation NWNoteWriterBarline : NWNoteWriterImage

/*******************************/
- (id)init
{
    self = [super init];
    if (self) numCP = 2;
    return self;
}
/*******************************/
- (void)drawImage
{
    if (NSIntersectsRect(imageBounds,updateRect)) {    
        [self setColor];
        switch (routineCode) {
			case NW_BL: [self drawBarline]; break;
            case NW_DBL: [self drawDouble]; break;
            case NW_REPEATF: [self drawRepStart]; break;
            case NW_REPEATB: [self drawRepEnd]; break;
        }
		[self drawCP];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawBarline
{
    [DRAWER drawLineWithWidth:x1 :y1 :x1 : y2 : BARLINE_WIDTH];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawDotted
{
    [DRAWER PSDottedBarline:x1 :y1 :x2 :y2 :pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawDouble
{
    float xPos = x1 + NW_DOUBLE_BARLINE_WIDTH;
    [DRAWER drawLineWithWidth:xPos - (DOUBLE_BARLINE_WIDTH *.3) :y1 : xPos-(DOUBLE_BARLINE_WIDTH *.3) : y2 : DOUBLE_BARLINE_WIDTH];
    [DRAWER drawLineWithWidth:xPos - DOUBLE_BARLINE_OFFSET : y1 : xPos - DOUBLE_BARLINE_OFFSET : y2 : BARLINE_WIDTH];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)drawRepStart
{
    float xPos = x1 + REPEAT_START_IN;
    [DRAWER drawLineWithWidth:xPos  : y1 : xPos : y2 : BARLINE_WIDTH];
    [DRAWER drawLineWithWidth:xPos - BACK_BARLINE_OFFSET :y1 : xPos- BACK_BARLINE_OFFSET : y2 : DOUBLE_BARLINE_WIDTH];
    [self drawRepeatDotsAt:xPos + REP_START_OFFSET];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawRepeatDotsAt:(float)xPos
{
    [DRAWER setMusicFont:pointSize];
    [DRAWER placeMusicCharCodeAt:CG_REPEATDOTS : 1 : xPos : y2 :  pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawRepEnd
{
    [self drawDouble];
    [self drawRepeatDotsAt:x1 - NW_REP_OFFSET];
}
/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
    [self setx1:pos.x];
    y1 = pos.y;
}
/*******************************/
- (void)adjustToNewPoint2:(NSPoint)pos
{
    [self setx1: pos.x];
    y2 = pos.y;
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
    [self countSteps2];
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
- (void)sety2:(float)y2Pos
{
    y2 = y2Pos;
}
/*******************************/
- (void)adjustToStaff
{
    [self sety1:[staffAssoc y1] + (steps * [staffAssoc staffSpace])];
    [self sety2:[staffAssoc y1] + (steps2 * [staffAssoc staffSpace])];
}
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect;
    if (y2 > y1)
        theRect = NSMakeRect(x1 - (pointSize * .5), y1 - BL_YOFFSET, pointSize, (y2 - y1) + BL_HEIGHT);
    else theRect = NSMakeRect(x1 - (pointSize * .5), y2 - BL_YOFFSET, pointSize, (y1 - y2) + BL_HEIGHT);
    return theRect;
}
/*******************************/
- (void)countSteps2
{
    steps2 = iRound((y2 - [staffAssoc y1]) / [staffAssoc staffSpace]);
}
/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
    short y1Pos = (short)([CONVERTER nWYCoord:(int)y1]);
    short x1Pos = (short)(nWGrid(nWXCoord((int)x1)));
    short y2Pos = (short)([CONVERTER nWYCoord:(int)y2]);
    switch (routineCode) {
        case NW_BL:
            writeNWBarline(x1Pos, y1Pos, y2Pos, outStream); break;
        case NW_DBL:
            writeNWDBarline(x1Pos, y1Pos, y2Pos, outStream); break;
        case NW_REPEATF:
            writeNWRepeatStart(x1Pos, y1Pos, y2Pos, outStream); break;
        case NW_REPEATB:
            writeNWRepeatEnd(x1Pos, y1Pos, y2Pos, outStream); break;
    }
}
/*******************************/
- (void)setSteps2:(int)s2 { steps2 = s2; }
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
    [newObj setSteps2:steps2];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWNoteWriterBarline *newObj = [[NWNoteWriterBarline allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
	   [aCoder encodeInt:steps2 forKey:@"steps2"];
	}
	else {
	    [aCoder encodeValuesOfObjCTypes:"i", &steps2];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
	if ([CONTROLLER importFromIPad] == YES) {
  		steps2 = [aDecoder decodeIntForKey:@"steps2"];
	}
	else {
	    [aDecoder decodeValuesOfObjCTypes:"i", &steps2];
	}
    return self;
}
/*******************************/
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWMoveableBarline\n");
#endif	

}

/*******************************/
@end
