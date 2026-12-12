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
#define SYSTEMSHIFT_WIDTH 18.0
#define SYSTEMSHIFT_HEIGHT 7.0
#define SYSTEMSHIFT_HALFWIDTH 9.0
#define SYSTEMSHIFT_HALFHEIGHT 3.0

@implementation SystemShiftButton

/*******************************/

static NSRect sysShiftOriginRect = {{0.0,0.0},{SYSTEMSHIFT_WIDTH, SYSTEMSHIFT_HEIGHT}};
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
/******************************/
- (void)mouseDown:(NSEvent *)theEvent
{
	NSView *view;
	NSInteger checkMask;
	NSPoint currentPos = buttonRect.origin;
	NSEvent *nextEvent;
	BOOL waiting = YES;
	BOOL shiftDown = ([theEvent modifierFlags] & NSEventModifierFlagShift ? YES : NO);
    ScoreView *theScore = [system score];
	if (![theScore shouldDrawButtons] || ([CONTROLLER shouldUseShiftForButtons] && !shiftDown)) {
		[[self superview] mouseDown:theEvent];
	}
	else {
		selected = YES;
		checkMask = (NSEventMaskLeftMouseDragged | NSEventMaskLeftMouseUp);
		if ([theScore multiPageDisplay]) view = [theScore checkButtonPageFromSystem:system];
		else  view = [theScore documentView];		
//		[view lockFocus];
		[view displayRect:buttonRect];
		while (waiting) {
			nextEvent = [[self window] nextEventMatchingMask:checkMask];
			waiting = ([nextEvent type] != NSEventTypeLeftMouseUp);
			currentPos = [nextEvent locationInWindow];
			currentPos = [view convertPoint:currentPos fromView:nil];
			if (NSPointInRect (currentPos, buttonRect)) selected = YES;
			else selected = NO;
			[view displayRect:buttonRect];
		}
		selected = NO;		
		[view displayRect:buttonRect];
//		[view unlockFocus];
		if (NSPointInRect (currentPos, buttonRect)) [self performClick:self];		
	}
}
/*******************************/
- (void)shiftMeasureLeft:(id)sender
{
    ScoreView *theScore = [system score];
	if (![system isLocked]) {
		[theScore undrawCursor];
		[FORMATTER getMeasures:1 toSystem:system];
#ifdef SMART_SLUR
		[theScore quickSmartSlurCheck];
#endif
		[theScore setCursor];
		[theScore drawCursor];
	}
}
/*******************************/
- (void)shiftMeasureRight:(id)sender
{
    ScoreView *theScore = [system score];
	if (![system isLocked]) {
		if ([system mInSystem] > 1) {
			[theScore undrawCursor];
			[FORMATTER sendMeasures:1 fromSystem:system]; 
#ifdef SMART_SLUR
			[theScore quickSmartSlurCheck];
#endif
			[theScore setCursor];
			[theScore drawCursor];
		}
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
- (void)setYPos:(float)pos
{
    buttonRect.origin.y = pos - SYSTEMSHIFT_HALFHEIGHT;
    [self setFrameOrigin:NSMakePoint(buttonRect.origin.x, buttonRect.origin.y)];
}
/*******************************/
- (void)setXPos:(float)pos
{
    buttonRect.origin.x = pos - SYSTEMSHIFT_HALFWIDTH;
    [self setFrameOrigin:NSMakePoint(buttonRect.origin.x, buttonRect.origin.y)];
}
/*******************************/
- (void)horizontalLine
{
}
/*******************************/
- (void)resetCursorRects
{
	if ([[system score] shouldDrawButtons])	{
		[self addCursorRect:sysShiftOriginRect cursor:[NSCursor arrowCursor]];
	}
}
/*******************************/
- (void)display
{
	if ([[system score] shouldDrawButtons]) {
/*
		if (!selected)
			[[self image] drawInRect:buttonRect fromRect:sysShiftOriginRect operation:NSCompositeSourceAtop fraction:0.8];
		else
			[[self image] drawInRect:buttonRect fromRect:sysShiftOriginRect operation:NSCompositeSourceAtop fraction:1.0];
*/
        [[self image] drawInRect:buttonRect];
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
		buttonRect = NSMakeRect(midX - SYSTEMSHIFT_WIDTH / 2.0, midY - SYSTEMSHIFT_HEIGHT / 2.0, SYSTEMSHIFT_WIDTH, SYSTEMSHIFT_HEIGHT);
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
	NSLog(@"DEALLOC SystemShiftButton\n");
#endif	

}
/*******************************/

@end
