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
#import "ornamentDefs.h"
/*******************************/
#define BEAM_HEIGHT (pointSize / 8)
#define BEAM_CENTRE (pointSize / 16)
#define BEAM_DISTANCE (pointSize / 5)
#define MAX_BEAMS 9
#define MIN_BEAMS 1
/*******************************/

@implementation NWMoveableBeam : NWGraphics

/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
        numBeams = 1;
        numCP = 2;
        routineCode = MOVEBEAM;
    }
    return self;
}
/*******************************/
- (void)drawImage
{
    register int i;
    float y1Pos = y1;
    float y2Pos = y2;
    if (NSIntersectsRect(imageBounds,updateRect)) {    
        [self setColor];
        for (i = 0; i < numBeams; i++) {
            [DRAWER PSDrawBeam:x1 :y1Pos :x2 :y2Pos :BEAM_HEIGHT];
            y1Pos -= BEAM_DISTANCE;
            y2Pos -= BEAM_DISTANCE;
        }
        [self drawCP];
    }
}
/*******************************/
- (void)setNumBeams:(int)newBeams
{
    numBeams = newBeams;
    if (numBeams <= 0) numBeams = MIN_BEAMS;
    else if (numBeams > MAX_BEAMS) numBeams = MAX_BEAMS;
}
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect;
    float extra = numBeams * pointSize * .25;
    if (x2 > x1) {
        if (y2 > y1)
            theRect = NSMakeRect(x1, y1-extra, x2 - x1, y2 - y1 + extra);
        else theRect = NSMakeRect(x1, y2-extra, x2 - x1, y1 - y2 + extra);
    }
    else {
        if (y2 > y1)
            theRect = NSMakeRect(x2, y1- extra, x1 - x2, y2 - y1 + extra);
        else theRect = NSMakeRect(x2, y2-extra, x1 - x2, y1 - y2 + extra);
    }
    return NSInsetRect(theRect, pointSize * -.25, pointSize * -.5);
}
/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
    short x1Pos = (short)(nWXCoord((int)x1));
    short y1Pos = (short)([CONVERTER nWYCoord:(int)y1]);
    short x2Pos = (short)(nWXCoord((int)x2));
    short y2Pos = (short)([CONVERTER nWYCoord:(int)y2]);
    short dir = NWBEAM_DRAWS_DOWN;
    short num = (short)numBeams;
    x1Pos += NWBEAM_OFFSET;
    x2Pos += NWBEAM_OFFSET;
    if (x1Pos <= x2Pos) writeNWSingleBeam(x1Pos, y1Pos, x2Pos, y2Pos, num, dir, outStream);
    else writeNWSingleBeam(x2Pos, y2Pos, x1Pos, y1Pos, num, dir, outStream);
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
    [newObj setNumBeams:numBeams];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWMoveableBeam *newObj = [[NWMoveableBeam allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	[super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
	    [aCoder encodeInt:numBeams forKey:@"numBeams"];
	}
	else {
    	[aCoder encodeValueOfObjCType:"i" at:&numBeams];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
	if ([CONTROLLER importFromIPad] == YES)
		numBeams = [aDecoder decodeIntForKey:@"numBeams"];
    else [aDecoder decodeValueOfObjCType:"i" at:&numBeams];
    return self;
}
/*******************************/
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWMoveableBeam\n");
#endif	

}

/*******************************/
@end
