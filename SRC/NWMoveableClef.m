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
/*******************************/
/*******************************/
#define NW_CLEF_OFFSET 24.0
#define NUMBER_SIZE (pointSize / 2.4)
#define NUMBER_OFFSET_X (pointSize * .13)
#define NUMBER_OFFSET_Y (pointSize * .56)
#define BASS_NUMBER_OFFSET_X (pointSize * .10)
#define BASS_NUMBER_OFFSET_Y (pointSize * .4)
#define BASS_NUMBER_OFFSET2_Y (pointSize * 0.90)
#define S_NUMBER_OFFSET_Y (pointSize * 1.025)
#define S_NUMBER_OFFSET_X (pointSize * .18)

#define MED_CLEF_WIDTH (pointSize * .35)
#define S_NUMBER_SIZE (pointSize / 2.4)
#define HCLEF_WIDTH (pointSize * .5)
#define CLEF_WIDTH (pointSize * .75)
#define CLEF_HALFWIDTH (pointSize * .5)
#define CLEF_HEIGHT (pointSize * .75)
#define CLEF_XOFFSET (pointSize * .375)
#define CLEF_YOFFSET (pointSize * .5)
#define TREBLE_DOWN (pointSize * .15)
#define ALTO_DOWN (pointSize * .375)
#define BASS_DOWN (pointSize * .575)
#define ONE_LINE ([staffAssoc pointSize] *.25)
#define TWO_LINES ([staffAssoc pointSize] *.5)
/*******************************/
#define PERC_DISTANCE (pointSize / 6)
#define PERC_OFFSET (pointSize / 4)
#define PERC_WIDTH (pointSize / 12)
#define PERC_START (pointSize * .25)
#define PERC_HEIGHT (pointSize * .5)
#define PERC_START2 (pointSize * .125)
#define PERC_HEIGHT2 (pointSize * .5)
#define PERC_START3 (pointSize * .375)
#define PERC_HEIGHT3 (pointSize * .75)
#define PERC_START4 (pointSize * .375)
#define PERC_HEIGHT4 (pointSize * .5)
#define PERC_START6 (pointSize * .375)
#define PERC_HEIGHT6 (pointSize * 1.0)

#define S_NUMBER_OFFSET2_X (pointSize * .09)
#define BASS_NUMBER_OFFSET2_X (pointSize * .03)
#define PERC2_LWIDTH .75
#define PERC2_SCALE 2.0
#define PERC2_WIDTH .125
#define PERC2_START .125
#define PERC2_HEIGHT .75

/*******************************/

