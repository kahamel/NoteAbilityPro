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

@interface NWTab : NWImage
/*******************************/
{
	char	tabChar[4];
	int 	string;
	int 	pitch;
	float	noteDuration;
    int	tabType;
    float 	relDur;
}
/*******************************/
- (void)drawImage;
- (void)setString:(int)s andPitch:(int)p;
- (void)adjustToNewPoint:(NSPoint)pos;
- (void)calcOffsets;
- (void)adjustToStaff;
- (void)calcValuesInMove;
- (float)noteDuration;
- (void)setNADuration:(float)theDur;
- (void)setTabChar:(const char *)str;
- (int)lutePitch;
- (int)keyNote;
- (int)accidental;
- (void)writeNWImage:(NSMutableData *)outStream;
- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
- (void)passChar:(char *)passTab;
- (int)tabType;
- (void)setTabType:(int)type;
- (float)tieTop;
- (float)tieBottom;
- (float)tieLeft;
- (float)tieRight;
- (void)setRelDuration:(float)newRelDur;
- (float)relDur;
- (float)midiDuration;
- (void)addDuration:(float)newDur;
- (BOOL)isExtendedNote;
- (int)tuningValue;

@end
