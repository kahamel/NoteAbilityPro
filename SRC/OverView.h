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

@class Controller;

@interface OverView:NSView
{
	Controller *controller;
	float	scale;
	NSRect	viewRect;
	NSRect	pageRect;
}
/*********************************************************************/
- (void)updateView:(id)score;
- (void)setController:(Controller *)theController;
- (void)drawStaves:(id)score :(int)cPage :(NSRect)pRect;
- (void)setPageRect;
- (void)setViewRect;
- (void)setScaleFrom:(id)theScore;
- (void)constrainRect:(id)score :(NSPoint)mLoc :(NSPoint)off;
- (void)scrollScore:(id)score;
- (void)drawScorePage:(id)score :(int)cPage :(NSPoint)origin;
- (void)displayPageNumber:(int)cPage :(NSRect)pRect;
- (BOOL)checkScroll:(id)score :(NSPoint)mLoc :(NSPoint *)offset;
/*********************************************************************/
@end
