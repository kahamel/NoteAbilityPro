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
#import "NWLFwdText.h"
#import "GFWDController.h"
#import "GFWD.h"
#import "GFWDButton.h"

/*******************************/
#define MAX_FRAME_WIDTH 1.0
#define OUTLET_WIDTH (pointSize / 3)
#define OUTLET_HEIGHT (pointSize / 24)

#define FWD_MIN_WIDTH 64.0
/*******************************/
#define LOCK_HALFWIDTH 18.0
#define LOCK_HALFHEIGHT 6.0
#define LOCK_WIDTH 36.0
#define LOCK_HEIGHT 12.0
#define LOCK_OFFSET 32.0
/*******************************/
/*******************************/

@implementation NWLFwdText

static NSColor *lightOrangeColor = nil;	
/*******************************/
/*******************************/
- (id)initTextFrame:(NSRect)theFrame inView:(id)pageView
{
    self = [super initTextFrame:theFrame inView:pageView];
    if (self) {
        NSSize maxTextMin;
        maxTextMin.width = FWD_MIN_WIDTH;
        maxTextMin.height = MAXTEXT_MIN_HEIGHT * pointSize;
        [text setMinSize:maxTextMin];
        if (!lightOrangeColor) {
            lightOrangeColor = [NSColor colorWithCalibratedRed:0.5 green:0.25 blue:0.0 alpha:0.5];
        }
    }
    return self;
}
/*******************************/
- (void)setMyColor
{
	[lightOrangeColor set];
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
 	if ([[text string] length] != lastLength) {
		[self calcFWDDuration];
		lastLength = (int)[[text string] length];
	}
    [text display];
    [self drawLFwdFrame];
	[self drawDuration];
}
/*******************************/
- (void)calcFWDDuration
{
	float endBeat = -1.0;
	int endMeasure = 0;
	if (isLocked) {
		[score findKillForwardWith:[text string] :&endMeasure :&endBeat];
		if (endMeasure == 0 && endBeat == -1.0) {}
		else {
			fwdDuration = [[score editor] calcDurFrom:measureNum :beatPos to:endMeasure :endBeat inScore:score];
		}
		[self calculateDuration];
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
                if ([text superview]) {
                    [text removeFromSuperviewWithoutNeedingDisplay];
                }
                [inView addSubview:text];
                [text display];
            }
        }
        [self drawLFwdFrame];
        [self drawDuration];
        [self drawCP];
        [gfwdButton display];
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
		[self drawLFwdFrame];
		[self drawDuration];
		[gfwdButton display];
	}
}
/***********************************/
/*******************************/
- (void)drawLFwdFrame
{
    NSRect fRect;
    if ([[text string] length]) {
        [lightOrangeColor set];
        fRect = [text frame];
        fRect.origin.y -= (pointSize / 24);
        fRect.size.height += (pointSize / 12);
        if (fRect.size.width < FWD_MIN_WIDTH)
            fRect.size.width = FWD_MIN_WIDTH;			
        [DRAWER PSFwdBox:fRect.origin.x :fRect.origin.y :fRect.size.width :fRect.size.height :pointSize];
        [self displayBeatPos:fRect.origin.x :NSMaxY(fRect)];
		[[NSColor blackColor] set];
    }
}
/*******************************/
- (void)initGFWDButton
{
	NSRect bRect = NSMakeRect(x1 + LOCK_OFFSET, y2, LOCK_WIDTH, LOCK_HEIGHT);
    gfwdButton = [[GFWDButton alloc] initWithFrame:bRect];
    [gfwdButton setTag:0];
    [gfwdButton setEnabled:YES];
    [[score pageView] addSubview:gfwdButton];
    [gfwdButton setTransparent:NO];
    [gfwdButton setBordered:NO];
    [gfwdButton setButtonRect];
	[gfwdButton setImage:[NSImage imageNamed:@"lfwdButton.tiff"]];
	[gfwdButton setAlternateImage:[NSImage imageNamed:@"lfwdButtonH.tiff"]];
	[gfwdButton setTitle:@""];
    [gfwdButton setButtonType: NSButtonTypeToggle];
	[gfwdButton setState:NO];	
	[gfwdButton setAction:@selector(toggleWindow:)];
	[gfwdButton setTarget:self];
}

/*******************************/
- (void)displayBeatPos:(float)originX :(float)originY
{
    float convBeat = roundThree(beatPos);
    [DRAWER PSLFwdBeat:originX :originY :convBeat :pointSize];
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
    if (self) {
        if (!lightOrangeColor) {
            lightOrangeColor = [NSColor colorWithCalibratedRed:0.5 green:0.25 blue:0.0 alpha:0.5];
        }
	}	
    return self;
}
/*******************************/
- (void)linkObjects:(ScoreView *)theScore
{
	[super linkObjects:theScore];
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWLFwdText *newObj = [[NWLFwdText allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWLFwdText\n");
#endif	

}

/*******************************/

@end
