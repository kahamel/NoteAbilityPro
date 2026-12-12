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
CONTENTS OF FILE:	implementation of ClefPoint (subClass of Object)
*************/
/*********************************************************************/
#import "NWAll.h"

/******************************/

@implementation ClefPoint

/******************************/
- (id)init
{
    self = [super init];
    return self;    
}
/******************************/
- (void)setBeatPos:(float)bPos
{
    beatPos = bPos;
}
/******************************/
- (float)beatPos
{
    return beatPos;
}
/******************************/
- (void)setClType:(int)theCType
{
    cType = theCType;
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
    	beatPos = [aDecoder decodeFloatForKey:@"beatPos"]; 
	}
	else [aDecoder decodeValuesOfObjCTypes:"if", &cType,&beatPos];
    return self;
}
/******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
	    [aCoder encodeInt:cType forKey:@"cType"];
	    [aCoder encodeFloat:beatPos forKey:@"beatPos"];
	}
	else {
	    [aCoder encodeValuesOfObjCTypes:"if", &cType,&beatPos];
	}
}
/******************************/
- (id)copyWithZone:(NSZone *)zone
{
    ClefPoint *newObj = [[ClefPoint allocWithZone:zone] init];
    [newObj setClType:cType];
    [newObj setBeatPos:beatPos];
    return newObj;
}
/******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC ClefPoint\n");
#endif	
}
/******************************/
@end
