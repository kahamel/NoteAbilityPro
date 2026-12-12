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

/************
CONTENTS OF FILE:	implementation of PrintView (subClass of NSView)
*************/
/*********************************************************************/
#import "PrintView.h"
#import "NWAll.h"

/*********************************************************************/
@implementation PrintView

//static NSFont *font;
static float slurT;
static float beamT;
/*********************************************************************/
- (id)initWithFrame:(NSRect)frameRect
{
    self = [super initWithFrame:frameRect];
    if (self) {
        pSize = 24.0;
        slurT = [NSApp slurThickness];
        beamT = [NSApp beamThickness];
    }
    return self;
}
/*********************************************************************/
- (float)pSize
{
    return pSize;
}
/*********************************************************************/
- (void)setPtSizeFloat:(float)newSize
{
    pSize = newSize;
}
/*********************************************************************/
#define STAFF_SPACE (pSize / 8)
#define MID_LINE (pSize / 2)
- (void)drawRect:(NSRect)rects
{
    NSPoint origin = {5.0, 25.0};
    NSFont *font;
    char *cString = "Andante";
    float x1 = origin.x;
    float y1 = origin.y;
    [DRAWER setMusicFont:pSize];
    int wFont = [DRAWER musicFont];
    float bHeight = beamT * pSize;
    [[NSColor whiteColor] set];
    NSRectFill([self bounds]);
    [[NSColor blackColor] set];
    NSFrameRectWithWidth([self bounds], 1.0);
    [DRAWER PSDrawTS:x1 + (pSize*1.4) : y1+MID_LINE : 2 : 4 : pSize : wFont];
    [DRAWER placeMusicCharCodeAt:CG_FLAT : 1 : x1+(pSize*.9) :y1+MID_LINE : pSize];
    [DRAWER placeMusicCharCodeAt:CG_P : 1 : x1+(pSize*1.9) :y1 - (STAFF_SPACE*5) : pSize];
    if (wFont == ENGRAVER_FONT) {
        [DRAWER placeMusicCharCodeAt:CG_QUARTERNOTESTEM : 2 :  x1 + (pSize * 1.9) : y1 + STAFF_SPACE : pSize];
        [DRAWER placeMusicCharCodeAt:CG_QUARTERNOTESTEM : 2 :  x1 + (pSize * 2.4) : y1 + STAFF_SPACE*2 : pSize];
        [DRAWER placeMusicCharCodeAt:CG_QUARTERNOTESTEM : 2 :  x1 + (pSize * 2.9) : y1 + STAFF_SPACE*3 : pSize];
        [DRAWER placeMusicCharCodeAt:CG_QUARTERNOTESTEM : 2 :  x1 + (pSize * 3.4) : y1 + STAFF_SPACE*4 : pSize];
    }
    else {
        [DRAWER placeMusicCharCodeAt:CG_QUARTERNOTE : 1 :  x1 + (pSize * 2) : y1 + STAFF_SPACE : pSize];
        [DRAWER placeMusicCharCodeAt:CG_QUARTERNOTE : 1 :  x1 + (pSize * 2.5) : y1 + STAFF_SPACE*2 : pSize];
        [DRAWER placeMusicCharCodeAt:CG_QUARTERNOTE : 1 :  x1 + (pSize * 3) : y1 + STAFF_SPACE*3 : pSize];
        [DRAWER placeMusicCharCodeAt:CG_QUARTERNOTE : 1 :  x1 + (pSize * 3.5) : y1 + STAFF_SPACE*4 : pSize];
   }
    [DRAWER PSStaffAntialiased:x1 : y1 : x1+(pSize*4.5) :pSize];
    [DRAWER placeMusicCharCodeAt:CG_TREBLECLEF : 1 : x1 + (pSize/12.0) : y1 : pSize];
    [DRAWER PSSlur:x1 + pSize*2.25 : y1- STAFF_SPACE : x1 + pSize*3 : y1-STAFF_SPACE*2 : x1+pSize*3.7 : y1+STAFF_SPACE*1.8 : pSize : pSize * slurT];
    
    [DRAWER PSDrawBeam:x1 + (pSize * 2.3) : y1 + STAFF_SPACE*7.0 : x1 + (pSize * 3.78) : y1 + STAFF_SPACE*9.8 : bHeight];
    [DRAWER drawRLineWithWidth:x1 : y1 : 0.0 : pSize : pSize/36];
    [DRAWER drawRLineWithWidth:x1 + (pSize*4.25) : y1 : 0.0 : pSize : pSize/36];
    font = [NSFont fontWithName:@"Times-Italic" size:(pSize * .667)];
    [font set];
    [DRAWER placeCharAt:cString : x1+(pSize*1.2) : y1+ (pSize * 1.75) : font];
}
/*********************************************************************/

@end
