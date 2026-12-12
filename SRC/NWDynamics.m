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
#import "fontEnums.h"

extern char guidoString[];
/*******************************/
#define NUM_CONVERSION_DYNAMICS 24
//#define OPUS_f 38
//#define OPUS_m 43
//#define OPUS_p 44
//#define OPUS_r 46
//#define OPUS_s 47
//#define OPUS_z 51
//#define MAES_sffz 106
/*******************************/
static CGGlyph tempGlyph[7] = {0,0,0,0,0,0,0};
/*******************************/
static int dynamicConvert[NUM_CONVERSION_DYNAMICS] =
{120, 110, 100, 90, 80, 70, 60, 50, 40, 30, 100, 120, 120, 125, 120, 120, 120, 120, 120, 120, 120, 120, 120, 120};

/*******************************/

@implementation NWDynamics : NWImage

/*******************************/
- (void)drawImage
{
    if (NSIntersectsRect(imageBounds,updateRect)) {
        [DRAWER setDynamicFont:pointSize];
        [self setColor];
        switch(routineCode) {
            case FFFF: [self drawFFFF]; break;
            case FFF: [self drawFFF]; break;
            case FF: [self drawFF]; break;
            case FORTE: [self drawF]; break;
            case MF: [self drawMF]; break;
            case MP: [self drawMP]; break;
            case PIANO: [self drawP]; break;
            case PP: [self drawPP]; break;
            case PPP: [self drawPPP]; break;
            case PPPP: [self drawPPPP]; break;
            case SFZ: [self drawSFZ]; break;
            case SF: [self drawSF]; break;
            case SFFZ: [self drawSFFZ]; break;
            case SFFP: [self drawSFFP]; break;
            case FZ: [self drawFZ]; break;
            case SFP: [self drawSFP]; break;
            case FP: [self drawFP]; break;
            case FFP: [self drawFFP]; break;
            case FFFP: [self drawFFFP]; break;
            case FPP: [self drawFPP]; break;
            case FFPP: [self drawFFPP]; break;
            case FFFPP: [self drawFFFPP]; break;
            case FPPP: [self drawFPPP]; break;
            case FFPPP: [self drawFFPPP]; break;
            case FFFPPP: [self drawFFFPPP]; break;
        }
        [self drawCP];
    }
}
/*******************************/
#define PPPP_2SHIFTX (pointSize * -.1)
- (void)drawPPPP
{
    int wFont = [DRAWER musicFont];
    if (wFont == SONATA_FONT || wFont == SCRIABIN_FONT || wFont == SONATASTD_FONT || wFont == OLDSCRIABIN_FONT) {
        [DRAWER placeMusicCharCodeAt:CG_PP :1 :x1-PPPP_SHIFTX :y1-PPPP_SHIFTY :pointSize];
        [DRAWER placeMusicCharCodeAt:CG_PP :1 : x1+PPPP_2SHIFTX :y1-PPPP_SHIFTY :pointSize];
    }
    else if (wFont == OPUS_FONT) [DRAWER placeOpusStringAt:"pppp" : x1-PPPP_SHIFTX :y1-PPPP_SHIFTY :pointSize];
    else if (wFont == INKPEN_FONT) [DRAWER placeInkpenStringAt:"pppp" : x1-PPPP_SHIFTX :y1-PPPP_SHIFTY :pointSize];
    else [DRAWER placeMusicCharCodeAt:CG_PPPP :1 : x1-PPPP_SHIFTX :y1-PPPP_SHIFTY :pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawPPP
{
    int wFont = [DRAWER musicFont];
    if (wFont == OPUS_FONT) [DRAWER placeOpusStringAt:"ppp" :x1-PPP_SHIFTX :y1-PPP_SHIFTY :pointSize];
    else if (wFont == INKPEN_FONT) [DRAWER placeInkpenStringAt:"ppp" :x1-PPP_SHIFTX :y1-PPP_SHIFTY :pointSize];
    else [DRAWER placeMusicCharCodeAt:CG_PPP :1 :x1-PPP_SHIFTX :y1-PPP_SHIFTY :pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawPP
{
    int wFont = [DRAWER musicFont];
    if (wFont == OPUS_FONT) [DRAWER placeOpusStringAt:"pp" :x1-PP_SHIFTX :y1-PP_SHIFTY :pointSize];
    else if (wFont == INKPEN_FONT) [DRAWER placeInkpenStringAt:"pp" :x1-PP_SHIFTX :y1-PP_SHIFTY :pointSize];
    else [DRAWER placeMusicCharCodeAt:CG_PP :1 :x1-PP_SHIFTX :y1-PP_SHIFTY :pointSize];
/*
     UIFont *font = [UIFont fontWithName:@"Inkpen2Text" size:36.0];
     int i,j;
     CGGlyph buffer[2] = {0, 0};
     float xPos = x1;
     float yPos = y1;
     for (i = 0; i < 30; i++ ) {
        for (j = 0; j < 10; j++) {
            buffer[0] = i*10 + j ;
            placeGlyphAt(buffer, 1, xPos, yPos, font);
            xPos += 50;
        }
        xPos = x1;
        yPos -= 30;
    }
*/
 }
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawP
{
    int wFont = [DRAWER musicFont];
    if (wFont == OPUS_FONT) [DRAWER placeOpusStringAt:"p" :x1-P_SHIFTX :y1-P_SHIFTY :pointSize];
    else if (wFont == INKPEN_FONT ) [DRAWER placeInkpenStringAt:"p" :x1-P_SHIFTX :y1-P_SHIFTY :pointSize];
    else [DRAWER placeMusicCharCodeAt:CG_P :1 :x1-P_SHIFTX :y1-P_SHIFTY :pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawF
{
    int wFont = [DRAWER musicFont];
    if (wFont == OPUS_FONT) [DRAWER placeOpusStringAt:"f" :x1-F_SHIFTX :y1-F_SHIFTY :pointSize];
    else if (wFont == INKPEN_FONT) [DRAWER placeInkpenStringAt:"f" :x1-F_SHIFTX :y1-F_SHIFTY :pointSize];
    else [DRAWER placeMusicCharCodeAt:CG_F :1 : x1-F_SHIFTX :y1-F_SHIFTY :pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawFF
{
    int wFont = [DRAWER musicFont];
    if (wFont == OPUS_FONT) [DRAWER placeOpusStringAt:"ff" :x1-FF_SHIFTX :y1-FF_SHIFTY :pointSize];
    else if (wFont == INKPEN_FONT) [DRAWER placeInkpenStringAt:"ff" :x1-FF_SHIFTX :y1-FF_SHIFTY :pointSize];
    else [DRAWER placeMusicCharCodeAt:CG_FF :1 : x1-FF_SHIFTX :y1-FF_SHIFTY :pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawFFF
{
    int wFont = [DRAWER musicFont];
    if (wFont == OPUS_FONT) [DRAWER placeOpusStringAt:"fff" :x1-FFF_SHIFTX :y1-FFF_SHIFTY :pointSize];
    else if (wFont == INKPEN_FONT) [DRAWER placeInkpenStringAt:"fff" :x1-FFF_SHIFTX :y1-FFF_SHIFTY :pointSize]; // draw 3
    else [DRAWER placeMusicCharCodeAt:CG_FFF :1 :x1-FFF_SHIFTX :y1-FFF_SHIFTY :pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawFFFF
{
    int wFont = [DRAWER musicFont];
    if (wFont == SONATA_FONT || wFont == SONATASTD_FONT) {
        [DRAWER placeMusicCharCodeAt:CG_FF :1 : x1-FFFF_SHIFTX :y1-FFFF_SHIFTY :pointSize];
        [DRAWER placeMusicCharCodeAt:CG_FF :1 : x1+FFFF_2SHIFTX :y1-FFFF_SHIFTY :pointSize];
   }
    else if (wFont == OPUS_FONT) [DRAWER placeOpusStringAt:"ffff" :x1-FFFF_SHIFTX :y1-FFFF_SHIFTY :pointSize];
    else if (wFont == INKPEN_FONT) [DRAWER placeInkpenStringAt:"ffff" :x1-FFFF_SHIFTX :y1-FFFF_SHIFTY :pointSize];
   else [DRAWER placeMusicCharCodeAt:CG_FFFF :1 : x1-FFFF_SHIFTX :y1-FFFF_SHIFTY :pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawMF
{
    int wFont = [DRAWER musicFont];
    if (wFont == OPUS_FONT) [DRAWER placeOpusStringAt:"mf" : x1-MF_SHIFTX :y1-MF_SHIFTY :pointSize];
    else if (wFont == INKPEN_FONT) [DRAWER placeInkpenStringAt:"mf" : x1-MF_SHIFTX :y1-MF_SHIFTY :pointSize];
    else [DRAWER placeMusicCharCodeAt:CG_MF :1 :x1-MF_SHIFTX :y1-MF_SHIFTY :pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawMP
{
    int wFont = [DRAWER musicFont];
    if (wFont == OPUS_FONT) [DRAWER placeOpusStringAt:"mp" : x1-MP_SHIFTX :y1-MP_SHIFTY :pointSize];
    else if (wFont == INKPEN_FONT) [DRAWER placeInkpenStringAt:"mp" : x1-MP_SHIFTX :y1-MP_SHIFTY :pointSize];
    else [DRAWER placeMusicCharCodeAt:CG_MP :1 : x1-MP_SHIFTX :y1-MP_SHIFTY :pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawFP
{
    int wFont = [DRAWER musicFont];
    if (wFont == OPUS_FONT) [DRAWER placeOpusStringAt:"fp" :x1-FP_SHIFTX :y1-FP_SHIFTY :pointSize];
    else if (wFont == INKPEN_FONT) [DRAWER placeInkpenStringAt:"fp" :x1-FP_SHIFTX :y1-FP_SHIFTY :pointSize];
    else {
        [DRAWER placeMusicCharCodeAt:CG_F :1 : x1-FP_SHIFTX :y1-FP_SHIFTY :pointSize];
        [DRAWER placeMusicCharCodeAt:CG_P :1 : x1-(pointSize / 12.0) :y1-FP_SHIFTY :pointSize];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawFFP
{
    int wFont = [DRAWER musicFont];
    if (wFont == OPUS_FONT) [DRAWER placeOpusStringAt:"ffp" :x1-FP_SHIFTX :y1-FP_SHIFTY :pointSize];
    else if (wFont == INKPEN_FONT) [DRAWER placeInkpenStringAt:"ffp" :x1-FP_SHIFTX :y1-FP_SHIFTY :pointSize];
    else {
        [DRAWER placeMusicCharCodeAt:CG_FF :1 :x1-FFF_SHIFTX :y1-FP_SHIFTY :pointSize];
        [DRAWER placeMusicCharCodeAt:CG_P :1 :x1 + (pointSize / 24.0) :y1-FP_SHIFTY :pointSize];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawFFFP
{
    int wFont = [DRAWER musicFont];
    if (wFont == OPUS_FONT) [DRAWER placeOpusStringAt:"fffp" :x1-FP_SHIFTX :y1-FP_SHIFTY :pointSize];
    else if (wFont == INKPEN_FONT) [DRAWER placeInkpenStringAt:"fffp" :x1-FP_SHIFTX :y1-FP_SHIFTY :pointSize];
    else {
        [DRAWER placeMusicCharCodeAt:CG_FFF :1 :x1-FFFF_SHIFTX :y1-FP_SHIFTY :pointSize];
        [DRAWER placeMusicCharCodeAt:CG_P :1 :x1 + (pointSize / 6.0) :y1-FP_SHIFTY :pointSize];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawFPP
{
    int wFont = [DRAWER musicFont];
    if (wFont == OPUS_FONT) [DRAWER placeOpusStringAt:"fpp" :x1-FP_SHIFTX :y1-FP_SHIFTY :pointSize];
    else if (wFont == INKPEN_FONT) [DRAWER placeInkpenStringAt:"fpp" :x1-FP_SHIFTX :y1-FP_SHIFTY :pointSize];
    else {
        [DRAWER placeMusicCharCodeAt:CG_F :1 : x1-PP_SHIFTX :y1-FP_SHIFTY :pointSize];
        if (wFont == VIENNA_FONT) x1 -= (pointSize * .1);
        [DRAWER placeMusicCharCodeAt:CG_PP :1 : x1-(pointSize/8.0) :y1-FP_SHIFTY :pointSize];
        if (wFont == VIENNA_FONT) x1 += (pointSize * .1);
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawFFPP
{
    int wFont = [DRAWER musicFont];
    if (wFont == OPUS_FONT) [DRAWER placeOpusStringAt:"ffpp" :x1-PPP_SHIFTX :y1-FP_SHIFTY :pointSize];
    if (wFont == INKPEN_FONT) [DRAWER placeInkpenStringAt:"ffpp" :x1-PPP_SHIFTX :y1-FP_SHIFTY :pointSize];
    else {
        [DRAWER placeMusicCharCodeAt:CG_FF :1 :x1-PPP_SHIFTX :y1-FP_SHIFTY :pointSize];
        if (wFont == VIENNA_FONT) x1 -= (pointSize * .1);
        [DRAWER placeMusicCharCodeAt:CG_PP :1 :x1 -  (pointSize / 24.0) :y1-FP_SHIFTY :pointSize];
        if (wFont == VIENNA_FONT) x1 += (pointSize * .1);
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawFFFPP
{
    int wFont = [DRAWER musicFont];
    if (wFont == OPUS_FONT) [DRAWER placeOpusStringAt:"fffpp" :x1-FFFF_SHIFTX :y1-FP_SHIFTY :pointSize];
    else if (wFont == INKPEN_FONT) [DRAWER placeInkpenStringAt:"fffpp" :x1-FFFF_SHIFTX :y1-FP_SHIFTY :pointSize];
    else {
        [DRAWER placeMusicCharCodeAt:CG_FFF :1 :x1-FFFF_SHIFTX :y1-FP_SHIFTY :pointSize];
        if (wFont == VIENNA_FONT) x1 -= (pointSize * .1);
        [DRAWER placeMusicCharCodeAt:CG_PP :1 :x1 + (pointSize / 6.0) :y1-FP_SHIFTY :pointSize];
        if (wFont == VIENNA_FONT) x1 += (pointSize * .1);
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawFPPP
{
    int wFont = [DRAWER musicFont];
    if (wFont == OPUS_FONT) [DRAWER placeOpusStringAt:"fppp" :x1-FFFF_SHIFTX :y1-FP_SHIFTY :pointSize];
    else if (wFont == INKPEN_FONT) [DRAWER placeInkpenStringAt:"fppp" :x1-FFFF_SHIFTX :y1-FP_SHIFTY :pointSize];
    else {
        [DRAWER placeMusicCharCodeAt:CG_F :1 :x1-PPP_SHIFTX :y1-FP_SHIFTY :pointSize];
        x1 += (wFont == VIENNA_FONT ? (pointSize * .23) :  (pointSize *.33));
        [self drawPPP];
        x1 -= (wFont == VIENNA_FONT ? (pointSize * .23) :  (pointSize *.33));
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawFFPPP
{
    int wFont = [DRAWER musicFont];
    if (wFont == OPUS_FONT) [DRAWER placeOpusStringAt:"ffppp" :x1-PPPP_SHIFTX :y1-FP_SHIFTY :pointSize];
    else if (wFont == INKPEN_FONT) [DRAWER placeInkpenStringAt:"ffppp" :x1-PPPP_SHIFTX :y1-FP_SHIFTY :pointSize];
    else {
        [DRAWER placeMusicCharCodeAt:CG_FF :1 :x1-PPPP_SHIFTX :y1-FP_SHIFTY :pointSize];
        x1 += (wFont == VIENNA_FONT ? (pointSize * .3) :  (pointSize *.4));
        [self drawPPP];
        x1 -= (wFont == VIENNA_FONT ? (pointSize * .3) :  (pointSize *.4));
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawFFFPPP
{
    int wFont = [DRAWER musicFont];
    if (wFont == OPUS_FONT) [DRAWER placeOpusStringAt:"fffppp" :x1-PPPP_SHIFTX :y1-FP_SHIFTY :pointSize];
    else if (wFont == INKPEN_FONT) [DRAWER placeInkpenStringAt:"fffppp" :x1-PPPP_SHIFTX :y1-FP_SHIFTY :pointSize];
    else {
        [DRAWER placeMusicCharCodeAt:CG_FFF :1 :x1-PPPP_SHIFTX :y1-FP_SHIFTY :pointSize];
        x1 += (wFont == VIENNA_FONT ? (pointSize * .52) :  (pointSize *.62));
        [self drawPPP];
        x1 -= (wFont == VIENNA_FONT ? (pointSize * .52) :  (pointSize *.62));
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawSF
{
    int wFont = [DRAWER musicFont];
    if (wFont == OPUS_FONT) [DRAWER placeOpusStringAt:"sf" :x1-SF_SHIFTX :y1-SF_SHIFTY :pointSize];
    else if (wFont == INKPEN_FONT) [DRAWER placeInkpenStringAt:"sf" :x1-SF_SHIFTX :y1-SF_SHIFTY :pointSize];
    else  [DRAWER placeMusicCharCodeAt:CG_SF :1 :x1-SF_SHIFTX :y1-SF_SHIFTY :pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawSFZ
{
    int wFont = [DRAWER musicFont];
    if (wFont == OPUS_FONT) [DRAWER placeOpusStringAt:"sfz" :x1-SFZ_SHIFTX :y1-FP_SHIFTY :pointSize];
    else if (wFont == INKPEN_FONT) [DRAWER placeInkpenStringAt:"sfz" :x1-SFZ_SHIFTX :y1-FP_SHIFTY :pointSize];
    else {
        [DRAWER placeMusicCharCodeAt:CG_SF :1 : x1-SFZ_SHIFTX :y1-SFZ_SHIFTY :pointSize];
        [DRAWER placeMusicCharCodeAt:CG_Z :1 : x1 + (pointSize / 24.0) :y1-SFZ_SHIFTY :pointSize];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawSFP
{
    int wFont = [DRAWER musicFont];
    if (wFont == OPUS_FONT) [DRAWER placeOpusStringAt:"sfp" :x1-SFZ_SHIFTX :y1-FP_SHIFTY :pointSize];
    else if (wFont == INKPEN_FONT) [DRAWER placeInkpenStringAt:"sfp" :x1-SFZ_SHIFTX :y1-FP_SHIFTY :pointSize];
    else {
        [DRAWER placeMusicCharCodeAt:CG_SF :1 :x1-SFZ_SHIFTX :y1-SFZ_SHIFTY :pointSize];
        [DRAWER placeMusicCharCodeAt:CG_P :1 :x1 + (pointSize / 24.0) :y1-SFZ_SHIFTY :pointSize];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawSFFZ
{
    int wFont = [DRAWER musicFont];
    if (wFont == OPUS_FONT) [DRAWER placeOpusStringAt:"sffz" :x1-SFFZ_SHIFTX :y1-SFFZ_SHIFTY :pointSize];
    else if (wFont == INKPEN_FONT) [DRAWER placeInkpenStringAt:"sffz" :x1-SFFZ_SHIFTX :y1-SFFZ_SHIFTY :pointSize];
    else  if (wFont == MAESTRO_FONT || wFont == MAESTROWIDE_FONT) {
        tempGlyph[0] = MAES_sffz;
        tempGlyph[1]= 0;
        [DRAWER placeScriabinCharAt:tempGlyph :1 :x1-SFFZ_SHIFTX  :y1-SFFZ_SHIFTY :pointSize];
    }
    else {
        [DRAWER placeMusicCharCodeAt:CG_SF :1 :x1-SFFZ_SHIFTX :y1-SFFZ_SHIFTY :pointSize];
        [DRAWER placeMusicCharCodeAt:CG_FZ :1 :x1-(pointSize/8.0) :y1-SFFZ_SHIFTY :pointSize];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawSFFP
{
     int wFont = [DRAWER musicFont];
    if (wFont == OPUS_FONT) [DRAWER placeOpusStringAt:"sffp" :x1-SFFZ_SHIFTX :y1-SFFZ_SHIFTY :pointSize];
    else if (wFont == INKPEN_FONT) [DRAWER placeInkpenStringAt:"sffp" :x1-SFFZ_SHIFTX :y1-SFFZ_SHIFTY :pointSize];
    else  if (wFont == MAESTRO_FONT || wFont == MAESTROWIDE_FONT) {
        tempGlyph[0] = MAES_sffz;
        tempGlyph[1]= 0;
        [DRAWER placeScriabinCharAt:tempGlyph :1 :x1-SFFZ_SHIFTX :y1-SFFZ_SHIFTY :pointSize];
    }
    else {
        [DRAWER placeMusicCharCodeAt:CG_SF :1 :x1-SFFZ_SHIFTX :y1-SFFZ_SHIFTY :pointSize];
        if (wFont == VIENNA_FONT) x1 += (pointSize * .1);
        [DRAWER placeMusicCharCodeAt:CG_FZ :1 :x1-(pointSize/8.0) :y1-SFFZ_SHIFTY :pointSize];
         if (wFont == VIENNA_FONT) x1 -= (pointSize * .1);
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawFZ
{
    int wFont = [DRAWER musicFont];
    if (wFont == OPUS_FONT) [DRAWER placeOpusStringAt:"fz" :x1-FZ_SHIFTX :y1-FZ_SHIFTY :pointSize];
    else if (wFont == INKPEN_FONT) [DRAWER placeInkpenStringAt:"fz" :x1-FZ_SHIFTX :y1-FZ_SHIFTY :pointSize];
    else  [DRAWER placeMusicCharCodeAt:CG_FZ :1 :x1-FZ_SHIFTX :y1-FZ_SHIFTY :pointSize];
}
/*---------------------------------------*/
/*---------------------------------------*/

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
    NSRect bounds;
    [score checkInSameMeasure:self];
    beatPos = [score getBeatPosFromX:x1 inMeasure:measureNum];
    [self setStaffAssoc:[score closestStaffAbove:y1]];
    [self countSteps];
    bounds = [self getExtendedEraseRect];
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
}
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect = NSMakeRect(x1 - pointSize, y1 - pointSize*.5, pointSize * 2.0, pointSize);
    return theRect;
}
/*******************************/
- (BOOL)buildQList:(NSMutableString *)stream
{
    int vel = dynamicConvert[routineCode - FFFF];
    [stream appendFormat:@"\"#X\", \"insert\", \"dynamic\", %d, \";\", \";\"",vel];
	return YES;
}
/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
    short xPos = (short)(nWXCoord((int)x1));
    short yPos = (short)([CONVERTER nWYCoord:(int)y1]);
    switch(routineCode) {
        case FFFF: writeNWFFFF(xPos, yPos, outStream); break;
        case FFF: writeNWFFF(xPos, yPos, outStream); break;
        case FF: writeNWFF(xPos, yPos, outStream); break;
        case FORTE: writeNWF(xPos, yPos, outStream); break;
        case MF: writeNWMF(xPos, yPos, outStream); break;
        case MP: writeNWMP(xPos, yPos, outStream); break;
        case PIANO: writeNWP(xPos, yPos, outStream); break;
        case PP: writeNWPP(xPos, yPos, outStream); break;
        case PPP: writeNWPPP(xPos, yPos, outStream); break;
        case PPPP: writeNWPPPP(xPos, yPos, outStream); break;
        case FP: writeNWFP(xPos, yPos, outStream); break;
        case SFZ: writeNWSFZ(xPos, yPos, outStream); break;
        case SF: writeNWSF(xPos, yPos, outStream); break;
        case SFFZ: writeNWSFZ(xPos, yPos, outStream); break;
        case SFP: writeNWFP(xPos, yPos, outStream); break;
        default: writeNWFP(xPos, yPos, outStream); break;
    }
}
/*******************************/
- (void)buildGuido:(NSMutableString *)stream;
{
	int dy = steps;
    guidoString[0] = 0;
    switch (routineCode) {
        case FFFF: sprintf((char *)guidoString,"\\intens<\"ffff\", dy=\"%dhs\">\n", dy);break;
        case FFF: sprintf((char *)guidoString,"\\intens<\"fff\", dy=\"%dhs\">\n", dy);break;
        case FF: sprintf((char *)guidoString,"\\intens<\"ff\", dy=\"%dhs\">\n", dy);break;
        case FORTE: sprintf((char *)guidoString,"\\intens<\"f\", dy=\"%dhs\">\n", dy);break;;
        case MF: sprintf((char *)guidoString,"\\intens<\"mf\", dy=\"%dhs\">\n", dy);break;
        case MP: sprintf((char *)guidoString,"\\intens<\"mp\", dy=\"%dhs\">\n", dy);break;
        case PIANO: sprintf((char *)guidoString,"\\intens<\"p\", dy=\"%dhs\">\n", dy);break;
        case PP: sprintf((char *)guidoString,"\\intens<\"pp\", dy=\"%dhs\">\n", dy);break;
        case PPP: sprintf((char *)guidoString,"\\intens<\"ppp\", dy=\"%dhs\">\n", dy);break;
        case PPPP: sprintf((char *)guidoString,"\\intens<\"pppp\", dy=\"%dhs\">\n", dy);break;
        case FP: sprintf((char *)guidoString,"\\intens<\"fp\", dy=\"%dhs\">\n", dy);break;
        case SFZ:sprintf((char *)guidoString,"\\intens<\"sfz\", dy=\"%dhs\">\n", dy);break;
        case SF: sprintf((char *)guidoString,"\\intens<\"sf\", dy=\"%dhs\">\n", dy);break;
        case SFFZ: sprintf((char *)guidoString,"\\intens<\"sffz\", dy=\"%dhs\">\n", dy);break;
        case SFP: sprintf((char *)guidoString,"\\intens<\"sfp\", dy=\"%dhs\">\n", dy);break;
    }
    [stream appendFormat:@"%s", (char *)guidoString];
}
/*******************************/
extern int tabCount;
- (void)writeXMLValueTo:(NSMutableString *)stream
{
	switch (routineCode) {
		case FFFF: [score append:@"<ffff/>\n" to:stream]; break;
		case FFF: [score append:@"<fff/>\n" to:stream]; break;
		case FF: [score append:@"<ff/>\n" to:stream]; break;
		case FORTE: [score append:@"<f/>\n" to:stream]; break;
		case MF: [score append:@"<mf/>\n" to:stream]; break;
		case MP: [score append:@"<mp/>\n" to:stream]; break;
		case PIANO: [score append:@"<p/>\n" to:stream]; break;
		case PP: [score append:@"<pp/>\n" to:stream]; break;
		case PPP: [score append:@"<ppp/>\n" to:stream]; break;
		case PPPP: [score append:@"<pppp/>\n" to:stream]; break;
		case SFZ: [score append:@"<sfz/>\n" to:stream]; break;
		case SF: [score append:@"<sf/>\n" to:stream]; break;
		case SFFZ: [score append:@"<sffz/>\n" to:stream]; break;
		case FZ: [score append:@"<fz/>\n" to:stream]; break;
		case SFP: [score append:@"<sfp/>\n" to:stream]; break;
		case FP: [score append:@"<fp/>\n" to:stream]; break;
		
		case SFFP: [score append:@"<sf/>\n" to:stream]; break;
		case FFP: [score append:@"<ff/>\n" to:stream]; break;
		case FFFP: [score append:@"<fff/>\n" to:stream]; break;
		case FPP: [score append:@"<f/>\n" to:stream]; break;;
		case FFPP: [score append:@"<ff/>\n" to:stream]; break;
		case FFFPP: [score append:@"<fff/>\n" to:stream]; break;
		case FPPP: [score append:@"<f/>\n" to:stream]; break;
		case FFPPP: [score append:@"<ff/>\n" to:stream]; break;
		case FFFPPP: [score append:@"<fff/>\n" to:stream]; break;
	}
}
/*******************************/
- (void)writeSecondXMLValueTo:(NSMutableString *)stream
{
	switch (routineCode) {
		case SFFP: [score append:@"<fp/>\n" to:stream]; break;
		case FFP: [score append:@"<p/>\n" to:stream]; break;
		case FFFP: [score append:@"<p/>\n" to:stream]; break;
		case FPP: [score append:@"<pp/>\n" to:stream]; break;;
		case FFPP: [score append:@"<pp/>\n" to:stream]; break;
		case FFFPP: [score append:@"<pp/>\n" to:stream]; break;
		case FPPP: [score append:@"<ppp/>\n" to:stream]; break;
		case FFPPP: [score append:@"<ppp/>\n" to:stream]; break;
		case FFFPPP: [score append:@"<ppp/>\n" to:stream]; break;
	}
}
/*******************************/
- (BOOL)hasSecondDynamic
{
	switch (routineCode) {
		case SFFP:
		case FFP:
		case FFFP:
		case FPP: 
		case FFPP: 
		case FFFPP: 
		case FPPP: 
		case FFPPP: 
		case FFFPPP: return YES;
	}
	return NO;	
}
/*******************************/
- (int)addOffset
{
	switch (routineCode) {
		case SFFP: return (int)(QUARTER_DIVISION * .25);
		case FFP: return (int)(QUARTER_DIVISION * .25);
		case FFFP: return (int)(QUARTER_DIVISION * .375);
		case FPP: return (int)(QUARTER_DIVISION * .25);
		case FFPP: return (int)(QUARTER_DIVISION * .25);
		case FFFPP: return (int)(QUARTER_DIVISION * .375);
		case FPPP: return (int)(QUARTER_DIVISION * .375);
		case FFPPP: return (int)(QUARTER_DIVISION * .375);
		case FFFPPP: return (int)(QUARTER_DIVISION * .375);
	}
	return 0;	
}
/*******************************/
- (void)writeXML:(float)bStart :(int)voice :(int)staff to:(NSMutableString *)stream
{
	float bDif = beatPos - bStart;
	int xOff = iRound([[[score mInfoList] objectAtIndex:measureNum] beatMultiplier] * bDif * QUARTER_DIVISION);
	int yOff = iRound((steps - XML_TOPLINE_STEPS) * STEPS2TENTHS) - 2;
	int staffInPart = ([staffAssoc gStaffNum] - staff) + 1;
	if (steps > XML_MIDLINE) [score append:@"<direction placement=\"above\">\n" to:stream];
	else [score append:@"<direction placement=\"below\">\n" to:stream];
	tabCount++;
	[score append:@"<direction-type>\n" to:stream];
	tabCount++;
	[score append:[NSString stringWithFormat:@"<dynamics default-y=\"%d\">\n", yOff] to:stream];
	tabCount++;	
	[self writeXMLValueTo:stream];
	tabCount--;
	[score append:@"</dynamics>\n" to:stream];
	tabCount--;
	[score append:@"</direction-type>\n" to:stream];
	tabCount--;
	[score append:[NSString stringWithFormat:@"<offset>%d</offset>\n", xOff] to:stream];
	[score append:[NSString stringWithFormat:@"<staff>%d</staff>\n", staffInPart] to:stream];	
	[score append:@"</direction>\n" to:stream];
	if ([self hasSecondDynamic]) {
		if (steps > XML_MIDLINE) [score append:@"<direction placement=\"above\">\n" to:stream];
		else [score append:@"<direction placement=\"below\">\n" to:stream];
		tabCount++;
		[score append:@"<direction-type>\n" to:stream];
		tabCount++;
		[score append:[NSString stringWithFormat:@"<dynamics default-y=\"%d\">\n", yOff] to:stream];
		tabCount++;	
		[self writeSecondXMLValueTo:stream];
		tabCount--;
		[score append:@"</dynamics>\n" to:stream];
		tabCount--;
		[score append:@"</direction-type>\n" to:stream];
		tabCount--;
		[score append:[NSString stringWithFormat:@"<staff>%d</staff>\n", staffInPart] to:stream];	
		[score append:[NSString stringWithFormat:@"<offset>%d</offset>\n", xOff + [self addOffset]] to:stream];
		[score append:@"</direction>\n" to:stream];
	}
}
/*******************************/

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
    NWDynamics *newObj = [[NWDynamics allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWDynamics\n");
#endif	

}

/*******************************/
@end
