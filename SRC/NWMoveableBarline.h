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

@interface NWMoveableBarline : NWImage
/*******************************/
{
	int steps2;
}
/*******************************/
- (void)drawImage;
- (void)drawBarline;
- (void)drawDotted;
- (void)drawThinDouble;
- (void)drawThinTriple;
- (void)drawDouble;
- (void)drawRepStart;
- (void)drawRepEnd;
- (void)drawRepBoth;
- (void)drawRepeatDotsAt:(float)xPos;
- (void)calcOffsets;
- (void)countSteps2;
- (void)writeNWImage:(NSMutableData *)outStream;
- (void)setSteps2:(int)s2;
- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
@end
