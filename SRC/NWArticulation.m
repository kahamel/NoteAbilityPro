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

#import <stdio.h>
#import "NWAll.h"
#import "fontEnums.h"

extern char guidoString[];
/*******************************/
/*******************************/
/*******************************/
#define ACCENT_SET_VELOCITY 110
#define HAT_SET_VELOCITY 120
#define SPIKE_SET_VELOCITY 120

#define ACCENT_VELOCITY 35
#define ACCENT_DUR 0.75
#define STACCATO_DUR 0.5
#define TENUTO_DUR 1.125
#define HAT_VELOCITY 45
#define SPIKE_VELOCITY 45
#define TENUTODOT_DUR 0.75
#define ACCENTDOT_DUR 0.75
#define ACCENTTENUTO_DUR 1.125
#define LV_DUR 1.25
#define LV_WIDTH (pointSize * .6)
#define LV_HALFWIDTH (pointSize * .3)
#define LV_HEIGHT (pointSize * .18)

/*******************************/

//static CGGlyph tempGlyph[7] = {0,0,0,0,0,0,0};
//#define MAES_dotTenuto 29
//#define MAES_dotAcc 175
//#define MAES_tenDot 200
//#define MAES_accentDot 201
//enum {MAES_tenAcc=102,MAES_accTen};
#define MAES_BELOW (pointSize * -.1)

/*******************************/

@implementation NWArticulation : NWImage

/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
        numCP = 1;
        xOffset = 0.0;		/* USED AS YOFFSET */
    }
    return self;
}
/*******************************/  /* use x1 and y1 for locations */
- (void)drawImage
{
	if (noteAssoc != nil) {
		[DRAWER setMusicFont:[(NWNote *)noteAssoc pointSize]];
		switch(routineCode) {
			case ART_ACCENT: [self drawAccent]; break;
			case ART_DOT: [self drawDot]; break;
			case ART_TENUTO: [self drawTenuto]; break;
			case ART_HAT: [self drawHat]; break;
			case ART_SPIKE: [self drawSpike]; break;
			case ART_TENUTODOT: [self drawTenutoDot]; break;
			case ART_ACCENTDOT: [self drawAccentDot]; break;
			case ART_ACCENTTENUTO: [self drawAccentTenuto]; break;
			case ART_HNCLOSED: [self drawHnClosed]; break;
			case ART_HNOPEN: [self drawHnOpen]; break;
			case ART_LV: [self drawLVOnly]; break;
			case ART_ACCLV: [self drawAccentLV]; break;
			case ART_TENLV: [self drawTenutoLV]; break;
			case ART_HATLV: [self drawHatLV]; break;
		}
		[self drawCP];
	}
}
/*******************************/
- (BOOL)slurInside
{
	switch(routineCode) {
		case ART_DOT: 
		case ART_TENUTO: 
		case ART_TENUTODOT: return NO;
	}
	return YES;
}
/*******************************/
/*******************************/
- (void)setArticEffect:theNote
{
    [(NWNote *)theNote setRelDuration:[CONTROLLER getRelDurOfArtic:routineCode]];
    [(NWNote *)theNote setNoteVelocity:[CONTROLLER getVelocityOfArtic:routineCode]];
/*
    switch (routineCode) {
        case ART_ACCENT: 
//		[theNote addVelocity:ACCENT_VELOCITY];
            [theNote setNoteVelocity:ACCENT_SET_VELOCITY];
            [theNote setRelDuration:ACCENT_DUR]; break;
        case ART_DOT: [theNote setRelDuration:STACCATO_DUR]; break;
        case ART_TENUTO: [theNote setRelDuration:TENUTO_DUR]; break;
        case ART_HAT: 
//		[theNote addVelocity:HAT_VELOCITY];
            [theNote setNoteVelocity:HAT_SET_VELOCITY];
            [theNote setRelDuration:ACCENT_DUR]; break;
        case ART_SPIKE: 
            [theNote setNoteVelocity:SPIKE_SET_VELOCITY];
            [theNote setRelDuration:ACCENT_DUR]; break;
        case ART_TENUTODOT: [theNote setRelDuration:TENUTODOT_DUR]; break;
        case ART_ACCENTDOT: 
            [theNote setRelDuration:ACCENTDOT_DUR];
//            [theNote addVelocity:ACCENT_VELOCITY]; 
            [theNote setNoteVelocity:ACCENT_SET_VELOCITY]; 
            break;
        case ART_ACCENTTENUTO: 
            [theNote setRelDuration:ACCENTTENUTO_DUR];
//            [theNote addVelocity:ACCENT_VELOCITY]; 
            [theNote setNoteVelocity:ACCENT_SET_VELOCITY]; 
			break;
        case ART_LV:
           [theNote setRelDuration:LV_DUR]; break;
        case ART_ACCLV:
//            [theNote addVelocity:ACCENT_VELOCITY];
            [theNote setNoteVelocity:ACCENT_SET_VELOCITY]; 
            [theNote setRelDuration:LV_DUR]; break;
        case ART_TENLV:
            [theNote setRelDuration:LV_DUR]; break;
        case ART_HATLV:
            [theNote setNoteVelocity:HAT_SET_VELOCITY]; 
//            [theNote addVelocity:HAT_VELOCITY];
            [theNote setRelDuration:LV_DUR]; break;
    }
*/
}
/*******************************/
- (void)drawLVDown
{
    float x1Pos, y1Pos, x2Pos, x3Pos, y2Pos, y3Pos;
    float pSize = [(NWNote *)noteAssoc pointSize];
    x1Pos = x1 + (pSize * .25);
    y1Pos = y1 - (pSize * .1) + xOffset;
    y3Pos = y1Pos;
    x3Pos = x1Pos + LV_WIDTH;
    x2Pos = x1Pos + LV_HALFWIDTH;
    y2Pos = y1Pos - LV_HEIGHT;
    [DRAWER PSSlur:x1Pos :y1Pos :x2Pos :y2Pos :x3Pos :y3Pos :pSize :pSize * [NSApp slurThickness]];
}
/*******************************/
- (void)drawLVUp
{
    float x1Pos, y1Pos, x2Pos, x3Pos, y2Pos, y3Pos;
    float pSize = [(NWNote *)noteAssoc pointSize];
    x1Pos = x1 + (pSize * .25);
    y1Pos = y1 + (pSize * .15) + xOffset;
    y3Pos = y1Pos;
    x3Pos = x1Pos + LV_WIDTH;
    x2Pos = x1Pos + LV_HALFWIDTH;
    y2Pos = y1Pos + LV_HEIGHT;
    [DRAWER PSSlur:x1Pos :y1Pos :x2Pos :y2Pos :x3Pos :y3Pos :pSize :pSize *[NSApp slurThickness]];
}

