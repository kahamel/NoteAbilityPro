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
	interface for GFWDData (subclass of Object)
*************/
/*********************************************************************/
/*********************************************************************/
#import "NWAll.h"

@interface GFWDData:NSObject
{
	NSString *gfwdName;
	GFWDDataArray dataArray;  // this is an array of 10 values		
} 
/*********************************************************************/
- (id)init;
- (id)initWithNote:(id)image offset:(float)offset name:(NSString *)name;
- (id)initWithGFWDData:(GFWDData *)data;
- (NSString *)getDataAt:(int)index;
- (void)setData:(NSString *)data atIndex:(NSInteger)index;
- (NSString *)gfwdName;
- (void)setGFWDName:(NSString *)str;
/*********************************************************************/
@end
