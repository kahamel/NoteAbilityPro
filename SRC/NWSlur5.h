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

#import "NWSlur.h"
/*******************************/
/*******************************/

@interface NWSlur5 : NWSlur
/*******************************/
{
//	BOOL drawing;
	float eX1;
	float eY1;
	float eX2;
	float eY2;
	float beatPosE1;
	float beatPosE2;
	float deltaBeatE1;
	float deltaBeatE2;
	int	measureNumE1;
	int	measureNumE2;
	int	stepsE1;
	int	stepsE2;
}
/*******************************/
- (void)drawImage;
- (void)calcOffsets;
- (void)setEx1:(float)x4Pos;
- (void)setEy1:(float)y4Pos;
- (void)setEx2:(float)x4Pos;
- (void)setEy2:(float)y4Pos;
- (float)eX1;
- (float)eY1;
- (float)eX2;
- (float)eY2;
- (int)measureNumE1;
- (void)setMeasureNumE1:(int)mNum4;
- (int)measureNumE2;
- (void)setMeasureNumE2:(int)mNum5;

- (void)setBeatPosE1:(float)bPos4;
- (float)beatPosE1;
- (void)setDeltaBeatE1:(float)dBeat;
- (float)getDeltaBeatE1;
- (void)setBeatPosE2:(float)bPos5;
- (float)beatPosE2;
- (void)setDeltaBeatE2:(float)dBeat;
- (float)getDeltaBeatE2;

- (void)countStepsE1;
- (void)adjustToNewPointE1:(NSPoint)pos;
- (void)countStepsE2;
- (void)adjustToNewPointE2:(NSPoint)pos;

- (void)autoSecondCP;
- (void)calcOffsetsE1;
- (void)calcOffsetsE2;
- (NSRect)getControlRectE1;
- (NSRect)getControlRectE2;

- (void)shiftToNewPoint:(NSPoint)pos;
- (void)setStepsE1:(int)s4;
- (void)setStepsE2:(int)s5;

- (void)setEX1FromBeatPos;
- (void)setEY1FromSteps:(int)theSteps;
- (void)setEX2FromBeatPos;
- (void)setEY2FromSteps:(int)theSteps;

- (void)setDrawing:(BOOL)yesOrNo;
- (void)autoFourthCP;
- (int)stepsE1;
- (int)stepsE2;
@end
