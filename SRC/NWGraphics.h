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
#import "NWImage.h"

@interface NWGraphics : NWImage
/*******************************/
{
	float 	beatPos2;
	float 	deltaBeat2;
	int		measureNum2;
	int		steps2;
	int		drawNumber;
	float	lineWidth;
	float 	lineGray;
	float 	fillGray;
	float 	savedWidth;
	int		fillMethod;
	int 	lineType;
	BOOL	isDotted;
	BOOL 	forceSize;
	NSColor	*lineColor;
	NSColor	*fillColor;
	int		dashLineType;
	BOOL	hasNiente;
#ifdef SMART_CRESC
	NWStaff *staffAssoc2;
	int		saveStaffNum2;
	int		isSplit;
	float 	crescMidY;
#endif
	BOOL 	atFront;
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
- (void)setFillGray:(float)gScale;
- (void)setLineGray:(float)gScale;
- (void)setFillMethod:(int)fMethod;
- (void)adjustToNewPoint2:(NSPoint)pos;
- (void)setX1FromSpine;
- (void)calcOffsets2;
- (int)lineType;
- (void)setNumber:(int)theNumber;
- (void)setTheLineType:(int)lType;
- (void)swapX;
- (int)measureNum2;
- (void)setX2FromBeatPos;
- (void)setForceSize:(BOOL)yesOrNo;
- (void)setBeatPosFromX2;
- (void)forceWidth:(float)fWidth;
- (float)savedWidth;
- (void)setIsDottedLine:(int)dashType;
- (BOOL)isDottedLine;
- (void)setY2FromSteps:(int)theSteps;
- (int)fillMethod;
- (float)fillGray;
- (float)lineGray;
- (float)lineWidth;
- (BOOL)forceSize;
- (void)forceX2;
- (void)drawBrace;
- (void)drawBraceEnd;
- (void)drawCBrace;
- (void)drawCBraceEnd;
- (void)setLineColor:(NSColor *)color;
- (void)setFillColor:(NSColor *)color;
- (void)setLineColor;
- (void)setFillColor;
- (NSColor *)fillColor;
- (NSColor *)lineColor;
- (void)setSteps2:(int)s2;
- (void)setSavedWidth:(float)sw;
- (void)setIsDotted:(BOOL)yesOrNo;
- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;
- (void)linkObjects:(ScoreView *)theScore;
- (int)steps2;
- (void)setCoords:(float)x1Pos :(float)y1Pos :(float)x2Pos :(float)y2Pos;
- (void)buildGuido:(NSMutableString * )stream;
- (void)buildGuidoStart:(NSMutableString * )stream :(int)tagCounter;
- (void)buildGuidoEnd:(NSMutableString * )stream :(int)tagCounter;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;

- (void)drawCrescendo;
- (int)dashLineType;
- (void)setHasNiente:(BOOL)yesOrNo;
- (BOOL)hasNiente;

- (NSRect)getControlRect3;
- (void)setCrescMidY:(float)newPos;
- (float)crescMidY;
- (void)adjustToNewPoint3:(NSPoint)pos;
- (void)checkSecondSystem;
- (void)checkSystemBreak:(id)system1 :(id)system2;
- (BOOL)crossesSystemCres;
- (void)drawSplitDecresc;
- (void)drawSplitCresc;
- (void)setSplitCrescCoords;
- (void)setStaffAssocOnly:(NWStaff *)staff;
- (void)setStaffAssoc2:(NWStaff *)staff;
- (int)isSplit;
- (void)setIsSplit:(int)split;
- (BOOL)isSplitCresc;
- (NWStaff *)staffAssoc2;
- (void)calcDefaultMid;
- (BOOL)isSplitGraphic;
- (BOOL)isSplitLine;
- (BOOL)isSplitTrill;
- (BOOL)isSplitOctava;
- (void)drawTrill;
- (void)drawOctava;
- (void)drawOctavaBasso;
- (void)drawSplitTrill;
- (void)drawSplitLine;
- (void)drawSplitOctava;
- (void)drawSplitOctavaBasso;
- (void)setSplitTrillLineCoords;
- (void)checkSystemBreakLineTrill:(id)system1 :(id)system2;
- (void)checkSecondSystemTrillLine;
- (void)drawHorLine;
- (void)drawLineSplitStart:(float)x1Pos :(float)y1Pos :(float)x2Pos :(float)y2Pos;
- (void)drawLineSplitEnd:(float)x1Pos :(float)y1Pos :(float)x2Pos :(float)y2Pos;
- (void)drawLineSplitMiddle:(System *)sys :(int)gNum :(int)steps;
- (void)drawLineSplitMid:(float)x1Pos :(float)y1Pos :(float)x2Pos :(float)y2Pos;
- (void)drawTrillSplitMiddle:(System *)sys :(int)gNum :(int)localSteps;
- (void)drawOctBSplitMiddle:(System *)sys :(int)gNum :(int)localSteps;
- (void)drawOctASplitMiddle:(System *)sys :(int)gNum :(int)localSteps;
- (NSRect)calcSplitEraseRect;
- (NSRect)calcSplitDecrescEraseRect;
- (NSRect)calcSplitCrescEraseRect;
- (void)setTrillAccidental:(int)trillAcc;
- (void)setAtFront:(BOOL)yesOrNo;
- (BOOL)atFront;
- (void)writeCrescStart:(float)bStart :(int)voice :(int)staff to:(NSMutableString *)stream;
- (void)writeDimStart:(float)bStart :(int)voice :(int)staff to:(NSMutableString *)stream;
- (void)writeCrescEnd:(float)bStart :(int)voice :(int)staff to:(NSMutableString *)stream;
- (void)writeDimEnd:(float)bStart :(int)voice :(int)staff to:(NSMutableString *)stream;
- (void)writeXMLCrescDim:(float)bStart :(int)voice :(int)staff to:(NSMutableString *)stream;
- (void)straightenCresc;

@end
