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
 Class definitions for NWImage (subclass of Object)
 *************/
/*********************************************************************/
/*******************************/

extern NSRect updateRect;
@class ScoreView;
@class NWStaff;

@interface NWImage : NSObject

{
    int		routineCode;	// ID code
    int		numCP;			// number of control points
    int 	measureNum;		// measure Number
    int 	voiceNum;		// voice Number
    int		steps;			// steps above staff base line
    int 	saveStaffNum;	// staved Staff ID number
    int		imageID;		// the image ID
    UInt64		selectedCP;		// number of selected control points
    float		pointSize;		// point size
    float		x1,x2,y1,y2;	// coordinates
    float		xOffset;		// horizontal offset from beat position
    float 		beatPos;		// beat position within measure
    float		pasteOffset;	// distance from first image in Paste
    NWStaff		*staffAssoc;	// the associated staff
    ScoreView	*score;			// the score
    NSColor		*imageColor;	// the colour
    BOOL		isSelected;		// determines whether in an editList...
    NSRect		imageBounds;	// added in version 1.8000 (file struct 180)
}

/*******************************/
- (id)init;
- (void)drawImage;
- (void)undrawImage;
- (int)routineCode;
- (int)steps;
- (int)measureNum;
- (int)saveStaffNum;
- (int)voiceNum;
- (int)numCP;
- (UInt64)selectedCP;
- (float)pointSize;
- (float)x1;
- (float)x2;
- (float)y1;
- (float)y2;
- (float)height;
- (float)width;
- (float)beatPos;
- (float)endBeatPos;
- (ScoreView *)score;
- (NWStaff *)staffAssoc;
- (void)setPointSize:(float)pSize;
- (void)setRoutineCode:(int)rCode;
- (void)setx1:(float)x1Pos;
- (void)setx2:(float)x2Pos;
- (void)sety1:(float)y1Pos;
- (void)sety2:(float)y2Pos;
- (void)setCoords:(float)x1Pos :(float)y1Pos :(float)x2Pos :(float)y2Pos;
- (void)selectAllCP;
- (void)setSelectedCP:(UInt64)cPCode;
- (void)addSelectedCP:(UInt64)cPCode;
- (void)subSelectedCP:(UInt64)cPCode;
- (void)setSteps:(int)theSteps;
- (void)setBeatPos:(float)bPos;
- (void)setVoiceNum:(int)vNum;
- (void)setMeasureNum:(int)mNum;
- (void)setStaffAssoc:(NWStaff *)theStaff;
- (void)setNAScore:(ScoreView *)theScore;
- (void)setImageID:(int)theID;
- (int)imageID;
- (void)setY1FromSteps:(int)theSteps;
- (void)transposeSteps:(int)newSteps;
- (NSRect)getControlRect1;
- (NSRect)getControlRect2;
- (NSRect)getControlRect3;
- (NSRect)getControlRect4;
- (NSRect)getControlRect5;
- (NSRect)getImageRect;
- (NSRect)getEraseRect;
- (NSRect)getExtendedEraseRect;
- (BOOL)gotFirstCP;
- (BOOL)gotSecondCP;
- (BOOL)gotThirdCP;
- (BOOL)gotFourthCP;
- (BOOL)gotFifthCP;
- (BOOL)gotOtherCP;
- (id)checkCPAgainstRects:(const NSRect *)rectList :(int)count;
- (id)checkCPAgainstRect:(NSRect)checkRect;
- (id)checkCPAgainstNextRect:(NSRect)checkRect;
- (id)checkCPAgainstPt:(NSPoint)checkPoint;
- (void)countSteps;
- (void)afterUndo;
- (void)drawCP;
- (void)drawCP1;
- (void)drawCP2;
- (void)clearCP;
- (void)afterMove;
- (void)adjust;
- (void)adjustToSpine;
- (void)adjustToNewPoint:(NSPoint)pos;
- (void)calcOffsets;
- (void)adjustToStaff;
- (void)calcValuesInMove;
- (void)setXOffset:(float)xPos;
- (float)pasteOffset;
- (void)setPasteOffset:(float)durOff;
- (float)xOffset;
- (void)linkObjects:(ScoreView *)theScore;
- (void)restrainMove:(NSPoint *)newPos;
- (void)writeNWImage:(NSMutableData *)outStream;
- (BOOL)buildQList:(NSMutableString *)stream;
- (BOOL)validQList;
- (void)buildExplode:(NSMutableString *)stream;
- (void)buildGuido:(NSMutableString *)stream;
- (void)setColor;
- (void)setImageColor:(NSColor *)color;
- (void)setSaveStaffNum:(int)sSN;
- (NSColor *)imageColor;
- (id)copyWithZone:(NSZone *)zone;
- (void)copyDataTo:(id)newObj;
- (void)preRelease;
- (void)setIsSelected:(BOOL)yesOrNo;
- (BOOL)isSelected;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
- (NSRect)imageBounds;
- (void)setImageBounds:(NSRect)newBounds;
- (void)howardAdjustToNewPoint:(NSPoint)pos;
- (void)adjustToStaffWithoutSlurs;
- (void)setStaffAssocOnly:(NWStaff *)staff;
- (BOOL)isSplitCresc;
- (BOOL)isSplitTrill;
- (BOOL)isSplitOctava;
- (BOOL)isSplitLine;
- (BOOL)isSplitPedal;

- (float)imageWidth;
- (void)adjustToNewPointExtra:(NSPoint)newPos;
- (float)extraX;
- (float)extraY;
- (id)checkCP2AgainstRect:(NSRect)checkRect;
- (BOOL)isSplitGraphic;
- (void)forceSelected:(BOOL)val;
- (void)writeXML:(float)mStart :(int)voice :(int)staff to:(NSMutableString *)stream;
- (NSComparisonResult)compareByBeatPos:(id)otherObject;
- (NSRect)getControlRectE1;
- (NSRect)getControlRectE2;
- (void)drawSelectedCP1;
- (void)drawSelectedCP2;
- (void)drawSelectedCP3;
- (void)drawSelectedCP4;
- (void)drawSelectedCP5;
- (float)x3;
- (float)x4;
- (float)x5;
- (float)eX1;
- (float)eX2;
- (float)y3;
- (float)y4;
- (float)y5;
- (float)eY1;
- (float)eY2;
- (void)clearSelectedCP;

- (int)gotSelectedExtra;
- (void)drawSelectedCPExtra;
- (void)drawSelectedExtra;
- (void)setNumCP:(int)cp;
- (int)conTimbreID;
- (NSRect)getExtendedAndTiedRect;
- (void)checkTiedSelection:(BOOL)state;

@end
