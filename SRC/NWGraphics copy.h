/*********************************************************************/
/*********************************************************************/
/***** Copyright 1993-2008  Keith A. Hamel - All Rights Reserved *****/
/*****               ALL MATERIAL IN THIS FILE IS                *****/
/*****     THE EXCLUSIVE PROPERTY OF KEITH A. HAMEL AND MAY      *****/
/*****      NOT BE COPIED OR REPRODUCED IN ANY WAY OR FORM       *****/
/*********************************************************************/
/*********************************************************************/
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
#endif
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

- (void)setCoords:(float)x1Pos :(float)y1Pos :(float)x2Pos :(float)y2Pos;
- (void)buildGuido:(NSMutableString * )stream;
- (void)buildGuidoStart:(NSMutableString * )stream :(int)tagCounter;
- (void)buildGuidoEnd:(NSMutableString * )stream :(int)tagCounter;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;

- (void)drawCrescendo;
- (int)dashLineType;
- (void)setHasNiente:(BOOL)yesOrNo;

#ifdef SMART_CRESC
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
#endif

@end