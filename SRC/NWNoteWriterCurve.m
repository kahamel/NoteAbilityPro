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
#import "NWNoteWriterCurve.h"

/*******************************/
#define MAX_SLUR (pointSize / 1.5)
#define MIN_SLUR (pointSize / 8)
#define SLUR_DIV 5
/*******************************/

@implementation NWNoteWriterCurve : NWNoteWriterSlur

/*******************************/
- (id)init
{
    self = [super init];
    if (self)  numCP = 3;
    return self;
}
/*******************************/
- (void)drawImage
{
    if (NSIntersectsRect(imageBounds,updateRect)) {    
        if (isDashed) [DRAWER PSSetDotted:pointSize];
        [self setLineColor];
        if (x3 != x1) [DRAWER PSCurve:x1 :y1 :x2 :y2 :x3 :y3 : lineWidth];
        if (isDashed) [DRAWER PSSetSolid:pointSize];
        [self drawCP];
    }
}
/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
    short x1Pos = (short)(nWXCoord((int)x1));
    short y1Pos = (short)([CONVERTER nWYCoord:(int)y1]);
    short x2Pos = (short)(nWXCoord((int)x2));
    short y2Pos = (short)([CONVERTER nWYCoord:(int)y2]);
    short x3Pos = (short)(nWXCoord((int)x3));
    short y3Pos = (short)([CONVERTER nWYCoord:(int)y3]);
    short width = (short)(int)lineWidth;
    writeNWCurve(x1Pos,y1Pos,x2Pos,y2Pos,x3Pos,y3Pos,width, outStream);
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
    NWNoteWriterCurve *newObj = [[NWNoteWriterCurve allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWNoteWriterCurve\n");
#endif	

}
/*******************************/
@end
