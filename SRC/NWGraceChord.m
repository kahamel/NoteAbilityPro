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

#import "NWAll.h"

#define GN_DEFAULT_STEM (pointSize)
/********************************/
@implementation NWGraceChord

- (id)init
{
    self = [super init];
    if (self) {
        chord = nil;
        noteList = [[NSMutableArray alloc] initWithCapacity:2];
    }
    return self;
}
/*******************************/
- (void)drawImage
{
    NSEnumerator *enum1 = [noteList objectEnumerator];
    NWImage *theNote;
    if (NSIntersectsRect(imageBounds,updateRect)) {    
   	[mainNote drawImage];
        while ((theNote = [enum1 nextObject])) {
            if (theNote != mainNote) [(NWGraceNote *)theNote drawInChord];
        }
        if (hasArticulation && articulation) [articulation drawImage];
        [self drawCP];
    }
}
/*******************************/
- (void)setChordStem:(id)lastNote
{
    y2 = (direction == DOWN ? [lastNote y1] - GN_DEFAULT_STEM :
          [lastNote y1] + GN_DEFAULT_STEM);
    if ((direction == DOWN && y2 >= [staffAssoc midLine]) ||
        (direction == UP && y2 < [staffAssoc midLine]))
        y2 = [staffAssoc midLine];
}
/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
    NSEnumerator *enum1 = [noteList objectEnumerator];
    NWImage *theImage;
    [mainNote writeNWImage:outStream];
    while ((theImage = [enum1 nextObject])) {
        if (theImage != mainNote)[(NWGraceNote *)theImage writeNWInChord:outStream];
    }
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
    NSEnumerator *enum1;
    NWImage *theImage;
    [self setMainNote];
    enum1 = [noteList objectEnumerator];
    while ((theImage = [enum1 nextObject])) [(NWGraceNote *)theImage setChord:self];
    return self;
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWGraceChord *newObj = [[NWGraceChord allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)buildGuido:(NSMutableString *)stream
{
	// DO NOT INCLUDE GRACE NOTES FOR NOW....
}	
/*******************************/
- (float)durationFromGraceNote
{
	return [mainNote durationFromGraceNote];
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWGraceChord\n");
#endif	

}

/*******************************/
@end

