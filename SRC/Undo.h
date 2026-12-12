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

#import <Foundation/NSObject.h>
/*********************************************************************/
@interface Undo:NSObject
/*********************************************************************/
{
	NSMutableArray *imageList;
	NSMutableArray *copyList;
	NSMutableArray *removedList; 
	NSMutableArray *structureList;
	float beatPos;
	int transInterval;
	int measureNum;
	int staffNum;
	int pageNum;
	int gStaffNum;
	int undoType;
	int enharmonicDir;
	int beatMarker;  		// used for beats and barline buttons
	float buttonLocation; 	//	location of button that has been moved (can be H or V position)
}
/*********************************************************************/
- (void)savePositions:(id)theScore :(float)bPos :(int)mNum :(int)pNum :(int)sNum :(int)gNum;
- (void)setUndoType:(int)newType;
- (int)measureNum;
- (int)staffNum;
- (int)gStaffNum;
- (int)pageNum;
- (int)undoType;
- (float)beatPos;
- (void)setMeasureNum:(int)mNum;
- (void)setTransInterval:(int)distance;
- (int)transInterval;
- (void)setEnharmonicDir:(int)dir;
- (int)enharmonicDir;

- (NSMutableArray *)imageList;
- (void)saveImage:(id)image;
- (NSMutableArray *)copyList;
- (NSMutableArray *)structureList;
- (NSMutableArray *)removedList;
- (void)dealloc;
//1.962
- (void)setButtonLocations:(int)pNum :(int)mNum :(int)whichBeat :(float)location;
- (int)beatMarker;
- (float)buttonLocation;
- (void)setButtonLocation:(float)bLocation;
- (int)staffButtonNum;

/*********************************************************************/
@end
