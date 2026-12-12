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
CONTENTS OF FILE:	implementation of StaffSwitch (subClass of Object)
*************/
/*********************************************************************/
#import "NWAll.h"

@implementation StaffSwitch

/******************************/
- (id)init
{
    self = [super init];
    return self;    
}
/******************************/
- (void)setSwitch:(int)theType :(int)mNum :(float)bPos :(float)xPos
{
    switchType = theType;
    switchMNum = mNum;
    switchBPos = bPos;
    switchXPos = xPos;
}
/******************************/
- (int)switchType
{
    return switchType;
}
/******************************/
- (int)switchMNum
{
    return switchMNum;
}
/******************************/
- (float)switchBPos
{
    return switchBPos;
}
/******************************/
- (float)switchXPos
{
    return switchXPos;
}
/******************************/
- (void)setSwitchXPos:(float)xPos
{
    switchXPos = xPos;
}
/******************************/
- (void)setSwitchBPos:(float)bPos
{
    switchBPos = bPos;
}
/******************************/
- (void)setSwitchType:(int)newType
{
    switchType = newType;
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    StaffSwitch *newObj = [[StaffSwitch allocWithZone:zone] init];
    [newObj setSwitch:switchType :switchMNum :switchBPos :switchXPos];
    return newObj;
}
/******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
	if ([CONTROLLER importFromIPad] == YES) {
		switchType = [aDecoder decodeIntForKey:@"switchType"];
		switchMNum = [aDecoder decodeIntForKey:@"switchMNum"];
		switchBPos = [aDecoder decodeFloatForKey:@"switchBPos"];
		switchXPos = [aDecoder decodeFloatForKey:@"switchXPos"];
	}
	else {
	    [aDecoder decodeValuesOfObjCTypes:"iiff", &switchType, &switchMNum, &switchBPos, &switchXPos];
	}
    return self;
}
/******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
	    [aCoder encodeInt:switchType forKey:@"switchType"];
	    [aCoder encodeInt:switchMNum forKey:@"switchMNum"];
	    [aCoder encodeFloat:switchBPos forKey:@"switchBPos"];
	    [aCoder encodeFloat:switchXPos forKey:@"switchXPos"];
	}
	else {
	    [aCoder encodeValuesOfObjCTypes:"iiff", &switchType, &switchMNum, &switchBPos, &switchXPos];
	}
}
/******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC StaffSwitch\n");
#endif	

}
/*******************************/
@end
