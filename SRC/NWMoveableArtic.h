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

@interface NWMoveableArtic : NWImage
/*******************************/
{

}
/*******************************/
- (void)drawImage;
- (void)drawAccent;
- (void)drawSpike;
- (void)drawSpikeR;
- (void)drawDot;
- (void)drawTenuto;
- (void)drawHat;
- (void)drawHatR;
- (void)drawTenutoDot;
- (void)drawAccentDot;
- (void)drawAccentTenuto;
- (void)drawDotTenuto;
- (void)drawDotAccent;
- (void)drawTenutoAccent;
- (void)drawHnClosed;
- (void)drawHnOpen;
- (void)adjustToNewPoint:(NSPoint)pos;
- (void)calcOffsets;
- (void)adjustToStaff;
- (void)calcValuesInMove;
- (void)writeNWImage:(NSMutableData *)outStream;
- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
@end
