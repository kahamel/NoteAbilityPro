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
#import "GFWDButton.h"
//#define LOCK_HALFWIDTH 5.0
//#define LOCK_HALFHEIGHT 5.0

//static NSRect lockOriginRect = {{0.0,0.0},{36.0,12.0}};

@implementation GFWDButton
/*******************************/
- (id)initWithFrame:(NSRect)frameRect
{
    if (!(self = [super initWithFrame:frameRect])) return nil;
    return self;
}
/******************************/
- (id)initFrame:(NSRect)frameRect title:(NSString *)title tag:(int)theTag enabled:(BOOL)yesOrNo
{
    if (!(self = [super initWithFrame:frameRect])) return nil;
    [self setTitle:title];
    [self setTag:theTag];
    [self setEnabled:yesOrNo];
    return self;
}
/*******************************/
- (void)resetCursorRects
{
	[self addCursorRect:buttonRect cursor:[NSCursor arrowCursor]];
}
/*******************************/
//- (void)display
//{
//	[[self superview] lockFocus];
//	[[NSColor whiteColor] set];
//	NSRectFill(buttonRect);
//	if ([self state]) [[self alternateImage] drawInRect:buttonRect fromRect:lockOriginRect operation:NSCompositeSourceAtop fraction:1.0];
//	else [[self image] drawInRect:buttonRect fromRect:lockOriginRect operation:NSCompositeSourceAtop fraction:0.5];
//	[[self superview] unlockFocus];
//}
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
    [super encodeWithCoder:aCoder];
}
/*******************************/
#define GFWD_WIDTH 36.0
#define GFWD_HEIGHT 12.0
- (id)initWithCoder:(NSCoder *)aDecoder
{
    if (!(self = [super initWithCoder:aDecoder])) return nil;
	if ([CONTROLLER importFromIPad] == YES) {
		float midX = NSMidX(buttonRect);
		float midY = NSMidY(buttonRect);
		buttonRect = NSMakeRect(midX - GFWD_WIDTH / 2.0, midY - GFWD_HEIGHT / 2.0, GFWD_WIDTH, GFWD_HEIGHT);
	}
    if (!(self = [self initWithFrame:buttonRect])) return nil;
    [self setContinuous:NO];
    [self setTransparent:YES];
    return self;
}
/*******************************/
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC GFWDButton\n");
#endif	
	return; 

}
/*******************************/
@end
