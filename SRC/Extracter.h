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

/************ 
CONTENTS OF FILE:
	interface for Extracter (subClass of Object)
*************/
/*********************************************************************/
@class Controller;

@interface Extracter:NSObject

{
	Controller *controller;
}

- (id)init;
- (void)setController:(Controller *)theController;
- (void)extractPart:(float)width :(float)height :(int)imageSize
	:(int)numSystems :(int)numStaves :(int)startGNum;
- (void)extractAllFiles:(float)width :(float)height :(int)imageSize
	:(int)numSystems :(int)numStaves :(int)startGNum;
- (void)extractSingleFile:(float)width :(float)height :(int)imageSize
	:(int)numSystems :(int)numStaves :(int)startGNum;
- (void)saveOrMiniaturize:(id)oldScore :(id)newScore;
- (void)multMeasureCompression:(id)partScore :(int)gNum;
@end
