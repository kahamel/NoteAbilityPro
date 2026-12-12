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
#import "NWKillFwdText.h"
/*******************************/
#define MAX_FRAME_WIDTH 1.0
#define OUTLET_WIDTH (pointSize / 3)
#define OUTLET_HEIGHT (pointSize / 24)
#define FWD_MIN_WIDTH 72.0
#define BAR_LINE_WIDTH 0.5

/*******************************/
/*******************************/

@implementation NWKillFwdText

/*******************************/
/*******************************/
- (id)initTextFrame:(NSRect)theFrame inView:(id)pageView
{
    self = [super initTextFrame:theFrame inView:pageView];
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
    [self drawKillFwdFrame];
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
        [self drawKillFwdFrame];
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
		[self drawKillFwdFrame];
	}
}
/***********************************/
/*******************************/
/*******************************/
- (void)drawKillFwdFrame
{
    NSRect fRect;
    if ([[text string] length]) {
        [[NSColor redColor] set];
        fRect = [text frame];
        fRect.origin.y -= (pointSize / 24);
        fRect.size.height += (pointSize / 12);
        if (fRect.size.width < FWD_MIN_WIDTH)
            fRect.size.width = FWD_MIN_WIDTH;			
        [DRAWER PSKillFwdBox:fRect.origin.x :fRect.origin.y :fRect.size.width :fRect.size.height :pointSize];
        [self displayBeatPos:fRect.origin.x :NSMaxY(fRect)];
		[[NSColor blackColor] set];
    }
}
/*******************************/
- (void)calculateDuration
{
	[score checkKillFwdMove:[text string]];
}
/*******************************/
- (void)calcFWDDuration
{
	fwdDuration = 0.0;
	[self calculateDuration];
}
/*******************************/
- (void)displayBeatPos:(float)originX :(float)originY
{
    float convBeat = roundThree(beatPos);
    [DRAWER PSKillFwdBeat:originX :originY :convBeat :pointSize];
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
- (void)linkObjects:(ScoreView *)theScore
{
	[super linkObjects:theScore];
	[self getExtendedEraseRect];	
}
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect = [text frame];
	if (theRect.size.width < FWD_MIN_WIDTH) theRect.size.width = FWD_MIN_WIDTH;
	theRect.origin.y -= pointSize * .5;	
	theRect.size.height += (pointSize * 2.5);
	return NSInsetRect(theRect, pointSize*-.25, pointSize * -.25);	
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
    NWKillFwdText *newObj = [[NWKillFwdText allocWithZone:zone] init];
    [self copyDataTo:newObj];
	
    return newObj;
}
/*******************************/
- (NSRect)getControlRect1;
{
    NSRect theRect = [text frame];
	theRect.size.height += 12.0;
	if (theRect.size.width < FWD_MIN_WIDTH) theRect.size.width = FWD_MIN_WIDTH;
	return theRect;
}

/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWKillFwdText\n");
#endif	

}

/*******************************/

@end
