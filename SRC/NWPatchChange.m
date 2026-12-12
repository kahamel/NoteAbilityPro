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

@implementation NWPatchChange : NWImage

/*******************************/
- (id)init
{
    self = [super init];
    if (self) isVisible = YES;
    return self;
}
/*******************************/
- (void)drawImage
{
    if (NSIntersectsRect(imageBounds,updateRect)) {    
		if ([NSGraphicsContext currentContextDrawingToScreen]) {
			[self setColor];
            [DRAWER PSPatchChange:x1 :y1 :pointSize / 2 :num];
			[self drawCP];
		}
		else if([[CONTROLLER getPreferences] shouldPrintPatches]) {
			[self setColor];
            [DRAWER PSPatchChange:x1 :y1 :pointSize / 2 :num];
		}
    }
}
/*******************************/
- (void)setNumber:(int)theNum
{
    num = theNum;
}
/*******************************/
- (int)patchNumber
{
    return num;
}
/*******************************/
- (void)setIsVisible:(BOOL)yesOrNo
{
    isVisible = yesOrNo;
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
    [stream appendFormat:@"\"#X\", \"insert\", \"patchChange\", %d, \";\", \";\"", num];
	return YES;
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
    [(NWPatchChange *)newObj setNumber:num];
    [newObj setIsVisible:isVisible];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWPatchChange *newObj = [[NWPatchChange allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
	    [aCoder encodeInt:num forKey:@"num"];
	    [aCoder encodeBool:isVisible forKey:@"isVisible"];
	}
	else {
	    [aCoder encodeValuesOfObjCTypes:"ic",&num, &isVisible];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
	if ([CONTROLLER importFromIPad] == YES) {
	    num = [aDecoder decodeIntForKey:@"num"];
	    isVisible = [aDecoder decodeBoolForKey:@"isVisible"];
	}
	else {
    	[aDecoder decodeValuesOfObjCTypes:"ic",&num, &isVisible];
	}
    return self;
}
/*******************************/
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWPatchChange\n");
#endif	

}
/*******************************/
/*******************************/
@end
