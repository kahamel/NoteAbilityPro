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
implementation of GFWDData (subClass of Object)
*************/
/*********************************************************************/
#import "GFWDData.h"
#import "NWNote.h"

/*********************************************************************/

@implementation GFWDData


/*********************************************************************/
- (id)init
{
	int i;
    self = [super init];
    if (self) {
        for (i = 0; i < gfwdDataArraySize; ++i) {
            dataArray[i] = @"";
        }
        gfwdName = @"";
    }
    return self;
}
/*********************************************************************/
- (id)initWithGFWDData:(GFWDData *)data
{
	int i;
	NSString *str;
	for (i = 0 ; i < gfwdDataArraySize; ++i) {
		str = [data getDataAt:i];
		[self setData:str atIndex:i];
	}
	[self setGFWDName:[data gfwdName]];
	return self;
}
/*********************************************************************/
- (id)initWithNote:(id)image offset:(float)offset name:(NSString *)name
{
    self = [super init];
    if (self) {
        int i;
        gfwdName = [NSString stringWithString:name];
        dataArray[0] = [NSString stringWithFormat:@"%.3f", offset];
        dataArray[1] = @"foo";
        dataArray[2] = [NSString stringWithFormat:@"%d", [image keyNote]];
        dataArray[3] = [NSString stringWithFormat:@"%d", [(NWNote *)image velocity]];
        dataArray[4] = [NSString stringWithFormat:@"%.3f", [image fullDuration]];
        for (i = 5; i < gfwdDataArraySize; ++i) {
             dataArray[i] = @"";
        }
    }
	return self;
}
/*********************************************************************/
- (NSString *)gfwdName { return gfwdName; }
/*********************************************************************/
- (void)setGFWDName:(NSString *)str
{
	gfwdName = [NSString stringWithString:str];
}	
/*********************************************************************/
- (NSString *)getDataAt:(int)index
{
	return dataArray[index];
}
/*********************************************************************/
- (void)setData:(NSString *)data atIndex:(NSInteger)index
{
	dataArray[index] = [NSString stringWithString:dataArray[index]];
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	int i;
	if ([CONTROLLER activity] == EXPORTING_IPAD) {
		NSMutableArray *tempArray = [[NSMutableArray alloc] initWithCapacity:gfwdDataArraySize];        
		for (i = 0; i < gfwdDataArraySize; ++i) [tempArray addObject:dataArray[i]];
		[aCoder encodeObject:tempArray forKey:@"dataArray"];
		[aCoder encodeObject:gfwdName forKey:@"gfwdName"];
	}
	else {
		for (i = 0 ; i < gfwdDataArraySize; ++i) {
			[aCoder encodeObject:dataArray[i]];
		}
		[aCoder encodeObject:gfwdName];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
	int i;
	NSString *str;
	if ([CONTROLLER importFromIPad] == YES) {    
		NSMutableArray *tempArray = [aDecoder decodeObjectForKey:@"dataArray"];
		NSEnumerator *enum1 = [tempArray objectEnumerator];
		NSString *val;
		int counter = 0;
		while ((val = [enum1 nextObject]) && counter < gfwdDataArraySize ) {
			dataArray[counter++] = val;
		}
		gfwdName = [aDecoder decodeObjectForKey:@"gfwdName"];
	}
	else {
		for (i = 0 ; i < gfwdDataArraySize; ++i) {
			str = [aDecoder decodeObject];
			dataArray[i] = str;	
		}
		gfwdName = [aDecoder decodeObject];
	}
    return self;
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
	int i;
    GFWDData *newObj = [[GFWDData allocWithZone:zone] init];
	for (i = 0 ; i < gfwdDataArraySize; ++i) {
		[newObj setData:dataArray[i] atIndex:i];
	}
	[newObj setGFWDName:gfwdName];
	return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC BeatPoint\n");
#endif	

}
/*******************************/
@end
