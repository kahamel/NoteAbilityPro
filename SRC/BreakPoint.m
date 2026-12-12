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
implementation of BeatPoint (subClass of Object)
*************/
/*********************************************************************/
#import "NWAll.h"
#import "BreakPoint.h"

/*********************************************************************/

@implementation BreakPoint

/*********************************************************************/
- (id)init
{
    self = [super init];
    return self;    
}
/*******************************/
- (void)setCoords:(float)xPos :(float)yPos
{
	xValue = xPos;
	yValue = yPos;
}
/*******************************/
- (void)setX:(float)newX { xValue = newX; }
- (void)setY:(float)newY { xValue = newY; }
- (float)getX { return xValue; }
- (float)getY { return yValue; }
/*******************************/
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
	    [aCoder encodeFloat:xValue forKey:@"xValue"];
	    [aCoder encodeFloat:yValue forKey:@"yValue"];
	}
	else {
	   [aCoder encodeValuesOfObjCTypes:"ff",&xValue, &yValue];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
	if ([CONTROLLER importFromIPad] == YES) {    
     	xValue = [aDecoder decodeFloatForKey:@"xValue"]; 
    	yValue = [aDecoder decodeFloatForKey:@"yValue"]; 
	}
	else [aDecoder decodeValuesOfObjCTypes:"ff",&xValue, &yValue];
    return self;
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    BreakPoint *newObj = [[BreakPoint allocWithZone:zone] init];
    [newObj setCoords:xValue :yValue];
     return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC BreakPoint\n");
#endif	
}
/*******************************/
@end
