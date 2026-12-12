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
/*******************************/
@class NWSystemBarline;

@interface NWBarline : NWImage
/*******************************/
{
	id systemBarline;
	int startStaff;
	int endStaff;
	BOOL isHidden;
	int prevType;
}
/*******************************/
- (void)drawImage;
- (void)drawBarline;
- (void)drawDotted;
- (void)drawThinDouble;
- (void)drawDouble;
- (void)drawRepStart;
- (void)drawRepEnd;
- (void)drawRepBoth;
- (void)drawMensur;
- (void)drawBarlineM;
- (void)drawDottedM;
- (void)drawThinDoubleM;
- (void)drawDoubleM;
- (void)drawRepStartM;
- (void)drawRepEndM;
- (void)drawRepBothM;
- (void)setStartStaff:(int)startNum;
- (void)setEndStaff:(int)endNum;
- (void)setSystemBarline:(NWSystemBarline *)theSystemBarline;
- (int)startStaff;
- (int)endStaff;
- (void)decStartStaff;
- (void)decEndStaff;
- (void)incStartStaff;
- (void)incEndStaff;
- (void)drawRepeatDotsAt:(float)xPos;
- (void)writeNWImage:(NSMutableData *)outStream;
- (void)toggleIsHidden;
- (void)savePrevBarline;
- (int)prevType;
- (void)setPrevType:(int)pT;
- (void)setIsHidden:(BOOL)yesOrNo;
- (void)setFromPrevType;
- (void)addConductor;
- (NWStaff *)staffAssoc;
- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
- (void)drawTickBarline;
- (void)drawBeginRepeat;
- (void)drawThinTripleM;
- (void)drawThinTriple;
@end
