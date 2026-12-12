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

@interface NWLute : NWImage
/*******************************/
{
	char	luteChar[2];
	int 	type;
	int 	pitch;
	float	noteDuration;
}
/*******************************/
- (void)drawImage;
- (void)setCharacter:(int)charValue;
- (void)setChar:(char)theChar;
- (void)setFromKeyNum:(int)keyNum;
- (void)adjustToNewPoint:(NSPoint)pos;
- (void)calcOffsets;
- (void)adjustToStaff;
- (void)calcValuesInMove;
- (void)setTypeAndPitch:(int)row :(int)col;
- (int)luteType;
- (int)lutePitch;
- (float)noteDuration;
- (void)setNADuration:(float)theDur;
- (int)keyNote;
- (int)accidental;
- (void)shiftLower;
- (void)shiftHigher;
- (void)writeNWImage:(NSMutableData *)outStream;
- (void)setType:(int)t andPitch:(int)p;
- (float)midiDuration;
- (int)tuningValue;
- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
@end
