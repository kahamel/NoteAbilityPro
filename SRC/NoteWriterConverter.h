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

#import "NWdefs.h"
/*********************************************************************/
@interface NoteWriterConverter:NSObject
{
	Controller *controller;

}
/*********************************************************************/
- (BOOL)readNoteWriter:(NSString *)fileName;
- (void)convertStream:(NSData *)stream;
- (void)setController:(Controller *)theController;
- (void)convertGlobalData:(GlobalFileData *)data;
- (void)convertPageData:(PageFileData *)pd;
- (void)readTextDataFrom:(NSData *)stream onPage:(int)pNum with:(NoteWriterImage *)oldImage;
- (void)loadImages:(int)number onPage:(int)pNum from:(NSData *)stream;
- (void)convertNWImage:(NoteWriterImage *)image;
- (void)readPict:(NSData *)stream :(NoteWriterImage *)oldImage;
- (void)oldLoadImageFrom:(NSData *)stream;
@end
