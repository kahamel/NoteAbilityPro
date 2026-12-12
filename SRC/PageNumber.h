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
@class ScoreView;
@class Page;

@interface PageNumber : NSObject
/*******************************/
{
char	pNum[4];	// string to draw	
int	pLoc;		// location on page
int	pCorner;	// always right, left or alternate
float	insetY;		// from Bottom
float	insetX;		// from Left
float	yPos;		// actual y position
float	xPos;		// actual y position
ScoreView *score;	// score has font info
Page	*page;			// page
BOOL	isVisible;
float numWidth;
}
/*******************************/
- (void)setNAScore:(ScoreView *)theScore;
- (void)setThePage:(Page *)thePage;
- (void)setPageNumberData:(int)pNumLoc :(int)pNumCorner :(float)XOffset 
	:(float)YOffset;
- (void)drawImage;
- (void)drawBottomCentre;
- (void)drawTopCentre;
- (void)drawBottomCorner;
- (void)drawTopCorner;
- (BOOL)thisPageEven;
- (BOOL)isVisible;
- (void)setIsVisible:(BOOL)yesOrNo;
- (void)writeNWImage:(NSMutableData *)outStream;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
- (void)calcWidth;
- (void)resetPageTo:(id)thePage;
- (float)getXPos;
- (float)getYPos;
@end
