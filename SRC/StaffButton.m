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
extern NSColor *nathanColor;
/******************************/
static NSRect staffButtonOriginRect = {{0.0,0.0}, {STBUTTON_WIDTH, STBUTTON_HEIGHT}};

/*******************************/
@implementation StaffButton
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
- (void)setTheStaff:(NWStaff *)theStaff
{
    staff = theStaff;
}
/*******************************/
- (void)mouseDown:(NSEvent *)theEvent
{
    NSPoint currentPos;
    NSEvent *nextEvent;
    BOOL waiting = YES;
	BOOL shiftDown = ([theEvent modifierFlags] & NSEventModifierFlagShift ? YES : NO);
	Undoer *undoer = [CONTROLLER undoer];
    LyricButton *lyricButton = [system lyricButtonOn:staff];
    float lyricOffset = [self yPos] - [lyricButton yPos];
    NSInteger checkMask, staffNum;
    NSView *view;
    ScoreView *theScore = [system score];
	if (![theScore shouldDrawButtons] || ([CONTROLLER shouldUseShiftForButtons] && !shiftDown)) {
		[[self superview] mouseDown:theEvent];
	}
    else {
        selected = YES;
        checkMask = (NSEventMaskLeftMouseDragged | NSEventMaskLeftMouseUp);
		if ([theScore multiPageDisplay]) view = [theScore checkButtonPageFromSystem:system];
		else  view = [theScore documentView];
//        [view lockFocus];
        [self display];
		staffNum = [[system staffButtons] indexOfObject:self];
		if (staffNum != NSNotFound) {
			[undoer setUndoType:CHANGE_STAFF_POS];
			[undoer moveStaffButton:[system firstMeasure] :(int)staffNum :[self yPos]];
		}
        while (waiting) {
            nextEvent = [[self window] nextEventMatchingMask:checkMask];
            waiting = ([nextEvent type] != NSEventTypeLeftMouseUp);
            if (waiting) {
                currentPos = [nextEvent locationInWindow];
                currentPos = [view convertPoint:currentPos fromView:nil];
                [self setYPos:currentPos.y];
                [lyricButton setYPos:currentPos.y - lyricOffset];
                [system adjustStaff:staff :self];
            }
        }
//        [view unlockFocus];
        selected = NO;
        [system adjustStaff:staff :self];
        [theScore setCursor];
    }
}
/*******************************/
- (NWStaff *)staff { return staff; }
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
    buttonRect.origin.y = pos - STBUTTON_HALFHEIGHT;
    [self setFrameOrigin:NSMakePoint(buttonRect.origin.x, buttonRect.origin.y)];
}
/*******************************/
- (void)setXPos:(float)pos
{
    buttonRect.origin.x = pos - STBUTTON_HALFWIDTH;
    [self setFrameOrigin:NSMakePoint(buttonRect.origin.x, buttonRect.origin.y)];
}
/*******************************/
- (void)horizontalLine
{
//    PSgsave();
    [[NSColor redColor] set];
    [DRAWER drawThinLine:NSMidX(buttonRect) :NSMidY(buttonRect) :[staff x2] :NSMidY(buttonRect)];
//    PSgrestore();
}
/*******************************/
- (void)resetCursorRects
{
	if ([[system score] shouldDrawButtons]) [self addCursorRect:staffButtonOriginRect cursor:[NSCursor arrowCursor]];
}
/*******************************/
- (void)display
{
    float distance1, distance2;
    char temp[32];
    float ledger = [staff pointSize] / 4.0;
 //   NSFont *aFont = [NSFont fontWithName:@"Helvetica" size:10.0];
    if (NSIntersectsRect(buttonRect,updateRect)) {    
        if (([NSGraphicsContext currentContextDrawingToScreen]) && [[system score] shouldDrawButtons]) {
            [DRAWER PSStaffButton:NSMidX(buttonRect) :NSMidY(buttonRect) :selected];
            if (selected) {
                [self horizontalLine];
                [system getStaffDistance:staff :&distance1 :&distance2];
                distance1 = halfRound(distance1 / ledger);
                sprintf((char *)temp, "%.1f", distance1);
                if (distance1 != 0.0) {
//                    [DRAWER placeColouredCharAt:(char *) temp : buttonRect.origin.x - 24.0 : buttonRect.origin.y+4.0 : aFont : nathanColor];
                }
                distance2 = halfRound(distance2 / ledger);
                sprintf((char *)temp, "%.1f", distance2);
                if (distance2 != 0.0) {
//                     [DRAWER placeColouredCharAt:(char *) temp : buttonRect.origin.x - 24.0 : buttonRect.origin.y-8.0 : aFont : nathanColor];
                }
            }
        }
    }
}
/*******************************/
- (BOOL)acceptsFirstResponder
{
    return NO;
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
    [self setContinuous:NO];
    [self setTransparent:YES];
	return self;
}
/*******************************/
/******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC StaffButton\n");
#endif	

}
/*******************************/

@end