/*******************************/
- (void)drawLVOnly
{
    x1 = [(NWNote *)noteAssoc x1] + ACC_XOFF;
    y1 = [self calcY1];
    y1 += ACC_YOFF;
    [self drawLV];
}
/*******************************/
- (void) drawLV
{
    if ([self isAbove]) [self drawLVUp];
    else [self drawLVDown];
}
/*******************************/
- (void) drawAccentLV
{
    [self drawAccent];
    x1 = [noteAssoc x1] + ACC_XOFF;
    y1 = [self calcY1];
    [self drawLV];
}
/*******************************/
- (void) drawTenutoLV
{
    [self drawTenuto];
	x1 = [noteAssoc x1] + ACC_XOFF;
    y1 = [self calcY1];
   [self drawLV];
}
/*******************************/
- (void) drawHatLV
{
    [self drawHat];
    x1 = [noteAssoc x1] + ACC_XOFF;
    y1 = [self calcY1];
    [self drawLV];
}
/*******************************/
- (void)drawAccent
{
    x1 = [noteAssoc x1] + ACC_XOFF;
    y1 = [self calcY1];
    y1 += ACC_YOFF;
    [DRAWER placeMusicCharCodeAt:CG_ACCENT :1 :x1 :y1 + xOffset :[(NWNote *)noteAssoc pointSize]];
}
/*******************************/
- (void)drawSpike
{
    x1 = [noteAssoc x1];
    y1 = [self calcY1];
    if ([self isAbove]) [DRAWER PSspikeAbove:x1 :y1 + xOffset :[(NWNote *)noteAssoc pointSize]];
    else [DRAWER PSspikeBelow:x1 :y1 + xOffset :[(NWNote *)noteAssoc pointSize]];
}
/*******************************/
- (void)drawDot
{
    x1 = [noteAssoc x1] + DOT_XOFF;
    y1 = [self calcY1];
    y1 += DOT_YOFF;
    [DRAWER placeMusicCharCodeAt:CG_DOT :1 :x1 :y1 + xOffset :[(NWNote *)noteAssoc pointSize]];
}
/*******************************/
- (void)drawTenuto
{
    x1 = [noteAssoc x1] + TENUTO_XOFF;
    y1 = [self calcY1];
    if ([self isAbove]) {
        y1 += TENUTO_YOFF;
        [DRAWER placeMusicCharCodeAt:CG_TENUTO :1 :x1 :y1 + xOffset :[(NWNote *)noteAssoc pointSize]];
     }
    else {
        y1 += TENUTO_YOFF2;
        [DRAWER placeMusicCharCodeAt:CG_TENUTO :1 :x1 :y1 + xOffset :[(NWNote *)noteAssoc pointSize]];
        y1 -= TENUTO_YOFF2;  // remove the offset for the lv;
    }
}
/*******************************/
- (void)drawHat
{
    x1 = [noteAssoc x1] + HAT_XOFF;
    y1 = [self calcY1];
    if ([self isAbove]) {
        y1 += HAT_YOFF;
        [DRAWER placeMusicCharCodeAt:CG_HATA :1 :x1 :y1 + xOffset :[(NWNote *)noteAssoc pointSize]];
    }
    else {
        y1 += HAT_YOFF2;
        [DRAWER placeMusicCharCodeAt:CG_HATB :1 :x1 :y1 + xOffset :[(NWNote *)noteAssoc pointSize]];
    }
}
/*******************************/
- (void)drawTenutoDot
{
    if ([self isAbove]) {
          if ( [DRAWER musicFont] == MAESTRO_FONT ||  [DRAWER musicFont] == MAESTROWIDE_FONT ||  [DRAWER musicFont] == PETRUCCI_FONT ||  [DRAWER musicFont] == ENGRAVER_FONT
              ) {
            x1 = [noteAssoc x1] + ACC_XOFF;
            y1 = [self calcY1] + ACC_YOFF;
            [DRAWER placeMusicCharCodeAt:CG_TENUTODOT :1 :x1 :y1 + xOffset :[(NWNote *)noteAssoc pointSize]];

        }
        else {
            x1 = [noteAssoc x1] + DOT_XOFF;
            y1 = [self calcY1] + DOT_ABOVE;
             [DRAWER placeMusicCharCodeAt:CG_DOT :1 :x1 :y1 + xOffset :[(NWNote *)noteAssoc pointSize]];
            [DRAWER placeMusicCharCodeAt:CG_TENUTO :1 :x1 - DOT_XOFF + TENUTOD_XOFF :y1 + xOffset - DOT_ABOVE +
                         TENUTOD_YOFF :[(NWNote *)noteAssoc pointSize]];
        }
    }
    else {
         if ( [DRAWER musicFont] == MAESTRO_FONT ||  [DRAWER musicFont] == MAESTROWIDE_FONT ||  [DRAWER musicFont] == PETRUCCI_FONT ||  [DRAWER musicFont] == ENGRAVER_FONT ||  [DRAWER musicFont] == BROADWAY_FONT ) {
            x1 = [noteAssoc x1] + ACC_XOFF;
            y1 = [self calcY1] + ACC_YOFF;
            [DRAWER placeMusicCharCodeAt:CG_DOTTENUTO :1 :x1 :y1 + xOffset :[(NWNote *)noteAssoc pointSize]];
        }
        else {
            x1 = [noteAssoc x1] + DOT_XOFF;
            y1 = [self calcY1] + DOT_BELOW;
            [DRAWER placeMusicCharCodeAt:CG_DOT :1 :x1 :y1 + xOffset :[(NWNote *)noteAssoc pointSize]];
            [DRAWER placeMusicCharCodeAt:CG_TENUTO :1 :x1 - DOT_XOFF + TENUTOD_XOFF :y1 + xOffset - DOT_BELOW +
                    TENUTOD_YOFF2 :[(NWNote *)noteAssoc pointSize]];
        }
    }
}
/*******************************/
- (void)drawAccentDot
{
    if ([self isAbove]) {
         if ( [DRAWER musicFont] == MAESTRO_FONT ||  [DRAWER musicFont] == MAESTROWIDE_FONT ||  [DRAWER musicFont] == PETRUCCI_FONT  ||  [DRAWER musicFont] == ENGRAVER_FONT ||  [DRAWER musicFont] == BROADWAY_FONT ) {
             x1 = [noteAssoc x1] + ACC_XOFF;
             y1 = [self calcY1] + ACC_YOFF;
             [DRAWER placeMusicCharCodeAt:CG_ACCENTDOT :1 :x1 :y1 + xOffset :[(NWNote *)noteAssoc pointSize]];

         }
         else {
             x1 = [noteAssoc x1] + DOT_XOFF;
             y1 = [self calcY1] + DOT_YOFF;
             [DRAWER placeMusicCharCodeAt:CG_DOT :1 :x1 :y1 + xOffset :[(NWNote *)noteAssoc pointSize]];
             [DRAWER placeMusicCharCodeAt:CG_ACCENT :1 :x1 - DOT_XOFF + ACCENTD_XOFF :y1 + xOffset - DOT_YOFF +
                 ACCENTD_YOFF :[(NWNote *)noteAssoc pointSize]];
         }
     }
     else {
         if ( [DRAWER musicFont] == MAESTRO_FONT ||  [DRAWER musicFont] == MAESTROWIDE_FONT ||  [DRAWER musicFont] == PETRUCCI_FONT ||  [DRAWER musicFont] == ENGRAVER_FONT ||  [DRAWER musicFont] == BROADWAY_FONT) {
             x1 = [noteAssoc x1] + ACC_XOFF;
             y1 = [self calcY1] + ACC_YOFF + MAES_BELOW;
             [DRAWER placeMusicCharCodeAt:CG_DOTACCENT :1 :x1 :y1 + xOffset :[(NWNote *)noteAssoc pointSize]];
         }
         else {
             x1 = [noteAssoc x1] + DOT_XOFF;
             y1 = [self calcY1] + DOT_YOFF;
             [DRAWER placeMusicCharCodeAt:CG_DOT :1 :x1 :y1 + xOffset :[(NWNote *)noteAssoc pointSize]];
             [DRAWER placeMusicCharCodeAt:CG_ACCENT :1 :x1 - DOT_XOFF + ACCENTD_XOFF :y1 + xOffset - DOT_YOFF +
                 ACCENTD_YOFF2 :[(NWNote *)noteAssoc pointSize]];
         }
     }
}
/*******************************/
- (void)drawAccentTenuto
{
    if ([self isAbove]) {
        if ( [DRAWER musicFont] == MAESTRO_FONT ||  [DRAWER musicFont] == MAESTROWIDE_FONT ||  [DRAWER musicFont] == ENGRAVER_FONT  ) {
            x1 = [noteAssoc x1] + ACC_XOFF;
            y1 = [self calcY1] + ACC_YOFF;
            [DRAWER placeMusicCharCodeAt:CG_ACCENTTEN :1 :x1 :y1 + xOffset :[(NWNote *)noteAssoc pointSize]];
        }
        else {
            x1 = [noteAssoc x1] + TENUTO_XOFF;
            y1 = [self calcY1] + TENUTO_YOFF;
            [DRAWER placeMusicCharCodeAt:CG_TENUTO :1 :x1 :y1 + xOffset :[(NWNote *)noteAssoc pointSize]];
            [DRAWER placeMusicCharCodeAt:CG_ACCENT :1 :x1 - TENUTO_XOFF + ACCENTTEN_XOFF :y1 + xOffset - TENUTO_YOFF +
                ACCENTTEN_YOFF :[(NWNote *)noteAssoc pointSize]];
        }
    }
    else {
        if ( [DRAWER musicFont] == MAESTRO_FONT ||  [DRAWER musicFont] == MAESTROWIDE_FONT ||  [DRAWER musicFont] == ENGRAVER_FONT ) {
            x1 = [noteAssoc x1] + ACC_XOFF;
            y1 = [self calcY1] + ACC_YOFF + MAES_BELOW;
            [DRAWER placeMusicCharCodeAt:CG_TENACCENT :1 :x1 :y1 + xOffset :[(NWNote *)noteAssoc pointSize]];
            
        }
        else {
            x1 = [noteAssoc x1] + TENUTO_XOFF;
            y1 = [self calcY1] + TENUTO_YOFF;
            [DRAWER placeMusicCharCodeAt:CG_TENUTO :1 :x1 :y1 + xOffset :[(NWNote *)noteAssoc pointSize]];
            [DRAWER placeMusicCharCodeAt:CG_ACCENT :1 :x1 - TENUTO_XOFF + ACCENTTEN_XOFF :y1 + xOffset - TENUTO_YOFF +
                ACCENTTEN_YOFF2 :[(NWNote *)noteAssoc pointSize]];
        }
    }
}
/*******************************/
- (void)drawHnClosed
{
    x1 = [noteAssoc x1] + HNCLOSED_XOFF;
    y1 = [self calcY1];
    y1 += ([self isAbove] ? HNCLOSED_YOFF : HNCLOSED_YOFF2);
    [DRAWER placeMusicCharCodeAt:CG_PLUS :1 :x1 :y1 + xOffset :[(NWNote *)noteAssoc pointSize]];
}
/*******************************/
- (void)drawHnOpen
{
    [DRAWER setMusicFont:[(NWNote *)noteAssoc pointSize] / .75];
    x1 = [noteAssoc x1] + HNOPEN_XOFF;
    y1 = [self calcY1] + HNOPEN_YOFF;
    [DRAWER placeMusicCharCodeAt:CG_HARMONIC :1 :x1 :y1 + xOffset :[(NWNote *)noteAssoc pointSize] / .75];
    [DRAWER setMusicFont:[(NWNote *)noteAssoc pointSize]];
}
/*******************************/
static BOOL inSpace(int nSteps)
{
    if (nSteps > 8) return YES;
    if (nSteps < 0) return YES;
    if (nSteps % 2 == 1) return YES;
    else return NO;
}
/*******************************/
- (float)calcY1
{
    float space = [[noteAssoc staffAssoc] staffSpace];
    float offset = (stepsFrom * space);
    int nSteps = [noteAssoc steps];
    int tSteps;
    switch (relativePos) {
        case ALWAYS_ABOVE:
            if ([noteAssoc direction] == UP) return [noteAssoc y2] +
                ([[noteAssoc staffAssoc] staffSpace] * 2);
            else {
                tSteps = nSteps + stepsFrom;
                if (inSpace(tSteps)) return [noteAssoc y1] + offset;
                else return [noteAssoc y1] + offset + space;
            }
                break;
        case ALWAYS_BELOW:
            if ([noteAssoc direction] == DOWN) return [noteAssoc y2] -
                ([[noteAssoc staffAssoc] staffSpace] * 2);
            else {
                tSteps = nSteps - stepsFrom;
                if (inSpace(tSteps)) return [noteAssoc y1] - offset;
                else return ([noteAssoc y1] - offset) - space;
            }
                break;
        case ABOVE_OR_BELOW:
            if ([noteAssoc direction] == UP) {
                tSteps = nSteps - stepsFrom;
                if (inSpace(tSteps)) return [noteAssoc y1] - offset;
                else return ([noteAssoc y1] - offset) - space;
            }
            else {
                tSteps = nSteps + stepsFrom;
                if (inSpace(tSteps)) return [noteAssoc y1] + offset;
                else return [noteAssoc y1] + offset + space;
            }
            break;
    }
    return [noteAssoc y1] + offset;
}
/*******************************/
-(BOOL)isAbove
{
    switch (relativePos) {
        case ALWAYS_ABOVE: return YES; break;
        case ALWAYS_BELOW: return NO; break;
        case ABOVE_OR_BELOW: if ([noteAssoc direction] == UP) return NO;
            else return YES; break;
    }
    return YES;
}
/*******************************/
- (void)setRelativePos:(int)rPos
{
    relativePos = rPos;
}
/*******************************/
- (void)setStepsFrom:(int)newSteps
{
    stepsFrom = newSteps;
}
/*******************************/
- (void)setNoteAssocNoEffect:(id)theNote
{
    noteAssoc = theNote;
}
/*******************************/
- (void)setNoteAssoc:(id)theNote
{
    noteAssoc = theNote;
    [self setArticEffect:theNote];
}
/*******************************/
- (int)stepsFrom
{
    return stepsFrom;
}
/*******************************/
- (int)relativePos
{
    return relativePos;
}
/*******************************/
- (NWStaff *)staffAssoc
{
    return [noteAssoc staffAssoc];
}
/*******************************/
- (float)pointSize
{
    if (noteAssoc) return [(NWNote *)noteAssoc pointSize];
    else return pointSize;
}
/*******************************/
- (void)calcValuesInMove
{
    [self calcOffsets];
}
/*******************************/
- (void)calcOffsets
{
}
/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
    y1 = y2 = pos.y;
    xOffset = y1 - [self calcY1];
}
/*******************************/
- (float)y1
{
    return ([self calcY1] + xOffset);
}
/*******************************/
- (float)x1
{
    return [noteAssoc x1];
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
}
/*******************************/
- (int)measureNum
{
    return [noteAssoc measureNum];
}
/*******************************/
- (int)voiceNum
{
    return [noteAssoc voiceNum];
}
/*******************************/
- (id)noteAssoc
{
    return noteAssoc;
}
/*******************************/
- (float)beatPos
{
    return [noteAssoc beatPos];
}
/*******************************/
- (NSRect)getControlRect1
{
    NSRect theRect = NSMakeRect(x1-CP_WIDTH, y1 + xOffset-CP_HEIGHT, CP_WIDTH * 2.0, CP_HEIGHT * 2.0);
    return theRect;
}
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect;
    float pSize = [(NWNote *)noteAssoc pointSize];
    if (routineCode < ART_LV) 
        theRect = NSMakeRect(x1 - (pSize * .35), y1 + xOffset - (pSize * .5), pSize * .7, pSize);
    else theRect =  NSMakeRect(x1 - (pSize * .35), y1 + xOffset - (pSize * .7), pSize*2.0, pSize*1.5);
    return theRect;
}
/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
    short xPos = (short)(nWXCoord((int)x1));
    short yPos = (short)([CONVERTER nWYCoord:(int)(y1 + xOffset)]);
    switch(routineCode) {
        case ART_ACCENT: writeNWAccent(xPos, yPos, outStream); break;
        case ART_DOT: writeNWDots(xPos, yPos, 1, outStream); break;
        case ART_TENUTO: writeNWTenuto(xPos, yPos, outStream); break;
        case ART_HAT: ([self isAbove] ?
                       writeNWHatAccentAbove(xPos, yPos, outStream):
                       writeNWHatAccentBelow(xPos, yPos, outStream)); break;
        case ART_SPIKE: writeNWAccent(xPos, yPos, outStream); break;
        case ART_TENUTODOT: ([self isAbove] ?
                             writeNWTenutoDot(xPos, yPos, outStream):
                             writeNWDotTenuto(xPos, yPos, outStream)); break;
        case ART_ACCENTDOT: if ([self isAbove]) {
            writeNWAccent(xPos, yPos + 2, outStream);
            writeNWDots(xPos, yPos - 2, 1, outStream);
        }
            else {
                writeNWDots(xPos, yPos + 2, 1, outStream);
                writeNWAccent(xPos, yPos - 2, outStream);
            } break;
        case ART_ACCENTTENUTO: if ([self isAbove]) {
            writeNWAccent(xPos, yPos + 2, outStream);
            writeNWTenuto(xPos, yPos - 2, outStream);
        }
            else {
                writeNWTenuto(xPos, yPos + 2, outStream);
                writeNWAccent(xPos, yPos - 2, outStream);
            } break;
        case ART_HNCLOSED: break;
        case ART_HNOPEN: writeNWHarmonic(xPos, yPos, outStream); break;
    }
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
 	   [aCoder encodeInt:stepsFrom forKey:@"stepsFrom"];
	    [aCoder encodeInt:relativePos forKey:@"relativePos"];
	}
	else {
	    [aCoder encodeValuesOfObjCTypes:"ii", &stepsFrom, &relativePos];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
	if ([CONTROLLER importFromIPad] == YES) {
  	  	stepsFrom = [aDecoder decodeIntForKey:@"stepsFrom"];
    	relativePos = [aDecoder decodeIntForKey:@"relativePos"];
	}
	else {
	    [aDecoder decodeValuesOfObjCTypes:"ii", &stepsFrom, &relativePos];
	}
    return self;
}
/*******************************/
/*******************************/
- (void)buildGuido:(NSMutableString *) stream
{
    guidoString[0] = 0;
    switch (routineCode) {
        case ART_ACCENT: sprintf((char *)guidoString, "\\accent\("); break;
        case ART_DOT: sprintf((char *)guidoString, "\\stacc\("); break;
        case ART_TENUTO: sprintf((char *)guidoString, "\\ten\("); break;
        case ART_HAT: sprintf((char *)guidoString, "\\marcato\("); break;
        case ART_SPIKE: sprintf((char *)guidoString, "\\staccmo\("); break;
        case ART_TENUTODOT: sprintf((char *)guidoString, "\\tenStacc\("); break;
        case ART_ACCENTDOT: sprintf((char *)guidoString, "\\accentStacc\("); break;
        case ART_ACCENTTENUTO:sprintf((char *)guidoString, "\\accentTen\("); break;
        case ART_HNCLOSED: sprintf((char *)guidoString, "\\hornClose\("); break;
        case ART_HNOPEN: sprintf((char *)guidoString, "\\hornOpen\("); break;
    }
    [stream appendFormat:@"%s", (char *)guidoString];
}
/*******************************/
- (void)writeArticulationTo:(NSMutableString *)stream
{
	float topLine = [[noteAssoc staffAssoc] top];
	float yPos = [self calcY1];
	int pos = iRound((yPos - topLine) * TENTHS);
	NSString *whichString;
	switch (routineCode) {
		case ART_ACCENT: whichString = @"accent"; break;
		case ART_DOT: whichString = @"staccato"; break;
		case ART_TENUTO: whichString = @"tenuto"; break;
		case ART_HAT: whichString = @"strong-accent"; break;
		case ART_SPIKE: whichString = @"staccatissimo"; break;
		case ART_TENUTODOT:  whichString = @"detached-legato"; break;
		case ART_ACCENTDOT:  whichString = @"accent"; break;
		case ART_ACCENTTENUTO:  whichString = @"accent"; break;
		case ART_HNCLOSED: whichString = @"stopped"; break;
		case ART_HNOPEN: whichString = @"open-string"; break;
		case ART_LV: whichString = @"tenuto"; break;
		case ART_ACCLV: whichString = @"accent"; break;
		case ART_TENLV: whichString = @"tenuto"; break;
		case ART_HATLV: whichString = @"strong-accent"; break;
		default: whichString = @"other-articulation"; break;
	}
	if (routineCode == ART_HNCLOSED || routineCode == ART_HNOPEN) 
		[score append:@"<technical>\n" to:stream];
	else [score append:@"<articulations>\n" to:stream];
	if ([noteAssoc direction] == UP) {
		[score append:[NSString stringWithFormat:@"\t<%@ default-y=\"%d\" placement=\"below\"/>\n", whichString, pos] to:stream];
	}
	else {
		[score append:[NSString stringWithFormat:@"\t<%@ default-y=\"%d\" placement=\"above\"/>\n", whichString, pos] to:stream];	
	}
	if ( routineCode == ART_HNCLOSED || routineCode == ART_HNOPEN) 
		[score append:@"</technical>\n" to:stream];
	else [score append:@"</articulations>\n" to:stream];
}
/*******************************/
- (id)freeExceptNote
{
    return self;
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
    [newObj setRelativePos:relativePos];
    [newObj setStepsFrom:stepsFrom];
    [newObj setNoteAssocNoEffect:noteAssoc];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWArticulation *newObj = [[NWArticulation allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWArticulation\n");
#endif	
}
/*******************************/
@end
