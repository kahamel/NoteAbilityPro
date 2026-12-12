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
interface for TempoData (subClass of NSObject)
*************/
/*********************************************************************/


@interface TupletData:NSObject
{
	int tupletValue;
	int inTimeOf;
	int hasBracket;
	int hasRatio;
	int	aboveOrBelow;
	float dy1;
	float dy2;
}

- (id)init;
- (id)initWithData:(int)tv :(int)inTime :(BOOL)hasB :(BOOL)hasR :(int)pos :(float)y1 :(float)y2;
- (void)setValues:(int)tv :(int)inTime :(BOOL)hasB :(BOOL)hasR :(int)pos :(float)y1 :(float)y2;
- (int)tupletValue;
- (int)inTimeOf;
- (int)aboveOrBelow;
- (int)hasBracket;
- (int)hasRatio;
- (float)dy1;
- (float)dy2;

@end
