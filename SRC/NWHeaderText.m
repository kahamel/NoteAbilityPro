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

#import <math.h>
#import "NWAll.h"
/*******************************/
#define MAX_FRAME_WIDTH 1.0
#define OUTLET_WIDTH (pointSize / 3)
#define OUTLET_HEIGHT (pointSize / 24)
/*******************************/
/*******************************/

@implementation NWHeaderText

/*******************************/
/*******************************/
- (id)initTextFrame:(NSRect)theFrame inView:pageView
{
    self = [super initTextFrame:theFrame inView:pageView];
    if (self) {
        NSSize maxTextMin;
        maxTextMin.width = MAXTEXT_MIN_WIDTH * pointSize;
        maxTextMin.height = MAXTEXT_MIN_HEIGHT * pointSize;
        [text setMinSize:maxTextMin];
        [text removeFromSuperview];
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
/*******************************/
- (void)drawImageInView:(PageView *)pView
{
	if (NSIntersectsRect(imageBounds, updateRect)) {
		if (!([CONTROLLER playingScore] == score) || ![score isPlaybackOptimized]) {
			if ([NSGraphicsContext currentContextDrawingToScreen]) {
				if ([text superview] == pView) {
					if (NSAppKitVersionNumber < NSAppKitVersionNumber10_7) {
					}
				}
				else {
					if ([text superview]) {  // was in a different superview...
						[text removeFromSuperviewWithoutNeedingDisplay];
					}
					[pView addSubview:text];
					if (NSAppKitVersionNumber < NSAppKitVersionNumber10_7) {
					}
				}
			}
			[self frameText];
			if (hasBox) [self drawTextBox];
			[self drawCP];
		}
	}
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
        }
        [self frameText];
        if (hasBox) [self drawTextBox];
        [self drawCP];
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
		if (hasBox) [self drawTextBox];
	}
}
/***********************************/
/*******************************/
- (id)textWillConvert:sender fromFont:(NSFont *)from toFont:(NSFont *)to
{
    lastFont = to;
    pointSize = [to pointSize] * 2;
    return to;
}
/*******************************/
- (void)frameText
{
    NSRect theRect;
    theRect = [text frame];
    [[NSColor blueColor] set];
    NSFrameRectWithWidth(theRect, pointSize / 12.0);
}
/*******************************/
- (void)adjustNewText
{
    NSRect bounds;
    bounds = [text frame];
    [text setFrameOrigin:NSMakePoint(x1, y1)];
    [self setCoords];
}
/*******************************/
- (void)calcValuesInMove
{
    [self setCoords];
    [self calcOffsets];
}
/*******************************/
- (void)calcOffsets2
{
}
/*******************************/
- (void)calcOffsets
{
}
/*******************************/
- (void)linkObjects:(ScoreView *)theScore
{
    score = theScore;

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
    inView = nil;
    return self;
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
}
/*******************************/
/*********************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWHeaderText *newObj = [[NWHeaderText allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWHeaderText\n");
#endif	

}

/*******************************/

@end
