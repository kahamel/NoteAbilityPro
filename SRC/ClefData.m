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

/************
CONTENTS OF FILE:	implementation of Chooser (subClass of Object)
*************/
/*********************************************************************/
#import "NWAll.h"
/******************************/

@implementation ClefData

/******************************/
- (id)init
{
    self = [super init];
    if (self) {
        clefPointList = [[NSMutableArray alloc] initWithCapacity:1];
    }
    return self;
}
/*********************************/
- (void)insertClefPoint:(int)cType :(float)bPos
{
    int counter = 0;
    NSEnumerator *enum1 = [clefPointList objectEnumerator];
    id cPoint, cp;
    while ((cp = [enum1 nextObject])) {
        if (bPos == [cp beatPos]) {
            [cp setClType:cType];
            return;
        }
        else if (bPos < [cp beatPos]) {
            cPoint = [[ClefPoint alloc] init];
            [cPoint setClType:cType];
            [cPoint setBeatPos:bPos];
            [clefPointList insertObject:cPoint atIndex:counter];
            return;
        }
        counter++;
    }
    cPoint = [[ClefPoint alloc] init];
    [cPoint setClType:cType];
    [cPoint setBeatPos:bPos];
    [clefPointList addObject:cPoint];
}
/*********************************/
- (int)getClefAt:(float)bPos
{
    NSEnumerator *enum1 = [clefPointList reverseObjectEnumerator];
    id cp;
    while ((cp = [enum1 nextObject])) {
        if (bPos >= [cp beatPos])
            return [cp cType];
    }
    return TREBLECLEF;
}
/*********************************/
- (BOOL)hasOtherClef:(int)oldClef after:(float)startBeat
{
    NSEnumerator *enum1 = [clefPointList objectEnumerator];
    id cp;
    while ((cp = [enum1 nextObject])) {
        if ([cp beatPos] >= startBeat) {
            if ([cp cType] != oldClef)
                return YES;
        }
    }
    return NO;
}
/********************************/
- (float)findOtherClef:(int)oldClef after:(float)startBeat
{
    NSEnumerator *enum1 = [clefPointList objectEnumerator];
    id cp;
    while ((cp = [enum1 nextObject])) {
        if ([cp beatPos] >= startBeat) {
            if ([cp cType] != oldClef)
                return [cp beatPos];
        }
    }
    return 0.0;
}
/********************************/
- (void)forceClef:(int)newClef
{
    NSInteger i;
    [[clefPointList objectAtIndex:0] setClType:newClef];
    for (i = [clefPointList count] - 1; i >= 1; i--) {
        [clefPointList removeObjectAtIndex:i];
    }
}
/********************************/
- (void)forceClef:(int)newClef before:(float)bPos
{
    NSInteger i;
    [[clefPointList objectAtIndex:0] setClType:newClef];
    for (i = [clefPointList count] - 1; i >= 1; i--) {
        if ([[clefPointList objectAtIndex:i] beatPos] < bPos) {
            [clefPointList removeObjectAtIndex:i];
        }
    }
}
/********************************/
- (int)clefCount { return (int)[clefPointList count]; }
/********************************/
- (ClefPoint *)clefPointAt:(int)index
{
	if (index >= [clefPointList count]) return [clefPointList lastObject];
	else return [clefPointList objectAtIndex:index];
}		
/********************************/
- (NSMutableArray *)clefPointList
{
    return clefPointList;
}
/********************************/
- (int)lastClef
{
    return [[clefPointList lastObject] cType];
}
/*********************************/
- (int)firstClef
{
    return [[clefPointList objectAtIndex:0] cType];
}
/*********************************/
- (void)copyDataTo:(id)newObj
{
    NSEnumerator *enum1 = [clefPointList objectEnumerator];
    ClefPoint *cPoint;
    while ((cPoint = [enum1 nextObject])) {
       	[newObj insertClefPoint:[cPoint cType] :[cPoint beatPos]];
    }
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    ClefData *newObj = [[ClefData allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
	if ([CONTROLLER importFromIPad] == YES) {    
		clefPointList = [aDecoder decodeObjectForKey:@"clefPointList"];
	}
	else    clefPointList = [aDecoder decodeObject];
    return self;
}
/******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
    	[aCoder encodeObject:clefPointList forKey:@"clefPointList"];
	}
	else {
		[aCoder encodeObject:clefPointList];
	}
}
/******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC ClefData\n");
#endif	
    [clefPointList removeAllObjects];
}
/******************************/
@end
