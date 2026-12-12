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

#import "MetronomeView.h"
#import "TransportController.h"
#import "NWAll.h"

@implementation MetronomeView
/**********************************/
- (id)initWithFrame:(NSRect)frameRect
{
	if ((self = [super initWithFrame:frameRect]) != nil) {
		tempo = 60.0;
		centreTempo = 60.0;
		xPos = 150.0;
		// Add initialization code here
	}
	return self;
}
/**********************************/
- (float)calcTempoFromXPos:(float)pos
{
	if (pos >= 140 && pos <= 160) return centreTempo;
	else if (pos < 140 && pos >= 100) return centreTempo - ((140.0 - pos) * 0.25);
	else if (pos < 100 && pos >= 60) return (centreTempo - 10.0) - (100.0 - pos);
	else if (pos < 60) return (centreTempo - 50.0) - ((60.0 - pos) * 2);
	else if (pos > 160 && pos <= 200) return centreTempo + ((pos - 160.0) * 0.25);
	else if (pos > 200 && pos <= 240) return (centreTempo + 10.0) + (pos - 200.0);
	else if (pos >= 240) return (centreTempo + 50.0) + ((pos - 240.0) * 2);
	return centreTempo;
}
/**********************************/
- (float)calcXFromTempo:(float)tValue
{
	if (tValue == centreTempo) return 150.0;
	if (tValue < centreTempo) {
		if (tValue >= centreTempo - 10.0)
			return 140.0 - ((centreTempo - tValue) * 4);
		else if (tValue >= centreTempo - 50.0)
			return 100.0 - ((centreTempo - 10.0) - tValue);
		else return 60.0 - ((centreTempo - 50.0) - tValue) / 2;
	}
	else {
		if (tValue <= centreTempo + 10.0)
			return 160.0 + ((tValue - centreTempo) * 4);
		if (tValue <= centreTempo + 50.0)
			return 200.0 + (tValue - (centreTempo + 10.0));
		else return 240.0 + ((tValue - (centreTempo + 50.0)) / 2);
	}
	return 150.0;
}
/**********************************/
- (void)mouseDown:(NSEvent *)event
{
    NSPoint mLoc = [event locationInWindow];
	mLoc = [self convertPoint:mLoc fromView:nil];
	[self setMetronomeTempo:[self calcTempoFromXPos:mLoc.x]];
	[transportControl updateFromMetronomeView:tempo];
	[self display];
}
/**********************************/
static NSRect aRect = {{140.0, 0.0}, {20.0, 32.0}};
static NSRect bRect = {{100.0, 0.0}, {40.0, 32.0}};
static NSRect cRect = {{160.0, 0.0}, {40.0, 32.0}};
static NSRect dRect = {{60.0, 0.0}, {40.0, 32.0}};
static NSRect eRect = {{200.0, 0.0}, {40.0, 32.0}};
- (void)drawRect:(NSRect)rect
{
	register int i;
	NSBezierPath *path = [NSBezierPath bezierPath];
	NSRect tRect = NSMakeRect(xPos - 5.0, 11.0, 10.0, 10.0);
    [[NSColor whiteColor] set];
    NSRectFill([self bounds]);
    [[NSColor redColor] set];
    NSRectFill(aRect);
    [[NSColor orangeColor] set];
    NSRectFill(bRect);
    NSRectFill(cRect);
	[[NSColor yellowColor] set];
    NSRectFill(dRect);
    NSRectFill(eRect);
    [[NSColor blackColor] set];
    NSFrameRectWithWidth([self bounds], 1.0);
	for (i = 20; i < 300; i += 20) {
		[path moveToPoint:NSMakePoint(i, 0.0)];
		[path lineToPoint:NSMakePoint(i, 32.0)];
	}
	[path setLineWidth:0.5];
	[path stroke];
	
    [DRAWER PSFillOval:tRect.origin.x :tRect.origin.y :tRect.size.width :tRect.size.height];
}
/**********************************/
- (void)changeCentreTempo:(float)newTempo
{
	if (newTempo < 10.0) newTempo = 10.0;
	centreTempo = newTempo;
	[centreTempoOutlet setIntValue:newTempo];
}
/**********************************/
- (void)setMetronomeTempo:(float)newTempo
{
	if (newTempo < 4.0) newTempo = 4.0;
	tempo = newTempo;
	xPos = [self calcXFromTempo:tempo];
	[self display];
}
/**********************************/
- (BOOL)acceptsFirstMouse:(NSEvent *)event { return YES; }
/**********************************/
- (float)centreTempo { return centreTempo; }
/**********************************/
@end
