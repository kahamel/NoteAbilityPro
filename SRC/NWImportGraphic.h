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

@interface NWImportGraphic : NWImage
/*******************************/
{
	NSImage *image;
	NSSize 	originalSize;	
	NSRect 	bounds;
	BOOL	atFront;
	BOOL	isHidden;
    BOOL	isGlobal;
}
/*******************************/
+ (BOOL)canInitWithPasteboard:(NSPasteboard *)pboard;

- (id)init;
- (id)initWithImage:(NSImage *)anImage;
- (id)doInitFromImage:(NSImage *)anImage;
- (id)initWithPasteboard:(NSPasteboard *)pboard;
- (id)initWithContentsOfFile:(NSString *)file;
- (id)initWithContentsOfURL:(NSURL *)file;
- (NSRect)bounds;
- (void)setBounds:(NSRect)aRect;

- (BOOL)isOpaque;
- (void)setAtFront:(BOOL)yesOrNo;
- (BOOL)atFront;
- (void)toggleIsHidden;
- (BOOL)isHidden;

- (BOOL)canEmitEPS;
//- (void)writeEPSToStream:(NSData *)stream;
- (BOOL)canEmitTIFF;
//- (void)writeTIFFToStream:(NSData *)stream;

- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;

- (float)imageWidth;
- (float)imageHeight;

- (void)drawImage;
- (void)setVars;
- (void)setCoordsFromBounds;
- (void)adjustToNewPoint:(NSPoint)pos;
- (void)calcOffsets;
- (void)adjustToStaff;
- (void)calcValuesInMove;
- (void)writeNWImage:(NSMutableData *)outStream;
- (void)dealloc;
- (id)freeExceptImage;
- (void)setY2FromHeight;
- (void)setX2FromWidth;
- (void)setOriginalSize:(NSSize)oS;
- (void)setImportImage:(NSImage *)im;
- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;
- (void)toggleGlobal;
- (BOOL)isGlobal;
- (void)fixEPSFile;
- (NSData *) PNGRepresentationOfImage:(NSImage *) theImage;
@end
