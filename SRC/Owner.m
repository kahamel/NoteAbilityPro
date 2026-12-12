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
	implementation of Owner (subClass of NSObject)
*************/
/*********************************************************************/
#import "NWAll.h"
/*********************************************************************/

@implementation Owner

/*********************************************************************/
- (id)init
{
	self = [super init];
    if (self) {
        ownerString = @"Unregistered";
        serial = 0;
    }
	return self;
}
/*******************************/
- (void)setOwnerString:(NSString *)newString
{
    ownerString = [NSString stringWithString:newString];
}
/*******************************/
- (NSString *)ownerString
{
	return ownerString;
}
/*******************************/
- (void)setRegCode:(int)rCode
{
	regCode = rCode;
}
/*******************************/
- (int)regCode
{
	return regCode;
}
/*******************************/
- (int)hostID
{
	return hostID;
}
/*******************************/
- (void)setHostID:(int)theHostID
{
	hostID = theHostID;
}
/*******************************/
- (void)setSerial:(int)sCode
{
    serial = sCode;
}
/*******************************/
- (int)serial
{
    return serial;
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [aCoder encodeObject:ownerString];
    [aCoder encodeValuesOfObjCTypes:"iii", &regCode, &hostID, &serial];
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    ownerString = [aDecoder decodeObject];
    [aDecoder decodeValuesOfObjCTypes:"iii" ,&regCode, &hostID, &serial];
    return self;
}
/*******************************/
/*******************************/
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC Owner\n");
#endif	
}
/*******************************/

@end
