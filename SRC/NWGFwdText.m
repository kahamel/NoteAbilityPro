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
#import "NWGFwdText.h"
#import "GFWDController.h"
#import "GFWD.h"
#import "GFWDButton.h"

extern NSColor *darkGreenColor;
static NSColor *lightGreenColor = nil;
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

@implementation NWGFwdText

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
        if (!lightGreenColor) {
            lightGreenColor = [NSColor colorWithCalibratedRed:0.2 green:1.0 blue:0.2 alpha:0.75];
        }
        isLocked = NO;
    }
    return self;
}
/*******************************/
- (void)setMyColor
{
	[lightGreenColor set];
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
    [self drawGFwdFrame];
	[self drawDuration];
}
/*******************************/
- (void)calcFWDDuration
{
	if (isLocked) {
		fwdDuration = [[CONTROLLER gfwdController] calculateDurationOf:[text string]];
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
                if ([text superview]) {  // was in a different superview...
                    [text removeFromSuperviewWithoutNeedingDisplay];
                }
                [inView addSubview:text];
                [text display];
            }
        }
        [self drawGFwdFrame];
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
		[self drawGFwdFrame];
		[self drawDuration];
		[gfwdButton display];
	}
}
/***********************************/
/*******************************/
- (void)drawGFwdFrame
{
    NSRect fRect;
    if ([[text string] length]) {
        [darkGreenColor set];
        fRect = [text frame];
        fRect.origin.y -= (pointSize / 24);
        fRect.size.height += (pointSize / 12);
        if (fRect.size.width < FWD_MIN_WIDTH)
            fRect.size.width = FWD_MIN_WIDTH;			
        [DRAWER PSFwdBox:fRect.origin.x : fRect.origin.y : fRect.size.width :fRect.size.height :pointSize];
        [self displayBeatPos:fRect.origin.x :NSMaxY(fRect)];
		[[NSColor blackColor] set];
    }
}
/*******************************/
- (void)setCoords
{
	[super setCoords];
	[gfwdButton setFrameOrigin:NSMakePoint(x1 + LOCK_OFFSET, y2)];
	[gfwdButton setButtonRect];
	if (attachedWindow) [self adjustAttachedWindow];
}
/*******************************/
- (void)sety1:(float)yPos
{
	[super sety1:yPos];
	[gfwdButton setFrameOrigin:NSMakePoint(x1 + LOCK_OFFSET, y2)];
	[gfwdButton setButtonRect];
	if (attachedWindow) [self adjustAttachedWindow];
}
/*******************************/
- (void)setx1:(float)yPos
{
	[super setx1:yPos];
	[gfwdButton setFrameOrigin:NSMakePoint(x1 + LOCK_OFFSET, y2)];
	[gfwdButton setButtonRect];
	if (attachedWindow) [self adjustAttachedWindow];
}
/*******************************/
- (void)attachButton
{
	if (score) [[score findPageViewOfMeasure:measureNum] addSubview:gfwdButton];
}
/*******************************/
- (void)detachButton
{
	if (attachedWindow) [self forceWindowClose];
	if (gfwdButton) [gfwdButton removeFromSuperview];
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
	[gfwdButton setImage:[NSImage imageNamed:@"gfwdButton.tiff"]];
	[gfwdButton setAlternateImage:[NSImage imageNamed:@"gfwdButtonH.tiff"]];
	[gfwdButton setTitle:@""];
	[gfwdButton setButtonType: NSButtonTypeToggle];
	[gfwdButton setState:NO];	
	[gfwdButton setAction:@selector(toggleWindow:)];
	[gfwdButton setTarget:self];
}

/*******************************/
#define WINDOW_DISTANCE 10.0
#define SCROLLX 10.0		
#define SCROLLY 10.0
#define SCROLLW 234.0
#define SCROLLH 84.0
#define DOCW 214.0
#define DOCH 84.0

#define MIN_LINES_GF 5
#define MAX_LINES_GF 24
#define LINE_HEIGHT 12.25

