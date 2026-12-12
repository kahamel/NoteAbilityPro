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
CONTENTS OF FILE:	implementation of KeySigType (subClass of Object)
*************/
/*********************************************************************/
#import "NWAll.h"
/******************************/
@implementation KeySigType
/******************************/
- (id)init
{
    self = [super init];
    return self;    
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    KeySigType *newObj = [[KeySigType allocWithZone:zone] init];
    [newObj setKeySigType:kType];
    return newObj;
}
/******************************/
- (void)setKeySigType:(int)theType
{
    kType = theType;
}
/******************************/
- (int)kType
{
    return kType;
}
/******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
 	if ([CONTROLLER importFromIPad] == YES) {    
    	kType = [aDecoder decodeIntForKey:@"kType"];
	}
	else  [aDecoder decodeValueOfObjCType:"i" at:&kType];
    return self;
}
/******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
	   [aCoder encodeInt:kType forKey:@"kType"];
	}
	else {
	    [aCoder encodeValueOfObjCType:"i" at:&kType];
	}
}
/******************************/
/**************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC KeySigType\n");
#endif	
}
/******************************/
@end
