/*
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
 */



#import "CypherSymbol.h"
#import "NWAll.h"

@implementation CypherSymbol

#define NO_TYPE -1

@synthesize location;
@synthesize type;
@synthesize relativeSize;




- (id)init
{
    self = [super init];
    if (self) {
        self.type = NO_TYPE;
		self.location = NSMakePoint(0,0);
		self.relativeSize = 1.0;
    }
    return self;
}
/*******************************/

/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	if ([CONTROLLER activity] == EXPORTING_IPAD) {
	    [aCoder encodeInt:type forKey:@"type"];
	    [aCoder encodeFloat:location.x forKey:@"location.x"];
	    [aCoder encodeFloat:location.y forKey:@"location.y"];
	    [aCoder encodeFloat:relativeSize forKey:@"relativeSize"];
	}
	else {
        [aCoder encodeValuesOfObjCTypes:"ifff",&type, &location.x, &location.y, &relativeSize];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
	if ([CONTROLLER importFromIPad] == YES) {
     	type = [aDecoder decodeIntForKey:@"type"];
    	location.x = [aDecoder decodeFloatForKey:@"location.x"];
    	location.y = [aDecoder decodeFloatForKey:@"location.y"];
    	relativeSize = [aDecoder decodeFloatForKey:@"relativeSize"];
 	}
	else {
        [aDecoder decodeValuesOfObjCTypes:"ifff",&type, &location.x, &location.y, &relativeSize];
    }
    return self;
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    CypherSymbol *newObj = [[CypherSymbol allocWithZone:zone] init];
    [newObj setType:type];
    [newObj setLocation:location];
    [newObj setRelativeSize:relativeSize];
    return newObj;
}
/*******************************/
- (void)dealloc
{
}


@end
