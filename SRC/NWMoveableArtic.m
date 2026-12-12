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
#import "moveArticDefs.h"
#import "fontEnums.h"

extern char guidoString[];
/*******************************/
/*******************************/

@implementation NWMoveableArtic : NWImage

//static CGGlyph tempGlyph[7] = {0,0,0,0,0,0,0};
//#define MAES_dotTenuto 29
//#define MAES_dotAcc 175
//#define MAES_tenDot 200
//#define MAES_accentDot 201
//enum {MAES_tenAcc=102,MAES_accTen};

#define MAES_BELOW (pointSize * -.1)

/*******************************/
- (id)init
{
    self = [super init];
    if (self)xOffset = 0.0;	/* used as a y offset in this object */
    return self;
}
/*******************************/
- (void)drawImage
{
    if (NSIntersectsRect(imageBounds,updateRect)) {    
        [self setColor];
        [DRAWER setMusicFont:pointSize];
        switch(routineCode) {
            case MOVEART_ACCENT: [self drawAccent]; break;
            case MOVEART_DOT: [self drawDot]; break;
            case MOVEART_TENUTO: [self drawTenuto]; break;
            case MOVEART_HAT: [self drawHat]; break;
            case MOVEART_HATR: [self drawHatR]; break;
            case MOVEART_SPIKE: [self drawSpike]; break;
            case MOVEART_SPIKER: [self drawSpikeR]; break;
            case MOVEART_TENUTODOT: [self drawTenutoDot]; break;
            case MOVEART_DOTTENUTO: [self drawDotTenuto]; break;
            case MOVEART_ACCENTDOT: [self drawAccentDot]; break;
            case MOVEART_DOTACCENT: [self drawDotAccent]; break;
            case MOVEART_ACCENTTENUTO: [self drawAccentTenuto]; break;
            case MOVEART_TENUTOACCENT: [self drawTenutoAccent]; break;
            case MOVEART_HNCLOSED: [self drawHnClosed]; break;
            case MOVEART_HNOPEN: [self drawHnOpen]; break;
        }
        [self drawCP];
    }
}
- (void)drawAccent
{
    [DRAWER placeMusicCharCodeAt:CG_ACCENT : 1 : x1 + MACC_XOFF : y1 + MACC_YOFF + xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawSpike
{
    [DRAWER PSspikeAbove:x1 : y1 + xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawSpikeR
{
    [DRAWER PSspikeBelow:x1 : y1 + xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawDot
{
    [DRAWER placeMusicCharCodeAt:CG_DOT : 1 : x1 + MDOT_XOFF : y1 + MDOT_YOFF + xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawTenuto
{
    [DRAWER placeMusicCharCodeAt:CG_TENUTO : 1 : x1 + MTENUTO_XOFF : y1 + MTENUTO_YOFF + xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawHat
{
    [DRAWER placeMusicCharCodeAt:CG_HATA : 1 : x1 + MHAT_XOFF : y1 + MHAT_YOFF + xOffset : pointSize];
 }
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawHatR
{
    [DRAWER placeMusicCharCodeAt:CG_HATB : 1 : x1 + MHAT_XOFF : y1 + MHAT_YOFF + xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawTenutoDot
{
    int wFont = [DRAWER musicFont];
    if (wFont == MAESTRO_FONT || wFont == MAESTROWIDE_FONT || wFont == PETRUCCI_FONT || wFont == ENGRAVER_FONT || wFont == BROADWAY_FONT) {
        [DRAWER placeMusicCharCodeAt:CG_TENUTODOT : 1 : x1 + MTENUTOD_XOFF :y1 + MTENUTOD_YOFF + xOffset : pointSize];
    }
    else {
        [DRAWER placeMusicCharCodeAt:CG_DOT : 1 : x1 + MDOT_XOFF : y1 + MDOT_YOFF + xOffset : pointSize];
        [DRAWER placeMusicCharCodeAt:CG_TENUTO : 1 : x1 - MDOT_XOFF + MTENUTOD_XOFF : y1 - MDOT_YOFF + MTENUTOD_YOFF +
                            xOffset : pointSize];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawDotTenuto
{
    int wFont = [DRAWER musicFont];
    if (wFont == MAESTRO_FONT || wFont == MAESTROWIDE_FONT || wFont == PETRUCCI_FONT || wFont == ENGRAVER_FONT || wFont == BROADWAY_FONT) {
        [DRAWER placeMusicCharCodeAt:CG_DOTTENUTO : 1 : x1 + MTENUTOD_XOFF :y1 + MTENUTOD_YOFF2 + xOffset : pointSize];
    }
    else {
        [DRAWER placeMusicCharCodeAt:CG_DOT : 1 : x1 + MDOT_XOFF : y1 + MDOT_BELOW + xOffset : pointSize];
        [DRAWER placeMusicCharCodeAt:CG_TENUTO : 1 : x1 - MDOT_XOFF + MTENUTOD_XOFF : y1 - MDOT_BELOW +
                     MTENUTOD_YOFF2 + xOffset : pointSize];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawAccentDot
{
    int wFont = [DRAWER musicFont];
    if (wFont == MAESTRO_FONT || wFont == MAESTROWIDE_FONT || wFont == PETRUCCI_FONT || wFont == ENGRAVER_FONT || wFont == BROADWAY_FONT) {
        [DRAWER placeMusicCharCodeAt:CG_ACCENTDOT : 1 : x1 + MACCENTD_XOFF :y1 + MACCENTD_YOFF + xOffset : pointSize];
    }
    else {
        [DRAWER placeMusicCharCodeAt:CG_DOT : 1 : x1 + MDOT_XOFF : y1 + MDOT_YOFF + xOffset : pointSize];
        [DRAWER placeMusicCharCodeAt:CG_ACCENT : 1 : x1 - MDOT_XOFF + MACCENTD_XOFF : y1 - MDOT_YOFF + MACCENTD_YOFF +
                     xOffset : pointSize];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawDotAccent
{
    int wFont = [DRAWER musicFont];
    if ( wFont == MAESTRO_FONT || wFont == MAESTROWIDE_FONT || wFont == PETRUCCI_FONT || wFont == ENGRAVER_FONT || wFont == BROADWAY_FONT) {
        [DRAWER placeMusicCharCodeAt:CG_DOTACCENT : 1 : x1 + MACCENTD_XOFF :y1 + MACCENTD_YOFF2 + xOffset : pointSize];
    }
    else {
        [DRAWER placeMusicCharCodeAt:CG_DOT : 1 : x1 + MDOT_XOFF : y1 + MDOT_BELOW + xOffset : pointSize];
        [DRAWER placeMusicCharCodeAt:CG_ACCENT : 1 : x1 - MDOT_XOFF + MACCENTD_XOFF : y1 - MDOT_BELOW + MACCENTD_YOFF2 + xOffset : pointSize];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawAccentTenuto
{
      if ( [DRAWER musicFont] == MAESTRO_FONT ||  [DRAWER musicFont] == MAESTROWIDE_FONT ||  [DRAWER musicFont] == ENGRAVER_FONT) {
        [DRAWER placeMusicCharCodeAt:CG_ACCENTTEN : 1 : x1 + MTENUTO_XOFF :y1 + MTENUTO_YOFF + xOffset : pointSize];
    }
    else {
        [DRAWER placeMusicCharCodeAt:CG_TENUTO : 1 : x1 + MTENUTO_XOFF : y1 + MTENUTO_YOFF + xOffset : pointSize];
        [DRAWER placeMusicCharCodeAt:CG_ACCENT : 1 : x1 - MTENUTO_XOFF + MACCENTTEN_XOFF : y1 - MTENUTO_YOFF +
                     MACCENTTEN_YOFF + xOffset : pointSize];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawTenutoAccent
{
      if ( [DRAWER musicFont] == MAESTRO_FONT ||  [DRAWER musicFont] == MAESTROWIDE_FONT ||  [DRAWER musicFont] == ENGRAVER_FONT) {

        [DRAWER placeMusicCharCodeAt:CG_TENACCENT : 1 : x1 + MTENUTO_XOFF :y1 + MACCENTTEN_YOFF2 + xOffset : pointSize];
    }
    else {
        [DRAWER placeMusicCharCodeAt:CG_TENUTO : 1 : x1 + MTENUTO_XOFF : y1 + MTENUTO_BELOW + xOffset : pointSize];
        [DRAWER placeMusicCharCodeAt:CG_ACCENT : 1 : x1 - MTENUTO_XOFF + MACCENTTEN_XOFF : y1 - MTENUTO_BELOW +
                     MACCENTTEN_YOFF2 + xOffset : pointSize];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawHnClosed
{
    [DRAWER placeMusicCharCodeAt:CG_PLUS : 1 : x1 + MHNCLOSED_XOFF : y1 + MHNCLOSED_YOFF + xOffset : pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawHnOpen
{
    [DRAWER setMusicFont:pointSize / .75];
    [DRAWER placeMusicCharCodeAt:CG_HARMONIC : 1 : x1 + MHNOPEN_XOFF : y1 + MHNOPEN_YOFF + xOffset :(pointSize / .75)];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)adjustToNewPoint:(NSPoint)pos
{
    [self setx1:pos.x];
    [self sety1:pos.y];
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
    xOffset = y1 - ([staffAssoc y1] + (steps * [staffAssoc staffSpace]));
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
- (NSRect)getEraseRect
{
    NSRect theRect = NSMakeRect(x1 - (pointSize * .5), y1 - (pointSize * .4), pointSize, pointSize * .8);
    return theRect;
}
/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
    short xPos = (short)(nWXCoord((int)x1));
    short yPos = (short)([CONVERTER nWYCoord:(int)y1]);
    switch(routineCode) {
        case MOVEART_ACCENT: writeNWAccent(xPos, yPos, outStream); break;
        case MOVEART_DOT: writeNWDots(xPos, yPos, 1, outStream); break;
        case MOVEART_TENUTO: writeNWTenuto(xPos, yPos, outStream); break;
        case MOVEART_HAT: writeNWHatAccentAbove(xPos, yPos, outStream); break;
        case MOVEART_HATR: writeNWHatAccentBelow(xPos, yPos, outStream); break;
        case MOVEART_SPIKE: writeNWAccent(xPos, yPos, outStream); break;
        case MOVEART_SPIKER: writeNWAccent(xPos, yPos, outStream); break;
        case MOVEART_TENUTODOT: writeNWTenutoDot(xPos, yPos, outStream); break;
        case MOVEART_DOTTENUTO: writeNWDotTenuto(xPos, yPos, outStream); break;
        case MOVEART_ACCENTDOT:
            writeNWAccent(xPos, yPos + 2, outStream);
            writeNWDots(xPos, yPos - 2, 1, outStream); break;
        case MOVEART_DOTACCENT:
            writeNWDots(xPos, yPos + 2, 1, outStream);
            writeNWAccent(xPos, yPos - 2, outStream); break;
        case MOVEART_ACCENTTENUTO:
            writeNWAccent(xPos, yPos + 2, outStream);
            writeNWTenuto(xPos, yPos - 2, outStream); break;
        case MOVEART_TENUTOACCENT:
            writeNWTenuto(xPos, yPos + 2, outStream);
            writeNWAccent(xPos, yPos - 2, outStream); break;
        case MOVEART_HNCLOSED: break;
        case MOVEART_HNOPEN: writeNWHarmonic(xPos, yPos, outStream); break;
    }
}
/*******************************/
- (BOOL)buildQList:(NSMutableString *)stream
{
    [stream appendFormat:@"\"#X\", \"insert\", \"artic\", %d, \";\", \";\"",routineCode - MOVEART_ACCENT];
	return YES;
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWMoveableArtic *newObj = [[NWMoveableArtic allocWithZone:zone] init];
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
	NSLog(@"DEALLOC NWMoveableArtic\n");
#endif	

}
/*******************************/
@end
