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
		Class definitions for NWText (subclass of NWImage)
*************/
/*********************************************************************/
#import "NWAll.h"
/*******************************/
/*******************************/

@interface NWText : NWImage <NSTextViewDelegate>
/*******************************/
{
	KHTextView *text;	// text object
	NSView *inView;		// pointer to pageView
	NSFont *lastFont;	// pointer to last font used
	int onPage;			// appears on page number
	float grayScale;  	// gray scale of text
	BOOL isGlobal;		// is global text (saved with extraction)
	BOOL hasBox;		// has a frame around the text
	BOOL hidden;		// is hidden
	NSColor	*textFillColor;
	BOOL isAnnotation;
	BOOL hasCircle;		// with a circle around it...
}
/*******************************/
- (void)drawImage;
- (void)display;
- (id)init;
- (id)initTextFrame:(NSRect)theFrame inView:(NSView *)pageView;
- (void)frameText;
- (NSRect)getEraseRect;
- (KHTextView *)text;
- (void)setGrayScale:(float)gScale;
- (int)onPage;
- (void)setPageNum:(int)whichPage;
- (void)adjustToNewPoint:(NSPoint)pos;
- (void)calcOffsets;
- (void)adjustToStaff;
- (void)calcValuesInMove;
- (void)setCoords;
- (void)adjustRect;
- (void)adjustNewText;
- (float)width;
- (float)height;
- (void)setPageView:newView;
- (void)printText:(NSView *)printView;
- (void)linkObjects:(ScoreView *)theScore;
- (void)limitSize:(NSRect *)frame :(NSPoint *)pos;
- (id)freeExceptText;
- (void)toggleGlobal;
- (BOOL)isGlobal;
- (void)sizeToFit;
- (float)textGray;
- (void)toggleHasBox;
- (void)drawTextBox;
- (void)resetCoords;
- (void)setHidden:(BOOL)yesOrNo;
- (BOOL)hidden;
- (void)setTextFillColor:(NSColor *)color;
- (NSColor *)textColor;
- (NSView *)inView;
- (void)copyToHeader:(NWText *)hText;
- (void)copyToText:(NWText *)hText;
- (void)setNewText:(KHTextView *)newText;
- (void)calcPosition;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
- (void)initialize:(NSRect)withFrame;
- (void)setLastFont:(NSFont *)lF;
- (id)copyWithZone:(NSZone *)zone;
- (void)copyDataTo:(id)newObj;
- (void)makeLarger;
- (void)makeSmaller;
- (NSFont *)lastFont;
- (float)textWidth;
- (void)attachToScore:(id)theScore;
- (void)convertToAnnotation:(BOOL)yesOrNo;
- (void)setIsAnnotation:(BOOL)yesOrNo;
- (BOOL)isAnnotation;
- (void)setFontSizeTo:(float)pSize;
- (void)setFont:(NSFont *)newFont;
- (float)midY;
- (void)changeFont:(NSFont *)newFont onRange:(NSRange)range;
- (NSRect)bounds;
- (void)toggleHasCircle;
- (void)drawTextCircle;
- (void)addTextWithString:(NSString *)theString andFont:(NSFont *)theFont;
- (void)setHasBox:(BOOL)yesOrNo;
- (void)setHasCircle:(BOOL)yesOrNo;
- (BOOL)hasBox;
- (BOOL)hasCircle;
- (int)numLines;
- (NSRect)getTextArea;
- (void)checkForTempoMarking:(NSCoder *)aCoder;
- (void)resetAfterUndo;
- (void)setAlignment:(NSTextAlignment)align;
- (void)insertNewTempo;
@end
