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

@implementation SystemButtonH

static NSRect systemButtonHOriginRect  = {{0.0,0.0}, {SYSBUTTONH_WIDTH, SYSBUTTONH_HEIGHT}};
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
    NSPoint currentPos;
    NSEvent *nextEvent;
    BOOL waiting = YES;
	BOOL shiftDown = ([theEvent modifierFlags] & NSEventModifierFlagShift ? YES : NO);
    NSInteger checkMask;
    NSView *view;
    ScoreView *theScore = [system score];
	Undoer *undoer = [CONTROLLER undoer];
	if (![theScore shouldDrawButtons] || ([CONTROLLER shouldUseShiftForButtons] && !shiftDown)) {
		[[self superview] mouseDown:theEvent];
	}
    else {
        selected = YES;
        checkMask = (NSEventMaskLeftMouseDragged | NSEventMaskLeftMouseUp);
		if ([theScore multiPageDisplay]) view = [theScore checkButtonPageFromSystem:system];
		else  view = [theScore documentView];
		[undoer setUndoType:CHANGE_SYSH_POS];
		[undoer moveSystemHButton:[system measureNum] :[self xPos]];
//        [view lockFocus];
//		[self display];
        [self setNeedsDisplay:YES];

        while (waiting) {
            nextEvent = [[self window] nextEventMatchingMask:checkMask];
            waiting = ([nextEvent type] != NSEventTypeLeftMouseUp);
            if (waiting) {
                currentPos = [nextEvent locationInWindow];
                currentPos = [view convertPoint:currentPos fromView:nil];
                [self setXPos:currentPos.x];
                [system adjustSystemH];
            }
        }
//        [view unlockFocus];
        selected = NO;
        [system checkStaffBreaks];
		[system adjustSystemH];
        [theScore setCursor];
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
    buttonRect.origin.x = pos - SYSBUTTONH_HALFWIDTH;
    [self setFrameOrigin:NSMakePoint(buttonRect.origin.x, buttonRect.origin.y)];
}
/*******************************/
- (void)setYPos:(float)pos
{
    buttonRect.origin.y = pos - SYSBUTTONH_HALFHEIGHT;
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
	if ([[system score] shouldDrawButtons])	[self addCursorRect:systemButtonHOriginRect cursor:[NSCursor arrowCursor]];
}
/***************************/
- (void)display
{
    if (NSIntersectsRect(buttonRect,updateRect)) {    
        if ([[system score] shouldDrawButtons]) {
            [DRAWER PSDownArrow:NSMidX(buttonRect) :NSMidY(buttonRect) :selected];
            if (selected) [self verticalLine];
        }
    }
}
/**
- (void)drawRect:(NSRect)rect
{
     if (NSIntersectsRect(buttonRect,updateRect)) {
        if ([[system score] shouldDrawButtons]) {
            [DRAWER PSDownArrow:NSMidX(buttonRect) :NSMidY(buttonRect) :selected];
            if (selected) [self verticalLine];
        }
    }
}
**/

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
		buttonRect = NSMakeRect(midX - SYSBUTTONH_WIDTH / 2.0, midY - SYSBUTTONH_HEIGHT / 2.0, SYSBUTTONH_WIDTH, SYSBUTTONH_HEIGHT);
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
	NSLog(@"DEALLOC SystemButtonH\n");
#endif	

}
/*******************************/
@end
