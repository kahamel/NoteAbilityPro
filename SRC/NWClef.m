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
extern char guidoString[];
/*******************************/
#define NW_CLEF_OFFSET 24.0
/*******************************/
/*******************************/
#define NUMBER_SIZE (pointSize / 2)
#define NUMBER_OFFSET_X (pointSize * .2)
#define NUMBER_OFFSET_Y (pointSize * .7)
#define BASS_NUMBER_OFFSET_Y (pointSize * .4)
#define BASS_NUMBER_OFFSET2_Y (pointSize * 1.2)
#define BASS_NUMBER_OFFSET_X (pointSize * .15)
#define BASS_NUMBER_OFFSET2_X (pointSize * .02)
#define S_NUMBER_SIZE (pointSize / 2)
#define S_NUMBER_OFFSET_X (pointSize * .23)
#define S_NUMBER_OFFSET2_X (pointSize * .12)
#define S_NUMBER_OFFSET_Y (pointSize * 1.35)
/*******************************/
#define PERC_DISTANCE (pointSize / 6)
#define PERC_OFFSET (pointSize / 4)
#define PERC_WIDTH (pointSize / 12)
#define PERC_START (pointSize * .25)
#define PERC_HEIGHT (pointSize * .5)
#define PERC_START2 (pointSize * .375)
#define PERC_HEIGHT2 (pointSize * .5)
#define PERC_START3 (pointSize * .125)
#define PERC_HEIGHT3 (pointSize * .75)
#define PERC_START4 (pointSize * .125)
#define PERC_HEIGHT4 (pointSize * .5)
#define PERC_START6 (pointSize * .125)
#define PERC_HEIGHT6 (pointSize * 1.0)
#define PERC2_LWIDTH 2.0
#define PERC2_SCALE 2.5
#define PERC2_WIDTH .125
#define PERC2_START .125
#define PERC2_HEIGHT .75

/*******************************/
/*******************************/

@implementation NWClef : NWImage

