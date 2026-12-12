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
#import "NWBarline.h"
@class System;
/*******************************/

@interface NWSystemBarline : NWImage
/*******************************/
{
	int type;				// now used for mensurstrich or ticks
	NSMutableArray *barlineList;
	id system;
	BOOL hasBeginRepeat;
}
/*******************************/
- (void)drawImage;
- (void)addBarline:(NWBarline *)theBarline;
- (void)setSystem:(System *)theSystem;
- (void)setBlType:(int)bType;
- (int)barlineType;
- (System *)system;
- (void)deleteStaff:(int)sNum;
- (void)barlineWithAbove:(int)sNum;
- (void)barlineWithBelow:(int)sNum;
- (void)adjustBarlinesAfter:(int)sNum;
- (NSMutableArray *)barlineList;
- (int)barlineTypeAt:(int)gNum;
- (void)writeNWImage:(NSMutableData *)outStream;
- (void)linkObjects:(ScoreView *)theScore :(System *)theSystem;
- (void)drawConductorBarline;
- (void)setBarlineList:(NSMutableArray *)blList;
- (void)buildGuidoInVoice:(NSMutableString *)stream :(int)vNum;
- (void)setHasBeginRepeat:(BOOL)yesOrNo;
- (BOOL)hasBeginRepeat;
- (void)toggleHasBeginRepeat;
- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
@end
