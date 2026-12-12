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

#import "NWMaxText.h"


@interface NWFwdText : NWMaxText
/*******************************/
{
	float fwdDuration;
	float xBarEnd;
	float yBarEnd;
	int measureNum2;
	int lastLength;
}
/*******************************/
- (void)setFwdDuration:(float) dur;
- (float)fwdDuration;
- (void)drawFwdFrame;
- (void)displayBeatPos:(float)originX :(float)originY;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;
- (float)adjustToClosestPoint:(float)xPos;
- (void)calcFWDDuration;
- (void)calculateDuration;
- (void)drawDuration;
- (void)setxBarEnd:(float)pos;
- (void)setyBarEnd:(float)pos;
- (void)setMeasureNum2:(float)mNum;
- (void)drawPartialFWDFrom:(int)mNum;
- (int)measureNum2;
- (void)setMyColor;

- (void)textDidChange:(NSNotification *)notification;
@end
