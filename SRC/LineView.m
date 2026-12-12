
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
#import "LineView.h"

@implementation LineView

static int reorderedArray [NUM_LINE_TYPES] =
{
    NORMAL_LINE, ARROW, DOUBLE_ARROW, GLISS_LINE, GLISS_ARROW, BRACKET_SINGLE,
    BRACKET_ABOVE, BRACKET_BELOW, TUPLET_ABOVE, TUPLET_BELOW,  BRACKET_SINGLE_UP, BRACKET_SINGLE_LEFT,
    EVAN_ABOVE,  EVAN_BELOW, FIRST_END, SECOND_END, NO_END, OTHER_END,
    EIGHT_ABOVE, EIGHT_BELOW, FIFTEEN_ABOVE, FIFTEEN_BELOW,
    PED_DOWN_UP, PED_START, PED_END, PED_MID_END, PED_MID_ARROW,
    SQUIGGLE1, SQUIGGLE2, SQUIGGLE3, SQUIGGLE4, SQUIGGLE5, SQUIGGLE6 };

/************************/
- (id)initWithFrame:(NSRect)frameRect
{
    self = [super initWithFrame:frameRect];
    if (self) {
        lineType = 0;
        lineThickness = 1.0;
    }
    return self;
}
/************************/
- (void)setLineType:(id)sender
{
    lineType = reorderedArray[[sender intValue]];
    [self display];
}
/************************/
- (void)changeLineThickness:(id)sender
{
    float rounded;
	if ([sender isKindOfClass:[NSSlider class]]) rounded = ((float)[sender intValue]) / 4.0;
	else rounded = [sender floatValue];
    lineThickness = rounded;
    [thicknessOutlet setFloatValue:rounded];
    [self display];
}
/************************/
- (void)update:sender
{
	[self display];
}
/************************/
- (void)drawRect:(NSRect)rect
{
    float xPos1, yPos1, xPos2, yPos2;
    yPos1 = NSMidY([self bounds]);
    xPos2 = NSMidX([self bounds]) - 7.0;
    [[NSColor whiteColor] set];
    NSRectFill([self bounds]);
    [[NSColor blackColor] set];
    NSFrameRectWithWidth([self bounds], 1.0);
    xPos1 = 10.0;
    yPos2 = yPos1;
    [self drawTheLine:lineType :xPos1 :yPos1 :xPos2 :yPos2];
    xPos1 = xPos2 + 7.0;
    xPos2 = NSMaxX([self bounds]) - 10.0;
    if (lineType == FIRST_END || lineType == SECOND_END ||
    	lineType == NO_END || lineType == OTHER_END) {}
    else {
        yPos1 -= 7.0;
        yPos2 += 7.0;
    }
    [self drawTheLine:lineType :xPos1 :yPos1 :xPos2 :yPos2];
}
/*********************************/
- (void)drawTheLine:(int)type :(float)x1 :(float)y1 :(float)x2 :(float)y2
{
    float pointSize = 24.0;
    float lineWidth = lineThickness;
    NSInteger dashType =[dashOutlet selectedTag];
    [[NSColor blackColor] set];
    if (dashType == 1) [DRAWER PSSetDotted:pointSize];
    if (dashType == 2) [DRAWER PSSetDotted:pointSize / 2];
    if (dashType == 3) [DRAWER PSSetDotted:pointSize * 2];
    switch(lineType) {
        case NORMAL_LINE:
            [DRAWER drawLineWithWidth:x1 :y1 :x2 :y2 :lineWidth]; break;
        case ARROW:
            [DRAWER PSArrowLine:x1 :y1 :x2 :y2 :pointSize :lineWidth]; break;
        case DOUBLE_ARROW:
            [DRAWER PSDoubleArrowLine:x1 :y1 :x2 :y2 :pointSize :lineWidth]; break;
        case BRACKET_SINGLE:
            [DRAWER PSBracketSingle:x1 :y1 :x2 :y2 :pointSize :lineWidth]; break;
        case BRACKET_SINGLE_LEFT:
            [DRAWER PSBracketSingleLeft:x1 :y1 :x2 :y2 :pointSize :lineWidth]; break;
        case BRACKET_ABOVE:
            [DRAWER PSBracketAbove:x1 :y1 :x2 :y2 :pointSize :lineWidth]; break;
        case BRACKET_BELOW:
            [DRAWER PSBracketBelow:x1 :y1 :x2 :y2 :pointSize :lineWidth]; break;
        case TUPLET_ABOVE:
            [DRAWER PSTupletAbove:x1 :y1 :x2 :y2 :pointSize :lineWidth]; break;
        case TUPLET_BELOW:
            [DRAWER PSTupletBelow:x1 :y1 :x2 :y2 :pointSize :lineWidth]; break;
        case GLISS_LINE:
            [DRAWER PSGliss:x1 :y1 :x2 :y2 :pointSize :[DRAWER musicFont]]; break;
        case PED_DOWN_UP:
            [DRAWER PSPianoDownUp:x1 :y1 :x2 :y2 :pointSize :lineWidth]; break;
        case PED_START:
            [DRAWER PSPianoStart:x1 :y1 :x2 :y2 :pointSize :lineWidth]; break;
        case PED_END:
            [DRAWER PSPianoEnd:x1 :y1 :x2 :y2 :pointSize :lineWidth]; break;
        case PED_MID_END:
            [DRAWER PSPianoMidEnd:x1 :y1 :x2 :y2 :pointSize :lineWidth]; break;
        case FIRST_END:
            [DRAWER PSFirstEnding:x1 :y1 :x2 :pointSize :lineWidth]; break;
        case SECOND_END:
            [DRAWER PSSecondEnding:x1 :y1 :x2 :pointSize :lineWidth]; break;
        case NO_END:
            [DRAWER PSNoEnding:x1 :y1 :x2 :pointSize :lineWidth]; break;
        case BRACKET_SINGLE_UP:
            [DRAWER PSBracketSingleUp:x1 :y1 :x2 :y2 :pointSize :lineWidth]; break;
        case EVAN_ABOVE:
            [DRAWER PSEvanAbove:x1 :y1 :x2 :y2 :pointSize :lineWidth]; break;
        case GLISS_ARROW:
            [DRAWER PSGlissArrow:x1 :y1 :x2 :y2 :pointSize :[DRAWER musicFont]]; break;
        case EVAN_BELOW:
            [DRAWER PSEvanBelow:x1 :y1 :x2 :y2 :pointSize :lineWidth]; break;
        case OTHER_END:
            [DRAWER PSOtherEnding:x1 :y1 :x2 :pointSize :lineWidth]; break;
        case EIGHT_ABOVE:
            [DRAWER PSOctavaAbove:x1 :y1 :x2 :pointSize :[DRAWER musicFont]]; break;
        case EIGHT_BELOW:
            [DRAWER PSOctavaBelow:x1 :y1 :x2 :pointSize :[DRAWER musicFont]]; break;
        case FIFTEEN_ABOVE:
            [DRAWER PSFifteenAbove:x1 :y1 :x2 :pointSize :[DRAWER musicFont]]; break;
        case FIFTEEN_BELOW:
            [DRAWER PSFifteenBelow:x1 :y1 :x2 :pointSize :[DRAWER musicFont]]; break;
        case SQUIGGLE1:
        case SQUIGGLE2:
        case SQUIGGLE3:
        case SQUIGGLE4:
        case SQUIGGLE5:
        case SQUIGGLE6:
             [DRAWER PSSquiggle:x1 :y1 :x2 :y2 :pointSize :lineWidth :lineType]; break;

    }
    if (dashType != 0) [DRAWER PSSetSolid:pointSize];
}

@end
