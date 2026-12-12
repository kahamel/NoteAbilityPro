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
#import "NWNoteWriterClef.h"
/*******************************/
#define NW_CLEF_OFFSET 24.0
/*******************************/
/*******************************/

#define CLEF_WIDTH (pointSize * .75)

#define TREBLE_DOWN (pointSize * .15)
#define ALTO_DOWN (pointSize * .355)
#define TENOR_DOWN (pointSize * .38)
#define BASS_DOWN (pointSize * .555)
#define SMALL_SIZE (pointSize * .75)
#define FULL_SIZE (pointSize)
#define ONE_LINE (pointSize * .25)
#define TWO_LINES (pointSize * .5)

/*******************************/


/*******************************/

@implementation NWNoteWriterClef : NWNoteWriterImage

/*******************************/
- (void)drawImage
{
    if (NSIntersectsRect(imageBounds,updateRect)) {    
        [self setColor];
		if (routineCode >= NW_STC) [DRAWER setMusicFont:SMALL_SIZE];
		else [DRAWER setMusicFont:FULL_SIZE];
        switch(routineCode) {
            case NW_TC: 
				[self drawTreble]; break;
			case NW_STC: 
				[self drawTrebleSm]; break;
            case NW_BC: 
				[self drawBass]; break;
			case NW_SBC: 
				[self drawBassSm]; break;
            case NW_ACL: 
 				[self drawAlto]; break;
           case NW_SAC: 
				[self drawAltoSm]; break;
			case NW_TNC: 
				[self drawTenor]; break;
			case NW_STNC: 
				[self drawTenorSm]; break;
        }
        [self drawCP];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawBass
{
    [DRAWER placeMusicCharCodeAt:CG_BASSCLEF : 1 : x1 :y1-TWO_LINES : FULL_SIZE];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawAlto
{
    [DRAWER placeMusicCharCodeAt:CG_ALTOCLEF : 1 : x1 : y1-TWO_LINES : FULL_SIZE];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawTreble
{
    [DRAWER placeMusicCharCodeAt:CG_TREBLECLEF : 1 : x1 : y1-TWO_LINES : FULL_SIZE];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawTenor
{
    [DRAWER placeMusicCharCodeAt:CG_ALTOCLEF : 1 : x1 : y1 - ONE_LINE : FULL_SIZE];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawBassSm
{
    [DRAWER placeMusicCharCodeAt:CG_BASSCLEF : 1 : x1 : (y1 + ONE_LINE) - BASS_DOWN : SMALL_SIZE];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawAltoSm
{
    [DRAWER placeMusicCharCodeAt:CG_ALTOCLEF : 1 : x1 : y1 - ALTO_DOWN : SMALL_SIZE];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawTrebleSm
{
    [DRAWER placeMusicCharCodeAt:CG_TREBLECLEF : 1 : x1 : (y1 - ONE_LINE) - TREBLE_DOWN : SMALL_SIZE];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawTenorSm
{
    [DRAWER placeMusicCharCodeAt:CG_ALTOCLEF : 1 : x1 : (y1 + ONE_LINE) - TENOR_DOWN : SMALL_SIZE];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (NSRect)getControlRect1
{
    NSRect theRect = NSMakeRect(x1 - CP_WIDTH, y1 - CP_HEIGHT, CP_WIDTH * 2.0, CP_HEIGHT * 2.0);
    return theRect;
}
/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
    x1 = x2 = pos.x;
    y1 = y2 = pos.y;
}
/*******************************/
- (void)calcValuesInMove
{
    [self calcOffsets];
}
/*******************************/
- (void)calcOffsets
{
    MSpine *spine = [score spineFromMeasure:measureNum];
    [score checkInSameMeasure:self];
    [self setStaffAssoc:[score closestStaff:y1]];
//    xOffset = x1 - ([spine getBeatPos:beatPos] + [staffAssoc x1]);
    xOffset = x1 - ([spine getBeatPos:beatPos]);
    [self countSteps];
}
/*******************************/
- (void)adjustToSpine
{
    MSpine *spine = [score spineFromMeasure:measureNum];
///    [self setx1:[spine getBeatPos:beatPos] + [staffAssoc x1] + xOffset];
    [self setx1:[spine getBeatPos:beatPos] + xOffset];
    [self getExtendedEraseRect];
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
    [self sety1:[staffAssoc y1] + (steps * [staffAssoc staffSpace])];
    [self getExtendedEraseRect];
}
/*******************************/   /* USE A SWTICH */
- (NSRect)getEraseRect
{
    NSRect theRect = NSMakeRect(x1-(pointSize),y1-(pointSize), pointSize*2.0, pointSize*2.0);
    return theRect;
}
/*******************************/
#define STR_LINE ((short)([staffAssoc pointSize] / 6))
#define STR_TWOLINE ((short)([staffAssoc pointSize] / 3))
- (void)writeNWImage:(NSMutableData *)outStream
{
    short xPos = (short)(nWGrid(nWXCoord((int)x1 - CLEF_WIDTH)));
    short yPos = (short)(nWGrid([CONVERTER nWYCoord:
        (int)y1]));
    switch (routineCode) {
        case NW_TC: writeNWTClef(xPos, yPos, outStream); break;
        case NW_BC: writeNWBClef(xPos, yPos, outStream); break;
        case NW_AC: writeNWAClef(xPos, yPos, outStream); break;
        case NW_TNC: writeNWTNClef(xPos, yPos, outStream); break;
        case NW_STC: writeNWSTClef(xPos, yPos, outStream); break;
        case NW_SBC: writeNWSBClef(xPos, yPos, outStream); break;
        case NW_SAC: writeNWSAClef(xPos, yPos, outStream); break;
        case NW_STNC: writeNWSTNClef(xPos, yPos, outStream); break;
    }
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWNoteWriterClef *newObj = [[NWNoteWriterClef allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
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
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWNoteWriterClef\n");
#endif	

}
/*******************************/
@end
