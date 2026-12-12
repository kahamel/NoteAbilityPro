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
/*******************************/
#define BL_WIDTH (pointSize / 48)
/*******************************/

@implementation NWSystemBrace : NWImage

- (id)init
{
    self = [super init];
    if (self) {
        routineCode = SYSTEMBRACE;
        braceList = [[NSMutableArray alloc] initWithCapacity:1];
    }
    return self;
}
/*******************************/
- (void)drawImage
{
    NSEnumerator *enumerator = [braceList objectEnumerator];
    NWBrace *brace;
    [self setColor];
    if ([[system staffList] count] > 1) {
		[self drawLeftBarline];
    }
    else if ([braceList count] && [[braceList objectAtIndex:0] routineCode] != NOBRACE) {
        [DRAWER drawLineWithWidth:x1 :[(NWStaff *)[[system staffList] objectAtIndex:0] top] : x1 :[(NWStaff *)[[system staffList] lastObject] bottom] : BL_WIDTH];
    }
    while ((brace = [enumerator nextObject])) {
        [brace drawImage];
    }
}
/*******************************/
- (void)drawLeftBarline
{
	NSInteger lastVisible = [[system staffList] count] -1;
	while ([[[system staffList] objectAtIndex:lastVisible] firstStaffType] == NO_LINE_STAFF && lastVisible > 0) lastVisible--;
    [DRAWER drawLineWithWidth:x1 :[(NWStaff *)[[system staffList] objectAtIndex:0] top] : x1 :[(NWStaff *)[[system staffList]  objectAtIndex:lastVisible] bottom] : BL_WIDTH];
}
/*******************************/
- (float)top
{
    return [(NWStaff *)[[system staffList] objectAtIndex:0] top];
}
/*******************************/
- (float)bottom
{
    return [(NWStaff *)[[system staffList] lastObject] bottom];
}
/*******************************/
- (void)addBrace:(NWBrace *)theBrace
{
    NSEnumerator *enum1 = [braceList objectEnumerator];
    id brace;
    int startStaff = [theBrace startStaff];
    int endStaff = [theBrace endStaff];
    [theBrace setSystemBrace:self];
    [theBrace setPointSize:pointSize];
    while ((brace = [enum1 nextObject])) {
        if ([brace overlaps:startStaff :endStaff]) {
            [theBrace offsetLeft];
        }
    }
    [braceList addObject:theBrace];
}
/*******************************/
- (NWBrace *)getBraceOnStaff:(int)sNum  // this doesn't really deal with globals
{
    NSEnumerator *enum1 = [braceList objectEnumerator];
    id brace;
    while ((brace = [enum1 nextObject])) {
        if ([brace startStaff] <= sNum && [brace endStaff] >= sNum)
            return brace;
    }
    return NULL;
}
/*******************************/
- (void)removeBraceOnStaff:(int)sNum
{
    NSInteger i;
	int start, end;
    for (i = [braceList count] - 1; i >= 0; i--) {
		start = [[braceList objectAtIndex:i] startStaff];
		end = [[braceList objectAtIndex:i] endStaff];
		if (start > end) {
			if (start == sNum || end == sNum) {
				[braceList removeObjectAtIndex:i];
				return;
			}
		}
		else {
			if ([[braceList objectAtIndex:i] endStaff] >= sNum &&
				[[braceList objectAtIndex:i] startStaff] <= sNum) {
				[braceList removeObjectAtIndex:i];
				return;
			}
		}
    }
}
/*******************************/
- (void)changeBrace:(int)newType onStaff:(int)sNum
{
    NSEnumerator *enum1 = [braceList reverseObjectEnumerator];
    id brace;
    while ((brace = [enum1 nextObject])) {
        if ([brace endStaff] >= sNum &&
            [brace startStaff] <= sNum) {
            [brace setRoutineCode:braceConvert[newType]];
            return;
        }
    }
}
/*******************************/
- (void)setSystem:(id)theSystem
{
    system = theSystem;
}
/*******************************/
- (id)system
{
    return system;
}
/*******************************/
- (void)deleteStaff:(int)sNum
{
    NSInteger i = [braceList count];
    while (i--) {
        if ([[braceList objectAtIndex:i] startStaff] == sNum
            && [[braceList objectAtIndex:i] endStaff] == sNum) {
            [braceList removeObjectAtIndex:i];
        }
        else {
            if ([[braceList objectAtIndex:i] startStaff] > sNum)
                [[braceList objectAtIndex:i] decStartStaff];
            if ([[braceList objectAtIndex:i] endStaff] >= sNum)
                [[braceList objectAtIndex:i] decEndStaff];
        }
    }
}
/*******************************/
- (void)braceWithAbove:(int)sNum
{
    NSEnumerator *enum1 = [braceList objectEnumerator];
    id brace;
    if (sNum < 1) sNum = 1;
    while ((brace = [enum1 nextObject])) {
        if ([brace endStaff] >= sNum - 1) {
            [brace incEndStaff];
        }
        if ([brace startStaff] >= sNum) {
            [brace incStartStaff];
        }
    }
}
/*******************************/
- (void)braceWithBelow:(int)sNum
{
    NSEnumerator *enum1 = [braceList objectEnumerator];
    id brace;
    while ((brace = [enum1 nextObject])) {
        if ([brace startStaff] > sNum) {
            [brace incStartStaff];
        }
        if ([brace endStaff] >= sNum) {
            [brace incEndStaff];
        }
    }
}
/*******************************/
- (void)adjustBracesAfter:(int)sNum
{
    NSEnumerator *enum1 = [braceList objectEnumerator];
    id brace;
    while ((brace = [enum1 nextObject])) {
        if ([brace startStaff] >= sNum) {
            [brace incStartStaff];
        }
        if ([brace endStaff] >= sNum) {
            [brace incEndStaff];
        }
    }
}
/*******************************/
- (NSMutableArray *)braceList
{
    return braceList;
}
/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
    NSEnumerator *enum1 = [braceList objectEnumerator];
    id brace;
    writeNWBarline((nWGrid(nWXCoord((int)x1))),
                   (short)(nWGrid([CONVERTER nWYCoord:(int)[(NWStaff *)[[system staffList] objectAtIndex:0] top]])),
                   (short)(nWGrid([CONVERTER nWYCoord:(int)[(NWStaff *)[[system staffList]
                       lastObject] bottom]])), outStream);
    while ((brace = [enum1 nextObject])) {
        [brace writeNWImage:outStream];
    }
}
/*******************************/
- (NWStaff *)staffAssoc
{
    return [[system staffList] objectAtIndex:0];
}
/*******************************/
- (void)linkObjects:(ScoreView *)theScore :(System *)theSystem
{
    NSEnumerator *enum1 = [braceList objectEnumerator];
    id brace;
    score = theScore;
    system = theSystem;
    while ((brace = [enum1 nextObject])) {
        [brace setNAScore:theScore];
        [brace setSystemBrace:self];
    }
}
/*******************************/
- (NSRect)getEraseRect
{
    float xPos = [[braceList objectAtIndex:0] x1];
    float y2Pos = [[braceList objectAtIndex:0] y2];
    float y1Pos = [[braceList lastObject] y1];
    NSRect theRect = NSMakeRect(xPos-(pointSize*.25),y1Pos-(pointSize*.25),pointSize*.5,
         (y2Pos-y1Pos)+(pointSize*.5));
    return theRect;
}

/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
	    [aCoder encodeObject:braceList forKey:@"braceList"];
	}
	else {
	    [aCoder encodeObject:braceList];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
	if ([CONTROLLER importFromIPad] == YES) {
	    braceList = [aDecoder decodeObjectForKey:@"braceList"];
	}
	else {
	    braceList = [aDecoder decodeObject];
	}
    system = nil;
    return self;
}
/*******************************/
- (void)setBraceList:(NSMutableArray *)brList { braceList = brList; }
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
    [newObj setSystem:system];
    [newObj setBraceList:braceList];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWSystemBrace *newObj = [[NWSystemBrace allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWSystemBrace\n");
#endif	
    [braceList removeAllObjects];
}
/*******************************/
@end
