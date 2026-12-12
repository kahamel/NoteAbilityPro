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
CONTENTS OF FILE:	implementation of ClefType (subClass of Object)
*************/
/*********************************************************************/
#import "NWAll.h"

/******************************/

@implementation ClefType

/******************************/
- (id)init
{
    self = [super init];
    return self;    
}
/******************************/
- (void)setClefType:(int)theType
{
    cType = theType;
}
/******************************/
- (int)cType
{
    return cType;
}
/******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
	if ([CONTROLLER importFromIPad] == YES) {    
     	cType = [aDecoder decodeIntForKey:@"cType"];
	}
	else [aDecoder decodeValueOfObjCType:"i" at:&cType];
    return self;
}
/******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
	    [aCoder encodeInt:cType forKey:@"cType"];
	}
	else {
	    [aCoder encodeValueOfObjCType:"i" at:&cType];
	}
}
/******************************/
- (id)copyWithZone:(NSZone *)zone
{
    ClefType *newObj = [[ClefType allocWithZone:zone] init];
    [newObj setClefType:cType];
    return newObj;
}
/******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC ClefType\n");
#endif	
}
/******************************/
@end
