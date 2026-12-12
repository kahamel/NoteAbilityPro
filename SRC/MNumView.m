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

@implementation MNumView

static float centreY = 35.0;
static float centreX = 45.0;
static char *const pNum = "15";
#define SPACE_V ([font pointSize] * .25)
#define SPACE_H ([font pointSize] * .25)
#define HALF 2
#define DOUBLE 2
#define WIDTH_MULT 1.5
#define FONT_HEIGHT_MULT .75
#define CIRCLE_DIV 2.75
#define FULL_CIRCLE 360
#define PSIZE 24.0
#define STAFF_SPACE 3.0
#define STAFF_X 10.0
#define BL_HEIGHT 23.0
#define LW_DIV 24

/*************************/
- (id)initWithFrame:(NSRect)frameRect
{
    self = [super initWithFrame:frameRect];
    if (self) {
        font = [[NSFontManager new] fontWithFamily:@"Helvetica" traits:NSItalicFontMask weight:0 size:10];
        style = 0;
        distance = DEFAULT_DISTANCE;
        location = OVER_BARLINE;
        which = SYSTEM_START;
        above = YES;
        below = NO;
        hOffset = 0;
        numberType = REGULAR_MNUMBER;
    }
    return self;
}
/*************************/
- (void)drawMNumber:sender
{
//    font = [CONTROLLER measureNumberFont];
    style = [CONTROLLER mNumStyle];
    distance = [[CONTROLLER distanceOutlet] intValue];
    location = [CONTROLLER mNumLocation];
    [self calcPosition];
    which = [CONTROLLER mNumWhich];
    hOffset = [CONTROLLER horizontalOffset];
	numberType = [CONTROLLER mNumType];
    [self display];
}
/*************************/
- (void)calcPosition
{
    id matrix = [CONTROLLER aboveSystemOutlet];
    above = NO;
    below = NO;
    if ([(NSButton *)[matrix cellAtRow:MNUM_ABOVE column:0] state]) {
        above = YES;
    }
    if ([(NSButton *)[matrix cellAtRow:MNUM_BELOW column:0] state]) {
        below = YES;
    }
    if ([(NSButton *)[matrix cellAtRow:MNUM_ALL column:0] state]) {
        above = YES;
    }
    if ([(NSButton *)[matrix cellAtRow:MNUMABOVE1 column:0] state]) {
        above = YES;
    }
    if ([(NSButton *)[matrix cellAtRow:MNUMABOVE2 column:0] state]) {
        above = YES;
    }
}
/*************************/
- (void)drawRect:(NSRect)rects
{
    NSFont *localFont = [CONTROLLER measureNumberFont];
    float horOff = hOffset * STAFF_SPACE;
    float thewidth = [CONTROLLER widthOfString:localFont :[NSString stringWithCString:pNum encoding:NSUTF8StringEncoding]];
    float x1 = centreX - (thewidth / HALF) + horOff;
    float y1 = centreY;
    
    float width = thewidth + ([localFont pointSize] * .5);
    NSRect aRect;
    float pSize = [localFont pointSize];
#ifdef NA_VERSION_3
    float xPos = x1;
#elif NA_VERSION_2
    float xPos = x1;
#else
    float xPos = x1 - (pSize * .1);
#endif
	float yPos = y1;
   [[NSColor whiteColor] set];
    NSRectFill([self bounds]);
    [[NSColor blackColor] set];
    NSFrameRect([self bounds]);
    [self drawStaff];
    if ((above || below) && which) {
		width = pSize * WIDTH_MULT;
        [localFont set];
		if (numberType == REGULAR_MNUMBER) [DRAWER placeCharAt:(char *)pNum :xPos :yPos :localFont];
		else {
			width += (pSize * .2);
			xPos -= (pSize * .1);
			[DRAWER placeCharAt:(char *)"15\"" :xPos :yPos :localFont];
		}
        switch (style) {
            case PLAIN: break;
            case BOXED:
                aRect = NSMakeRect(centreX - (width / HALF) + horOff, y1 - SPACE_H,
                                   width, pSize + SPACE_H);
                NSFrameRectWithWidth(aRect, pSize / LW_DIV);
                break;
            case CIRCLED:
                [DRAWER PSFrameOval:centreX - (width / HALF) + horOff :y1 - (pSize / CIRCLE_DIV) :width :width :pSize / LW_DIV];
                break;
        }
    }
}
/*************************/
- (void)drawStaff
{
    float staffY;
    [DRAWER setMusicFont:PSIZE];
    if ((below) && (!above))
        staffY = centreY + (12.0 * FONT_HEIGHT_MULT) + (distance * STAFF_SPACE);
    else staffY = centreY - ((distance * STAFF_SPACE) + PSIZE);
    [DRAWER PSStaff:STAFF_X :staffY :STAFF_X+(PSIZE*3) :PSIZE];
    if (!location) {
        [DRAWER drawLineWithWidth:centreX :staffY :centreX :staffY+BL_HEIGHT :1.0];
    }
}
/*************************/
@end
