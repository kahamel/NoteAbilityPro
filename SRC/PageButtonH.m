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
#import	"buttonDefs.h"
/*******************************/
@implementation PageButtonH
/*******************************/

static NSRect pageButtonHOriginRect  = {{0.0,0.0}, {SYSBUTTONH_WIDTH, SYSBUTTONH_HEIGHT}};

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
- (void)setPage:(id)thePage
{
    page = thePage;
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
	Undoer *undoer = [CONTROLLER undoer];
	ScoreView *score = [page score];
	if (![score shouldDrawButtons] || ([CONTROLLER shouldUseShiftForButtons] && !shiftDown)) {
		[[self superview] mouseDown:theEvent];
    }
    else {
        selected = YES;
        checkMask = (NSEventMaskLeftMouseDragged | NSEventMaskLeftMouseUp);
		if ([score multiPageDisplay]) view = [score checkButtonPageFromPage:page];
		else  view = [score documentView];
		if ([page isRightMargin:self]) {
			[undoer setUndoType:CHANGE_PAGER_POS];
			[undoer movePageRButton:[page pageNumber] :[self xPos]];
		}
		else {
			[undoer setUndoType:CHANGE_PAGEL_POS];
			[undoer movePageLButton:[page pageNumber] :[self xPos]];		
		}
 		[self setNeedsDisplay:YES];
        
        
        while (waiting) {
            nextEvent = [[self window] nextEventMatchingMask:checkMask];
            waiting = ([nextEvent type] != NSEventTypeLeftMouseUp);
            if (waiting) {
                currentPos = [nextEvent locationInWindow];
                currentPos = [view convertPoint:currentPos fromView:nil];
                [self setXPos:currentPos.x];
                [page adjustMarginH:self];
            }
        }
        selected = NO;
        [page adjustMarginH:self];
        [score setCursor];
    }
}
/*******************************/
- (void)erasure
{
    [self setButtonRect];
    NSEraseRect(buttonRect);
    [[page score] doCache:buttonRect];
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
- (void)moveButton:(float)xPos :(float)yPos
{
    [self setFrameOrigin:NSMakePoint(xPos, yPos)];
    buttonRect.origin.x = xPos;
    buttonRect.origin.y = yPos;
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
    [DRAWER drawThinLine:NSMidX(buttonRect) :NSMidY(buttonRect) :NSMidX(buttonRect) :0.0];
}
/*******************************/
- (void)resetCursorRects
{
	if ([[page score] shouldDrawButtons])	[self addCursorRect:pageButtonHOriginRect cursor:[NSCursor arrowCursor]];
}
/*******************************/
- (void)display
{
    if (NSIntersectsRect(buttonRect,updateRect)) {
    if ([[page score] shouldDrawButtons]) {
        [DRAWER PSDownArrow:NSMidX(buttonRect) :NSMidY(buttonRect) :selected];
            if (selected) [self verticalLine];
        }
    }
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
	NSLog(@"DEALLOC PageButtonH\n");
#endif	

}
/*******************************/

@end
