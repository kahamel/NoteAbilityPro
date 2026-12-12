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
/*******************************/
#define CONVERTERSCORE [[score controller] converter]
#define BL_WIDTH (pointSize / 48)
/*******************************/
/*******************************/
@implementation NWBrace
/*******************************/
- (id)init
{
    self = [super init];
    if (self) offset = 0;
    return self;
}
/*******************************/
- (void)drawImage
{
    [DRAWER setMusicFont:pointSize];
    [self setColor];
    y1 = [[[[systemBrace system] staffList] objectAtIndex:startStaff] braceTop];
    y2 = [[[[systemBrace system] staffList] objectAtIndex:endStaff] braceBottom];
    x1 = [systemBrace x1] - (offset * OFFSET_DISTANCE);
    switch (routineCode) {
        case BRACE: [self drawBrace]; break;
        case CBRACE: [DRAWER PSPianoBrace:x1 :y1 :x1 :y2 :pointSize]; break;
        case BLBRACE: [DRAWER drawLineWithWidth:[systemBrace x1] :y1 :[systemBrace x1] :y2 : BL_WIDTH]; break;
        case THINBRACE: [self drawThinBrace]; break;
        case NOBRACE: break;
    }
}
/*---------------------------------------*/
- (void)drawBrace
{
    [DRAWER PSBrace:x1 :y1 :y2 :pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawThinBrace
{
    [DRAWER PSThinBrace:x1 :y1 :y2 :pointSize];
}
/*******************************/
- (void)setSystemBrace:(NWSystemBrace *)theSystemBrace
{
    systemBrace = theSystemBrace;
}
/*******************************/
- (void)setStartStaff:(int)startNum
{
    startStaff = startNum;
}
/*******************************/
- (void)setEndStaff:(int)endNum
{
    endStaff = endNum;
}
/*******************************/
- (int)startStaff
{
    return startStaff;
}
/*******************************/
- (int)endStaff;
{
    return endStaff;
}
/*******************************/
- (void)offsetLeft
{
    offset++;
}
/*******************************/
- (BOOL)overlaps:(int)sStaff :(int)eStaff
{
    if (sStaff < startStaff) {
        if (eStaff < startStaff) return NO;
    }
    if (sStaff > endStaff) return NO;
    return YES;
}
/*******************************/
- (void)decStartStaff
{
    if (startStaff) startStaff--;
}
/*******************************/
- (void)decEndStaff
{
    if (endStaff) endStaff--;
}
/*******************************/
- (void)incStartStaff
{
    startStaff++;
}
/*******************************/
- (void)incEndStaff
{
    endStaff++;
}
/*******************************/
- (NWStaff *)staffAssoc
{
    return [[[systemBrace system] staffList] objectAtIndex:startStaff];
}
/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
    switch (routineCode) {
        case BRACE:
            writeNWStraightBrace((short)(nWGrid(nWXCoord((int)x1))),
                                 (short)(nWGrid([CONVERTERSCORE nWYCoord:(int)y1])),
                                 (short)(nWGrid([CONVERTERSCORE nWYCoord:(int)y2])), outStream); break;
        case CBRACE:
            writeNWCurlyBrace((short)(nWGrid(nWXCoord((int)x1))),
                              (short)(nWGrid([CONVERTERSCORE nWYCoord:(int)y1])),
                              (short)(nWGrid([CONVERTERSCORE nWYCoord:(int)y2])), outStream); break;
        case THINBRACE:
            writeNWStraightBrace((short)(nWGrid(nWXCoord((int)x1))),
                                 (short)(nWGrid([CONVERTERSCORE nWYCoord:(int)y1])),
                                 (short)(nWGrid([CONVERTERSCORE nWYCoord:(int)y2])), outStream); break;
    }
}
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect = NSMakeRect(x1-(pointSize*.5),y1-(pointSize*.25),pointSize,
         (y2-y1)+(pointSize*.5));
    return theRect;
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
	    [aCoder encodeInt:startStaff forKey:@"startStaff"];
	    [aCoder encodeInt:endStaff forKey:@"endStaff"];
	    [aCoder encodeInt:offset forKey:@"offset"];
	}
	else {
	    [aCoder encodeValuesOfObjCTypes:"iii",&startStaff,&endStaff,&offset];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
	if ([CONTROLLER importFromIPad] == YES) {
		startStaff = [aDecoder decodeIntForKey:@"startStaff"];
		endStaff = [aDecoder decodeIntForKey:@"endStaff"];
		offset = [aDecoder decodeIntForKey:@"offset"];
	}
	else {
    	[aDecoder decodeValuesOfObjCTypes:"iii",&startStaff,&endStaff,&offset];
	}
    systemBrace = nil;
    return self;
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
    [newObj setStartStaff:startStaff];
    [newObj setEndStaff:endStaff];
    [newObj setBraceOffset:offset];
    [newObj setSystemBrace:systemBrace];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWBrace *newObj = [[NWBrace allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)setBraceOffset:(int)off { offset = off; }
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWBrace\n");
#endif	

}
/*******************************/

@end
