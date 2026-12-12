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
implementation of GuidePoint (subClass of Object)
*************/
/*********************************************************************/
#import "NWAll.h"
/*********************************************************************/

@implementation GuidePoint

/*********************************************************************/
/*******************************/
- (id)init
{
    self = [super init];
    if (self) position = 0.0;
    return self;
}
/*******************************/
- (void)setGuidePosition:(float)theUnits
{
    position = theUnits;
}
/*******************************/
- (float)getPosition
{
    return position;
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
  	  [aCoder encodeFloat:position forKey:@"position"];
	}
	else {
    	[aCoder encodeValueOfObjCType:"f" at:&position];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
	if ([CONTROLLER importFromIPad] == YES) {    
    	position = [aDecoder decodeFloatForKey:@"position"];  // WAS IOS_MULT
	}
	else {
    	[aDecoder decodeValueOfObjCType:"f" at:&position];
	}
    return self;
}
/*******************************/
/**************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC GuidePoint\n");
#endif	
}
/*******************************/

@end
