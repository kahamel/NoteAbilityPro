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
#import "ButtonView.h"
#import "InspectorView.h"
/*******************************/
@implementation ButtonView
/*******************************/
#define BUTTON_WIDTH 23.0
#define VISIBLE_BUTTONS 7
#define MAX_BUTTONS 20
/*******************************/
- (id)initWithFrame:(NSRect)frameRect
{
    buttonPosition = 0;
    self = [super initWithFrame:frameRect];
    return self;


}
/*******************************/
- (void)awakeFromNib
{
    [arrowLeft setContinuous:YES];
    [arrowRight setContinuous:YES];
}
/*******************************/
- (void)drawRect:(NSRect)rect
{
    [[NSColor darkGrayColor] set];
    NSFrameRect([self bounds]);
    [super drawRect:rect];
}
/*******************************/
- (IBAction)shiftLeft:(id)sender
{
     if (buttonPosition > 0) {
        buttonPosition--;
        [self translateOriginToPoint:NSMakePoint(BUTTON_WIDTH, 0.0)];
        [self display];        
    }
    [self checkArrows];
//    [inspectorView unRollAllButtons];
}
/*******************************/
- (IBAction)shiftRight:(id)sender
{
    int max = [inspectorView activeButtons] - VISIBLE_BUTTONS;
    if (buttonPosition < max) {
        buttonPosition++;
        [self translateOriginToPoint:NSMakePoint(-BUTTON_WIDTH, 0.0)];
        [self display];
    }
    [self checkArrows];
//    [inspectorView unRollAllButtons];
}
/*******************************/
- (void)checkArrows
{
    int max;
    if (buttonPosition <= 0) [arrowLeft setEnabled:NO];
    else [arrowLeft setEnabled:YES];
    max = [inspectorView activeButtons] - VISIBLE_BUTTONS;
    if (buttonPosition < max) [arrowRight setEnabled:YES];
    else [arrowRight setEnabled:NO];
}
/*******************************/
@end
