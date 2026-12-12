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

/************


CONTENTS OF FILE:
Barline button implementation
*************/
/*********************************************************************/
#import "NWAll.h"
#import "buttonDefs.h"

@implementation BarlineButton
//#define BARLINEBUTTON_HEIGHT 16.0
//#define BARLINEBUTTON_WIDTH 5.0

static NSRect barlineButtonOriginRect = {{0.0,0.0}, { SB_WIDTH, BB_HEIGHT } };

/******************************/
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
	if ([[[origSpine system] score] shouldDrawButtons]) [self addCursorRect:barlineButtonOriginRect cursor:[NSCursor arrowCursor]];
}
/******************************/
- (void)display
{
    if (NSIntersectsRect(buttonRect,updateRect)) {    
        if (([NSGraphicsContext currentContextDrawingToScreen])  &&
            ([[[origSpine system] score] shouldDrawButtons])) {
            [DRAWER PSBarlineButton:NSMidX(buttonRect) :NSMidY(buttonRect) :selected];
            if (selected) [self verticalLine];
        }
    }
}
/******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
}
/******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
	if ([CONTROLLER importFromIPad] == YES) {
		float midX = NSMidX(buttonRect);
		float midY = NSMidY(buttonRect);
		buttonRect = NSMakeRect(midX - SB_WIDTH / 2.0, midY - BB_HEIGHT / 2.0, SB_WIDTH, BB_HEIGHT);
		[self setFrame:buttonRect];
	}
    return self;
}
/******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC BarlineButton\n");
#endif	
}
/*******************************/
@end
