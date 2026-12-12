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

@implementation LyricButton

static NSRect staffButtonOriginRect = {{0.0,0.0}, {STBUTTON_WIDTH, STBUTTON_HEIGHT}};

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
/******************************/
- (void)setTheStaff:(NWStaff *)theStaff
{
    staff = theStaff;
}
/******************************/
- (void)mouseDown:(NSEvent *)theEvent
{
    NSPoint currentPos;
    NSEvent *nextEvent;
    BOOL waiting = YES;
	BOOL shiftDown = ([theEvent modifierFlags] & NSEventModifierFlagShift ? YES : NO);
	Undoer *undoer = [CONTROLLER undoer];
    NSInteger checkMask, staffNum;
    NSView *view;
    NSRect lineRect = NSMakeRect(0.0,0.0,0.0,0.0);
    id theScore = [system score];
    if (![theScore shouldDrawButtons] || ([CONTROLLER shouldUseShiftForButtons] && !shiftDown)) {
        [[self superview] mouseDown:theEvent];
    }
    else {
        selected = YES;
        checkMask = (NSEventMaskLeftMouseDragged | NSEventMaskLeftMouseUp);
		lineRect.origin.x = [self xPos];
        lineRect.origin.y = [self yPos] - 1.0;
        lineRect.size.width = [staff x2] - lineRect.origin.x;
        lineRect.size.height = 2.0;
		if ([theScore multiPageDisplay]) view = [theScore checkButtonPageFromSystem:system];
		else  view = [theScore documentView];
//        [view lockFocus];
		[self display];
		staffNum = [[system staffButtons] indexOfObject:self];
		if (staffNum != NSNotFound) {
			[undoer setUndoType:CHANGE_LYRIC_POS];
			[undoer moveLyricButton:[system firstMeasure] :(int)staffNum :[self yPos]];
		}
        while (waiting) {
            nextEvent = [[self window] nextEventMatchingMask:checkMask];
            waiting = ([nextEvent type] != NSEventTypeLeftMouseUp);
            if (waiting) {
                currentPos = [nextEvent locationInWindow];
                currentPos = [view convertPoint:currentPos fromView:nil];
                [self setYPos:currentPos.y];
                [system adjustLyrics:staff :self];
            }
        }
//        [view unlockFocus];
        selected = NO;
        [system adjustLyrics:staff :self];
        [theScore setCursor];
    }
}
/******************************/
- (void)erasure
{
    [self setButtonRect];
    NSEraseRect(buttonRect);
    [[system score] doCache:buttonRect];
}
/******************************/
- (float)xPos
{
    return NSMidX(buttonRect);
}
/******************************/
- (float)yPos
{
    return NSMidY(buttonRect);
}
/******************************/
- (void)setYPos:(float)pos
{
    buttonRect.origin.y = pos - STBUTTON_HALFHEIGHT;
    [self setFrameOrigin:NSMakePoint(buttonRect.origin.x, buttonRect.origin.y)];
}
/******************************/
- (void)setXPos:(float)pos
{
    buttonRect.origin.x = pos - STBUTTON_HALFWIDTH;
    [self setFrameOrigin:NSMakePoint(buttonRect.origin.x, buttonRect.origin.y)];
}
/*******************************/
- (void)resetCursorRects
{
	if ([[system score] shouldDrawButtons]) [self addCursorRect:staffButtonOriginRect cursor:[NSCursor arrowCursor]];
}
/******************************/
- (void)display
{
    if (NSIntersectsRect(buttonRect,updateRect)) {    
        if (([NSGraphicsContext currentContextDrawingToScreen]) && [[system score] shouldDrawButtons] && [[[system score] controller] lyricButtonsOn]) {
            [DRAWER PSStaffButton:NSMidX(buttonRect) :NSMidY(buttonRect) :selected];
            if (selected) [self horizontalLine];
        }
    }
}
/*******************************/
- (void)horizontalLine
{
    [[NSColor redColor] set];
    [DRAWER drawThinLine:NSMidX(buttonRect) :NSMidY(buttonRect) :[staff x2] :NSMidY(buttonRect)];    
}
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
        buttonRect = NSMakeRect(midX - (STBUTTON_WIDTH / 2.0), midY - (STBUTTON_HEIGHT / 2.0), STBUTTON_WIDTH, STBUTTON_HEIGHT);
    }
    self = [self initWithFrame:buttonRect];
    staff = nil;
    [self setContinuous:NO];
    [self setTransparent:YES];
    return self;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC LyricButton\n");
#endif	
}
/*******************************/

@end
