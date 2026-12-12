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
#import "NWBankChange.h"

extern char guidoString[];

#define PC_XOFFSET (pointSize * .5)
#define PC_YOFFSET (pointSize * .5)
#define PC_WIDTH (pointSize)
#define PC_HEIGHT (pointSize)

/*******************************/

@implementation NWBankChange : NWPatchChange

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
			[self setColor];
            [DRAWER PSBankChange:x1 :y1 :pointSize / 2 :num];
			[self drawCP];
		}
		else if([[CONTROLLER getPreferences] shouldPrintPatches]) {
			[self setColor];
            [DRAWER PSBankChange:x1 :y1 :pointSize / 2 :num];
		}
    }
}
/*******************************/
- (BOOL)buildQList:(NSMutableString *)stream
{
    [stream appendFormat:@"\"#X\", \"insert\", \"bankChange\", %d, \";\", \";\"", num];
	return YES;
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWBankChange *newObj = [[NWBankChange allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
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
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWBankChange\n");
#endif	
}
/*******************************/
/*******************************/
@end
