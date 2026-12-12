/*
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
 */

@class ScoreView;

@interface VABar:NSObject
/*********************************************************************/
{
ScoreView	*score;
NWStaff *currentStaff;
float 	pointSize;
NSPoint vAPos;
NSRect 	vABox;
NSRect 	vABoxUp;
NSRect 	vABoxDown;
NSRect  sharpBox;
NSRect  flatBox;
NSRect  restBox;
NSRect  undoBox;
NSRect  iosGrabBox;
NSRect  iosBackBox;

NSFont *positionFont;
NSFont *tupletFont;
id		prevPageView;
BOOL   selected;
}
/*********************************************************************/
- (id)init;
- (void)drawVABar:(int)mNum :(float)bPos;
- (void)drawVAText:(int)mNum :(float)bPos;
- (void)setNAScore:(ScoreView *)theScore;
- (void)setVABox;
//- (void)vANewPos:(float)xPos onStaff:(NWStaff *)theStaff;
- (void)vANewPos:(float)xPos onStaff:(NWStaff *)theStaff onPage:(id)aPageView;
- (void)vANewStaff:(NWStaff *)theStaff;
- (void)resetSize;
- (void)drawLedgers;
- (void)drawArrows;
- (void)drawColourBar:(float)bPos;
- (NSRect)getVABox;
- (NSRect)getVABoxUp;
- (NSRect)getVABoxDown;
- (NSRect)getGrabBox;
- (NSRect)getBackBox;
- (NSRect)bounds;
- (NSRect)getSharpBox;
- (NSRect)getFlatBox;
- (NSRect)getRestBox;
- (NSRect)getUndoBox;
- (void)drawAccidentals;
- (void)drawGrabBox;
- (float)top;
- (float)bottom;
- (float)vAPosX;
- (float)staffTop;
- (float)staffBottom;
- (int)staffNum;
- (int)gStaffNum;
- (NWStaff *)currentStaff;
- (id)prevPageView;
- (void)setSelected:(BOOL)yesOrNo;
- (BOOL)selected;

/*********************************************************************/

@end
