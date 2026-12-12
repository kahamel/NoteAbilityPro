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
#import "TS2View.h"


@implementation TS2View

#define POINT_SIZE 32.0
#define STEP (POINT_SIZE/4)
#define MOVE_NUM1 -4.0
#define MOVE_NUM2 -8.0
#define MOVE_DENOM1 -4.0
#define MOVE_DENOM2 -8.0

#define CUT_OFFSET 4.0

static int num = 4;
static int denom = 4;
static float midX,midY;
/************************************/
- (void)setInitialValues:(int)initNum :(int)initDenom
{
    num = initNum;
    denom = initDenom;
    [numSlider1 setIntValue:num];
    [denomSlider1 setIntValue:denom];
}
/************************************/
- (void)drawTS:sender
{
    num = [numeratorOutlet intValue];
    denom = [denominatorOutlet intValue];
    [self display];
}
/************************************/
- (void)drawRect:(NSRect)rects
{
    [[NSColor whiteColor] set];
    NSRectFill([self bounds]);
    [[NSColor blackColor] set];
    NSFrameRectWithWidth([self bounds], 1.0);
    [DRAWER setMusicFont:POINT_SIZE];
    midX = NSMidX([self bounds]);
    midY = NSMidY([self bounds]);
    [DRAWER PSStaff:midX-POINT_SIZE :midY-(POINT_SIZE/2) :midX+POINT_SIZE :POINT_SIZE];
    [self drawTimeSig];
}
/************************************/
- (void)drawTimeSig
{
//    char string[8];
    float xPos = midX;
    float yPos = midY;
    [DRAWER PSDrawTS:xPos: yPos : num : denom : POINT_SIZE :0];
}
/************************************/
- (int)numerator
{
    return num;
}
/************************************/
- (int)denominator
{
    return denom;
}
/************************************/
@end
