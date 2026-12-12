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
implementation of KHMarker (subClass of Object)
*************/
/*********************************************************************/
#import "NWAll.h"
#import "KHMarker.h"
/*********************************************************************/
// the coord is used to store the coordinate position -- it is set whenever the marker is drawn...
// there is no need to save it with the file or to copy it...
@implementation KHMarker

/*********************************************************************/
- (id)init
{
    self = [super init];
    return self;    
}
/*******************************/
- (void)setStartPos:(float)sPos { startPos = sPos; }
- (float)startPos { return startPos; }
- (void)setEndPos:(float)ePos { endPos = ePos; }
- (float)endPos { return endPos; }
- (void)setCoord:(NSPoint)theC { coord = theC; }
- (NSPoint)coord { return coord; }
- (NSString *)markerName { return markerName; }

- (void)setMarkerName:(NSString *)newName
{
	markerName = [NSString stringWithString:newName];
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
 	   	[aCoder encodeFloat:startPos forKey:@"startPos"];
	    [aCoder encodeFloat:endPos forKey:@"endPos"];
	    [aCoder encodeObject:markerName forKey:@"markerName"];  
	}
	else {
	    [aCoder encodeValuesOfObjCTypes:"ff",&startPos, &endPos];
		[aCoder encodeObject:markerName];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
	if ([CONTROLLER importFromIPad] == YES) {    
     	startPos = [aDecoder decodeFloatForKey:@"startPos"]; 
    	endPos = [aDecoder decodeFloatForKey:@"endPos"]; 
    	markerName = [aDecoder decodeObjectForKey:@"markerName"];
	}
	else {
    	[aDecoder decodeValuesOfObjCTypes:"ff",&startPos, &endPos];
		markerName = [aDecoder decodeObject];
	}
    return self;
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    KHMarker *newObj = [[KHMarker allocWithZone:zone] init];
    [newObj setStartPos:startPos];
    [newObj setEndPos:endPos];
	[newObj setMarkerName:markerName];
	return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC KHMarker\n");
#endif	
}
/*******************************/
@end
