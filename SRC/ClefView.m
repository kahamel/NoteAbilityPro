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
#define MAX_CLEF 21   // was 17
#define POINT_SIZE 24
#define CLEFXOFFSET (POINT_SIZE / 8)
#define NUMBER_SIZE (POINT_SIZE / 2.4)
#define NUMBER_OFFSET_X (POINT_SIZE * .23)
#define NUMBER_OFFSET_Y (POINT_SIZE * .7)
#define BASS_NUMBER_OFFSET_Y (POINT_SIZE * .4)
#define BASS_NUMBER_OFFSET2_Y (POINT_SIZE * 1.1)
#define BASS_NUMBER_OFFSET_X (POINT_SIZE * .15)
#define BASS_NUMBER_OFFSET2_X (POINT_SIZE * .02)
#define S_NUMBER_SIZE (POINT_SIZE / 2.4)
#define S_NUMBER_OFFSET_X (POINT_SIZE * .23)
#define S_NUMBER_OFFSET2_X (POINT_SIZE * .12)
#define S_NUMBER_OFFSET_Y (POINT_SIZE * 1.35)
#define PERC_DISTANCE (POINT_SIZE / 6)
#define PERC_OFFSET (POINT_SIZE / 4)
#define PERC_WIDTH (POINT_SIZE / 12)
#define PERC_START (POINT_SIZE * .25)
#define PERC_START3 (POINT_SIZE * .125)
#define PERC_HEIGHT3 (POINT_SIZE * .75)
#define PERC2_LWIDTH 1.0
#define PERC2_SCALE 2.5
#define PERC2_WIDTH (POINT_SIZE *.125)
#define PERC2_START (POINT_SIZE *.125)
#define PERC2_HEIGHT (POINT_SIZE *.75)
#define LINEUP (POINT_SIZE *.25)
#define LINEDOWN (POINT_SIZE *-.25)
#define STAFF_START 0.0

enum{TREBLE,ALTO,TENOR,BASS,SOPRANO,TTREBLE,BASSOCT, PERC1, NOCLEF,
    TREBLED,BASSD,FRENCH,CBAR,CALTO,CSOP,BARITONE,BASSO,PERC2,BASSOCTUP,MEDC1, MEDC2, MEDF1, MEDF2, LACH, STRING, TAB, NTREBLE, NBASS, NALTO};

@implementation ClefView


