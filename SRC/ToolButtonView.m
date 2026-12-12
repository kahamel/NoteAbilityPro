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

#import "ToolButtonView.h"
/*******************************/
@implementation ToolButtonView
/*******************************/
#define BUTTON_WIDTH 25.0
#define VISIBLE_BUTTONS 8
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
//put the index in first location
- (void)scrollToVisible:(int)buttonIndex
{
	int change = 0;
	float trans = 0.0;
//	NSLog(@"scrollToVisible %d\n", buttonIndex);
	if (buttonIndex < 0) buttonIndex = 0;
	if (buttonIndex > MAX_BUTTONS - VISIBLE_BUTTONS)
		buttonIndex = MAX_BUTTONS - VISIBLE_BUTTONS;
	if (change) {
		change = buttonPosition - buttonIndex;
		trans = BUTTON_WIDTH * change;
		buttonPosition = buttonIndex;
        [self translateOriginToPoint:NSMakePoint(trans, 0.0)];
        [self display];        
    }
    [self checkArrows];	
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
//    int max = [inspectorView activeButtons] - VISIBLE_BUTTONS;
    int max = MAX_BUTTONS - VISIBLE_BUTTONS;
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
    max = MAX_BUTTONS - VISIBLE_BUTTONS;
    if (buttonPosition < max) [arrowRight setEnabled:YES];
    else [arrowRight setEnabled:NO];
}
/*******************************/
@end
