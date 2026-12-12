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

/*******************************/
#import "NWNoteWriterImage.h"
@class NWNoteWriterSubBeam;
/*******************************/
@interface NWNoteWriterMultiBeam : NWNoteWriterImage
/*******************************/
{
	float 	beatPos2;
	float 	deltaBeat2;
	int		measureNum2;
	int		steps2;
	float	savedWidth;
	int		numBeams;
	int		direction;
	NSMutableArray *subBeams;		// list of subBeams (different rhythmic groups)
}
/*******************************/
- (void)drawImage;
- (void)setBeamDirection:(int)dir;
- (int)direction;
- (void)calcOffsets;
- (void)setMeasureNum2:(int)mNum2;
- (void)setBeatPos2:(float)bPos2;
- (void)setDeltaBeat2:(float)dBeat;
- (float)getDeltaBeat2;
- (float)beatPos2;
- (void)countSteps2;
- (void)adjustToNewPoint2:(NSPoint)pos;
- (void)calcOffsets2;
- (int)measureNum2;
- (float)savedWidth;
- (void)setY2FromSteps:(int)theSteps;
- (void)setX2FromBeatPos;
- (void)setBeatPosFromX2;
- (void)setSteps2:(int)s2;
- (void)setSavedWidth:(float)sw;
- (void)setNumBeams:(int)num;
- (int)numBeams;
- (float)calcIntersectionR:(float)x1Pos :(float)x2Pos :(float)y1Pos :(float)y2Pos;
- (float)calcIntersectionL:(float)x1Pos :(float)x2Pos :(float)y1Pos :(float)y2Pos;
- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
- (void)addSubBeam:(NWNoteWriterSubBeam *)sb;
- (NSMutableArray *)subBeams;
- (void)setSubBeams:(NSMutableArray *)sB;
- (float)calcMasterIntersection:(float)xPos;
- (BOOL)gotOtherCP;
- (void)adjustToNewPointExtra:(NSPoint)newPos;
- (float)extraX;
- (float)extraY;
- (void)recalcSubBeams;
- (void)checkBeamClip;

@end
