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

/*********************************************************************/
/*******************************/

@interface NWImportSound : NWImage
/*******************************/
{
	NSString	*path;
	NSRect		bounds;
	BOOL		isHidden;
	float		soundfileVolume;
	float		soundfileDuration;
	NSSlider	*volumeSlider;
	BOOL		lost;
	NSImage		*audioImage;
}
/*******************************/
+ (BOOL)canInitWithPasteboard:(NSPasteboard *)pboard;

- (id)init;
- (id)initWithContentsOfFile:(NSString *)file;
- (id)initWithContentsOfURL:(NSURL *)file;
- (id)initWithPasteboard:(NSPasteboard *)pboard;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
- (void)drawImage;
- (void)setCoordsFromBounds;
- (NSRect)bounds;
- (void)adjustToNewPoint:(NSPoint)pos;
- (void)adjustToNewPoint2:(NSPoint)pos;
- (void)adjustToStaff;
- (void)calcValuesInMove;
- (void)calcOffsets;
- (void)writeNWImage:(NSMutableData *)outStream;
- (void)dealloc;
- (void)setY2FromHeight;
- (void)setX2FromWidth;
- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;
- (NSString *)path;
- (void)setSoundPath:(NSString *)oldPath;
- (void)setBounds:(NSRect)aRect;
- (void)displayBeatPos:(float)originX :(float)originY;
- (void)displaySoundName:(float)originX :(float)originY;
- (float)soundfileVolume;
- (void)setSoundfileVolume:(float)sfV;
- (void)initSliderWithValue:(int)volume;
- (float)soundfileDuration;
- (void)setSoundfileDuration:(float)sfD;
- (void)calcDuration;
- (void)attachSlider;
- (void)detachSlider;
- (void)drawVolume;
- (void)drawDuration;
- (BOOL)findMissingFile:(NSString *)pathName;
- (id)volumeSlider;
- (void)setLost:(BOOL)isLost;
- (void)drawAudioImage;
- (void)setAudioImage:(NSImage *)image;
- (void)importAudioImage:(NSImage *)image;
@end
