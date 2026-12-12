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
/*****************************************/
@implementation MTSView
/*****************************************/
#define POINT_SIZE 32.0
#define STEP (POINT_SIZE/4)
#define MOVE_NUM1 -4.0
#define MOVE_NUM2 -8.0
#define MOVE_DENOM1 -4.0
#define MOVE_DENOM2 -8.0
#define CUT_OFFSET 4.0
/*****************************************/
static int num = 4;
static int denom = 4;
static int num2 = 4;
static int denom2 = 4;
static int num3 = 4;
static int denom3 = 4;
static float ts1Pos = 20.0;
static float ts2Pos = 50.0;
static float ts3Pos = 80.0;
float midY;
/*****************************************/
- (void)setInitialValues:(int)initNum :(int)initDenom
{
    int val = initNum;
    [check3Outlet setState:NO];
    [check2Outlet setState:NO];
    [numerator2Outlet setEnabled:NO];
    [denominator2Outlet setEnabled:NO];
    [numerator3Outlet setEnabled:NO];
    [denominator3Outlet setEnabled:NO];
    if (val > TSTHREE_MULT) {
        num3 = val / TSTHREE_MULT;
        val = val % TSTHREE_MULT;
        [check3Outlet setState:YES];
        [numerator3Outlet setEnabled:YES];
        [denominator3Outlet setEnabled:YES];
        [numerator3Outlet setIntValue:num3];
    }
    if (val >= TSTWO_MULT) {
        num2 = val / TSTWO_MULT;
        val = val % TSTWO_MULT;
        [check2Outlet setState:YES];
        [numerator2Outlet setEnabled:YES];
        [denominator2Outlet setEnabled:YES];
        [numerator2Outlet setIntValue:num2];
    }
    num = val;
    [numSlider1 setIntValue:num];
    val = initDenom;
    if (val >= TSTHREE_MULT) {
        denom3 = val / TSTHREE_MULT;
        val = val % TSTHREE_MULT;
        [denominator3Outlet setIntValue:denomSlider(denom3)];
   }
    if (val >= TSTWO_MULT) {
        denom2 = val / TSTWO_MULT;
        val = val % TSTWO_MULT;
        [denominator2Outlet setIntValue:denomSlider(denom2)];
    }
    denom = val;
    [denominatorOutlet setIntValue:denomSlider(denom)];
}
/*****************************************/
- (void)setCheck:(id)sender
{
    if ([(NSButton *)sender tag] == 2) {
        if ([(NSButton *)check2Outlet state]) {
            [numerator3Outlet setEnabled:[(NSButton *)sender state]];
            [denominator3Outlet setEnabled:[(NSButton *)sender state]];
        }
        else [check3Outlet setState:NO];	// turn it off
    }
    else if ([(NSButton *)sender tag] == 1) {
        if (![(NSButton *)sender state]) {
            [numerator3Outlet setEnabled:NO];
            [denominator3Outlet setEnabled:NO];
            [check3Outlet setState:NO];
            [numerator2Outlet setEnabled:NO];
            [denominator2Outlet setEnabled:NO];
        }
        else {
            [numerator2Outlet setEnabled:YES];
            [denominator2Outlet setEnabled:YES];        
        }
    }
    [self display];
}
/*****************************************/
- (void)drawTS:sender
{
    num = [numeratorOutlet intValue];
    denom = (int)(pow (2.0,(double)[denominatorOutlet intValue]));
    num2 = [numerator2Outlet intValue];
    denom2 = (int)(pow (2.0,(double)[denominator2Outlet intValue]));
    num3 = [numerator3Outlet intValue];
    denom3 = (int)(pow (2.0,(double)[denominator3Outlet intValue]));
    [self display];
}
/*****************************************/
#define STAFF_START 0.0
#define PLUS1X 32.0
#define PLUS2X 62.0
#define PLUSY_OFFSET 5.0
#define PLUSSIZE 18.0

- (void)drawRect:(NSRect)rects
{
    [[NSColor whiteColor] set];
    NSRectFill([self bounds]);
    [[NSColor blackColor] set];
    NSFrameRectWithWidth([self bounds], 1.0);
    [DRAWER setMusicFont:POINT_SIZE];
    midY = NSMidY([self bounds]);
    [DRAWER PSStaff:STAFF_START : midY-(POINT_SIZE/2) : STAFF_START+(POINT_SIZE*3) : POINT_SIZE];

    [self drawTimeSigAt:num :denom :ts1Pos];
    if ([(NSButton *)check2Outlet state]) {
        [DRAWER placeCharAt:"+" : PLUS1X : midY-PLUSY_OFFSET : [NSFont fontWithName:@"Helvetica-Bold" size:PLUSSIZE]];
        [DRAWER setMusicFont:POINT_SIZE];
        [self drawTimeSigAt:num2 :denom2 :ts2Pos];
    }
    if ([(NSButton *)check3Outlet state]) {
        [DRAWER placeCharAt:"+" : PLUS2X : midY-PLUSY_OFFSET :[NSFont fontWithName:@"Helvetica-Bold" size:PLUSSIZE]];
        [DRAWER setMusicFont:POINT_SIZE];
        [self drawTimeSigAt:num3 :denom3 :ts3Pos];
    }
}
/************************************/
- (void)drawTimeSigAt:(int)n :(int)d :(float)x
{
    float xPos = x;
    float yPos = midY;
    if (n == CUT_CODE) [self drawCutAt:x];
    else if (n == COMMON_CODE) [self drawCommonAt:x];
    else {
        [DRAWER PSDrawTS:xPos :yPos :n :d :POINT_SIZE :0];
    }
}
/************************************/
- (void)drawCutAt:(float)x
{
    [DRAWER placeMusicCharCodeAt:CG_CUTTIME : 1 : x - CUT_OFFSET : midY : POINT_SIZE];
}
/************************************/
- (void)drawCommonAt:(float)x
{
    [DRAWER placeMusicCharCodeAt:CG_COMMONTIME : 1 : x - CUT_OFFSET : midY : POINT_SIZE];
}
/************************************/
- (int)numerator
{
    int value = num;
    if ([(NSButton *)check2Outlet state]) value += (num2 * TSTWO_MULT);
    if ([(NSButton *)check3Outlet state]) value += (num3 * TSTHREE_MULT);
    return value;
}
/************************************/
- (int)denominator
{
    int value = denom;
    if ([(NSButton *)check2Outlet state]) value += (denom2 * TSTWO_MULT);
    if ([(NSButton *)check3Outlet state]) value += (denom3 * TSTHREE_MULT);
    return value;
}
/************************************/
@end
