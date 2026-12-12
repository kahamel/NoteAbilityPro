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
interface for SlurData (subClass of NSObject)
*************/
/*********************************************************************/


@interface SlurData:NSObject
{
	float x1Offset;
	float y1Offset;
	float x2Offset;
	float y2Offset;
	int	aboveOrBelow;
}

- (id)init;
- (id)initWithData:(int)place :(float)x1 :(float)y1 :(float)x2 :(float)y2;
- (void)setValues:(int)place :(float)x1 :(float)y1 :(float)x2 :(float)y2;
- (int)aboveOrBelow;
- (float)x1Offset;
- (float)y1Offset;
- (float)x2Offset;
- (float)y2Offset;

@end
