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
extern char guidoString[];
/*******************************/
#define MACC_XOFFSET (pointSize * .2)
#define MACC_YOFFSET (pointSize * .3)
#define MACC_WIDTH (pointSize * .4)
#define MACC_HEIGHT (pointSize * .6)

//static char dSharp[2] = {188, 0};
//static char dFlat[3] = {'b','b', 0};
//static char dFlat[2] = {139, 0};

/*******************************/

@implementation NWMoveableAcc : NWDynamics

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
        [DRAWER setMusicFont:pointSize];
        switch(routineCode) {
            case MOVE_DSHARP:
                 [DRAWER placeMusicCharCodeAt:CG_DSHARP : 1 : x1 + DSHARP_IN : y1 : pointSize]; break;
             case MOVE_SHARP:
                 [DRAWER placeMusicCharCodeAt:CG_SHARP : 1 : x1 + SHARP_IN : y1 : pointSize]; break;
             case MOVE_NATURAL:
                 [DRAWER placeMusicCharCodeAt:CG_NATURAL : 1 : x1 + NAT_FLAT_IN : y1 : pointSize]; break;
             case MOVE_FLAT:
                  [DRAWER placeMusicCharCodeAt:CG_FLAT : 1 : x1 + NAT_FLAT_IN : y1 : pointSize]; break;
             case MOVE_DFLAT:
                 [DRAWER placeMusicCharCodeAt:CG_DFLAT : 1 : x1 + DFLAT_OFFSET : y1 : pointSize]; break;
             case MOVE_TQSHARP:
                 [DRAWER PSThreeQuarterSharp:x1 + TQSHARP_IN : y1 : pointSize]; break;
             case MOVE_QSHARP:
                  [DRAWER PSQuarterSharp:x1 + QSHARP_IN : y1 : pointSize]; break;
             case MOVE_QFLAT:
                  [DRAWER PSQuarterFlat:x1 + QFLAT_IN : y1 : pointSize]; break;
             case MOVE_TQFLAT:
                  [DRAWER PSThreeQuarterFlat:x1 + TQFLAT_IN : y1 : pointSize]; break;
             default: ;
        }
        [self drawCP];
    }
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
        case MOVE_DSHARP: writeNWDSharp(xPos, yPos, outStream); break;
        case MOVE_SHARP: writeNWSharp(xPos, yPos, outStream); break;
        case MOVE_NATURAL: writeNWNatural(xPos, yPos, outStream); break;
        case MOVE_FLAT: writeNWFlat(xPos, yPos, outStream); break;
        case MOVE_DFLAT: writeNWDFlat(xPos, yPos, outStream); break;
        case MOVE_TQSHARP: writeNWThreeQuarterSharp(xPos, yPos, outStream); break;
        case MOVE_QSHARP: writeNWQuarterSharp(xPos, yPos, outStream); break;
        case MOVE_QFLAT: writeNWQuarterFlat(xPos, yPos, outStream); break;
        case MOVE_TQFLAT: writeNWQuarterFlat(xPos, yPos, outStream); break;
    }
}
/*******************************/
- (BOOL)buildQList:(NSMutableString *)stream
{
    [stream appendFormat:@"\"#X\", \"insert\", \"acc\", %d, \";\", \";\"",routineCode - MOVE_DSHARP];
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
    NWMoveableAcc *newObj = [[NWMoveableAcc allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWMoveableAcc\n");
#endif	

}

/*******************************/
@end
