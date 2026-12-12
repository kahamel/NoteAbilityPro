/*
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
 */

#import "Drawer.h"
#import "NWAll.h"
#import "fontEnums.h"

#import <Foundation/Foundation.h>
#import <AppKit/NSBezierPath.h>
//#import <CoreText/CoreText.h>

//#import "fontMap.h"
//#import "fontDefines.h"

#import "fontEnums.h" // all the font definitions
#import "dynamicDefs.h"
#import "glyphCodes.h"

/*---------------------------*/
@implementation Drawer
/*---------------------------*/

@synthesize mFont, prevSize, buttonColor, barlineColor, nathanColor, soundColor, darkGreenColor, spineColor;

#define GMULT 1.0
#define ANTIALIAS_WIDTH 0.10
#define MIN_RATIO 1.5
#define SLUR_DIV 0.8
#define ACC_BRACK_OFFSETX (pSize * .25)
#define ACC_BRACK_OFFSETY (pSize / 5.5)
#define BASIC_GLYPH_OFFSET 29
#define CGTuplet0Value 149
#define CGTuplet1Value 153
#define CGTuplet2Value 138
#define CGTuplet3Value 132
#define CGTuplet4Value 131
#define CGTuplet5Value 143
#define CGTuplet6Value 133
#define CGTuplet7Value 134
#define CGTuplet8Value 147
#define CGTuplet9Value 148
#define WIGGLE 96
#define STEP (pSize / 8.0)
#define SHARP_UP STEP*4
#define SHARP_DOWN STEP*-3
#define FLAT_UP STEP*3
#define FLAT_DOWN STEP*-4
#define ASHARP 3
#define CLEF_OFFSET (pSize * 1.75)
#define SHARP_WIDTH (pSize * .3)
#define FLAT_WIDTH (pSize * .3)
#define MAX_ACC 7

static int sharpTreble[MAX_ACC] = {4,-3,4,-3,-3,4,-3};
static int sharpAlto[MAX_ACC] = {3,-3,4,-3,-3,4,-3};
static int sharpTenor[MAX_ACC] = {-2,4,-3,4,-3,4,-3};
static int sharpBass[MAX_ACC] = {2,-3,4,-3,-3,4,-3};
static int flatTreble[MAX_ACC] = {0,3,-4,3,-4,3,-4};
static int flatAlto[MAX_ACC] = {-1,3,-4,3,-4,3,-4};
static int flatTenor[MAX_ACC] = {1,3,-4,3,-4,3,-4};
static int flatBass[MAX_ACC] = {-2,3,-4,3,-4,3,-4};


/*---------------------------*/
/*---------------------------*/
/*---------------------------*/
#import "loadGlyphs.h"

/*---------------------------*/
/*---------------------------*/
/*---------------------------*/

- (CGGlyph *)CGBassClef { return &CGBassClef[0];}
- (CGGlyph *)CGTrebleClef { return &CGTrebleClef[0];}
- (CGGlyph *)CGAltoClef { return &CGAltoClef[0];}

- (CGGlyph *)glyphFromCode:(int)code
{
    switch (code){
        case CG_TREBLECLEF: return &CGTrebleClef[0];
        case CG_ALTOCLEF: return &CGAltoClef[0];
        case CG_BASSCLEF: return &CGBassClef[0];
        case CG_ACCENT: return &CGAccent[0];
        case CG_DOT: return &CGDot[0];
        case CG_TENUTO: return &CGTenuto[0];
        case CG_HATA: return &CGHatA[0];
        case CG_HATB: return &CGHatB[0];
        case CG_TENUTODOT: return &CGTenutoDot[0];
        case CG_DOTTENUTO: return &CGDotTenuto[0];
        case CG_ACCENTDOT: return &CGAccentDot[0];
        case CG_DOTACCENT: return &CGDotAccent[0];
        case CG_ACCENTTEN: return &CGAccentTen[0];
        case CG_TENACCENT: return &CGTenAccent[0];
        case CG_PLUS: return &CGPlus[0];
        case CG_HARMONIC: return &CGHarmonic[0];
        case CG_REPEATDOTS: return &CGRepeatDots[0];
        case CG_FFFF: return &CGFFFF[0];
        case CG_FFF: return &CGFFF[0];
        case CG_FF: return &CGFF[0];
        case CG_F: return &CGF[0];
        case CG_MF: return &CGMF[0];
        case CG_MP: return &CGMP[0];
        case CG_P: return &CGP[0];
        case CG_PP: return &CGPP[0];
        case CG_PPP: return &CGPPP[0];
        case CG_PPPP: return &CGPPPP[0];
        case CG_SF: return &CGSF[0];
        case CG_Z: return &CGZ[0];
        case CG_FZ: return &CGFZ[0];
        case CG_SIGNA: return &CGSigna[0];
        case CG_COMMA: return &CGComma[0];
        case CG_TURN: return &CGTurn[0];
        case CG_MORDENT: return &CGMordent[0];
        case CG_REVERSEMORDENT: return &CGReverseMordent[0];
        case CG_CODA: return &CGCoda[0];
        case CG_UPBOW: return &CGUpBow[0];
        case CG_DOWNBOW: return &CGDownBow[0];
        case CG_TRILL: return &CGTrill[0];
        case CG_FERMATAA: return &CGFermataA[0];
        case CG_FERMATAB: return &CGFermataB[0];
        case CG_DSHARP: return &CGDSharp[0];
        case CG_SHARP: return &CGSharp[0];
        case CG_NATURAL: return &CGNatural[0];
        case CG_FLAT: return &CGFlat[0];
        case CG_DFLAT: return &CGDFlat[0];
        case CG_DOUBLEWHOLENOTE: return &CGDoubleWholeNote[0];
        case CG_WHOLENOTE: return &CGWholeNote[0];
        case CG_HALFHEAD: return &CGHalfHead[0];
        case CG_CUTTIME: return &CGCutTime[0];
        case CG_COMMONTIME: return &CGCommonTime[0];
        case CG_DOUBLEWHOLEREST: return &CGDoubleWholeRest[0];
        case CG_WHOLEREST: return &CGWholeRest[0];
        case CG_QUARTERREST: return &CGQuarterRest[0];
        case CG_EIGHTHREST: return &CGEighthRest[0];
        case CG_SIXTEENREST: return &CGSixteenthRest[0];
        case CG_THIRTYREST: return &CGThirtyRest[0];
        case CG_SIXTYREST: return &CGSixtyRest[0];
        case CG_128REST: return &CG128Rest[0];
        case CG_REPEATSIGN: return &CGRepeatSign[0];
        case CG_PED: return &CGPed[0];
        case CG_PEDOFF: return &CGPedOff[0];
        case CG_NATWHOLE: return &CGNatWhole[0];
        case CG_NATHALFHEAD: return &CGNatHalfHead[0];
        case CG_NATQUARTERHEAD: return &CGNatQuarterHead[0];
        case CG_NATEFLAGDOWN: return &CGNatEFlagDown[0];
        case CG_NATEFLAGUP: return &CGNatEFlagUp[0];
        case CG_NATSFLAGDOWN: return &CGNatSFlagDown[0];
        case CG_NATSFLAGUP: return &CGNatSFlagUp[0];
        case CG_NATLONG: return &CGNatLong[0];
        case CG_NATDOT: return &CGNatDot[0];
        case CG_NATSHARP: return &CGNatSharp[0];
        case CG_NATNATURAL: return &CGNatNatural[0];
        case CG_NATFLAT: return &CGNatFlat[0];
        case CG_NATDFLAT: return &CGNatDFlat[0];
        case CG_QUARTERHEAD: return &CGQuarterHead[0];
        case CG_DIAMONDHEAD: return &CGDiamondHead[0];
        case CG_SDIAMONDHEAD: return &CGSDiamondHead[0];
        case CG_ODIAMONDHEAD: return &CGODiamondHead[0];
        case CG_EFLAGDOWN: return &CGEFlagDown[0];
        case CG_EFLAGUP: return &CGEFlagUp[0];
        case CG_SFLAGDOWN: return &CGSFlagDown[0];
        case CG_SFLAGUP: return &CGSFlagUp[0];
        case CG_EXTFLAGDOWN: return &CGExtFlagDown[0];
        case CG_EXTFLAGUP: return &CGExtFlagUp[0];
        case CG_BRACKSTART: return &CGBrackStart[0];
        case CG_BRACKEND: return &CGBrackEnd[0];
        case CG_QUARTERNOTE: return &CGQuarterNote[0];
        case CG_ACCBRACKET: return &CGAccBracket[0];
        case CG_QUARTERNOTESTEM: return &CGQuarterNoteStem[0];
        case CG_TQSHARP: return &CGTQSharp[0];
        case CG_QSHARP: return &CGQSharp[0];
        case CG_TQFLAT: return &CGTQFlat[0];
        case CG_QFLAT: return &CGQFlat[0];

    }
    return &CGAccent[0];
}

float calcAntialiasingWidth(void)
{
#if __MAC_OS_X_VERSION_MAX_ALLOWED >= 1070
    if ([[NSScreen mainScreen] respondsToSelector:@selector(backingScaleFactor)]) {
        float res = [[NSScreen mainScreen] backingScaleFactor];
        if (res == 2.0) return 1.0;
        else return ANTIALIAS_WIDTH;
    }
    return ANTIALIAS_WIDTH;
#else
    return ANTIALIAS_WIDTH;
#endif
}
/******************/
BOOL calcAntialiasingOn(void)
{
#if __MAC_OS_X_VERSION_MAX_ALLOWED >= 1070
    if ([CONTROLLER antialiasingOn] == NO) {
        if ([[NSScreen mainScreen] respondsToSelector:@selector(backingScaleFactor)]) {
            float res = [[NSScreen mainScreen] backingScaleFactor];
            if (res == 2.0) return YES;
        }
        return NO;
    }
    return YES;
#else
    if ([CONTROLLER antialiasingOn] == NO) return NO;
    else return YES;
#endif
}


- (id)init
{
    self = [super init];
    self.buttonColor = [NSColor colorWithCalibratedRed:0.1 green:.65 blue:.8 alpha:1.0];
    self.barlineColor = [NSColor colorWithCalibratedRed:0.065 green:0.6 blue:.8 alpha:1.0];
    self.nathanColor = [NSColor colorWithCalibratedRed:0.0 green:0.4 blue:0.2 alpha:0.6];
    self.soundColor = [NSColor colorWithCalibratedRed:.8 green:.8 blue:1.0 alpha:0.4];
    self.darkGreenColor = [NSColor colorWithCalibratedRed:0.0 green:0.5 blue:0.0 alpha:1.0];
    self.spineColor = [NSColor colorWithCalibratedRed:0.703 green:0.796 blue:0.875 alpha:1.0];
    self.prevSize = 0.0;
    for (int i = 0; i < MASTER_OFFSET_SIZE; ++i) {
        masterXOffset[i] = 0.0;
        masterYOffset[i] = 0.0;
    }

    [self initGlyphs];
    return self;
}
/*---------------------------*/
- (void)PSInit
{
    // nothing more to initialize now
}
/*---------------------------*/
- (NSFont*)passMusicFont
{
    return mFont;
}
/*---------------------------*/
- (int)musicFont
{
    return [[CONTROLLER getPreferences] defaultFont];
}
/*---------------------------*/
/*---------------------------*/
- (void)setMusicFont:(float) pSize
{
    if (pSize < 4.0) pSize = 4.0;
    if (mFont && pSize == prevSize) {
    }
    else {
        switch ([self musicFont]) {
            case SONATA_FONT:mFont = [NSFont fontWithName:@"Sonata" size:pSize]; break;
            case PETRUCCI_FONT: mFont = [NSFont fontWithName:@"Petrucci" size:pSize]; break;
            case ENGRAVER_FONT: mFont = [NSFont fontWithName:@"EngraverFontSet" size:pSize]; break;
            case JAZZ_FONT: mFont = [NSFont fontWithName:@"Jazz" size:pSize]; break;
            case SCRIABIN_FONT: mFont = [NSFont fontWithName:@"Scriabin" size:pSize]; break;
            case MAESTRO_FONT:mFont = [NSFont fontWithName:@"Maestro" size:pSize]; break;
            case MAESTROWIDE_FONT:mFont = [NSFont fontWithName:@"Maestro Wide" size:pSize]; break;
            case OPUS_FONT:mFont = [NSFont fontWithName:@"Opus" size:pSize]; break;
            case INKPEN_FONT:mFont = [NSFont fontWithName:@"Inkpen2" size:pSize]; break;
            case SWING_FONT: mFont = [NSFont fontWithName:@"Swing" size:pSize]; break;
            case SONATASTD_FONT:mFont = [NSFont fontWithName:@"SonataStd" size:pSize]; break;
            case OLDSCRIABIN_FONT:mFont = [NSFont fontWithName:@"Scriabin6" size:pSize]; break;
            case BROADWAY_FONT:mFont = [NSFont fontWithName:@"BroadwayCopyist" size:pSize]; break;
            case VIENNA_FONT:mFont = [NSFont fontWithName:@"Vienna" size:pSize]; break;
            case BRAVURA_FONT:mFont = [NSFont fontWithName:@"Bravura" size:pSize]; break;
            default: mFont = [NSFont fontWithName:@"Helvetica" size:pSize]; break;
        }
    }
    prevSize = pSize;
}
/*---------------------------*/
- (void)setDynamicFont:(float)pSize
{
    if ([self musicFont] == OPUS_FONT) {
        mFont = [NSFont fontWithName:@"OpusText" size:pSize/1.8];
        prevSize = 0.0;
    }
    else if ([self musicFont] == INKPEN_FONT) {
        mFont =  [NSFont fontWithName:@"Inkpen2Text" size:pSize/1.8];
        prevSize = 0.0;
    }
    else [self setMusicFont:pSize];
}
/*---------------------------*/
- (void)setTupletFont:(float)pSize
{
    if ([self musicFont] == ENGRAVER_FONT) {
        mFont = [NSFont fontWithName:@"Scriabin" size:pSize];
        prevSize = 0.0;
    }
    else if ([self musicFont]  == OPUS_FONT) {
        mFont =  [NSFont fontWithName:@"OpusText" size:pSize/2.2];
        prevSize = 0.0;  // this forces a new font on the next image
    }
    else if ([self musicFont]  == INKPEN_FONT) {
        mFont =  [NSFont fontWithName:@"Inkpen2Text" size:pSize/2.0];
        prevSize = 0.0;  // this forces a new font on the next image
    }
    else [self setMusicFont:pSize];
}
/*---------------------------*/
- (void)setScriabin:(float)pSize
{
    if (mFont) {
        mFont = [NSFont fontWithName:@"Scriabin" size:pSize];
        prevSize = 0.0;
    }
}
/*-------------------------------------*/
- (void)rectFrame:(float)w :(float)h :(float)x :(float)y
{
    CGRect aRect = CGRectMake(x,y,w,h);
    NSBezierPath *path = [NSBezierPath bezierPathWithRect:aRect];
    [path stroke];
}
/*-------------------------------------*/
- (void)FBcharAt:(int)aChar :(float)fSize :(float)x1 :(float)y1 :(NSFont *)font
{
    char fbStr[2] = {0,0};
    fbStr[0] = aChar;
    if (aChar == 98 || aChar == 35 || aChar == 110) {
        [self setScriabin:fSize * 1.25];
        if (aChar == 98)
            [self placeMusicCharAt:CGFlat: 1 :x1 + (fSize*.15): y1 + (fSize/2.5): fSize];
        else if (aChar == 35)
             [self placeMusicCharAt:CGSharp :1 :x1 + (fSize*.15)  :y1 + (fSize/2.5): fSize];
        else if (aChar == 110)
            [self placeMusicCharAt:CGNatural :1 :x1 + (fSize*.15) :y1 + (fSize/2.5): fSize];
    }
    if (aChar > 47 && aChar <= 57)
        [self placeCharAt:(char *)fbStr: x1: y1: font];
}

- (void)PSSoundStaff:(float)x1 :(float)y1 :(float)x2 :(float)pSize
{
    CGRect sBounds = CGRectMake(x1, y1, x2-x1, pSize * 1.5);
    [soundColor set];
    [self PSFillRect:sBounds];
    [[NSColor blackColor] set];
    [self drawLineWithWidth:x1 : y1 : x2 : y1 : 0.5];
    [self drawLineWithWidth:x1 : y1+(pSize * 1.5) : x2 : y1+(pSize * 1.5) :0.5];
}
/*******************************/
- (BOOL)isPrinting
{
    if ([NSGraphicsContext currentContextDrawingToScreen]) return NO;
    return YES;
}

/*-------------------------------------*/
#define DEFAULT_TIFF_LINE_WIDTH 0.75

- (void)PSStaff:(float)x1 :(float)y1 :(float)x2 :(float)pSize
{
    register int i;
    float width = (pSize * [NSApp staffThickness]);
    float lHeight = pSize / 4.0;
    float liney1;
    BOOL antiOn = calcAntialiasingOn();
    NSBezierPath *path;
    BOOL clipping = ([CONTROLLER activity] == SAVING_AS_GRAPHICS ? YES : NO);
    CGContextRef  ctx = [[NSGraphicsContext currentContext] CGContext];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);
        path = [NSBezierPath bezierPath];
        for (i = 0; i < 5; i++) {
            liney1 = (float)(int)(y1+(i*lHeight)) + 0.5;
            [path moveToPoint:NSMakePoint(x1, liney1)];
            [path lineToPoint:NSMakePoint(x2, liney1)];
        }
        [path setLineWidth:ANTIALIAS_WIDTH];
        [path stroke];
        CGContextSetShouldAntialias(ctx, 1);
    }
    else {
        path = [NSBezierPath bezierPath];
        for (i = 0; i < 5; i++) {
            [path moveToPoint:NSMakePoint(x1, y1+(i*lHeight))];
            [path lineToPoint:NSMakePoint(x2, y1+(i*lHeight))];
        }
        if (clipping) [path setLineWidth:DEFAULT_TIFF_LINE_WIDTH];
        else [path setLineWidth:width];
        [path stroke];
    }
}
/*-------------------------------------*/
- (void)PSStaffAntialiased:(float)x1 :(float)y1 :(float)x2 :(float)pSize
{
    register int i;
    float width = (pSize * [NSApp staffThickness]);
    float lHeight = pSize / 4.0;
    NSBezierPath *path = [NSBezierPath bezierPath];
    for (i = 0; i < 5; i++) {
        [path moveToPoint:NSMakePoint(x1, y1+(i*lHeight))];
        [path lineToPoint:NSMakePoint(x2, y1+(i*lHeight))];
    }
    [path setLineWidth:width];
    [path stroke];
}

/*-------------------------------------*/
- (void)PSOneStaff:(float)x1Pos :(float)y1Pos :(float)x2Pos :(float)pSize
{
    float width = (pSize * [NSApp staffThickness]);
    float yPos = y1Pos + (pSize / 2.0);
    BOOL antiOn = calcAntialiasingOn();
    float adjustY;
    NSBezierPath *path;
    CGContextRef  ctx = [[NSGraphicsContext currentContext] CGContext];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);
        path = [NSBezierPath bezierPath];
        adjustY = ((float)(int)(yPos)) + 0.5;
        [path moveToPoint:NSMakePoint(x1Pos, adjustY)];
        [path lineToPoint:NSMakePoint(x2Pos, adjustY)];
        [path setLineWidth:ANTIALIAS_WIDTH];
        [path stroke];
        CGContextSetShouldAntialias(ctx, 1);
    }
    else {
        path = [NSBezierPath bezierPath];
        [path moveToPoint:NSMakePoint(x1Pos, yPos)];
        [path lineToPoint:NSMakePoint(x2Pos, yPos)];
        [path setLineWidth:width];
        [path stroke];
    }
}
/*-------------------------------------*/
- (void)PSTwoStaff:(float)x1Pos :(float)y1Pos :(float)x2Pos :(float)pSize
{
   float width = (pSize * [NSApp staffThickness]);
    float lHeight = (int)(pSize / 4);
    int i;
    BOOL antiOn = calcAntialiasingOn();
    float adjustY;
    CGContextRef  ctx;
    NSBezierPath *path = [NSBezierPath bezierPath];
    y1Pos += (pSize / 2.0);
    ctx = [[NSGraphicsContext currentContext] CGContext];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);
        
        for (i = 0; i < 2; i++) {
            adjustY = (float)(int)(y1Pos+(i*lHeight)) + 0.5;
            [path moveToPoint:NSMakePoint(x1Pos, adjustY)];
            [path lineToPoint:NSMakePoint(x2Pos, adjustY)];
        }
    [path setLineWidth:ANTIALIAS_WIDTH];
    [path stroke];
    CGContextSetShouldAntialias(ctx, 1);
    }
    else {
        for (i = 0; i < 2; i++) {
            [path moveToPoint:NSMakePoint(x1Pos, y1Pos + (i*lHeight))];
            [path lineToPoint:NSMakePoint(x2Pos, y1Pos + (i*lHeight))];
        }
        [path setLineWidth:width];
        [path stroke];
    }
}
/*-------------------------------------*/
- (void)PSThreeStaff:(float)x1Pos :(float)y1Pos :(float)x2Pos :(float)pSize
{
    float width = (pSize * [NSApp staffThickness]);
    float lHeight = (int)(pSize / 4);
    int i;
    BOOL antiOn = calcAntialiasingOn();
    float adjustY;
    CGContextRef  ctx;
    NSBezierPath *path = [NSBezierPath bezierPath];
    y1Pos += lHeight;
    ctx = [[NSGraphicsContext currentContext] CGContext];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);

         for (i = 0; i < 3; i++) {
            adjustY = (float)(int)(y1Pos+(i*lHeight)) + 0.5;
            [path moveToPoint:NSMakePoint(x1Pos, adjustY)];
            [path lineToPoint:NSMakePoint(x2Pos, adjustY)];
        }
    [path setLineWidth:ANTIALIAS_WIDTH];
    [path stroke];
        CGContextSetShouldAntialias(ctx, 1);
    }
    else {
        for (i = 0; i < 3; i++) {
            [path moveToPoint:NSMakePoint(x1Pos, y1Pos + (i*lHeight))];
            [path lineToPoint:NSMakePoint(x2Pos, y1Pos + (i*lHeight))];
        }
        [path setLineWidth:width];
        [path stroke];
    }
}
/*-------------------------------------*/
- (void)PSFourStaff:(float)x1Pos :(float)y1Pos :(float)x2Pos :(float)pSize
{
    float width = (pSize * [NSApp staffThickness]);
    int lHeight = (int)(pSize / 4);
    int i;
    BOOL antiOn = calcAntialiasingOn();
    float adjustY;
    NSBezierPath *path = [NSBezierPath bezierPath];
    CGContextRef  ctx = [[NSGraphicsContext currentContext] CGContext];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);
        for (i = 0; i < 4; i++) {
        adjustY = (float)(int)(y1Pos+(i*lHeight)) + 0.5;
           [path moveToPoint:NSMakePoint(x1Pos, adjustY)];
           [path lineToPoint:NSMakePoint(x2Pos, adjustY)];
        }
        [path setLineWidth:ANTIALIAS_WIDTH];
        [path stroke];
        CGContextSetShouldAntialias(ctx, 1);
    }
    else {
        for (i = 0; i < 4; i++) {
            [path moveToPoint:NSMakePoint(x1Pos, y1Pos + (i*lHeight))];
            [path lineToPoint:NSMakePoint(x2Pos, y1Pos + (i*lHeight))];
        }
        [path setLineWidth:width];
        [path stroke];
    }
}
/*-------------------------------------*/
- (void)PSSixStaff:(float)x1Pos :(float)y1Pos :(float)x2Pos :(float)pSize
{
    float width = (pSize * [NSApp staffThickness]);
    int lHeight = (int)(pSize / 4);
    int i;
    BOOL antiOn = calcAntialiasingOn();
    float adjustY;
    NSBezierPath *path = [NSBezierPath bezierPath];

    CGContextRef  ctx = [[NSGraphicsContext currentContext] CGContext];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);
        path = [NSBezierPath bezierPath];
         for (i = 0; i < 6; i++) {
            adjustY = (float)(int)(y1Pos+(i*lHeight)) + 0.5;
            [path moveToPoint:NSMakePoint(x1Pos, adjustY)];
            [path lineToPoint:NSMakePoint(x2Pos, adjustY)];
        }
        [path setLineWidth:ANTIALIAS_WIDTH];
        [path stroke];
        CGContextSetShouldAntialias(ctx, 1);
    }
    else {
        for (i = 0; i < 6; i++) {
            [path moveToPoint:NSMakePoint(x1Pos, y1Pos + (i*lHeight))];
            [path lineToPoint:NSMakePoint(x2Pos, y1Pos + (i*lHeight))];
        }
        [path setLineWidth:width];
        [path stroke];
    }
}
/*-------------------------------------*/
enum { BRACE_NO_SCALE, BRACE_SCALE };
/*-------------------------------------*/
- (void)PSPianoBrace:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize
{
    int type = [PREFS braceMethod];
    float yDif = (y2 - y1) / 2.0;
    float cThick, cOffset, cOffset2, cOffset3, cOffset4;
    float x3,x4,y3,y4;
    float p2x2,p2y2,p2x3,p2y3,p2x4,p2y4;
    float p3x2,p3y2,p3x3,p3y3,p3x4,p3y4;
    float p4x2,p4y2,p4x3,p4y3,p4x4,p4y4;
    if (type == BRACE_NO_SCALE || (fAbs(yDif) > pSize * 1.5)) {
        cThick = pSize / 6.0;
        cOffset = (pSize / 3.5);
        cOffset2 = (pSize / 3.0);
        cOffset3 = (pSize / 3.2);
        cOffset4 = (pSize / 32.0);
    }
    else {
        cThick = ((fAbs(yDif) / (pSize * 2.0)) * (pSize / 12.0)) + (pSize / 12.0);
        cOffset = ((fAbs(yDif) / (pSize * 2.0)) * (pSize / 7.0)) + (pSize / 7.0);
        cOffset2 = ((fAbs(yDif) / (pSize * 2.0)) * (pSize / 6.0)) + (pSize / 6.0);
        cOffset3 = ((fAbs(yDif) / (pSize * 2.0)) * (pSize / 6.4)) + (pSize / 6.4);
        cOffset4 = ((fAbs(yDif) / (pSize * 2.0)) * (pSize / 64)) + (pSize / 64);
    }
    x1 = x1 - cOffset3;
    y1 = yDif + y1;
    x2 = x1 + cThick + cOffset2;
    y2 = y1 + yDif / 6.0;
    x3 = x1 - (cThick + cOffset);
    y3 = y1 +  yDif / 2.0;
    x4 = x1 + cThick + cOffset4;
    y4 = y1 + yDif;
    p2x2 = x4 - (cThick + cOffset);
    p2y2 = y4 + (yDif / -3.0);
    p2x3 = x4 + cThick + cOffset3;
    p2y3 = y4 - (yDif - (yDif / 6.0));
    p2x4 = x4 - (cThick + cOffset4);
    p2y4 = y4 - yDif;
    p3x2 = p2x4 + cThick + cOffset2;
    p3y2 = p2y4 + (yDif / -6.0);
    p3x3 = p2x4 - (cThick + cOffset);
    p3y3 = p2y4 + (yDif / -2.0);
    p3x4 = p2x4 + cThick + cOffset4;
    p3y4 = p2y4 - yDif;
    p4x2 = p3x4 - (cThick + cOffset);
    p4y2 = p3y4 + yDif / 3.0;
    p4x3 = p3x4 + cThick + cOffset3;
    p4y3 = p3y4 + yDif - (yDif / 6.0);
    p4x4 = p3x4 - (cThick + cOffset4);
    p4y4 = p3y4 + yDif;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:0.25];
    [path moveToPoint:NSMakePoint(x1,y1)];
    [path curveToPoint:NSMakePoint(x4,y4)
         controlPoint1:NSMakePoint(x2,y2)
         controlPoint2:NSMakePoint(x3,y3)];
    [path curveToPoint:NSMakePoint(p2x4,p2y4)
         controlPoint1:NSMakePoint(p2x2,p2y2)
         controlPoint2:NSMakePoint(p2x3,p2y3)];
    [path curveToPoint:NSMakePoint(p3x4,p3y4)
         controlPoint1:NSMakePoint(p3x2,p3y2)
         controlPoint2:NSMakePoint(p3x3,p3y3)];
    [path curveToPoint:NSMakePoint(p4x4,p4y4)
         controlPoint1:NSMakePoint(p4x2,p4y2)
         controlPoint2:NSMakePoint(p4x3,p4y3)];
    [path lineToPoint:NSMakePoint(x1,y1)];
    [path closePath];
    [path fill];
}
/*-------------------------------------*/
- (void) PSReversePianoBrace:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize
{
    int type = [PREFS braceMethod];
    float yDif = (y2 - y1) / 2.0;
    float cThick, cOffset, cOffset2, cOffset3, cOffset4;
    float x3,x4,y3,y4;
    float p2x2,p2y2,p2x3,p2y3,p2x4,p2y4;
    float p3x2,p3y2,p3x3,p3y3,p3x4,p3y4;
    float p4x2,p4y2,p4x3,p4y3,p4x4,p4y4;
    if (type == BRACE_NO_SCALE || (fAbs(yDif) > pSize * 1.5)) {
        cThick = pSize / 6.0;
        cOffset = (pSize / 3.5);
        cOffset2 = (pSize / 3.0);
        cOffset3 = (pSize / 3.2);
        cOffset4 = (pSize / 32.0);
    }
    else {
        cThick = ((fAbs(yDif) / (pSize * 2.0)) * (pSize / 12.0)) + (pSize / 12.0);
        cOffset = ((fAbs(yDif) / (pSize * 2.0)) * (pSize / 7.0)) + (pSize / 7.0);
        cOffset2 = ((fAbs(yDif) / (pSize * 2.0)) * (pSize / 6.0)) + (pSize / 6.0);
        cOffset3 = ((fAbs(yDif) / (pSize * 2.0)) * (pSize / 6.4)) + (pSize / 6.4);
        cOffset4 = ((fAbs(yDif) / (pSize * 2.0)) * (pSize / 64)) + (pSize / 64);
    }
    x1 = x1 + (cOffset3); // (pSize / 3.2);
    y1 = yDif + y1;
    x2 = x1 - (cThick + cOffset2);
    y2 = y1 + yDif / 6.0;
    x3 = x1 + (cThick + cOffset);
    y3 = y1 +  yDif / 2.0;
    x4 = x1 - (cThick + cOffset4);
    y4 = y1 + yDif;
    p2x2 = x4 + (cThick + cOffset);
    p2y2 = y4 + (yDif / -3.0);
    p2x3 = x4 - (cThick + cOffset3);
    p2y3 = y4 - (yDif - (yDif / 6.0));
    p2x4 = x4 + (cThick + cOffset4);
    p2y4 = y4 - yDif;
    p3x2 = p2x4 - (cThick + cOffset2);
    p3y2 = p2y4 + (yDif / -6.0);
    p3x3 = p2x4 + (cThick + cOffset);
    p3y3 = p2y4 + (yDif / -2.0);
    p3x4 = p2x4 - (cThick + cOffset4);
    p3y4 = p2y4 - yDif;
    p4x2 = p3x4 + (cThick + cOffset);
    p4y2 = p3y4 + yDif / 3.0;
    p4x3 = p3x4 - (cThick + cOffset3);
    p4y3 = p3y4 + yDif - (yDif / 6.0);
    p4x4 = p3x4 + (cThick + cOffset4);
    p4y4 = p3y4 + yDif;

    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:0.25];
    [path moveToPoint:NSMakePoint(x1,y1)];
    [path curveToPoint:NSMakePoint(x4,y4)
         controlPoint1:NSMakePoint(x2,y2)
         controlPoint2:NSMakePoint(x3,y3)];
    [path curveToPoint:NSMakePoint(p2x4,p2y4)
         controlPoint1:NSMakePoint(p2x2,p2y2)
         controlPoint2:NSMakePoint(p2x3,p2y3)];
    [path curveToPoint:NSMakePoint(p3x4,p3y4)
         controlPoint1:NSMakePoint(p3x2,p3y2)
         controlPoint2:NSMakePoint(p3x3,p3y3)];
    [path curveToPoint:NSMakePoint(p4x4,p4y4)
         controlPoint1:NSMakePoint(p4x2,p4y2)
         controlPoint2:NSMakePoint(p4x3,p4y3)];
    [path lineToPoint:NSMakePoint(x1,y1)];
    [path closePath];
    [path fill];
}
/*-------------------------------------*/
- (void)PSDottedBarline:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize
{
    float line = pSize / 6.0;
    float space = pSize / 12.0;
    float both = pSize / 4.0;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1,y1)];
    if (y1 < y2) {
        while (y1 < y2){
            [path relativeLineToPoint:NSMakePoint(0.0, line)];
            [path relativeMoveToPoint:NSMakePoint(0.0, space)];
            y1 += both;
        }
    }
    else {
        while (y1 > y2){
            [path relativeLineToPoint:NSMakePoint(0.0, -line)];
            [path relativeMoveToPoint:NSMakePoint(0.0, -space)];
            y1 -= both;
        }
    }
    [path setLineWidth:pSize/ 48.0];
    [path stroke];
 }
/*-------------------------------------*/
- (void)PSDrawBeam:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)height
{
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:0.25];
    [path moveToPoint:NSMakePoint(x1, y1+ height / 2.0)];
    [path relativeLineToPoint:NSMakePoint(x2-x1, y2-y1)];
    [path relativeLineToPoint:NSMakePoint(0.0, height)];
    [path relativeLineToPoint:NSMakePoint(x1-x2, y1-y2)];
    [path relativeLineToPoint:NSMakePoint(0.0, -height)];
    [path closePath];
    [path fill];
}
/*-------------------------------------*/
#define TIE_MIN_RATIO 6
#define TIE_CURVE_RATIO 4

- (void)PSDrawTie:(float)x1Pos :(float)y1Pos :(float)x3Pos :(float)y3Pos :(float)pSize :(float)dir :(float)addH :(float)th :(BOOL)fixedHeight
{
    float x2a, x2b, y2a, h1, h2, height, mid;
    if ((x3Pos - x1Pos) < MIN_TIE) {
        mid = (x3Pos + x1Pos) / 2;
        x1Pos = mid - 2.0;
        x3Pos = mid + 2.0;
    }
    if (fixedHeight) height = pSize / 2.75;
    else {
        height  = (x3Pos - x1Pos) / 5;
        if (height > pSize / 2.25) height = pSize / 2.25;
        else if (height < pSize / TIE_MIN_RATIO) height = pSize / TIE_MIN_RATIO;
    }
    x2a = ((x3Pos - x1Pos) / TIE_CURVE_RATIO) + x1Pos;
    x2b = x3Pos - ((x3Pos - x1Pos) / TIE_CURVE_RATIO);
    y2a = ((height + addH) * dir) + y1Pos;
    h1 = khAbs(y2a - y1Pos);
    h2 = khAbs(y2a - y3Pos);
    if (x2a - x1Pos > h1) x2a = x1Pos + h1;
    if (x3Pos - x2b > h1) x2b = x3Pos - h1;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:0.25];
    [path moveToPoint:NSMakePoint(x1Pos, y1Pos)];
    [path curveToPoint:NSMakePoint(x3Pos, y3Pos)
         controlPoint1:NSMakePoint(x2a, y2a)
         controlPoint2:NSMakePoint(x2b, y2a)];
    y2a = (y2a < y1Pos ? y2a + th : y2a - th);
    [path curveToPoint:NSMakePoint(x1Pos, y1Pos)
         controlPoint1:NSMakePoint(x2b, y2a)
         controlPoint2:NSMakePoint(x2a, y2a)];
    [path closePath];
    [path fill];

}
/*-------------------------------------*/
- (void)PSDrawDottedTie:(float)x1Pos :(float)y1Pos :(float)x3Pos :(float)y3Pos :(float)pSize :(float)dir :(float)addH :(float)th :(BOOL)fixedHeight
{
    float x2a, x2b, y2a, height, mid;
    
    if ((x3Pos - x1Pos) < MIN_TIE) {
        mid = (x3Pos + x1Pos) / 2;
        x1Pos = mid - 1.0;
        x3Pos = mid + 1.0;
    }
    if (fixedHeight) height = pSize / 2.0;
    else {
        height  = (x3Pos - x1Pos) / 5;
        if (height > pSize / 2.25) height = pSize / 2.25;
        else if (height < pSize / TIE_MIN_RATIO) height = pSize / TIE_MIN_RATIO;
    }
    x2a = ((x3Pos - x1Pos) / TIE_CURVE_RATIO) + x1Pos;
    x2b = x3Pos - ((x3Pos - x1Pos) / TIE_CURVE_RATIO);
    y2a = ((height + addH) * dir) + y1Pos;
    [self PSSetDotted:pSize];
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:(pSize / 24.0)];
    [path moveToPoint:NSMakePoint(x1Pos, y1Pos)];
    [path curveToPoint:NSMakePoint(x3Pos, y3Pos)
         controlPoint1:NSMakePoint(x2a, y2a)
         controlPoint2:NSMakePoint(x2b, y2a)];
    [path stroke];
    [self PSSetSolid:pSize];
 }
/*-------------------------------------*/
- (void)PSDrawTieClipped:(float)x1Pos :(float)y1Pos :(float)x3Pos :(float)y3Pos :(float)pSize :(float)dir :(float)addH :(float)th :(BOOL)fixedHeight :(NSRect)clipRect
{
    float x2a, x2b, y2a, h1, h2, height, mid;
    [NSGraphicsContext saveGraphicsState];
    float bx1 = x1Pos - 40.0;
    float by1 = y1Pos - 40.0;
    float bx2 = x3Pos + 40.0;
    float by2 = y3Pos + 40.0;
    NSRect rect1 = NSMakeRect(bx1, by1, NSMinX(clipRect) - bx1, by2 - by1);
    NSRect rect2 = NSMakeRect(NSMaxX(clipRect), by1, bx2 - NSMaxX(clipRect), by2 - by1);
    NSRect rect3 = NSMakeRect(bx1, by1, bx2 - bx1, NSMinY(clipRect) - by1);
    NSRect rect4 = NSMakeRect(bx1, NSMaxY(clipRect), bx2 - bx1, by2 - NSMaxY(clipRect));
    
    NSBezierPath *p1 = [NSBezierPath bezierPathWithRect:rect1];
    [p1 appendBezierPathWithRect:rect2];
    [p1 appendBezierPathWithRect:rect3];
    [p1 appendBezierPathWithRect:rect4];
    [p1 addClip];
    
    if ((x3Pos - x1Pos) < MIN_TIE) {
        mid = (x3Pos + x1Pos) / 2;
        x1Pos = mid - 2.0;
        x3Pos = mid + 2.0;
    }
    if (fixedHeight) height = pSize / 2.75;
    else {
        height  = (x3Pos - x1Pos) / 5;
        if (height > pSize / 2.25) height = pSize / 2.25;
        else if (height < pSize / TIE_MIN_RATIO) height = pSize / TIE_MIN_RATIO;
    }
    x2a = ((x3Pos - x1Pos) / TIE_CURVE_RATIO) + x1Pos;
    x2b = x3Pos - ((x3Pos - x1Pos) / TIE_CURVE_RATIO);
    y2a = ((height + addH) * dir) + y1Pos;
    h1 = khAbs(y2a - y1Pos);
    h2 = khAbs(y2a - y3Pos);
    if (x2a - x1Pos > h1) x2a = x1Pos + h1;
    if (x3Pos - x2b > h1) x2b = x3Pos - h1;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:0.25];
    [path moveToPoint:NSMakePoint(x1Pos, y1Pos)];
    [path curveToPoint:NSMakePoint(x3Pos, y3Pos)
         controlPoint1:NSMakePoint(x2a, y2a)
         controlPoint2:NSMakePoint(x2b, y2a)];
    y2a = (y2a < y1Pos ? y2a + th : y2a - th);
    [path curveToPoint:NSMakePoint(x1Pos, y1Pos)
         controlPoint1:NSMakePoint(x2b, y2a)
         controlPoint2:NSMakePoint(x2a, y2a)];
    [path closePath];
    [path fill];
    [NSGraphicsContext restoreGraphicsState];
}
/*-------------------------------------*/
- (void)PSDrawDottedTieClipped:(float)x1Pos :(float)y1Pos :(float)x3Pos :(float)y3Pos :(float)pSize :(float)dir :(float)addH :(float)th :(BOOL)fixedHeight :(NSRect)clipRect
{
    float x2a, x2b, y2a, height, mid;
    float bx1 = x1Pos - 40.0;
    float by1 = y1Pos - 40.0;
    float bx2 = x3Pos + 40.0;
    float by2 = y3Pos + 40.0;
    NSRect rect1 = NSMakeRect(bx1, by1, NSMinX(clipRect) - bx1, by2 - by1);
    NSRect rect2 = NSMakeRect(NSMaxX(clipRect), by1, bx2 - NSMaxX(clipRect), by2 - by1);
    NSRect rect3 = NSMakeRect(bx1, by1, bx2 - bx1, NSMinY(clipRect) - by1);
    NSRect rect4 = NSMakeRect(bx1, NSMaxY(clipRect), bx2 - bx1, by2 - NSMaxY(clipRect));
    
    [NSGraphicsContext saveGraphicsState];
    NSBezierPath *p1 = [NSBezierPath bezierPathWithRect:rect1];
    [p1 appendBezierPathWithRect:rect2];
    [p1 appendBezierPathWithRect:rect3];
    [p1 appendBezierPathWithRect:rect4];
    [p1 addClip];
    if ((x3Pos - x1Pos) < MIN_TIE) {
        mid = (x3Pos + x1Pos) / 2;
        x1Pos = mid - 1.0;
        x3Pos = mid + 1.0;
    }
    if (fixedHeight) height = pSize / 2.0;
    else {
        height  = (x3Pos - x1Pos) / 5;
        if (height > pSize / 2.25) height = pSize / 2.25;
        else if (height < pSize / TIE_MIN_RATIO) height = pSize / TIE_MIN_RATIO;
    }
    x2a = ((x3Pos - x1Pos) / TIE_CURVE_RATIO) + x1Pos;
    x2b = x3Pos - ((x3Pos - x1Pos) / TIE_CURVE_RATIO);
    y2a = ((height + addH) * dir) + y1Pos;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:(pSize / 24.0)];
    [path moveToPoint:NSMakePoint(x1Pos, y1Pos)];
    [path curveToPoint:NSMakePoint(x3Pos, y3Pos)
         controlPoint1:NSMakePoint(x2a, y2a)
         controlPoint2:NSMakePoint(x2b, y2a)];
    [self PSSetDotted:pSize];
    [path stroke];
    [self PSSetSolid:pSize];
    [NSGraphicsContext restoreGraphicsState];
}
/*-------------------------------------*/
- (void)PSSlur5:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)x3 :(float)y3 :(float)x4 :(float)y4 :(float)x5 :(float)y5 :(float)pointSize :(float)thick
{
    float delx1, delx2, ratio, addY2, addX, addY, maxD, mid;
    if (x3 - x1 < MIN_SLUR_SIZE) {
        mid = (x3 + x1) / 2;
        x1 = mid - 1.5;
        x3 = mid + 1.5;
    }
    maxD = thick * 1.25;
    ratio = (y3 - y1) / (x3 - x1);
    addY2 = (y2 - y1) / 3;
    addX = (x3 - x1) / 5;
    addY = addX * ratio;
    delx1 = ((y3 - y1) * thick) / (x3 - x1);
    delx2 = ((y3 - y1) * thick) / (x3 - x1);
    if (delx1 > maxD) delx1 = maxD;
    if (delx2 > maxD) delx2 = maxD;
    if (delx1 < -maxD) delx1 = -maxD;
    if (delx2 < -maxD) delx2 = -maxD;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:0.25];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path curveToPoint:NSMakePoint(x3, y3)
         controlPoint1:NSMakePoint(x4, y4)
         controlPoint2:NSMakePoint(x5, y5)];
    y4 = (y4 < y1 ? y4 + thick : y4 - thick);
    y5 = (y5 < y3 ? y5 + thick : y5 - thick);
    x4 = x4 + delx1;
    x5 = x5 + delx2;
    [path curveToPoint:NSMakePoint(x1, y1)
         controlPoint1:NSMakePoint(x5, y5)
         controlPoint2:NSMakePoint(x4, y4)];
    [path closePath];
    [path fill];

}
/*-------------------------------------*/
- (void)PSSlur:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)x3 :(float)y3 :(float)pSize :(float)thick
{
        float delx1, delx2, ratio, addY2, addX, addY, x2a, y2a, x2b, y2b;
        float maxD, h1, h2, mid;
        if (x3 - x1 < MIN_SLUR_SIZE) {
            mid = (x3 + x1) / 2;
            x1 = mid - 1.5;
            x3 = mid + 1.5;
        }
        maxD = thick * 1.25;
        ratio = (y3 - y1) / (x3 - x1);
        addY2 = (y2 - y1) / 3;
        addX = (x3 - x1) / 5;
        addY = addX * ratio;
        x2a = x2 - addX;
        y2a = y2 - addY + addY2;
        x2b = x2 + addX;
        y2b = y2 - addY + addY2;
        h1 = khAbs(y2a - y1);
        h2 = khAbs(y2b - y3);
        if (x2a - x1 > h1) x2a = x1 + h1;
        if (x3 - x2b > h2) x2b = x3 - h2;
        delx1 = ((y3 - y1) * thick) / (x3 - x1);
        delx2 = ((y3 - y1) * thick) / (x3 - x1);
        if (delx1 > maxD) delx1 = maxD;
        if (delx2 > maxD) delx2 = maxD;
        if (delx1 < -maxD) delx1 = -maxD;
        if (delx2 < -maxD) delx2 = -maxD;
        NSBezierPath *path = [NSBezierPath bezierPath];
        [path setLineWidth:0.25];
        [path moveToPoint:NSMakePoint(x1, y1)];
        [path curveToPoint:NSMakePoint(x3, y3)
                controlPoint1:NSMakePoint(x2a, y2a)
                controlPoint2:NSMakePoint(x2b, y2b)];
        y2a = (y2a < y1 ? y2a + thick : y2a - thick);
        y2b = (y2b < y3 ? y2b + thick : y2b - thick);
        x2a = x2a + delx1;
        x2b = x2b + delx2;
        [path curveToPoint:NSMakePoint(x1, y1)
                controlPoint1:NSMakePoint(x2b, y2b)
                controlPoint2:NSMakePoint(x2a, y2a)];
        [path closePath];
        [path fill];
}
/*-------------------------------------*/
- (void)PSCurve:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)x3 :(float)y3 :(float)width
{
    float ratio, addY2, addX, addY, x2a, y2a, x2b, y2b;
    ratio = (y3 - y1) / (x3 - x1);
    addY2 = (y2 - y1) / 3;
    addX = (x3 - x1) / 5;
    addY = addX * ratio;
    x2a = x2 - addX;
    y2a = y2 - addY + addY2;
    x2b = x2 + addX;
    y2b = y2 - addY + addY2;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path curveToPoint:NSMakePoint(x3, y3)
         controlPoint1:NSMakePoint(x2a, y2a)
         controlPoint2:NSMakePoint(x2b, y2b)];
    [path setLineWidth:width];
    [path stroke];

}
/*-------------------------------------*/
- (void)PSCurveArrow:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)x3 :(float)y3 :(float)width :(float)pSize
{
    float ratio, addY2, addX, addY, x2a, y2a, x2b, y2b;
    ratio = (y3 - y1) / (x3 - x1);
    addY2 = (y2 - y1) / 3;
    addX = (x3 - x1) / 5;
    addY = addX * ratio;
    x2a = x2 - addX;
    y2a = y2 - addY + addY2;
    x2b = x2 + addX;
    y2b = y2 - addY + addY2;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path curveToPoint:NSMakePoint(x3, y3)
         controlPoint1:NSMakePoint(x2a, y2a)
         controlPoint2:NSMakePoint(x2b, y2b)];
    [path setLineWidth:width];
    [path stroke];    if (x2 == x3 && y2 == y3) [self arrowhead: pSize/14.0 :x1 :y1 :x2 :y2];
    else [self arrowhead:pSize/14.0 :x2b :y2b :x3 :y3];
}
/*-------------------------------------*/
- (void)PSCurve5:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)x3 :(float)y3 :(float)x4 :(float)y4 :(float)x5 :(float)y5 :(float)width
{
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path curveToPoint:NSMakePoint(x3, y3)
         controlPoint1:NSMakePoint(x4, y4)
         controlPoint2:NSMakePoint(x5, y5)];
    [path setLineWidth:width];
    [path stroke];
}
/*-------------------------------------*/
- (void)PSCurve5Arrow:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)x3 :(float)y3 :(float)x4 :(float)y4 :(float)x5 :(float)y5 :(float)width :(float)pSize
{
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path curveToPoint:NSMakePoint(x3, y3)
         controlPoint1:NSMakePoint(x4, y4)
         controlPoint2:NSMakePoint(x5, y5)];
    [path setLineWidth:width];
    [path stroke];
    if (x2 == x3 && y2 == y3) [self arrowhead:pSize/14.0 :x1 :y1: x2 :y2];
    else [self arrowhead:pSize/14.0 :x5: y5: x3 :y3];
}
/*-------------------------------------*/
- (void)PSDrawNum:(float)x1 :(float)y1 :(int)num :(float)pSize :(int)font
{
    size_t len;
     CGGlyph buffer[6] = {0,0,0,0,0,0};
     float x1Pos = x1 - (pSize *.25);
     float y1Pos = y1;
     [self setMusicFont:pSize];
     if (num > 0) {
         if (num > 999) {
             len = 4;
             buffer[0] = tSArray[(int)(num / 1000)];
             num = num - ((num / 1000) * 1000);
             buffer[1] = tSArray[(int)(num / 100)];
             num = num - ((num / 100) * 100);
             buffer[2] = tSArray[(int)(num / 10)];
             buffer[3] =  tSArray[(int)(num % 10)];
         }
         else if (num > 99) {
             len = 3;
             buffer[0] = tSArray[(int)(num / 100)];
             num = num - ((num / 100) * 100);
             buffer[1] = tSArray[(int)(num  / 10)];
             buffer[2] =  tSArray[(int)(num % 10)];
         }
         
         else if (num > 9) {
             len = 2;
             buffer[0] = tSArray[(int)(num / 10)];
             buffer[1] =  tSArray[(int)(num % 10)];
         }
         else {
             len = 1;
             buffer[0] = tSArray[num];
             buffer[1] = 0;
         }
         [self placeMusicCharAt:buffer :len :x1Pos :y1Pos :pSize];
    }
}
/*-------------------------------------*/
- (void)PSDrawTS:(float)x1 :(float)y1 :(int)num :(int)type :(float)pSize :(int)font
{
    size_t len;
    CGGlyph buffer[4] = {0,0,0,0};
    float x1Pos;
    float y1Pos = y1 + (pSize / 4.0);
    float y2Pos = y1 - (pSize / 4.0);
    [self setMusicFont:pSize];
    if (num > 0) {
        if (num > 9) {
            x1Pos = x1 - (pSize / 4.0);
            len = 2;
            buffer[0] = tSArray[(int)(num / 10)];
            buffer[1] =  tSArray[(int)(num % 10)];
        }
        else {
                x1Pos = x1 - (pSize / 8.0);
                len = 1;
                buffer[0] = tSArray[num];
                buffer[1] = 0;
        }
        [self placeMusicCharAt:buffer :len :x1Pos :y1Pos :pSize];
    }
    if (type > 0) {
        if (type > 9) {
            x1Pos = x1 - (pSize / 4.0);
            len = 2;
            buffer[0] = tSArray[(int)(type / 10)];
            buffer[1] =  tSArray[(int)(type % 10)];
        }
        else {
            x1Pos = x1 - (pSize / 8.0);
            len = 1;
            buffer[0] = tSArray[type];
            buffer[1] = 0;
        }
        [self placeMusicCharAt:buffer :len :x1Pos :y2Pos :pSize];
    }
}
/*-------------------------------------*/
- (void)PSDrawTuplet:(float)x1 :(float)y1 :(float)pSize :(int)tValue
{
    [self setTupletFont:pSize];
    if (tValue < 10 ) {
        [self PSshowTupletAt:tValue :x1 - (pSize / 8.0)  :y1 - (pSize / 6.0) :pSize];
    }
    else {
        [self PSshowTupletAt:tValue :x1 - (pSize / 4.5) :y1 - (pSize / 6.0) :pSize];
    }
}
/*-------------------------------------*/

- (void)PSshowTupletAt:(int)value :(float)xPos :(float)yPos :(float)pSize
{
    CGGlyph localBuffer[3] = {0,0,0};
    size_t len = (value < 10 ? 1: 2);
    if (value < 10) localBuffer[0] = tupletArray[value];
    else {
        localBuffer[0] = tupletArray[value / 10];
        localBuffer[1] = tupletArray[value % 10];
    }
    if (len > 1) [self placeTupletCharsAt:localBuffer :len :xPos :yPos :pSize];
    else [self placeTupletCharsAt:localBuffer :len :xPos :yPos :pSize];
}
/*-------------------------------------*/
- (void)PSDrawRatio:(float)x1 :(float)y1 :(float)pSize :(int)tValue :(int)inTimeOf
{
    float xPos;
    float yPos = y1 - (pSize / 6 );
    if (tValue < 10) xPos = x1 - (pSize / 3);
    else xPos = x1 - (pSize / 2);
    [self setTupletFont:pSize];
    [self PSshowTupletAt:tValue :xPos :yPos :pSize];
    xPos = x1 - (pSize / 12.0);
    [self placeCharAt:":" :xPos :yPos :[NSFont fontWithName:@"Times-Italic" size:pSize/2.0]];
    [self setTupletFont:pSize];
    xPos = x1 + (pSize * .15);
    [self PSshowTupletAt:inTimeOf :xPos :yPos :pSize];
}
/*-------------------------------------*/
- (void)PSDrawNoteTuplet :(float)x1 :(float)y1 :(float)pSize :(int)tValue :(int)inTimeOf :(int)note1 :(int)note2
{
    float xPos;
    float yPos = y1 - (pSize / 6 );
    if (tValue < 10) xPos = x1 - (pSize *.45);
    else xPos = x1 - (pSize* .65);
    [self setTupletFont:pSize];
    [self PSshowTupletAt:tValue :xPos :yPos :pSize];
    xPos = x1 -  (pSize * .22);
    [self PSDrawSmallNote:xPos :yPos :pSize :note1];
    xPos = x1 - (pSize / 12.0);
    [self placeCharAt:":" :xPos :yPos :[NSFont fontWithName:@"Times-Italic" size:pSize/2.0]];
    [self setTupletFont:pSize];
    xPos = x1 + (pSize * .05);
    [self PSshowTupletAt:inTimeOf :xPos :yPos :pSize];
    if (inTimeOf < 10) xPos = x1 + (pSize * .3);
    else xPos = x1 = (pSize * .5);
    [self PSDrawSmallNote:xPos :yPos :pSize :note2];
}
/*-------------------------------------*/
- (void)PSDrawSmallNote:(float)xPos :(float)yPos :(float)pSize :(int)noteType
{
    CGGlyph wholeN[2] = {SCR_whole,0};
    CGGlyph halfN[2] = {SCR_hUp,0};
    CGGlyph quarterN[2] = {SCR_eUp,0};
    CGGlyph eighthN[2] = {SCR_qUp,0};
    CGGlyph sixteenN[2] = {SCR_sUp,0};
    CGGlyph thirtyN[2] = {SCR_tUp,0};
    CGGlyph sixtyN[2] = {SCR_xUp,0};

     yPos += (pSize * .1);
    switch (noteType) {
        case WHOLENOTE: [ self placeScriabinCharAt:wholeN :1 :xPos :yPos :pSize * .4]; break;
        case HALFNOTE: [self placeScriabinCharAt:halfN :1 :xPos :yPos :pSize * .4]; break;
        case QUARTERNOTE: [self placeScriabinCharAt:quarterN :1 :xPos :yPos :pSize * .4]; break;
        case EIGHTHNOTE: [self placeScriabinCharAt:eighthN :1 :xPos :yPos :pSize * .4]; break;
        case SIXTEENNOTE: [self placeScriabinCharAt:sixteenN :1 :xPos :yPos :pSize * .4]; break;
        case THIRTYNOTE: [self placeScriabinCharAt:thirtyN :1 :xPos :yPos :pSize *.4]; break;
        case SIXTYNOTE: [self placeScriabinCharAt:sixtyN :1 :xPos :yPos :pSize * .4]; break;
        default: [self placeScriabinCharAt:eighthN :1 :xPos :yPos :pSize * .4]; break;
    }
}
/*-------------------------------------*/
#define PSBRACK_END (pSize * .15)
#define PSTUPLET_LINE_WIDTH (pSize / 32.0)
/*-------------------------------------*/
- (void)PSTupletBracket:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(float)nWidth :(int)dir
{
    float centreX = x1 + ((x2 - x1) / 2);
    float centreY = y1 + ((y2 - y1) / 2);
    float ratio = (x2 - x1 != 0.0 ? (y2 - y1)/(x2 - x1) : 0.0);
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1 + (PSBRACK_END * (dir * -1)))];
    [path lineToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(centreX-nWidth,centreY-(nWidth * ratio))];
    [path moveToPoint:NSMakePoint(centreX+nWidth,centreY+(nWidth * ratio))];
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path lineToPoint:NSMakePoint(x2, y2 + (PSBRACK_END * (dir * -1)))];
    [path setLineWidth:PSTUPLET_LINE_WIDTH];
    [path stroke];
}
/*-------------------------------------*/
- (void)drawLine:(float)x1 :(float)y1 :(float)x2 :(float)y2
{
    [NSBezierPath strokeLineFromPoint:NSMakePoint(x1, y1) toPoint:NSMakePoint(x2,y2)];
}
/*-------------------------------------*/
- (void)drawLineWithWidth:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)width
{
    BOOL antiOn = calcAntialiasingOn();
    CGContextRef  ctx = [[NSGraphicsContext currentContext] CGContext];
    if (width <= 1.0 && [NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);
        NSBezierPath *path = [NSBezierPath bezierPath];
        x1 = ((float)(int)x1) + 0.5;
        x2 = ((float)(int)x2) + 0.5;
        y1 = ((float)(int)y1) + 0.5;
        y2 = ((float)(int)y2) + 0.5;
        [path moveToPoint:NSMakePoint(x1, y1)];
        [path lineToPoint:NSMakePoint(x2, y2)];
        [path setLineWidth:ANTIALIAS_WIDTH];
        [path stroke];
        CGContextSetShouldAntialias(ctx, 1);  // DISABLE FOR 10.1
    }
    else {
        NSBezierPath *path = [NSBezierPath bezierPath];
        [path setLineWidth:width];
        [path moveToPoint:NSMakePoint(x1, y1)];
        [path lineToPoint:NSMakePoint(x2, y2)];
        [path stroke];
    }

}
/*-------------------------------------*/
- (void)drawThinLine:(float)x1 :(float)y1 :(float)x2 :(float)y2
{
    CGContextRef  ctx = [[NSGraphicsContext currentContext] CGContext];
    if (ctx) {
        CGContextSetShouldAntialias(ctx, 0);  // DISABLE FOR 10.1
        y1 = ((float)(int)y1) + 0.5;
        y2 = ((float)(int)y2) + 0.5;
        x1 = ((float)(int)x1) + 0.5;
        x2 = ((float)(int)x2) + 0.5;
        NSBezierPath *path = [NSBezierPath bezierPath];
        [path moveToPoint:NSMakePoint(x1, y1)];
        [path lineToPoint:NSMakePoint(x2, y2)];
        [path setLineWidth:ANTIALIAS_WIDTH];
        [path stroke];
        CGContextSetShouldAntialias(ctx, 1);  // DISABLE FOR 10.1
    }
}
/*-------------------------------------*/
- (void)drawRLineWithWidth:(float)x1 :(float)y1 :(float)dx :(float)dy :(float)width
{
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:width];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path relativeLineToPoint:NSMakePoint(dx, dy)];
    [path stroke];
}
/*-------------------------------------*/
- (void)drawDoubleRLineWithWidth:(float)x1 :(float) y1 :(float)dx :(float)dy :(float)dx1 :(float)dy1 :(float)width
{
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:width];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path relativeLineToPoint:NSMakePoint(dx, dy)];
    [path relativeLineToPoint:NSMakePoint(dx1, dy1)];
    [path stroke];
}
/*-------------------------------------*/
- (void)PSDownArrow:(float)midX :(float)midY :(BOOL)selected
{
    midX += 0.5;
    midY  -= 7.0;
    if (selected) [[NSColor redColor] set];
    else [buttonColor set];
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(midX,midY)];
    [path relativeLineToPoint:NSMakePoint(-5.0, 10.0)];
    [path relativeLineToPoint:NSMakePoint(3.0, -3.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, 8.0)];
    [path relativeLineToPoint:NSMakePoint(4.0, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, -8.0)];
    [path relativeLineToPoint:NSMakePoint(3.0, 3.0)];
    [path relativeLineToPoint:NSMakePoint(-5.0, -10.0)];
    [path closePath];
    [path fill];
}
/************/
- (void)PSLeftArrow:(float)midX :(float)midY :(BOOL)selected
{
    midX -= 7.0;
    if (selected) [[NSColor redColor] set];
    else [buttonColor set];
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(midX,midY)];
    [path relativeLineToPoint:NSMakePoint(10.0, -5.0)];
    [path relativeLineToPoint:NSMakePoint(-3.0, 3.0)];
    [path relativeLineToPoint:NSMakePoint(8.0, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, 4.0)];
    [path relativeLineToPoint:NSMakePoint(-8.0, 0.0)];
    [path relativeLineToPoint:NSMakePoint(3.0, 3.0)];
    [path closePath];
    [path fill];
}
- (void)PSRightArrow:(float)midX :(float)midY :(BOOL)selected
{
    midX += 7.0;
    if (selected) [[NSColor redColor] set];
    else [buttonColor set];
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(midX,midY)];
    [path relativeLineToPoint:NSMakePoint(-10.0, -5.0)];
    [path relativeLineToPoint:NSMakePoint(3.0, 3.0)];
    [path relativeLineToPoint:NSMakePoint(-8.0, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, 4.0)];
    [path relativeLineToPoint:NSMakePoint(8.0, 0.0)];
    [path relativeLineToPoint:NSMakePoint(-3.0, 3.0)];
    [path closePath];
    [path fill];
}
/************/
/************/
- (void)PSBackArrow:(float)midX :(float)midY :(float)pSize
{
    float pDiv = pSize / 20.0;
    midX -= (5.0 * pDiv);
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(midX,midY)];
    [path relativeLineToPoint:NSMakePoint(10.0 * pDiv, -5.0 * pDiv)];
    [path relativeLineToPoint:NSMakePoint(-3.0 * pDiv, 3.0 * pDiv)];
    [path relativeLineToPoint:NSMakePoint(5.0 * pDiv, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, 4.0 * pDiv)];
    [path relativeLineToPoint:NSMakePoint(-5.0 * pDiv, 0.0)];
    [path relativeLineToPoint:NSMakePoint(3.0 * pDiv, 3.0 * pDiv)];
    [path closePath];
    [path stroke];
}

- (void)PSspikeAbove:(float)x1 :(float)y1 :(float)pSize
{
    float y = y1 - (pSize/6.5);
    float x = x1;

    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x,y)];
    [path lineToPoint:NSMakePoint(x + (pSize/16.0), y + (pSize/3.0))];
    [path lineToPoint:NSMakePoint(x, y + (pSize/3.0) - (pSize/16.0))];
    [path lineToPoint:NSMakePoint(x - (pSize/16.0), y + (pSize/3.0))];
    [path closePath];
    [path fill];
}
/*-------------------------------------*/
- (void)PSspikeBelow:(float)x1 :(float)y1 :(float)pSize
{
    float y = y1+(pSize/6.5);
    float x = x1;
     NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x,y)];
    [path lineToPoint:NSMakePoint(x + (pSize/16.0), y - (pSize/3.0))];
    [path lineToPoint:NSMakePoint(x, y - (pSize/3.0) + (pSize/16.0))];
    [path lineToPoint:NSMakePoint(x - (pSize/16), y - (pSize/3.0))];
    [path closePath];
    [path fill];
}
/*-------------------------------------*/
- (void)PSFillOval :(float)x :(float)y :(float)w :(float)h
{
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path appendBezierPathWithOvalInRect:NSMakeRect(x,y,w,h)];
    [path closePath];
    [path fill];
}
/*-------------------------------------*/
- (void)PSFillRectRounded:(NSRect)aRect :(float)radius
{
    NSBezierPath *path = [NSBezierPath bezierPathWithRoundedRect:aRect xRadius:radius yRadius:radius];
    [path closePath];
    [path fill];
}
/*-------------------------------------*/
- (void)PSFrameDashedRectWithWidth:(NSRect)theRect :(float)width
{
    [self PSSetDotted:24.0];
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path appendBezierPathWithRect:theRect];
    [path setLineWidth:width];
    [path closePath];
    [path stroke];
    [self PSSetSolid:24.0];
}
/*-------------------------------------*/
- (void)PSFrameDashedOvalWithWidth:(float)x :(float)y :(float)w :(float)h :(float)width
{
    [self PSSetDotted:24.0];
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path appendBezierPathWithOvalInRect:NSMakeRect(x,y,w,h)];
    [path setLineWidth:width];
    [path closePath];
    [path stroke];
    [self PSSetSolid:24.0];
}
/*-------------------------------------*/
- (void)PSFillRect:(NSRect)aRect
{
    NSBezierPath *path = [NSBezierPath bezierPathWithRect:aRect];
    [path closePath];
    [path fill];
}
/*-------------------------------------*/
- (void)PSFrameOval:(float)x :(float)y :(float)w :(float)h :(float)width
{
    NSBezierPath *path = [NSBezierPath bezierPathWithOvalInRect:CGRectMake(x,y,w,h)];
    [path setLineWidth:width];
    [path closePath];
    [path stroke];
}
/*-------------------------------------*/
- (void)PSFrameRect:(NSRect)rect
{
    NSBezierPath *path = [NSBezierPath bezierPathWithRect:rect];
    [path closePath];
    [path stroke];
}
/*-------------------------------------*/
- (void)PSFrameRectWithWidth:(NSRect)rect :(float)width
{
    NSBezierPath *path = [NSBezierPath bezierPathWithRect:rect];
    [path setLineWidth:width];
    [path closePath];
    [path stroke];
}
/*-------------------------------------*/
- (void)PSFrameRoundedRectWithWidth:(NSRect)rect :(float)width :(float)radius
{
    rect = CGRectInset(rect, width, width);
    NSBezierPath *path = [NSBezierPath bezierPathWithRoundedRect:rect xRadius:radius yRadius:radius];
    [[NSColor blackColor] set];
    [path setLineWidth:width];
    [path closePath];
    [path stroke];
}
/*-------------------------------------*/
- (void)PSFrameRectWithWidthRounded:(NSRect)rect :(float)width :(float)radius
{
    rect = CGRectInset(rect, width, width);
    NSBezierPath *path = [NSBezierPath bezierPathWithRoundedRect:rect xRadius:radius yRadius:radius];
    [[NSColor whiteColor] set];
    [path setLineWidth:width];
    [path closePath];
    [path stroke];
    [[NSColor colorWithCalibratedRed:0.5 green:0.5 blue:0.5 alpha:0.25] set];
    [path fill];
}
/*-------------------------------------*/
- (void)PSFillRectWithWidthRounded:(NSRect)rect :(float)width :(float)radius
{
    rect = CGRectInset(rect, width, width);
    NSBezierPath *path = [NSBezierPath bezierPathWithRoundedRect:rect xRadius:radius yRadius:radius];
    [[NSColor blueColor] set];
    [path setLineWidth:width];
    [path closePath];
    [path stroke];
    [[NSColor colorWithCalibratedRed:0.8 green:0.8 blue:1.0 alpha:0.25] set];
    [path fill];
}
/*-------------------------------------*/
- (void)PSDrawBartokPizz :(float)x :(float)y :(float)pSize
{
    float width = pSize / 3.0;
    float hWidth = width / 2.0;
    float lWidth = pSize / 24.0;
    [self PSFrameOval:x - hWidth : y - hWidth :width :width :lWidth];
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x, y)];
    [path lineToPoint:NSMakePoint(x, y + width)];
    [path setLineWidth:lWidth];
    [path stroke];
}
/*-------------------------------------*/
- (void)PSDrawDamp:(float)x :(float)y :(float)pSize
{
    float lWidth = pSize / 24.0 * 1.5;
    float circleWidth = pSize / 2.5;
    float hWidth = circleWidth / 2.0;
    float lineOff = pSize / 3.0;
    [self PSFrameOval:x - hWidth : y - hWidth :circleWidth :circleWidth :lWidth];
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x, y - lineOff)];
    [path lineToPoint:NSMakePoint(x, y + lineOff)];
    [path moveToPoint:NSMakePoint(x - lineOff, y)];
    [path lineToPoint:NSMakePoint(x + lineOff, y)];
    [path setLineWidth:lWidth];
    [path stroke];
}
/*-------------------------------------*/
- (void)PSDrawDampAll :(float)x :(float)y :(float)pSize
{
    float circleWidth = pSize / 1.5;
    float lWidth = pSize / 24.0 * 1.5;
    [self PSDrawDamp:x :y :pSize];
    [self PSFrameOval:x - (circleWidth * .5) :y - (circleWidth * .5) :circleWidth :circleWidth :lWidth];
}
/*-------------------------------------*/
- (void)PSDrawNail:(float)x :(float)y :(float)pSize
{
    float mult = pSize / 24.0;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x - (4.0 * mult), y - (2.0 * mult))];
    [path relativeCurveToPoint:NSMakePoint((8.0 * mult), 0.0)
        controlPoint1:NSMakePoint((1.0 * mult), (6.0 * mult))
        controlPoint2:NSMakePoint((7.0 * mult), (6.0 * mult))];
     [path relativeCurveToPoint:NSMakePoint((-8.0 * mult), 0.0)
        controlPoint1:NSMakePoint((-1.0 * mult), (3.0 * mult))
        controlPoint2:NSMakePoint((-7.0 * mult), (3.0 * mult))];
      [path closePath];
      [path setLineWidth:mult];
      [path stroke];
}
/*-------------------------------------*/
- (void)PSDrawNailPizz:(float)x :(float)y :(float)pSize
{
    float width = pSize / 3.0;
    float hWidth = width / 2.0;
    float lWidth = pSize / 24.0;
    [self PSFrameOval:x - hWidth : y - hWidth : width : width : lWidth];
    [self PSFillOval:x - lWidth : y - lWidth : lWidth * 2.0 : lWidth * 2.0];
}
/*-------------------------------------*/
- (void)PSDrawCrescNew:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)midY :(float)pSize
{
    float lThick = [PREFS crescLineThickness];
     NSBezierPath *path = [NSBezierPath bezierPath];
     [path moveToPoint:NSMakePoint(x2, y2)];
     [path lineToPoint:NSMakePoint(x1,y1)];
     [path lineToPoint:NSMakePoint(x2, y2-((y2-midY) * 2.0))];
     [path setLineWidth:pSize / lThick];
     [path stroke];
}
/*-------------------------------------*/
- (void)PSDrawCresc:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize
{
    float lThick = [PREFS crescLineThickness];
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x2, y2)];
    [path lineToPoint:NSMakePoint(x1,y1)];
    [path lineToPoint:NSMakePoint(x2, y1-(y2-y1))];
    [path setLineWidth:pSize / lThick];
    [path stroke];
}
/*-------------------------------------*/
- (void)PSDrawCrescNiente:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize
{
    float lThick = [[CONTROLLER getPreferences] crescLineThickness];
    float ovalWidth = pSize / 6.0;
    float halfWidth = ovalWidth / 2.0;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x2, y2)];
    [path lineToPoint:NSMakePoint(x1,y1)];
    [path lineToPoint:NSMakePoint(x2, y1-(y2-y1))];
    [path setLineWidth:pSize / lThick];
    [path stroke];
    [self PSFrameOval:x1-halfWidth : y1-halfWidth : ovalWidth : ovalWidth : pSize/lThick];
}
/*-------------------------------------*/
- (void)PSDrawCrescNienteNew:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)midY :(float)pSize
{
     float lThick = [[CONTROLLER getPreferences] crescLineThickness];
    float ovalWidth = pSize / 6.0;
    float halfWidth = ovalWidth / 2.0;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x2, y2)];
    [path lineToPoint:NSMakePoint(x1,y1)];
    [path lineToPoint:NSMakePoint(x2, y2-((y2-midY) * 2.0))];
    [path setLineWidth:pSize / lThick];
    [path stroke];
    [self PSFrameOval:x1-halfWidth : y1-halfWidth : ovalWidth : ovalWidth : pSize/lThick];
}
/*-------------------------------------*/
- (void)PSDrawHalfCresc:(float)x1 :(float)y1 :(float)yMid :(float)x2 :(float)y2 :(float)pSize
{
    float lThick = [[CONTROLLER getPreferences] crescLineThickness];
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x2, y2)];
    [path lineToPoint:NSMakePoint(x1, y1)];
    [path moveToPoint:NSMakePoint(x1, yMid - (y1-yMid))];
    [path lineToPoint:NSMakePoint(x2, yMid - (y2-yMid))];
    [path setLineWidth:pSize / lThick];
    [path stroke];
}
/*-------------------------------------*/
- (void)PSDrawHalfCrescNew:(float)x1 :(float) y1 :(float)y2 :(float)x2 :(float)y3 :(float)y4 :(float)pSize
{
    float lThick = [[CONTROLLER getPreferences] crescLineThickness];
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x2, y2)];
    [path lineToPoint:NSMakePoint(x1, y1)];
    [path moveToPoint:NSMakePoint(x1, y3)];
    [path lineToPoint:NSMakePoint(x2, y4)];
    [path setLineWidth:pSize / lThick];
    [path stroke];
}
/*-------------------------------------*/
- (float)getWidthForTrill:(int)whichFont :(float)pSize
{
    float width = pSize*.35;
    if (whichFont == OPUS_FONT) width = pSize * .19;
    else if (whichFont == PETRUCCI_FONT || whichFont == ENGRAVER_FONT || whichFont == SONATA_FONT || whichFont == SONATASTD_FONT) width = pSize * .339;
    else if (whichFont == INKPEN_FONT) width = pSize * .39;
    else if (whichFont == MAESTRO_FONT || whichFont == MAESTROWIDE_FONT || whichFont == BROADWAY_FONT) width = pSize * .285;
    else if (whichFont == JAZZ_FONT || whichFont == SWING_FONT) width = pSize * .555;
    else if (whichFont == VIENNA_FONT ) width = pSize * .21;
    else if (whichFont == BRAVURA_FONT ) width = pSize * .265 ;
    return width;
}
/*-------------------------------------*/
#define MAX_TRILL 1024
- (void)PSTrill:(float)x1 :(float)y1 :(float)x2 :(float)pSize :(int)font :(int)acc
{
    size_t len = 0;
    CGGlyph localBuffer[MAX_TRILL+1];
    float origX1 = x1;
    switch (acc) {
        case TRILL_DS:
            [self setMusicFont:pSize * .75];
            [self placeMusicCharAt:CGDSharp :1 :x1 :y1 + (pSize * .35) :pSize* .75]; break;
        case TRILL_SH:
            [self setMusicFont:pSize * .75];
            [self placeMusicCharAt:CGSharp :1 :x1 :y1 + (pSize * .5) :pSize* .75]; break;
        case TRILL_NAT:
            [self setMusicFont:pSize * .75];
            [self placeMusicCharAt:CGNatural :1 :x1 :y1 + (pSize * .5) :pSize* .75]; break;
        case TRILL_FL:
            [self setMusicFont:pSize * .75];
            [self placeMusicCharAt:CGFlat :1 :x1 :y1 + (pSize * .35) :pSize* .75]; break;
        case TRILL_DFL:
            [self setMusicFont:pSize * .75];
            [self placeMusicCharAt:CGDFlat :1 :x1 :y1 + (pSize * .35) :pSize* .75]; break;
        default: break;
    }
    [self setMusicFont:pSize];
    float width = [self getWidthForTrill:[self musicFont] :pSize];
    [self placeMusicCharAt:CGTrill :1 :x1 - (pSize/3.42) :y1 - (pSize/6.0) :pSize];
    if (x2 > x1) {
        while (x1 < x2 && len < MAX_TRILL) {
            localBuffer[len] = CGWiggle[0];
            x1 += width;
            len++;
        }
        localBuffer[len] = 0;
        [self placeMusicCharAt:localBuffer :len :origX1 + (pSize / 4.0) :y1 - (pSize / 12.0) :pSize];
    }
}
/*-------------------------------------*/
- (void)PSTrillEnd:(float)x1 :(float)y1 :(float)x2 :(float)pSize :(int)font
{
    size_t len = 0;
    CGGlyph localBuffer[MAX_TRILL+1];
    float origX1 = x1;
    [self setMusicFont:pSize];
    float width = [self getWidthForTrill:[self musicFont] :pSize];
    if (x2 > x1) {
        while (x1 < x2 && len < MAX_TRILL) {
            localBuffer[len] = CGWiggle[0];
            x1 += width;
            len++;
        }
        localBuffer[len] = 0;
        [self placeMusicCharsAt:localBuffer :len :origX1 :y1 - (pSize / 12.0) :pSize];
    }
}
/*-------------------------------------*/
- (void)PSOctavaAbove:(float)x1 :(float)y1 :(float)x2 :(float)pSize :(int)font
{
    float min = pSize / 2;
     if ([self musicFont] == OPUS_FONT ||
        [self musicFont] == INKPEN_FONT)
        [self setScriabin:pSize];
    else [self setMusicFont:pSize];
    [self placeMusicCharAt:CGOctA :1 :x1 + (pSize*-0.25) :y1 + (pSize*-0.2) :pSize];
    if (x2 - x1 > min) {
        x1 += min;
        NSBezierPath *path = [NSBezierPath bezierPath];
        [path setLineWidth:pSize / 48.0];
        [path moveToPoint:NSMakePoint(x1, y1)];
        do {
            [path relativeLineToPoint:NSMakePoint(6.0, 0.0)];
            [path relativeMoveToPoint:NSMakePoint(4.0, 0.0)];
            x1 += 10.0;
        } while (x1 < x2 - 10.0);
        [path lineToPoint:NSMakePoint(x2, y1)];
        [path relativeLineToPoint:NSMakePoint(0, pSize/-4.0)];
        [path stroke];
    }
}
/*-------------------------------------*/
- (void)PSOctavaAboveStart:(float)x1 :(float)y1 :(float)x2 :(float)pSize :(int)font
{
    float min = pSize / 2;
    if ([self musicFont] == OPUS_FONT ||
        [self musicFont] == INKPEN_FONT)
        [self setScriabin:pSize];
    else [self setMusicFont:pSize];
    [self placeMusicCharAt:CGOctA :1 :x1 + (pSize*-0.25) :y1 + (pSize*-0.2) :pSize];
    if (x2 - x1 > min) {
        x1 += min;
        NSBezierPath *path = [NSBezierPath bezierPath];
        [path setLineWidth:pSize / 48.0];
        [path moveToPoint:NSMakePoint(x1, y1)];
        do {
            [path relativeLineToPoint:NSMakePoint(6.0, 0.0)];
            [path relativeMoveToPoint:NSMakePoint(4.0, 0.0)];
            x1 += 10.0;
        } while (x1 < x2);
        [path stroke];
    }
}
/*-------------------------------------*/
- (void)PSOctavaAboveEnd:(float)x1 :(float)y1 :(float)x2 :(float)pSize
{
    float min = pSize / 2;
     if (x2 - x1 > min) {
         NSBezierPath *path = [NSBezierPath bezierPath];
         [path setLineWidth:pSize / 48.0];
         [path moveToPoint:NSMakePoint(x1, y1)];
         do {
             [path relativeLineToPoint:NSMakePoint(6.0, 0.0)];
             [path relativeMoveToPoint:NSMakePoint(4.0, 0.0)];
             x1 += 10.0;
         } while (x1 < x2 - 10.0);
         [path lineToPoint:NSMakePoint(x2, y1)];
         [path relativeLineToPoint:NSMakePoint(0, pSize/-4.0)];
         [path stroke];
     }
}
/*-------------------------------------*/
- (void)PSOctavaMiddle:(float)x1 :(float)y1 :(float)x2 :(float)pSize
{
    float min = pSize / 2;
    if (x2 - x1 > min) {
        NSBezierPath *path = [NSBezierPath bezierPath];
        [path setLineWidth:pSize / 48.0];
        [path moveToPoint:NSMakePoint(x1, y1)];
        do {
            [path relativeLineToPoint:NSMakePoint(6.0, 0.0)];
            [path relativeMoveToPoint:NSMakePoint(4.0, 0.0)];
            x1 += 10.0;
        } while (x1 < x2);
        [path stroke];
    }
}
/*-------------------------------------*/
/*-------------------------------------*/
- (void)PSOctavaBelow:(float)x1 :(float)y1 :(float)x2 :(float)pSize :(int)font
{
    float min = pSize / 2;
    if ([self musicFont] == OPUS_FONT || [self musicFont] == INKPEN_FONT)
        [self setScriabin:pSize];
    else [self setMusicFont:pSize];
    [self placeMusicCharAt:CGOctB: 1 :x1 + (pSize*-0.25) :y1 + (pSize*-0.2) :pSize];
    if (x2 - x1 > min) {
           x1 += min;
            NSBezierPath *path = [NSBezierPath bezierPath];
            [path setLineWidth:pSize / 48.0];
            [path moveToPoint:NSMakePoint(x1, y1)];
            while (x1 < x2 - 10.0) {
                [path relativeLineToPoint:NSMakePoint(6.0, 0.0)];
                [path relativeMoveToPoint:NSMakePoint(4.0, 0.0)];
                x1 += 10.0;
            }
            [path lineToPoint:NSMakePoint(x2, y1)];
            [path relativeLineToPoint:NSMakePoint(0, pSize/4.0)];
            [path stroke];
        }
}
/*-------------------------------------*/
- (void)PSOctavaBelowStart:(float)x1 :(float)y1 :(float)x2 :(float)pSize :(int)font
{
    float min = pSize / 2;
    if ([self musicFont] == OPUS_FONT || [self musicFont] == INKPEN_FONT)
        [self setScriabin:pSize];
    else [self setMusicFont:pSize];
    [self placeMusicCharAt:CGOctB: 1 :x1 + (pSize*-0.25) :y1 + (pSize*-0.2) :pSize];
    if (x2 - x1 > min) {
        x1 += min;
        NSBezierPath *path = [NSBezierPath bezierPath];
        [path setLineWidth:pSize / 48.0];
        [path moveToPoint:NSMakePoint(x1, y1)];
        while (x1 < x2) {
            [path relativeLineToPoint:NSMakePoint(6.0, 0.0)];
            [path relativeMoveToPoint:NSMakePoint(4.0, 0.0)];
            x1 += 10.0;
        }
        [path stroke];
    }
}
/*-------------------------------------*/
- (void)PSOctavaBelowEnd:(float)x1 :(float)y1 :(float)x2 :(float)pSize
{
    float min = pSize / 2;
    if (x2 - x1 > min) {
        NSBezierPath *path = [NSBezierPath bezierPath];
        [path setLineWidth:pSize / 48.0];
        [path moveToPoint:NSMakePoint(x1, y1)];
        while (x1 < x2 - 10.0) {
            [path relativeLineToPoint:NSMakePoint(6.0, 0.0)];
            [path relativeMoveToPoint:NSMakePoint(4.0, 0.0)];
            x1 += 10.0;
        }
        [path lineToPoint:NSMakePoint(x2, y1)];
        [path relativeLineToPoint:NSMakePoint(0, pSize/4.0)];
        [path stroke];
    }
}
/*-------------------------------------*/
- (void)PSFifteenAbove:(float)x1 :(float)y1 :(float)x2 :(float)pSize :(int)font
{
    float nextX = x1;
    float min = pSize *.65;
    [self setScriabin:pSize];
    [self placeMusicCharAt:CGFifteen :1 :x1 + (pSize*-0.35) :y1 + (pSize*-0.1) :pSize];
    if (x2 - nextX > min) {
        nextX += min;
        NSBezierPath *path = [NSBezierPath bezierPath];
        [path setLineWidth:pSize / 48.0];
        [path moveToPoint:NSMakePoint(x1, y1)];
        do {
            [path relativeLineToPoint:NSMakePoint(6.0, 0.0)];
            [path relativeMoveToPoint:NSMakePoint(4.0, 0.0)];
            x1 += 10.0;
        } while (x1 < x2 - 10.0);
        [path lineToPoint:NSMakePoint(x2, y1)];
        [path relativeLineToPoint:NSMakePoint(0, pSize/-4.0)];
        [path stroke];
    }
}
/*-------------------------------------*/
- (void)PSFifteenAboveStart:(float)x1 :(float)y1 :(float)x2 :(float)pSize :(int)font
{
    float nextX = x1;
    float min = pSize *.65;
    [self setScriabin:pSize];;
    [self placeMusicCharAt:CGFifteen :1 :x1 + (pSize*-0.35) :y1 + (pSize*-0.1) :pSize];
    if (x2 - nextX > min) {
        nextX += min;
        NSBezierPath *path = [NSBezierPath bezierPath];
        [path setLineWidth:pSize / 48.0];
        [path moveToPoint:NSMakePoint(x1, y1)];
        do {
            [path relativeLineToPoint:NSMakePoint(6.0, 0.0)];
            [path relativeMoveToPoint:NSMakePoint(4.0, 0.0)];
            x1 += 10.0;
        } while (x1 < x2);
        [path stroke];
    }
}
/*-------------------------------------*/
- (void)PSFifteenAboveEnd:(float)x1 :(float)y1 :(float)x2 :(float)pSize
{
    float nextX = x1;
    if (x2 > nextX) {
        NSBezierPath *path = [NSBezierPath bezierPath];
        [path setLineWidth:pSize / 48.0];
        [path moveToPoint:NSMakePoint(x1, y1)];
        do {
            [path relativeLineToPoint:NSMakePoint(6.0, 0.0)];
            [path relativeMoveToPoint:NSMakePoint(4.0, 0.0)];
            x1 += 10.0;
        } while (x1 < x2 - 10.0);
        [path lineToPoint:NSMakePoint(x2, y1)];
        [path relativeLineToPoint:NSMakePoint(0, pSize/-4.0)];
        [path stroke];
    }
}
/*-------------------------------------*/
- (void)PSFifteenBelow:(float)x1 :(float)y1 :(float)x2 :(float)pSize :(int)font
{
    float min = pSize *.65;
    float nextX = x1;
    [self setScriabin:pSize];;
    [self placeMusicCharAt:CGFifteen :1  :x1 + (pSize*-0.35) :y1 + (pSize*-0.1) :pSize];
    if (x2 - nextX > min) {
        nextX += min;
        NSBezierPath *path = [NSBezierPath bezierPath];
        [path setLineWidth:pSize / 48.0];
        [path moveToPoint:NSMakePoint(x1, y1)];
        while (x1 < x2 - 10.0) {
            [path relativeLineToPoint:NSMakePoint(6.0, 0.0)];
            [path relativeMoveToPoint:NSMakePoint(4.0, 0.0)];
            x1 += 10.0;
        }
        [path lineToPoint:NSMakePoint(x2, y1)];
        [path relativeLineToPoint:NSMakePoint(0, pSize/4.0)];
        [path stroke];
    }
}
/*-------------------------------------*/
- (void)PSFifteenBelowStart:(float)x1 :(float)y1 :(float)x2 :(float)pSize :(int)font
{
    float min = pSize *.65;
    float nextX = x1;
    [self setScriabin:pSize];
    [self placeMusicCharAt:CGFifteen :1 :x1 + (pSize*-0.35) :y1 + (pSize*-0.1) :pSize];
    if (x2 - nextX > min) {
        nextX += min;
        NSBezierPath *path = [NSBezierPath bezierPath];
        [path setLineWidth:pSize / 48.0];
        [path moveToPoint:NSMakePoint(x1, y1)];
        do {
            [path relativeLineToPoint:NSMakePoint(6.0, 0.0)];
            [path relativeMoveToPoint:NSMakePoint(4.0, 0.0)];
            x1 += 10.0;
        } while (x1 < x2);
        [path stroke];
    }
}
/*-------------------------------------*/
- (void)PSFifteenBelowEnd:(float)x1 :(float)y1 :(float)x2 :(float)pSize
{
    float nextX = x1;
    if (x2 > nextX) {
        NSBezierPath *path = [NSBezierPath bezierPath];
        [path setLineWidth:pSize / 48.0];
        [path moveToPoint:NSMakePoint(x1, y1)];
        do {
            [path relativeLineToPoint:NSMakePoint(6.0, 0.0)];
            [path relativeMoveToPoint:NSMakePoint(4.0, 0.0)];
            x1 += 10.0;
        } while (x1 < x2 - 10.0);
        [path lineToPoint:NSMakePoint(x2, y1)];
        [path relativeLineToPoint:NSMakePoint(0, pSize/4.0)];
        [path stroke];
    }
}
/*-------------------------------------*/
- (void)PSArpeggio:(float)x1 :(float)y1 :(float)y2 :(float)pSize :(int)font
{
    float height = pSize / 1.9;
    float yPos;
    int i, num;
    int wFont = [self musicFont];
    if (wFont == OPUS_FONT || wFont == INKPEN_FONT || wFont == BRAVURA_FONT)
        [self setScriabin:pSize];
    else [self setMusicFont:pSize];
    if (wFont == VIENNA_FONT) height = pSize *.65;
    x1 += (pSize*-.05);
    if (y2 > y1) {
        yPos = y1 + (pSize*-.05);
        num = (int)(((y2-y1)/height) + 1);
        for (i = 0; i < num; i++) {
            [self placeMusicCharAt:CGArp :1 :x1 :yPos :pSize];
            yPos += height;
        }
    }
    else {
        yPos = y2 + (pSize*-.05);
        num = (int)(((y1-y2)/height) + 1);
        for (i = 0; i < num; i++) {
             [self placeMusicCharAt:CGArp :1 :x1 :yPos :pSize];
            yPos += height;
        }
    }
}
/*-------------------------------------*/
- (void)PSSetDotted:(float)pSize
{
    CGFloat fPat[2] = {pSize / 4.0, pSize / 6.0};
    int dash = [PREFS dashDash];
    int gap = [PREFS dashGap];
    fPat[0] = pSize * (dash / 24.0);
    fPat[1] = pSize * (gap / 24.0);
    CGContextRef ctx = [[NSGraphicsContext currentContext] CGContext];
    CGContextSetLineDash(ctx, 1.0, fPat, 2);
}
/*-------------------------------------*/
- (void)PSSetSolid:(float)pSize
{
    CGFloat fPat[2] = {0.0, 0.0};
    CGContextRef ctx = [[NSGraphicsContext currentContext] CGContext];
    CGContextSetLineDash(ctx, 1.0, fPat, 0);
}
/*-------------------------------------*/
/*-------------------------------------*/
- (void)PSMeasureRest:(float)x1 :(float)y1 :(float)x2 :(float)pSize :(int)num :(int)font
{
    NSBezierPath *path2;
    register int i;
    int nValue;
    float width, centreX;
    char string[4];
    CGGlyph buffer[6] = {0,0,0,0,0,0};
    sprintf((char *)string, "%d", num);
    for (i = 0; i < strlen(string); i++) {
        nValue = string[i] - '0';
        buffer[i] = (CGGlyph)(tSArray[nValue]);
   }
    if (num >= 100) width = 1.15 * pSize;
    else if (num >= 10) width = .8 * pSize;
    else width = .55 * pSize;
    centreX = x1 + ((x2-x1)/2);
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:(pSize / 24.0)];
    [path moveToPoint:NSMakePoint(x1, y1 - (pSize / 4.0))];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize / 2.0)];
    [path moveToPoint:NSMakePoint(x2, y1 - (pSize / 4.0))];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize / 2.0)];
    [path stroke];
    path2 = [NSBezierPath bezierPath];
    [path2 setLineWidth:(pSize / 4.0)];
    if (num == 0) {
        [path2 moveToPoint:NSMakePoint(x1, y1)];
        [path2 lineToPoint:NSMakePoint(x2, y1)];
        [path2 stroke];
    }
    else {
        [path2 moveToPoint:NSMakePoint(x1, y1)];
        [path2 lineToPoint:NSMakePoint(centreX - width/2.0, y1)];
        [path2 moveToPoint:NSMakePoint(centreX + width/2.0, y1)];
        [path2 lineToPoint:NSMakePoint(x2, y1)];
        [path2 stroke];
        [self setMusicFont:pSize];
        [self placeMusicCharsAt:buffer :strlen(string) :centreX - (width/2.0) + (pSize/12.0) :y1 :pSize];
    }
}
/*-------------------------------------*/
- (void)PSStartArrow:(float)left :(float)top :(float)bottom
{
    NSBezierPath *path2 = [NSBezierPath bezierPath];
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:2.0];
    [path moveToPoint:NSMakePoint(left, top)];
    [path lineToPoint:NSMakePoint(left, bottom)];
    [path stroke];
    [path2 setLineWidth:1.0];
    [path2 moveToPoint:NSMakePoint(left, ((top-bottom) / 2.0) + bottom + 5.0)];
    [path2 relativeLineToPoint:NSMakePoint(10.0, 0.0)];
    [path2 relativeLineToPoint:NSMakePoint(0.0, 2.5)];
    [path2 relativeLineToPoint:NSMakePoint(7.5, -7.5)];
    [path2 relativeLineToPoint:NSMakePoint(-7.5, -7.5)];
    [path2 relativeLineToPoint:NSMakePoint(0.0, 2.5)];
    [path2 relativeLineToPoint:NSMakePoint(-10.0, 0.0)];
    [path2 closePath];
    [path2 fill];
}
/*-------------------------------------*/
- (void)PSEndArrow:(float)right :(float)top :(float)bottom
{
    NSBezierPath *path2 = [NSBezierPath bezierPath];
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:2.0];
    [path moveToPoint:NSMakePoint(right, top)];
    [path lineToPoint:NSMakePoint(right, bottom)];
    [path stroke];
    [path2 setLineWidth:1.0];
    [path2 moveToPoint:NSMakePoint(right, ((top-bottom) / 2.0) + bottom + 5.0)];
    [path2 relativeLineToPoint:NSMakePoint(-10.0, 0.0)];
    [path2 relativeLineToPoint:NSMakePoint(0.0, 2.5)];
    [path2 relativeLineToPoint:NSMakePoint(-7.5, -7.5)];
    [path2 relativeLineToPoint:NSMakePoint(7.5, -7.5)];
    [path2 relativeLineToPoint:NSMakePoint(0.0, 2.5)];
    [path2 relativeLineToPoint:NSMakePoint(10.0, 0.0)];
    [path2 closePath];
    [path2 fill];
}
/*-------------------------------------*/
- (void)PSContinueArrow:(float)left :(float)top :(float)bottom
{
    NSBezierPath *path2 = [NSBezierPath bezierPath];
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:2.0];
    [path moveToPoint:NSMakePoint(left, top)];
    [path lineToPoint:NSMakePoint(left, bottom)];
    [path stroke];
    [path2 setLineWidth:1.0];
    [path2 moveToPoint:NSMakePoint(left, ((top-bottom) / 2.0) + bottom + 5.0)];
    [path2 relativeLineToPoint:NSMakePoint(10.0, 0.0)];
    [path2 relativeLineToPoint:NSMakePoint(0.0, 2.5)];
    [path2 relativeLineToPoint:NSMakePoint(7.5, -7.5)];
    [path2 relativeLineToPoint:NSMakePoint(-7.5, -7.5)];
    [path2 relativeLineToPoint:NSMakePoint(0.0, 2.5)];
    [path2 relativeLineToPoint:NSMakePoint(-10.0, 0.0)];
    [path2 relativeLineToPoint:NSMakePoint(0.0, 10.0)];
    [path2 relativeLineToPoint:NSMakePoint(-10.0, 0.0)];
    [path2 relativeLineToPoint:NSMakePoint(0.0, 2.5)];
    [path2 relativeLineToPoint:NSMakePoint(-7.5, -7.5)];
    [path2 relativeLineToPoint:NSMakePoint(7.5, -7.5)];
    [path2 relativeLineToPoint:NSMakePoint(0.0, 2.5)];
    [path2 relativeLineToPoint:NSMakePoint(10.0, 0.0)];
    [path2 closePath];
    [path2 fill];
}

/*-------------------------------------*/
- (void)drawControlPoint:(float)xPos :(float)yPos :(float)pSize
{
    NSRect aRect = NSMakeRect(xPos - (pSize/12.0), yPos - (pSize/12.0), pSize / 6.0, pSize / 6.0);
    [[NSColor lightGrayColor] set];
    [NSBezierPath strokeRect:aRect];
    [nathanColor set];
    [NSBezierPath fillRect:aRect];
}
/*-------------------------------------*/
- (void)clearControlPoint:(float)xPos :(float)yPos :(float)pSize
{
}
/*-------------------------------------*/
- (void)PSDrawTrem:(float)x1 :(float)y1 :(float)pSize :(int)num
{
    register int i;
    NSRect aRect;
    NSBezierPath *path = [NSBezierPath bezierPath];
    if (num < 5) {
        [path moveToPoint:NSMakePoint(x1 - (pSize / 6.0), y1 + (pSize / 8.0))];
        for (i = 0; i < num; i++) {
            [path relativeMoveToPoint:NSMakePoint(0.0, pSize / -6.0)];
            [path relativeLineToPoint:NSMakePoint(pSize / 3.0, pSize / 6.0)];
            [path relativeLineToPoint:NSMakePoint(0.0, pSize / -10.0)];
            [path relativeLineToPoint:NSMakePoint(pSize / -3.0, pSize / -6.0)];
            [path relativeLineToPoint:NSMakePoint(0.0, pSize / 10.0)];
        }
        [path fill];
    }
    else if (num == 5) {
         [path setLineWidth:(pSize / 24.0)];
         [path moveToPoint:NSMakePoint(x1 - (pSize / 8.0), y1 - (pSize / 8.0))];
         [path relativeLineToPoint:NSMakePoint((pSize / 4.0), pSize / 4.0)];
         [path moveToPoint:NSMakePoint(x1 - (pSize / 8.0), y1 + (pSize / 8.0))];
         [path relativeLineToPoint:NSMakePoint((pSize / 4.0), pSize / -4.0)];
         [path stroke];
    }
    else if (num == 6) {
        [path setLineWidth:(pSize / 24.0)];
        [path appendBezierPathWithOvalInRect:NSMakeRect(x1 - (pSize / 8.0),y1 - (pSize / 8.0), (pSize / 4.0) ,(pSize / 4.0))];
        [path stroke];
    }
    else if (num == 7) {
        [path setLineWidth:(pSize / 24.0)];
        aRect = NSMakeRect(x1 - (pSize / 8.0),y1 - (pSize / 8.0), (pSize / 4.0) ,(pSize / 4.0));
        [NSBezierPath strokeRect:aRect];
    }
    else if (num == 8) {
        [path moveToPoint:NSMakePoint(x1, y1 + (pSize / 24.0 * 5.5))];
        [path setLineWidth:(pSize / 48.0)];
        [path relativeMoveToPoint:NSMakePoint((pSize / 24.0 * -4.5), (pSize / 24.0 * 0.9))];
        
        [path relativeCurveToPoint:NSMakePoint((pSize / 24.0 * 5.85), (pSize / 24.0 * -4.95))
                     controlPoint1:NSMakePoint((pSize / 24.0 * 0.9), (pSize / 24.0 * -2.7))
                     controlPoint2:NSMakePoint((pSize / 24.0 * 5.4), (pSize / 24.0 * -4.95))];
        
        [path relativeLineToPoint:NSMakePoint((pSize / 24.0 * -7.2), (pSize / 24.0 * -5.4))];
        
        [path relativeCurveToPoint:NSMakePoint((pSize / 24.0 * 9.9), (pSize / 24.0 * -3.6))
                     controlPoint1:NSMakePoint((pSize / 24.0 * 3.6), (pSize / 24.0 * 0.45))
                     controlPoint2:NSMakePoint((pSize / 24.0 * 7.3), (pSize / 24.0 * -0.9))];
        
        [path relativeCurveToPoint:NSMakePoint((pSize / 24.0 * -5.85), (pSize / 24.0 * 4.95))
                     controlPoint1:NSMakePoint((pSize / 24.0 * -0.9), (pSize / 24.0 * 2.7))
                     controlPoint2:NSMakePoint((pSize / 24.0 * -5.4), (pSize / 24.0 * 4.95))];
        
        [path relativeLineToPoint:NSMakePoint((pSize / 24.0 * 7.2), (pSize / 24.0 * 5.4))];
        
        [path relativeCurveToPoint:NSMakePoint((pSize / 24.0 * -9.9), (pSize / 24.0 * 3.6))
                     controlPoint1:NSMakePoint((pSize / 24.0 * -3.6), (pSize / 24.0 * -0.45))
                     controlPoint2:NSMakePoint((pSize / 24.0 * -7.2), (pSize / 24.0 * 0.9))];
        [path closePath];
        [path fill];
        }
}
/*-------------------------------------*/
- (void)PSKillFwdBox:(float)x :(float)y :(float)w :(float)h :(float)pSize
{
    float extend = (pSize / 4.8);
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:3.0];
    NSFrameRectWithWidth(NSMakeRect(x - extend, y, w+extend, h), pSize / 12.0);
    [path moveToPoint:NSMakePoint(x,y)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize / -2.0)];
    [path moveToPoint:NSMakePoint(x,y+h+12.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize / 2)];
    [path stroke];
}
/*-------------------------------------*/
- (void)PSFwdBox:(float)x :(float)y :(float)w :(float)h :(float)pSize
{
    float extend = (pSize / 4.8);
    float arrow = (pSize / 6.0);
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:1.0];
    NSFrameRectWithWidth(NSMakeRect(x - extend, y, w+extend, h), pSize / 12.0);
    [path moveToPoint:NSMakePoint(x,y)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize / -4.0)];
    [path relativeLineToPoint:NSMakePoint(pSize / 2.0, 0.0)];
    [path relativeLineToPoint:NSMakePoint(-arrow, arrow)];
    [path relativeLineToPoint:NSMakePoint(arrow, -arrow)];
    [path relativeLineToPoint:NSMakePoint(-arrow, -arrow)];
    [path stroke];

}
/*-------------------------------------*/
- (void)PSLFwdBeat:(float)x :(float)y :(float)bPos :(float)pSize
{
    char bStr[12];
    float xpos = x - (pSize / 4.8);
    CGRect bRect = CGRectMake(xpos, y, 48.0, 18.0);
    sprintf((char *)bStr, "%.3f", bPos);
    [[NSColor whiteColor] set];
    [self PSFillRect:bRect];
    [[NSColor brownColor] set];
    [self PSFrameRectWithWidth:bRect :1.0];
    [[NSColor blackColor] set];
    [self placeCharAt:(char *)bStr :xpos + 2.0 :y + 2.0 :[NSFont fontWithName:@"Helvetica" size:10.0]];
}
/*-------------------------------------*/
- (void)PSGFwdBeat:(float)x :(float)y :(float)bPos :(float)pSize
{
    char bStr[12];
    float xpos = x - (pSize / 4.8);
    NSRect bRect = NSMakeRect(xpos, y, 36.0, 12.0);
    NSRect bRect2 = NSMakeRect(xpos + 36.0 , y, 36.0, 12.0);
    sprintf((char *)bStr, "%.3f", bPos);
    [[NSColor whiteColor] set];
    NSRectFill(bRect);
    [[NSColor lightGrayColor] set];
    NSRectFill(bRect2);
    [darkGreenColor set];
    NSFrameRectWithWidth(bRect, 1.0);
    [[NSColor blackColor] set];
    [self placeCharAt:(char *)bStr :xpos + 2.0 :y + 2.0 :[NSFont fontWithName:@"Helvetica" size:10.0]];
}
/*-------------------------------------*/
- (void)PSPFwdBeat:(float)x :(float)y :(float)bPos :(float)pSize
{
    char bStr[12];
     float xpos = x - (pSize / 4.8);
     NSRect bRect = NSMakeRect(xpos, y, 36.0, 12.0);
     NSRect bRect2 = NSMakeRect(xpos + 36.0 , y, 36.0, 12.0);
     sprintf((char *)bStr, "%.3f", bPos);
     [[NSColor whiteColor] set];
     NSRectFill(bRect);
     NSRectFill(bRect2);
     [[NSColor redColor] set];
     NSFrameRectWithWidth(bRect, 1.0);
     NSFrameRectWithWidth(bRect2, 1.0);
     [self placeCharAt:"PFWD" : xpos + 36.0 + 2.0 :y + 2.0 :[NSFont fontWithName:@"Helvetica" size:10.0]];
     [[NSColor blackColor] set];
     [self placeCharAt:(char *)bStr :xpos + 2.0 :y + 2.0 :[NSFont fontWithName:@"Helvetica" size:10.0]];
}
/*-------------------------------------*/
- (void)PSKillFwdBeat:(float)x :(float)y :(float)bPos :(float)pSize
{
    char bStr[12];
    float xpos = x - (pSize / 4.8);
    NSRect bRect = NSMakeRect(xpos, y, 36.0, 12.0);
    NSRect bRect2 = NSMakeRect(xpos + 36.0 , y, 36.0, 12.0);
    sprintf((char *)bStr, "%.3f", bPos);
    [[NSColor whiteColor] set];
    NSRectFill(bRect);
    NSRectFill(bRect2);
    [[NSColor redColor] set];
    NSFrameRectWithWidth(bRect, 1.0);
    NSFrameRectWithWidth(bRect2, 1.0);
    [self placeCharAt:"KILL" : xpos + 36.0 + 2.0 :y + 2.0 :[NSFont fontWithName:@"Helvetica" size:10.0]];
    [[NSColor blackColor] set];
    [self placeCharAt:(char *)bStr :xpos + 2.0 :y + 2.0 :[NSFont fontWithName:@"Helvetica" size:10.0]];
}

/*-------------------------------------*/
- (void)PSFwdBeat:(float)x :(float)y :(float)bPos :(float)pSize
{
     char bStr[12];
    float xpos = x - (pSize / 4.8);
    NSRect bRect = NSMakeRect(xpos, y, 36.0, 12.0);
    NSRect bRect2 = NSMakeRect(xpos + 36.0 , y, 36.0, 12.0);
    sprintf((char *)bStr, "%.3f", bPos);
    [[NSColor whiteColor] set];
    NSRectFill(bRect);
    NSRectFill(bRect2);
    [[NSColor blueColor] set];
    NSFrameRectWithWidth(bRect, 1.0);
    NSFrameRectWithWidth(bRect2, 1.0);
    [self placeCharAt:"GFWD" : xpos + 36.0 + 2.0 :y + 2.0 :[NSFont fontWithName:@"Helvetica" size:10.0]];
    [[NSColor blackColor] set];
    [self placeCharAt:(char *)bStr :xpos + 2.0 :y + 2.0 :[NSFont fontWithName:@"Helvetica" size:10.0]];
}
/*-------------------------------------*/
- (void)PSMaxBox:(float)x :(float)y :(float)w :(float)h :(float)pSize
{
    float extend = (pSize / 4.8);
    float arrow = (pSize / 6.0);
    float inletH = (pSize / 8.0);
    float inletW = (pSize / 2.4);
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:pSize / 24.0];
    NSFrameRect(NSMakeRect(x - extend, y, w+extend, h));
    NSRectFill(NSMakeRect(x - extend, y, inletW, inletH));
    NSRectFill(NSMakeRect(x - extend, y+h-inletH, inletW, inletH));
    [path moveToPoint:NSMakePoint(x,y)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize / -2.0)];
    [path relativeLineToPoint:NSMakePoint(-arrow, arrow)];
    [path relativeLineToPoint:NSMakePoint(arrow, -arrow)];
    [path relativeLineToPoint:NSMakePoint(arrow, arrow)];
    [path stroke];
}
// HERE
/*-------------------------------------*/
- (void)PSUpArrowHead:(float)x1 :(float)y1 :(float)pSize
{
    float scale = (pSize / 16.0);
    [self arrowhead:scale :x1 :y1 - pSize :x1 :y1 - (pSize / 6.0)];
}
/*-------------------------------------*/
- (void)PSDownArrowHead:(float)x1 :(float)y1 :(float)pSize
{
    float scale = (pSize / 16.0);
    [self arrowhead:scale : x1 : y1 + pSize : x1 : y1 + (pSize / 6.0)];
}
/*-------------------------------------*/
- (void)arrowhead:(float)pscale :(float)fromX :(float)fromY :(float)x1 :(float)y1
{
    float angle;
    NSAffineTransform *t = [NSAffineTransform transform];
    angle = atan2((y1-fromY),(x1-fromX));
    NSBezierPath *path = [NSBezierPath bezierPath];
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [t scaleBy:pscale];
    [path moveToPoint:NSMakePoint(0.0,0.0)];
    [path relativeLineToPoint:NSMakePoint(-1.0, 2.0)];
    [path relativeLineToPoint:NSMakePoint(7.0, -2.0)];
    [path relativeLineToPoint:NSMakePoint(-7.0, -2.0)];
    [path relativeLineToPoint:NSMakePoint(1.0, 2.0)];
    [path closePath];
    NSBezierPath *path2 = [t transformBezierPath:path];
    [path2 fill];
}
/*-------------------------------------*/
- (void)arrowheadWide:(float)pscale :(float)fromX :(float)fromY :(float)x1 :(float)y1
{
     float angle;
      NSAffineTransform *t = [NSAffineTransform transform];
      angle = atan2((y1-fromY),(x1-fromX));
      NSBezierPath *path = [NSBezierPath bezierPath];
      [t translateXBy:x1 yBy:y1];
      [t rotateByRadians:angle];
      [t scaleBy:pscale];
      [path moveToPoint:NSMakePoint(0.0,0.0)];
      [path relativeLineToPoint:NSMakePoint(-0.0, 3.0)];
      [path relativeLineToPoint:NSMakePoint(7.0, -3.0)];
      [path relativeLineToPoint:NSMakePoint(-7.0, -3.0)];
      [path relativeLineToPoint:NSMakePoint(0.0, 3.0)];
      [path closePath];
      NSBezierPath *path2 = [t transformBezierPath:path];
      [path2 fill];
}
/*-------------------------------------*/
/*-------------------------------------*/
#define TITLE_TEXT_OFF (pSize * 1.85)
#define TITLE_EXTRA 2.0
/*-------------------------------------*/
- (void)PSDrawTitle :(float)x1 :(float)y1 :(float)x2 :(float)pSize :(NSString *)text :(float)beatPos
{
    char bStr[12];
    NSFont *font = [NSFont fontWithName:@"Helvetica" size:pSize/2.0];
    NSRect bRect = NSMakeRect(x1, y1, x2-x1, pSize / 2.0);
    float convBeat = roundThree(beatPos);
    sprintf((char *)bStr, "%.3f", convBeat);
    [[NSColor whiteColor] set];
    NSRectFill(bRect);
    [[NSColor blackColor] set];
    NSFrameRect(bRect);
    bRect.size.width = pSize * 1.75;
    NSFrameRect(bRect);
    [self placeCharAt:(char *)bStr :x1 + (pSize / 12.0) :y1 + (pSize / 12.0) :font];
    [[NSColor blueColor] set];
    [self placeCharAt:(char *)[text UTF8String] :x1 + TITLE_TEXT_OFF :y1 + (pSize / 12.0) :font];
    [[NSColor blackColor] set];
}
/*-------------------------------------*/
- (void)PSDrawTitle2 :(float)x1 :(float)y1 :(float)pSize :(NSString *)text :(float)beatPos
{
     char bStr[12];
    NSFont *font = [NSFont fontWithName:@"Helvetica" size:pSize/2.0];
    float width = [CONTROLLER widthOfString:font :[NSString stringWithString:text]];
    float convBeat = roundThree(beatPos);
    NSRect bRect = NSMakeRect(x1, y1, width + TITLE_TEXT_OFF + TITLE_EXTRA, pSize / 2.0);
    sprintf((char *)bStr, "%.3f", convBeat);
    [[NSColor whiteColor] set];
    NSRectFill(bRect);
    [[NSColor blackColor] set];
    NSFrameRect(bRect);
    [self placeCharAt:(char *)bStr :x1 + (pSize / 12.0) :y1 + (pSize / 12.0) :font];
    [[NSColor blueColor] set];
    [self placeCharAt:(char *)[text UTF8String] :x1 + TITLE_TEXT_OFF :y1 + (pSize / 12.0) :font];
    [[NSColor blackColor] set];
}
/*-------------------------------------*/
- (void)PSDrawBeatDuration:(NSPoint)endPoint :(float)bpfDuration :(float)pSize
{
    char bStr[12];
    NSFont *font = [NSFont fontWithName:@"Helvetica" size:pSize/2.0];
    NSRect bRect;
    float width, x1, y1;
    float convBeat = roundThree(bpfDuration);
    sprintf((char *)bStr, "%.3f", convBeat);
    width = [CONTROLLER widthOfString:font :[NSString stringWithCString:(char *)bStr encoding:NSUTF8StringEncoding]];
    x1 = endPoint.x - (width * 1.33);
    y1 = endPoint.y - (pSize / 2.0);
    bRect = NSMakeRect(x1, y1, width * 1.33, pSize / 2.0);
    [[NSColor blackColor] set];
    NSFrameRect(bRect);
    [self placeCharAt:(char *)bStr :x1 + 2.0 :y1 :font];
}
/*-------------------------------------*/
- (void)PSDrawBpfID:(NSRect)theRect :(float)pSize :(int)bpfID
{
    char bStr[12];
    NSFont *font = [NSFont fontWithName:@"Helvetica" size:pSize/3.0];
    sprintf((char *)bStr, "%d", bpfID);
    [[NSColor grayColor] set];
    [self placeCharAt:(char *)bStr :theRect.origin.x + 1.0 :CGRectGetMaxY(theRect)-(pSize/3.0) :font];
    [[NSColor blackColor] set];
}
/*-------------------------------------*/
- (void)PSMaxBeat:(float)x :(float)y :(float)bPos :(float)pSize
{
    char bStr[12];
    CGRect bRect = CGRectMake(x,y, pSize * 1.75, pSize / 2.0);
    sprintf((char *)bStr, "%.3f", bPos);
    [[NSColor whiteColor] set];
    [self PSFillRect:bRect];
    [[NSColor blackColor] set];
    [self PSFrameRectWithWidth:bRect :pSize / 24.0];
    [self placeCharAt:(char *)bStr :x + (pSize / 12.0) :y + (pSize / 12.0) :[NSFont fontWithName:@"Helvetica" size:pSize/2.0]];
}
/// HERE
/*-------------------------------------*/
- (void)PSArrowLine:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(float)width
{
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1,y1)];
    [path lineToPoint:NSMakePoint(x2,y2)];
    [path setLineWidth:width];
    [path stroke];
    [self arrowhead:pSize/18.0 :x1 :y1 :x2 :y2];
}
/*-------------------------------------*/
- (void)PSRevArrowLine:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(float)width
{
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1,y1)];
    [path lineToPoint:NSMakePoint(x2,y2)];
    [path setLineWidth:width];
    [path stroke];
    [self arrowhead:pSize/18.0 : x2 : y2 : x1 : y1];
}
/*-------------------------------------*/
- (void)PSDoubleArrowLine:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(float)width
{
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1,y1)];
    [path lineToPoint:NSMakePoint(x2,y2)];
    [path setLineWidth:width];
    [path stroke];
    [self arrowhead:pSize/18.0 : x1 : y1 : x2 : y2];
    [self arrowhead:pSize/18.0 : x2 : y2 : x1 : y1];
}
/*-------------------------------------*/
// includes an extra wiggle for overlap with the arrowhead
- (void)PSGlissPlus:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(int)font
{
    int i;
    float angle;
    float width = [self getWidthForTrill:[self musicFont] :pSize / 2.0];
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    size_t len;
    CGGlyph localBuffer[MAX_TRILL + 1];
    NSAffineTransform *t = [NSAffineTransform transform];
    [self setMusicFont:pSize/2.0];
    angle = atan2((y2-y1),(x2-x1));
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [t concat];
    len = iRound(aLength / width);
    if (len > MAX_TRILL) len = MAX_TRILL;
    for (i = 0; i < len; i++) localBuffer[i] = CGWiggle[0];
    localBuffer[len] = CGWiggle[0];
    localBuffer[len+1] = CGWiggle[0];
    localBuffer[len+2] = 0;
    [self placeMusicCharAt:localBuffer :len :0.0 :0.0 :pSize/2.0];
    [t invert];
    [t concat];
    NSBezierPath *path = [NSBezierPath bezierPath];
    NSAffineTransform *t2 = [NSAffineTransform transform];
    [t2 translateXBy:x2 yBy:y2];
    [t2 rotateByRadians:angle];
    [t2 scaleBy:pSize / 18.0];
    [path moveToPoint:NSMakePoint(0.0,pSize * 0.03)];
    [path relativeLineToPoint:NSMakePoint(-1.0, 2.0)];
    [path relativeLineToPoint:NSMakePoint(7.0, -2.0)];
    [path relativeLineToPoint:NSMakePoint(-7.0, -2.0)];
    [path relativeLineToPoint:NSMakePoint(1.0, 2.0)];
    [path closePath];
    NSBezierPath *path2 = [t2 transformBezierPath:path];
    [path2 fill];
}
/*-------------------------------------*/
- (void)PSGliss:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(int)font
{
    int i;
    float angle;
    float width = [self getWidthForTrill:[self musicFont] :pSize / 2.0];
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    size_t len;
    CGGlyph localBuffer[MAX_TRILL + 1];
    NSAffineTransform *t = [NSAffineTransform transform];
    [self setMusicFont:pSize/2.0];
    angle = atan2((y2-y1),(x2-x1));
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [t concat];
    len = (int)(aLength / width);
    if (len > MAX_TRILL) len = MAX_TRILL;
    for (i = 0; i < len; i++) localBuffer[i] = CGWiggle[0];
    localBuffer[len] = 0;
    [self placeMusicCharAt:localBuffer :len :0.0 :0.0 :pSize/2.0];
    [t invert];
    [t concat];
}
/*-------------------------------------*/
- (void)PSGlissArrow:(float)x1 :(float)y1 :(float) x2 :(float)y2 :(float)pSize :(int)font
{
    [self PSGlissPlus:x1 :y1 :x2 :y2 :pSize :font];
}
/*-------------------------------------*/
- (void)PSBracketSingle:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(float)width
{
    float angle;
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    NSBezierPath *path2;
    angle = atan2((y2-y1),(x2-x1));
    NSBezierPath *path = [NSBezierPath bezierPath];
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [path moveToPoint:NSMakePoint(0.0, 0.0)];
    [path relativeLineToPoint:NSMakePoint(aLength, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * -.4)];
    path2 = [t transformBezierPath:path];
    [path2 setLineWidth:width];
    [path2 stroke];
}
/*-------------------------------------*/
- (void)PSBracketSingleLeft:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(float)width
{
    float angle;
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    NSBezierPath *path2;
    angle = atan2((y2-y1),(x2-x1));
    NSBezierPath *path = [NSBezierPath bezierPath];
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [path moveToPoint:NSMakePoint(0.0, pSize * .4)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * -.4)];
    [path relativeLineToPoint:NSMakePoint(aLength, 0.0)];
    path2 = [t transformBezierPath:path];
    [path2 setLineWidth:width];
    [path2 stroke];
}
/*-------------------------------------*/
- (void)PSBracketSingleUp:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(float)width
{
    float angle;
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    NSBezierPath *path2;
    angle = atan2((y2-y1),(x2-x1));
    NSBezierPath *path = [NSBezierPath bezierPath];
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [path moveToPoint:NSMakePoint(0.0, 0.0)];
    [path relativeLineToPoint:NSMakePoint(aLength, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * .4)];
    path2 = [t transformBezierPath:path];
    [path2 setLineWidth:width];
    [path2 stroke];
}
/*-------------------------------------*/
- (void)PSEvanAbove:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(float)width
{
    float angle;
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    NSBezierPath *path2;
    angle = atan2((y2-y1),(x2-x1));
    NSBezierPath *path = [NSBezierPath bezierPath];
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [path moveToPoint:NSMakePoint(0.0, pSize * -.3)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * .3)];
    [path relativeLineToPoint:NSMakePoint(pSize * .6, 0.0)];
    [path moveToPoint:NSMakePoint(aLength, 0.0)];
    [path relativeMoveToPoint:NSMakePoint(0.0, pSize * -.3)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * .3)];
    [path relativeLineToPoint:NSMakePoint(pSize * -.6, 0.0)];
    path2 = [t transformBezierPath:path];
    [path2 setLineWidth:width];
    [path2 stroke];
}
/*-------------------------------------*/
- (void)PSEvanAboveStart:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(float)width
{
    float angle;
    NSAffineTransform *t = [NSAffineTransform transform];
    NSBezierPath *path2;
    angle = atan2((y2-y1),(x2-x1));
    NSBezierPath *path = [NSBezierPath bezierPath];
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [path moveToPoint:NSMakePoint(0.0, pSize * -.3)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * .3)];
    [path relativeLineToPoint:NSMakePoint(pSize * .6, 0.0)];
    path2 = [t transformBezierPath:path];
    [path2 setLineWidth:width];
    [path2 stroke];
}
/*-------------------------------------*/
- (void)PSEvanAboveEnd:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(float)width
{
    float angle;
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    NSBezierPath *path2;
    angle = atan2((y2-y1),(x2-x1));
    NSBezierPath *path = [NSBezierPath bezierPath];
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [path moveToPoint:NSMakePoint(aLength, 0.0)];
    [path relativeMoveToPoint:NSMakePoint(0.0, pSize * -.3)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * .3)];
    [path relativeLineToPoint:NSMakePoint(pSize * -.6, 0.0)];
    path2 = [t transformBezierPath:path];
    [path2 setLineWidth:width];
    [path2 stroke];
}
/*-------------------------------------*/
- (void)PSEvanBelow:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(float)width
{
    float angle;
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    NSBezierPath *path2;
    angle = atan2((y2-y1),(x2-x1));
    NSBezierPath *path = [NSBezierPath bezierPath];
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [path moveToPoint:NSMakePoint(0.0, pSize * .3)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * -.3)];
    [path relativeLineToPoint:NSMakePoint(pSize * .6, 0.0)];
    [path moveToPoint:NSMakePoint(aLength, 0.0)];
    [path relativeMoveToPoint:NSMakePoint(0.0, pSize * .3)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * -.3)];
    [path relativeLineToPoint:NSMakePoint(pSize * -.6, 0.0)];
    path2 = [t transformBezierPath:path];
    [path2 setLineWidth:width];
    [path2 stroke];
}
/*-------------------------------------*/
- (void)PSEvanBelowStart:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(float)width
{
    float angle;
    NSAffineTransform *t = [NSAffineTransform transform];
    NSBezierPath *path2;
    angle = atan2((y2-y1),(x2-x1));
    NSBezierPath *path = [NSBezierPath bezierPath];
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [path moveToPoint:NSMakePoint(0.0, pSize * .3)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * -.3)];
    [path relativeLineToPoint:NSMakePoint(pSize * .6, 0.0)];
    path2 = [t transformBezierPath:path];
    [path2 setLineWidth:width];
    [path2 stroke];
}
/*-------------------------------------*/
- (void)PSEvanBelowEnd:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(float)width
{
    float angle;
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    NSBezierPath *path2;
    angle = atan2((y2-y1),(x2-x1));
    NSBezierPath *path = [NSBezierPath bezierPath];
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [path moveToPoint:NSMakePoint(aLength, 0.0)];
    [path relativeMoveToPoint:NSMakePoint(0.0, pSize * .3)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * -.3)];
    [path relativeLineToPoint:NSMakePoint(pSize * -.6, 0.0)];
    path2 = [t transformBezierPath:path];
    [path2 setLineWidth:width];
    [path2 stroke];
}
/*-------------------------------------*/
- (void)PSBracketAbove:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(float)width
{
    float angle;
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    NSBezierPath *path2;
    angle = atan2((y2-y1),(x2-x1));
    NSBezierPath *path = [NSBezierPath bezierPath];
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [path moveToPoint:NSMakePoint(0.0, pSize * -.4)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * .4)];
    [path relativeLineToPoint:NSMakePoint(aLength, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * -.4)];
    path2 = [t transformBezierPath:path];
    [path2 setLineWidth:width];
    [path2 stroke];}
/*-------------------------------------*/
- (void)PSBracketAboveStart:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(float)width
{
     float angle;
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    NSBezierPath *path2;
    angle = atan2((y2-y1),(x2-x1));
    NSBezierPath *path = [NSBezierPath bezierPath];
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [path moveToPoint:NSMakePoint(0.0, pSize * -.4)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * .4)];
    [path relativeLineToPoint:NSMakePoint(aLength, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * -.4)];
    path2 = [t transformBezierPath:path];
    [path2 setLineWidth:width];
    [path2 stroke];
}
/*-------------------------------------*/
- (void)PSBracketAboveEnd:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(float)width
{
    float angle;
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    NSBezierPath *path2;
    angle = atan2((y2-y1),(x2-x1));
    NSBezierPath *path = [NSBezierPath bezierPath];
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [path moveToPoint:NSMakePoint(0.0, 0.0)];
    [path relativeLineToPoint:NSMakePoint(aLength, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * -.4)];
    path2 = [t transformBezierPath:path];
    [path2 setLineWidth:width];
    [path2 stroke];
}
/*-------------------------------------*/
- (void)PSBracketBelow:(float)x1 :(float)y1 :(float) x2 :(float)y2 :(float)pSize :(float)width
{
     float angle;
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    NSBezierPath *path2;
    angle = atan2((y2-y1),(x2-x1));
    NSBezierPath *path = [NSBezierPath bezierPath];
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [path moveToPoint:NSMakePoint(0.0, pSize * .4)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * -.4)];
    [path relativeLineToPoint:NSMakePoint(aLength, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * .4)];
    path2 = [t transformBezierPath:path];
    [path2 setLineWidth:width];
    [path2 stroke];
}
/*-------------------------------------*/
- (void)PSBracketBelowStart:(float)x1 :(float)y1 :(float) x2 :(float)y2 :(float)pSize :(float)width
{
    float angle;
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    NSBezierPath *path2;
    angle = atan2((y2-y1),(x2-x1));
    NSBezierPath *path = [NSBezierPath bezierPath];
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [path moveToPoint:NSMakePoint(0.0, pSize * .4)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * -.4)];
    [path relativeLineToPoint:NSMakePoint(aLength, 0.0)];
    path2 = [t transformBezierPath:path];
    [path2 setLineWidth:width];
    [path2 stroke];
}
/*-------------------------------------*/
- (void)PSBracketBelowEnd:(float)x1 :(float)y1 :(float) x2 :(float)y2 :(float)pSize :(float)width
{
    float angle;
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    NSBezierPath *path2;
    angle = atan2((y2-y1),(x2-x1));
    NSBezierPath *path = [NSBezierPath bezierPath];
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [path moveToPoint:NSMakePoint(0.0, 0.0)];
    [path relativeLineToPoint:NSMakePoint(aLength, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * .4)];
    path2 = [t transformBezierPath:path];
    [path2 setLineWidth:width];
    [path2 stroke];
}
/*-------------------------------------*/
- (void)PSTupletAbove:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(float)width
{
    float angle;
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    NSBezierPath *path2;
    angle = atan2((y2-y1),(x2-x1));
    NSBezierPath *path = [NSBezierPath bezierPath];
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [path moveToPoint:NSMakePoint(0.0, 0.0)];
    [path relativeLineToPoint:NSMakePoint(aLength, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * -.4)];
    path2 = [t transformBezierPath:path];
    [path2 setLineWidth:width];
    [path2 stroke];
}
/*-------------------------------------*/
- (void)PSTupletAboveStart:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(float)width
{
    float ht = pSize * 0.4;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1-ht)];
    [path relativeLineToPoint:NSMakePoint(0.0, ht)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path setLineWidth:width];
    [path stroke];
}
/*-------------------------------------*/
- (void)PSTupletAboveEnd:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(float)width
{
    float ht = pSize * 0.4;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path relativeLineToPoint:NSMakePoint(0.0, -ht)];
    [path setLineWidth:width];
    [path stroke];
}
/*-------------------------------------*/
- (void)PSTupletBelow:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(float)width
{
     float ht = pSize * 0.4;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1+ht)];
    [path relativeLineToPoint:NSMakePoint(0.0, -ht)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path relativeLineToPoint:NSMakePoint(0.0, ht)];
    [path setLineWidth:width];
    [path stroke];
}
/*-------------------------------------*/
- (void)PSTupletBelowStart:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(float)width
{
    float ht = pSize * 0.4;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1+ht)];
    [path relativeLineToPoint:NSMakePoint(0.0, -ht)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path setLineWidth:width];
    [path stroke];
}
/*-------------------------------------*/
- (void)PSTupletBelowEnd:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(float)width
{
    float ht = pSize * 0.4;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path relativeLineToPoint:NSMakePoint(0.0, ht)];
    [path setLineWidth:width];
    [path stroke];
}

/*-------------------------------------*/
- (void)PSPianoDownUp:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(float)width
{
    float ht = (pSize * .5);
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1 + (ht / 2.0))];
    [path relativeLineToPoint:NSMakePoint(0, -ht)];
    [path lineToPoint:NSMakePoint(x2, y2 + (ht / 2.0))];
    [path relativeLineToPoint:NSMakePoint(0.0, -ht)];
    [path setLineWidth:width];
    [path stroke];
}
/*-------------------------------------*/
- (void)PSPianoDownUpStart:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(float)width
{
    float ht = (pSize * .5);
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1 + (ht / 2.0))];
    [path relativeLineToPoint:NSMakePoint(0, -ht)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path setLineWidth:width];
    [path stroke];
}
/*-------------------------------------*/
- (void)PSPianoDownUpEnd:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(float)width
{
    float ht = (pSize * .5);
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x2, y2 + (ht / 2.0))];
    [path relativeLineToPoint:NSMakePoint(0.0, -ht)];
    [path setLineWidth:width];
    [path stroke];
}
/*-------------------------------------*/
- (void)PSPianoMidEnd:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(float)width
{
    float ht = (pSize * .5);
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path relativeLineToPoint:NSMakePoint(ht / 2.0, ht)];
    [path relativeLineToPoint:NSMakePoint(ht / 2.0, -ht)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path relativeLineToPoint:NSMakePoint(0.0, pSize * .4)];
    [path setLineWidth:width];
    [path stroke];
}
/*-------------------------------------*/
- (void)PSPianoStart:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(float)width
{
    float ht = (pSize * .5);
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path relativeLineToPoint:NSMakePoint(ht / 2.0, ht)];
    [path relativeLineToPoint:NSMakePoint(ht / 2.0, -ht)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path setLineWidth:width];
    [path stroke];
}
/*-------------------------------------*/
- (void)PSPianoEnd:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(float)width
{
    float ht = (pSize * .5);
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x2 - ht, y2)];
    [path relativeLineToPoint:NSMakePoint(ht / 2.0, ht)];
    [path relativeLineToPoint:NSMakePoint(ht / 2.0, -ht)];
    [path setLineWidth:width];
    [path stroke];
}
/*-------------------------------------*/
- (void)PSFirstEnding:(float)x1 :(float)y1 :(float)x2 :(float)pSize :(float)width
{
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:pSize / 36.0];
     [path moveToPoint:NSMakePoint(x1, y1 - (pSize * .65))];
     [path lineToPoint:NSMakePoint(x1, y1)];
     [path lineToPoint:NSMakePoint(x2, y1)];
     [path lineToPoint:NSMakePoint(x2, y1 - (pSize * .65))];
     [path setLineWidth:width];
     [path stroke];
    [self placeCharAt:"1." :x1 + (pSize * .1) :y1 - (pSize * .5) :[NSFont fontWithName:@"TimesNewRomanPSMT" size:pSize/2.0]];
}
/*-------------------------------------*/
- (void)PSFirstEndingStart:(float)x1 :(float)y1 :(float)x2 :(float)pSize :(float)width
{
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:pSize / 36.0];
    [path moveToPoint:NSMakePoint(x1, y1 - (pSize * .65))];
    [path lineToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x2, y1)];
    [path setLineWidth:width];
    [path stroke];
    [self placeCharAt:"1." :x1 + (pSize * .1) :y1 - (pSize * .5) :[NSFont fontWithName:@"TimesNewRomanPSMT" size:pSize/2.0]];
}
/*-------------------------------------*/
- (void)PSFirstEndingEnd:(float)x1 :(float)y1 :(float)x2 :(float)pSize :(float)width
{
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:pSize / 36.0];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x2, y1)];
    [path lineToPoint:NSMakePoint(x2, y1 - (pSize * .65))];
    [path setLineWidth:width];
    [path stroke];
}
/*-------------------------------------*/
- (void)PSSecondEnding:(float)x1 :(float)y1 :(float)x2 :(float)pSize :(float)width
{
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:pSize / 36.0];
    [path moveToPoint:NSMakePoint(x1, y1 - (pSize * .65))];
    [path lineToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x2, y1)];
    [path setLineWidth:width];
    [path stroke];
    [self placeCharAt:"2." :x1 + (pSize * .1) :y1 - (pSize * .5) :[NSFont fontWithName:@"TimesNewRomanPSMT" size:pSize/2.0]];
}
/*-------------------------------------*/
- (void)PSNoEnding:(float)x1 :(float)y1 :(float)x2 :(float)pSize :(float)width
{
    NSBezierPath *path = [NSBezierPath bezierPath];
     [path setLineWidth:pSize / 36.0];
     [path moveToPoint:NSMakePoint(x1, y1 - (pSize * .65))];
     [path lineToPoint:NSMakePoint(x1, y1)];
     [path lineToPoint:NSMakePoint(x2, y1)];
     [path setLineWidth:width];
     [path stroke];
}
/*-------------------------------------*/
- (void)PSOtherEnding:(float)x1 :(float)y1 :(float)x2 :(float)pSize :(float)width
{
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:pSize / 36.0];
     [path moveToPoint:NSMakePoint(x1, y1 - (pSize * .65))];
     [path lineToPoint:NSMakePoint(x1, y1)];
     [path lineToPoint:NSMakePoint(x2, y1)];
     [path lineToPoint:NSMakePoint(x2, y1 - (pSize * .65))];
     [path setLineWidth:width];
     [path stroke];}
/*-------------------------------------*/
/*-------------------------------------*/
/*-------------------------------------*/
- (void)PSUpTriangleHead:(float)x1 :(float) y1 :(float)pSize
{
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1 - (pSize / 7), y1 - (pSize / 6))];
    [path relativeLineToPoint:NSMakePoint(pSize / 4 , 0)];
    [path relativeLineToPoint:NSMakePoint(pSize / -8, pSize / 3)];
    [path relativeLineToPoint:NSMakePoint(pSize / -8, pSize / -3)];
    [path closePath];
    [path stroke];
}
/******************************/
- (void)PSDownTriangleHead:(float)x1 :(float) y1 :(float)pSize
{
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1 - (pSize / 7), y1 + (pSize / 6))];
    [path relativeLineToPoint:NSMakePoint(pSize / 4 , 0)];
    [path relativeLineToPoint:NSMakePoint(pSize / -8, pSize / -3)];
    [path relativeLineToPoint:NSMakePoint(pSize / -8, pSize / 3)];
    [path closePath];
    [path stroke];
}
- (void)PSCSDiamondHead:(float)x1 :(float) y1 :(float)pSize
{
    float len = pSize / 7.0;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1 + len)];
    [path relativeLineToPoint:NSMakePoint(len, -len)];
    [path relativeLineToPoint:NSMakePoint(-len, -len)];
    [path relativeLineToPoint:NSMakePoint(-len, len)];
    [path relativeLineToPoint:NSMakePoint(len, len)];
    [path closePath];
    [path setLineWidth:pSize / 32.0];
    [path fill];
}
/******************************/
- (void)PSCDiamondHead:(float)x1 :(float) y1 :(float)pSize
{
    float len = pSize / 7.0;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1 + len)];
    [path relativeLineToPoint:NSMakePoint(len, -len)];
    [path relativeLineToPoint:NSMakePoint(-len, -len)];
    [path relativeLineToPoint:NSMakePoint(-len, len)];
    [path relativeLineToPoint:NSMakePoint(len,len)];
    [path setLineWidth:pSize / 32.0];
    [path closePath];
    [path stroke];
}
/******************************/
- (void)PSXNoteHead:(float)x1 :(float)y1 :(float) pSize
{
    float xnoteoff = pSize * .14;
    float xnotewidth = pSize * .28;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1 - xnoteoff, y1 - xnoteoff)];
    [path relativeLineToPoint:NSMakePoint(xnotewidth,xnotewidth)];
    [path moveToPoint:NSMakePoint(x1 - xnoteoff, y1 + xnoteoff)];
    [path relativeLineToPoint:NSMakePoint(xnotewidth,-xnotewidth)];
    [path setLineWidth:pSize / 32.0];
    [path stroke];
}
/******************************/
- (void)PSInhaleHead:(float)x1 :(float)y1 :(float)pSize
{
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1-(pSize/2.0), y1)];
    [path relativeLineToPoint:NSMakePoint(pSize/1.5,  pSize/-4.0)];
    [path relativeLineToPoint:NSMakePoint(0.0,  pSize/2.0)];
    [path closePath];
    [path setLineWidth:pSize / 32.0];
    [path stroke];
}
/******************************/
- (void)PSExhaleHead:(float)x1 :(float) y1 :(float) pSize
{
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1+(pSize/2.0), y1)];
    [path relativeLineToPoint:NSMakePoint(pSize/-1.5,  pSize/-4.0)];
    [path relativeLineToPoint:NSMakePoint(0.0,  pSize/2.0)];
    [path closePath];
    [path setLineWidth:pSize / 32.0];
    [path stroke];
}
/******************************/
- (void)PSMTupletAbove:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize
{
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:pSize / 32.0];
    [path moveToPoint:NSMakePoint(x1, y1 - (pSize * .15))];
    [path lineToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path lineToPoint:NSMakePoint(x2, y2 - (pSize * .15))];
    [path stroke];
}
/******************************/
- (void)PSMTupletBelow:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize
{
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:pSize / 32.0];
    [path moveToPoint:NSMakePoint(x1, y1 + (pSize * .15))];
    [path lineToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path lineToPoint:NSMakePoint(x2, y2 + (pSize * .15))];
    [path stroke];
}
/******************************/
- (void)PSStartDot:(float)x1 :(float)y1
{
    NSBezierPath *path = [NSBezierPath bezierPathWithOvalInRect:CGRectMake(x1-2.0,y1-2.0,4.0,4.0)];
    [path fill];
}
/*-------------------------------------*/
- (void)PSPedalDown:(float)x1 :(float)y1 :(float)pSize
{
    NSBezierPath *path2;
    float width, radius;
    width = (pSize * .25);
    radius = width * 1.1;
    NSBezierPath *path = [NSBezierPath bezierPathWithOvalInRect:CGRectMake(x1-radius,y1-radius,radius*2.0, radius*2.0)];
    [path setLineWidth:pSize / 18.0];
    [path appendBezierPathWithOvalInRect:NSMakeRect(x1-radius,y1-radius,radius*2.0, radius*2.0)];
    [path closePath];
    [path stroke];
    path2 = [NSBezierPath bezierPath];
    [path2 moveToPoint:NSMakePoint(x1, y1-(pSize*.22))];
    [path2 relativeLineToPoint:NSMakePoint(pSize/-6.0, pSize/3.0)];
    [path2 relativeLineToPoint:NSMakePoint(pSize/6.0, -3.0)];
    [path2 relativeLineToPoint:NSMakePoint(pSize/6.0, 3.0)];
    [path2 relativeLineToPoint:NSMakePoint(pSize/-6.0, pSize/-3.0)];
    [path2 closePath];
    [path2 fill];
}
/*-------------------------------------*/
- (void)PSPedalUp:(float)x1 :(float)y1 :(float)pSize
{
    NSBezierPath *path2;
    float width, radius;
    width = (pSize * .25);
    radius = width * 1.1;
    NSBezierPath *path = [NSBezierPath bezierPathWithOvalInRect:CGRectMake(x1-radius,y1-radius,radius*2.0, radius*2.0)];
    [path setLineWidth:pSize / 18.0];
    [path appendBezierPathWithOvalInRect:NSMakeRect(x1-radius,y1-radius,radius*2.0, radius*2.0)];
    [path closePath];
    [path stroke];
    path2 = [NSBezierPath bezierPath];
    [path2 moveToPoint:NSMakePoint(x1, y1+(pSize*.22))];
    [path2 relativeLineToPoint:NSMakePoint(pSize/-6.0, pSize/-3.0)];
    [path2 relativeLineToPoint:NSMakePoint(pSize/6.0, 3.0)];
    [path2 relativeLineToPoint:NSMakePoint(pSize/6.0, -3.0)];
    [path2 relativeLineToPoint:NSMakePoint(pSize/-6.0, pSize/3.0)];
    [path2 closePath];
    [path2 fill];
}
/*-------------------------------------*/
- (void)PSPatchChange:(float)x1 :(float)y1 :(float)pSize :(int)num
{
    char pStr[6];
    float width, radius;
    float startX = x1 - (pSize * .23);
    float startY = y1 - (pSize * .05);
    sprintf((char *)pStr, "%d", num);
    width = strlen((char *)pStr) * (pSize * .35);
    if (pSize * .45 > width) {
        radius = pSize * .5;
        startX += pSize * .1;
    }
    else radius = width * 1.1;
    [self placeCharAt:(char *)pStr :startX - width/2.0 :startY - (pSize * .33) :[NSFont fontWithName:@"Times-Roman" size:pSize]];
    NSBezierPath *path = [NSBezierPath bezierPathWithOvalInRect:CGRectMake(x1-radius,y1-radius,radius*2.0, radius*2.0)];
    [path setLineWidth:pSize / 12.0];
    [path closePath];
    [path stroke];
}
/*-------------------------------------*/
- (void)PSKeySwitch:(float)x1 :(float)y1 :(float)pSize :(int)num :(NSColor *)color
{
    char pStr[6];
    float width, radius;
    float startX = x1 - (pSize * .23);
    float startY = y1 - (pSize * .05);
    NSBezierPath *path;
    sprintf((char *)pStr, "%d", num);
    width = strlen((char *)pStr) * (pSize * .35);
    if (pSize * .45 > width) {
        radius = pSize * .5;
        startX += pSize * .1;
    }
    else radius = width * 1.1;
    [self placeColouredCharAt:(char *)pStr :startX - width/2.0 :startY - (pSize * .33) :[NSFont fontWithName:@"Helvetica" size:pSize] :color];
    BOOL antiOn = calcAntialiasingOn();
    CGContextRef  ctx = [[NSGraphicsContext currentContext] CGContext];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
         CGContextSetShouldAntialias(ctx, 0);
         path = [NSBezierPath bezierPathWithRect:NSMakeRect(x1-radius,y1-(pSize*.5),radius*2.0, pSize)];
         [path setLineWidth:ANTIALIAS_WIDTH];
         [path stroke];
         CGContextSetShouldAntialias(ctx, 1);   // DISABLE FOR 10.1
     }
     else {
         path = [NSBezierPath bezierPathWithRect:NSMakeRect(x1-radius,y1-(pSize*.5),radius*2.0, pSize)];
         [path setLineWidth:pSize/10.0];
         [path stroke];
     }
}
/*-------------------------------------*/
- (void)PSControllerData:(float)x1 :(float)y1 :(float)pSize :(int)cNum :(int)num
{
    char pStr[6];
    char cStr[6];
    float width1, width2, radius1, radius2;
    float startY = y1 - (pSize * .05);
    NSBezierPath *path;
    sprintf((char *)cStr, "%d", cNum);
    sprintf((char *)pStr, "%d", num);
    width1 = strlen((char *)cStr) * (pSize * .65);
    width2 = strlen((char *)pStr) * (pSize * .65);
    radius1 = width1 * 1.14;
    radius2 = width2 * 1.14;
    [self placeCharAt:(char *)cStr :x1 - width1 :startY - (pSize * .33) :[NSFont fontWithName:@"Helvetica" size:pSize]];
    [self placeCharAt:(char *)pStr :x1 + (pSize *.1) :startY - (pSize * .33) :[NSFont fontWithName:@"Helvetica" size:pSize]];
    BOOL antiOn = calcAntialiasingOn();
    CGContextRef  ctx = [[NSGraphicsContext currentContext] CGContext];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);
        path = [NSBezierPath bezierPathWithRect:NSMakeRect(x1-radius1,y1-(pSize*.5),radius1, pSize)];
        [path appendBezierPathWithRect:NSMakeRect(x1 ,y1-(pSize*.5),radius2, pSize)];
        [path setLineWidth:ANTIALIAS_WIDTH];
        [path stroke];
        CGContextSetShouldAntialias(ctx, 1);
    }
    else {
        path = [NSBezierPath bezierPathWithRect:NSMakeRect(x1-radius1,y1-(pSize*.5),radius1, pSize)];
        [path appendBezierPathWithRect:NSMakeRect(x1 + (pSize *.1),y1-(pSize*.5),radius2, pSize)];
        [path setLineWidth:pSize/10.0];
        [path stroke];
    }
}
                
/*-------------------------------------*/
- (void)PSBankChange:(float)x1 :(float)y1 :(float)pSize :(int)num
{
    char pStr[8];
    float width, radius;
    float startX = x1 - (pSize * .23);
    float startY = y1 - (pSize * .05);
    sprintf((char *)pStr, "%d", num);
    width = strlen((char *)pStr) * (pSize * .35);
    if (pSize * .45 > width) {
        radius = pSize * .5;
        startX += pSize * .1;
    }
    else radius = width * 1.1;
    [self placeCharAt:(char *)pStr :startX - width/2.0 :startY - (pSize * .33) :[NSFont fontWithName:@"Times-Roman" size:pSize]];
    NSBezierPath *path = [NSBezierPath bezierPathWithRect:CGRectMake(x1-radius,y1-(pSize*.5),radius*2.0, pSize)];
    [path stroke];
}

/*-------------------------------------*/
- (void)PSThinBrace:(float)x1 :(float)y1 :(float)y2 :(float)pointSize
{
    NSBezierPath *path = [NSBezierPath bezierPath];
     [path moveToPoint:NSMakePoint(x1-TB_OFFSET,y1)];
     [path relativeLineToPoint:NSMakePoint(-TB_DEPTH, 0.0)];
     [path relativeLineToPoint:NSMakePoint(0.0, y2 - y1)];
     [path relativeLineToPoint:NSMakePoint(TB_DEPTH, 0.0)];
     [path setLineWidth:THINBRACE_WIDTH];
     [path stroke];
}
/*-------------------------------------*/
- (void)PSThinBrace2:(float)x1 :(float)y1 :(float)y2 :(float)pointSize
{
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1-TB_OFFSET,y1)];
    [path relativeLineToPoint:NSMakePoint(-TB_DEPTH, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, y2 - y1)];
    [path relativeLineToPoint:NSMakePoint(TB_DEPTH, 0.0)];
    [path setLineWidth:THINBRACE2_WIDTH];
    [path stroke];

}
/*-------------------------------------*/
- (void)PSBrace:(float)x1 :(float)y1 :(float)y2 :(float)pSize
{
    float th = pSize / 8.0;
    float yDif;
    if (y1 > y2) {yDif = y2; y2 = y1; y1 = yDif;}
    yDif = (y2 - y1) + th*2;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:0.25];
    [path moveToPoint:NSMakePoint(x1 - th*2.0, y1 - th)];
    [path relativeLineToPoint:NSMakePoint(0.0, yDif)];
    [path relativeCurveToPoint:NSMakePoint(th*3.0, th*2.0)
                  controlPoint1:NSMakePoint(th, 0.0)
                  controlPoint2:NSMakePoint(th*2.0, th)];
    [path relativeLineToPoint:NSMakePoint(-th*2.0, -th*3.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, -(yDif - th*2.0))];
    [path relativeLineToPoint:NSMakePoint(th*2.0, -th*3.0)];
    [path relativeCurveToPoint:NSMakePoint(-th*3.0, th*2.0)
                  controlPoint1:NSMakePoint(-th, th)
                  controlPoint2:NSMakePoint(-th*2.0, th*2.0)];
    [path closePath];
    [path fill];
}
/****************************************/
- (void)PSBraceEnd:(float)x1 :(float)y1 :(float)y2 :(float)pSize
{
    float th = pSize / 8.0;
    float yDif;
    if (y1 > y2) {yDif = y2; y2 = y1; y1 = yDif;}
    yDif = (y2 - y1) + th*2.0;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:0.25];
    [path moveToPoint:NSMakePoint(x1 - th*2.0, y1 - th)];
    [path relativeLineToPoint:NSMakePoint(0.0, yDif)];
    [path relativeCurveToPoint:NSMakePoint(-th*3.0, th*2.0)
                 controlPoint1:NSMakePoint(-th, 0.0)
                 controlPoint2:NSMakePoint(-th*2.0, th)];
    [path relativeLineToPoint:NSMakePoint(th*2, -th*3.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, -(yDif - th*2.0))];
    [path relativeLineToPoint:NSMakePoint(-th*2, -th*3.0)];
    [path relativeCurveToPoint:NSMakePoint(th*3.0, th*2.0)
                 controlPoint1:NSMakePoint(th, th)
                 controlPoint2:NSMakePoint(th*2.0, th*2.0)];
    [path closePath];
    [path fill];
}
/****************************************/
- (void)PSSystemDivider:(float)x1 :(float)y1 :(float)x2 :(float)pSize
{
    float thick = pSize / 5.0;
    float len = x2 - x1;
    float h = (x2 - x1) / 2.0;
    float hThick = thick / 2.0;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:0.25];
    [path moveToPoint:NSMakePoint(x1, y1 - (h / 2.0) - (thick * .85))];
    [path relativeLineToPoint:NSMakePoint(0.0, hThick)];
    [path relativeLineToPoint:NSMakePoint(len, h)];
    [path relativeLineToPoint:NSMakePoint(0.0, -thick)];
    [path relativeLineToPoint:NSMakePoint(-len, -h)];
    [path closePath];
    [path fill];
    NSBezierPath *path2 = [NSBezierPath bezierPath];    // should be done with reset....
    [path2 setLineWidth:0.25];
    [path2 moveToPoint:NSMakePoint(x1, y1 - (h / 2.0) + (thick * .85))];
    [path2 relativeLineToPoint:NSMakePoint(0.0, hThick)];
    [path2 relativeLineToPoint:NSMakePoint(len, h)];
    [path2 relativeLineToPoint:NSMakePoint(0.0, -thick)];
    [path2 relativeLineToPoint:NSMakePoint(-len, -h)];
    [path2 closePath];
    [path2 fill];
}
/****************************************/
- (void)PSStaffButton :(float)x1 :(float)y1 :(BOOL)selected
{
    float bMult = 2.0;
    float x = khRound(x1 + 7.0 * bMult);
    float y = khRound(y1);
    if (selected) [[NSColor redColor] set];
    else [barlineColor set];
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:0.25];
    [path moveToPoint:NSMakePoint(x,y)];
    [path relativeLineToPoint:NSMakePoint(-4.5, -3.0)];
    [path relativeLineToPoint:NSMakePoint(-11.0, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0,6.0)];
    [path relativeLineToPoint:NSMakePoint(11.0,0.0)];
    [path relativeLineToPoint:NSMakePoint(4.5,-3.0)];
    [path closePath];
    [path fill];
    [[NSColor blackColor] set];
}
/****************************************/
- (void)PSBarlineButton:(float)x1 :(float)y1 :(BOOL)selected
{
//    float bMult = 2.0;  // THIS WAS FOR IOS ONLY
    float x = khRound(x1);
    float y = khRound(y1-12.0);
    if (selected) [[NSColor redColor] set];
    else [barlineColor set];
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:0.25];
    [path moveToPoint:NSMakePoint(x,y)];
    [path relativeLineToPoint:NSMakePoint(3.0,4.5)];
    [path relativeLineToPoint:NSMakePoint(0.0,15.0)];
    [path relativeLineToPoint:NSMakePoint(-6.0,0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0,-15.0)];
    [path relativeLineToPoint:NSMakePoint(3.0,-4.5)];
    [path closePath];
    [path fill];
    [[NSColor blackColor] set];
}

/****************************************/
- (void)PSSpineButton:(float)x1 :(float)y1 :(BOOL)selected
{
//    float bMult = 2.0;  // THIS WAS FOR IOS ONLY
    float x = khRound(x1);
    float y = khRound(y1-9.0);
    if (selected) [[NSColor redColor] set];
    else [spineColor set];
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:0.25];
    [path moveToPoint:NSMakePoint(x,y)];
    [path relativeLineToPoint:NSMakePoint(3.0,4.5)];
    [path relativeLineToPoint:NSMakePoint(0.0,11.0)];
    [path relativeLineToPoint:NSMakePoint(-6.0,0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0,-11.0)];
    [path relativeLineToPoint:NSMakePoint(3.0,-4.5)];
    [path closePath];
    [path fill];
    [[NSColor blackColor] set];
}
/****************************************/
- (void)PSDrawBreve:(float)x1 :(float)y1 :(float)pSize
{
    float w = pSize /  24.0 * 11.0;
    float h = pSize / 24.0 * 9.0;
    float mid = h / 2.0;
    float x = x1 - (w / 2.0);
    float y = y1 - (h / 2.0);
   ;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:pSize / 48.0];
    [path moveToPoint:NSMakePoint(x,y)];
    [path relativeLineToPoint:NSMakePoint(0.0, h)];
    [path relativeMoveToPoint:NSMakePoint(w, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, -h)];
    [path stroke];
    NSBezierPath *path2 = [NSBezierPath bezierPath];
    [path2 setLineWidth:pSize / 12.0];
    [path2 moveToPoint:NSMakePoint(x, y1 - (mid/2.0))];
    [path2 relativeLineToPoint:NSMakePoint(w, 0.0)];
    [path2 relativeMoveToPoint:NSMakePoint(0.0, mid)];
    [path2 relativeLineToPoint:NSMakePoint(-w, 0.0)];
    [path2 stroke];
}
/****************************************/
- (void)PSConductor:(float)x1 :(float)tStaff :(float)x2
{
    float height = 90.0;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, tStaff)];
    [path relativeLineToPoint:NSMakePoint(0.0, height + 12.0)];
    [path relativeMoveToPoint:NSMakePoint(0.0, -12.0)];
    [path relativeLineToPoint:NSMakePoint(x2-x1, 0.0)];
    [path setLineWidth:0.5];
    [path stroke];
}
/****************************************/
- (void)PSDrawHGuide:(float)pos :(float)height
{
    CGContextRef  ctx = [[NSGraphicsContext currentContext] CGContext];
    CGContextSetShouldAntialias(ctx, 0);   // DISABLE FOR 10.1
    pos = ((float)(int)pos) + 0.5;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:ANTIALIAS_WIDTH];
    [path moveToPoint:NSMakePoint(pos, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, height)];
    [path stroke];
    CGContextSetShouldAntialias(ctx, 1);   // DISABLE FOR 10.1
}
/****************************************/
- (void)PSSimpleLine:(float)x1 :(float)y1 :(float)x2 :(float)y2
{
     [NSBezierPath strokeLineFromPoint:NSMakePoint(x1, y1) toPoint:NSMakePoint(x2,y2)];
}
/****************************************/
- (void)PSDrawVGuide:(float)pos :(float)width
{
    CGContextRef  ctx = [[NSGraphicsContext currentContext] CGContext];
    CGContextSetShouldAntialias(ctx, 0);  // DISABLE FOR 10.1
    pos = ((float)(int)pos) + 0.5;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:ANTIALIAS_WIDTH];
    [path moveToPoint:NSMakePoint(0.0, pos)];
    [path relativeLineToPoint:NSMakePoint(width, 0.0)];
    [path stroke];
    CGContextSetShouldAntialias(ctx, 1);  // DISABLE FOR 10.1
}
#define BACK1 (pSize * .06)
#define BACK2 (pSize * .10)
#define ACC_BRACK2_OFFSETX (pSize * .16)
/****************************************/
- (void)PSBrackDSharp:(float)x1 :(float)y1 :(float)pSize
{
    [self setMusicFont:pSize * .8];
    [self placeMusicCharAt:CGDSharp :1 :x1 - BACK2 :y1 :pSize * .8];
    if ([self musicFont] == OPUS_FONT || [self musicFont] == INKPEN_FONT) [self setScriabin:pSize*.8];
    [self placeMusicCharAt :CGAccBracket :1 :x1 - ACC_BRACK_OFFSETX :y1 - ACC_BRACK_OFFSETY :pSize * .8];
    [self placeMusicCharAt:&(CGAccBracket[3]) :1 :x1 + ACC_BRACK2_OFFSETX :y1 - ACC_BRACK_OFFSETY :pSize * .8];
}
/******************************/
- (void)PSBrackSharp:(float)x1 :(float)y1 :(float)pSize
{
    [self setMusicFont:pSize * .8];
    [self placeMusicCharAt:CGSharp :1 :x1 - BACK2 :y1 :pSize * .8];
    if ([self musicFont] == OPUS_FONT || [self musicFont] == INKPEN_FONT) [self setScriabin:pSize*.8];
    [self placeMusicCharAt:CGAccBracket :1 :x1 - ACC_BRACK_OFFSETX :y1 - ACC_BRACK_OFFSETY :pSize * .8];
    [self placeMusicCharAt:&(CGAccBracket[3]) :1 :x1 + ACC_BRACK2_OFFSETX :y1 - ACC_BRACK_OFFSETY :pSize * .8];
}
/******************************/
- (void)PSBrackNat:(float)x1 :(float)y1 :(float)pSize
{
    [self setMusicFont:pSize * .8];
    [self placeMusicCharAt:CGNatural :1 :x1 - BACK1 :y1 :pSize * .8];
    if ([self musicFont] == OPUS_FONT || [self musicFont] == INKPEN_FONT)  [self setScriabin:pSize*.8];
    [self placeMusicCharAt:CGAccBracket :1 :x1 - ACC_BRACK_OFFSETX :y1 - ACC_BRACK_OFFSETY :pSize * .8];
    [self placeMusicCharAt:&(CGAccBracket[3]) :1 :x1 + ACC_BRACK2_OFFSETX :y1 - ACC_BRACK_OFFSETY :pSize * .8];
}
/******************************/
- (void)PSBrackFlat:(float)x1 :(float)y1 :(float)pSize
{
    [self setMusicFont:pSize * .8];
    [self placeMusicCharAt:CGFlat :1 :x1 - BACK1 :y1 :pSize * .8];
    if ([self musicFont] == OPUS_FONT || [self musicFont] == INKPEN_FONT)  [self setScriabin:pSize*.8];
    [self placeMusicCharAt:CGAccBracket :1 :x1 - ACC_BRACK_OFFSETX :y1 - ACC_BRACK_OFFSETY :pSize * .8];
    [self placeMusicCharAt:&(CGAccBracket[3]) :1 :x1 + ACC_BRACK2_OFFSETX :y1 - ACC_BRACK_OFFSETY :pSize * .8];
}
/******************************/
- (void)PSBrackDFlat:(float)x1 :(float)y1 :(float)pSize
{
    [self setMusicFont:pSize * .8];
    x1 -= (pSize * .1);    // move the entire image back
    [self placeMusicCharAt:CGDFlat :1 :x1 - BACK1 :y1 :pSize * .8];
    if ([self musicFont] == OPUS_FONT || [self musicFont] == INKPEN_FONT)  [self setScriabin:pSize*.8];
    [self placeMusicCharAt:CGAccBracket :1 :x1 - ACC_BRACK_OFFSETX :y1 - ACC_BRACK_OFFSETY :pSize * .8];
    [self placeMusicCharAt:&(CGAccBracket[3]) :1 :x1 + ACC_BRACK2_OFFSETX :y1 - ACC_BRACK_OFFSETY :pSize * .8];
}
/******************************/
/******************************/
/******************************/
/******************************/
- (void)PSBrackTQSharp:(float)x1 :(float)y1 :(float)pSize
{
    if ([self musicFont] == OPUS_FONT || [self musicFont] == INKPEN_FONT)  [self setScriabin:pSize*.8];
    else [self setMusicFont:pSize * .8];
    [self placeMusicCharAt:CGAccBracket :1 :x1 - ACC_BRACK_OFFSETX :y1 - ACC_BRACK_OFFSETY :pSize * .8];
    [self placeMusicCharAt:&(CGAccBracket[3]) :1 :x1 + ACC_BRACK2_OFFSETX :y1 - ACC_BRACK_OFFSETY :pSize * .8];
    [self PSThreeQuarterSharp:x1 - BACK2 :y1 :pSize * .8];
}
/******************************/
- (void)PSBrackQSharp:(float)x1 :(float)y1 :(float)pSize
{
    if ([self musicFont] == OPUS_FONT || [self musicFont] == INKPEN_FONT)  [self setScriabin:pSize*.8];
    else [self setMusicFont:pSize * .8];
    [self placeMusicCharAt:CGAccBracket :1 :x1 - ACC_BRACK_OFFSETX :y1 - ACC_BRACK_OFFSETY :pSize * .8];
    [self placeMusicCharAt:&(CGAccBracket[3]) :1 :x1 + ACC_BRACK2_OFFSETX :y1 - ACC_BRACK_OFFSETY :pSize * .8];
    [self PSQuarterSharp:x1 - BACK1 :y1 :pSize * .8];
}
/******************************/
- (void)PSBrackQFlat:(float)x1 :(float)y1 :(float)pSize
{
    if ([self musicFont] == OPUS_FONT || [self musicFont] == INKPEN_FONT)  [self setScriabin:pSize*.8];
    else [self setMusicFont:pSize * .8];
    [self placeMusicCharAt:CGAccBracket :1 :x1 - ACC_BRACK_OFFSETX :y1 - ACC_BRACK_OFFSETY :pSize * .8];
    [self placeMusicCharAt:&(CGAccBracket[3]) :1 :x1 + ACC_BRACK2_OFFSETX :y1 - ACC_BRACK_OFFSETY :pSize * .8];
    [self PSQuarterFlat:x1 - BACK2 :y1 :pSize * .8];
}
/******************************/
- (void)PSBrackTQFlat:(float)x1 :(float)y1 :(float)pSize
{
    if ([self musicFont] == OPUS_FONT || [self musicFont] == INKPEN_FONT)  [self setScriabin:pSize*.8];
    else [self setMusicFont:pSize * .8];
    [self placeMusicCharAt:CGAccBracket :1 :x1 - ACC_BRACK_OFFSETX :y1 - ACC_BRACK_OFFSETY :pSize * .8];
    [self placeMusicCharAt:&(CGAccBracket[3]) :1 :x1 + ACC_BRACK2_OFFSETX :y1 - ACC_BRACK_OFFSETY :pSize * .8];
    [self PSThreeQuarterFlat:x1 :y1 :pSize * .8];
}
/******************************/
/******************************/
/******************************/
- (void)PSBrackSharpNat:(float)x1 :(float)y1 :(float)pSize
{
    if ([self musicFont] == OPUS_FONT || [self musicFont] == INKPEN_FONT)  [self setScriabin:pSize*.8];
    else [self setMusicFont:pSize * .8];
    [self placeMusicCharAt:CGAccBracket :1 :x1 - ACC_BRACK_OFFSETX :y1 - ACC_BRACK_OFFSETY :pSize * .8];
    [self placeMusicCharAt:&(CGAccBracket[3]) :1 :x1 + ACC_BRACK2_OFFSETX :y1 - ACC_BRACK_OFFSETY :pSize * .8];
    [self setScriabin:pSize*.8];
    [self placeScriabinCharAt:CGNatSharp :1 :x1 - BACK2 :y1 :pSize];
}
/******************************/
- (void)PSBrackNatNat:(float)x1 :(float)y1 :(float)pSize
{
    if ([self musicFont] == OPUS_FONT || [self musicFont] == INKPEN_FONT)  [self setScriabin:pSize*.8];
    else [self setMusicFont:pSize * .8];
    [self placeMusicCharAt:CGAccBracket :1 :x1 - ACC_BRACK_OFFSETX :y1 - ACC_BRACK_OFFSETY :pSize * .8];
    [self placeMusicCharAt:&(CGAccBracket[3]) :1 :x1 + ACC_BRACK2_OFFSETX :y1 - ACC_BRACK_OFFSETY :pSize * .8];

    [self setScriabin:pSize*.8];
    [self placeScriabinCharAt:CGNatSharp :1 :x1 - BACK2 :y1 :pSize];
 }
/******************************/
- (void)PSBrackFlatNat:(float)x1 :(float)y1 :(float)pSize
{
    if ([self musicFont] == OPUS_FONT || [self musicFont] == INKPEN_FONT)  [self setScriabin:pSize*.8];
    else [self setMusicFont:pSize * .8];
    [self placeMusicCharAt:CGAccBracket :1 :x1 - ACC_BRACK_OFFSETX :y1 - ACC_BRACK_OFFSETY :pSize * .8];
    [self placeMusicCharAt:&(CGAccBracket[3]) :1 :x1 + ACC_BRACK2_OFFSETX :y1 - ACC_BRACK_OFFSETY :pSize * .8];
    [self setScriabin:pSize*.8];
    [self placeScriabinCharAt:CGNatFlat :1 : x1 - BACK1 :y1 :pSize];
}
/******************************/
- (void)PSBrackDFlatNat:(float)x1 :(float)y1 :(float)pSize
{
    if ([self musicFont] == OPUS_FONT || [self musicFont] == INKPEN_FONT)  [self setScriabin:pSize*.8];
    else [self setMusicFont:pSize * .8];
    [self placeMusicCharAt:CGAccBracket :1 :x1 - ACC_BRACK_OFFSETX :y1 - ACC_BRACK_OFFSETY :pSize * .8];
    [self placeMusicCharAt:&(CGAccBracket[3]) :1 :x1 + ACC_BRACK2_OFFSETX :y1 - ACC_BRACK_OFFSETY :pSize * .8];
    [self setScriabin:pSize*.8];
    x1 -= (pSize * .1);
    [self placeScriabinCharAt:CGNatDFlat :2 :x1 - BACK1 :y1 :pSize];
}
/******************************/
/******************************/
/******************************/
/******************************/
/******************************/
enum { QF1, QF3, QS1, QS3 };

- (void)PSForceQuarterAcc:(int)whichOne :(float)x1 :(float)y1 :(float)pSize
{
    [self setScriabin:pSize];
    switch (whichOne) {
        case QF1:
            [self placeScriabinCharAt:CGQFlat :1 :x1 :y1 :pSize]; break;
        case QF3:
            [self placeScriabinCharAt:CGTQFlat :1 :x1 :y1 :pSize]; break;
        case QS1:
            [self placeScriabinCharAt:CGQSharp :1 :x1 :y1 :pSize]; break;
        case QS3:
            [self placeScriabinCharAt:CGTQSharp :1 :x1 :y1 :pSize]; break;
    }
}
/******************************/
- (void)PSQuarterNaturalUp:(float) x1 :(float) y1 :(float) pSize
{
    [self setScriabin:pSize];
    [self placeScriabinCharAt:CGMartinQNatU :1 :x1 - (pSize * 0.01) :y1 :pSize];
}
/******************************/
- (void)PSQuarterNaturalDown:(float) x1 :(float) y1 :(float) pSize
{
    [self setScriabin:pSize];
    [self placeScriabinCharAt:CGMartinQNatD :1 :x1 - (pSize * 0.01) :y1 :pSize];
}
/******************************/
- (void)PSQuarterFlat:(float)x1 :(float)y1 :(float) pSize
{
    int type = [PREFS quarterToneType];
    [self setScriabin:pSize];;
    if (type == 0) [self placeScriabinCharAt:CGQFlat :1 :x1 :y1 :pSize];
    else [self placeScriabinCharAt:CGMartinQFlatU :1 :x1 + (pSize * 0.02) :y1 :pSize];
}
/******************************/
- (void)PSThreeQuarterFlat:(float)x1 :(float)y1 :(float)pSize
{
    int type = [PREFS quarterToneType];
     [self setScriabin:pSize];;
    if (type == 0) [self placeScriabinCharAt:CGTQFlat :1 :x1 :y1 :pSize];
    else [self placeScriabinCharAt:CGMartinQFlatD :1 :x1 - (pSize * 0.01) :y1 :pSize];
}
/******************************/
- (void)PSQuarterSharp:(float)x1 :(float)y1 :(float)pSize
{
    int type = [PREFS quarterToneType];
     [self setScriabin:pSize];;
    if (type == 0) [self placeScriabinCharAt:CGQSharp :1 :x1 :y1 :pSize];
    else [self placeScriabinCharAt:CGMartinQSharpD :1 :x1 - (pSize * 0.05) :y1 :pSize];
}
/******************************/
- (void)PSThreeQuarterSharp:(float)x1 :(float)y1 :(float)pSize
{
    int type = [PREFS quarterToneType];
    [self setScriabin:pSize];;
    if (type == 0) [self placeScriabinCharAt:CGTQSharp :1 :x1 :y1 :pSize];
    else [self placeScriabinCharAt:CGMartinQSharpU :1 :x1 + (pSize * 0.05) :y1 :pSize];
}
/*-------------------------------------*/
- (void)PSAccArrowDown:(float)x1 :(float)y1 :(float)pSize
{
    float lWidth = (pSize / 36.0);
    float pixel = (pSize / 24.0);
    NSBezierPath *path2;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1,y1)];
    [path relativeMoveToPoint:NSMakePoint(0.0, 6.0 * pixel)];
    [path relativeLineToPoint:NSMakePoint(0.0, -8.0 * pixel)];
    [path setLineWidth:lWidth];
    [path stroke];
    path2 = [NSBezierPath bezierPath];
    [path2 moveToPoint:NSMakePoint(x1, y1 - 2.0 * pixel)];
    [path2 relativeLineToPoint:NSMakePoint(-1.5 * pixel, 1.0 * pixel)];
    [path2 relativeLineToPoint:NSMakePoint(1.5 * pixel, -5.0 * pixel)];
    [path2 relativeLineToPoint:NSMakePoint(1.5 * pixel, 5.0 * pixel)];
    [path2 relativeLineToPoint:NSMakePoint(-1.5 * pixel, -1.0 * pixel)];
    [path2 closePath];
    [path2 setLineWidth:lWidth];
    [path2 fill];

}
/*-------------------------------------*/
- (void)PSAccArrowUp:(float)x1 :(float) y1 :(float)pSize
{
    float lWidth = (pSize / 36.0);
    float pixel = (pSize / 24.0);
    NSBezierPath *path2;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1,y1)];
    [path relativeMoveToPoint:NSMakePoint(0.0, -4.0 * pixel)];
    [path relativeLineToPoint:NSMakePoint(0.0, 8.0 * pixel)];
    [path setLineWidth:lWidth];
    [path stroke];
    path2 = [NSBezierPath bezierPath];
    [path2 moveToPoint:NSMakePoint(x1, y1+4.0 * pixel)];
    [path2 relativeLineToPoint:NSMakePoint(-1.5 * pixel, -1.0 * pixel)];
    [path2 relativeLineToPoint:NSMakePoint(1.5 * pixel, 5.0 * pixel)];
    [path2 relativeLineToPoint:NSMakePoint(1.5 * pixel, -5.0 * pixel)];
    [path2 relativeLineToPoint:NSMakePoint(-1.5 * pixel, 1.0 * pixel)];
    [path2 closePath];
    [path2 setLineWidth:lWidth];
    [path2 fill];
}
/*-------------------------------------*/
#define SM_EIGHT_ARROW_IN (pointSize * -0.01)
#define FLAT_EIGHT_ARROW_IN (pointSize * -0.03)
#define EIGHTH_ARROW_IN (pointSize * -.06)
#define TQS_EIGHTH_ARROW_IN (pointSize * -.12)
#define TQF_EIGHTH_ARROW_IN (pointSize * -.21)
#define NAT_EIGHTH_ARROW_IN (pointSize * .07)
/*-------------------------------------*/
- (void)PSEighthAcc:(float)xPos :(float) yPos :(int)accidental :(float)pointSize
{
    switch (accidental) {
        case QSHARPU:
            [self PSForceQuarterAcc:QS1 :xPos + QSHARP_IN :yPos : pointSize];
            [self PSAccArrowUp:xPos + SM_EIGHT_ARROW_IN :yPos :pointSize];
            break;
        case QSHARPD:
            [self PSForceQuarterAcc:QS1 :xPos + QSHARP_IN :yPos : pointSize];
            [self PSAccArrowDown:xPos + SM_EIGHT_ARROW_IN :yPos :pointSize];
            break;
        case SHARPU:
            [self placeMusicCharAt:CGSharp :1 :xPos + SHARP_IN :yPos :pointSize];
            [self PSAccArrowUp:xPos + EIGHTH_ARROW_IN :yPos :pointSize];
            break;
        case SHARPD:
            [self placeMusicCharAt:CGSharp :1 :xPos + SHARP_IN :yPos :pointSize];
            [self PSAccArrowDown:xPos + EIGHTH_ARROW_IN :yPos :pointSize];
            break;
        case TQSHARPU:
            [self PSForceQuarterAcc:QS3 :xPos + TQSHARP_IN :yPos : pointSize];
            [self PSAccArrowUp:xPos + TQS_EIGHTH_ARROW_IN :yPos :pointSize];
            break;
        case TQSHARPD:
            [self PSForceQuarterAcc:QS3 :xPos + TQSHARP_IN :yPos : pointSize];
            [self PSAccArrowDown:xPos + EIGHTH_ARROW_IN :yPos :pointSize];
            break;
        case NATU:
            [self placeMusicCharAt:CGNatural :1 :xPos + NAT_FLAT_IN :yPos :pointSize];
            [self PSAccArrowUp:xPos + EIGHTH_ARROW_IN :yPos :pointSize];
            break;
        case NATD:
            [self placeMusicCharAt:CGNatural :1 :xPos + NAT_FLAT_IN :yPos :pointSize];
            [self PSAccArrowDown:xPos + EIGHTH_ARROW_IN :yPos :pointSize];
            break;
        case QFLATU:
            [self PSForceQuarterAcc:QF1 :xPos + QFLAT_IN :yPos : pointSize];
            [self PSAccArrowUp:xPos + FLAT_EIGHT_ARROW_IN :yPos :pointSize];
            break;
        case QFLATD:
            [self PSForceQuarterAcc:QF1 :xPos + QFLAT_IN :yPos : pointSize];
            [self PSAccArrowDown:xPos + FLAT_EIGHT_ARROW_IN :yPos :pointSize];
            break;
        case FLATU:
            [self placeMusicCharAt:CGFlat :1 :xPos + NAT_FLAT_IN :yPos :pointSize];
            [self PSAccArrowUp:xPos + FLAT_EIGHT_ARROW_IN :yPos :pointSize];
            break;
        case FLATD:
            [self placeMusicCharAt:CGFlat :1 :xPos + NAT_FLAT_IN :yPos :pointSize];
            [self PSAccArrowDown:xPos + FLAT_EIGHT_ARROW_IN :yPos :pointSize];
            break;
        case TQFLATU:
            [self PSForceQuarterAcc:QF3 :xPos + TQFLAT_IN :yPos : pointSize];
            [self PSAccArrowUp:xPos + TQF_EIGHTH_ARROW_IN :yPos :pointSize];
            break;
        case TQFLATD:
            [self PSForceQuarterAcc:QF3 :xPos + TQFLAT_IN :yPos : pointSize];
            [self PSAccArrowDown:xPos + TQF_EIGHTH_ARROW_IN :yPos :pointSize];
            break;
        case NATARROWU:
            [self PSAccArrowUp:xPos + NAT_EIGHTH_ARROW_IN :yPos :pointSize];
            break;
        case NATARROWD:
            [self PSAccArrowDown:xPos + NAT_EIGHTH_ARROW_IN :yPos :pointSize];
            break;

    }
}
#define ACC_BRACK_X (pointSize * .3)
#define ACC_BRACK_XL (pointSize * .4)
#define ACC_BRACK_Y (pointSize / 4.5)
#define ACC_BRACK_X2 (pointSize * .25)
#define ACC_BRACK_ADJUST (pointSize * 0.05)
#define ACC_BRACK_RED 0.8
/*-------------------------------------*/
- (void)PSBrackEighthAcc:(float)xPos :(float)yPos :(int)accidental :(float)pointSize
{
    pointSize *= ACC_BRACK_RED;
    xPos -= ACC_BRACK_ADJUST;
    [self setMusicFont:pointSize];
    if ([self musicFont] == OPUS_FONT || [self musicFont] == INKPEN_FONT) [self setScriabin:pointSize];
    if (accidental == TQFLATU || accidental == TQFLATD) [self placeMusicCharAt:CGBrackStart :1 :xPos - ACC_BRACK_XL :yPos - ACC_BRACK_Y :pointSize];
    else [self placeMusicCharAt:CGBrackStart :1 :xPos - ACC_BRACK_X :yPos - ACC_BRACK_Y :pointSize];
    [self placeMusicCharAt:CGBrackEnd :1 :xPos + ACC_BRACK_X2 :yPos - ACC_BRACK_Y :pointSize];
    switch (accidental) {
        case QSHARPU:
            [self PSForceQuarterAcc:QS1 :xPos + QSHARP_IN :yPos : pointSize];
            [self PSAccArrowUp:xPos + EIGHTH_ARROW_IN :yPos :pointSize];
            break;
        case QSHARPD:
            [self PSForceQuarterAcc:QS1 :xPos + QSHARP_IN :yPos : pointSize];
            [self PSAccArrowDown:xPos + EIGHTH_ARROW_IN :yPos :pointSize];
            break;
        case SHARPU:
            [self placeMusicCharAt:CGSharp :1 :xPos + SHARP_IN :yPos :pointSize];
            [self PSAccArrowUp:xPos + EIGHTH_ARROW_IN :yPos :pointSize];
            break;
        case SHARPD:
            [self placeMusicCharAt:CGSharp :1 :xPos + SHARP_IN :yPos :pointSize];
            [self PSAccArrowDown:xPos + EIGHTH_ARROW_IN :yPos :pointSize];
            break;
        case TQSHARPU:
            [self PSForceQuarterAcc:QS3 :xPos + TQSHARP_IN :yPos : pointSize];
            [self PSAccArrowUp:xPos + EIGHTH_ARROW_IN :yPos :pointSize];
            break;
        case TQSHARPD:
            [self PSForceQuarterAcc:QS3 :xPos + TQSHARP_IN :yPos : pointSize];
            [self PSAccArrowDown:xPos + EIGHTH_ARROW_IN :yPos :pointSize];
            break;
        case NATU:
            [self placeMusicCharAt:CGNatural :1 :xPos + NAT_FLAT_IN :yPos :pointSize];
            [self PSAccArrowUp:xPos + EIGHTH_ARROW_IN :yPos :pointSize];
            break;
        case NATD:
            [self placeMusicCharAt:CGNatural :1 :xPos + NAT_FLAT_IN :yPos :pointSize];
            [self PSAccArrowDown:xPos + EIGHTH_ARROW_IN :yPos :pointSize];
            break;
        case QFLATU:
            [self PSForceQuarterAcc:QF1 :xPos + QFLAT_IN :yPos : pointSize];
            [self PSAccArrowUp:xPos + EIGHTH_ARROW_IN :yPos :pointSize];
            break;
        case QFLATD:
            [self PSForceQuarterAcc:QF1 :xPos + QFLAT_IN :yPos : pointSize];
            [self PSAccArrowDown:xPos + EIGHTH_ARROW_IN :yPos :pointSize];
            break;
        case FLATU:
            [self placeMusicCharAt:CGFlat :1 :xPos + NAT_FLAT_IN :yPos :pointSize];
            [self PSAccArrowUp:xPos + EIGHTH_ARROW_IN :yPos :pointSize];
            break;
        case FLATD:
            [self placeMusicCharAt:CGFlat :1 :xPos + NAT_FLAT_IN :yPos :pointSize];
            [self PSAccArrowDown:xPos + EIGHTH_ARROW_IN :yPos :pointSize];
            break;
        case TQFLATU:
            [self PSForceQuarterAcc:QF3 :xPos + QFLAT_IN :yPos : pointSize];
            [self PSAccArrowUp:xPos + TQF_EIGHTH_ARROW_IN :yPos :pointSize];
            break;
        case TQFLATD:
            [self PSForceQuarterAcc:QF3 :xPos + QFLAT_IN :yPos : pointSize];
            [self PSAccArrowDown:xPos + TQF_EIGHTH_ARROW_IN :yPos :pointSize];
            break;
        case NATARROWU:
            [self PSAccArrowUp:xPos + NAT_EIGHTH_ARROW_IN :yPos :pointSize];
            break;
        case NATARROWD:
            [self PSAccArrowDown:xPos + NAT_EIGHTH_ARROW_IN :yPos :pointSize];
            break;

    }
}
/*-------------------------------------*/
#define LEDGER_WIDTH .5
#define LEDGER_WIDTH_2 .55
#define LEDGER_LINE_WIDTH .025
/*-------------------------------------*/
- (void)PSDrawLedgersDown:(float)xPos :(float) yPos :(float) lineHeight :(float) yMax :(float) pSize :(float) sSize :(int)font
{
    float ledgerWidth;
    if (font == ENGRAVER_FONT || font == OPUS_FONT || font == INKPEN_FONT || font == VIENNA_FONT || font == BROADWAY_FONT)
        ledgerWidth = pSize * LEDGER_WIDTH_2;
    else ledgerWidth = pSize * LEDGER_WIDTH;
    float liney1;
    BOOL antiOn = calcAntialiasingOn();
    CGContextRef  ctx = [[NSGraphicsContext currentContext] CGContext];
    xPos -= (pSize *.1);
    NSBezierPath *path = [NSBezierPath bezierPath];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);
        while (yMax <= yPos) {
            liney1 = (float)(int)(yPos) + 0.5;
            [path moveToPoint:NSMakePoint(xPos, liney1)];
            [path relativeLineToPoint:NSMakePoint(ledgerWidth, 0.0)];
            yPos -= lineHeight;
        }
        [path setLineWidth: .10];
        [path stroke];
        CGContextSetShouldAntialias(ctx, 1);  //Disable for
    }
    else {
        while (yMax <= yPos) {
            [path moveToPoint:NSMakePoint(xPos, yPos)];
            [path relativeLineToPoint:NSMakePoint(ledgerWidth, 0.0)];
            yPos -= lineHeight;
        }
        [path setLineWidth:sSize * LEDGER_LINE_WIDTH];
        [path stroke];
    }
}
/*-------------------------------------*/
- (void)PSDrawLedgersUp:(float)xPos :(float) yPos :(float) lineHeight :(float) yMax :(float) pSize :(float) sSize :(int)font
{
    float ledgerWidth;
    if (font == ENGRAVER_FONT || font == OPUS_FONT || font == INKPEN_FONT || font == VIENNA_FONT || font == BROADWAY_FONT)
        ledgerWidth = pSize * LEDGER_WIDTH_2;
    else ledgerWidth = pSize * LEDGER_WIDTH;
    float liney1;
    BOOL antiOn = calcAntialiasingOn();
    CGContextRef  ctx = [[NSGraphicsContext currentContext] CGContext];
    xPos -= (pSize *.1);

    NSBezierPath *path = [NSBezierPath bezierPath];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);
        while (yMax >= yPos) {
            liney1 = (float)(int)(yPos) + 0.5;
            [path moveToPoint:NSMakePoint(xPos, liney1)];
            [path relativeLineToPoint:NSMakePoint(ledgerWidth, 0.0)];
            yPos += lineHeight;
        }
        [path setLineWidth: .10];
        [path stroke];
        CGContextSetShouldAntialias(ctx, 1);
    }
    else {
        while (yMax >= yPos) {
            [path moveToPoint:NSMakePoint(xPos, yPos)];
            [path relativeLineToPoint:NSMakePoint(ledgerWidth, 0.0)];
            yPos += lineHeight;
        }
        [path setLineWidth:sSize * LEDGER_LINE_WIDTH];
        [path stroke];
    }
}
/*-------------------------------------*/
#define WIDE_LEDGER_WIDTH .7
/*-------------------------------------*/
- (void)PSDrawWideLedgersDown:(float)xPos :(float) yPos :(float) lineHeight :(float) yMax :(float) pSize :(float) sSize
{
    float ledgerWidth = pSize * WIDE_LEDGER_WIDTH;
    float liney1;
    BOOL antiOn = calcAntialiasingOn();
    CGContextRef  ctx = [[NSGraphicsContext currentContext] CGContext];
    xPos -= (pSize *.1);
    NSBezierPath *path = [NSBezierPath bezierPath];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);
        while (yMax <= yPos) {
            liney1 = (float)(int)(yPos) + 0.5;
            [path moveToPoint:NSMakePoint(xPos, liney1)];
            [path relativeLineToPoint:NSMakePoint(ledgerWidth, 0.0)];
            yPos -= lineHeight;
        }
        [path setLineWidth: .10];
        [path stroke];
        CGContextSetShouldAntialias(ctx, 1);  //Disable for
   }
    else {
        while (yMax <= yPos) {
            [path moveToPoint:NSMakePoint(xPos, yPos)];
            [path relativeLineToPoint:NSMakePoint(ledgerWidth, 0.0)];
            yPos -= lineHeight;
        }
        [path setLineWidth:sSize * LEDGER_LINE_WIDTH];
        [path stroke];
    }
}
/*-------------------------------------*/
- (void)PSDrawWideLedgersUp:(float)xPos :(float) yPos :(float) lineHeight :(float) yMax :(float) pSize :(float) sSize
{
    float ledgerWidth = pSize * WIDE_LEDGER_WIDTH;
    float liney1;
    BOOL antiOn = calcAntialiasingOn();
    CGContextRef  ctx = [[NSGraphicsContext currentContext] CGContext];
    xPos -= (pSize *.1);
    NSBezierPath *path = [NSBezierPath bezierPath];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);
        while (yMax >= yPos) {
            liney1 = (float)(int)(yPos) + 0.5;
            [path moveToPoint:NSMakePoint(xPos, liney1)];
            [path relativeLineToPoint:NSMakePoint(ledgerWidth, 0.0)];
            yPos += lineHeight;
        }
        [path setLineWidth: .10];
        [path stroke];
        CGContextSetShouldAntialias(ctx, 1);
    }
    else {
        
        while (yMax >= yPos) {
            [path moveToPoint:NSMakePoint(xPos, yPos)];
            [path relativeLineToPoint:NSMakePoint(ledgerWidth, 0.0)];
            yPos += lineHeight;
        }
        [path setLineWidth:sSize * LEDGER_LINE_WIDTH];
        [path stroke];
    }
}
/*-------------------------------------*/
#define MED_LEDGER_WIDTH_1 .55
#define MED_LEDGER_WIDTH_2 .59
#define MED_LEDGER_WIDTH_3 .65

- (void)PSDrawMedLedgersDown:(float)xPos :(float) yPos :(float) lineHeight :(float) yMax :(float) pSize :(float) sSize :(int)font
{
    float ledgerWidth;
    if (font == VIENNA_FONT) ledgerWidth = pSize * MED_LEDGER_WIDTH_1;
    else if (font == SCRIABIN_FONT || font == OLDSCRIABIN_FONT || font == SWING_FONT || font == SONATA_FONT || font == SONATASTD_FONT
             || font == PETRUCCI_FONT) ledgerWidth = pSize * MED_LEDGER_WIDTH_2;
    else ledgerWidth = pSize * MED_LEDGER_WIDTH_3;
    float liney1;
    BOOL antiOn = calcAntialiasingOn();
    CGContextRef  ctx = [[NSGraphicsContext currentContext] CGContext];
    xPos -= (pSize *.1);
    NSBezierPath *path = [NSBezierPath bezierPath];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);
        while (yMax <= yPos) {
            liney1 = (float)(int)(yPos) + 0.5;
            [path moveToPoint:NSMakePoint(xPos, liney1)];
            [path relativeLineToPoint:NSMakePoint(ledgerWidth, 0.0)];
            yPos -= lineHeight;
        }
        [path setLineWidth: .10];
        [path stroke];
        CGContextSetShouldAntialias(ctx, 1);  //Disable for
    }
    else {
        while (yMax <= yPos) {
            [path moveToPoint:NSMakePoint(xPos, yPos)];
            [path relativeLineToPoint:NSMakePoint(ledgerWidth, 0.0)];
            yPos -= lineHeight;
        }
        [path setLineWidth:sSize * LEDGER_LINE_WIDTH];
        [path stroke];
    }
}
/*-------------------------------------*/
- (void)PSDrawMedLedgersUp:(float)xPos :(float) yPos :(float) lineHeight :(float) yMax :(float) pSize :(float) sSize :(int)font
{
    float ledgerWidth;
    if (font == VIENNA_FONT) ledgerWidth = pSize * MED_LEDGER_WIDTH_1;
    else if (font == SCRIABIN_FONT || font == OLDSCRIABIN_FONT || font == SWING_FONT || font == SONATA_FONT || font == SONATASTD_FONT
             || font == PETRUCCI_FONT) ledgerWidth = pSize * MED_LEDGER_WIDTH_2;
    else ledgerWidth = pSize * MED_LEDGER_WIDTH_3;
    float liney1;
    BOOL antiOn = calcAntialiasingOn();
    CGContextRef  ctx = [[NSGraphicsContext currentContext] CGContext];
    xPos -= (pSize *.1);
    NSBezierPath *path = [NSBezierPath bezierPath];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);
        while (yMax >= yPos) {
            liney1 = (float)(int)(yPos) + 0.5;
            [path moveToPoint:NSMakePoint(xPos, liney1)];
            [path relativeLineToPoint:NSMakePoint(ledgerWidth, 0.0)];
            yPos += lineHeight;
        }
        [path setLineWidth: .10];
        [path stroke];
        CGContextSetShouldAntialias(ctx, 1);
    }
    else {
        
        while (yMax >= yPos) {
            [path moveToPoint:NSMakePoint(xPos, yPos)];
            [path relativeLineToPoint:NSMakePoint(ledgerWidth, 0.0)];
            yPos += lineHeight;
        }
        [path setLineWidth:sSize * LEDGER_LINE_WIDTH];
        [path stroke];
    }
}
/*-------------------------------------*/
- (void)drawMusicInContext:(CGContextRef)cgContext :(int)code :(size_t) len :(float) xPos :(float) yPos :(float) pSize
{
}
/*-------------------------------------*/
- (void)placeMusicCharCodeAt:(int)code :(size_t)len :(float) xPos :(float) yPos :(float)pSize
{
    CGGlyph *g = [self glyphFromCode:code];
    [self placeMusicCharAt:g :len :xPos :yPos :pSize];
}
/*-------------------------------------*/
- (void)placeMusicCharsAt:(nonnull CGGlyph[])buffer :(size_t)len :(float) xPos :(float) yPos :(float)pSize
{
    float offX = 0.0;
     float offY = 0.0;
    CGContextRef  cgContext = [[NSGraphicsContext currentContext] CGContext];
     int wFont = [self musicFont];
     if (wFont == SCRIABIN_FONT) {
         if (buffer[0] == SCR_eFlagDown || buffer[0] == SCR_sFlagDown) offY = pSize *-.2;
     }
     else if (wFont == OLDSCRIABIN_FONT) {
         if (buffer[0] == OLDSCR_eFlagDown || buffer[0] == OLDSCR_sFlagDown) offY = pSize *-.2;
     }
     else if (wFont == SONATA_FONT || wFont == SONATASTD_FONT) {}
     else  {
         offY = masterYOffset[buffer[0]];
         if (offY != 0.0) offY = offY * pSize / 24.0;
         offX = masterXOffset[buffer[0]];
         if (offX != 0.0) offX = offX * pSize / 24.0;
     }
     xPos += offX;
     yPos += offY;
     NSPoint positions[len];
     CGSize advances[len];
     
    CGFontRef cFont = CTFontCopyGraphicsFont((__bridge CTFontRef)mFont, nil);
     
    CTFontGetAdvancesForGlyphs((__bridge CTFontRef)mFont, kCTFontOrientationDefault, buffer, advances, len);
     for (NSInteger i = 0; i < len; ++i) {
         positions[i] = CGPointMake(xPos, yPos);
         CGSize advance = advances[i];
         xPos += advance.width;
         yPos += advance.height;
     }
     CGContextSaveGState(cgContext);
     CGContextSetFont(cgContext, cFont);
     CGContextSetFontSize(cgContext, [mFont pointSize]);
     CGContextSetTextMatrix( cgContext, CGAffineTransformIdentity);
     CGContextShowGlyphsAtPositions(cgContext, buffer, positions, len);
     CGContextRestoreGState(cgContext);
}
/*-------------------------------------*/
- (void)placeSwingStringAt:(char *)str :(float)xPos :(float)yPos :(float)pSize
{
    yPos += 0.0;
    xPos += 0.0;
    NSFont *iFont = [NSFont fontWithName:@"Swing" size:pSize * 1.0];
    CGContextRef  cgContext = [[NSGraphicsContext currentContext] CGContext];
    CGContextSaveGState(cgContext);
    NSString *string = [NSString stringWithUTF8String:str];
    NSAttributedString *aString = [[NSAttributedString alloc] initWithString:string attributes:@{NSFontAttributeName:iFont}];
    CTLineRef line = CTLineCreateWithAttributedString((__bridge CFAttributedStringRef)aString);
    CFArrayRef runArray = CTLineGetGlyphRuns(line);
    const CTRunRef run = (CTRunRef)CFArrayGetValueAtIndex(runArray, 0);
    CFIndex glyphCount = CTRunGetGlyphCount(run);
    CGGlyph glyphs[glyphCount];
    NSPoint glyphPositions[glyphCount];
    CTRunGetGlyphs(run, CFRangeMake(0,glyphCount), glyphs);
    CTRunGetPositions(run, CFRangeMake(0,glyphCount), glyphPositions);
    for (int i = 0; i < glyphCount; ++i) {
        glyphPositions[i].x += xPos;
        glyphPositions[i].y += yPos;
    }
    CTFontDrawGlyphs((__bridge CTFontRef)iFont, glyphs, glyphPositions, glyphCount, cgContext);
    CGContextRestoreGState(cgContext);
}

/*-------------------------------------*/
- (void)placeInkpenStringAt:(char *)str :(float)xPos :(float)yPos :(float) pSize
{
    yPos += 0.0;
    xPos += 0.0;
    NSFont *iFont = [NSFont fontWithName:@"Inkpen2Text" size:pSize * .65];
    CGContextRef  cgContext = [[NSGraphicsContext currentContext] CGContext];
    CGContextSaveGState(cgContext);
    NSString *string = [NSString stringWithUTF8String:str];
    NSAttributedString *aString = [[NSAttributedString alloc] initWithString:string attributes:@{NSFontAttributeName:iFont}];
    CTLineRef line = CTLineCreateWithAttributedString((__bridge CFAttributedStringRef)aString);
    CFArrayRef runArray = CTLineGetGlyphRuns(line);
    const CTRunRef run = (CTRunRef)CFArrayGetValueAtIndex(runArray, 0);
    CFIndex glyphCount = CTRunGetGlyphCount(run);
    CGGlyph glyphs[glyphCount];
    NSPoint glyphPositions[glyphCount];
    CTRunGetGlyphs(run, CFRangeMake(0,glyphCount), glyphs);
    CTRunGetPositions(run, CFRangeMake(0,glyphCount), glyphPositions);
    for (int i = 0; i < glyphCount; ++i) {
        glyphPositions[i].x += xPos;
        glyphPositions[i].y += yPos;
    }
    CTFontDrawGlyphs((__bridge CTFontRef)iFont, glyphs, glyphPositions, glyphCount, cgContext);
    CGContextRestoreGState(cgContext);
}
/*-------------------------------------*/
- (void)placeOpusStringAt:(char *)str :(float)xPos :(float)yPos :(float)pSize
{
    yPos += 0.0;
    xPos += 0.0;
    NSFont *iFont = [NSFont fontWithName:@"OpusText" size:pSize * .55];
    CGContextRef  cgContext = [[NSGraphicsContext currentContext] CGContext];
    CGContextSaveGState(cgContext);
    NSString *string = [NSString stringWithUTF8String:str];
    NSAttributedString *aString = [[NSAttributedString alloc] initWithString:string attributes:@{NSFontAttributeName:iFont}];
    CTLineRef line = CTLineCreateWithAttributedString((__bridge CFAttributedStringRef)aString);
    CFArrayRef runArray = CTLineGetGlyphRuns(line);
    const CTRunRef run = (CTRunRef)CFArrayGetValueAtIndex(runArray, 0);
    CFIndex glyphCount = CTRunGetGlyphCount(run);
    CGGlyph glyphs[glyphCount];
    NSPoint glyphPositions[glyphCount];
    CTRunGetGlyphs(run, CFRangeMake(0,glyphCount), glyphs);
    CTRunGetPositions(run, CFRangeMake(0,glyphCount), glyphPositions);
    for (int i = 0; i < glyphCount; ++i) {
        glyphPositions[i].x += xPos;
        glyphPositions[i].y += yPos;
    }
    CTFontDrawGlyphs((__bridge CTFontRef)iFont, glyphs, glyphPositions, glyphCount, cgContext);
    CGContextRestoreGState(cgContext);
}
/*-------------------------------------*/
- (void)placeMusicCharAt:(nonnull CGGlyph[])buffer :(size_t)len :(float) xPos :(float) yPos :(float) pSize
{
    float offX = 0.0;
    float offY = 0.0;
    CGContextRef  cgContext = [[NSGraphicsContext currentContext] CGContext];
    int wFont = [self musicFont];
    if (wFont == SCRIABIN_FONT) {
        if (buffer[0] == SCR_eFlagDown || buffer[0] == SCR_sFlagDown) offY = pSize *-.2;
    }
    else if (wFont == OLDSCRIABIN_FONT) {
        if (buffer[0] == OLDSCR_eFlagDown || buffer[0] == OLDSCR_sFlagDown) offY = pSize *-.2;
    }
    else if (wFont == SONATA_FONT || wFont == SONATASTD_FONT) {}
    else  {
        offY = masterYOffset[buffer[0]];
        if (offY != 0.0) offY = offY * pSize / 24.0;
        offX = masterXOffset[buffer[0]];
        if (offX != 0.0) offX = offX * pSize / 24.0;
    }
    xPos += offX;
    yPos += offY;
    NSPoint positions[len];
    CGSize advances[len];
    CGFontRef cFont = CTFontCopyGraphicsFont((__bridge CTFontRef)mFont, nil);
    
    CTFontGetAdvancesForGlyphs((__bridge CTFontRef)mFont, kCTFontOrientationDefault, buffer, advances, len);
    for (NSInteger i = 0; i < len; ++i) {
        positions[i] = CGPointMake(xPos, yPos);
        CGSize advance = advances[i];
        xPos += advance.width;
        yPos += advance.height;
    }
    CGContextSaveGState(cgContext);
    CGContextSetFont(cgContext, cFont);
    CGContextSetFontSize(cgContext, [mFont pointSize]);
    CGContextSetTextMatrix( cgContext, CGAffineTransformIdentity);
    CGContextShowGlyphsAtPositions(cgContext, buffer, positions, len);
    CGContextRestoreGState(cgContext);
}
/*-------------------------------------*/
- (void)placeTupletCharsAt:(nonnull CGGlyph[])buffer :(size_t)len :(float) xPos :(float) yPos :(float)pSize
{
    CGContextRef  cgContext = [[NSGraphicsContext currentContext] CGContext];
    NSPoint positions[len];
    CGSize advances[len];
    CGFontRef cFont = CTFontCopyGraphicsFont((__bridge CTFontRef)mFont, nil);
    CTFontGetAdvancesForGlyphs((__bridge CTFontRef)mFont, kCTFontOrientationDefault, buffer, advances, len);
    for (NSInteger i = 0; i < len; ++i) {
          positions[i] = CGPointMake(xPos, yPos);
          CGSize advance = advances[i];
          xPos += advance.width;
          yPos += advance.height;
      }
    CGContextSaveGState(cgContext);
    CGContextSetFont(cgContext, cFont);
    CGContextSetFontSize(cgContext, [mFont pointSize]);
    CGContextSetTextMatrix( cgContext, CGAffineTransformIdentity);
    CGContextShowGlyphsAtPositions(cgContext, buffer, positions, len);
    CGContextRestoreGState(cgContext);
}
/*-------------------------------------*/
- (void)placeScriabinCharCodeAt:(int)code :(size_t)len :(float) xPos :(float) yPos :(float) pSize
{
    CGGlyph *g = [self glyphFromCode:code];
    [self placeScriabinCharAt:g :len :xPos :yPos :pSize];
}
/*-------------------------------------*/
- (void)placeScriabinCharAt:(nonnull CGGlyph[])buffer :(size_t)len :(float) xPos :(float) yPos :(float) pSize
{
    
    NSFont *font = [NSFont fontWithName:@"Scriabin" size:pSize];
    CGContextRef  cgContext = [[NSGraphicsContext currentContext] CGContext];
    CGContextSaveGState(cgContext);
    CGContextSetTextMatrix(cgContext, CGAffineTransformIdentity);
    NSPoint point = CGPointMake(xPos, yPos);
    const NSPoint* positions = &point;
    CTFontDrawGlyphs((__bridge CTFontRef)font, buffer, positions, len,  cgContext);
    CGContextRestoreGState(cgContext);

}
/*-------------------------------------*/
- (void)placeGlyphAt:(nonnull CGGlyph[])buffer :(size_t)len :(float)xPos :(float)yPos :(NSFont *)font
{
     CGContextRef  cgContext = [[NSGraphicsContext currentContext] CGContext];
     CGContextSaveGState(cgContext);
     CGContextSetTextMatrix(cgContext, CGAffineTransformIdentity);
     NSPoint point = CGPointMake(xPos, yPos);
     const NSPoint* positions = &point;
    CTFontDrawGlyphs((__bridge CTFontRef)font, buffer, positions, len,  cgContext);
     CGContextRestoreGState(cgContext);
}
/*-------------------------------------*/
- (void)placeMusicGlyphsAt:(nonnull CGGlyph[])buffer :(size_t)len :(float)xPos :(float) yPos
{
    yPos += 0.0;
    xPos += 0.0;
    CGContextRef  cgContext = [[NSGraphicsContext currentContext] CGContext];
    CGContextSaveGState(cgContext);
    NSString *string = [NSString stringWithCharacters:buffer length:len];
    NSAttributedString *aString = [[NSAttributedString alloc] initWithString:string attributes:@{NSFontAttributeName:mFont}];
    CTLineRef line = CTLineCreateWithAttributedString((__bridge CFAttributedStringRef)aString);
    CFArrayRef runArray = CTLineGetGlyphRuns(line);
    const CTRunRef run = (CTRunRef)CFArrayGetValueAtIndex(runArray, 0);
    CFIndex glyphCount = CTRunGetGlyphCount(run);
    CGGlyph glyphs[glyphCount];
    NSPoint glyphPositions[glyphCount];
    CTRunGetGlyphs(run, CFRangeMake(0,glyphCount), glyphs);
    CTRunGetPositions(run, CFRangeMake(0,glyphCount), glyphPositions);
    for (int i = 0; i < glyphCount; ++i) {
        glyphPositions[i].x += xPos;
        glyphPositions[i].y += yPos;
    }
    CTFontDrawGlyphs((__bridge CTFontRef)mFont, glyphs, glyphPositions, glyphCount, cgContext);
    CGContextRestoreGState(cgContext);
}

/*-------------------------------------*/
- (void)placeCharAt:(char *)str :(float)xPos :(float)yPos :(NSFont *)font
{
 #ifdef NA_VERSION_3  // try this....
        yPos -= [font pointSize] * .15;
        xPos += 0.0;
    #elif NA_VERSION_2  // thy this....
        yPos += [font pointSize] * .1;
        xPos += 0.0;
    #else
        yPos -= [font pointSize] * .25;
        xPos += [font pointSize] * .1;
    #endif
    CGContextRef  cgContext = [[NSGraphicsContext currentContext] CGContext];
    CGContextSaveGState(cgContext);
    CGContextSetTextMatrix( cgContext, CGAffineTransformIdentity);
    CGContextSetTextDrawingMode (cgContext, kCGTextFill);
    NSString *drawString = [NSString stringWithCString:str encoding:NSASCIIStringEncoding];
    NSPoint pos = NSMakePoint(xPos, yPos);
    [drawString drawAtPoint:pos withAttributes:@{NSFontAttributeName:font}];
    CGContextRestoreGState(cgContext);
}
/*-------------------------------------*/
- (void)placeColouredStringAt:(NSString *)str :(float) xPos :(float) yPos :(NSFont *)font :(NSColor *)colour
{
    CGContextRef  ctx = [[NSGraphicsContext currentContext] CGContext];
    NSDictionary* fontAttrs = [NSDictionary dictionaryWithObjectsAndKeys:
                               colour, NSForegroundColorAttributeName,
                               font, NSFontAttributeName,
                               nil];
    CGContextSaveGState(ctx);
    [str drawAtPoint:NSMakePoint(xPos, yPos) withAttributes:fontAttrs];
    CGContextRestoreGState(ctx);
    CGContextSetTextMatrix(ctx, CGAffineTransformIdentity);
}
/*-------------------------------------*/
- (void)placeColouredCharAt:(char *)str :(float)xPos :(float)yPos :(NSFont *)font :(NSColor *)colour
{
#ifdef NA_VERSION_3  // try this....
    yPos -= [font pointSize] * .15;
    xPos += 0.0;
#elif NA_VERSION_2  // thy this....
    yPos += [font pointSize] * .1;
    xPos += 0.0;
#else
    yPos -= [font pointSize] * .25;
    xPos += [font pointSize] * .1;
#endif
    CGContextRef  ctx = [[NSGraphicsContext currentContext] CGContext];
    NSDictionary* fontAttrs = [NSDictionary dictionaryWithObjectsAndKeys:
                               colour, NSForegroundColorAttributeName,
                               font, NSFontAttributeName,
                               nil];
    NSString *string = [NSString stringWithCString:str encoding:NSASCIIStringEncoding];
    CGContextSaveGState(ctx);
    [string drawAtPoint:NSMakePoint(xPos, yPos) withAttributes:fontAttrs];
    CGContextRestoreGState(ctx);
    CGContextSetTextMatrix(ctx, CGAffineTransformIdentity);
}
/*-------------------------------------*/
#define THIN_GLISS_WIDTH (pSize / 48)
#define MEDIUM_GLISS_WIDTH (pSize / 24)
#define THICK_GLISS_WIDTH (pSize / 12)
/*-------------------------------------*/
- (void)PSGlissNote:(int)type :(float)xStart :(float)yStart :(float)xEnd :(float)yEnd :(float)pSize :(int)glissLineType
{
    int font = [self musicFont];
    switch (type) {
        case NO_GLISS_TYPE: break;
        case THIN_GLISS:
            [self PSDrawLinePath:xStart : yStart : xEnd : yEnd : THIN_GLISS_WIDTH : glissLineType]; break;
        case MEDIUM_GLISS:
            [self PSDrawLinePath:xStart : yStart : xEnd : yEnd : MEDIUM_GLISS_WIDTH : glissLineType]; break;
        case THICK_GLISS:
            [self PSDrawLinePath:xStart : yStart : xEnd : yEnd : THICK_GLISS_WIDTH : glissLineType]; break;
        case THIN_WIGGLE_GLISS:
            [self PSGliss:xStart : yStart : xEnd : yEnd : pSize*.75 : font]; break;
        case THICK_WIGGLE_GLISS:
            [self PSGliss:xStart : yStart : xEnd : yEnd : pSize*1.5 : font]; break;
        case THIN_DOTTED_GLISS:
            [self PSSetDotted:pSize];
            [self PSDrawLinePath:xStart : yStart : xEnd : yEnd : THIN_GLISS_WIDTH : glissLineType];
            [self PSSetSolid:pSize];
            break;
       case THICK_DOTTED_GLISS:
            [self PSSetDotted:pSize];
            [self PSDrawLinePath:xStart : yStart : xEnd : yEnd : MEDIUM_GLISS_WIDTH : glissLineType];
            [self PSSetSolid:pSize];
        case DOTTED_GLISS:
            [self PSSetDotted:pSize];
            [self PSDrawLinePath:xStart : yStart : xEnd : yEnd : THIN_GLISS_WIDTH : glissLineType];
            [self PSSetSolid:pSize];
            break;
    }
}
/*-------------------------------------*/
- (void)PSDrawLinePath:(float) xStart :(float) yStart :(float) xEnd  :(float) yEnd :(float) lWidth :(int)glissLineType
{
    NSBezierPath *path = [NSBezierPath bezierPath];
    switch(glissLineType) {
        case 0:
            [path setLineWidth:lWidth];
            [path moveToPoint:NSMakePoint(xStart, yStart)];
            [path lineToPoint:NSMakePoint(xEnd, yEnd)];
            [path stroke];
            break;
        case 1:
            [path setLineWidth:lWidth];
            [path moveToPoint:NSMakePoint(xStart, yStart)];
            [path curveToPoint:NSMakePoint(xEnd, yEnd)
                controlPoint1:NSMakePoint((xStart+xEnd) / 2.0, yStart)
                controlPoint2:NSMakePoint(xEnd, (yStart+yEnd) / 2.0)];
            [path stroke];
            break;
        case 2:
            [path setLineWidth:lWidth];
            [path moveToPoint:NSMakePoint(xStart, yStart)];
            [path curveToPoint:NSMakePoint(xEnd, yEnd)
                 controlPoint1:NSMakePoint(((xEnd-xStart) * .75) + xStart, yStart)
                 controlPoint2:NSMakePoint(xEnd, ((yEnd-yStart) * .25) + yStart)];
            [path stroke];
            break;
        case 3:
            [path setLineWidth:lWidth];
            [path moveToPoint:NSMakePoint(xStart, yStart)];
            [path curveToPoint:NSMakePoint(xEnd, yEnd)
                 controlPoint1:NSMakePoint(xEnd, yStart)
                 controlPoint2:NSMakePoint(xEnd, yStart)];
            [path stroke];
            break;
        default:
            [self drawLineWithWidth:xStart :yStart :xEnd :yEnd :lWidth]; break;
    }
}
/*-------------------------------------*/
- (void)PSBerioFlagBelow:(float) x1 :(float) y1 :(float) pSize :(int)numBeams
{
    register int i;
    float height = [NSApp beamThickness] * pSize;
    float bDistance = [NSApp beamSpacing] * pSize;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:0.25];
    for (i = 0; i < numBeams; i++) {
        [path moveToPoint:NSMakePoint(x1, y1)];
        [path relativeLineToPoint:NSMakePoint(pSize*.275, pSize*.2)];
        [path relativeLineToPoint:NSMakePoint(0.0, height)];
        [path relativeLineToPoint:NSMakePoint(pSize*-.275, pSize*-.2)];
        [path relativeLineToPoint:NSMakePoint(0.0, -height)];
        y1 += bDistance;
    }
    [path closePath];
    [path fill];
}
/*-------------------------------------*/
- (void)PSBerioFlagAbove:(float) x1 :(float) y1 :(float) pSize  :(int)numBeams
{
    register int i;
    float height = [NSApp beamThickness] * pSize;
    float bDistance = [NSApp beamSpacing] * pSize;

    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:0.25];
    for (i = 0; i < numBeams ; i++) {
        [path moveToPoint:NSMakePoint(x1, y1)];
        [path relativeLineToPoint:NSMakePoint(pSize*.275, pSize*-.2)];
        [path relativeLineToPoint:NSMakePoint(0.0, -height)];
        [path relativeLineToPoint:NSMakePoint(pSize*-.275, pSize*.2)];
        [path relativeLineToPoint:NSMakePoint(0.0, height)];
        y1 -= bDistance;
    }
    [path closePath];
    [path fill];
}
/****************************************/
- (void)PSDrawFermataSmall:(float) x1 :(float) y1 :(float) pSize  :(int)type
{
    float hWidth = pSize * 7.0 / 24.0;
    float height = pSize * 6.0 / 24.0;
    float dotRadius = pSize * 1.3 / 24.0;
    float dotWidth = dotRadius*2.0;
    if (type == FERMATA_ABOVE) {
        y1 +=(pSize/12.0);
        NSBezierPath *path = [NSBezierPath bezierPath];
        [path appendBezierPathWithOvalInRect:NSMakeRect(x1-dotRadius,y1-dotRadius,dotWidth, dotWidth)];
        [path closePath];
        [path fill];
        NSBezierPath *path2 = [NSBezierPath bezierPath];
        [path2 setLineWidth:pSize / 8.0];
        [path2 moveToPoint:NSMakePoint(x1-hWidth,y1+height)];
        [path2 relativeLineToPoint:NSMakePoint(hWidth*2.0, 0.0)];
        [path2 stroke];
        [path2 setLineWidth:pSize / 48.0];
        [path2 moveToPoint:NSMakePoint(x1-hWidth,y1+height+(pSize / 16.0))];
        [path2 relativeLineToPoint:NSMakePoint(0.0, -(height+(pSize / 12.0)))];
        [path2 moveToPoint:NSMakePoint(x1+hWidth,y1+height+(pSize / 16.0))];
        [path2 relativeLineToPoint:NSMakePoint(0.0, -(height+(pSize / 12.0)))];
        [path2 stroke];
    }
    else {
         y1 -=(pSize/12.0);
        NSBezierPath *path = [NSBezierPath bezierPath];
        [path appendBezierPathWithOvalInRect:NSMakeRect(x1-dotRadius,y1-dotRadius,dotWidth, dotWidth)];
        [path closePath];
        [path fill];
        NSBezierPath *path2 = [NSBezierPath bezierPath];
        [path2 setLineWidth:pSize / 8.0];
        [path2 moveToPoint:NSMakePoint(x1-hWidth,y1-height)];
        [path2 relativeLineToPoint:NSMakePoint(hWidth*2.0, 0.0)];
        [path2 stroke];
        [path2 setLineWidth:pSize / 48.0];
        [path2 moveToPoint:NSMakePoint(x1-hWidth,y1-height-(pSize / 16.0))];
        [path2 relativeLineToPoint:NSMakePoint(0.0, height+(pSize / 12.0))];
        [path2 moveToPoint:NSMakePoint(x1+hWidth,y1-height-(pSize / 16.0))];
        [path2 relativeLineToPoint:NSMakePoint(0.0, height+(pSize / 12.0))];
        [path2 stroke];
    }
}
/****************************************/
- (void)PSDrawFermataLarge:(float) x1 :(float) y1 :(float) pSize :(int)type
{
   float hWidth = pSize * 9.0 / 24.0;
    float height = pSize * 6.0 / 24.0;
    float dotRadius = pSize * 1.5 / 24.0;
    float dotWidth = dotRadius*2.0;
    if (type == FERMATA_ABOVE) {
        y1 +=(pSize/12.0);
        NSBezierPath *path = [NSBezierPath bezierPath];
        [path appendBezierPathWithOvalInRect:NSMakeRect(x1-dotRadius,y1-dotRadius,dotWidth, dotWidth)];
        [path closePath];
        [path fill];
        NSBezierPath *path2 = [NSBezierPath bezierPath];
        [path2 setLineWidth:pSize / 6.0];
        [path2 moveToPoint:NSMakePoint(x1-hWidth,y1+height)];
        [path2 relativeLineToPoint:NSMakePoint(hWidth*2.0, 0.0)];
        [path2 stroke];
        [path2 setLineWidth:pSize / 24.0];
        [path2 moveToPoint:NSMakePoint(x1-hWidth,y1+height+(pSize / 12.0))];
        [path2 relativeLineToPoint:NSMakePoint(0.0, -(height+(pSize / 8.0)))];
        [path2 moveToPoint:NSMakePoint(x1+hWidth,y1+height+(pSize / 12.0))];
        [path2 relativeLineToPoint:NSMakePoint(0.0, -(height+(pSize / 8.0)))];
        [path2 stroke];
    }
    else {
         y1 -=(pSize/12.0);
        NSBezierPath *path = [NSBezierPath bezierPath];
        [path appendBezierPathWithOvalInRect:NSMakeRect(x1-dotRadius,y1-dotRadius,dotWidth, dotWidth)];
        [path closePath];
        [path fill];
        NSBezierPath *path2 = [NSBezierPath bezierPath];
        [path2 setLineWidth:pSize / 6.0];
        [path2 moveToPoint:NSMakePoint(x1-hWidth,y1-height)];
        [path2 relativeLineToPoint:NSMakePoint(hWidth*2.0, 0.0)];
        [path2 stroke];
        [path2 setLineWidth:pSize / 24.0];
        [path2 moveToPoint:NSMakePoint(x1-hWidth,y1-height-(pSize / 12.0))];
        [path2 relativeLineToPoint:NSMakePoint(0.0, height+(pSize / 8.0))];
        [path2 moveToPoint:NSMakePoint(x1+hWidth,y1-height-(pSize / 12.0))];
        [path2 relativeLineToPoint:NSMakePoint(0.0, height+(pSize / 8.0))];
        [path2 stroke];
    }
}
/****************************************/
- (void)PSFermSlash:(float) x1 :(float) y1 :(float) pSize
{
    x1 -= (pSize / 8.0);
    y1 -= (pSize / 8.0);
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:(pSize / 18.0)];
    [path moveToPoint:NSMakePoint(x1,y1)];
    [path relativeLineToPoint:NSMakePoint(pSize/4.0, pSize/ 2.0)];
    [path relativeMoveToPoint:NSMakePoint(pSize/-12.0, pSize/-2.0)];
    [path relativeLineToPoint:NSMakePoint(pSize/4.0, pSize/ 2.0)];
    [path stroke];
}
/****************************************/
- (void)PSShiftLeft :(float) midX :(float) midY
{
    NSBezierPath *path2;
    midX -= 9.0;
    [[NSColor redColor] set];
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:1.0];
    [path moveToPoint:NSMakePoint(midX,midY)];
    [path relativeLineToPoint:NSMakePoint(3.0, 3.0)];
    [path relativeLineToPoint:NSMakePoint(14.0, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, -6.0)];
    [path relativeLineToPoint:NSMakePoint(-14.0, 0.0)];
    [path relativeLineToPoint:NSMakePoint(-3.0, 3.0)];
    [path closePath];
    [path stroke];
    [[NSColor blackColor] set];
    path2 = [NSBezierPath bezierPath];
    [path2 setLineWidth:1.0];
    [path2 moveToPoint:NSMakePoint(midX+7,midY)];
    [path2 relativeLineToPoint:NSMakePoint(4.0, 0.0)];
    [path2 moveToPoint:NSMakePoint(midX+9,midY-2)];
    [path2 relativeLineToPoint:NSMakePoint(0.0, 4.0)];
    [path2 stroke];
}
/************/
- (void)PSShiftRight :(float) midX :(float) midY
{
   NSBezierPath *path2;
    midX += 9.0;
    [[NSColor redColor] set];
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:1.0];
    [path moveToPoint:NSMakePoint(midX,midY)];
    [path relativeLineToPoint:NSMakePoint(-3.0, 3.0)];
    [path relativeLineToPoint:NSMakePoint(-14.0, 0.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, -6.0)];
    [path relativeLineToPoint:NSMakePoint(14.0, 0.0)];
    [path relativeLineToPoint:NSMakePoint(3.0, 3.0)];
    [path closePath];
    [path stroke];
    [[NSColor blackColor] set];
    path2 = [NSBezierPath bezierPath];
    [path2 setLineWidth:1.0];
    [path2 moveToPoint:NSMakePoint(midX-11,midY)];
    [path2 relativeLineToPoint:NSMakePoint(4.0, 0.0)];
    [path2 stroke];
}
/******************************/
- (void)PSStrum:(float) x1 :(float) y1 :(float) pSize
{
    float width = pSize /2.4;
    float height = pSize * 7.0 / 24.0;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:pSize / 32.0];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path relativeLineToPoint:NSMakePoint(width, width)];
    [path relativeLineToPoint:NSMakePoint(0.0, -height)];
    [path relativeLineToPoint:NSMakePoint(-width, -width)];
    [path relativeLineToPoint:NSMakePoint(0.0, height)];
    [path closePath];
    [path fill];
}
/******************************/
- (void)PSStrumD:(float)x1 :(float) y1 :(float)pSize
{
    float width = pSize /2.4;
    float height = pSize * 7.0 / 24.0;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:pSize / 32.0];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path relativeLineToPoint:NSMakePoint(-width, -width)];
    [path relativeLineToPoint:NSMakePoint(0.0, height)];
    [path relativeLineToPoint:NSMakePoint(width, width)];
    [path relativeLineToPoint:NSMakePoint(0.0, -height)];
    [path closePath];
    [path fill];
}
/******************************/
- (void)PSStrumOpen:(float)x1 :(float)y1 :(float)pSize
{
    float width = pSize /2.4;
    float height = pSize * 7.0 / 24.0;
    x1 += (pSize / 32.0);
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:pSize / 32.0];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path relativeLineToPoint:NSMakePoint(width, width)];
    [path relativeLineToPoint:NSMakePoint(0.0, -height)];
    [path relativeLineToPoint:NSMakePoint(-width, -width)];
    [path relativeLineToPoint:NSMakePoint(0.0, height)];
    [path closePath];
    [path stroke];
}
/******************************/
- (void)PSStrumOpenD:(float)x1 :(float)y1 :(float)pSize
{
     float width = pSize /2.4;
    float height = pSize * 7.0 / 24.0;
    x1 -= (pSize / 32.0);
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:pSize / 32.0];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path relativeLineToPoint:NSMakePoint(-width, -width)];
    [path relativeLineToPoint:NSMakePoint(0.0, height)];
    [path relativeLineToPoint:NSMakePoint(width, width)];
    [path relativeLineToPoint:NSMakePoint(0.0, -height)];
    [path closePath];
    [path stroke];
}

/******************************/
- (void)PSFlashArrow:(NSRect)rect
{
    [[NSColor blackColor] set];
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:1.0];
    [path moveToPoint:NSMakePoint(NSMinX(rect)+1.0, NSMaxY(rect)-1.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, -18)];
    [path relativeLineToPoint:NSMakePoint(9.0, -9.0)];
    [path relativeLineToPoint:NSMakePoint(9.0, 9.0)];
    [path relativeLineToPoint:NSMakePoint(0.0, 18.0)];
    [path closePath];
    [path stroke];
    [nathanColor set];
    NSBezierPath *path2 = [NSBezierPath bezierPath];
    [path2 moveToPoint:NSMakePoint(NSMinX(rect)+1.0, NSMaxY(rect)-1.0)];
    [path2 relativeLineToPoint:NSMakePoint(0.0, -18)];
    [path2 relativeLineToPoint:NSMakePoint(9.0, -9.0)];
    [path2 relativeLineToPoint:NSMakePoint(9.0, 9.0)];
    [path2 relativeLineToPoint:NSMakePoint(0.0, 18.0)];
    [path2 closePath];
    [path2 fill];
    [[NSColor blackColor] set];

}
/****************************************/
- (void)PS4Staff:(float)x1 :(float)y1 :(float)x2 :(float)pSize :(int)s1 :(int)s2 :(int)s3 :(int)s4
{
    float width = (pSize * [NSApp staffThickness]);
    float lHeight = (int)(pSize / 4);
    float adjustY;
    BOOL antiOn = calcAntialiasingOn();
    CGContextRef  ctx = [[NSGraphicsContext currentContext] CGContext];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);
        NSBezierPath *path = [NSBezierPath bezierPath];
        adjustY = (float)(int)(y1 + ((s1 - 1)*lHeight)) + 0.5;
        [path moveToPoint:NSMakePoint(x1, adjustY)];
        [path lineToPoint:NSMakePoint(x2, adjustY)];
        adjustY = (float)(int)(y1 + ((s2 - 1)*lHeight)) + 0.5;
        [path moveToPoint:NSMakePoint(x1, adjustY)];
        [path lineToPoint:NSMakePoint(x2, adjustY)];
        adjustY = (float)(int)(y1 + ((s3 - 1)*lHeight)) + 0.5;
        [path moveToPoint:NSMakePoint(x1, adjustY)];
        [path lineToPoint:NSMakePoint(x2, adjustY)];
        adjustY = (float)(int)(y1 + ((s4 - 1)*lHeight)) + 0.5;
        [path moveToPoint:NSMakePoint(x1, adjustY)];
        [path lineToPoint:NSMakePoint(x2, adjustY)];
        [path setLineWidth:ANTIALIAS_WIDTH];
        [path stroke];
        CGContextSetShouldAntialias(ctx, 1);
    }
    else {
        NSBezierPath *path = [NSBezierPath bezierPath];
        [path moveToPoint:NSMakePoint(x1, y1 + ((s1-1)*lHeight))];
        [path lineToPoint:NSMakePoint(x2, y1 + ((s1-1)*lHeight))];
        [path moveToPoint:NSMakePoint(x1, y1 + ((s2-1)*lHeight))];
        [path lineToPoint:NSMakePoint(x2, y1 + ((s2-1)*lHeight))];
        [path moveToPoint:NSMakePoint(x1, y1 + ((s3-1)*lHeight))];
        [path lineToPoint:NSMakePoint(x2, y1 + ((s3-1)*lHeight))];
        [path moveToPoint:NSMakePoint(x1, y1 + ((s4-1)*lHeight))];
        [path lineToPoint:NSMakePoint(x2, y1 + ((s4-1)*lHeight))];
        [path setLineWidth:width];
        [path stroke];
    }
}
/****************************************/
- (void)PS3Staff:(float)x1 :(float)y1 :(float)x2 :(float)pSize :(int)s1 :(int)s2 :(int)s3
{
    float width = (pSize * [NSApp staffThickness]);
    float lHeight = (int)(pSize / 4);
    BOOL antiOn = calcAntialiasingOn();
    float adjustY;
    CGContextRef  ctx;
    ctx = [[NSGraphicsContext currentContext] CGContext];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);
        NSBezierPath *path = [NSBezierPath bezierPath];
        adjustY = (float)(int)(y1 + ((s1 - 1)*lHeight)) + 0.5;
        [path moveToPoint:NSMakePoint(x1, adjustY)];
        [path lineToPoint:NSMakePoint(x2, adjustY)];
        adjustY = (float)(int)(y1 + ((s2 - 1)*lHeight)) + 0.5;
        [path moveToPoint:NSMakePoint(x1, adjustY)];
        [path lineToPoint:NSMakePoint(x2, adjustY)];
        adjustY = (float)(int)(y1 + ((s3 - 1)*lHeight)) + 0.5;
        [path moveToPoint:NSMakePoint(x1, adjustY)];
        [path lineToPoint:NSMakePoint(x2, adjustY)];
    [path setLineWidth:ANTIALIAS_WIDTH];
    [path stroke];
        CGContextSetShouldAntialias(ctx, 1);
    }
    else {
        NSBezierPath *path = [NSBezierPath bezierPath];
        [path moveToPoint:NSMakePoint(x1, y1 + ((s1-1)*lHeight))];
        [path lineToPoint:NSMakePoint(x2, y1 + ((s1-1)*lHeight))];
        [path moveToPoint:NSMakePoint(x1, y1 + ((s2-1)*lHeight))];
        [path lineToPoint:NSMakePoint(x2, y1 + ((s2-1)*lHeight))];
        [path moveToPoint:NSMakePoint(x1, y1 + ((s3-1)*lHeight))];
        [path lineToPoint:NSMakePoint(x2, y1 + ((s3-1)*lHeight))];
        [path setLineWidth:width];
        [path stroke];
        }
}
/****************************************/
- (void)PS2Staff:(float)x1 :(float)y1 :(float)x2 :(float)pSize :(int)s1 :(int)s2
{
    float width = (pSize * [NSApp staffThickness]);
    float lHeight = (int)(pSize / 4);
    BOOL antiOn = calcAntialiasingOn();
    float adjustY;
    CGContextRef  ctx;
    ctx = [[NSGraphicsContext currentContext] CGContext];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);
        NSBezierPath *path = [NSBezierPath bezierPath];
        adjustY = (float)(int)(y1 + ((s1 - 1)*lHeight)) + 0.5;
        [path moveToPoint:NSMakePoint(x1, adjustY)];
        [path lineToPoint:NSMakePoint(x2, adjustY)];
        adjustY = (float)(int)(y1 + ((s2 - 1)*lHeight)) + 0.5;
        [path moveToPoint:NSMakePoint(x1, adjustY)];
        [path lineToPoint:NSMakePoint(x2, adjustY)];
    [path setLineWidth:ANTIALIAS_WIDTH];
    [path stroke];
        CGContextSetShouldAntialias(ctx, 1);
    }
    else {
        NSBezierPath *path = [NSBezierPath bezierPath];
        [path moveToPoint:NSMakePoint(x1, y1 + ((s1-1)*lHeight))];
        [path lineToPoint:NSMakePoint(x2, y1 + ((s1-1)*lHeight))];
        [path moveToPoint:NSMakePoint(x1, y1 + ((s2-1)*lHeight))];
        [path lineToPoint:NSMakePoint(x2, y1 + ((s2-1)*lHeight))];
        [path setLineWidth:width];
        [path stroke];
    }
}
/****************************************/
- (void)PSStaffArray:(float) x1 :(float) y1 :(float) x2 :(float) pSize :(CustomLines *)lineArray :(NSColor *)lColor :(NSColor *)bColor
{
    int i;
    float top = -1.0;
    float bottom = -1.0;
    float width = (pSize * [NSApp staffThickness]);
    float hHeight = pSize / 8;
    BOOL antiOn = calcAntialiasingOn();
    float adjustY;
    CGContextRef  ctx;
    ctx = [[NSGraphicsContext currentContext] CGContext];
    if ([NSGraphicsContext currentContextDrawingToScreen] && !antiOn) {
        CGContextSetShouldAntialias(ctx, 0);
        NSBezierPath *path = [NSBezierPath bezierPath];
        for (i = 0; i < NUM_CUSTOM_STAFF_LINES; ++i) {
            if ((*lineArray)[i]) {
                if (bottom == -1) bottom = (i - 5)*hHeight;
                else top = (i - 5)*hHeight;
            }
        }
        if (top > bottom) {
            [bColor set];
            NSRectFillUsingOperation(NSMakeRect(x1, y1 + bottom, x2 - x1, top - bottom), NSCompositingOperationSourceOver);
        }
        [lColor set];
        for (i = 0; i < NUM_CUSTOM_STAFF_LINES; ++i) {
            if ((*lineArray)[i]) {
                [path moveToPoint:NSMakePoint(x1, y1 + ((i - 5)*hHeight))];
                [path lineToPoint:NSMakePoint(x2, y1 + ((i - 5)*hHeight))];
                [path setLineWidth:ANTIALIAS_WIDTH];
            }
        }
        [path stroke];
        CGContextSetShouldAntialias(ctx, 1);
    }
    else {
        NSBezierPath *path = [NSBezierPath bezierPath];
        for (i = 0; i < NUM_CUSTOM_STAFF_LINES; ++i) {
            if ((*lineArray)[i]) {
                if (bottom == -1) bottom = (i - 5)*hHeight;
                else top = (i - 5)*hHeight;
            }
        }
        if (top > bottom) {
            [bColor set];
            NSRectFillUsingOperation(NSMakeRect(x1, y1 + bottom, x2 - x1, top - bottom), NSCompositingOperationSourceOver);
        }
        [lColor set];
        for (i = 0; i < NUM_CUSTOM_STAFF_LINES; ++i) {
            if ((*lineArray)[i]) {
                adjustY = (float)(int)(y1 + ((i - 5)*hHeight));
                [path moveToPoint:NSMakePoint(x1, adjustY)];
                [path lineToPoint:NSMakePoint(x2, adjustY)];
                [path setLineWidth:ANTIALIAS_WIDTH];
            }
        }
        [path setLineWidth:width];
        [path stroke];
    }
}

/**************************************/
- (void)PSNewSlur:(float) x0 :(float) y0 :(float) xmax :(float) ymax :(float) x3 :(float)y3 :(float)pSize :(float)thick
{
    float xr0, yr0, xr1, yr1, xr2, yr2, xr3, yr3;
    float phi, thickness, angle, yrmax, xrmax, dxy, mid;
    xr0 = yr0 = yr3 = 0.0;
    NSBezierPath *path2;
    NSAffineTransform *t = [NSAffineTransform transform];
    
    xr0 = yr0 = yr3 = 0.0;
    if (x3 - x0 < MIN_SLUR_SIZE) {
        mid = (x3 + x0) / 2;
        x0 = mid - 1.5;
        x3 = mid + 1.5;
    }
    thickness = thick;
    angle = atan2((y3-y0),(x3-x0));
    NSBezierPath *path = [NSBezierPath bezierPath];
    [t translateXBy:x0 yBy:y0];
    [t rotateByRadians:angle];
    xr3 = sqrt(pow((y3 - y0), 2) + pow((x3 - x0), 2));
    phi = atan2((ymax - y0),(xmax - x0)) - angle;
    dxy = sqrt(pow((ymax - y0), 2) + pow((xmax - x0), 2));
    yrmax = sin(phi) * dxy;
    xrmax = cos(phi) * dxy;
    yr1 = (yrmax / .75) - (yr0 * 2)  / 5.2;
    yr2 = yr1;
    xr1 = xrmax - ((xrmax - xr0) * SLUR_DIV);
    xr2 = xrmax + ((xr3 - xrmax) * SLUR_DIV);
    [path setLineWidth:0.25];
    [path moveToPoint:NSMakePoint(xr0, yr0)];
    [path curveToPoint:NSMakePoint(xr3, yr3)
         controlPoint1:NSMakePoint(xr1, yr1)
         controlPoint2:NSMakePoint(xr2, yr2)];
    if (yr1 < yr0) yr1 += thickness;
    else yr1 -= thickness;
    if (yr2 < yr3) yr2 += thickness;
    else yr2 -= thickness;
    
    [path curveToPoint:NSMakePoint(xr0, yr0)
         controlPoint1:NSMakePoint(xr2, yr2)
         controlPoint2:NSMakePoint(xr1, yr1)];
    [path closePath];
    path2 = [t transformBezierPath:path];
    [path2 fill];
}

/**************************************/
/**************************************/
/**************************************/
/**************************************/
- (void)PSNewCurve5:(float) x0 :(float) y0 :(float) xmax :(float) ymax :(float) x3 :(float) y3 :(float) xmin :(float) ymin :(float) x5 :(float) y5 :(float) width :(float) curve
{
    float xr0, yr0, xr1, yr1, xr2, yr2, xr3, yr3;
    float phi, angle, yrmax, xrmax, dxy, mid;
    NSBezierPath *path2;
    NSAffineTransform *t = [NSAffineTransform transform];
    xr0 = yr0 = yr3 = 0.0;
    if (x3 - x0 < MIN_SLUR_SIZE) {
        mid = (x3 + x0) / 2;
        x0 = mid - 1.5;
        x3 = mid + 1.5;
    }
    angle = atan2((y3-y0),(x3-x0));
    [t translateXBy:x0 yBy:y0];
    [t rotateByRadians:angle];
    xr3 = sqrt(pow((y3 - y0), 2) + pow((x3 - x0), 2));
    phi = atan2((ymax - y0),(xmax - x0)) - angle;
    dxy = sqrt(pow((ymax - y0), 2) + pow((xmax - x0), 2));
    yrmax = sin(phi) * dxy;
    xrmax = cos(phi) * dxy;
    yr1 = (yrmax / .75) - (yr0 * 2)  / 5.2;
    yr2 = yr1;
    xr1 = xrmax - ((xrmax - xr0) * curve);
    xr2 = xrmax + ((xr3 - xrmax) * curve);
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(xr0, yr0)];
    [path curveToPoint:NSMakePoint(xr3, yr3)
         controlPoint1:NSMakePoint(xr1, yr1)
         controlPoint2:NSMakePoint(xr2, yr2)];
    [path setLineWidth:width];
    path2 = [t transformBezierPath:path];
    [path2 stroke];
    
    NSAffineTransform *t2 = [NSAffineTransform transform];
    xr0 = yr0 = yr3 = 0.0;
    if (x5 - x3 < MIN_SLUR_SIZE) {
        mid = (x5 + x3) / 2;
        x3 = mid - 1.5;
        x5 = mid + 1.5;
    }
    angle = atan2((y5-y3),(x5-x3));
    [t2 translateXBy:x3 yBy:y3];
    [t2 rotateByRadians:angle];
    xr3 = sqrt(pow((y5 - y3), 2) + pow((x5 - x3), 2));
    phi = atan2((ymin - y3),(xmin - x3)) - angle;
    dxy = sqrt(pow((ymin - y3), 2) + pow((xmin - x3), 2));
    yrmax = sin(phi) * dxy;
    xrmax = cos(phi) * dxy;
    yr1 = (yrmax / .75) - (yr0 * 2)  / 5.2;
    yr2 = yr1;
    xr1 = xrmax - ((xrmax - xr0) * curve);
    xr2 = xrmax + ((xr3 - xrmax) * curve);
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(xr0, yr0)];
    [path curveToPoint:NSMakePoint(xr3, yr3)
         controlPoint1:NSMakePoint(xr1, yr1)
         controlPoint2:NSMakePoint(xr2, yr2)];
    [path setLineWidth:width];
    path2 = [t2 transformBezierPath:path];
    [path2 stroke];
}
/**************************************/
- (void)PSNewSlur5:(float) x0 :(float) y0 :(float) xmax :(float) ymax :(float) x3 :(float) y3 :(float) xmin :(float) ymin :(float) x5 :(float) y5 :(float) pSize :(float) thick
{
    float xr0, yr0, xr1, yr1, xr2, yr2, xr3, xr3A, xr3B, yr3;
    float x3A, x3B;
    float phi, thickness, angle, yrmax, xrmax, dxy, mid;
    NSBezierPath *path2;
    NSAffineTransform *t = [NSAffineTransform transform];
    xr0 = yr0 = yr3 = 0.0;
    if (x3 - x0 < MIN_SLUR_SIZE) {
        mid = (x3 + x0) / 2;
        x0 = mid - 1.5;
        x3 = mid + 1.5;
    }
    thickness = thick;
    x3A = x3 += thick * 0.75;
    x3B = x3 -= thick * 0.75;
    angle = atan2((y3-y0),(x3-x0));
    NSBezierPath *path = [NSBezierPath bezierPath];
    [t translateXBy:x0 yBy:y0];
    [t rotateByRadians:angle];
    xr3 = sqrt(pow((y3 - y0), 2) + pow((x3 - x0), 2));
    xr3A = sqrt(pow((y3 - y0), 2) + pow((x3A - x0), 2));
    xr3B = sqrt(pow((y3 - y0), 2) + pow((x3B - x0), 2));
    
    phi = atan2((ymax - y0),(xmax - x0)) - angle;
    dxy = sqrt(pow((ymax - y0), 2) + pow((xmax - x0), 2));
    yrmax = sin(phi) * dxy;
    xrmax = cos(phi) * dxy;
    yr1 = (yrmax / .75) - (yr0 * 2)  / 5.2;
    yr2 = yr1;
    xr1 = xrmax - ((xrmax - xr0) * SLUR_DIV);
    xr2 = xrmax + ((xr3 - xrmax) * SLUR_DIV);
    [path setLineWidth:0.25];
    if (yr1 < yr0) {
        [path moveToPoint:NSMakePoint(xr0, yr0)];
        [path curveToPoint:NSMakePoint(xr3A, yr3)
             controlPoint1:NSMakePoint(xr1, yr1)
             controlPoint2:NSMakePoint(xr2, yr2)];
        [path lineToPoint:NSMakePoint(xr3B, yr3)];
        yr1 += thickness;
        yr2 += thickness;
        [path curveToPoint:NSMakePoint(xr0, yr0)
             controlPoint1:NSMakePoint(xr2, yr2)
             controlPoint2:NSMakePoint(xr1, yr1)];
        [path closePath];
    }
    else {
        [path moveToPoint:NSMakePoint(xr0, yr0)];
        [path curveToPoint:NSMakePoint(xr3B, yr3)
             controlPoint1:NSMakePoint(xr1, yr1)
             controlPoint2:NSMakePoint(xr2, yr2)];
        [path lineToPoint:NSMakePoint(xr3A, yr3)];
        yr1 += thickness;
        yr2 += thickness;
        [path curveToPoint:NSMakePoint(xr0, yr0)
             controlPoint1:NSMakePoint(xr2, yr2)
             controlPoint2:NSMakePoint(xr1, yr1)];
        [path closePath];
    }
    path2 = [t transformBezierPath:path];
    [path2 fill];
    NSAffineTransform *t2 = [NSAffineTransform transform];
    xr0 = yr0 = yr3 = 0.0;
    if (x5 - x3 < MIN_SLUR_SIZE) {
        mid = (x5 + x3) / 2;
        x3 = mid - 1.5;
        x5 = mid + 1.5;
    }
    angle = atan2((y5-y3),(x5-x3));
    path = [NSBezierPath bezierPath];
    [t2 translateXBy:x3 yBy:y3];
    [t2 rotateByRadians:angle];
    xr3 = sqrt(pow((y5 - y3), 2) + pow((x5 - x3), 2));
    
    float xr0A = xr0 += thick * .75;
    float xr0B = xr0 -= thick * .75;
    
    phi = atan2((ymin - y3),(xmin - x3)) - angle;
    dxy = sqrt(pow((ymin - y3), 2) + pow((xmin - x3), 2));
    yrmax = sin(phi) * dxy;
    xrmax = cos(phi) * dxy;
    yr1 = (yrmax / .75) - (yr0 * 2)  / 5.2;
    yr2 = yr1;
    xr1 = xrmax - ((xrmax - xr0) * SLUR_DIV);
    xr2 = xrmax + ((xr3 - xrmax) * SLUR_DIV);
    [path setLineWidth:0.25];
    if (yr1 < yr0) {
        [path moveToPoint:NSMakePoint(xr0B, yr0)];
        [path curveToPoint:NSMakePoint(xr3, yr3)
             controlPoint1:NSMakePoint(xr1, yr1)
             controlPoint2:NSMakePoint(xr2, yr2)];
        yr1 += thickness;
        yr2 += thickness;
        [path curveToPoint:NSMakePoint(xr0A, yr0)
             controlPoint1:NSMakePoint(xr2, yr2)
             controlPoint2:NSMakePoint(xr1, yr1)];
        [path closePath];
    }
    else {
        [path moveToPoint:NSMakePoint(xr0A, yr0)];
        [path curveToPoint:NSMakePoint(xr3, yr3)
             controlPoint1:NSMakePoint(xr1, yr1)
             controlPoint2:NSMakePoint(xr2, yr2)];
        yr1 += thickness;
        yr2 += thickness;
        [path curveToPoint:NSMakePoint(xr0B, yr0)
             controlPoint1:NSMakePoint(xr2, yr2)
             controlPoint2:NSMakePoint(xr1, yr1)];
        [path closePath];
        
    }
    path2 = [t2 transformBezierPath:path];
    [path2 fill];
    
}
/**************************************/
- (void)PSNewSlurCurve:(float) x0 :(float) y0 :(float) xmax :(float) ymax :(float) x3 :(float) y3 :(float) pSize :(float) thick :(float) curve
{
    float xr0, yr0, xr1, yr1, xr2, yr2, xr3, yr3;
    float phi, thickness, angle, yrmax, xrmax, dxy, mid;
    NSBezierPath *path2;
    NSAffineTransform *t = [NSAffineTransform transform];
    
    xr0 = yr0 = yr3 = 0.0;
    if (x3 - x0 < MIN_SLUR_SIZE) {
        mid = (x3 + x0) / 2;
        x0 = mid - 1.5;
        x3 = mid + 1.5;
    }
    thickness = thick;
    angle = atan2((y3-y0),(x3-x0));
    NSBezierPath *path = [NSBezierPath bezierPath];
    [t translateXBy:x0 yBy:y0];
    [t rotateByRadians:angle];
    xr3 = sqrt(pow((y3 - y0), 2) + pow((x3 - x0), 2));
    phi = atan2((ymax - y0),(xmax - x0)) - angle;
    dxy = sqrt(pow((ymax - y0), 2) + pow((xmax - x0), 2));
    yrmax = sin(phi) * dxy;
    xrmax = cos(phi) * dxy;
    yr1 = (yrmax / .75) - (yr0 * 2)  / 5.2;
    yr2 = yr1;
    xr1 = xrmax - ((xrmax - xr0) * curve);
    xr2 = xrmax + ((xr3 - xrmax) * curve);
    //    offset = (xrmax - xr0) - ((xr3 - xr0) / 2);
    //    xr1 = xrmax - ((xrmax - xr0) * .6) + offset + ((yr1 - yr0) * .1);
    //    xr2 = (((xrmax / 0.125) - (xr0 + xr3)) / 3) - xr1;
    [path setLineWidth:0.25];
    [path moveToPoint:NSMakePoint(xr0, yr0)];
    [path curveToPoint:NSMakePoint(xr3, yr3)
         controlPoint1:NSMakePoint(xr1, yr1)
         controlPoint2:NSMakePoint(xr2, yr2)];
    if (yr1 < yr0) yr1 += thickness;
    else yr1 -= thickness;
    if (yr2 < yr3) yr2 += thickness;
    else yr2 -= thickness;
    
    [path curveToPoint:NSMakePoint(xr0, yr0)
         controlPoint1:NSMakePoint(xr2, yr2)
         controlPoint2:NSMakePoint(xr1, yr1)];
    [path closePath];
    path2 = [t transformBezierPath:path];
    [path2 fill];
}
/**************************************/
- (void)PSNewCurve:(float) x0 :(float) y0 :(float) xmax :(float) ymax :(float) x3 :(float) y3 :(float) width :(float) curve
{
    float xr0, yr0, xr1, yr1, xr2, yr2, xr3, yr3;
    float phi, angle, yrmax, xrmax, dxy, mid;
    NSBezierPath *path2;
    NSAffineTransform *t = [NSAffineTransform transform];
    xr0 = yr0 = yr3 = 0.0;
    if (x3 - x0 < MIN_SLUR_SIZE) {
        mid = (x3 + x0) / 2;
        x0 = mid - 1.5;
        x3 = mid + 1.5;
    }
    angle = atan2((y3-y0),(x3-x0));
    NSBezierPath *path = [NSBezierPath bezierPath];
    [t translateXBy:x0 yBy:y0];
    [t rotateByRadians:angle];
    xr3 = sqrt(pow((y3 - y0), 2) + pow((x3 - x0), 2));
    phi = atan2((ymax - y0),(xmax - x0)) - angle;
    dxy = sqrt(pow((ymax - y0), 2) + pow((xmax - x0), 2));
    yrmax = sin(phi) * dxy;
    xrmax = cos(phi) * dxy;
    yr1 = (yrmax / .75) - (yr0 * 2)  / 5.2;
    yr2 = yr1;
    xr1 = xrmax - ((xrmax - xr0) * curve);
    xr2 = xrmax + ((xr3 - xrmax) * curve);
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(xr0, yr0)];
    [path curveToPoint:NSMakePoint(xr3, yr3)
         controlPoint1:NSMakePoint(xr1, yr1)
         controlPoint2:NSMakePoint(xr2, yr2)];
    [path setLineWidth:width];
    path2 = [t transformBezierPath:path];
    [path2 stroke];
}
/**************************************/
- (NSPoint)calculateMidPoint:(NSPoint)p1 :(NSPoint)p2 :(int) direction
{
    float x1, y1, midX, midY, x2, y2, angle, xlength, mid;
    NSPoint transPoint;
    NSAffineTransform *t = [NSAffineTransform transform];
    x1 = p1.x;
    y1 = p1.y;
    x2 = p2.x;
    y2 = p2.y;
    if (x2 - x1 < MIN_SLUR_SIZE) {
        mid = (x2 + x1) / 2;
        x1 = mid - 1.5;
        x2 = mid + 1.5;
    }
    angle = atan2((y2-y1),(x2-x1));
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    xlength = sqrt(pow((y2 - y1), 2) + pow((x2 - x1), 2));
    midX = xlength / 2.0;
    if (direction == UP)
        midY = xlength / 5.0;
    else midY = xlength / -5.0;
    transPoint = [t transformPoint:NSMakePoint(midX, midY)];
    return transPoint;
}
/**************************************/
- (BOOL)isAboveIntersect:(NSPoint)p1 :(NSPoint)p2 :(NSPoint)checkPoint
{
    float x1,x2,y1,y2, angle1, angle2;
    x1 = p1.x;
    y1 = p1.y;
    x2 = p2.x;
    y2 = p2.y;
    if (checkPoint.x <= x1 || checkPoint.x >= x2) return NO;
    angle1 = atan2((y2-y1),(x2-x1));
    angle2 = atan2((checkPoint.y-y1),(checkPoint.x-x1));
    if (angle2 > angle1) {
        return YES;
    }
    else {
        return NO;
    }
}
/**************************************/
- (BOOL)isBelowIntersect:(NSPoint)p1 :(NSPoint)p2 :(NSPoint)checkPoint
{
    float x1,x2,y1,y2, angle1, angle2;
    x1 = p1.x;
    y1 = p1.y;
    x2 = p2.x;
    y2 = p2.y;
    if (checkPoint.x <= x1 || checkPoint.x >= x2) return NO;
    angle1 = atan2((y2-y1),(x2-x1));
    angle2 = atan2((checkPoint.y-y1),(checkPoint.x-x1));
    if (angle2 < angle1) {
        return YES;
    }
    else {
        return NO;
    }
}
/**************************************/
- (void)checkDeltaRatio:(float) x1 :(float) x2  :(float) x3 :(float*)y1 :(float) y2 :(float *) y3
{
    float ratio;
    if (y2 > *y1) {
        ratio = (y2-*y1)/(x2-x1);
        if (ratio > MIN_RATIO) *y1 = y2 - ((x2-x1) * MIN_RATIO);
    }
    else {
        ratio = (*y1-y2)/(x2-x1);
        if (ratio > MIN_RATIO) *y1 = y2 + ((x2-x1) * MIN_RATIO);
    }
    if (y2 > *y3) {
        ratio = (y2-*y3)/(x3-x2);
        if (ratio > MIN_RATIO) *y3 = y2 - ((x3-x2) * MIN_RATIO);
    }
    else {
        ratio = (*y3-y2)/(x3-x2);
        if (ratio > MIN_RATIO) *y3 = y2 + ((x3-x2) * MIN_RATIO);
    }
}
/**************************************/
- (NSPoint)calculateMidPointCheck:(NSPoint *)p1 :(NSPoint *)p2 :(int)direction :(NSPoint )checkPoint
{
    float x1, y1, midX, midY, x2, y2, angle, xlength, mid;
    NSPoint transPoint;
    BOOL hasShifted = NO;
    int safeCounter = 0;
    NSAffineTransform *t = [NSAffineTransform transform];
    x1 = (*p1).x;
    y1 = (*p1).y;
    x2 = (*p2).x;
    y2 = (*p2).y;
    if (x2 - x1 < MIN_SLUR_SIZE) {
        mid = (x2 + x1) / 2;
        x1 = mid - 1.5;
        x2 = mid + 1.5;
    }
    if (!NSEqualPoints(checkPoint, NSZeroPoint)) {
        [self checkDeltaRatio:x1 : checkPoint.x  :x2  : &y1 : checkPoint.y  :&y2];
        (*p1).y = y1;
        (*p2).y = y2;
    }
    angle = atan2((y2-y1),(x2-x1));
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    xlength = sqrt(pow((y2 - y1), 2) + pow((x2 - x1), 2));
    midX = xlength / 2.0;
    if (direction == UP) {
        midY = xlength / 8.0; // was 5.0
        if (midY > 14.0) midY = 14.0;
        else if (midY < 1.5) midY = 1.5;
    }
    else {
        midY = xlength / -8.0; // was -5.0
        if (midY < -14.0) midY = -14.0;
        else if (midY > -1.5) midY = -1.5;
    }
    transPoint = [t transformPoint:NSMakePoint(midX, midY)];
    if (! NSEqualPoints(checkPoint, NSZeroPoint)) {
        if (direction == DOWN) {
            if ([self isBelowIntersect:*p1 : *p2 : checkPoint]) {
                while (![self checkContainsPoint:CGPointMake(x1,y1) : transPoint : CGPointMake(x2, y2) : checkPoint] && safeCounter < 50) {
                    if (!hasShifted) {
                        midX -= (transPoint.x - checkPoint.x) / 2.0;
                        hasShifted = YES;
                    }
                    midY -= 6.0;
                    transPoint = [t transformPoint:NSMakePoint(midX, midY)];
                    safeCounter++;
                    if (safeCounter == 5 ) hasShifted = NO;
                    if (safeCounter > 10 ) transPoint.x = checkPoint.x;
                }
            }
        }
        else {
            if ([self isAboveIntersect:*p1 :*p2 :checkPoint]) {
                while (![self checkContainsPoint:CGPointMake(x1,y1) :transPoint :CGPointMake(x2, y2)  :checkPoint] && safeCounter < 50) {
                    midY += 6.0;
                    if (!hasShifted) {
                        midX -= (transPoint.x - checkPoint.x) / 2.0;
                        hasShifted = YES;
                    }
                    transPoint = [t transformPoint:NSMakePoint(midX, midY)];
                    safeCounter++;
                    if (safeCounter == 5 ) hasShifted = NO;
                    if (safeCounter > 10 ) transPoint.x = checkPoint.x;
                }
            }
        }
    }
    if (direction == UP) transPoint.y += 4.0;
    else transPoint.y -= 4.0;
    return transPoint;
    
}
/***************************/
- (NSPoint)calculateMidPointCheckCurve:(NSPoint *)p1 :(NSPoint *)p2 :(int)direction :(NSPoint)checkPoint :(float)curve
{
    float x1, y1, midX, midY, x2, y2, angle, xlength, mid;
    NSPoint transPoint;
    BOOL hasShifted = NO;
    int safeCounter = 0;
    NSAffineTransform *t = [NSAffineTransform transform];
    x1 = (*p1).x;
    y1 = (*p1).y;
    x2 = (*p2).x;
    y2 = (*p2).y;
    if (x2 - x1 < MIN_SLUR_SIZE) {
        mid = (x2 + x1) / 2;
        x1 = mid - 1.5;
        x2 = mid + 1.5;
    }
    if (!NSEqualPoints(checkPoint, NSZeroPoint)) {
        [self checkDeltaRatio:x1 :checkPoint.x :x2 :&y1 :checkPoint.y :&y2];
        (*p1).y = y1;
        (*p2).y = y2;
    }
    angle = atan2((y2-y1),(x2-x1));
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    xlength = sqrt(pow((y2 - y1), 2) + pow((x2 - x1), 2));
    midX = xlength / 2.0;
    if (direction == UP) {
        midY = xlength / 8.0; // was divided by 5.0
        if (midY > 14.0) midY = 14.0;
        else if (midY < 1.5) midY = 1.5;
    }
    else {
        midY = xlength / -8.0; // was divided by -5.0
        if (midY < -14.0) midY = -14.0;
        else if (midY > -1.5) midY = -1.5;
    }
    transPoint = [t transformPoint:NSMakePoint(midX, midY)];
    if (! NSEqualPoints(checkPoint, NSZeroPoint)) {
        if (direction == DOWN) {
             if ([self isBelowIntersect:*p1 :*p2 :checkPoint]) {
                while (![self checkContainsPointCurve:CGPointMake(x1,y1) :transPoint :CGPointMake(x2, y2) :checkPoint :curve] && safeCounter < 50) {
                    if (!hasShifted) {
                        midX -= (transPoint.x - checkPoint.x) / 2.0;
                        hasShifted = YES;
                    }
                    midY -= 6.0;
                    transPoint = [t transformPoint:NSMakePoint(midX, midY)];
                    safeCounter++;
                    if (safeCounter == 5 ) hasShifted = NO;
                    if (safeCounter > 10 ) transPoint.x = checkPoint.x;
                }
            }
        }
        else {
            if ([self isAboveIntersect:*p1 :*p2 :checkPoint]) {
                 while (![self checkContainsPointCurve:CGPointMake(x1,y1) :transPoint :CGPointMake(x2, y2)  :checkPoint :curve] && safeCounter < 50) {
                    midY += 6.0;
                    if (!hasShifted) {
                        midX -= (transPoint.x - checkPoint.x) / 2.0;
                        hasShifted = YES;
                    }
                    transPoint = [t transformPoint:NSMakePoint(midX, midY)];
                    safeCounter++;
                    if (safeCounter == 5 ) hasShifted = NO;
                    if (safeCounter > 10 ) transPoint.x = checkPoint.x;
                }
            }
        }
    }
    if (direction == UP) transPoint.y += 4.0;
    else transPoint.y -= 4.0;
    return transPoint;
}
/*-------------------------------------*/
- (BOOL)checkContainsPoint:(NSPoint)p1 :(NSPoint)p2 :(NSPoint)p3 :(NSPoint)check
{
    float x0, y0, xmax, ymax, x3, y3;
    float xr0, yr0, xr1, yr1, xr2, yr2, xr3, yr3;
    float phi, thickness, angle, yrmax, xrmax, dxy, mid;
    NSBezierPath *path2;
    NSAffineTransform *t = [NSAffineTransform transform];
    x0 = p1.x;
    y0 = p1.y;
    x3 = p3.x;
    y3 = p3.y;
    xmax = p2.x;
    ymax = p2.y;
    
    xr0 = yr0 = yr3 = 0.0;
    if (x3 - x0 < MIN_SLUR_SIZE) {
        mid = (x3 + x0) / 2;
        x0 = mid - 1.5;
        x3 = mid + 1.5;
    }
    thickness = 3.0;
    angle = atan2((y3-y0),(x3-x0));
    NSBezierPath *path = [NSBezierPath bezierPath];
    [t translateXBy:x0 yBy:y0];
    [t rotateByRadians:angle];
    xr3 = sqrt(pow((y3 - y0), 2) + pow((x3 - x0), 2));
    phi = atan2((ymax - y0),(xmax - x0)) - angle;
    dxy = sqrt(pow((ymax - y0), 2) + pow((xmax - x0), 2));
    yrmax = sin(phi) * dxy;
    xrmax = cos(phi) * dxy;
    yr1 = (yrmax / .75) - (yr0 * 2)  / 6.0;
    yr2 = yr1;
    xr1 = xrmax - ((xrmax - xr0) * SLUR_DIV);
    xr2 = xrmax + ((xr3 - xrmax) * SLUR_DIV);
    [path setLineWidth:0.25];
    [path moveToPoint:NSMakePoint(xr0, yr0)];
    [path curveToPoint:NSMakePoint(xr3, yr3)
         controlPoint1:NSMakePoint(xr1, yr1)
         controlPoint2:NSMakePoint(xr2, yr2)];
    [path lineToPoint:NSMakePoint(xr0, yr0)];
    [path closePath];
    path2 = [t transformBezierPath:path];
    if ([path2 containsPoint:check]) return YES;
    else return NO;
}
/*-------------------------------------*/
- (BOOL)checkContainsPointCurve:(NSPoint)p1 :(NSPoint) p2 :(NSPoint)p3 :(NSPoint)check :(float)curve
{
     float x0, y0, xmax, ymax, x3, y3;
     float xr0, yr0, xr1, yr1, xr2, yr2, xr3, yr3;
     float phi, thickness, angle, yrmax, xrmax, dxy, mid;
     NSBezierPath *path2;
     NSAffineTransform *t = [NSAffineTransform transform];
     x0 = p1.x;
     y0 = p1.y;
     x3 = p3.x;
     y3 = p3.y;
     xmax = p2.x;
     ymax = p2.y;
     
     xr0 = yr0 = yr3 = 0.0;
     if (x3 - x0 < MIN_SLUR_SIZE) {
         mid = (x3 + x0) / 2;
         x0 = mid - 1.5;
         x3 = mid + 1.5;
     }
     thickness = 3.0;
     angle = atan2((y3-y0),(x3-x0));
     NSBezierPath *path = [NSBezierPath bezierPath];
     [t translateXBy:x0 yBy:y0];
     [t rotateByRadians:angle];
     xr3 = sqrt(pow((y3 - y0), 2) + pow((x3 - x0), 2));
     phi = atan2((ymax - y0),(xmax - x0)) - angle;
     dxy = sqrt(pow((ymax - y0), 2) + pow((xmax - x0), 2));
     yrmax = sin(phi) * dxy;
     xrmax = cos(phi) * dxy;
     yr1 = (yrmax / .75) - (yr0 * 2)  / 6.0;
     yr2 = yr1;
     xr1 = xrmax - ((xrmax - xr0) * curve);
     xr2 = xrmax + ((xr3 - xrmax) * curve);
     [path setLineWidth:0.25];
     [path moveToPoint:NSMakePoint(xr0, yr0)];
     [path curveToPoint:NSMakePoint(xr3, yr3)
          controlPoint1:NSMakePoint(xr1, yr1)
          controlPoint2:NSMakePoint(xr2, yr2)];
     [path lineToPoint:NSMakePoint(xr0, yr0)];
     [path closePath];
     path2 = [t transformBezierPath:path];
     if ([path2 containsPoint:check]) return YES;
     else return NO;
}
/*-------------------------------------*/

/*****************************/
- (int)offsetForClef:(int)clefType
{
    switch (clefType) {
        case TREBLECLEF: return 0;
        case ALTOCLEF: return -1;
        case TENORCLEF: return 1;
        case BASSCLEF: return -2;
        case SOPRANOCLEF: return 0;
        case TTREBLECLEF: return 0;
        case BASSOCTCLEF: return -2;
        case TREBLEDOUBLECLEF: return 0;
        case BASSDOUBLECLEF: return -2;
        case FRENCHCLEF: return -2;
        case CBARITONECLEF: return 3;
        case CALTOCLEF: return -3;
        case CSOPRANOCLEF: return -5;
        case BARITONECLEF: return -4;
        case BASSOCLEF: return 0;
        case BASSOCTUPCLEF: return -2;
        default: return 0;
    }
    return 0;
}
/*****************************/
- (void)PSDrawKeySig:(int)keySig :(float) xPos :(float) midY :(int)clef :(float)pSize
{
    if (keySig > 0) [self PSDrawSharps:keySig : xPos : midY : clef : pSize];
     else if (keySig < 0) [self PSDrawFlats:keySig : xPos : midY : clef : pSize];
}
/*****************************/
- (void)PSDrawSharps:(int)numSharps :(float)xPos :(float)topLine :(int)clef :(float)pSize
{
    int i;
    int (*arrayPtr)[];
    float yPos = topLine;
    switch (clef) {
        case TREBLECLEF: arrayPtr = &sharpTreble; break;
        case BASSCLEF: arrayPtr = &sharpBass; break;
        case ALTOCLEF: arrayPtr = &sharpAlto; break;
        case TENORCLEF: arrayPtr = &sharpTenor; break;
        default: arrayPtr = &sharpTreble; break;
    }
    for (i = 0 ; i < numSharps; i++) {
        yPos += (*arrayPtr)[i] * STEP;
        [self placeMusicCharAt:CGSharp :1 :xPos :yPos :pSize];
        xPos += SHARP_WIDTH;
    }
}
/*-------------------------------------*/
- (void)PSDrawFlats:(int)numFlats :(float)xPos :(float)midLine :(int)clef :(float) pSize
{
    int i;
    float yPos = midLine;
    int (*arrayPtr)[];
    switch (clef) {
        case TREBLECLEF: arrayPtr = &flatTreble; break;
        case BASSCLEF: arrayPtr = &flatBass; break;
        case ALTOCLEF: arrayPtr = &flatAlto; break;
        case TENORCLEF: arrayPtr = &flatTenor; break;
        default: arrayPtr = &flatTreble; break;
    }
    for (i = 0 ; i > numFlats; i--) {
        yPos += (*arrayPtr)[-i]*STEP;
        [self placeMusicCharAt:CGFlat :1 :xPos :yPos :pSize];
        xPos += FLAT_WIDTH;
    }
}
/*-------------------------------------*/
#define ERASE_WIDTH 6.0
- (void)PSErase:(float)x1 :(float)y1 :(float)x2 :(float)y2
{
    [[NSColor whiteColor] set];
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path setLineWidth:ERASE_WIDTH];
    [path stroke];
}
/*-------------------------------------*/
- (void)PSGuitarChar:(float)x1 :(float) y1 :(float)pSize
{
    int i;
    float fretWidth = (pSize * .25);
    float stringWidth = (pSize * .2);
    x1 += (pSize * .1);
    NSBezierPath *path = [NSBezierPath bezierPath];
    for (i = -3; i < 3; i++){
        [path moveToPoint:NSMakePoint(x1 + (stringWidth * i), y1 + (fretWidth * -3))];
        [path relativeLineToPoint:NSMakePoint(0.0, fretWidth*5.0)];
    }
    for (i = -2; i < 3; i++){
        [path moveToPoint:NSMakePoint(x1 + (stringWidth * -3), y1 + (fretWidth * i))];
        [path relativeLineToPoint:NSMakePoint(stringWidth*5.0, 0.0)];
    }
    [path setLineWidth:1.0];
    [path stroke];
}
/*-------------------------------------*/
- (void)PSDrawHook:(float)x1 :(float)y1 :(float)pSize
{
    float lWidth = pSize / 48.0;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:lWidth];
    [path moveToPoint:NSMakePoint(x1 - (pSize / 6.0), y1 + (pSize / 2.0))];
    [path relativeCurveToPoint:NSMakePoint(pSize / 3.0, (pSize / 24.0 * -14.0))
                             controlPoint1:NSMakePoint(0.0, (pSize / 24.0 * -26.0))
                             controlPoint2:NSMakePoint((pSize / 4.0) , (pSize / 24.0 * -26.0))];
    [path relativeCurveToPoint:NSMakePoint((pSize / 24.0 * -7.0), (pSize / 24.0 * 14.0))
                 controlPoint1:NSMakePoint((pSize / -12.0), (pSize / 24.0 * -9.0))
                 controlPoint2:NSMakePoint((pSize / 24.0 * -7.0), (pSize / 24.0 * -9.0))];
    [path closePath];
    [path fill];
}
/*-------------------------------------*/
- (void)PSAngledFermata:(float)x1 :(float)y1 :(float)pSize
{
    float lWidth = pSize / 48.0;
    float hWidth = (pSize * 8.0 / 24.0);
    float hHeight = (pSize * 9.0 / 24.0);
    float mHeight = (pSize * 5.5 / 24.0);
    float dotWidth = pSize / 8.5;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:lWidth];
    [path moveToPoint:NSMakePoint(x1 - hWidth, y1)];
    [path relativeLineToPoint:NSMakePoint(hWidth, hHeight)];
    [path relativeLineToPoint:NSMakePoint(hWidth, -hHeight)];
    [path relativeLineToPoint:NSMakePoint(-hWidth, mHeight)];
    [path relativeLineToPoint:NSMakePoint(-hWidth, -mHeight)];
    [path closePath];
    [path fill];
    [self PSFillOval:x1 - (dotWidth / 2.0) :y1 :dotWidth :dotWidth];
}
/*-------------------------------------*/
- (void)PSAngledFermataBelow:(float)x1 :(float)y1 :(float)pSize
{
    float lWidth = pSize / 48.0;
    float hWidth = (pSize * 8.0 / 24.0);
    float hHeight = (pSize * 9.0 / 24.0);
    float mHeight = (pSize * 5.5 / 24.0);
    float dotWidth = pSize / 8.5;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:lWidth];
    [path moveToPoint:NSMakePoint(x1 - hWidth, y1 )];
    [path relativeLineToPoint:NSMakePoint(hWidth, -hHeight)];
    [path relativeLineToPoint:NSMakePoint(hWidth, hHeight)];
    [path relativeLineToPoint:NSMakePoint(-hWidth, -mHeight)];
    [path relativeLineToPoint:NSMakePoint(-hWidth, mHeight)];
    [path closePath];
    [path fill];
    [self PSFillOval:x1 - (dotWidth / 2.0) : y1-(pSize /12) : dotWidth :  dotWidth];
}

/*-------------------------------------*/
/*-------------------------------------*/
/*-------------------------------------*/
- (void)buttonStaff:(float)x1 :(float)y1 :(float)pointSize
{
    float hWidth = 16.0;
    float xOff = 16.0;
    [self PSStaff:x1-hWidth : y1-xOff : x1 + hWidth : pointSize];
}
/*-------------------------------------*/
- (void)NSLogRect:(NSString *)name :(NSRect)rect
{
    NSLog(@"%@ dimensions %f %f %f %f", name, CGRectGetMinX(rect),CGRectGetMinY(rect), CGRectGetMaxX(rect),CGRectGetMaxY(rect));
}
/*-------------------------------------*/
- (void)PSDragArrow:(NSPoint)midArrow :(float)pSize
{
    float nextX = midArrow.x;
    float nextY = midArrow.y;
    float length = pSize * .3;
    float arrow = length * .3;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:0.5];
    [path moveToPoint:NSMakePoint(nextX, nextY)];
    nextX -= length;
    [path lineToPoint:NSMakePoint(nextX , nextY)];
    [path lineToPoint:NSMakePoint(nextX+arrow, nextY-arrow)];
    [path lineToPoint:NSMakePoint(nextX, nextY)];
    [path lineToPoint:NSMakePoint(nextX+arrow, nextY+arrow)];
    [path lineToPoint:NSMakePoint(nextX, nextY)];
    nextX += (length * 2.0);
    [path lineToPoint:NSMakePoint(nextX, nextY)];
    [path lineToPoint:NSMakePoint(nextX-arrow, nextY-arrow)];
    [path lineToPoint:NSMakePoint(nextX, nextY)];
    [path lineToPoint:NSMakePoint(nextX-arrow, nextY+arrow)];
    [path lineToPoint:NSMakePoint(nextX, nextY)];
    nextX -= length;
    [path lineToPoint:NSMakePoint(nextX, nextY)];
    nextY -= length;
    [path lineToPoint:NSMakePoint(nextX, nextY)];
    [path lineToPoint:NSMakePoint(nextX-arrow, nextY+arrow)];
    [path lineToPoint:NSMakePoint(nextX, nextY)];
    [path lineToPoint:NSMakePoint(nextX+arrow, nextY+arrow)];
    [path lineToPoint:NSMakePoint(nextX, nextY)];
    nextY += (length * 2.0);
    [path lineToPoint:NSMakePoint(nextX, nextY)];
    [path lineToPoint:NSMakePoint(nextX-arrow, nextY-arrow)];
    [path lineToPoint:NSMakePoint(nextX, nextY)];
    [path lineToPoint:NSMakePoint(nextX+arrow, nextY-arrow)];
    [path lineToPoint:NSMakePoint(nextX, nextY)];
    [path closePath];
    [path stroke];
}
/******************************/
#define ARROW_SHIFT 0.25
#define ACC_OFFSET 0.10
#define PLUS_OFFSET 0.20
#define PLUS_WIDTH 0.125
#define HPLUS_WIDTH (PLUS_WIDTH * .5)
/******************************/
- (void)PSPlus:(float) x1 :(float) y1 :(float) pSize
{
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:pSize / 12.0];
    [path moveToPoint:NSMakePoint(x1 - PLUS_WIDTH * pSize, y1)];
    [path lineToPoint:NSMakePoint(x1 + PLUS_WIDTH * pSize, y1)];
    [path moveToPoint:NSMakePoint(x1 , y1 - PLUS_WIDTH * pSize)];
    [path lineToPoint:NSMakePoint(x1, y1 + PLUS_WIDTH * pSize)];
    [path closePath];
    [path stroke];
}
/******************************/
- (void)PSSharpButton:(NSPoint)midPoint :(float) pSize
{
    [self setMusicFont:pSize];
    midPoint.x -= pSize * 0.1;
    [self placeMusicCharAt:CGSharp : 1 : midPoint.x - pSize * ACC_OFFSET : midPoint.y : pSize];
    [self PSAccArrowUp:midPoint.x + pSize * ARROW_SHIFT : midPoint.y : pSize * 1.5];

}
/******************************/
- (void)PSFlatButton:(NSPoint)midPoint :(float) pSize
{
    midPoint.x -= pSize * 0.1;
    [self setMusicFont:pSize];
    [self placeMusicCharAt:CGFlat : 1 : midPoint.x - pSize * ACC_OFFSET : midPoint.y : pSize];
    [self PSAccArrowDown:midPoint.x + pSize * ARROW_SHIFT : midPoint.y : pSize * 1.5];
    
}
/******************************/
- (void)PSRestButton:(NSPoint)midPoint :(float) pSize
{
    [self setMusicFont:pSize];
    [self placeMusicCharAt:CGQuarterRest : 1 : midPoint.x : midPoint.y : pSize * .8];
    [self PSPlus:midPoint.x - pSize * PLUS_OFFSET : midPoint.y + (pSize * 0.1) : pSize];
}
/******************************/
#define UNDO_WIDTH 20
#define UNDO_HEIGHT 15
- (void)PSUndoButton:(NSPoint)midPoint :(float)pSize
{
    midPoint.x += pSize * .1;
    float x1 = midPoint.x + pSize * .3;
    float x2 = midPoint.x;
    float x3 = midPoint.x - pSize * .35;
    float y1 = midPoint.y - (pSize * .1);
    float y2 = midPoint.y + pSize * .20;
    float y3 = midPoint.y - (pSize * .1);
    [self PSCurveArrow:x1 :  y1 :  x2 :  y2 :  x3 :  y3 : pSize / 12.0 : pSize*.75];
}
/******************************/
/******************************/
- (void)PSDrawCustomKeySigNaturals:(float)xPos :(float)bottomPos :(int)clef :(float)pSize :(CustomAccArray *)accArray
{
    int i, type, pitch;
    float accYPos;
    bottomPos += (STEP * [self offsetForClef:clef]);
    for (i = 0; i <  NUM_CUSTOM_ACCS; ++i) {
        type = (*accArray)[i].accType;
        pitch = (*accArray)[i].accPitch;
        if (type != NO_CUSTOM_ACC && pitch != NO_CUSTOM_PITCH) {
            accYPos = bottomPos + (pitch * STEP);
            [self placeMusicCharAt:CGNatural :1 :xPos :accYPos :pSize];
        }
        xPos += FLAT_WIDTH;
    }
}
/******************************/
/******************************/
- (void)PSDrawCustomKeySig:(float)xPos :(float)bottomPos :(int)clef :(float)pSize :(CustomAccArray *)accArray
{
    int i, type, pitch;
    float accYPos;
    bottomPos += (STEP * [self offsetForClef:clef]);
    for (i = 0; i <  NUM_CUSTOM_ACCS; ++i) {
        type = (*accArray)[i].accType;
        pitch = (*accArray)[i].accPitch;
        if (type != NO_CUSTOM_ACC && pitch != NO_CUSTOM_PITCH) {
            accYPos = bottomPos + (pitch * STEP);
            switch (type) {
                case CUSTOM_DFL:
                    [self placeMusicCharAt:CGDFlat : 1 :  xPos : accYPos : pSize]; break;
                case CUSTOM_FL:
                    [self placeMusicCharAt:CGFlat : 1 :  xPos : accYPos : pSize]; break;
                case CUSTOM_NAT:
                    [self placeMusicCharAt:CGNatural : 1 :  xPos : accYPos : pSize]; break;
                case CUSTOM_SH:
                    [self placeMusicCharAt:CGSharp : 1 :  xPos : accYPos : pSize]; break;
                case CUSTOM_DSH:
                    [self placeMusicCharAt:CGDSharp : 1 :  xPos : accYPos : pSize]; break;
                case CUSTOM_TQFL:
                    [self placeMusicCharAt:CGTQFlat : 1 :  xPos : accYPos : pSize]; break;
                case CUSTOM_QFL:
                    [self placeMusicCharAt:CGQFlat : 1 :  xPos : accYPos : pSize]; break;
                case CUSTOM_QSH:
                    [self placeMusicCharAt:CGQSharp : 1 :  xPos : accYPos : pSize]; break;
                case CUSTOM_TQSH:
                     [self placeMusicCharAt:CGTQSharp : 1 :  xPos : accYPos : pSize]; break;
                default: break;
            }
        }
        xPos += FLAT_WIDTH;
    }
}
/*-------------------------------------*/
- (void)printText:(KHTextView *)khText
{
/*
    NSFont *aFont = khText.font;
    NSString *textToDraw = [khText text];
    CGRect frameRect = [khText frame];
    frameRect.origin.y -= 16.0;
    CTTextAlignment alignment = kCTTextAlignmentLeft;
    if ([khText textAlignment] == NSTextAlignmentCenter) alignment = kCTTextAlignmentCenter;
    else if ([khText textAlignment] == NSTextAlignmentRight) alignment = kCTTextAlignmentRight;
    
    if (alignment == kCTTextAlignmentLeft) frameRect.origin.x += 8.0;
    else if (alignment == kCTTextAlignmentRight) {
        frameRect.origin.x -= 6.0;
    }
    NSColor *lColor = khText.localColor;
    CTFontRef font = CTFontCreateWithName((CFStringRef)[aFont fontName], [aFont pointSize], NULL);
    CFMutableAttributedStringRef attrStr = CFAttributedStringCreateMutable(kCFAllocatorDefault, 0);
    CFAttributedStringReplaceString (attrStr, CFRangeMake(0, 0), (CFStringRef) textToDraw);
    CTParagraphStyleSetting _settings[] = {    {kCTParagraphStyleSpecifierAlignment, sizeof(alignment), &alignment} };
    CTParagraphStyleRef paragraphStyle = CTParagraphStyleCreate(_settings, sizeof(_settings) / sizeof(_settings[0]));
    CFAttributedStringSetAttribute(attrStr, CFRangeMake(0, CFAttributedStringGetLength(attrStr)), kCTParagraphStyleAttributeName, paragraphStyle);
    if (font) CFAttributedStringSetAttribute(attrStr, CFRangeMake(0, CFAttributedStringGetLength(attrStr)), kCTFontAttributeName, font);
    CFAttributedStringSetAttribute(attrStr, CFRangeMake(0, CFAttributedStringGetLength(attrStr)), kCTForegroundColorAttributeName, lColor.CGColor);
    CFRelease(paragraphStyle);
 
    CGMutablePathRef framePath = CGPathCreateMutable();
    CGPathAddRect( framePath, NULL, frameRect );
    CTFramesetterRef framesetter = CTFramesetterCreateWithAttributedString(attrStr);
    CTFrameRef frameRef = CTFramesetterCreateFrame( framesetter, CFRangeMake( 0, 0 ), framePath, NULL );
    CGContextRef currentContext = UIGraphicsGetCurrentContext();
    CGContextSetTextMatrix(currentContext, CGAffineTransformIdentity);
    CGContextSetTextDrawingMode (currentContext, kCGTextFill);
    CTFrameDraw(frameRef, currentContext);
    CFRelease(attrStr);
    CGPathRelease(framePath);
    CFRelease(font);
    CFRelease(frameRef);
    CFRelease(framesetter);
 */
}
/*-------------------------------------*/
/*-------------------------------------*/
/*-------------------------------------*/
/*-------------------------------------*/
/*-------------------------------------*/
- (void)PSSlurOutlet:(NSPoint)p1 :(NSPoint) p2 :(NSPoint)p3 :(NSPoint)p4 :(NSPoint)p5 :(float)pSize
{
     [[NSColor colorWithCalibratedRed:0.4 green:0.4 blue:0.8 alpha:1.0] set];
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:pSize / 48.0];
    [path moveToPoint:p1];
    [path lineToPoint:p4];
    [path lineToPoint:p5];
    [path lineToPoint:p3];
    [path stroke];
}
/*-------------------------------------*/
- (void)PSNewSlur5Point:(float) x0 :(float) y0 :(float) xmax :(float) ymax :(float) x3 :(float) y3 :(NSPoint)p4 :(NSPoint)p5 :(float) pSize :(float)thick
{
    float xr0, yr0, xr1, yr1, xr2, yr2, xr3, yr3;
    float phi, thickness, angle, yrmax, xrmax, dxy, mid, dxy1, dxy2;
    NSBezierPath *path2;
    NSAffineTransform *t = [NSAffineTransform transform];
    
    xr0 = yr0 = yr3 = 0.0;
    if (x3 - x0 < MIN_SLUR_SIZE) {
        mid = (x3 + x0) / 2;
        x0 = mid - 1.5;
        x3 = mid + 1.5;
    }
    thickness = thick;
    angle = atan2((y3-y0),(x3-x0));
    NSBezierPath *path = [NSBezierPath bezierPath];
    [t translateXBy:x0 yBy:y0];
    [t rotateByRadians:angle];
    xr3 = sqrt(pow((y3 - y0), 2) + pow((x3 - x0), 2));
    phi = atan2((ymax - y0),(xmax - x0)) - angle;
    dxy = sqrt(pow((ymax - y0), 2) + pow((xmax - x0), 2));
    yrmax = sin(phi) * dxy;
    xrmax = cos(phi) * dxy;
    
    phi = atan2((p4.y - y0),(p4.x - x0)) - angle;
    dxy1 = sqrt(pow((p4.y - y0), 2) + pow((p4.x - x0), 2));
    yr1 = sin(phi) * dxy1;
    xr1 = cos(phi) * dxy1;
    
    phi = atan2((p5.y - y0),(p5.x - x0)) - angle;
    dxy2 = sqrt(pow((p5.y - y0), 2) + pow((p5.x - x0), 2));
    yr2 = sin(phi) * dxy2;
    xr2 = cos(phi) * dxy2;
    
    //    yr1 = (yrmax / .75) - (yr0 * 2)  / 5.2;
    //    yr2 = yr1;
    //    xr1 = xrmax - ((xrmax - xr0) * SLUR_DIV);
    //    xr2 = xrmax + ((xr3 - xrmax) * SLUR_DIV);
    
    [path setLineWidth:0.25];
    [path moveToPoint:NSMakePoint(xr0, yr0)];
    [path curveToPoint:NSMakePoint(xr3, yr3)
         controlPoint1:NSMakePoint(xr1, yr1)
         controlPoint2:NSMakePoint(xr2, yr2)];
    if (yr1 < yr0) yr1 += thickness;
    else yr1 -= thickness;
    if (yr2 < yr3) yr2 += thickness;
    else yr2 -= thickness;
    
    [path curveToPoint:NSMakePoint(xr0, yr0)
         controlPoint1:NSMakePoint(xr2, yr2)
         controlPoint2:NSMakePoint(xr1, yr1)];
    [path closePath];
    path2 = [t transformBezierPath:path];
    [path2 fill];
}
/*-------------------------------------*/
/**************************************/
- (void)PSNewCurve5Point:(float) x0 :(float) y0 :(float) xmax :(float) ymax :(float) x3 :(float) y3 :(NSPoint)p4 :(NSPoint)p5 :(float) width :(float) curve
{
    float xr0, yr0, xr1, yr1, xr2, yr2, xr3, yr3;
    float phi, angle, yrmax, xrmax, dxy, mid, dxy1, dxy2;
    NSBezierPath *path2;
    NSAffineTransform *t = [NSAffineTransform transform];
    xr0 = yr0 = yr3 = 0.0;
    if (x3 - x0 < MIN_SLUR_SIZE) {
        mid = (x3 + x0) / 2;
        x0 = mid - 1.5;
        x3 = mid + 1.5;
    }
    angle = atan2((y3-y0),(x3-x0));
    [t translateXBy:x0 yBy:y0];
    [t rotateByRadians:angle];
    xr3 = sqrt(pow((y3 - y0), 2) + pow((x3 - x0), 2));
    phi = atan2((ymax - y0),(xmax - x0)) - angle;
    dxy = sqrt(pow((ymax - y0), 2) + pow((xmax - x0), 2));
    yrmax = sin(phi) * dxy;
    xrmax = cos(phi) * dxy;
    
    phi = atan2((p4.y - y0),(p4.x - x0)) - angle;
    dxy1 = sqrt(pow((p4.y - y0), 2) + pow((p4.x - x0), 2));
    yr1 = sin(phi) * dxy1;
    xr1 = cos(phi) * dxy1;
    
    phi = atan2((p5.y - y0),(p5.x - x0)) - angle;
    dxy2 = sqrt(pow((p5.y - y0), 2) + pow((p5.x - x0), 2));
    yr2 = sin(phi) * dxy2;
    xr2 = cos(phi) * dxy2;
    
    
    //    yr1 = (yrmax / .75) - (yr0 * 2)  / 5.2;
    //    yr2 = yr1;
    //    xr1 = xrmax - ((xrmax - xr0) * curve);
    //    xr2 = xrmax + ((xr3 - xrmax) * curve);
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(xr0, yr0)];
    [path curveToPoint:NSMakePoint(xr3, yr3)
         controlPoint1:NSMakePoint(xr1, yr1)
         controlPoint2:NSMakePoint(xr2, yr2)];
    [path setLineWidth:width];
    path2 = [t transformBezierPath:path];
    [path2 stroke];
}
/*-------------------------------------*/
- (void)PSSquiggle:(float) x1 :(float) y1 :(float) x2 :(float) y2 :(float) pSize :(float) lWidth :(int)rCode
{
    int i;
    float angle, squiggleHeight,squiggleWidth;
    int numSquiggles;
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    [DRAWER setMusicFont:pSize/2.0];
    angle = atan2((y2-y1),(x2-x1));
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [t concat];
    NSBezierPath *path = [NSBezierPath bezierPath];
    
    if (rCode == SQUIGGLE1) {
        squiggleHeight = pSize * .2;
        squiggleWidth = pSize * .2;
        numSquiggles = iRound(aLength / (squiggleWidth * 4));

        [path moveToPoint:NSMakePoint(0.0, 0.0)];
        for (i = 0; i < numSquiggles; ++i) {
            [path relativeLineToPoint:NSMakePoint(squiggleWidth, squiggleHeight)];
            [path relativeLineToPoint:NSMakePoint(squiggleWidth, -squiggleHeight)];
            [path relativeLineToPoint:NSMakePoint(squiggleWidth, -squiggleHeight)];
            [path relativeLineToPoint:NSMakePoint(squiggleWidth, squiggleHeight)];
        }
    }
    if (rCode == SQUIGGLE2) {
        squiggleHeight = pSize * .2;
        squiggleWidth = pSize * .1;
        numSquiggles = iRound(aLength / (squiggleWidth * 4));
        [path moveToPoint:NSMakePoint(0.0, 0.0)];
        for (i = 0; i < numSquiggles; ++i) {
            [path relativeLineToPoint:NSMakePoint(squiggleWidth, squiggleHeight)];
            [path relativeLineToPoint:NSMakePoint(squiggleWidth, -squiggleHeight)];
            [path relativeLineToPoint:NSMakePoint(squiggleWidth, -squiggleHeight)];
            [path relativeLineToPoint:NSMakePoint(squiggleWidth, squiggleHeight)];
        }
    }
    else if (rCode == SQUIGGLE3) {
        squiggleHeight = pSize * .075;
        squiggleWidth = pSize * .15;
        numSquiggles = iRound(aLength / (squiggleWidth * 4));
        [path moveToPoint:NSMakePoint(0.0, 0.0)];
        for (i = 0; i < numSquiggles; ++i) {
            [path relativeCurveToPoint:NSMakePoint(squiggleWidth, squiggleHeight)
                         controlPoint1:NSMakePoint(0.0, squiggleHeight * .33)
                         controlPoint2:NSMakePoint(squiggleWidth * .67, squiggleHeight)];
            
            [path relativeCurveToPoint:NSMakePoint(squiggleWidth, -squiggleHeight)
                         controlPoint1:NSMakePoint(squiggleWidth * .33, 0.0)
                         controlPoint2:NSMakePoint(squiggleWidth, -squiggleHeight * .67)];
            
            [path relativeCurveToPoint:NSMakePoint(squiggleWidth, -squiggleHeight)
                         controlPoint1:NSMakePoint(0.0, -squiggleHeight * .33)
                         controlPoint2:NSMakePoint(squiggleWidth * .67, -squiggleHeight )];
            
            [path relativeCurveToPoint:NSMakePoint(squiggleWidth, squiggleHeight)
                         controlPoint1:NSMakePoint(squiggleWidth * .33, 0.0)
                         controlPoint2:NSMakePoint(squiggleWidth, squiggleHeight * .67)];
        }
    }
    else if (rCode == SQUIGGLE4) {
        squiggleHeight = pSize * .15;
        squiggleWidth = pSize * .15;
        numSquiggles = iRound(aLength / (squiggleWidth * 4));
        [path moveToPoint:NSMakePoint(0.0, 0.0)];
        for (i = 0; i < numSquiggles; ++i) {
            [path relativeCurveToPoint:NSMakePoint(squiggleWidth, squiggleHeight)
                         controlPoint1:NSMakePoint(0.0, squiggleHeight * .5)
                         controlPoint2:NSMakePoint(squiggleWidth * .5, squiggleHeight)];
            
            [path relativeCurveToPoint:NSMakePoint(squiggleWidth, -squiggleHeight)
                        controlPoint1:NSMakePoint(squiggleWidth * .5, 0.0)
                        controlPoint2:NSMakePoint(squiggleWidth, -squiggleHeight * .5)];
            
            [path relativeCurveToPoint:NSMakePoint(squiggleWidth, -squiggleHeight)
                         controlPoint1:NSMakePoint(0.0, -squiggleHeight *.5)
                         controlPoint2:NSMakePoint(squiggleWidth * .5, -squiggleHeight )];
            
            [path relativeCurveToPoint:NSMakePoint(squiggleWidth, squiggleHeight)
                         controlPoint1:NSMakePoint(squiggleWidth * .5, 0.0)
                         controlPoint2:NSMakePoint(squiggleWidth, squiggleHeight * .5)];

        }
    }
    else if (rCode == SQUIGGLE5) {
        squiggleHeight = pSize * .2;
        squiggleWidth = pSize * .2;
        numSquiggles = iRound(aLength / (squiggleWidth * 2));
        [path moveToPoint:NSMakePoint(0.0, 0.0)];
        for (i = 0; i < numSquiggles; ++i) {
            [path relativeLineToPoint:NSMakePoint(0.0, squiggleHeight)];
            [path relativeLineToPoint:NSMakePoint(squiggleWidth, 0.0)];
            [path relativeLineToPoint:NSMakePoint(0.0, -squiggleHeight * 2.0)];
            [path relativeLineToPoint:NSMakePoint(squiggleWidth, 0.0)];
            [path relativeLineToPoint:NSMakePoint(0.0, squiggleHeight)];
        }
    }
    else if (rCode == SQUIGGLE6) {
        float dia = pSize * .35;
        float leadX = dia * 1.25;
        float leadY = dia * .5;
        float cp = dia * .7;
        float totalLead = leadX * 1.5;
        
        numSquiggles = iRound((aLength - totalLead) / dia * 1.43);
        [path moveToPoint:NSMakePoint(0.0, 0.0)];
        [path relativeCurveToPoint:NSMakePoint(leadX, leadY)
                     controlPoint1:NSMakePoint(leadX * .33, leadY)
                     controlPoint2:NSMakePoint(leadX * .67, leadY)];
       
        for (i = 0; i < numSquiggles; ++i) {
            [path relativeCurveToPoint:NSMakePoint(0, -dia)
                         controlPoint1:NSMakePoint(cp, 0)
                         controlPoint2:NSMakePoint(cp, -dia)];
            
            [path relativeCurveToPoint:NSMakePoint(0, dia)
                         controlPoint1:NSMakePoint(-cp, 0)
                         controlPoint2:NSMakePoint(-cp, dia)];
            if (i < numSquiggles - 1)
                [path relativeLineToPoint:NSMakePoint(cp, 0)];
        }
        [path relativeCurveToPoint:NSMakePoint(leadX, -leadY)
                     controlPoint1:NSMakePoint(leadX * .33, 0)
                     controlPoint2:NSMakePoint(leadX * .67, 0)];
        
    }

    [path setLineWidth:lWidth];
    [path stroke];
    [t invert];
    [t concat];
    
}
/************************************/
- (void)PSSquiggle6Start:(float) x1 :(float) y1 :(float) x2 :(float) y2 :(float) pSize :(float) lWidth :(int)rCode
{
    int i;
    float angle;
    int numSquiggles;
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    [DRAWER setMusicFont:pSize/2.0];
    angle = atan2((y2-y1),(x2-x1));
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [t concat];
    NSBezierPath *path = [NSBezierPath bezierPath];
    
    float dia = pSize * .35;
    float leadX = dia * 1.25;
    float leadY = dia * .5;
    float cp = dia * .7;
    float totalLead = leadX * .75;
    
    numSquiggles = iRound((aLength - totalLead) / dia * 1.43);
    [path moveToPoint:NSMakePoint(0.0, 0.0)];
    [path relativeCurveToPoint:NSMakePoint(leadX, leadY)
                 controlPoint1:NSMakePoint(leadX * .33, leadY)
                 controlPoint2:NSMakePoint(leadX * .67, leadY)];
    
    for (i = 0; i < numSquiggles; ++i) {
        [path relativeCurveToPoint:NSMakePoint(0, -dia)
                     controlPoint1:NSMakePoint(cp, 0)
                     controlPoint2:NSMakePoint(cp, -dia)];
        
        [path relativeCurveToPoint:NSMakePoint(0, dia)
                     controlPoint1:NSMakePoint(-cp, 0)
                     controlPoint2:NSMakePoint(-cp, dia)];
        if (i < numSquiggles - 1)
            [path relativeLineToPoint:NSMakePoint(cp, 0)];
    }
    [path setLineWidth:lWidth];
    [path stroke];
    [t invert];
    [t concat];
}
/************************************/
- (void)PSSquiggle6Middle:(float) x1 :(float) y1 :(float) x2 :(float) y2 :(float) pSize :(float) lWidth :(int)rCode
{
    int i;
    float angle;
    int numSquiggles;
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    [DRAWER setMusicFont:pSize/2.0];
    angle = atan2((y2-y1),(x2-x1));
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [t concat];
    NSBezierPath *path = [NSBezierPath bezierPath];
    
    float dia = pSize * .35;
    float leadY = dia * .5;
    float cp = dia * .7;
    float totalLead = 0.0;
    
    numSquiggles = iRound((aLength - totalLead) / dia * 1.43);
    [path moveToPoint:NSMakePoint(0.0, leadY)];
    
    for (i = 0; i < numSquiggles; ++i) {
        [path relativeCurveToPoint:NSMakePoint(0, -dia)
                     controlPoint1:NSMakePoint(cp, 0)
                     controlPoint2:NSMakePoint(cp, -dia)];
        
        [path relativeCurveToPoint:NSMakePoint(0, dia)
                     controlPoint1:NSMakePoint(-cp, 0)
                     controlPoint2:NSMakePoint(-cp, dia)];
        if (i < numSquiggles - 1)
            [path relativeLineToPoint:NSMakePoint(cp, 0)];
    }
    [path setLineWidth:lWidth];
    [path stroke];
    [t invert];
    [t concat];
}
/************************************/
- (void)PSSquiggle6End:(float) x1 :(float) y1 :(float) x2 :(float) y2 :(float) pSize :(float) lWidth :(int)rCode
{
    int i;
    float angle;
    int numSquiggles;
    float aLength = sqrt(pow(x2-x1, 2) + pow(y2-y1, 2));
    NSAffineTransform *t = [NSAffineTransform transform];
    angle = atan2((y2-y1),(x2-x1));
    [t translateXBy:x1 yBy:y1];
    [t rotateByRadians:angle];
    [t concat];
    NSBezierPath *path = [NSBezierPath bezierPath];
    float dia = pSize * .35;
    float leadX = dia * 1.25;
    float leadY = dia * .5;
    float cp = dia * .7;
    float totalLead = leadX * .75;
    
    numSquiggles = iRound((aLength - totalLead) / dia * 1.43);
    [path moveToPoint:NSMakePoint(0.0, leadY)];
    
    for (i = 0; i < numSquiggles; ++i) {
        [path relativeCurveToPoint:NSMakePoint(0, -dia)
                     controlPoint1:NSMakePoint(cp, 0)
                     controlPoint2:NSMakePoint(cp, -dia)];
        
        [path relativeCurveToPoint:NSMakePoint(0, dia)
                     controlPoint1:NSMakePoint(-cp, 0)
                     controlPoint2:NSMakePoint(-cp, dia)];
        if (i < numSquiggles - 1)
            [path relativeLineToPoint:NSMakePoint(cp, 0)];
    }
           [path relativeCurveToPoint:NSMakePoint(leadX, -leadY)
                        controlPoint1:NSMakePoint(leadX * .33, 0)
                        controlPoint2:NSMakePoint(leadX * .67, 0)];
    
    [path setLineWidth:lWidth];
    [path stroke];
    [t invert];
    [t concat];
}
/*-------------------------------------*/
/*-------------------------------------*/
- (void)PSDrawFreehand:(float)x1 :(float)y1 :(float)x2 :(float)y2  :(NSMutableArray *)pointList :(float) lineWidth :(BOOL)isClosed :(int)fillMethod :(NSColor *)lineColor :(NSColor *)fillColor :(BOOL)arrowStart :(BOOL)arrowEnd :(float)pSize
{
    NSEnumerator *enum1 = [pointList objectEnumerator];
    PointData *data;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x2, y2)];
                       
    while ((data = [enum1 nextObject])) {
        [path lineToPoint:NSMakePoint(data.xPos, data.yPos)];
        
    }
    [path setLineWidth:lineWidth];
    if (isClosed) [path closePath];
    if (fillMethod == FRAME_ONLY) {
        [lineColor set];
        [path stroke];
    }
    else if (fillMethod == FILL_ONLY) {
        [fillColor set];
        [path fill];
    }
    else {
        [fillColor set];
        [path fill];
        [lineColor set];
        [path stroke];
    }
    if (arrowEnd && !isClosed) {
        float ax1, ax2, ay1, ay2;
        if ([pointList count] == 0) {
            ax1 = x1;
            ay1 = y1;
            ax2 = x2;
            ay2 = y2;
        }
        else if ([pointList count] == 1) {
            ax1 = x2;
            ay1 = y2;
            ax2 = [[pointList lastObject] xPos];
            ay2 = [[pointList lastObject] yPos];
        }
        else {
            ax1 = [[pointList objectAtIndex:[pointList count] - 2] xPos];
            ay1 = [[pointList objectAtIndex:[pointList count] - 2] yPos];
            ax2 = [[pointList lastObject] xPos];
            ay2 = [[pointList lastObject] yPos];
        }
        [self arrowhead:pSize/18.0 : ax1 : ay1 : ax2 : ay2];
    }
    if (arrowStart && !isClosed) {
        [self arrowhead:pSize/18.0 : x2 : y2 : x1 : y1];
    }
}
/*-------------------------------------*/
- (void)PSDrawFreehandExtra:(float)x1 :(float)y1 :(float)x2 :(float)y2 :( NSMutableArray *)pointList :(float) lineWidth :(NSPoint)extra
{
    NSEnumerator *enum1 = [pointList objectEnumerator];
    PointData *data;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    
    while ((data = [enum1 nextObject])) {
        [path lineToPoint:NSMakePoint(data.xPos, data.yPos)];
        
    }
    if (extra.x != 0.0 && extra.y != 0.0) [path lineToPoint:extra];

    [path setLineWidth:lineWidth];
    [path stroke];
}
/*-------------------------------------*/
/******************************/
- (void)calcExtraPoint:(float) x0p :(float) y0p :(float) xmax :(float) ymax :(float) x3p :(float) y3p :(float *) newX4 :(float *) newY4 :(float *) newX5 :(float *)newY5
{
    float xr0, yr0, xr3, yr3;
    float phi, angle, yrmax, xrmax, dxy;
    NSAffineTransform *t = [NSAffineTransform transform];
    xr0 = yr0 = yr3 = 0.0;
    angle = atan2((y3p-y0p),(x3p-x0p));
    [t translateXBy:x0p yBy:y0p];
    [t rotateByRadians:angle];
    [t concat];
    xr3 = sqrt(pow((y3p - y0p), 2) + pow((x3p - x0p), 2));
    phi = atan2((ymax - y0p),(xmax - x0p)) - angle;
    dxy = sqrt(pow((ymax - y0p), 2) + pow((xmax - x0p), 2));
    yrmax = sin(phi) * dxy;
    xrmax = cos(phi) * dxy;
    float cp1x = 0.0 + (.667 * (xrmax - 0.0));
    float cp1y = 0.0 + (.667 * (yrmax - 0.0));
    float cp2x = xr3 + (.667 * (xrmax - xr3));
    float cp2y = 0.0 + (.667 * (yrmax - 0.0));
    NSPoint newPoint1 = [t transformPoint:NSMakePoint(cp1x, cp1y)];
    NSPoint newPoint2 = [t transformPoint:NSMakePoint(cp2x, cp2y)];
    *newX4 = newPoint1.x;
    *newY4 = newPoint1.y;
    *newX5 = newPoint2.x;
    *newY5 = newPoint2.y;
    [t invert];
    [t concat];
}
/*-------------------------------------*/
- (void)addCurveSegment:(NSBezierPath *)path :(NSPoint)p1 :(NSPoint)p2 :(NSPoint)p3
{
    float x4, y4, x5, y5;
    [self calcExtraPoint:p1.x : p1.y :p2.x : p2.y : p3.x : p3.y : &x4 : &y4 : &x5 : &y5];
    [path curveToPoint:p3
         controlPoint1:NSMakePoint(x4, y4)
         controlPoint2:NSMakePoint(x5, y5)];
}
/*-------------------------------------*/
- (void)PSDrawFreehandCurve:(float)x1 :(float)y1 :(float) x2 :(float) y2 :(NSMutableArray *)pointList :(float)lineWidth :(BOOL)isClosed :(int)fillMethod :(NSColor *)lineColor :(NSColor *)fillColor :(BOOL)arrowStart :(BOOL)arrowEnd :(float)pSize
{
    PointData *data;
    NSBezierPath *path = [NSBezierPath bezierPath];
    float nextX, nextY;
    float prevX = x1;
    float prevY = y1;
    float midX = x2;
    float midY = y2;
    
    if ((!isClosed  && fillMethod == FRAME_ONLY) || [pointList count] == 0 ) {
        [path moveToPoint:NSMakePoint(x1, y1)];
        prevX = x1;
        prevY = y1;
        midX = x2;
        midY = y2;
        [path lineToPoint:NSMakePoint(prevX + ((midX-prevX) * .667), prevY + ((midY-prevY) * .667))];
    }
    else {
        prevX = [[pointList lastObject] xPos];
        prevY = [[pointList lastObject] yPos];
        midX = x1;
        midY = y1;
        nextX = x2;
        nextY = y2;
        [path moveToPoint:NSMakePoint(prevX + ((midX - prevX) * .333), prevY + ((midY - prevY) * .333))];
        [path lineToPoint:NSMakePoint(prevX + ((midX-prevX) * .667), prevY + ((midY-prevY) * .667))];
        [self addCurveSegment:path :NSMakePoint(prevX + ((midX-prevX) * .667), prevY + ((midY-prevY) * .667))
                             :NSMakePoint (midX, midY)
                             :NSMakePoint(midX + ((nextX-midX) * .333), midY + ((nextY-midY) * .333))];
        [path lineToPoint:NSMakePoint(midX + ((nextX-midX) * .667), midY + ((nextY-midY) * .667))];
        prevX = midX;
        prevY = midY;
        midX = nextX;
        midY = nextY;
    }
    if ([pointList count] == 0) {
        [path lineToPoint:NSMakePoint(x2, y2)];
    }
    else {
        int i;
        for (i = 0; i < [pointList count]; ++i) {
            data = [pointList objectAtIndex:i];
            nextX = data.xPos;
            nextY = data.yPos;
            [self addCurveSegment:path :NSMakePoint(prevX + ((midX-prevX) * .667), prevY + ((midY-prevY) * .667))
                                 :NSMakePoint (midX, midY)
                                 :NSMakePoint(midX + ((nextX-midX) * .333), midY + ((nextY-midY) * .333))];
            [path lineToPoint:NSMakePoint(midX + ((nextX-midX) * .667), midY + ((nextY-midY) * .667))];
            prevX = midX;
            prevY = midY;
            midX = nextX;
            midY = nextY;
        }
        if ((!isClosed  && fillMethod == FRAME_ONLY) || [pointList count] == 0) [path lineToPoint:NSMakePoint(nextX, nextY)];
        else
            [self addCurveSegment:path :NSMakePoint(prevX + ((midX-prevX) * .667), prevY + ((midY-prevY) * .667))
                                 :NSMakePoint (midX, midY)
                                 :NSMakePoint(midX + ((x1-midX) * .333), midY + ((y1-midY) * .333))];
    }
    [path setLineWidth:lineWidth];
    if (isClosed) [path closePath];
    if (fillMethod == FRAME_ONLY) {
        [lineColor set];
        [path stroke];
    }
    else if (fillMethod == FILL_ONLY) {
        [fillColor set];
        [path fill];
    }
    else {
        [fillColor set];
        [path fill];
        [lineColor set];
        [path stroke];
    }
    if (arrowEnd && !isClosed) {
        float ax1, ax2, ay1, ay2;
        if ([pointList count] == 0) {
            ax1 = x1;
            ay1 = y1;
            ax2 = x2;
            ay2 = y2;
        }
        else if ([pointList count] == 1) {
            ax1 = x2;
            ay1 = y2;
            ax2 = [[pointList lastObject] xPos];
            ay2 = [[pointList lastObject] yPos];
        }
        else {
            ax1 = [[pointList objectAtIndex:[pointList count] - 2] xPos];
            ay1 = [[pointList objectAtIndex:[pointList count] - 2] yPos];
            ax2 = [[pointList lastObject] xPos];
            ay2 = [[pointList lastObject] yPos];
        }
        [self arrowhead:pSize/18.0 : ax1 : ay1 : ax2 : ay2];
    }
    if (arrowStart && !isClosed) {
        [self arrowhead:pSize/18.0 : x2 : y2 : x1 : y1];
    }
}
/*-------------------------------------*/
/*-------------------------------------*/
/*-------------------------------------*/
- (void)PSPianoMidArrow:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(float)width
{
    float ht = (pSize * .5);
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path relativeLineToPoint:NSMakePoint(ht / 2.0, ht)];
    [path relativeLineToPoint:NSMakePoint(ht / 2.0, -ht)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path setLineWidth:width];
    [path stroke];
    [self arrowhead:pSize/18.0 : x1 : y1 : x2 : y2];
}
/*-------------------------------------*/
- (void)PSPianoHump:(float) x1 :(float) y1 :(float) x2 :(float) y2 :(float) midX :(float) pSize :(float) width :(int)withBarArrow
{
    float ht = (pSize * .5);
    NSBezierPath *path = [NSBezierPath bezierPath];
    if (withBarArrow == START_BAR || withBarArrow == END_BAR ) {
        [path moveToPoint:NSMakePoint(x1, y1 + pSize * .4)];
        [path lineToPoint:NSMakePoint(x1, y1)];
    }
    else {
        [path moveToPoint:NSMakePoint(x1, y1)];
    }
    [path lineToPoint:NSMakePoint(midX - (ht / 2.0), y1)];
    [path lineToPoint:NSMakePoint(midX, y1 + ht)];
    [path lineToPoint:NSMakePoint(midX + (ht / 2.0), y1)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    if (withBarArrow == END_BAR) [path lineToPoint:NSMakePoint(x2, y2 + pSize * .4)];
    [path setLineWidth:width];
    [path stroke];
    if (withBarArrow == END_ARROW) {
        [self arrowhead:pSize/18.0 : x1 : y1 : x2 : y1];
    }
}
/*-------------------------------------*/
- (void)PSPianoHumpStart:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(float) width :(int)withBarArrow :(NSMutableArray *)pointList
{
    float ht = (pSize * .5);
    float midX;
    float startX = 10000.0;
    if ([pointList count]) startX = [[pointList objectAtIndex:0] xPos];
    NSBezierPath *path = [NSBezierPath bezierPath];
    if (startX > x1) {
        if (withBarArrow == START_BAR || withBarArrow == END_BAR || withBarArrow == END_ARROW) {
            [path moveToPoint:NSMakePoint(x1, y1 + pSize * .4)];
            [path lineToPoint:NSMakePoint(x1, y1)];
        }
        else {
            [path moveToPoint:NSMakePoint(x1, y1)];
        }
    }
    else [path moveToPoint:NSMakePoint(startX - ht / 2.0, y1)];
    
    NSEnumerator *enum1 = [pointList objectEnumerator];
    PointData *data;
    while ((data = [enum1 nextObject])) {
        midX = [data xPos];
        [path lineToPoint:NSMakePoint(midX - ht / 2.0, y1)];
        [path lineToPoint:NSMakePoint(midX, y1 + ht)];
        [path lineToPoint:NSMakePoint(midX + ht / 2.0, y1)];
    }
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path setLineWidth:width];
    [path stroke];
}
/*-------------------------------------*/
- (void)PSPianoHumpMiddle:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(float)width :(int)withBarArrow :(NSMutableArray *)pointList
{
    float ht = (pSize * .5);
    float midX;
    float startX = 100000.0;
    float endX = 0.0;
    if ([pointList count]) {
        startX = [[pointList objectAtIndex:0] xPos];
        endX = [[pointList lastObject] xPos];
    }
    NSBezierPath *path = [NSBezierPath bezierPath];
    if (startX > x1)
        [path moveToPoint:NSMakePoint(x1, y1)];
    else [path moveToPoint:NSMakePoint(startX - ht / 2.0, y1)];
    NSEnumerator *enum1 = [pointList objectEnumerator];
    PointData *data;
    while ((data = [enum1 nextObject])) {
        midX = [data xPos];
        [path lineToPoint:NSMakePoint(midX - ht / 2.0, y1)];
        [path lineToPoint:NSMakePoint(midX, y1 + ht)];
        [path lineToPoint:NSMakePoint(midX + ht / 2.0, y1)];
    }
    if (endX < x2) [path lineToPoint:NSMakePoint(x2, y2)];
    [path setLineWidth:width];
    [path stroke];
}
/*-------------------------------------*/
- (void)PSPianoHumpEnd:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(float)width :(int)withBarArrow :(NSMutableArray *)pointList
{
    float ht = (pSize * .5);
    float midX;
    float endX = 0.0;
    if ([pointList count]) endX = [[pointList lastObject] xPos];
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    NSEnumerator *enum1 = [pointList objectEnumerator];
    PointData *data;
    while ((data = [enum1 nextObject])) {
        midX = [data xPos];
        [path lineToPoint:NSMakePoint(midX - ht / 2.0, y1)];
        [path lineToPoint:NSMakePoint(midX, y1 + ht)];
        [path lineToPoint:NSMakePoint(midX + ht / 2.0, y1)];
    }
    if (endX < x2) {
        [path lineToPoint:NSMakePoint(x2, y2)];
        if (withBarArrow == END_BAR || withBarArrow == END_BAR_ONLY) {
            [path lineToPoint:NSMakePoint(x2, y2 + pSize * .4)];
        }
    }
    [path setLineWidth:width];
    [path stroke];
    if (withBarArrow == END_ARROW && endX < x2) [self arrowhead:pSize/18.0 : x1 : y1 : x2 : y1];
}
/*-------------------------------------*/
- (void)PSPianoHumpComplete:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(float)width :(int)withBarArrow :(NSMutableArray *)pointList
{
    float ht = (pSize * .5);
    float midX;
    float startX = 100000.0;
    float endX = 0.0;
    if ([pointList count]) {
        startX = [[pointList objectAtIndex:0] xPos];
        endX = [[pointList lastObject] xPos];
    }
    NSBezierPath *path = [NSBezierPath bezierPath];
    if (startX > x1) {
        if (withBarArrow == START_BAR || withBarArrow == END_BAR || withBarArrow == END_ARROW) {
            [path moveToPoint:NSMakePoint(x1, y1 + pSize * .4)];
            [path lineToPoint:NSMakePoint(x1, y1)];
        }
        else {
            [path moveToPoint:NSMakePoint(x1, y1)];
        }
    }
    else [path moveToPoint:NSMakePoint(startX - ht / 2.0, y1)];
    NSEnumerator *enum1 = [pointList objectEnumerator];
    PointData *data;
    while ((data = [enum1 nextObject])) {
        midX = [data xPos];
        [path lineToPoint:NSMakePoint(midX - ht / 2.0, y1)];
        [path lineToPoint:NSMakePoint(midX, y1 + ht)];
        [path lineToPoint:NSMakePoint(midX + ht / 2.0, y1)];
    }
    if (endX < x2) {
        [path lineToPoint:NSMakePoint(x2, y2)];
        if (withBarArrow == END_BAR || withBarArrow == END_BAR_ONLY) {
            [path lineToPoint:NSMakePoint(x2, y2 + pSize * .4)];
        }
    }
    [path setLineWidth:width];
    [path stroke];
    if (withBarArrow == END_ARROW && endX < x2) [self arrowhead:pSize/18.0 : x1 : y1 : x2 : y1];
}
/*-------------------------------------*/
/*-------------------------------------*/
- (void)drawMuteOn:(NSRect)aRect
{
    CGFloat radius = 3.0;
    CGFloat minx = CGRectGetMinX(aRect);
    CGFloat miny = CGRectGetMinY(aRect);
    CGFloat textOff = aRect.size.width * .18;
    CGFloat textYOff = aRect.size.height * .1;
    NSBezierPath *path = [NSBezierPath bezierPathWithRoundedRect:aRect xRadius:radius yRadius:radius];
    [path setLineWidth:1.0];
    [[NSColor colorWithCalibratedRed:249.0/255.0 green:221.0/255.0 blue:0.0 alpha:1.0] set];
    [path fill];
    [[NSColor blackColor] set];
    [path stroke];
    CGFloat height = aRect.size.height;
    [self placeCharAt:"M" : minx + textOff : miny + textYOff : [NSFont fontWithName:@"Helvetica-Bold" size:height]];
}
/*-------------------------------------*/
- (void)drawMuteOff:(NSRect)aRect
{
    CGFloat radius = 3.0;
    CGFloat minx = CGRectGetMinX(aRect);
    CGFloat miny = CGRectGetMinY(aRect);
    CGFloat textOff = aRect.size.width * .18;
    CGFloat textYOff = aRect.size.height * .1;
    NSBezierPath *path = [NSBezierPath bezierPathWithRoundedRect:aRect xRadius:radius yRadius:radius];
    [path setLineWidth:1.0];
    [[NSColor colorWithCalibratedRed:0.8 green:0.8 blue:0.8 alpha:1.0] set];
    [path fill];
    [[NSColor blackColor] set];
    [path stroke];
    CGFloat height = aRect.size.height;
    [self placeCharAt:"M" : minx + textOff : miny + textYOff : [NSFont fontWithName:@"Helvetica-Bold" size:height]];
}
/*-------------------------------------*/
- (void)drawSoloOn:(NSRect)aRect
{
    CGFloat radius = 3.0;
    CGFloat minx = CGRectGetMinX(aRect);
    CGFloat miny = CGRectGetMinY(aRect);
    CGFloat textOff = aRect.size.width * .23;
    CGFloat textYOff = aRect.size.height * .1;
    NSBezierPath *path = [NSBezierPath bezierPathWithRoundedRect:aRect xRadius:radius yRadius:radius];;
    [path setLineWidth:1.0];
    [[NSColor colorWithCalibratedRed:1.0 green:0.0 blue:0.0 alpha:1.0] set];
    [path fill];
    [[NSColor blackColor] set];
    [path stroke];
    CGFloat height = aRect.size.height;
    [self placeCharAt:"S" : minx + textOff : miny + textYOff : [NSFont fontWithName:@"Helvetica-Bold" size:height]];
}
/*-------------------------------------*/
- (void)drawSoloOff:(NSRect)aRect
{
     CGFloat radius = 3.0;
     CGFloat minx = CGRectGetMinX(aRect);
     CGFloat miny = CGRectGetMinY(aRect);
     CGFloat textOff = aRect.size.width * .23;
     CGFloat textYOff = aRect.size.height * .1;
     NSBezierPath *path = [NSBezierPath bezierPathWithRoundedRect:aRect xRadius:radius yRadius:radius];;
     [path setLineWidth:1.0];
     [[NSColor colorWithCalibratedRed:0.8 green:0.8 blue:0.8 alpha:1.0] set];
     [path fill];
     [[NSColor blackColor] set];
     [path stroke];
     CGFloat height = aRect.size.height;
     [self placeCharAt:"S" : minx + textOff : miny + textYOff : [NSFont fontWithName:@"Helvetica-Bold" size:height]];
}
/*-------------------------------------*/
/*-------------------------------------*/
- (void)drawPlusOff:(NSRect)aRect :(BOOL)selected
{
    CGFloat radius = 3.0;
    CGFloat minx = CGRectGetMinX(aRect);
    CGFloat miny = CGRectGetMinY(aRect);
    CGFloat textOff = aRect.size.width * .3;
    CGFloat textYOff = aRect.size.height * .2;
    CGFloat height = aRect.size.height;
    NSFont *font = [NSFont fontWithName:@"Helvetica-Bold" size:height];
    [self gradientButtonInRect:aRect :selected];
    NSBezierPath *path = [NSBezierPath bezierPathWithRoundedRect:aRect xRadius:radius yRadius:radius];
    [path setLineWidth:1.0];
    [[NSColor blackColor] set];
    [path stroke];
    if (selected) [[NSColor blueColor] set];
    [self placeCharAt:"+" : minx + textOff : miny + textYOff : font];
}
/*-------------------------------------*/
- (void)drawMinusOff:(NSRect)aRect :(BOOL)selected
{
    CGFloat radius = 3.0;
    CGFloat minx = CGRectGetMinX(aRect);
    CGFloat miny = CGRectGetMinY(aRect);
    CGFloat textOff = aRect.size.width * .38;
    CGFloat textYOff = aRect.size.height * .2;
    CGFloat height = aRect.size.height;
    NSFont *font = [NSFont fontWithName:@"Helvetica-Bold" size:height];
    [self gradientButtonInRect:aRect : selected];
    NSBezierPath *path = [NSBezierPath bezierPathWithRoundedRect:aRect xRadius:radius yRadius:radius];
    [path setLineWidth:1.0];
    [[NSColor blackColor] set];
    [path stroke];
    if (selected) [[NSColor blueColor] set];
    [self placeCharAt:"-" : minx + textOff : miny + textYOff : font];
}
/*-------------------------------------*/
- (void)drawFormatButton:(NSRect)aRect :(BOOL)selected
{
    CGFloat radius = 3.0;
    CGFloat inset = aRect.size.width * .1;
    CGFloat arrowDist = aRect.size.width * .2;
    CGFloat arrowDistY = aRect.size.width * .3;
    CGFloat arrowDist2 = aRect.size.width * .15;
    CGFloat thick = aRect.size.width * .04;
    CGFloat midx = CGRectGetMidX(aRect);
    CGFloat midy = CGRectGetMidY(aRect);
    [self gradientButtonInRect:aRect : selected];
    NSBezierPath *path = [NSBezierPath bezierPathWithRoundedRect:aRect xRadius:radius yRadius:radius];
    [path setLineWidth:1.0];
    [[NSColor blackColor] set];
    [path stroke];
    aRect = CGRectInset(aRect, inset, inset);
    CGFloat startX = aRect.origin.x;
    CGFloat endX = CGRectGetMaxX(aRect);
    if (selected) [[NSColor blueColor] set];
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(midx, midy + thick)];
    [path lineToPoint:NSMakePoint(startX + arrowDist2, midy + thick)];
    [path lineToPoint:NSMakePoint(startX + arrowDist , midy + arrowDistY)];
    [path lineToPoint:NSMakePoint(startX, midy)];
    [path lineToPoint:NSMakePoint(startX + arrowDist, midy - arrowDistY)];
    [path lineToPoint:NSMakePoint(startX + arrowDist2, midy - thick)];
    [path lineToPoint:NSMakePoint(endX - arrowDist2, midy - thick)];
    [path lineToPoint:NSMakePoint(endX - arrowDist, midy - arrowDistY)];
    [path lineToPoint:NSMakePoint(endX, midy)];
    [path lineToPoint:NSMakePoint(endX - arrowDist, midy + arrowDistY)];
    [path lineToPoint:NSMakePoint(endX - arrowDist2, midy + thick)];
    [path lineToPoint:NSMakePoint(endX, midy + thick)];
    [path closePath];
    [path fill];
}
/*-------------------------------------*/
- (void)gradientButtonInRect:(NSRect)drawRect :(BOOL)selected
{
    CGContextRef  ctx = [[NSGraphicsContext currentContext] CGContext];
    CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
    NSPoint point;
    NSPoint point2;
    CGFloat locations[2];  // was 5
    NSColor *color;
    CGGradientRef gradient;
    
    CGMutablePathRef path = CGPathCreateMutable();
    CGPathAddRect(path, NULL, drawRect);
    NSMutableArray *colors = [NSMutableArray arrayWithCapacity:2];  // was 5
    
    color = [NSColor whiteColor];
    [colors addObject:color];
    color = [NSColor colorWithCalibratedRed:0.6 green:0.6 blue:0.9 alpha:1.0];
    [colors addObject:color];
    if (selected) {
        locations[0] = 1.0;
        locations[1] = 0.0;
    }
    else {
        locations[0] = 0.0;
        locations[1] = 1.0;
        
    }
    gradient = CGGradientCreateWithColors(space, (__bridge CFArrayRef)colors, locations);
    CGContextAddPath(ctx, path);
    CGContextSaveGState(ctx);
    CGContextEOClip(ctx);
    point = NSMakePoint(CGRectGetMidX(drawRect), CGRectGetMaxY(drawRect));
    point2 = NSMakePoint(CGRectGetMidX(drawRect), CGRectGetMinY(drawRect));
    CGContextDrawLinearGradient(ctx, gradient, point, point2, (kCGGradientDrawsBeforeStartLocation | kCGGradientDrawsAfterEndLocation));
    CGContextRestoreGState(ctx);
    CGGradientRelease(gradient);
    CGPathRelease(path);
    CGColorSpaceRelease(space);

}
/*-------------------------------------*/
- (void)placeCypherCharAt:(nonnull CGGlyph[]) buffer :(size_t)len :(float)xPos :(float)yPos :(NSFont *)font
{
    CGContextRef  cgContext = [[NSGraphicsContext currentContext] CGContext];
    CGContextSaveGState(cgContext);
    CGPoint positions[len];
    CGSize advances[len];
    CGFontRef cFont = CTFontCopyGraphicsFont((__bridge CTFontRef)font, nil);
    CTFontGetAdvancesForGlyphs((__bridge CTFontRef)font, kCTFontOrientationDefault, buffer, advances, len);
    for (NSInteger i = 0; i < len; ++i) {
        positions[i] = CGPointMake(xPos, yPos);
        CGSize advance = advances[i];
        xPos += advance.width;
        yPos += advance.height;
    }
    CGContextSaveGState(cgContext);
    CGContextSetFont(cgContext, cFont);
    CGContextSetFontSize(cgContext, [font pointSize]);
    CGContextSetTextMatrix( cgContext, CGAffineTransformIdentity);
    CGContextShowGlyphsAtPositions(cgContext, buffer, positions, len);
    CGContextRestoreGState(cgContext);
 }
/*-------------------------------------*/
- (void)drawSquareHook:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)width
{
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x1, y2)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path setLineWidth:width];
    [path setLineCapStyle:NSLineCapStyleButt];
    [path stroke];
}
/*-------------------------------------*/
- (void)drawSquareGiftHook:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)width
{
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x2, y1)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path setLineWidth:width];
    [path setLineCapStyle:NSLineCapStyleButt];
    [path stroke];
}
/*-------------------------------------*/
- (void)drawSquareHookArrow:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)width :(float)pSize
{
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x1, y2)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path setLineWidth:width];
    [path setLineCapStyle:NSLineCapStyleButt];
    [path stroke];
    [self arrowhead:pSize/14.0 : x1 : y2 : x2 : y2];
}
/*-------------------------------------*/
- (void)drawAngleArrow:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)width :(float)pSize
{
    float offX = pSize * .4;
    float offY = pSize * .4;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1-offX, y1- offY)];
    [path lineToPoint:NSMakePoint(x1, y1)];
    [path lineToPoint:NSMakePoint(x2, y2)];
    [path setLineWidth:width];
    [path setLineCapStyle:NSLineCapStyleButt];
    [path stroke];
    [self arrowhead:pSize/14.0 : x1 : y1 : x2 : y2];
}
/*-------------------------------------*/
#define PSCYPHER_END (pSize * .25)
/*-------------------------------------*/
- (void)PSTupletBracketCypher:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize :(float)nWidth :(int)dir
{
    float centreX = x1 + ((x2 - x1) / 2);
    float centreY = y1 + ((y2 - y1) / 2);
    float ratio = (x2 - x1 != 0.0 ? (y2 - y1)/(x2 - x1) : 0.0);
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1, y1 + (PSCYPHER_END * (dir * -1)))];
    [path curveToPoint:NSMakePoint(centreX-nWidth,centreY-(nWidth * ratio))
         controlPoint1:NSMakePoint(x1, y1) controlPoint2:NSMakePoint((x1 + centreX-nWidth) / 2.0, y1)];
    
    
    [path moveToPoint:NSMakePoint(centreX+nWidth,centreY-(nWidth * ratio))];
    [path curveToPoint:NSMakePoint(x2, y2 + (PSCYPHER_END * (dir * -1)))
         controlPoint1:NSMakePoint(((centreX+nWidth) + x2) / 2.0, y2) controlPoint2:NSMakePoint(x2, y2)];
    [path setLineWidth:PSTUPLET_LINE_WIDTH];
    [path stroke];
}
/*-------------------------------------*/
- (void)placeFatCharAt:(char *)str :(float)xPos :(float)yPos :(NSFont *)font
{
#ifdef NA_VERSION_3  // thy this....
    yPos += [font pointSize] * .1;
    xPos += 0.0;
#elif NA_VERSION_2  // thy this....
    yPos += [font pointSize] * .1;
    xPos += 0.0;
#else
    yPos -= [font pointSize] * .25;
    xPos += [font pointSize] * .1;
#endif
    CGContextRef  cgContext = [[NSGraphicsContext currentContext] CGContext];
    CGContextSaveGState(cgContext);
    CGAffineTransform t = CGAffineTransformMakeScale(1.0,0.667);
    CGContextSetTextMatrix( cgContext, t);
    
    CGContextSetTextDrawingMode (cgContext, kCGTextFill);
    NSString *drawString = [NSString stringWithCString:str encoding:NSASCIIStringEncoding];
    NSPoint pos = NSMakePoint(xPos, yPos);
    [drawString drawAtPoint:pos withAttributes:@{NSFontAttributeName:font}];
    CGContextRestoreGState(cgContext);
 }
/*-------------------------------------*/
- (void)placeNormalCharAt:(char *)str :(float)xPos :(float)yPos :(NSFont *)font
{
    yPos += [font pointSize] * .1;
    xPos += 0.0;
    CGContextRef  cgContext = [[NSGraphicsContext currentContext] CGContext];
    CGContextSaveGState(cgContext);
    CGContextSetTextMatrix( cgContext, CGAffineTransformIdentity);
    NSString *string = [NSString stringWithUTF8String:str];
    NSAttributedString *aString = [[NSAttributedString alloc] initWithString:string attributes:@{NSFontAttributeName:font}];
    CTLineRef line = CTLineCreateWithAttributedString((__bridge CFAttributedStringRef)aString);
    CFArrayRef runArray = CTLineGetGlyphRuns(line);
    const CTRunRef run = (CTRunRef)CFArrayGetValueAtIndex(runArray, 0);
    CFIndex glyphCount = CTRunGetGlyphCount(run);
    CGGlyph glyphs[glyphCount];
    NSPoint glyphPositions[glyphCount];
     CTRunGetGlyphs(run, CFRangeMake(0,glyphCount), glyphs);
    CTRunGetPositions(run, CFRangeMake(0,glyphCount), glyphPositions);
    for (int i = 0; i < glyphCount; ++i) {
        glyphPositions[i].x += xPos;
        glyphPositions[i].y += yPos;
    }
    CTFontDrawGlyphs((__bridge CTFontRef)font, glyphs, glyphPositions, glyphCount, cgContext);
    CGContextRestoreGState(cgContext);
}
/*-------------------------------------*/
- (void)PSDrawEdit:(NSRect)box :(float)pSize
{
    float x1 = CGRectGetMidX(box) + (pSize * .15);
    float y1 = CGRectGetMinY(box) + (pSize * .3);
    float x2 = CGRectGetMidX(box) + (pSize * .02);
    float y2 = CGRectGetMaxY(box) - (pSize * .7);

    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1,y1)];
    [path lineToPoint:NSMakePoint(x2,y2)];
    [path setLineWidth:pSize *.1];
    [path closePath];
    [path stroke];
    [self arrowheadWide:pSize *.07 : x1 : y1 : x2 : y2];
}
/*-------------------------------------*/
- (void)PSDrawInsertion:(NSRect)box :(float)pSize
{
    [self PSDrawDamp:CGRectGetMidX(box) :CGRectGetMidY(box) :pSize];
}
/*-------------------------------------*/
- (void)PSMedCClef:(float)x1 :(float)y1 :(float)pSize
{
    float inc = pSize / 26.0;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1 + 3.0 * inc, y1 + 6.0 * inc)];
    [path curveToPoint:NSMakePoint(x1 + -2.0 * inc, y1 + 1.0 * inc)
         controlPoint1:NSMakePoint(x1 + -2.0 * inc, y1 + 6.0 * inc) controlPoint2:NSMakePoint(x1 + -2.0 * inc, y1 + 6.0 * inc)];
    [path lineToPoint:NSMakePoint(x1 + -2.0 * inc, y1 + -1.0 * inc)];
    
    [path curveToPoint:NSMakePoint(x1 + 3.0 * inc, y1 + -6.0 * inc)
         controlPoint1:NSMakePoint(x1 + -2.0 * inc, y1 + -6.0 * inc) controlPoint2:NSMakePoint(x1 + -2.0 * inc, y1 + -6.0 * inc)];
    
    [path lineToPoint:NSMakePoint(x1 + 3.0 * inc, y1 + -1.5 * inc)];
    
    [path curveToPoint:NSMakePoint(x1 + -1.5 * inc, y1 )
         controlPoint1:NSMakePoint(x1 + -1.5 * inc, y1 + -1.5 * inc) controlPoint2:NSMakePoint(x1 + -1.5 * inc, y1 + -1.0 * inc)];
    [path curveToPoint:NSMakePoint(x1 + 3.0 * inc, y1 + 1.5 * inc)
         controlPoint1:NSMakePoint(x1 + -1.5 * inc, y1 + 1.0 * inc) controlPoint2:NSMakePoint(x1 + -1.5 * inc, y1 + 1.5 * inc)];
    [path lineToPoint:NSMakePoint(x1 + 3.0 * inc, y1 + 6.0 * inc)];
    [path closePath];
    [path fill];
}
/*-------------------------------------*/
- (void)PSMedFClef:(float)x1 :(float)y1 :(float)pSize
{
    
    float inc = pSize / 26.0;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1 + 5.0 * inc, y1 + 6.0 * inc)];
    [path curveToPoint:NSMakePoint(x1 + 0.0 * inc, y1 + 1.0 * inc)
         controlPoint1:NSMakePoint(x1 + 0.0 * inc, y1 + 6.0 * inc) controlPoint2:NSMakePoint(x1 + 0.0 * inc, y1 + 6.0 * inc)];
    [path lineToPoint:NSMakePoint(x1 + 0.0 * inc, y1 + -1.0 * inc)];
    
    [path curveToPoint:NSMakePoint(x1 + 5.0 * inc, y1 + -6.0 * inc)
         controlPoint1:NSMakePoint(x1 + 0.0 * inc, y1 + -6.0 * inc) controlPoint2:NSMakePoint(x1 + 0.0 * inc, y1 + -6.0 * inc)];
    
    [path lineToPoint:NSMakePoint(x1 + 5.0 * inc, y1 + -1.5 * inc)];
    
    [path curveToPoint:NSMakePoint(x1 + 0.5 * inc, y1 )
         controlPoint1:NSMakePoint(x1 + 0.5 * inc, y1 + -1.5 * inc) controlPoint2:NSMakePoint(x1 + 0.5 * inc, y1 + -1.0 * inc)];
    [path curveToPoint:NSMakePoint(x1 + 5.0 * inc, y1 + 1.5 * inc)
         controlPoint1:NSMakePoint(x1 + 0.5 * inc, y1 + 1.0 * inc) controlPoint2:NSMakePoint(x1 + 0.5 * inc, y1 + 1.5 * inc)];
    [path lineToPoint:NSMakePoint(x1 + 5.0 * inc, y1 + 6.0 * inc)];
    [path closePath];
    [path fill];
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(x1 + -5.0 * inc, y1 + -2.5 * inc)];
    [path lineToPoint:NSMakePoint(x1 + -5.0 * inc, y1 + 3.0 * inc)];
    [path curveToPoint:NSMakePoint(x1 + -0.5 * inc, y1 + 0.0 * inc)
         controlPoint1:NSMakePoint(x1 + -0.5 * inc, y1 + 3.0 * inc)
         controlPoint2:NSMakePoint(x1 + -0.5 * inc, y1 + 3.0 * inc)];
    [path lineToPoint:NSMakePoint(x1 + -0.5 * inc, y1 + -9.0 * inc)];
    [path lineToPoint:NSMakePoint(x1 + -1.0 * inc, y1 + -9.0 * inc)];
    [path lineToPoint:NSMakePoint(x1 + -1.0 * inc, y1 + -5.0 * inc)];

    [path curveToPoint:NSMakePoint(x1 + -2.5 * inc, y1 + -2.5 * inc)
         controlPoint1:NSMakePoint(x1 + -1.0 * inc, y1 + -3.0 * inc)
         controlPoint2:NSMakePoint(x1 + -1.5 * inc, y1 + -2.5 * inc)];
    [path lineToPoint:NSMakePoint(x1 + -5.0 * inc, y1 + -2.5 * inc)];
    [path closePath];
    [path fill];
}
/*-------------------------------------*/
- (void)PSLachenClef:(float)x1 :(float)y1 :(float) pSize
{
    float mult = 24.0 / pSize;
    float xOrigin = x1 + (1.0 * mult);
    float yOrigin = y1 - (16.0 * mult);
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(xOrigin + (5.0 * mult), yOrigin)];
    for (NSInteger i = 0; i < 4; i++) {
        [path relativeLineToPoint:NSMakePoint(0.0, (47.0 * mult))];
        [path relativeMoveToPoint:NSMakePoint(2.0 * mult, -47.0 * mult)];
    }
    [path setLineWidth:0.5 * mult];
    [path stroke];
    path = [NSBezierPath bezierPath];
    [path moveToPoint:NSMakePoint(xOrigin + (3.0 * mult), yOrigin + (52.0 * mult))];
    [path relativeLineToPoint:NSMakePoint(-1.0 * mult, -8.0 * mult)];
    [path relativeLineToPoint:NSMakePoint(12.0 * mult, 0.0)];
    [path relativeLineToPoint:NSMakePoint(-1.0 * mult, 8.0 * mult)];
    [path moveToPoint:NSMakePoint(xOrigin + (1.0 * mult), yOrigin + (33.0 * mult))];
    [path relativeLineToPoint:NSMakePoint(2.0 * mult, 2.0 * mult)];
    [path relativeLineToPoint:NSMakePoint(10.0 * mult, 0.0)];
    [path relativeLineToPoint:NSMakePoint(2.0 * mult, -2.0 * mult)];
    
    [path moveToPoint:NSMakePoint(xOrigin + (3.0 * mult), yOrigin)];
    [path relativeLineToPoint:NSMakePoint(-1.0 * mult,  25.0 * mult)];
    [path relativeLineToPoint:NSMakePoint(12.0 * mult, 0.0)];
    [path relativeLineToPoint:NSMakePoint(-1.0 * mult, -25.0 * mult)];
    [path setLineWidth:1.5 * mult];
    [path stroke];
}
/*-------------------------------------*/
- (void)PSStringClef:(float)x1 :(float)y1 :(float)pSize
{
    float yPos = y1 - (pSize / 8.0);
    float xMid = x1 + (pSize / 6.0);
    NSRect aRect = NSMakeRect(xMid - pSize * .125, yPos - pSize * .1, pSize * .5, pSize * 1.2);
    
    [[NSColor whiteColor] set];
    NSBezierPath *path = [NSBezierPath bezierPathWithRect:aRect];
    [path closePath];
    [path fill];
    [[NSColor blackColor] set];
    path = [NSBezierPath bezierPathWithRect:aRect];
    [path closePath];
    [path stroke];
    NSFont *font = [NSFont fontWithName:@"Helvetica-Bold" size:pSize / 3.0];
    [self placeCharAt:(char *)"IV" : xMid : yPos : font];
    yPos += pSize / 4.0;
    [self placeCharAt:(char *)"III" : xMid : yPos : font];
    yPos += pSize / 4.0;
    [self placeCharAt:(char *)"II" : xMid + (pSize * .05) : yPos : font];
    yPos += pSize / 4.0;
    [self placeCharAt:(char *)"I" : xMid + (pSize * .12) : yPos : font];
}
/*-------------------------------------*/
- (void)PSTabClef:(float)x1 :(float)y1 :(float)pSize
{
    float yPos = y1 - (pSize / 8.0);
    float xMid = x1 + (pSize / 4.0);
    CGRect aRect = CGRectMake(xMid - pSize * .125, yPos - pSize * .02, pSize * .5,
                              pSize * 1.59);
    
    [[NSColor whiteColor] set];
    NSBezierPath *path = [NSBezierPath bezierPathWithRect:aRect];
    [path closePath];
    [path fill];
    [[NSColor blackColor] set];
    path = [NSBezierPath bezierPathWithRect:aRect];
    [path closePath];
    [path stroke];
    NSFont *font = [NSFont fontWithName:@"Helvetica-Bold" size:pSize / 2.5];
    yPos += pSize * .2;
    [self placeCharAt:(char *)"B" : xMid : yPos : font];
    yPos += pSize / 2.5;
     [self placeCharAt:(char *)"A" : xMid : yPos : font];
    yPos += pSize / 2.5;
     [self placeCharAt:(char *)"T" : xMid : yPos : font];
}
/*-------------------------------------*/
#define OFFSET_DOT 1.5
#define OFFSET_NO_DOT 1.25
#define OFFSET_EQUAL 1.0
#define EQUAL_Y -0.1
#define NOTE_Y 0.52
#define DOT_SHIFT_X 0.70
#define DOT_SHIFT_X_EXTRA 0.82
/*-------------------------------------*/
- (void)drawTempoTextNote:(float)xPos :(float)yPos :(int)tempoType :(int)baseSize
{
    CGGlyph buffer [4] = {0,0,0,0};
    CGGlyph dot[4] = {SCR_dot,0,0,0};
    [self setScriabin:baseSize * 1.5];
    [[NSColor blackColor] set];
    switch (tempoType) {
        case TEMPO_WDOT: buffer[0] = SCR_whole; break;
        case TEMPO_W: buffer[0] = SCR_whole; break;
        case TEMPO_HDOT: buffer[0] = SCR_hUp;break;
        case TEMPO_H: buffer[0] = SCR_hUp; break;
        case TEMPO_QDOT: buffer[0] = SCR_qUp; break;
        case TEMPO_Q: buffer[0] = SCR_qUp; break;
        case TEMPO_EDOT: buffer[0] = SCR_eUp; break;
        case TEMPO_E: buffer[0] = SCR_eUp; break;
        case TEMPO_SDOT: buffer[0] = SCR_sUp; break;
        case TEMPO_S: buffer[0] = SCR_sUp; break;
        case TEMPO_TDOT: buffer[0] = SCR_tUp; break;
        case TEMPO_T: buffer[0] = SCR_tUp; break;
        default:  buffer[0] = SCR_qUp; break;
    }
    if (tempoType % 2 == 0) {
        [self placeMusicCharAt:buffer :1 :xPos :yPos :baseSize * 1.5];
        if (tempoType == 0)  [self placeMusicCharAt:dot :1 :xPos + (DOT_SHIFT_X_EXTRA * baseSize) :yPos :baseSize * 1.5];
        else [self placeMusicCharAt:dot :1 :xPos + (DOT_SHIFT_X * baseSize) :yPos :baseSize * 1.5];
    }
    else [self placeMusicCharAt:buffer :1 :xPos :yPos :baseSize * 1.5];
    [self placeCharAt:"=" :(xPos + baseSize * OFFSET_EQUAL) :yPos + (baseSize * EQUAL_Y) :[NSFont fontWithName:@"Arial" size:baseSize]];
}
/*-------------------------------------*/
/*-------------------------------------*/
/*-------------------------------------*/
- (float)getDynamicHalfWidth:(int)rCode :(float)pSize
{
    switch (rCode) {
        case NULLIMAGE: return 0.0;
        case PIANO:
        case FORTE:
            return pSize * .30;
        case PP:
        case FF:
        case MP:
        case MF:
        case FZ:
        case FP:
        case SF:
            return pSize * .44;
         case FFF:
        case SFZ:
        case SFP:
        case FPP:
        case FFP:
            return pSize * .60;
        case PPP:
            return pSize * .63;
        case FFFF:
        case SFFZ:
        case SFFP:
        case FFFP:
        case FFPP:
            return pSize * .74;
        case FPPP:
        case PPPP:
            return pSize * .79;
        case FFPPP:
        case FFFPP:
            return pSize * .88;
        
    }
    return 0.0;
}
/*-------------------------------------*/
/*-------------------------------------*/
- (void)drawDynamic:(int)rCode :(float)x1 :(float)y1 :(float)pointSize
{
    [self setDynamicFont:pointSize];
    CGGlyph tempGlyph[2];
    int wFont = [self musicFont];
    switch(rCode) {
        case PPPP:
             if (wFont == SONATA_FONT || wFont == SCRIABIN_FONT || wFont == SONATASTD_FONT || wFont == OLDSCRIABIN_FONT) {
                [self placeMusicCharCodeAt:CG_PP :1 :x1-PPPP_SHIFTX :y1-PPPP_SHIFTY :pointSize];
                [self placeMusicCharCodeAt:CG_PP :1 : x1+PPPP_2SHIFTX :y1-PPPP_SHIFTY :pointSize];
            }
            else if (wFont == OPUS_FONT) [self placeOpusStringAt:"pppp" : x1-PPPP_SHIFTX :y1-PPPP_SHIFTY :pointSize];
            else if (wFont == INKPEN_FONT) [self placeInkpenStringAt:"pppp" : x1-PPPP_SHIFTX :y1-PPPP_SHIFTY :pointSize];
            else [self placeMusicCharCodeAt:CG_PPPP :1 : x1-PPPP_SHIFTX :y1-PPPP_SHIFTY :pointSize];
            break;
        case PPP:
            if (wFont == OPUS_FONT) [self placeOpusStringAt:"ppp" :x1-PPP_SHIFTX :y1-PPP_SHIFTY :pointSize];
            else if (wFont == INKPEN_FONT) [self placeInkpenStringAt:"ppp" :x1-PPP_SHIFTX :y1-PPP_SHIFTY :pointSize];
            else [self placeMusicCharCodeAt:CG_PPP :1 :x1-PPP_SHIFTX :y1-PPP_SHIFTY :pointSize];
            break;
        case PP:
            if (wFont == OPUS_FONT) [self placeOpusStringAt:"pp" :x1-PP_SHIFTX :y1-PP_SHIFTY :pointSize];
            else if (wFont == INKPEN_FONT) [self placeInkpenStringAt:"pp" :x1-PP_SHIFTX :y1-PP_SHIFTY :pointSize];
            else [self placeMusicCharCodeAt:CG_PP :1 :x1-PP_SHIFTX :y1-PP_SHIFTY :pointSize];
            break;
        case PIANO:
           if (wFont == OPUS_FONT) [self placeOpusStringAt:"p" :x1-P_SHIFTX :y1-P_SHIFTY :pointSize];
           else if (wFont == INKPEN_FONT ) [self placeInkpenStringAt:"p" :x1-P_SHIFTX :y1-P_SHIFTY :pointSize];
           else [self placeMusicCharCodeAt:CG_P :1 :x1-P_SHIFTX :y1-P_SHIFTY :pointSize];
           break;
        case FORTE:
             if (wFont == OPUS_FONT) [self placeOpusStringAt:"f" :x1-F_SHIFTX :y1-F_SHIFTY :pointSize];
            else if (wFont == INKPEN_FONT) [self placeInkpenStringAt:"f" :x1-F_SHIFTX :y1-F_SHIFTY :pointSize];
            else [self placeMusicCharCodeAt:CG_F :1 : x1-F_SHIFTX :y1-F_SHIFTY :pointSize];
            break;
        case FF:
            if (wFont == OPUS_FONT) [self placeOpusStringAt:"ff" :x1-FF_SHIFTX :y1-FF_SHIFTY :pointSize];
            else if (wFont == INKPEN_FONT) [self placeInkpenStringAt:"ff" :x1-FF_SHIFTX :y1-FF_SHIFTY :pointSize];
            else [self placeMusicCharCodeAt:CG_FF :1 : x1-FF_SHIFTX :y1-FF_SHIFTY :pointSize];
            break;
        case FFF:
            if (wFont == OPUS_FONT) [self placeOpusStringAt:"fff" :x1-FFF_SHIFTX :y1-FFF_SHIFTY :pointSize];
            else if (wFont == INKPEN_FONT) [self placeInkpenStringAt:"fff" :x1-FFF_SHIFTX :y1-FFF_SHIFTY :pointSize]; // draw 3
            else [self placeMusicCharCodeAt:CG_FFF :1 :x1-FFF_SHIFTX :y1-FFF_SHIFTY :pointSize];
            break;
        case FFFF:
            if (wFont == SONATA_FONT || wFont == SONATASTD_FONT) {
                    [self placeMusicCharCodeAt:CG_FF :1 : x1-FFFF_SHIFTX :y1-FFFF_SHIFTY :pointSize];
                    [self placeMusicCharCodeAt:CG_FF :1 : x1+FFFF_2SHIFTX :y1-FFFF_SHIFTY :pointSize];
            }
            else if (wFont == OPUS_FONT) [self placeOpusStringAt:"ffff" :x1-FFFF_SHIFTX :y1-FFFF_SHIFTY :pointSize];
            else if (wFont == INKPEN_FONT) [self placeInkpenStringAt:"ffff" :x1-FFFF_SHIFTX :y1-FFFF_SHIFTY :pointSize];
            else [self placeMusicCharCodeAt:CG_FFFF :1 : x1-FFFF_SHIFTX :y1-FFFF_SHIFTY :pointSize];
            break;
        case MF:
            if (wFont == OPUS_FONT) [self placeOpusStringAt:"mf" : x1-MF_SHIFTX :y1-MF_SHIFTY :pointSize];
            else if (wFont == INKPEN_FONT) [self placeInkpenStringAt:"mf" : x1-MF_SHIFTX :y1-MF_SHIFTY :pointSize];
            else [self placeMusicCharCodeAt:CG_MF :1 :x1-MF_SHIFTX :y1-MF_SHIFTY :pointSize];
            break;
        case MP:
            if (wFont == OPUS_FONT) [self placeOpusStringAt:"mp" : x1-MP_SHIFTX :y1-MP_SHIFTY :pointSize];
            else if (wFont == INKPEN_FONT) [self placeInkpenStringAt:"mp" : x1-MP_SHIFTX :y1-MP_SHIFTY :pointSize];
            else [self placeMusicCharCodeAt:CG_MP :1 : x1-MP_SHIFTX :y1-MP_SHIFTY :pointSize];
            break;
        case FP:
            if (wFont == OPUS_FONT) [self placeOpusStringAt:"fp" :x1-FP_SHIFTX :y1-FP_SHIFTY :pointSize];
            else if (wFont == INKPEN_FONT) [self placeInkpenStringAt:"fp" :x1-FP_SHIFTX :y1-FP_SHIFTY :pointSize];
            else {
                [self placeMusicCharCodeAt:CG_F :1 : x1-FP_SHIFTX :y1-FP_SHIFTY :pointSize];
                [self placeMusicCharCodeAt:CG_P :1 : x1-(pointSize / 12.0) :y1-FP_SHIFTY :pointSize];
            }
            break;
        case FFP:
            if (wFont == OPUS_FONT) [self placeOpusStringAt:"ffp" :x1-FP_SHIFTX :y1-FP_SHIFTY :pointSize];
            else if (wFont == INKPEN_FONT) [self placeInkpenStringAt:"ffp" :x1-FP_SHIFTX :y1-FP_SHIFTY :pointSize];
            else {
                [self placeMusicCharCodeAt:CG_FF :1 :x1-FFF_SHIFTX :y1-FP_SHIFTY :pointSize];
                [self placeMusicCharCodeAt:CG_P :1 :x1 + (pointSize / 24.0) :y1-FP_SHIFTY :pointSize];
            }
            break;
        case FFFP:
            if (wFont == OPUS_FONT) [self placeOpusStringAt:"fffp" :x1-FP_SHIFTX :y1-FP_SHIFTY :pointSize];
            else if (wFont == INKPEN_FONT) [self placeInkpenStringAt:"fffp" :x1-FP_SHIFTX :y1-FP_SHIFTY :pointSize];
            else {
                [self placeMusicCharCodeAt:CG_FFF :1 :x1-FFFF_SHIFTX :y1-FP_SHIFTY :pointSize];
                [self placeMusicCharCodeAt:CG_P :1 :x1 + (pointSize / 6.0) :y1-FP_SHIFTY :pointSize];
            }
            break;
        case FPP:
            if (wFont == OPUS_FONT) [self placeOpusStringAt:"fpp" :x1-FP_SHIFTX :y1-FP_SHIFTY :pointSize];
            else if (wFont == INKPEN_FONT) [self placeInkpenStringAt:"fpp" :x1-FP_SHIFTX :y1-FP_SHIFTY :pointSize];
            else {
                [self placeMusicCharCodeAt:CG_F :1 : x1-PP_SHIFTX :y1-FP_SHIFTY :pointSize];
                if (wFont == VIENNA_FONT) x1 -= (pointSize * .1);
                [self placeMusicCharCodeAt:CG_PP :1 : x1-(pointSize/8.0) :y1-FP_SHIFTY :pointSize];
                if (wFont == VIENNA_FONT) x1 += (pointSize * .1);
            }
            break;
        case FFPP:
            if (wFont == OPUS_FONT) [self placeOpusStringAt:"ffpp" :x1-PPP_SHIFTX :y1-FP_SHIFTY :pointSize];
            if (wFont == INKPEN_FONT) [self placeInkpenStringAt:"ffpp" :x1-PPP_SHIFTX :y1-FP_SHIFTY :pointSize];
            else {
                [self placeMusicCharCodeAt:CG_FF :1 :x1-PPP_SHIFTX :y1-FP_SHIFTY :pointSize];
                if (wFont == VIENNA_FONT) x1 -= (pointSize * .1);
                [self placeMusicCharCodeAt:CG_PP :1 :x1 -  (pointSize / 24.0) :y1-FP_SHIFTY :pointSize];
                if (wFont == VIENNA_FONT) x1 += (pointSize * .1);
            }
            break;
        case FFFPP:
             if (wFont == OPUS_FONT) [self placeOpusStringAt:"fffpp" :x1-FFFF_SHIFTX :y1-FP_SHIFTY :pointSize];
            else if (wFont == INKPEN_FONT) [self placeInkpenStringAt:"fffpp" :x1-FFFF_SHIFTX :y1-FP_SHIFTY :pointSize];
            else {
                [self placeMusicCharCodeAt:CG_FFF :1 :x1-FFFF_SHIFTX :y1-FP_SHIFTY :pointSize];
                if (wFont == VIENNA_FONT) x1 -= (pointSize * .1);
                [self placeMusicCharCodeAt:CG_PP :1 :x1 + (pointSize / 6.0) :y1-FP_SHIFTY :pointSize];
                if (wFont == VIENNA_FONT) x1 += (pointSize * .1);
            }
            break;
        case FPPP:
            if (wFont == OPUS_FONT) [self placeOpusStringAt:"fppp" :x1-FFFF_SHIFTX :y1-FP_SHIFTY :pointSize];
            else if (wFont == INKPEN_FONT) [self placeInkpenStringAt:"fppp" :x1-FFFF_SHIFTX :y1-FP_SHIFTY :pointSize];
            else {
                [self placeMusicCharCodeAt:CG_F :1 :x1-PPP_SHIFTX :y1-FP_SHIFTY :pointSize];
                x1 += (wFont == VIENNA_FONT ? (pointSize * .23) :  (pointSize *.33));
                [self placeMusicCharCodeAt:CG_PPP :1 :x1-PPP_SHIFTX :y1-PPP_SHIFTY :pointSize];
                x1 -= (wFont == VIENNA_FONT ? (pointSize * .23) :  (pointSize *.33));
            }
            break;
        case FFPPP:
            if (wFont == OPUS_FONT) [self placeOpusStringAt:"ffppp" :x1-PPPP_SHIFTX :y1-FP_SHIFTY :pointSize];
            else if (wFont == INKPEN_FONT) [self placeInkpenStringAt:"ffppp" :x1-PPPP_SHIFTX :y1-FP_SHIFTY :pointSize];
            else {
                [self placeMusicCharCodeAt:CG_FF :1 :x1-PPPP_SHIFTX :y1-FP_SHIFTY :pointSize];
                x1 += (wFont == VIENNA_FONT ? (pointSize * .3) :  (pointSize *.4));
                [self placeMusicCharCodeAt:CG_PPP :1 :x1-PPP_SHIFTX :y1-PPP_SHIFTY :pointSize];
                x1 -= (wFont == VIENNA_FONT ? (pointSize * .3) :  (pointSize *.4));
            }
            break;
        case FFFPPP:
            if (wFont == OPUS_FONT) [self placeOpusStringAt:"fffppp" :x1-PPPP_SHIFTX :y1-FP_SHIFTY :pointSize];
            else if (wFont == INKPEN_FONT) [self placeInkpenStringAt:"fffppp" :x1-PPPP_SHIFTX :y1-FP_SHIFTY :pointSize];
            else {
                [self placeMusicCharCodeAt:CG_FFF :1 :x1-PPPP_SHIFTX :y1-FP_SHIFTY :pointSize];
                x1 += (wFont == VIENNA_FONT ? (pointSize * .52) :  (pointSize *.62));
                [self placeMusicCharCodeAt:CG_PPP :1 :x1-PPP_SHIFTX :y1-PPP_SHIFTY :pointSize];
                x1 -= (wFont == VIENNA_FONT ? (pointSize * .52) :  (pointSize *.62));
            }
            break;
        case SF:
            if (wFont == OPUS_FONT) [self placeOpusStringAt:"sf" :x1-SF_SHIFTX :y1-SF_SHIFTY :pointSize];
            else if (wFont == INKPEN_FONT) [self placeInkpenStringAt:"sf" :x1-SF_SHIFTX :y1-SF_SHIFTY :pointSize];
            else  [self placeMusicCharCodeAt:CG_SF :1 :x1-SF_SHIFTX :y1-SF_SHIFTY :pointSize];
            break;
        case SFZ:
            if (wFont == OPUS_FONT) [self placeOpusStringAt:"sfz" :x1-SFZ_SHIFTX :y1-FP_SHIFTY :pointSize];
            else if (wFont == INKPEN_FONT) [self placeInkpenStringAt:"sfz" :x1-SFZ_SHIFTX :y1-FP_SHIFTY :pointSize];
            else {
                [self placeMusicCharCodeAt:CG_SF :1 : x1-SFZ_SHIFTX :y1-SFZ_SHIFTY :pointSize];
                [self placeMusicCharCodeAt:CG_Z :1 : x1 + (pointSize / 24.0) :y1-SFZ_SHIFTY :pointSize];
            }
            break;
        case SFP:
            if (wFont == OPUS_FONT) [self placeOpusStringAt:"sfp" :x1-SFZ_SHIFTX :y1-FP_SHIFTY :pointSize];
            else if (wFont == INKPEN_FONT) [self placeInkpenStringAt:"sfp" :x1-SFZ_SHIFTX :y1-FP_SHIFTY :pointSize];
            else {
                [self placeMusicCharCodeAt:CG_SF :1 :x1-SFZ_SHIFTX :y1-SFZ_SHIFTY :pointSize];
                [self placeMusicCharCodeAt:CG_P :1 :x1 + (pointSize / 24.0) :y1-SFZ_SHIFTY :pointSize];
            }
            break;
        case SFFZ:
            if (wFont == OPUS_FONT) [self placeOpusStringAt:"sffz" :x1-SFFZ_SHIFTX :y1-SFFZ_SHIFTY :pointSize];
            else if (wFont == INKPEN_FONT) [self placeInkpenStringAt:"sffz" :x1-SFFZ_SHIFTX :y1-SFFZ_SHIFTY :pointSize];
            else  if (wFont == MAESTRO_FONT || wFont == MAESTROWIDE_FONT) {
                tempGlyph[0] = MAES_sffz;
                tempGlyph[1]= 0;
                [self placeScriabinCharAt:tempGlyph :1 :x1-SFFZ_SHIFTX  :y1-SFFZ_SHIFTY :pointSize];
            }
            else {
                [self placeMusicCharCodeAt:CG_SF :1 :x1-SFFZ_SHIFTX :y1-SFFZ_SHIFTY :pointSize];
                [self placeMusicCharCodeAt:CG_FZ :1 :x1-(pointSize/8.0) :y1-SFFZ_SHIFTY :pointSize];
            }
            break;
        case SFFP:
            if (wFont == OPUS_FONT) [self placeOpusStringAt:"sffp" :x1-SFFZ_SHIFTX :y1-SFFZ_SHIFTY :pointSize];
            else if (wFont == INKPEN_FONT) [self placeInkpenStringAt:"sffp" :x1-SFFZ_SHIFTX :y1-SFFZ_SHIFTY :pointSize];
            else  if (wFont == MAESTRO_FONT || wFont == MAESTROWIDE_FONT) {
                tempGlyph[0] = MAES_sffz;
                tempGlyph[1]= 0;
                [self placeScriabinCharAt:tempGlyph :1 :x1-SFFZ_SHIFTX :y1-SFFZ_SHIFTY :pointSize];
            }
            else {
                [self placeMusicCharCodeAt:CG_SF :1 :x1-SFFZ_SHIFTX :y1-SFFZ_SHIFTY :pointSize];
                if (wFont == VIENNA_FONT) x1 += (pointSize * .1);
                [self placeMusicCharCodeAt:CG_FZ :1 :x1-(pointSize/8.0) :y1-SFFZ_SHIFTY :pointSize];
                if (wFont == VIENNA_FONT) x1 -= (pointSize * .1);
            }
            break;
        case FZ:
            if (wFont == OPUS_FONT) [self placeOpusStringAt:"fz" :x1-FZ_SHIFTX :y1-FZ_SHIFTY :pointSize];
            else if (wFont == INKPEN_FONT) [self placeInkpenStringAt:"fz" :x1-FZ_SHIFTX :y1-FZ_SHIFTY :pointSize];
            else  [self placeMusicCharCodeAt:CG_FZ :1 :x1-FZ_SHIFTX :y1-FZ_SHIFTY :pointSize];
        default:
            break;
    }
}
/*-------------------------------------*/
/*-------------------------------------*/
- (void)PSSetSmallDotted:(float)pSize
{
    CGFloat fPat[2] = {pSize / 12.0, pSize / 12.0};
    CGContextRef ctx = [[NSGraphicsContext currentContext] CGContext];
    CGContextSetLineDash(ctx, 1.0, fPat, 2);
}
/*-------------------------------------*/
/*-------------------------------------*/
/*-------------------------------------*/
- (void)PSDrawCrescDecresc:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize with:(nonnull int[])rCodes
{
    float lThick = [PREFS crescLineThickness];
    NSBezierPath *path = [NSBezierPath bezierPath];
    float midX1 = ((x1+x2) / 2.0);
    float midX2 = ((x1+x2) / 2.0);
    int dyn1 = NULLIMAGE;
    int dyn2 = NULLIMAGE;
    int dyn3 = NULLIMAGE;

    if (isADynamic(rCodes[0])) {
        dyn1 = rCodes[0];
        if (rCodes[1] == CRESC || rCodes[1] == DECRESC) {
            if (isADynamic(rCodes[2])) {
                dyn2 = rCodes[2];
                if (rCodes[3] == CRESC || rCodes[3] == DECRESC) {
                    if (isADynamic(rCodes[4])) {
                        dyn3 = rCodes[4];
                    }
                }
            }
            else if (rCodes[2] == CRESC || rCodes[2] == DECRESC) {
                if (isADynamic(rCodes[3])) {
                    dyn3 = rCodes[3];
                }
            }
        }
    }
    else if (rCodes[0] == CRESC || rCodes[0] == DECRESC) {
        if (isADynamic(rCodes[1])) {
            dyn2 = rCodes[1];
            if (rCodes[2] == CRESC || rCodes[2] == DECRESC) {
                if (isADynamic(rCodes[3])) {
                    dyn3 = rCodes[3];
                }
            }
        }
        else if (rCodes[1] == CRESC || rCodes[1] == DECRESC) {
            if (isADynamic(rCodes[2])) {
                dyn3 = rCodes[2];
            }
        }
    }
    if (dyn1 != NULLIMAGE) [self drawDynamic:dyn1 :x1 :y1 :pSize];
    if (dyn2 != NULLIMAGE) [self drawDynamic:dyn2 :midX1 :y1 :pSize];
    if (dyn3 != NULLIMAGE) [self drawDynamic:dyn3 :x2 :y1 :pSize];

    x1 += [self getDynamicHalfWidth:dyn1 :pSize];
    x2 -= [self getDynamicHalfWidth:dyn3 :pSize];
    midX1 -= [self getDynamicHalfWidth:dyn2 :pSize];
    midX2 += [self getDynamicHalfWidth:dyn2 :pSize];
    if (midX1 == midX2) {
        midX1 -= pSize * .12;
        midX2 += pSize * .12;
    }
    [path moveToPoint:CGPointMake(midX1, y2)];
    [path lineToPoint:CGPointMake(x1,y1)];
    [path lineToPoint:CGPointMake(midX1, y1-(y2-y1))];
    [path moveToPoint:CGPointMake(midX2, y2)];
    [path lineToPoint:CGPointMake(x2,y1)];
    [path lineToPoint:CGPointMake(midX2, y1-(y2-y1))];
    [path setLineWidth:pSize / lThick];
    [path stroke];
}
/*-------------------------------------*/
/*-------------------------------------*/
- (void)parseCresc:(float)x1 :(float)x2 :(float)pSize :(float *)x1Pos :(float *)x2Pos :(int *)dyn1 :(int *)dyn2 :(nonnull int[])rCodes
{
    if (isADynamic(rCodes[0])) {
        *dyn1 = rCodes[0];
        if (isADynamic(rCodes[2])) *dyn2 = rCodes[2];
    }
    else if (isADynamic(rCodes[1])) *dyn2 = rCodes[1];
    *x1Pos = x1 + [self getDynamicHalfWidth:*dyn1 :pSize];
    *x2Pos = x2 - [self getDynamicHalfWidth:*dyn2 :pSize];

}
/*-------------------------------------*/
/*-------------------------------------*/
- (void)parseDecresc:(float)x1 :(float)x2 :(float)pSize :(float *)x1Pos :(float *)x2Pos :(int *)dyn1 :(int *)dyn2 :(nonnull int[])rCodes
{
    if (isADynamic(rCodes[0])) {
        *dyn1 = rCodes[0];
        if (isADynamic(rCodes[2])) *dyn2 = rCodes[2];
    }
    else if (isADynamic(rCodes[1])) *dyn2 = rCodes[1];
    *x2Pos = x2 + [self getDynamicHalfWidth:*dyn1 :pSize];
    *x1Pos = x1 - [self getDynamicHalfWidth:*dyn2 :pSize];
}
/*-------------------------------------*/
/*-------------------------------------*/
- (void)parseCrescDecresc:(float)x1 :(float)x2 :(float)pSize :(float *)x1Pos :(float *)x2Pos :(float *)midX1 :(float *)midX2 :(int *)dyn1 :(int *)dyn2 :(int *)dyn3 :(nonnull int[])rCodes
{
    *midX1 = ((x1+x2) / 2.0);
    *midX2 = *midX1;
    if (isADynamic(rCodes[0])) {
        *dyn1 = rCodes[0];
        if (rCodes[1] == CRESC || rCodes[1] == DECRESC) {
            if (isADynamic(rCodes[2])) {
                *dyn2 = rCodes[2];
                if (rCodes[3] == CRESC || rCodes[3] == DECRESC) {
                    if (isADynamic(rCodes[4])) {
                        *dyn3 = rCodes[4];
                    }
                }
            }
            else if (rCodes[2] == CRESC || rCodes[2] == DECRESC) {
                if (isADynamic(rCodes[3])) {
                    *dyn3 = rCodes[3];
                }
            }
        }
    }
    else if (rCodes[0] == CRESC || rCodes[0] == DECRESC) {
        if (isADynamic(rCodes[1])) {
            *dyn2 = rCodes[1];
            if (rCodes[2] == CRESC || rCodes[2] == DECRESC) {
                if (isADynamic(rCodes[3])) {
                    *dyn3 = rCodes[3];
                }
            }
        }
        else if (rCodes[1] == CRESC || rCodes[1] == DECRESC) {
            if (isADynamic(rCodes[2])) {
                *dyn3 = rCodes[2];
            }
        }
    }
    *x1Pos = x1 + [self getDynamicHalfWidth:*dyn1 :pSize];
    *x2Pos = x2 - [self getDynamicHalfWidth:*dyn3 :pSize];
    *midX1 -= [self getDynamicHalfWidth:*dyn2 :pSize];
    *midX2 += [self getDynamicHalfWidth:*dyn2 :pSize];
    if (*midX1 == *midX2) {
        *midX1 -= pSize * .12;
        *midX2 += pSize * .12;
    }
}
/*-------------------------------------*/
/*-------------------------------------*/
- (void)PSDrawCresc:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize with:(nonnull int[])rCodes
{
    float lThick = [PREFS crescLineThickness];
    int dyn1 = NULLIMAGE;
    int dyn2 = NULLIMAGE;
    if (isADynamic(rCodes[0])) {
        dyn1 = rCodes[0];
        if (isADynamic(rCodes[2])) dyn2 = rCodes[2];
    }
    else if (isADynamic(rCodes[1])) dyn2 = rCodes[1];
    if (dyn1 != NULLIMAGE) [self drawDynamic:dyn1 :x1 :y1 :pSize];
    if (dyn2 != NULLIMAGE) [self drawDynamic:dyn2 :x2 :y1 :pSize];
    float x1Pos = x1 + [self getDynamicHalfWidth:dyn1 :pSize];
    float x2Pos = x2 - [self getDynamicHalfWidth:dyn2 :pSize];
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:CGPointMake(x2Pos, y2)];
    [path lineToPoint:CGPointMake(x1Pos,y1)];
    [path lineToPoint:CGPointMake(x2Pos, y1-(y2-y1))];
    [path setLineWidth:pSize / lThick];
    [path stroke];
}
/*-------------------------------------*/
- (void)PSDrawDecresc:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)pSize with:(nonnull int[])rCodes
{
    float lThick = [PREFS crescLineThickness];
    int dyn1 = NULLIMAGE;
    int dyn2 = NULLIMAGE;
    if (isADynamic(rCodes[0])) {
        dyn1 = rCodes[0];
        if (isADynamic(rCodes[2])) dyn2 = rCodes[2];
    }
    else if (isADynamic(rCodes[1])) dyn2 = rCodes[1];
    if (dyn1 != NULLIMAGE) [self drawDynamic:dyn1 :x1 :y1 :pSize];
    if (dyn2 != NULLIMAGE) [self drawDynamic:dyn2 :x2 :y1 :pSize];
    NSBezierPath *path = [NSBezierPath bezierPath];
    float x1Pos = x1 + [self getDynamicHalfWidth:dyn1 :pSize];
    float x2Pos = x2 - [self getDynamicHalfWidth:dyn2 :pSize];
    [path moveToPoint:CGPointMake(x1Pos, y2)];
    [path lineToPoint:CGPointMake(x2Pos,y1)];
    [path lineToPoint:CGPointMake(x1Pos, y1-(y2-y1))];
    [path setLineWidth:pSize / lThick];
    [path stroke];
}

- (void)drawX:(NSRect)bounds :(float)lWidth
{
    [[NSColor blackColor] set];
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:CGPointMake(NSMaxX(bounds), NSMaxY(bounds))];
    [path lineToPoint:CGPointMake(NSMinX(bounds), NSMinY(bounds))];
    [path moveToPoint:CGPointMake(NSMinX(bounds), NSMaxY(bounds))];
    [path lineToPoint:CGPointMake(NSMaxX(bounds), NSMinY(bounds))];
    [path setLineWidth:lWidth];
    [path stroke];
}
/*-------------------------------------*/
/*-------------------------------------*/

/*-------------------------------------*/
/*-------------------------------------*/
- (void)dealloc
{
    NSLog(@"Drawer dealloc");
}
/*-------------------------------------*/
/*-------------------------------------*/




@end
