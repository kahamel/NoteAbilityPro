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

#define LOCK_HALFHEIGHT 15.0
#define LOCK_HALFWIDTH 15.0
#define LOCK_WIDTH 30.0
#define LOCK_HEIGHT 30.0

static NSRect lockOriginRect = {{0.0,0.0},{LOCK_WIDTH, LOCK_HEIGHT}};

//#define LOCK_HALFWIDTH 10.0
//#define LOCK_HALFHEIGHT 10.0
//static NSRect lockOriginRect = {{0.0,0.0},{20.0,20.0}};

@implementation LockButton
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
- (void)mouseDown:(NSEvent *)theEvent
{
    if (![[system score] shouldDrawButtons]) {
        [[self superview] mouseDown:theEvent];
    }
	else {
		if ([self state]) [self setState:NO];
		else [self setState:YES];
		[[self superview] display];
	}
}
/*******************************/
- (void)erasure
{
    [self setButtonRect];
    NSEraseRect(buttonRect);
    [[system score] doCache:buttonRect];
}
/*******************************/
- (float)xPos
{
    return NSMidX(buttonRect);
}
/*******************************/
- (float)yPos
{
    return NSMidY(buttonRect);
}
/*******************************/
- (void)setXPos:(float)pos
{
    buttonRect.origin.x = pos - LOCK_HALFWIDTH;
    [self setFrameOrigin:NSMakePoint(buttonRect.origin.x, buttonRect.origin.y)];
}
/*******************************/
- (void)setYPos:(float)pos
{
    buttonRect.origin.y = pos - LOCK_HALFHEIGHT;
    [self setFrameOrigin:NSMakePoint(buttonRect.origin.x, buttonRect.origin.y)];
}
/*******************************/
- (void)verticalLine
{
    [[NSColor redColor] set];
    [DRAWER drawThinLine:NSMidX(buttonRect) :NSMidY(buttonRect) :NSMidX(buttonRect) :[[system bottomStaff] y1]];
}
/*******************************/
- (void)resetCursorRects
{
	if ([[system score] shouldDrawButtons])	{
		[self addCursorRect:lockOriginRect cursor:[NSCursor arrowCursor]];
	}
}
/*******************************/
- (void)display
{
	if ([[system score] shouldDrawButtons]) {
         if (NSAppKitVersionNumber < 1671.6) {
             NSPoint origin = NSMakePoint(buttonRect.origin.x - 5.0, buttonRect.origin.y - 5.0);
             if ([self state]) [[self alternateImage] drawAtPoint:origin fromRect:NSZeroRect operation:NSCompositingOperationSourceAtop fraction:1.0];
             else [[self image] drawAtPoint:origin fromRect:NSZeroRect operation:NSCompositingOperationSourceAtop fraction:0.6];
        }
        // KAH added this to support BIG SUR
         else {
            if ([self state]) {
                [[self alternateImage] drawInRect:buttonRect];
            }
            else {
                [[self image] drawInRect:buttonRect];
            }
         }
	}
}
/*******************************/
- (BOOL)isOpaque { return YES; }
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	if ([self state]) selected = YES;
	else selected = NO;
    [super encodeWithCoder:aCoder];
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
	if ([CONTROLLER importFromIPad] == YES) {
		float midX = NSMidX(buttonRect);
		float midY = NSMidY(buttonRect);
		buttonRect = NSMakeRect(midX - LOCK_HALFWIDTH, midY - LOCK_HALFHEIGHT, LOCK_WIDTH, LOCK_HEIGHT);
	}
    self = [self initWithFrame:buttonRect];
    [self setContinuous:NO];
    [self setTransparent:YES];
    return self;
}
/*******************************/
/*******************************/
- (void)dealloc
{
//#ifdef DEBUG_NA
	NSLog(@"DEALLOC LockButton\n");
//#endif	
}
/*******************************/
@end
