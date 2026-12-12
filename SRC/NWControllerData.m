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
#import "NWControllerData.h"

extern char guidoString[];

#define DIST_BELOW ([staffAssoc pointSize] * 1.5);

#define PC_XOFFSET (pointSize * .5)
#define PC_YOFFSET (pointSize * .5)
#define PC_WIDTH (pointSize)
#define PC_HEIGHT (pointSize)

/*******************************/

@implementation NWControllerData : NWPatchChange

/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
        controllerNum = -1;
        num = -1;
    }
	return self;
}

/*******************************/
- (void)drawImage
{
	if (num >= 0 && controllerNum >= 0) {
		if (NSIntersectsRect(imageBounds,updateRect)) {    
			if ([NSGraphicsContext currentContextDrawingToScreen]) {
				[self setColor];
                [DRAWER PSControllerData:x1 :y1 :pointSize / 2.4 :controllerNum :num];
 				[self drawCP];
			}
			else if([[CONTROLLER getPreferences] shouldPrintPatches]) {
				[self setColor];
                [DRAWER PSControllerData:x1 :y1 :pointSize / 2.4 :controllerNum :num];
			}
			[[NSColor blackColor] set];
		}
	}
}
/*******************************/
- (void)setColor
{
    if (isSelected) [[CONTROLLER selectionColour] set];
    else [[NSColor greenColor] set];
}

/*******************************/
- (void)parseDataFrom:(char *)str
{
	NSString *string = [NSString stringWithUTF8String:str];
	NSArray *array = [string componentsSeparatedByString:@"-"];
	if ([array count] < 2) {
		controllerNum = -1;
		num = -1;
	}
	else {
		controllerNum = [[array objectAtIndex:0] intValue];
		num = [[array objectAtIndex:1] intValue];
	}
}
/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
    x1 = x2 = pos.x;
    y1 = y2 = [staffAssoc y1] - ( pointSize * .75 );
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
    y1 = y2 = [staffAssoc y1] - ( pointSize * .75 );
}
/*******************************/
- (void)adjustToStaff
{
    [self sety1:[staffAssoc y1] + (steps * [staffAssoc staffSpace])];
}
/*******************************/
- (BOOL)buildQList:(NSMutableString *)stream
{
    [stream appendFormat:@"\"#X\", \"insert\", \"ccData\", %d, \";\", \";\"", num];
	return YES;
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
	[newObj setControllerNum:controllerNum];
}
/*******************************/
- (void)setControllerNum:(int)c
{
	controllerNum = c;
}
- (int)controllerNum { return controllerNum; }
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWControllerData *newObj = [[NWControllerData allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
	    [aCoder encodeInt:controllerNum forKey:@"controllerNum"];
	}
	else {
		[aCoder encodeValuesOfObjCTypes:"i", &controllerNum];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
	if ([CONTROLLER importFromIPad] == YES) controllerNum = [aDecoder decodeIntForKey:@"controllerNum"];
 	else [aDecoder decodeValuesOfObjCTypes:"i", &controllerNum];
    return self;
}
/*******************************/
#define WIDTH_0 pointSize * .5
#define WIDTH_1 pointSize * .75
#define WIDTH_2 pointSize * 1.0


- (NSRect)getEraseRect
{
    NSRect theRect;
    float sWidth = (controllerNum > 100 ? WIDTH_2 : WIDTH_1);
    if (controllerNum > 100) sWidth += WIDTH_2;
    else if (controllerNum > 10) sWidth += WIDTH_1;
    else sWidth += WIDTH_0;
    theRect = NSMakeRect(x1 - (sWidth * .5), y1 - PC_YOFFSET, sWidth, PC_HEIGHT);
    return theRect;
}

/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWControllerData\n");
#endif	

}
/*******************************/
/*******************************/
@end
