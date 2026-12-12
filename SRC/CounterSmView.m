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

#import "CounterSmView.h"
#import "CounterSmView.h"

@implementation CounterSmView


static NSImage *clockImage;
static NSImage *zero;
static NSImage *one;
static NSImage *two;
static NSImage *three;
static NSImage *four;
static NSImage *five;
static NSImage *six;
static NSImage *seven;
static NSImage *eight;
static NSImage *nine;
static NSImage *sep;
static NSImage *dot;
static NSImage *min;
static NSImage *sec;

/**********************/
- (id)initWithFrame:(NSRect)frameRect
{
	if ((self = [super initWithFrame:frameRect]) != nil) {
		minutes = 0;
		seconds = 0.0;
	}
	return self;
}
/**********************/
- (void)setTime:(int)hour :(int)minA :(float)secA
{
	seconds = secA;
	minutes = minA + (hour * 60);
	[self setNeedsDisplay:YES];
}
/**********************/
- (void)awakeFromNib
{
	clockImage = [NSImage imageNamed:@"clock.tiff"];
	zero = [NSImage imageNamed:@"lcdTm_0.tiff"];
	one = [NSImage imageNamed:@"lcdTm_1.tiff"];
	two = [NSImage imageNamed:@"lcdTm_2.tiff"];
	three = [NSImage imageNamed:@"lcdTm_3.tiff"];
	four = [NSImage imageNamed:@"lcdTm_4.tiff"];
	five = [NSImage imageNamed:@"lcdTm_5.tiff"];
	six = [NSImage imageNamed:@"lcdTm_6.tiff"];
	seven = [NSImage imageNamed:@"lcdTm_7.tiff"];
	eight = [NSImage imageNamed:@"lcdTm_8.tiff"];
	nine = [NSImage imageNamed:@"lcdTm_9.tiff"];
	sep = [NSImage imageNamed:@"lcdTm_sep.tiff"];
	dot = [NSImage imageNamed:@"lcdTm_dot.tiff"];
	min = [NSImage imageNamed:@"lcdTm_minute.tiff"];
	sec = [NSImage imageNamed:@"lcdTm_second.tiff"];
}
/**********************/
- (void)dealloc
{
	return;
}
/**********************/
static NSPoint clockPos = {0.0, 0.0};
static NSPoint hour1 = {14.0, 0.0};
static NSPoint sepMark = {22.0, 0.0};
static NSPoint min1 = {25.0, 0.0};
static NSPoint min2 = {33.0, 0.0};
static NSPoint minMark = {41.0, 0.0};
static NSPoint sec1 = {44.0, 0.0};
static NSPoint sec2 = {52.0, 0.0};
static NSPoint dotMark = {60.0, 0.0};
static NSPoint frac1 = {63.0, 0.0};
static NSPoint secMark = {71.0, 0.0};

- (void)drawRect:(NSRect)rect
{
	[clockImage drawAtPoint:clockPos fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0];
	[sep drawAtPoint:sepMark fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0];
	[self drawMinutes:minutes];
	[min drawAtPoint:minMark fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0];
	[self drawSeconds:seconds];
	[dot drawAtPoint:dotMark fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0];
	[sec drawAtPoint:secMark fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0];
}

- (void)drawSeconds:(float)secA
{
	int d1, d2, d3;
	int dec = (int)secA;
	float frac = secA - dec;
	int fracDec = (int)(frac * 100.0);
	d1 = dec / 10;
	d2 = dec % 10;
	d3 = fracDec / 10;
	switch (d1) {
	 	case 0: [zero drawAtPoint:sec1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 1: [one drawAtPoint:sec1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 2: [two drawAtPoint:sec1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 3: [three drawAtPoint:sec1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 4: [four drawAtPoint:sec1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 5: [five drawAtPoint:sec1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 6: [six drawAtPoint:sec1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 7: [seven drawAtPoint:sec1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 8: [eight drawAtPoint:sec1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 9: [nine drawAtPoint:sec1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	}
	switch (d2) {
	 	case 0: [zero drawAtPoint:sec2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 1: [one drawAtPoint:sec2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 2: [two drawAtPoint:sec2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 3: [three drawAtPoint:sec2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 4: [four drawAtPoint:sec2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 5: [five drawAtPoint:sec2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 6: [six drawAtPoint:sec2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 7: [seven drawAtPoint:sec2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 8: [eight drawAtPoint:sec2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 9: [nine drawAtPoint:sec2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	}
	switch (d3) {
	 	case 0: [zero drawAtPoint:frac1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 1: [one drawAtPoint:frac1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 2: [two drawAtPoint:frac1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 3: [three drawAtPoint:frac1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 4: [four drawAtPoint:frac1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 5: [five drawAtPoint:frac1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 6: [six drawAtPoint:frac1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 7: [seven drawAtPoint:frac1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 8: [eight drawAtPoint:frac1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 9: [nine drawAtPoint:frac1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	}
}	
- (void)drawMinutes:(int)minA
{
	int h1, d1, d2;
	h1 = minA / 60;
	minA -= (h1 * 60);
	d1 = minA / 10;
	d2 = minA % 10;
	switch (h1) {
	 	case 0: [zero drawAtPoint:hour1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 1: [one drawAtPoint:hour1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 2: [two drawAtPoint:hour1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 3: [three drawAtPoint:hour1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 4: [four drawAtPoint:hour1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 5: [five drawAtPoint:hour1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 6: [six drawAtPoint:hour1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 7: [seven drawAtPoint:hour1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 8: [eight drawAtPoint:hour1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 9: [nine drawAtPoint:hour1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	}
	switch (d1) {
	 	case 0: [zero drawAtPoint:min1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 1: [one drawAtPoint:min1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 2: [two drawAtPoint:min1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 3: [three drawAtPoint:min1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 4: [four drawAtPoint:min1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 5: [five drawAtPoint:min1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 6: [six drawAtPoint:min1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 7: [seven drawAtPoint:min1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 8: [eight drawAtPoint:min1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 9: [nine drawAtPoint:min1 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	}
	switch (d2) {
	 	case 0: [zero drawAtPoint:min2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 1: [one drawAtPoint:min2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 2: [two drawAtPoint:min2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 3: [three drawAtPoint:min2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 4: [four drawAtPoint:min2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 5: [five drawAtPoint:min2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 6: [six drawAtPoint:min2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 7: [seven drawAtPoint:min2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 8: [eight drawAtPoint:min2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	 	case 9: [nine drawAtPoint:min2 fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0]; break;
	}
}
- (void)setSeconds:(id)sender
{
	seconds = [sender floatValue];
	[self display];
}
- (void)setMinutes:(id)sender
{
	minutes = [sender intValue];
	[self display];
}


@end
