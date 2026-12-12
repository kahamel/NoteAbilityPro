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
#import "NWImages.h"
#import "NWGlobals.h"
#import "noteDefs.h"
#import "NWNoteWriterAcc.h"

extern char guidoString[];
/*******************************/
#define MACC_XOFFSET (pointSize * .2)
#define MACC_YOFFSET (pointSize * .3)
#define MACC_WIDTH (pointSize * .4)
#define MACC_HEIGHT (pointSize * .6)
#define FULL_SIZE (pointSize)
#define SMALL_SIZE (pointSize * .75)
#define NW_NAT_FLAT_IN (pointSize * -.1)
#define NW_SHARP_IN (pointSize * -.1)
#define NW_DSHARP_IN (pointSize * -.1)
#define NW_QFLAT_IN (pointSize * -.05)
#define NW_TQFLAT_IN (pointSize * -.1)
#define NW_QSHARP_IN (pointSize * -.05)
#define NW_TQSHARP_IN (pointSize * -.1)
#define NW_DFLAT_IN (pointSize * -.15)

//*******************************/

@implementation NWNoteWriterAcc : NWNoteWriterImage

/*******************************/
- (id)init
{
    self = [super init];
    return self;    
}
/*******************************/
- (void)drawImage
{
    if (NSIntersectsRect(imageBounds,updateRect)) {    
        [self setColor];
//		if (routineCode >= NW_GFL && routineCode <= NW_GS) [DRAWER setMusicFont:pointSize];
//		else
		[DRAWER setMusicFont:pointSize];
        switch(routineCode) {
             case NW_SH3:
                 [DRAWER PSThreeQuarterSharp:x1 + NW_TQSHARP_IN : y1 : pointSize]; break;
             case NW_SH1:
                  [DRAWER PSQuarterSharp:x1 + NW_QSHARP_IN : y1 : pointSize]; break;
             case NW_FL1:
                   [DRAWER PSQuarterFlat:x1 + NW_QFLAT_IN : y1 : pointSize]; break;
             case NW_DSH:
             case NW_GDS:
             case NW_TQDSHARP:
                 [DRAWER placeMusicCharCodeAt:CG_DSHARP : 1 : x1 + NW_DSHARP_IN : y1 : pointSize]; break;
             case NW_SH:
             case NW_GS:
             case NW_TQSHARP:
                 [DRAWER placeMusicCharCodeAt:CG_SHARP : 1 : x1 + NW_SHARP_IN : y1 : pointSize]; break;
             case NW_N:
             case NW_GN:
             case NW_TQNATURAL:
                [DRAWER placeMusicCharCodeAt:CG_NATURAL : 1 : x1 + NW_NAT_FLAT_IN : y1 : pointSize]; break;
             case NW_FL:
             case NW_GFL:
             case NW_TQFLAT:
                 [DRAWER placeMusicCharCodeAt:CG_FLAT : 1 : x1 + NW_NAT_FLAT_IN : y1 : pointSize]; break;
             case NW_DFL:
             case NW_GDF:
             case NW_TQDFLAT:
                 [DRAWER placeMusicCharCodeAt:CG_DFLAT : 1 : x1 + NW_DFLAT_IN : y1 : pointSize]; break;
                 
            default: ;
        }
        [self drawCP];
    }
}
/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
    [self setx1:pos.x];
    [self sety1:pos.y];
}
/*******************************/
- (void)setx1:(float)x1Pos
{
    x1 = x2 = x1Pos;
}
/*******************************/
- (void)sety1:(float)y1Pos
{
    y1 = y2 = y1Pos;
}
/*******************************/
- (void)adjustToStaff
{
    [self sety1:[staffAssoc y1] + (steps * [staffAssoc staffSpace]) + xOffset];
}
/*******************************/
- (void)calcValuesInMove
{
    [self calcOffsets];
}
/*******************************/
- (void)calcOffsets
{
    [score checkInSameMeasure:self];
    beatPos = [score getBeatPosFromX:x1 inMeasure:measureNum];
    [self setStaffAssoc:[score closestStaff:y1]];
    [self countSteps];
}

/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect = NSMakeRect(x1 - pointSize * .5, y1 - pointSize * .4, pointSize , pointSize * .8);
    return theRect;
}
/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
    short xPos = (short)(nWXCoord((int)x1));
    short yPos = (short)([CONVERTER nWYCoord:(int)y1]);
    switch(routineCode) {
        case NW_DSH: writeNWDSharp(xPos, yPos, outStream); break;
        case NW_SH: writeNWSharp(xPos, yPos, outStream); break;
        case NW_N: writeNWNatural(xPos, yPos, outStream); break;
        case NW_FL: writeNWFlat(xPos, yPos, outStream); break;
        case NW_DFL: writeNWDFlat(xPos, yPos, outStream); break;
        case NW_SH3: writeNWThreeQuarterSharp(xPos, yPos, outStream); break;
        case NW_SH1: writeNWQuarterSharp(xPos, yPos, outStream); break;
        case NW_FL1: writeNWQuarterFlat(xPos, yPos, outStream); break;
//        case NW_FL3: writeNWQuarterFlat(xPos, yPos, outStream); break;
    }
}
/*******************************/
- (BOOL)buildQList:(NSMutableString *)stream
{
    [stream appendFormat:@"\"#X\", \"insert\", \"acc\", %d, \";\", \";\"", routineCode - MOVE_DSHARP];
    return YES;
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
    NWNoteWriterAcc *newObj = [[NWNoteWriterAcc allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWNoteWriterAcc\n");
#endif	

}

/*******************************/
@end
