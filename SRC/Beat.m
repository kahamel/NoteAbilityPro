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
CONTENTS OF FILE:
implementation of Beat (subClass of Object)
*************/
/*********************************************************************/
#import "NWAll.h"
/*********************************************************************/

@implementation Beat

/*********************************************************************/
- (id)init
{
    
    self = [super init];
    if (self) {
        beatPointList = [[NSMutableArray alloc] initWithCapacity:2];
        BeatPoint *newPoint = [[BeatPoint alloc] init];
        [newPoint setBeatPoint:0.0];
        [newPoint setUnits:0];
        [beatPointList addObject:newPoint];
    }
    return self;
}
/*********************************/
- (void)setValues:(int)mUnits :(int)sOffset :(int)dOffset
{
    maxUnits = mUnits;
    startOffset = sOffset;
    drawOffset = dOffset;
}
/*********************************/
- (int)startOffset
{
    return startOffset;
}
/*********************************/
- (void)setStartOffset:(int)offset
{
    startOffset = offset;
}
/*********************************/
- (void)shiftStartOffset:(int)offset
{
    startOffset += offset;
}
/*********************************/
- (int)drawOffset
{
    return drawOffset;
}
/*********************************/
- (void)setDrawOffset:(int)offset
{
    drawOffset = offset;
}
/*********************************/
- (int)maxUnits
{
    return maxUnits;
}
/*********************************/
- (void)adjustMaxUnits:(int)units
{
    BeatPoint *bp;
    NSEnumerator *enum1 = [beatPointList objectEnumerator]; 
    float frac = ((float)units / (float)maxUnits);
    while ((bp = [enum1 nextObject])) {
    [bp setUnits:(int)(khRound((frac * [bp units])))];
    }
    maxUnits = units;
}
/*********************************/
- (void)setMaxUnits:(int)units
{
    maxUnits = units;
}
/*********************************/
- (BeatPoint *)newBeatPointAt:(float)beatFrac
{
    BeatPoint *newPoint = [[BeatPoint alloc] init];
    [newPoint setBeatPoint:beatFrac];
    [newPoint setUnits:(int)(khRound(beatFrac * maxUnits))];
    return newPoint;
}
/*********************************/
- (void)setBeatPoint:(float)frac
{
    int i;
    BeatPoint *newPoint;
    for (i = 0; i < [beatPointList count]; i++) {
        if (frac == [[beatPointList objectAtIndex:i] beatPoint]) return;
        else if (frac < [[beatPointList objectAtIndex:i] beatPoint]) {
            newPoint = [self newBeatPointAt:frac];
            [beatPointList insertObject:newPoint atIndex:i];
            return;
        }
    }
    newPoint = [self newBeatPointAt:frac];
    [beatPointList addObject:newPoint];
}
/*********************************/
- (int)calcUnits:(float)beatFrac
{
    int lastUnits;
    float thePoint,lastPoint;
    BeatPoint *bp;
    BeatPoint *prev = [beatPointList objectAtIndex:0];
    NSEnumerator *enum1 = [beatPointList objectEnumerator];
    while ((bp = [enum1 nextObject])) {
        thePoint = [bp beatPoint];
        if (beatFrac == thePoint) {
            return [bp units];
        }
        else if (beatFrac < thePoint) {
            lastPoint = [prev beatPoint];
            lastUnits = [prev units];
            return lastUnits + (int)(khRound((maxUnits - lastUnits) *
                                           ((beatFrac - lastPoint) / (1.0 - lastPoint))));
        }
        prev = bp;
    }
    return (int)(khRound(beatFrac * maxUnits));
}
/*********************************/
/*
	This routine is called after a beatPoint has been added, so it should
	always find the beatPoint.  The maxUnits are altered,then the same
	amount are added to the beatPointList object.
 */
 
 // KAH -- DON"T ADJUST THE MAIN BEAT THE SAME WAY.....
/*********************************/
- (void)adjustBeatPoint:(float)beatFrac by:(int)numUnits
{
    BeatPoint *bp;
    NSEnumerator *enum1 = [beatPointList objectEnumerator];
    while ((bp = [enum1 nextObject])) {
		if ([bp beatPoint] == beatFrac) {
            [self setMaxUnits:maxUnits + numUnits];
            [bp addUnits:numUnits]; 
        }
        else if ([bp beatPoint] > beatFrac) {
            [bp addUnits:numUnits];
        }
    }
}
/*********************************/
- (void)stretchBeatPointBy:(int)numUnits
{
	[self setMaxUnits:maxUnits + numUnits];
}	
/*********************************/
- (float)getPointAfter:(float)bPos
{
    BeatPoint *bp;
    NSEnumerator *enum1 = [beatPointList objectEnumerator];
    while ((bp = [enum1 nextObject])) {
         if (bPos < [bp beatPoint]) return [bp beatPoint];
    }
    return NO_BEAT_POINT;
}
/*********************************/
- (float)getPointBefore:(float)bPos
{
    BeatPoint *bp;
    NSEnumerator *enum1 = [beatPointList reverseObjectEnumerator];
    while ((bp = [enum1 nextObject])) {
        if (bPos > [bp beatPoint]) return [bp beatPoint];
    }
    return NO_BEAT_POINT;
}
/*********************************/
- (NSMutableArray *)beatPointList
{
    return beatPointList;
}
/*********************************/
- (void)appendBeatPointAt:(float)beatFrac :(int)units
{
    BeatPoint *newPoint = [[BeatPoint alloc] init];
    [newPoint setBeatPoint:beatFrac];
    [newPoint setUnits:units];
    [beatPointList addObject:newPoint];
}
/*********************************/
- (void)copyDataTo:(id)newObj
{
    register int i;
    BeatPoint *oldPoint;
    [newObj setMaxUnits:maxUnits];
    [newObj setStartOffset:startOffset];
    [newObj setDrawOffset:drawOffset];
    for (i = 1; i < [beatPointList count]; i++) {	// first one set up in init..
        oldPoint = [beatPointList objectAtIndex:i];
        [newObj appendBeatPointAt:[oldPoint beatPoint] :[oldPoint units]];
    }
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    Beat *newObj = [[Beat allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
		[aCoder encodeInt:maxUnits forKey:@"maxUnits"];
		[aCoder encodeInt:startOffset forKey:@"startOffset"];
		[aCoder encodeInt:drawOffset forKey:@"drawOffset"];
		[aCoder encodeObject:beatPointList forKey:@"beatPointList"];
	}
	else {
 	   [aCoder encodeValuesOfObjCTypes:"iii",&maxUnits,&startOffset,&drawOffset];
 	   [aCoder encodeObject:beatPointList];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
	if ([CONTROLLER importFromIPad] == YES) {    
	    maxUnits = [aDecoder decodeIntForKey:@"maxUnits"];   
    	startOffset = [aDecoder decodeIntForKey:@"startOffset"];   
    	drawOffset = [aDecoder decodeIntForKey:@"drawOffset"];   
    	beatPointList = [aDecoder decodeObjectForKey:@"beatPointList"];
	}
	else {	
    	[aDecoder decodeValuesOfObjCTypes:"iii",&maxUnits,&startOffset,&drawOffset];
    	beatPointList = [aDecoder decodeObject];
	}
    return self;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC Beat\n");
#endif
    [beatPointList removeAllObjects];
}
/*******************************/
@end
