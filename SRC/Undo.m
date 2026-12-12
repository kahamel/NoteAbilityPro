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

#import "NWAll.h"
/**************************/

@implementation Undo

/**************************/
- (id)init
{
    self = [super init];
    if (self) {
        copyList = [[NSMutableArray alloc] initWithCapacity:4];
        removedList = [[NSMutableArray alloc] initWithCapacity:4];
        structureList= [[NSMutableArray alloc] initWithCapacity:4];
        imageList = [[NSMutableArray alloc] initWithCapacity:4];
    }
    return self;
}
/**************************/
- (void)savePositions:(id)theScore :(float)bPos :(int)mNum :(int)pNum :(int)sNum
                            :(int)gNum;
{
    beatPos = bPos;
    measureNum = mNum;
    pageNum = pNum;
    staffNum = sNum;
    gStaffNum = gNum;
}
/**************************/
/* the image list could be freed */
/**************************/
- (void)saveImage:(id)image
{
    [imageList addObject:image];
}
/**************************/
- (void)setUndoType:(int)newType
{
    undoType = newType;
}
/**************************/
- (void)setMeasureNum:(int)mNum
{
    measureNum = mNum;
}
/**************************/
- (int)measureNum
{
    return measureNum;
}
/**************************/
- (int)staffNum
{
    return staffNum;
}
/**************************/
- (int)gStaffNum
{
    return gStaffNum;
}
/**************************/
- (int)pageNum
{
    return pageNum;
}
/**************************/
- (int)undoType
{
    return undoType;
}
/**************************/
- (float)beatPos
{
    return beatPos;
}
/**************************/
- (NSMutableArray *)imageList
{
    return imageList;
}
/**************************/
- (NSMutableArray *)copyList
{
    return copyList;
}
/**************************/
- (NSMutableArray *)structureList
{
    return structureList;
}
/**************************/
- (NSMutableArray *)removedList
{
    return removedList;
}
/**************************/
- (void)setTransInterval:(int)distance
{
    transInterval = distance;
}
/**************************/
- (int)transInterval
{
    return transInterval;
}
/**************************/
- (void)setEnharmonicDir:(int)dir
{
    enharmonicDir = dir;
}
/**************************/
- (int)enharmonicDir
{
    return enharmonicDir;
}
/********************************/
- (void)setButtonLocations:(int)pNum :(int)mNum :(int)whichBeat :(float)location
{
	pageNum = pNum;
	measureNum = mNum;
	beatMarker = whichBeat;
	buttonLocation = location;
}
/********************************/
- (void)setButtonLocation:(float)bLocation { buttonLocation = bLocation; }
/********************************/
- (int)beatMarker { return beatMarker; }
/********************************/
- (int)staffButtonNum { return beatMarker; }
/********************************/
- (float)buttonLocation { return buttonLocation; }
/********************************/
- (void)dealloc
{
    [imageList removeAllObjects];
    [copyList removeAllObjects];
    [structureList removeAllObjects];
    [removedList removeAllObjects];
}
/********************************/

@end