/*******************************/
- (void)drawImage
{
    if (NSIntersectsRect(imageBounds,updateRect)) {    
        [DRAWER setMusicFont:pointSize];
        [self setColor];
        switch(routineCode) {
            case TREBLECLEF: [self drawTreble]; break;
            case BASSCLEF: [self drawBass]; break;
            case ALTOCLEF: [self drawAlto]; break;
            case TENORCLEF: [self drawTenor]; break;
            case SOPRANOCLEF: [self drawSoprano]; break;
            case TTREBLECLEF: [self drawTenTreble]; break;
            case BASSOCTCLEF: [self drawBassOct]; break;
            case PERCCLEF: [self drawPerc]; break;
            case TREBLEDOUBLECLEF: [self drawDoubleTreble]; break;
            case BASSDOUBLECLEF: [self drawDoubleBass]; break;
            case FRENCHCLEF: [self drawFrench]; break;
            case CBARITONECLEF: [self drawCBaritone]; break;
            case CALTOCLEF: [self drawCAlto]; break;
            case CSOPRANOCLEF: [self drawCSoprano]; break;
            case BARITONECLEF: [self drawBaritone]; break;
            case BASSOCLEF: [self drawBasso]; break;
            case PERC2CLEF: [self drawPerc2]; break;
            case BASSOCTUPCLEF: [self drawBassOctUp]; break;
            case MEDC1CLEF: [self drawMedCClef1]; break;
            case MEDC2CLEF: [self drawMedCClef2]; break;
            case MEDF1CLEF: [self drawMedFClef1]; break;
            case MEDF2CLEF: [self drawMedFClef2]; break;
            case LACHCLEF: [DRAWER PSLachenClef:x1 :y1 :[staffAssoc pointSize]]; break;
            case STRINGCLEF: [DRAWER PSStringClef:x1 :y1 :[staffAssoc pointSize]]; break;
            case TABCLEF: [DRAWER PSTabClef:x1 :y1 :[staffAssoc pointSize]]; break;
            case NTREBLECLEF: [self drawSmallTreble]; break;
            case NBASSCLEF: [self drawSmallBass]; break;
            case NALTOCLEF: [self drawSmallAlto]; break;

       }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawMedCClef1
{
    float pSize = [staffAssoc pointSize];
    [DRAWER PSMedCClef:x1 + [staffAssoc pointSize] * .36 :y1 + [staffAssoc pointSize] * .5 :pSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawMedCClef2
{
    float pSize = [staffAssoc pointSize];
    [DRAWER PSMedCClef:x1 + [staffAssoc pointSize] * .36 :y1 + [staffAssoc pointSize] * .75 :pSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawMedFClef1
{
    float pSize = [staffAssoc pointSize];
    [DRAWER PSMedFClef:x1 + [staffAssoc pointSize] * .36 :y1 + [staffAssoc pointSize] * .5 :pSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawMedFClef2
{
    float pSize = [staffAssoc pointSize];
    [DRAWER PSMedFClef:x1 + [staffAssoc pointSize] * .36 :y1 + [staffAssoc pointSize] * .75 :pSize];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)drawPerc2
{
    float pSize = [staffAssoc pointSize];
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:PERC2_LWIDTH];
    [path moveToPoint:NSMakePoint(x1 + PERC_OFFSET,y1 + (pSize * PERC2_START))];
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
    [DRAWER placeMusicCharCodeAt:CG_BASSCLEF :1 :x1 :y1 + ([staffAssoc pointSize]/ 4) :[staffAssoc pointSize]];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawBaritone
{
    [DRAWER placeMusicCharCodeAt:CG_BASSCLEF :1 :x1 :y1 - ([staffAssoc pointSize]/ 4) :[staffAssoc pointSize]];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawCSoprano
{
    [DRAWER placeMusicCharCodeAt:CG_ALTOCLEF :1 :x1 :y1 - ([staffAssoc pointSize]/ 2) :[staffAssoc pointSize]];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawCAlto
{
    [DRAWER placeMusicCharCodeAt:CG_ALTOCLEF :1 :x1 :y1 -([staffAssoc pointSize]/ 4) :[staffAssoc pointSize]];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawCBaritone
{
    [DRAWER placeMusicCharCodeAt:CG_ALTOCLEF :1 :x1 :y1 +([staffAssoc pointSize]/ 2) :[staffAssoc pointSize]];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawFrench
{
    [DRAWER placeMusicCharCodeAt:CG_TREBLECLEF :1 :x1 :y1- ([staffAssoc pointSize] / 4) :[staffAssoc pointSize]];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawBassOct
{
    [DRAWER placeMusicCharCodeAt:CG_BASSCLEF :1 :x1 :y1 :[staffAssoc pointSize]];
     [DRAWER placeCharAt:"8" :x1 + BASS_NUMBER_OFFSET_X :y1 - BASS_NUMBER_OFFSET_Y :[NSFont fontWithName:@"Times-Italic" size:NUMBER_SIZE]];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawBassOctUp
{
    [DRAWER placeMusicCharCodeAt:CG_BASSCLEF :1 :x1 :y1 :[staffAssoc pointSize]];
     [DRAWER placeCharAt:"8" :x1 + BASS_NUMBER_OFFSET_X :y1 + BASS_NUMBER_OFFSET2_Y :[NSFont fontWithName:@"Times-Italic" size:S_NUMBER_SIZE]];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawDoubleBass
{
    [DRAWER placeMusicCharCodeAt:CG_BASSCLEF :1 :x1 :y1 :[staffAssoc pointSize]];
    [DRAWER placeCharAt:"15" :x1 + BASS_NUMBER_OFFSET2_X :y1 - BASS_NUMBER_OFFSET_Y :[NSFont fontWithName:@"Times-Italic" size:NUMBER_SIZE]];

}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawPerc
{
    float height,start;
#ifdef _OSX_
    NSBezierPath *path;
#endif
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
    path = [NSBezierPath bezierPath];
    [path setLineWidth:PERC_WIDTH];
    [path moveToPoint:NSMakePoint(x1 + PERC_OFFSET,y1 + start)];
    [path relativeLineToPoint:NSMakePoint(0.0, height)];
    [path relativeMoveToPoint:NSMakePoint(PERC_DISTANCE, -height)];
    [path relativeLineToPoint:NSMakePoint(0.0, height)];
    [path stroke];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawBass
{
    [DRAWER placeMusicCharCodeAt:CG_BASSCLEF :1 :x1 :y1 :[staffAssoc pointSize]];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawAlto
{
    [DRAWER placeMusicCharCodeAt:CG_ALTOCLEF :1 :x1 :y1 :[staffAssoc pointSize]];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawTreble
{
    [DRAWER placeMusicCharCodeAt:CG_TREBLECLEF :1 :x1 :y1 :[staffAssoc pointSize]];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawTenor
{
    float pSize = [staffAssoc pointSize];
    [DRAWER placeMusicCharCodeAt:CG_ALTOCLEF :1 :x1 :y1 + (pSize/ 4) :pSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawSoprano
{
    [DRAWER placeMusicCharCodeAt:CG_TREBLECLEF  :1 :x1 :y1 :[staffAssoc pointSize]];
    [DRAWER placeCharAt:"8" :x1 + S_NUMBER_OFFSET_X :y1 + S_NUMBER_OFFSET_Y :[NSFont fontWithName:@"Times-Italic" size:S_NUMBER_SIZE]];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawDoubleTreble
{
    [DRAWER placeMusicCharCodeAt:CG_TREBLECLEF  :1 :x1 :y1 :[staffAssoc pointSize]];
    [DRAWER placeCharAt:"15" :x1 + S_NUMBER_OFFSET2_X :y1 + S_NUMBER_OFFSET_Y :[NSFont fontWithName:@"Times-Italic" size:S_NUMBER_SIZE]];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawTenTreble
{
    [DRAWER placeMusicCharCodeAt:CG_TREBLECLEF :1 :x1 :y1 :[staffAssoc pointSize]];
    [DRAWER placeCharAt:"8" :x1 + NUMBER_OFFSET_X :y1 - NUMBER_OFFSET_Y :[NSFont fontWithName:@"Times-Italic" size:NUMBER_SIZE]];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)setx1:(float)x1Pos
{
    x1 = x2 = x1Pos;
    [self getExtendedEraseRect];
}
/*******************************/
- (void)sety1:(float)y1Pos
{
    y1 = y2 = y1Pos;
    [self getExtendedEraseRect];
}
/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
    short xPos = (short)(nWGrid(nWXCoord((int)x1)));
    short yPos = (short)(nWGrid([CONVERTER nWYCoord:(int)(y1 + NW_CLEF_OFFSET)]));
    switch (routineCode) {
        case TREBLECLEF: writeNWTClef(xPos, yPos, outStream); break;
        case BASSCLEF: writeNWBClef(xPos, yPos, outStream); break;
        case ALTOCLEF: writeNWAClef(xPos, yPos, outStream); break;
        case TENORCLEF: writeNWTNClef(xPos, yPos, outStream); break;
        case SOPRANOCLEF: writeNWTClef(xPos, yPos, outStream); break;
        case TTREBLECLEF: writeNWTClef(xPos, yPos, outStream); break;
    }
}
/*******************************/
- (void)buildGuido:(NSMutableString *)stream;
{
    guidoString[0] = 0;
    switch (routineCode) {
        case TREBLECLEF: sprintf((char *)guidoString,"\\clef<\"g2\">\n");break;
        case BASSCLEF: sprintf((char *)guidoString,"\\clef<\"f4\">\n"); break;
        case ALTOCLEF: sprintf((char *)guidoString,"\\clef<\"c3\">\n"); break;
        case TENORCLEF: sprintf((char *)guidoString,"\\clef<\"c4\">\n"); break;
        case SOPRANOCLEF: sprintf((char *)guidoString,"\\clef<\"g2+8\">\n"); break;
        case TTREBLECLEF: sprintf((char *)guidoString,"\\clef<\"gg2\">\n"); break;
        case BASSOCTCLEF: sprintf((char *)guidoString,"\\clef<\"f4-8\">\n"); break;
        case PERCCLEF: sprintf((char *)guidoString,"\\clef<\"perc\">\n"); break;
        case TREBLEDOUBLECLEF: sprintf((char *)guidoString,"\\clef<\"g2+15\">\n"); break;
        case BASSDOUBLECLEF: sprintf((char *)guidoString,"\\clef<\"f4-15\">\n"); break;
        case FRENCHCLEF: sprintf((char *)guidoString,"\\clef<\"g1\">\n"); break;
        case CBARITONECLEF: sprintf((char *)guidoString,"\\clef<\"c5\">\n"); break;
        case CALTOCLEF: sprintf((char *)guidoString,"\\clef<\"c2\">\n"); break;
        case CSOPRANOCLEF: sprintf((char *)guidoString,"\\clef<\"c1\">\n"); break;
        case BARITONECLEF: sprintf((char *)guidoString,"\\clef<\"f5\">\n"); break;
        case BASSOCLEF: sprintf((char *)guidoString,"\\clef<\"f3\">\n"); break;
        case PERC2CLEF: sprintf((char *)guidoString,"\\clef<\"perc2\">\n"); break;
		case BASSOCTUPCLEF:sprintf((char *)guidoString,"\\clef<\"f4+8\">\n"); break;
        default: sprintf((char *)guidoString,"\\clef<\"g2\">\n");break;
    }
    [stream appendFormat:@"%s", (char *)guidoString];
}
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect = NSMakeRect(x1-(pointSize),y1-(pointSize), pointSize*2.0, pointSize*3.0);
    return theRect;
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
    NWClef *newObj = [[NWClef allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}

/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawSmallBass
{
    [DRAWER setMusicFont:pointSize * .667];
    [DRAWER placeMusicCharCodeAt:CG_BASSCLEF :1 :x1 :y1 + [staffAssoc pointSize] * .25 :[staffAssoc pointSize] * .667];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawSmallAlto
{
    [DRAWER setMusicFont:pointSize * .667];
    [DRAWER placeMusicCharCodeAt:CG_ALTOCLEF :1 :x1 :y1 + [staffAssoc pointSize] * .167 :[staffAssoc pointSize] * .667];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawSmallTreble
{
    [DRAWER setMusicFont:pointSize * .667];
    [DRAWER placeMusicCharCodeAt:CG_TREBLECLEF :1 :x1 :y1 + [staffAssoc pointSize] * .125 :[staffAssoc pointSize] * .667];
}
/*---------------------------------------*/
/*---------------------------------------*/

/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWClef\n");
#endif	

}
/*******************************/
/*******************************/
@end