/*************************/
- (id)initWithFrame:(NSRect)frameRect
{
    self = [super initWithFrame:frameRect];
    if (self) {
        clefType = 0;
    }
    return self;
}
/*************************/
- (void)drawClef:sender
{
    int oldType = clefType;
    clefType = [sender intValue];
    if (clefType != oldType) [self display];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];

}
/*************************/
/*************************/
- (void)drawRect:(NSRect)rects
{
    float midX, midY;
    float x1, y1;
#ifdef _OSX_
    NSBezierPath *path;
#endif
    [[NSColor whiteColor] set];
    NSRectFill([self bounds]);
    [[NSColor blackColor] set];
    NSFrameRect([self bounds]);
    [DRAWER setMusicFont:POINT_SIZE];
    midX = NSMidX([self bounds]);
    midY = NSMidY([self bounds]);
    
    [DRAWER PSStaff:STAFF_START :midY-(POINT_SIZE/2) :self.bounds.size.width  :POINT_SIZE];
    x1 = (midX-POINT_SIZE) + CLEFXOFFSET;
    y1 = (midY-(POINT_SIZE/2));
    switch(clefType) {
           case TREBLE:     [DRAWER placeMusicCharCodeAt:CG_TREBLECLEF :1 :x1 :y1 :POINT_SIZE]; break;
            case ALTO:    [DRAWER placeMusicCharCodeAt:CG_ALTOCLEF :1 :x1 :y1 :POINT_SIZE]; break;
            case TENOR:    [DRAWER placeMusicCharCodeAt:CG_ALTOCLEF :1 :x1 :y1+LINEUP :POINT_SIZE]; break;
            case BASS: [DRAWER placeMusicCharCodeAt:CG_BASSCLEF :1 :x1 :y1 :POINT_SIZE]; break;
            case SOPRANO:  [DRAWER placeMusicCharCodeAt:CG_TREBLECLEF :1 :x1 :y1 :POINT_SIZE];
                    [DRAWER placeCharAt:"8" :x1 + S_NUMBER_OFFSET_X :y1 + S_NUMBER_OFFSET_Y :[NSFont fontWithName:@"Times-Italic" size:S_NUMBER_SIZE]]; break;
            case TTREBLE:    [DRAWER placeMusicCharCodeAt:CG_TREBLECLEF :1 :x1 :y1 :POINT_SIZE];
                [DRAWER placeCharAt:"8" :x1 + NUMBER_OFFSET_X :y1 - NUMBER_OFFSET_Y :[NSFont fontWithName:@"Times-Italic" size:NUMBER_SIZE]]; break;
            case BASSOCT:    [DRAWER placeMusicCharCodeAt:CG_BASSCLEF :1 :x1 :y1 :POINT_SIZE];
                  [DRAWER placeCharAt:"8" :x1 + BASS_NUMBER_OFFSET_X :y1 - BASS_NUMBER_OFFSET_Y :[NSFont fontWithName:@"Times-Italic" size:NUMBER_SIZE]]; break;
            case PERC1:
            
                path = [NSBezierPath bezierPath];
                [path setLineWidth:PERC_WIDTH];
                [path moveToPoint:CGPointMake(x1 + PERC_OFFSET,y1 + PERC_START3)];
                [path lineToPoint:CGPointMake(x1 + PERC_OFFSET, y1 + PERC_START3 + PERC_HEIGHT3)];
                [path moveToPoint:CGPointMake(x1 + PERC_OFFSET + PERC_DISTANCE, y1 + PERC_START3)];
                [path lineToPoint:CGPointMake(x1 + PERC_OFFSET + PERC_DISTANCE, y1 + PERC_START3 + PERC_HEIGHT3)];
                [path stroke];
                break;
                
            case NOCLEF: break;
            case TREBLED: [DRAWER placeMusicCharCodeAt:CG_TREBLECLEF :1 :x1 :y1 :POINT_SIZE];
                [DRAWER placeCharAt:"15" :x1 + S_NUMBER_OFFSET2_X :y1 + S_NUMBER_OFFSET_Y :[NSFont fontWithName:@"Times-Italic" size:S_NUMBER_SIZE]]; break;
            case BASSD: [DRAWER placeMusicCharCodeAt:CG_BASSCLEF :1 :x1 :y1 :POINT_SIZE];
                [DRAWER placeCharAt:"15" :x1 + BASS_NUMBER_OFFSET2_X :y1 - BASS_NUMBER_OFFSET_Y :[NSFont fontWithName:@"Times-Italic" size:S_NUMBER_SIZE]]; break;
            case FRENCH: [DRAWER placeMusicCharCodeAt:CG_TREBLECLEF :1 :x1 :y1 + LINEDOWN :POINT_SIZE];break;
            case CBAR: [DRAWER placeMusicCharCodeAt:CG_ALTOCLEF :1 :x1 :y1 + LINEUP + LINEUP :POINT_SIZE]; break;
            case CALTO: [DRAWER placeMusicCharCodeAt:CG_ALTOCLEF :1 :x1 :y1 + LINEDOWN :POINT_SIZE]; break;
            case CSOP: [DRAWER placeMusicCharCodeAt:CG_ALTOCLEF :1 :x1 :y1 + LINEDOWN + LINEDOWN :POINT_SIZE]; break;
            case BARITONE: [DRAWER placeMusicCharCodeAt:CG_BASSCLEF :1 :x1 :y1 + LINEDOWN :POINT_SIZE]; break;
            case BASSO: [DRAWER placeMusicCharCodeAt:CG_BASSCLEF :1 :x1 :y1 + LINEUP :POINT_SIZE]; break;
            case PERC2:
               
                path = [NSBezierPath bezierPath];
                [path setLineWidth:PERC2_LWIDTH];
                float nextX = x1 + PERC_OFFSET;
                float nextY = y1 + PERC2_START;
                [path moveToPoint:CGPointMake(nextX, nextY)];
                nextX +=  PERC2_WIDTH;
                [path lineToPoint:CGPointMake(nextX, nextY)];
                nextY +=  PERC2_HEIGHT;
                [path lineToPoint:CGPointMake(nextX, nextY)];
                nextX +=  -PERC2_WIDTH;
                [path lineToPoint:CGPointMake(nextX, nextY)];
                nextY +=  -PERC2_HEIGHT;
                [path lineToPoint:CGPointMake(nextX, nextY)];
                [path closePath];
                [path stroke];

                break;
            case BASSOCTUP:
                [DRAWER placeMusicCharCodeAt:CG_BASSCLEF :1 :x1 :y1 :POINT_SIZE];
                [DRAWER placeCharAt:"8" :x1 + BASS_NUMBER_OFFSET_X :y1 + BASS_NUMBER_OFFSET2_Y :[NSFont fontWithName:@"Times-Italic" size:S_NUMBER_SIZE]]; break;
            case MEDC1:
                 [DRAWER PSMedCClef:x1 + (POINT_SIZE * .4) :y1  + (LINEUP * 2.0) :POINT_SIZE ]; break;
            case MEDC2:
                [DRAWER PSMedCClef:x1 + (POINT_SIZE * .4) :y1 + (LINEUP * 3.0) :POINT_SIZE ]; break;
            case MEDF1:
                [DRAWER PSMedFClef:x1 + (POINT_SIZE * .4) :y1 + (LINEUP * 2.0) :POINT_SIZE ]; break;
            case MEDF2:
                [DRAWER PSMedFClef:x1 + (POINT_SIZE * .4) :y1 + (LINEUP * 3.0) :POINT_SIZE ]; break;
            case LACH:
                [DRAWER PSLachenClef:x1 :y1 :POINT_SIZE]; break;
            case STRING:
               [DRAWER PSStringClef:x1 :y1 :POINT_SIZE]; break;
            case TAB:
                [DRAWER PSTabClef:x1 :y1 :POINT_SIZE]; break;
            case NTREBLE:
                [DRAWER setMusicFont:POINT_SIZE * .667];
                [DRAWER placeMusicCharCodeAt:CG_TREBLECLEF :1 :x1 :y1 + POINT_SIZE * .125 :POINT_SIZE * .667]; break;
            case NALTO:
                [DRAWER setMusicFont:POINT_SIZE * .667];
                [DRAWER placeMusicCharCodeAt:CG_ALTOCLEF :1 :x1 :y1 + POINT_SIZE * .167 :POINT_SIZE * .667]; break;
            case NBASS:
                [DRAWER setMusicFont:POINT_SIZE * .667];
                [DRAWER placeMusicCharCodeAt:CG_BASSCLEF :1 :x1 :y1 + POINT_SIZE * .25 :POINT_SIZE * .667]; break;
            default: break;
        }
}
/*************************/
@end