@implementation NWMoveableClef : NWClef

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
        [DRAWER setMusicFont:pointSize * .75];
        switch(routineCode) {
            case MOVETREBLECLEF: [self drawTreble]; break;
            case MOVEBASSCLEF: [self drawBass]; break;
            case MOVEALTOCLEF: [self drawAlto]; break;
            case MOVETENORCLEF: [self drawTenor]; break;
            case MOVESOPRANOCLEF: [self drawSoprano]; break;
            case MOVETTREBLECLEF: [self drawTenTreble]; break;
            case MOVEBASSOCTCLEF: [self drawBassOct]; break;
            case MOVEPERCCLEF: [self drawPerc]; break;
            case MOVETREBLEDOUBLECLEF: [self drawDoubleTreble]; break;
            case MOVEBASSDOUBLECLEF: [self drawDoubleBass]; break;
            case MOVEFRENCHCLEF: [self drawFrench]; break;
            case MOVECBARITONECLEF: [self drawCBaritone]; break;
            case MOVECALTOCLEF: [self drawCAlto]; break;
            case MOVECSOPRANOCLEF: [self drawCSoprano]; break;
            case MOVEBARITONECLEF: [self drawBaritone]; break;
            case MOVEBASSOCLEF: [self drawBasso]; break;
            case MOVEPERC2CLEF: [self drawPerc2]; break;
            case MOVEBASSOCTUPCLEF: [self drawBassOctUp]; break;
            case MOVEMEDC1CLEF: [self drawMedCClef1]; break;
            case MOVEMEDC2CLEF: [self drawMedCClef2]; break;
            case MOVEMEDF1CLEF: [self drawMedFClef1]; break;
            case MOVEMEDF2CLEF: [self drawMedFClef2]; break;
            case MOVELACHCLEF: [DRAWER PSLachenClef:x1 - CLEF_WIDTH :y1 - TWO_LINES :[staffAssoc pointSize] * .75]; break;
            case MOVESTRINGCLEF: [DRAWER PSStringClef:x1 - CLEF_WIDTH :y1 - TWO_LINES :[staffAssoc pointSize]]; break;
            case MOVETABCLEF: [DRAWER PSTabClef:x1 - CLEF_WIDTH :y1 - TWO_LINES :[staffAssoc pointSize]]; break;
            case MOVENTREBLECLEF: [self drawSmallTreble]; break;
            case MOVENBASSCLEF: [self drawSmallBass]; break;
            case MOVENALTOCLEF: [self drawSmallAlto]; break;
}
        [self drawCP];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawMedCClef1
{
    float pSize = [staffAssoc pointSize];
    [DRAWER PSMedCClef:x1 - MED_CLEF_WIDTH : y1 : pSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawMedCClef2
{
    float pSize = [staffAssoc pointSize];
    [DRAWER PSMedCClef:x1 - MED_CLEF_WIDTH : y1 + [staffAssoc pointSize] * .25 : pSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawMedFClef1
{
    float pSize = [staffAssoc pointSize];
    [DRAWER PSMedFClef:x1 - MED_CLEF_WIDTH : y1 : pSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawMedFClef2
{
    float pSize = [staffAssoc pointSize];
    [DRAWER PSMedFClef:x1 - MED_CLEF_WIDTH : y1 + [staffAssoc pointSize] * .25 : pSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawPerc2
{
    float pSize = [staffAssoc pointSize];
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:PERC2_LWIDTH];
    [path moveToPoint:NSMakePoint(x1 - HCLEF_WIDTH,y1 - TWO_LINES + (pSize * PERC2_START))];
    [path relativeLineToPoint:NSMakePoint(pSize * PERC2_WIDTH, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * PERC2_HEIGHT)];
    [path relativeLineToPoint:NSMakePoint(pSize * -PERC2_WIDTH, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * -PERC2_HEIGHT)];
    [path closePath];
    [path stroke];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawBasso
{
    [DRAWER placeMusicCharCodeAt:CG_BASSCLEF : 1 : x1 - CLEF_WIDTH : (y1 + TWO_LINES) - BASS_DOWN : pointSize * .75];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawBaritone
{
    [DRAWER placeMusicCharCodeAt:CG_BASSCLEF : 1 : x1 - CLEF_WIDTH : y1 - BASS_DOWN : pointSize * .75];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawCSoprano
{
    [DRAWER placeMusicCharCodeAt:CG_ALTOCLEF : 1 : x1 - CLEF_WIDTH : (y1 - TWO_LINES) - ALTO_DOWN : pointSize * .75];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawCAlto
{
    [DRAWER placeMusicCharCodeAt:CG_ALTOCLEF : 1 : x1 - CLEF_WIDTH : (y1 - ONE_LINE) - ALTO_DOWN : pointSize * .75];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawCBaritone
{
    [DRAWER placeMusicCharCodeAt:CG_ALTOCLEF : 1 : x1 - CLEF_WIDTH : y1 + TWO_LINES - ALTO_DOWN : pointSize * .75];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawFrench
{
    [DRAWER placeMusicCharCodeAt:CG_TREBLECLEF : 1 : x1 - CLEF_WIDTH : (y1 - TWO_LINES) - TREBLE_DOWN : pointSize * .75];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawDoubleBass
{
    [DRAWER placeMusicCharCodeAt:CG_BASSCLEF : 1 : x1 - CLEF_WIDTH : y1 + ONE_LINE - BASS_DOWN : pointSize * .75];
    [DRAWER placeCharAt:"15" : x1 - CLEF_WIDTH + BASS_NUMBER_OFFSET2_X : (y1 - ONE_LINE)
                - BASS_NUMBER_OFFSET_Y : [NSFont fontWithName:@"Times-Italic" size:S_NUMBER_SIZE]];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawBass
{
    [DRAWER placeMusicCharCodeAt:CG_BASSCLEF : 1 : x1 - CLEF_WIDTH : y1 + ONE_LINE - BASS_DOWN : pointSize * .75];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawBassOct
{
    [DRAWER placeMusicCharCodeAt:CG_BASSCLEF : 1 : x1 - CLEF_WIDTH : y1 + ONE_LINE - BASS_DOWN : pointSize * .75];
    [DRAWER placeCharAt:"8" : x1 - CLEF_WIDTH + BASS_NUMBER_OFFSET_X : (y1 - ONE_LINE)
                - BASS_NUMBER_OFFSET_Y : [NSFont fontWithName:@"Times-Italic" size:S_NUMBER_SIZE]];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawBassOctUp
{
    [DRAWER placeMusicCharCodeAt:CG_BASSCLEF : 1 : x1 - CLEF_WIDTH : y1 + ONE_LINE - BASS_DOWN : pointSize * .75];
   [DRAWER placeCharAt:"8" : x1 - CLEF_WIDTH + BASS_NUMBER_OFFSET_X : (y1 - ONE_LINE)
                + BASS_NUMBER_OFFSET2_Y : [NSFont fontWithName:@"Times-Italic" size:S_NUMBER_SIZE]];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawPerc
{
    float height,start;
    switch([staffAssoc routineCode]) {
        case ONE_LINE_STAFF: height = PERC_HEIGHT;
            start = PERC_START;
            break;
        case TWO_LINE_STAFF: height = PERC_HEIGHT2;
            start = PERC_START2;
            break;
        case SIX_LINE_STAFF: height = PERC_HEIGHT6;
            start = PERC_START6;
            break;
        case FOUR_LINE_STAFF: height = PERC_HEIGHT4;
            start = PERC_START4;
            break;
        default: height = PERC_HEIGHT3;
            start = PERC_START3;
            break;
    }
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:PERC_WIDTH];
    [path moveToPoint:NSMakePoint(x1 - CLEF_WIDTH + PERC_OFFSET,y1 - start)];
    [path relativeLineToPoint:NSMakePoint(0.0, height)];
    [path relativeMoveToPoint:NSMakePoint(PERC_DISTANCE, -height)];
    [path relativeLineToPoint:NSMakePoint(0.0, height)];
    [path stroke];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawAlto
{
    [DRAWER placeMusicCharCodeAt:CG_ALTOCLEF : 1 : x1 - CLEF_WIDTH : y1 - ALTO_DOWN : pointSize * .75];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawTreble
{
    [DRAWER placeMusicCharCodeAt:CG_TREBLECLEF : 1 : x1 - CLEF_WIDTH : (y1 - ONE_LINE) - TREBLE_DOWN : pointSize * .75];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawTenor
{
    [DRAWER placeMusicCharCodeAt:CG_ALTOCLEF : 1 : x1 - CLEF_WIDTH :y1 + ONE_LINE - ALTO_DOWN : pointSize * .75];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawSoprano
{
    [DRAWER placeMusicCharCodeAt:CG_TREBLECLEF : 1 : x1 - CLEF_WIDTH : (y1 - ONE_LINE) - TREBLE_DOWN : pointSize * .75];
    [DRAWER placeCharAt:"8" : x1 - CLEF_WIDTH + S_NUMBER_OFFSET_X : (y1 - ONE_LINE)
                - TREBLE_DOWN + S_NUMBER_OFFSET_Y : [NSFont fontWithName:@"Times-Italic" size:S_NUMBER_SIZE]];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawDoubleTreble
{
    [DRAWER placeMusicCharCodeAt:CG_TREBLECLEF : 1 : x1 - CLEF_WIDTH : (y1 - ONE_LINE) - TREBLE_DOWN : pointSize * .75];
     [DRAWER placeCharAt:"15" : x1 - CLEF_WIDTH + S_NUMBER_OFFSET2_X : (y1 - ONE_LINE)
                - TREBLE_DOWN + S_NUMBER_OFFSET_Y : [NSFont fontWithName:@"Times-Italic" size:S_NUMBER_SIZE]];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawTenTreble
{
    [DRAWER placeMusicCharCodeAt:CG_TREBLECLEF : 1 : x1 - CLEF_WIDTH :(y1 - ONE_LINE) - TREBLE_DOWN : pointSize * .75];
    [DRAWER placeCharAt:"8" : x1 - CLEF_WIDTH + NUMBER_OFFSET_X : ((y1 - ONE_LINE) - TREBLE_DOWN)
                - NUMBER_OFFSET_Y : [NSFont fontWithName:@"Times-Italic" size:S_NUMBER_SIZE]];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (NSRect)getControlRect1
{
    NSRect theRect = NSMakeRect((x1 - CLEF_WIDTH) - CP_WIDTH, y1 - CP_HEIGHT, CP_WIDTH * 2.0, CP_HEIGHT * 2.0);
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
    xOffset = x1 - ([spine getBeatPos:beatPos] + [staffAssoc x1]);
    [self countSteps];
}
/*******************************/
- (void)adjustToSpine
{
    MSpine *spine = [score spineFromMeasure:measureNum];
    [self setx1:[spine getBeatPos:beatPos] + [staffAssoc x1] + xOffset];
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
        case MOVETREBLECLEF: writeNWSTClef(xPos, yPos, outStream); break;
        case MOVEBASSCLEF: writeNWSBClef(xPos, yPos, outStream); break;
        case MOVEALTOCLEF: writeNWSAClef(xPos, yPos, outStream); break;
        case MOVETENORCLEF: writeNWSTNClef(xPos, yPos, outStream); break;
        case MOVESOPRANOCLEF: writeNWSTClef(xPos, yPos, outStream); break;
        case MOVETTREBLECLEF: writeNWSTClef(xPos, yPos, outStream); break;
        case MOVEBASSOCTCLEF: writeNWSBClef(xPos, yPos, outStream); break;
        case MOVETREBLEDOUBLECLEF: writeNWSTClef(xPos, yPos, outStream); break;
        case MOVEBASSDOUBLECLEF: writeNWSBClef(xPos, yPos, outStream); break;
        case MOVEFRENCHCLEF: writeNWSTClef(xPos, yPos + STR_LINE, outStream); break;
        case MOVECBARITONECLEF: writeNWSTNClef(xPos, yPos - STR_LINE, outStream); break;
        case MOVECALTOCLEF: writeNWSAClef(xPos, yPos + STR_LINE, outStream); break;
        case MOVECSOPRANOCLEF: writeNWSAClef(xPos, yPos + STR_TWOLINE, outStream); break;
        case MOVEBARITONECLEF: writeNWSBClef(xPos, yPos + STR_LINE, outStream); break;
        case MOVEBASSOCLEF: writeNWSBClef(xPos, yPos - STR_TWOLINE, outStream); break;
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
    NWMoveableClef *newObj = [[NWMoveableClef allocWithZone:zone] init];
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
- (void)drawSmallAlto
{
    [DRAWER placeMusicCharCodeAt:CG_ALTOCLEF : 1 : x1 - CLEF_WIDTH : y1 - ALTO_DOWN : pointSize * .75];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawSmallTreble
{
    [DRAWER placeMusicCharCodeAt:CG_TREBLECLEF : 1 : x1 - CLEF_WIDTH : (y1 - ONE_LINE) - TREBLE_DOWN : pointSize * .75];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawSmallBass
{
    [DRAWER placeMusicCharCodeAt:CG_BASSCLEF : 1 : x1 - CLEF_WIDTH : y1 + ONE_LINE - BASS_DOWN : pointSize * .75];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWMoveableClef\n");
#endif	

}
/*******************************/
@end
