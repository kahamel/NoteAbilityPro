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
#define MINILOCK_HALFWIDTH 5.0
#define MINILOCK_HALFHEIGHT 5.0
#define MINILOCK_WIDTH 10.0
#define MINILOCK_HEIGHT 10.0

//static NSRect lockOriginRect = {{0.0,0.0},{10.0,10.0}};

@implementation MiniLockButton
/*******************************/
- (id)initWithFrame:(NSRect)frameRect
{
    self = [super initWithFrame:frameRect];
    return self;
}
/******************************/
- (id)initFrame:(NSRect)frameRect title:(NSString *)title tag:(int)theTag enabled:(BOOL)yesOrNo
{
    self = [super initWithFrame:frameRect];
    if (self) {
        [self setTitle:title];
        [self setTag:theTag];
        [self setEnabled:yesOrNo];
    }
    return self;
}
/*******************************/
- (void)resetCursorRects
{
	[self addCursorRect:buttonRect cursor:[NSCursor arrowCursor]];
}
/*******************************/
- (void)drawRect:(NSRect)bounds
{
    if([NSGraphicsContext currentContextDrawingToScreen]) {
        [[NSColor whiteColor] set];
        NSRectFill(self.bounds);
        if ([self state]) {
            [[self alternateImage] drawInRect:self.bounds];
 //           [self drawX:bounds :1.0];
        }
        else {
            [[self image] drawInRect:self.bounds];

        }
    }
}

- (void)drawX:(NSRect)bounds :(float)lWidth
{
    [[NSColor blackColor] set];
    NSFrameRectWithWidth(bounds, 1.0);
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path moveToPoint:CGPointMake(NSMaxX(bounds), NSMaxY(bounds))];
    [path lineToPoint:CGPointMake(NSMinX(bounds), NSMinY(bounds))];
    [path moveToPoint:CGPointMake(NSMinX(bounds), NSMaxY(bounds))];
    [path lineToPoint:CGPointMake(NSMaxX(bounds), NSMinY(bounds))];
    [path setLineWidth:lWidth];
    [path stroke];
}

- (void)display
{
    [self setNeedsDisplay:YES];
}
/*******************************/
- (void)erasure
{
    [self setButtonRect];
    NSEraseRect(buttonRect);
}
/*******************************/
- (BOOL)isOpaque { return YES; }
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	if ([self state]) selected = YES;
	else selected = NO;
    [super encodeWithCoder:aCoder];
	if ([CONTROLLER importFromIPad] == YES) {
		float midX = NSMidX(buttonRect);
		float midY = NSMidY(buttonRect);
		buttonRect = NSMakeRect(midX - MINILOCK_HALFWIDTH, midY - MINILOCK_HALFWIDTH, MINILOCK_WIDTH, MINILOCK_HEIGHT);
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
    self = [self initWithFrame:buttonRect];  // this doesn't make any sense to me - should be null
    [self setContinuous:NO];
    [self setTransparent:YES];
    return self;
}
/*******************************/
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC LockButton\n");
#endif	
}
/*******************************/
@end
