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
#import "ascii.h"
/*******************************/
#define MAX_FRAME_WIDTH 1.0
#define OUTLET_WIDTH (pointSize / 3)
#define OUTLET_HEIGHT (pointSize / 24)
/*******************************/
/*******************************/

@implementation NWMaxText

/*******************************/
/*******************************/
- (id)initTextFrame:(NSRect)theFrame inView:(id)pageView
{
    NSSize maxTextMin;
    self = [super initTextFrame:theFrame inView:pageView];
    if (self) {
        maxTextMin.width = MAXTEXT_MIN_WIDTH * pointSize;
        maxTextMin.height = MAXTEXT_MIN_HEIGHT * pointSize;
        [text setMinSize:maxTextMin];
    }
    return self;
}
/*******************************/
- (id)init
{
    self = [super init];
    return self;    
}
/*******************************/
- (void)display
{
    [text display];
    [self drawMaxFrame];
}
/*******************************/
/*******************************/
- (void)drawImage
{
	if (NSIntersectsRect(imageBounds, updateRect)) {
        if ([NSGraphicsContext currentContextDrawingToScreen]) {
            if ([text superview] == inView) {
                [text display];
             }
            else {
                if ([text superview]) {  // was in a different superview...
                    [text removeFromSuperviewWithoutNeedingDisplay];
                }
                [inView addSubview:text];
                [text display];
            }
            [self drawMaxFrame];
            [self drawCP];
        }
    }
}
/*******************************/
- (void)printText:(NSView *)printView
{
	if (!isAnnotation) {
		if ([text superview] == printView) {
			if (NSAppKitVersionNumber < NSAppKitVersionNumber10_7) [text display];
		}
		else {
			if (NSAppKitVersionNumber < NSAppKitVersionNumber10_7) {
				[printView addSubview:text];
				[text display];
			}
			else if (NSAppKitVersionNumber < NSAppKitVersionNumber10_8) {
				[printView addSubview:text];
				[text display];
			}
			else {
				[printView addSubview:text];
			}
		}
		[self drawMaxFrame];
	}
}
/*******************************/
//- (void)undrawImage
//{
//    PSsetgray(NSWhite);
//    [self drawImage];
//    if ([score cPOn]) [self clearCP];
//    [[NSColor blackColor] set];
//}
/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
    NSRect frame = [text frame];
    frame.origin.y -= pointSize;
    frame.size.height += (pointSize * 2);
    frame.origin.x -= pointSize;
    frame.size.width += (pointSize * 2);
    [inView setNeedsDisplayInRect:frame];
    [text setFrameOrigin:pos];
    [self setCoords];
}
/*******************************/
- (void)drawMaxFrame
{
    NSRect fRect;
    if ([[text string] length]) {
        [[NSColor blackColor] set];
        fRect = [text frame];
        fRect.origin.y -= (pointSize / 24);
        fRect.size.height += (pointSize / 12);
        if (fRect.size.width < MAXTEXT_MIN_WIDTH * pointSize)
            fRect.size.width = MAXTEXT_MIN_WIDTH * pointSize;
        [DRAWER PSMaxBox:fRect.origin.x :fRect.origin.y :fRect.size.width :fRect.size.height :pointSize];
        [self displayBeatPos:fRect.origin.x :NSMaxY(fRect)];
    }
}
/*******************************/
- (void)displayBeatPos:(float)originX :(float)originY
{
    float convBeat = roundThree(beatPos);
    [DRAWER PSMaxBeat:originX :originY :convBeat :pointSize];
}
/*******************************/
- (void)calcValuesInMove
{
    [self setCoords];
    [self calcOffsets];
    [self displayBeatPos:x1 :y2];
}
/*******************************/
- (void)limitSize:(NSRect *)frame :(NSPoint *)pos
{
    if (pos->x < frame->origin.x + MAXTEXT_MIN_WIDTH * pointSize)
        pos->x = frame->origin.x + MAXTEXT_MIN_WIDTH * pointSize;
}
/*******************************/
//- (void)undrawImage
//{
//	[text setTextColor:[NSColor colorWithCalibratedWhite:NSWhite alpha:1.0]];
//	[self drawImage];
//}
/*******************************/
- (void)textDidChange:(NSNotification *)notification
{
    //	NSText *theText = [notification object];
    //	BOOL flag = [[theText string] isEqualToString:@""];
    NSRect frame;
    frame.origin.x = x1 - pointSize;
    frame.origin.y = y1 - pointSize;
    frame.size.width = (x2 - x1) + (pointSize * 2);
    frame.size.height = (y2 - y1) + (pointSize * 2);
    [inView setNeedsDisplayInRect:frame];
    [self sizeToFit];
    frame = [text frame];
    if (NSMaxY(frame) != y2 || frame.origin.y != y1 || NSMaxX(frame) < x2) {
        [self adjustRect];
    }
    else [self setCoords];

    //    [[score pageView] lockFocus];
    //    [self drawMaxFrame];
    //    [[score pageView] unlockFocus];
    //	return theText;
}
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect = [text frame];
	theRect.size.height += pointSize;
    return NSInsetRect(theRect, pointSize*-.2, pointSize * -.2);
}
/*******************************/
- (void)setPointSize:(float)pSize
{
    pointSize = pSize;
}
/*******************************/
- (void)buildExplode:(NSMutableString *)stream
{
    if ([[text string] length] > 0) {
        [stream appendFormat:@"%s", [[text string] UTF8String]];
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
    return self;
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWMaxText *newObj = [[NWMaxText allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWMaxText\n");
#endif	

}

/*******************************/

@end
