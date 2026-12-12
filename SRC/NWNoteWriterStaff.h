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
#import "NWNoteWriterImage.h"
/*******************************/
/*******************************/

@interface NWNoteWriterStaff : NWNoteWriterImage
/*******************************/
{
	int   measureNum2;
	int   steps2;
	float beatPos2;
	float deltaBeat2;
	float savedWidth;
	int staffNum;
	int gStaffNum;
	int index;
}
/*******************************/
- (void)drawImage;
- (void)setMeasureNum2:(int)mNum2;
- (void)setBeatPos2:(float)bPos2;
- (int)measureNum2;
- (float)beatPos2;
- (int)steps2;
- (void)adjustToSpine;
- (void)setX1FromSpine;
- (void)setX2FromBeatPos;
- (void)setBeatPosFromX2;
- (void)setSteps2:(int)s2;
- (void)countSteps2;
- (void)setSavedWidth:(float)sw;
- (void)setStaffNum:(int)theNum;
- (int)staffNum;
- (void)setGStaffNum:(int)theNum;
- (int)gStaffNum;
- (void)drawReference;
- (float)staffSpace;
- (float)staffLine;
- (void)setNWIndex:(int)ind;
- (int)index;
- (float)top;
- (float)midLine;
- (float)bottom;

@end
