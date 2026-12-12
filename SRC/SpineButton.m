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
/******************************/
extern NSRect updateRect;  

@implementation SpineButton

/******************************/
static NSRect spineButtonOriginRect = {{0.0,0.0}, { SB_WIDTH, SB_HEIGHT}};
/******************************/
- (id)initWithFrame:(NSRect)frameRect
{
    self = [super initWithFrame:frameRect];
    if (self) selected = NO;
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
        selected = NO;
    }
    return self;
}
/******************************/
- (void)setButtonRect
{
    buttonRect = [self frame];
}
/******************************/
- (void)print:(id)sender
{

}
/******************************/
- (void)setOrigSpine:(MSpine *)theMSpine
{
    origSpine = theMSpine;
}
/******************************/
- (void)mouseDown:(NSEvent *)theEvent
{
    NSPoint currentPos;
    NSEvent *nextEvent;
    BOOL waiting = YES;
	BOOL shiftDown = ([theEvent modifierFlags] & NSEventModifierFlagShift ? YES : NO);
    NSInteger checkMask, beatNum;
    NSView *view;
    ScoreView *theScore = [[origSpine system] score];
	Undoer *undoer = [CONTROLLER undoer];
    if (![theScore shouldDrawButtons] || ([CONTROLLER shouldUseShiftForButtons] && !shiftDown)) {
        [[self superview] mouseDown:theEvent];
    }
    else {
        selected = YES;
        checkMask = (NSEventMaskLeftMouseDragged | NSEventMaskLeftMouseUp);
		if ([theScore multiPageDisplay]) view = [theScore checkButtonPageFromSystem:[origSpine system]];
		else  view = [theScore documentView];		
		beatNum = [origSpine beatOfButton:self];
		if (beatNum != NSNotFound) {
			[undoer setUndoType:CHANGE_BEAT_POS];
			[undoer moveBeatButton:[origSpine measureNum]:(int)beatNum :[self xPos]];
		}
//        [view lockFocus];
		[self display];
        while (waiting) {
            nextEvent = [[self window] nextEventMatchingMask:checkMask];
            waiting = ([nextEvent type] != NSEventTypeLeftMouseUp);
            if (waiting) {
                currentPos = [nextEvent locationInWindow];
                currentPos = [view convertPoint:currentPos fromView:nil];
                currentPos.x = [origSpine checkNextAndPrevButton:currentPos.x :self];
                [self newButtonRect:currentPos];
                [origSpine adjustBeatPos:self];	// added JULY 16 as a test - KAH
            }
        }
//        [view unlockFocus];
        selected = NO;
        [origSpine checkStaffBreaks]; // check staff Breaks...
        [origSpine adjustBeatPos:self];
        [theScore setCursor];
    }
}
/******************************/
- (void)erasure
{
    [self setButtonRect];
    NSEraseRect(buttonRect);
    [[[origSpine system] score] doCache:buttonRect];
}
/******************************/
- (void)newButtonRect:(NSPoint)thePos
{
    buttonRect.origin.x = thePos.x - (SB_WIDTH / 2.0);
    [self setFrameOrigin:NSMakePoint(buttonRect.origin.x, buttonRect.origin.y)];
}
/*******************************/
- (void)resetCursorRects
{
	if ([[[origSpine system] score] shouldDrawButtons]) [self addCursorRect:spineButtonOriginRect cursor:[NSCursor arrowCursor]];
}
/******************************/
- (float)xPos
{
    return NSMidX(buttonRect);
}
/******************************/
- (void)setXPos:(float)pos	/* SEND MID POINT */
{
    buttonRect.origin.x = pos - (SB_WIDTH / 2.0);
    [self setFrameOrigin:NSMakePoint(buttonRect.origin.x, buttonRect.origin.y)];
}
/******************************/
- (void)shiftXPos:(float)pos	/* SEND MID POINT */
{
    buttonRect.origin.x += (pos - (SB_WIDTH / 2.0));
    [self setFrameOrigin:NSMakePoint(buttonRect.origin.x, buttonRect.origin.y)];
}
/******************************/
- (void)setYPos:(float)pos	/* SEND MID POINT */
{
    buttonRect.origin.y = pos - (B_HEIGHT / 2);
    [self setFrameOrigin:NSMakePoint(buttonRect.origin.x, buttonRect.origin.y)];
}
/******************************/
- (float)yPos
{
    return NSMidY(buttonRect);
}
/******************************/
- (void)display
{
    if (NSIntersectsRect(buttonRect,updateRect)) {    
        if (([NSGraphicsContext currentContextDrawingToScreen])  &&
            [[[origSpine system] score] shouldDrawButtons]) {
            [DRAWER PSSpineButton:NSMidX(buttonRect) :NSMidY(buttonRect) :selected];
            if (selected) [self verticalLine];
        }
    }
}
/******************************/
- (void)verticalLine
{
    [[NSColor redColor] set];
    [DRAWER drawThinLine:NSMidX(buttonRect) :NSMidY(buttonRect) :NSMidX(buttonRect) :[[[origSpine system] bottomStaff] y1]];
}
/******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
 	if ([CONTROLLER activity] == EXPORTING_IPAD) {   
		float midX = NSMidX(buttonRect);
		float midY = NSMidY(buttonRect);
		[aCoder encodeFloat:midX forKey:@"buttonMidX"];
		[aCoder encodeFloat:midY forKey:@"buttonMidY"];
		
/*
		[aCoder encodeFloat:buttonRect.origin.x forKey:@"buttonRect.x"];
		[aCoder encodeFloat:buttonRect.origin.y forKey:@"buttonRect.y"];
		[aCoder encodeFloat:buttonRect.size.width forKey:@"buttonRect.w"];
		[aCoder encodeFloat:buttonRect.size.height forKey:@"buttonRect.h"];
*/
//		[aCoder encodeObject:theButton forKey:@"theButton"];
	}
	else {
	   [aCoder encodeRect:buttonRect];
	}
}
/******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    
	if ([CONTROLLER importFromIPad] == YES) {
		float midX = [aDecoder decodeFloatForKey:@"buttonMidX"]; 
		float midY = [aDecoder decodeFloatForKey:@"buttonMidY"]; 
		buttonRect = NSMakeRect(midX - SB_WIDTH / 2.0, midY - SB_HEIGHT / 2.0, SB_WIDTH, SB_HEIGHT);
	}
	else {
    	buttonRect = [aDecoder decodeRect];
 	}
	origSpine = nil;
    self = [self initWithFrame:buttonRect];
    [self setContinuous:NO];
    [self setTransparent:YES];
    return self;
}
/******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC SpineButton\n");
#endif	

}
/*******************************/
@end