- (float)viewHeightFrom:(NSString *)theText
{
	NSUInteger numberOfLines, index, stringLength = [theText length];
	for (index = 0, numberOfLines = 0; index < stringLength; numberOfLines++)
		index = NSMaxRange([theText lineRangeForRange:NSMakeRange(index, 0)]);
	if (numberOfLines < MIN_LINES_GF) numberOfLines = MIN_LINES_GF;
	if (numberOfLines > MAX_LINES_GF) numberOfLines = MAX_LINES_GF;
	return numberOfLines * LINE_HEIGHT;
}
/*********************/
- (NSScrollView *)createView
{
	NSString *data;
	float height;
	NSRect scrollRect = {{SCROLLX, SCROLLY}, {SCROLLW, SCROLLH}};
	NSRect docRect = {{0.0, 0.0}, {DOCW, DOCH}};
	NSScrollView *scv;	
	NSTextView *docv;
	data = [[CONTROLLER gfwdController] findCodeWithName:[text string]];
	height = [self viewHeightFrom:data];
	docRect.size.height = height;
	scrollRect.size.height = height;	
	scv = [[NSScrollView alloc] initWithFrame:scrollRect];	
	docv = [[NSTextView alloc] initWithFrame:docRect];	
	[scv setBorderType:NSBezelBorder];
	[scv setHasVerticalScroller:YES];
	[scv setHasHorizontalScroller:NO];
	[[scv verticalScroller] setControlSize:NSControlSizeSmall];
	[scv setScrollsDynamically:YES];
	[scv setDrawsBackground:YES];
	[scv setDocumentView:docv];
	[scv setAutoresizingMask:NSViewMinYMargin];
	[[scv documentView] setFont:[NSFont fontWithName:@"Arial" size:11.0]];
	data = [[CONTROLLER gfwdController] findCodeWithName:[text string]];
	if (data) [[scv documentView] setString:data];
	return scv;
}	
/*******************************/
- (MAAttachedWindow *)attachedWindow { return attachedWindow; }
/*******************************/
- (void)toggleWindow:(id)sender
{

	NSWindow *mainWindow =  [[score documentView] window];

	NSScrollView *view;
	NSRect fullRect;
	NSString *data;
    if (!attachedWindow) {
		if ([score multiPageDisplay]) [score forcePageFromMeasure:measureNum];		
		view = [self createView];
		NSPoint buttonPoint = NSMakePoint(NSMidX([gfwdButton frame]),
                                          NSMidY([gfwdButton frame]));
		buttonPoint = [[mainWindow contentView] convertPoint:buttonPoint fromView:[score pageView]];
        attachedWindow = [[MAAttachedWindow alloc] initWithView:view 
                                                attachedToPoint:buttonPoint 
                                                inWindow:mainWindow
                                                onSide:MAPositionRight 
                                                atDistance:WINDOW_DISTANCE
												withTitle:[text string]];
        [mainWindow addChildWindow:attachedWindow ordered:NSWindowAbove];
		[self prepareEdit];
    } 
	else {
		data = [(NSTextView *)[attachedWindow textView] string];
		if (data) [[CONTROLLER gfwdController] updateCodeWithName:[text string] with:data];
		[mainWindow removeChildWindow:attachedWindow];
        [attachedWindow orderOut:self];
        attachedWindow = nil;
		fullRect = [self getExtendedEraseRect];
		[self calcFWDDuration];
		fullRect = NSUnionRect(fullRect, [self getExtendedEraseRect]);
		[score doCache:fullRect];		
    }
}
/*******************************/
- (void)forceRedraw
{
	NSRect fullRect = [self getExtendedEraseRect];
	[self calcFWDDuration];
	fullRect = NSUnionRect(fullRect, [self getExtendedEraseRect]);
	[score doCache:fullRect];		
}	
/*******************************/
- (void)adjustAttachedWindow
{
	NSPoint buttonPoint = NSMakePoint(NSMidX([gfwdButton frame]), NSMidY([gfwdButton frame]));
	if ([score multiPageDisplay]) 
		buttonPoint = [[[[score documentView] window] contentView] convertPoint:buttonPoint fromView:[score findPageViewOfMeasure:measureNum]];
	else	
		buttonPoint = [[[[score documentView] window] contentView] convertPoint:buttonPoint fromView:[score pageView]];
	[attachedWindow setPoint:buttonPoint side:MAPositionRight];
}
/*******************************/
- (void)forceWindowClose
{
	if (attachedWindow) {
		[self toggleWindow:self];
	}
}
/*******************************/
- (void)prepareEdit
{
	NSTextView *tv;
	if (attachedWindow) {
		[attachedWindow makeKeyWindow];
		tv = [attachedWindow textView];
		[tv setSelectedRange:NSMakeRange([[tv string] length],0)];
		[tv setString:@""];
	}
}
/*******************************/
- (GFWDButton *)gfwdButton { return gfwdButton; }
- (BOOL)isLocked { return isLocked; }
- (void)setIsLocked:(BOOL)yesOrNo { isLocked = yesOrNo; }
/*******************************/
- (void)calcOffsets
{
	[self calcFWDDuration];
	[super calcOffsets];
}
/*******************************/
- (void)displayBeatPos:(float)originX :(float)originY
{
    float convBeat = roundThree(beatPos);
    [DRAWER PSGFwdBeat:originX :originY :convBeat :pointSize];
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
	    [aCoder encodeBool:isLocked forKey:@"isLocked"];
	}
	else {
		[aCoder encodeValuesOfObjCTypes:"c", &isLocked];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
    int activity = [CONTROLLER activity];
	if ([CONTROLLER importFromIPad] == YES) {
	    isLocked = [aDecoder decodeBoolForKey:@"isLocked"];
	}
	else {
		[aDecoder decodeValuesOfObjCTypes:"c", &isLocked];
	}
	if (!lightGreenColor) {
		lightGreenColor = [NSColor colorWithCalibratedRed:0.2 green:1.0 blue:0.2 alpha:0.75];
	}
	if (activity == PASTING || activity == EXACT_PASTING || activity == UNDO) {
		[self initGFWDButton];
	}
    return self;
}
/*******************************/
- (void)linkObjects:(ScoreView *)theScore
{
	[super linkObjects:theScore];
	[self initGFWDButton];
	[self attachButton];	
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
	[newObj setIsLocked:isLocked];
}
/*******************************/
- (void)textDidChange:(NSNotification *)aNotification
{
	[super textDidChange:aNotification];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWGFwdText *newObj = [[NWGFwdText allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWGFwdText\n");
#endif	

}

/*******************************/

@end
