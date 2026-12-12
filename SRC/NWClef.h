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

@interface NWClef : NWImage
/*******************************/
{

}
/*******************************/
- (void)drawImage;
- (void)drawBass;
- (void)drawAlto;
- (void)drawTreble;
- (void)drawTenor;
- (void)drawTenTreble;
- (void)drawSoprano;
- (void)drawBassOct;
- (void)drawBassOctUp;
- (void)drawPerc;
- (void)drawDoubleTreble;
- (void)drawDoubleBass;
- (void)drawPerc2;
- (void)drawBasso;
- (void)drawBaritone;
- (void)drawCSoprano;
- (void)drawCAlto;
- (void)drawCBaritone;
- (void)drawFrench;
- (void)drawMedCClef1;
- (void)drawMedCClef2;
- (void)drawMedFClef1;
- (void)drawMedFClef2;
- (void)drawSmallBass;
- (void)drawSmallAlto;
- (void)drawSmallTreble;
- (void)writeNWImage:(NSMutableData *)outStream;
- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
@end
