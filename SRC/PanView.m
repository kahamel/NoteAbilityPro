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

#import "PanView.h"
#import "Utilities.h"

#define PAN_WIDTH 40.0
#define PAN_HEIGHT 40.0
#define PAN_XMAX 44.0
#define PAN_YMAX 44.0
#define PAN_XMIN 4.0
#define PAN_YMIN 4.0
#define PAN_MID 24.0
#define PAN_SUB 3.0
static NSPoint origin = {0.0, 0.0};

@implementation PanView
/***************************/
/***************************/

- (id)initWithFrame:(NSRect)frameRect
{
	if ((self = [super initWithFrame:frameRect]) != nil) {
		xPos = PAN_MID;
		yPos = PAN_YMAX;
		zPos = 0.0;
		backgroundImage = [NSImage imageNamed:@"panBackground.tiff"];
		foregroundImage = [NSImage imageNamed:@"miniButtonH.tiff"];
	}
	return self;
}
/***************************/
- (void)setHeight:(id)sender
{
	zPos = [sender floatValue];
	[panBTOutlet setFloatValue:zPos];
}
/***************************/
- (void)drawRect:(NSRect)rect
{
	NSPoint spot = NSMakePoint(xPos-PAN_SUB, yPos-PAN_SUB);
    [backgroundImage drawAtPoint:origin fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0];
    [foregroundImage drawAtPoint:spot fromRect:NSZeroRect operation:NSCompositingOperationSourceAtop fraction:1.0];
}
/***************************/
- (void)mouseDown:(NSEvent *)theEvent
{
    NSPoint currentPos;
    NSEvent *nextEvent;
    BOOL waiting = YES;
	int checkMask = (NSEventMaskLeftMouseDragged | NSEventMaskLeftMouseUp);
	currentPos = [theEvent locationInWindow];
	currentPos = [self convertPoint:currentPos fromView:nil];
	[self constrainPoint:&currentPos];
	xPos = currentPos.x;
	yPos = currentPos.y;	
	[self display];
	[self update];
	while (waiting) {
		nextEvent = [[self window] nextEventMatchingMask:checkMask];
		waiting = ([nextEvent type] != NSEventTypeLeftMouseUp);
		if (waiting) {
			currentPos = [nextEvent locationInWindow];
			currentPos = [self convertPoint:currentPos fromView:nil];
			[self constrainPoint:&currentPos];
			xPos = currentPos.x;
			yPos = currentPos.y;
			[self display];
			[self update];
		}
	}
}
/***************************/
- (BOOL)acceptsFirstResponder
{
	return YES;
}
/***************************/
- (void)update
{	
	[panLROutlet setStringValue:[NSString stringWithFormat:@"%.2f", ((xPos - PAN_XMIN) / PAN_WIDTH)]];
	[panFBOutlet setStringValue:[NSString stringWithFormat:@"%.2f", ((PAN_YMAX - yPos) / PAN_HEIGHT)]];
}
/***************************/
- (void)constrainPoint:(NSPoint *)pos
{
	if (pos->x < PAN_XMIN) pos->x = PAN_XMIN;
	if (pos->x > PAN_XMAX) pos->x = PAN_XMAX;
	if (pos->y < PAN_YMIN) pos->y = PAN_YMIN;
	if (pos->y > PAN_YMAX) pos->y = PAN_YMAX;
}
/***************************/
- (void)dealloc
{
}
/***************************/
@end
