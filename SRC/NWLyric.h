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

@interface NWLyric : NWImage
/*******************************/
{
	int	verse;
	int 	onPage;
	int	dashToID;
	int	underscoreToID;
	BOOL	hasDash;
	BOOL	hasUnderscore;
	id 	dashTo;
	id 	underscoreTo;
	NSFont	*font;
	NSMutableString *text; 
	float	sWidth;
	float	sHeight;
	BOOL	hasSlur;
	float 	dashSave;
	float 	underscoreSave;
}
/*******************************/
- (void)drawImage;
- (void)drawLyric;
- (NSRect)getEraseRect;
- (void)setLyricText:(NSString *)theText;
- (void)calcValuesInMove;
- (void)calcOffsets;
- (void)adjustToStaff;
- (void)adjustToNewPoint:(NSPoint)pos;
- (void)setDashTo:(id)nextLyric;
- (BOOL)hasDash;
- (BOOL)hasUnderscore;
- (void)doDash;
- (void)calcDashPos:(float)start :(float)end :(float)yPos;
- (void)doUnderscore;
- (void)setLyricVerse:(int)theVerse;
- (float)rightEdge;
- (float)leftEdge;
- (void)setUnderscoreTo:(id)nextNote;
- (void)setHasUnderscore:(BOOL)yesOrNo;
- (void)setHasDash:(BOOL)yesOrNo;
- (id)dashTo;
- (id)underscoreTo;
- (int)verse;
- (void)setLyricFont:(NSFont *)newFont;
- (void)writeNWImage:(NSMutableData *)outStream;
- (void)rebuildDash;
- (void)linkObjects:(ScoreView *)theScore;
- (int)onPage;
- (void)setSave:(float)dSave :(float)uSave;
- (void)setSWidth:(float)sW :(float)sH;
- (void)setPageNum:(int)whichPage;
- (void)drawEndDash;
- (NSFont *)lyricFont;
- (void)slurText;
- (NSString *)getText;
- (float)underscoreSave;
- (float)dashSave;
- (void)setHasSlur:(BOOL)yesOrNo;
- (void)calcStringWidth;
- (float)accidentalWidth;
- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
- (void)passLyricText:(NSMutableString *)s;
- (void)passFont:(NSFont *)f;

@end
