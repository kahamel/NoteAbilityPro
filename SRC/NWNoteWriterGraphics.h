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
/*******************************/
@interface NWNoteWriterGraphics : NWNoteWriterImage
/*******************************/
{
	float 	beatPos2;
	float 	deltaBeat2;
	int		measureNum2;
	int		steps2;
	int		drawNumber;
	int		fillMethod;
	int		lineType;
	float	lineWidth;
	float 	savedWidth;
	BOOL	isDashed;
	int		tupletValue;
}
/*******************************/
- (void)drawImage;
- (void)drawLine;
- (void)drawSystemDivider;
- (void)calcOffsets;
- (void)setMeasureNum2:(int)mNum2;
- (void)setBeatPos2:(float)bPos2;
- (void)setDeltaBeat2:(float)dBeat;
- (float)getDeltaBeat2;
- (float)beatPos2;
- (void)countSteps2;
- (void)countMeasures;
- (void)setLineWidth:(float)lWidth;
- (void)setFillMethod:(int)fMethod;
- (void)setLineColor;
- (void)setFillColor;
- (void)adjustToNewPoint2:(NSPoint)pos;
- (void)setX1FromSpine;
- (void)calcOffsets2;
- (int)lineType;
- (void)setNumber:(int)theNumber;
- (void)setTheLineType:(int)lType;
- (void)swapX;
- (int)measureNum2;
- (void)setX2FromBeatPos;
- (void)setBeatPosFromX2;
- (float)savedWidth;
- (void)setY2FromSteps:(int)theSteps;
- (int)fillMethod;
- (float)lineWidth;
- (void)forceX2;
- (void)drawBrace;
- (void)drawBraceEnd;
- (void)drawCBrace;
- (void)drawCBraceEnd;
- (void)setSteps2:(int)s2;
- (void)setSavedWidth:(float)sw;
- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;

- (void)setCoords:(float)x1Pos :(float)y1Pos :(float)x2Pos :(float)y2Pos;
- (void)buildGuido:(NSMutableString * )stream;
- (void)buildGuidoStart:(NSMutableString * )stream :(int)tagCounter;
- (void)buildGuidoEnd:(NSMutableString * )stream :(int)tagCounter;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;

- (void)drawCrescendo;
- (void)setLineWidthNW:(int)lWidth;
- (void)setIsDashed:(BOOL)yOrN;
- (void)drawEraser;
- (void)setTupletValue:(int)tValue;
- (void)drawTupletAbove;
- (void)drawTupletBelow;


@end
