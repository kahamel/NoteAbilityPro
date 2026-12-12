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
	interface for ClefData (subClass of Object)
*************/
/*********************************************************************/

#import <Foundation/NSObject.h>
#import <Foundation/NSArray.h>

@class ClefPoint;


@interface ClefData:NSObject

{
	NSMutableArray *clefPointList;
}

- (id)init;
- (void)insertClefPoint:(int)cType :(float)bPos;
- (int)getClefAt:(float)bPos;
- (int)lastClef;
- (int)firstClef;
- (BOOL)hasOtherClef:(int)oldClef after:(float)startBeat;
- (float)findOtherClef:(int)oldClef after:(float)startBeat;
- (void)forceClef:(int)newClef;
- (void)forceClef:(int)newClef before:(float)bPos;
- (NSMutableArray *)clefPointList;
- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;
- (int)clefCount;
- (ClefPoint *)clefPointAt:(int)index;
@end
