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

#define PC_XOFFSET (pointSize * .5)
#define PC_YOFFSET (pointSize * .5)
#define PC_WIDTH (pointSize)
#define PC_HEIGHT (pointSize)

/*******************************/
/*******************************/

@implementation NWPedalChange : NWImage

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
		if ([NSGraphicsContext currentContextDrawingToScreen]) {
			[[NSColor darkGrayColor] set];
            if (isDown) [DRAWER PSPedalDown:x1 : y1 : pointSize];
			else [DRAWER PSPedalUp:x1 : y1 : pointSize];
			[self drawCP];
			[[NSColor blackColor] set];

		}
		else if([[CONTROLLER getPreferences] shouldPrintPedals]) {
			[[NSColor darkGrayColor] set];
			if (isDown) [DRAWER PSPedalDown:x1 : y1 : pointSize];
			else [DRAWER PSPedalUp:x1 : y1 : pointSize];
			[[NSColor blackColor] set];
		}
    }
}
/*******************************/
- (void)setIsDown:(BOOL)value
{
    isDown = value;
}
/*******************************/
- (BOOL)isDown
{
    return isDown;
}
/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
    x1 = x2 = pos.x;
    y1 = y2 = [staffAssoc y1] - ( pointSize * .25 );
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
- (void)setx1:(float)x1Pos
{
    x1 = x2 = x1Pos;
}
/*******************************/
- (void)sety1:(float)y1Pos
{
    y1 = y2 = [staffAssoc y1] - ( pointSize * .25 );
}
/*******************************/
- (void)adjustToStaff
{
    [self sety1:[staffAssoc y1] + (steps * [staffAssoc staffSpace])];
}
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect = NSMakeRect(x1 - PC_XOFFSET, y1 - PC_YOFFSET, PC_WIDTH, PC_HEIGHT);
    return theRect;
}
/*******************************/
- (BOOL)buildQList:(NSMutableString *)stream
{
    [stream appendFormat:@"\"#X\", \"insert\", \"pedalChange\", %d, \";\", \";\"", isDown];
	return YES;
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
    [newObj setIsDown:isDown];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWPedalChange *newObj = [[NWPedalChange allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
	    [aCoder encodeBool:isDown forKey:@"isDown"];
	}
	else {
	    [aCoder encodeValuesOfObjCTypes:"c",&isDown];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
	if ([CONTROLLER importFromIPad] == YES) {
	    isDown = [aDecoder decodeBoolForKey:@"isDown"];
	}
	else {
   		[aDecoder decodeValuesOfObjCTypes:"c",&isDown];
	}
    return self;
}
/*******************************/
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWPedalChange\n");
#endif	

}
/*******************************/
/*******************************/
@end
