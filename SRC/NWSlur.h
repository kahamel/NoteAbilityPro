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

#import "NWGraphics.h"
/*******************************/
/*******************************/

@interface NWSlur : NWGraphics
/*******************************/
{
	float x3;
	float y3;
	float beatPos3;
	float deltaBeat3;
	int	measureNum3;
	int	steps3;

	float x4;
	float y4;
	float x5;
	float y5;
	int steps4;
	int measureNum4;
	float beatPos4;
	float deltaBeat4;
	int steps5;
	int measureNum5;
	float beatPos5;
	float deltaBeat5;
    BOOL drawing;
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

- (void)buildGuido:(NSMutableString *)stream;
- (void)buildGuidoStart:(NSMutableString *)stream :(int)tagCounter;
- (void)buildGuidoEnd:(NSMutableString *)stream :(int)tagCounter;

- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;

- (BOOL)isNewSlur;
- (void)drawExtraPoints;
- (void)calcExtraPointsOnNew;
- (NSRect)getControlRect4;
- (NSRect)getControlRect5;
- (void)adjustExtraCP:(int)whichCP to:(NSPoint)newPos;

- (void)drawOutline;
- (int)steps3;
- (void)setSteps3:(int)s3;
- (int)steps4;
- (void)setSteps4:(int)mNum;
- (int)measureNum4;
- (void)setMeasureNum4:(int)mNum;
- (float)beatPos4;
- (void)setBeatPos4:(float)bPos;
- (float)deltaBeat4;
- (void)setDeltaBeat4:(float)bPos;
- (int)steps5;
- (void)setSteps5:(int)mNum;
- (int)measureNum5;
- (void)setMeasureNum5:(int)mNum;
- (float)beatPos5;
- (void)setBeatPos5:(float)bPos;
- (float)deltaBeat5;
- (void)setDeltaBeat5:(float)bPos;
- (void)countSteps4;
- (void)countSteps5;
- (void)setx4:(float)xPos;
- (void)sety4:(float)yPos;
- (void)setx5:(float)xPos;
- (void)sety5:(float)yPos;
- (void)setY4FromSteps:(int)theSteps;
- (void)setY5FromSteps:(int)theSteps;
- (void)calcOffsets4;
- (void)calcOffsets5;
- (BOOL)drawing;
- (void)setDrawing:(BOOL)yesOrNo;
- (float)x4;
- (float)y4;
- (float)x5;
- (float)y5;
- (void)adjustToNewPoint4:(NSPoint)pos;
- (void)adjustToNewPoint5:(NSPoint)pos;
- (void)realignMidPoint;
- (void)calcExtraPoint:(float)x1p :(float)y1p :(float)x2p :(float)y2p :(float)x3p :(float)y3p :(float *)newX4 :(float *)newY4 :(float *)newX5 :(float *) newY5 :(float)curve;
- (void)setX4FromBeatPos;
- (void)setX5FromBeatPos;

/*******************************/




@end
