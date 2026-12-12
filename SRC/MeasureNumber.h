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
@class MSpine;
@class MeasureInfo;
@class ScoreView;

@interface MeasureNumber : NSObject

{
MeasureInfo		*mInfo;
char		pNum[6];		// string to draw	
int		style;			// plain, box or circle
int		position; 		// above barline or centred
int		where;			// above below or both
int		distance;		// steps
ScoreView		*score;			// score has font info
int		above1;			// added 1.54 (above which staff ID)
int		above2;			// added 1.54 (above which staff ID)
int		hOffset;		// added 1.54 (horizontal offset)
float	numWidth;		// added 2.001 (for optimized drawing...)
int		actualNumber;
int		mNumberType;
BOOL	isVisible;
}

- (void)setImageFrameStyle:(int)theStyle;
- (void)setPosition:(int)thePosition;
- (void)setDistance:(int)theDistance;
- (void)setNAScore:(ScoreView *)theScore;
- (void)setMInfo:(MeasureInfo *)theMInfo;
- (void)setHOffset:(int)hOff;
- (void)setWhere:(int)theCode :(int)a1Val :(int)a2Val;
- (void)setNumber:(int)num;
- (void)drawAbove:(NSFont *)font :(MSpine *)mSpine;
- (void)drawBelow:(NSFont *)font :(MSpine *)mSpine;
- (void)drawIt :(NSFont *)font :(float)width :(float)centreX :(float)x1 :(float)y1;
- (void)drawImage;
- (void)writeNWImage:(NSMutableData *)outStream;
- (void)writeNWAbove:(MSpine *)mSpine :(NSMutableData *)outStream;
- (void)writeNWBelow:(MSpine *)mSpine :(NSMutableData *)outStream;
- (void)drawAboveID:(NSFont *)font :(MSpine *)mSpine :(int)aboveID;
- (void)drawAll:(NSFont *)font :(MSpine *)mSpine;
- (void)calcWidth;
- (void)setMNumberTypeTo:(int)newType;
- (void)setIsVisible:(BOOL)yesOrNo;
- (BOOL)isVisible;
- (void)setMeasureNumberFormat:(int)type;
@end
