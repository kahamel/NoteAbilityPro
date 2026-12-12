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
@class System;

@interface NWTimeSig : NWImage
/*******************************/
{
	int num;
	int type;
	id barline;
}
/*******************************/
- (void)setBarline:(id)theBarline;
- (void)drawImage;
- (void)drawTSAt:(int)n :(int)d :(float)xPos;
- (NSRect)getEraseRect;
- (void)setNum:(int)theNum;
- (void)setTSType:(int)theType;
- (void)adjustToNewPoint:(NSPoint)pos;
- (void)calcValuesInMove;
- (void)calcOffsets;
- (void)adjustToStaff;
- (float)width;
- (void)setOffset:(System *)system;
//- (void)setEncodeNum:(int)val;
//- (void)setEncodeDenom:(int)val;
- (int)num;
- (int)timeSigType;
- (void)writeNWImage:(NSMutableData *)outStream;
- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
- (void)drawPlusAt:(float)x;
- (id)barline;

@end
