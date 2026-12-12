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
#import "MuteButton.h"
#define MUTE_HALFWIDTH 6.5
#define MUTE_HALFHEIGHT 4.5
#define MUTE_WIDTH 13.0
#define MUTE_HEIGHT 9.0
static NSRect muteOriginRect = {{0.0,0.0},{MUTE_WIDTH, MUTE_HEIGHT}};

@implementation MuteButton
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
/*************************
- (void)mouseDown:(NSEvent *)theEvent
{
    if (![[system score] shouldDrawButtons]) {
        [[self superview] mouseDown:theEvent];
    }
    else {
        if ([self state]) [self setState:NO];
        else [self setState:YES];
        [[[system score] pageView] setNeedsDisplay:YES];
    }
}
************************/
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
    buttonRect.origin.x = pos - MUTE_HALFWIDTH;
    [self setFrameOrigin:NSMakePoint(buttonRect.origin.x, buttonRect.origin.y)];
}
/*******************************/
- (void)setYPos:(float)pos
{
    buttonRect.origin.y = pos - MUTE_HALFHEIGHT;
    [self setFrameOrigin:NSMakePoint(buttonRect.origin.x, buttonRect.origin.y)];
}
/*******************************/
- (void)verticalLine
{
    [[NSColor blueColor] set];
    [DRAWER drawThinLine:NSMidX(buttonRect) :NSMidY(buttonRect) :NSMidX(buttonRect) :[[system bottomStaff] y1]];
}
/*******************************/
- (void)resetCursorRects
{
	if ([[system score] shouldDrawButtons])	{
		[self addCursorRect:muteOriginRect cursor:[NSCursor arrowCursor]];
	}
}
/******************************/ // This was formally display
//- (void)drawRect:(NSRect)rect
- (void)display
{
	if ([[system score] shouldDrawButtons]) {
        if (NSAppKitVersionNumber < 1671.6) {
            if ([self state]) [[self alternateImage] drawInRect:buttonRect fromRect:muteOriginRect operation:NSCompositingOperationSourceAtop fraction:1.0];
            else [[self image] drawInRect:buttonRect fromRect:muteOriginRect operation:NSCompositingOperationSourceAtop fraction:1.0];
        }
        else {
            if (([self state])) {
                [[self alternateImage] drawInRect:buttonRect];
            }
            else {
                 [[self image] drawInRect:buttonRect];
            }
        }
	}
}
/*****************************/
- (BOOL)isOpaque { return YES; }
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
	if ([CONTROLLER importFromIPad] == YES) {
		float midX = NSMidX(buttonRect);
		float midY = NSMidY(buttonRect);
		buttonRect = NSMakeRect(midX - MUTE_HALFWIDTH, midY - MUTE_HALFHEIGHT, MUTE_WIDTH, MUTE_HEIGHT);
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
#ifdef DEBUG_NA
	NSLog(@"DEALLOC MuteButton\n");
#endif	
}
/*******************************/
@end
