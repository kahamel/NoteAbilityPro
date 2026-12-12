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

#import "NWNoteWriterGraphics.h"
/*******************************/
/*******************************/

@interface NWNoteWriterSlur : NWNoteWriterGraphics
/*******************************/
{
	float x3;
	float y3;
	float beatPos3;
	float deltaBeat3;
	int	measureNum3;
	int	steps3;
}
/*******************************/
- (void)drawImage;
- (void)calcOffsets;
- (void)setx3:(float)x3Pos;
- (void)sety3:(float)y3Pos;
- (float)x3;
- (float)y3;
- (int)measureNum3;
- (void)setMeasureNum3:(int)mNum3;
- (void)setBeatPos3:(float)bPos3;
- (float)beatPos3;
- (void)setDeltaBeat3:(float)dBeat;
- (float)getDeltaBeat3;
- (void)countSteps3;
- (void)adjustToNewPoint3:(NSPoint)pos;
- (void)autoSecondCP;
- (void)calcOffsets3;
- (NSRect)getControlRect3;
- (void)setX3FromBeatPos;
- (void)setY3FromSteps:(int)theSteps;
- (void)shiftToNewPoint:(NSPoint)pos;
- (void)setSteps3:(int)s3;

- (void)buildGuido:(NSMutableString *)stream;
- (void)buildGuidoStart:(NSMutableString *)stream :(int)tagCounter;
- (void)buildGuidoEnd:(NSMutableString *)stream :(int)tagCounter;

- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;

@end
