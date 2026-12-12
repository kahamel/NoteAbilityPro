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
	interface for Beat (subClass of Object)
*************/
/*********************************************************************/
/*********************************************************************/
@interface Beat:NSObject
{
	NSMutableArray *beatPointList;	/* hold the list of beatPoints */
	int maxUnits;		/* total number of units in beat */
	int startOffset;	/* number of measures from measure start */
	int drawOffset;		/* drawing position offset from beat start */
} 
/*********************************************************************/
- (id)init;
- (void)setValues:(int)mUnits :(int)sOffset :(int)dOffset;
- (int)startOffset;
- (void)setStartOffset:(int)offset;
- (void)shiftStartOffset:(int)offset;
- (int)drawOffset;
- (void)setDrawOffset:(int)offset;
- (int)maxUnits;
- (void)setMaxUnits:(int)units;
- (void)adjustMaxUnits:(int)units;
- (BeatPoint *)newBeatPointAt:(float)beatFrac;
- (void)setBeatPoint:(float)frac;
- (int)calcUnits:(float)beatFrac;
- (void)adjustBeatPoint:(float)beatFrac by:(int)numUnits;
- (float)getPointAfter:(float)bPos;
- (float)getPointBefore:(float)bPos;
- (NSMutableArray *)beatPointList;
- (void)appendBeatPointAt:(float)beatFrac :(int)units;
- (void)stretchBeatPointBy:(int)numUnits;
- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;
/*********************************************************************/
@end
