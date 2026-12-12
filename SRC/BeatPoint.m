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

/*********************************************************************/

@implementation BeatPoint

/*********************************************************************/
- (id)init
{
    self = [super init];
    return self;    
}
/*******************************/
- (int)units
{
    return units;
}
/*******************************/
- (void)setUnits:(int)theUnits
{
    units = theUnits;
}
/*******************************/
- (void)addUnits:(int)numUnits
{
    units += numUnits;
}
/*******************************/
- (float)beatPoint
{
    return beatPoint;
}
/*******************************/
- (void)setBeatPoint:(float)theBeatPoint
{
    beatPoint = theBeatPoint;
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
    	[aCoder encodeInt:units forKey:@"units"];
    	[aCoder encodeFloat:beatPoint forKey:@"bp"]; 
	}
	else {
	    [aCoder encodeValuesOfObjCTypes:"if",&units, &beatPoint];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
	if ([CONTROLLER importFromIPad] == YES) {    
 	   	units = [aDecoder decodeIntForKey:@"units"]; 
		beatPoint = [aDecoder decodeFloatForKey:@"bp"]; 
	}
	else [aDecoder decodeValuesOfObjCTypes:"if",&units, &beatPoint];
    return self;
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    BeatPoint *newObj = [[BeatPoint allocWithZone:zone] init];
    [newObj setBeatPoint:beatPoint];
    [newObj setUnits:units];
    return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC BeatPoint\n");
#endif	
}
/*******************************/
@end
