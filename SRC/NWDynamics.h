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
		Class definitions for NWDynamic (subclass of NWImage)
*************/
/*********************************************************************/
/*******************************/
/*******************************/

@interface NWDynamics : NWImage
/*******************************/
{

}
/*******************************/
- (void)drawImage;
- (void)drawFFFF;
- (void)drawFFF;
- (void)drawFF;
- (void)drawF;
- (void)drawMF;
- (void)drawMP;
- (void)drawP;
- (void)drawPP;
- (void)drawPPP;
- (void)drawPPPP;
- (void)drawFP;
- (void)drawFFP;
- (void)drawFFFP;
- (void)drawFPP;
- (void)drawFFPP;
- (void)drawFFFPP;
- (void)drawFPPP;
- (void)drawFFPPP;
- (void)drawFFFPPP;
- (void)drawSFZ;
- (void)drawSF;
- (void)drawSFFZ;
- (void)drawSFFP;
- (void)drawFZ;
- (void)drawSFP;
- (void)adjustToNewPoint:(NSPoint)pos;
- (void)calcOffsets;
- (void)adjustToStaff;
- (void)calcValuesInMove;
- (void)writeNWImage:(NSMutableData *)outStream;
- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
- (void)writeXMLValueTo:(NSMutableString *)stream;
- (void)writeSecondXMLValueTo:(NSMutableString *)stream;
- (BOOL)hasSecondDynamic;
- (int)addOffset;
@end
