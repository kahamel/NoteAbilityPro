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
#define NUM_FB_LINES 4
#define FB_LENGTH 4
typedef char shortStr[FB_LENGTH];
/*******************************/
@interface NWFiguredBass : NWLyric
/*******************************/
{
	shortStr lines[NUM_FB_LINES];
}
/*******************************/
- (void)drawImage;
- (void)setFBText:(NSString *)theText;
- (void)parseText;
- (void)writeNWImage:(NSMutableData *)outStream;
- (void)rebuildDash;
- (int)myFBshow:(float)xPos :(float)yPos :(float)pSize :(shortStr)str :(int)wLine;
- (void)doDashOn:(int)whichLine :(shortStr)str;
- (float)rightEdgeAt:(int)wLine;
- (float)leftEdgeAt:(int)wLine;
- (void)linkObjects:(ScoreView *)theScore;
- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
@end
