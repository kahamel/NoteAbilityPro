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
#import "GFWD.h"

/******************************/

@implementation GFWD

/******************************/
- (id)init
{
    self = [super init];
    if (self) {
        codeID = 23;
        name = @"noName";
        code = @"";
    }
    return self;
}
/******************************/
- (void)setGFWDName:(NSString *)theName
{
	if (!theName) name = nil;
	else name = [NSString stringWithString:theName];
}
/******************************/
- (void)setGFWDCode:(NSString *)theCode
{
	if (!theCode) code = nil;
	else code = [NSString stringWithString:theCode];
}
/******************************/
- (NSString *)gfwdName { return name; }
- (NSString *)gfwdCode { return code; }
- (void)setCodeID:(int)theID { codeID = theID; }
- (int)codeID { return codeID; }
/******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    return self;
}
/******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
}
/******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC GFWD\n");
#endif	
}
/******************************/
@end
