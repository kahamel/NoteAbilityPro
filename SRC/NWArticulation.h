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

@interface NWArticulation : NWImage
/*******************************/
{
	id 		noteAssoc;
	int		relativePos;
	int		stepsFrom;
}
/*******************************/
- (void)drawImage;
- (void)drawAccent;
- (void)drawSpike;
- (void)drawDot;
- (void)drawTenuto;
- (void)drawHat;
- (void)drawTenutoDot;
- (void)drawAccentDot;
- (void)drawAccentTenuto;
- (void)drawHnClosed;
- (void)drawHnOpen;
- (void) drawLV;
- (void) drawAccentLV;
- (void) drawTenutoLV;
- (void) drawHatLV;
- (void)setRelativePos:(int)rPos;
- (void)setStepsFrom:(int)newSteps;
- (void)setNoteAssoc:theNote;
- (int)stepsFrom;
- (int)relativePos;
- (void)adjustToNewPoint:(NSPoint)pos;
- (void)calcOffsets;
- (float)pointSize;
- (BOOL)isAbove;
- (void)adjustToStaff;
- (void)calcValuesInMove;
- (id)noteAssoc;
- (NWStaff *)staffAssoc;
- (id)freeExceptNote;
- (float)calcY1;
- (void)writeNWImage:(NSMutableData *)outStream;
- (void)setArticEffect:theNote;
- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
- (void) drawLVOnly;
- (void)drawLVDown;
- (void)drawLVUp;
- (void)setNoteAssocNoEffect:(id)theNote;
- (BOOL)slurInside;
- (void)writeArticulationTo:(NSMutableString *)stream;
@end
