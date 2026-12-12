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
/*********************************************************************/
@implementation OverView
/*********************************************************************/
#define DEFAULTWIDTH 68
#define DEFAULTHEIGHT 88
#define VIEWWIDTH 288
#define VIEWHEIGHT 144
#define MIDWIDTH 144
#define MIDHEIGHT 72
#define SIZEDIV 9
#define DSIZEDIV 18
extern NSColor *lizColor;
extern NSColor *keithColor;
static NSFont *font = nil; 
static NSPoint viewOrigin;
static NSColor *middleCColor = nil;

/*********************************************************************/
- (id)initWithFrame:(NSRect)frameRect
{
    self = [super initWithFrame:frameRect];
    if (self) {
        pageRect = NSMakeRect(MIDWIDTH - DEFAULTWIDTH/2, MIDHEIGHT - DEFAULTHEIGHT/2, DEFAULTWIDTH, DEFAULTHEIGHT);
        viewRect = NSMakeRect(0.0, 0.0, 0.0, 0.0);
        viewOrigin = pageRect.origin;
        scale = 1.0;
        if (!font) font = [NSFont fontWithName:@"Lucida Grande" size:240.0/SIZEDIV];
        if (!middleCColor) middleCColor = [NSColor colorWithCalibratedRed:.8 green:.8 blue:1.0 alpha:1.0];
    }
    return self;
}
/*********************************************************************/
- (void)updateView:(id)score
{
    if ([score isKindOfClass:[ScoreView class]]) {
        [self setScaleFrom:score];
        [self setPageRect];
        [self setViewRect];	
		[self display];
    }
}
/*********************************************************************/
- (void)setController:(Controller *)theController
{
    controller = theController;
}
/*********************************************************************/
- (BOOL)acceptsFirstMouse:(NSEvent *)theEvent;
{
    return(YES);
}
/*********************************************************************/
- (void)drawStaves:(id)score :(int)cPage :(NSRect)pRect
{
    float red = (SIZEDIV / scale);
    float originX = pRect.origin.x;
    float originY = pRect.origin.y;
    float xPos1, yPos1, xPos2, yPos2;
    NSEnumerator *enumerator, *sEnumerator;
    System *system;
    NWStaff *staff;
    NWSystemBrace *brace;
    Page *page;
    if (pRect.size.width > 0.0) {
		if (cPage < [[score pageList] count]) {
			[[NSColor blackColor] set];
			page = [[score pageList] objectAtIndex:cPage];
			if (page) {
				enumerator = [[page systemList] objectEnumerator];
				while ((system = [enumerator nextObject])) {
					sEnumerator = [[system staffList] objectEnumerator];
					while ((staff = [sEnumerator nextObject])) {
						xPos1 = originX + ([staff x1] / red);
						xPos2 = originX + ([staff x2] / red);
						yPos1 = originY + ([staff y1] / red);
                        [DRAWER drawLineWithWidth:xPos1 :yPos1 :xPos2 :yPos1 :24.0 / red];
					}
					brace = [system brace];
					xPos1 = originX + ([brace x1] / red);
					yPos1 = originY + ([brace top] / red);
					yPos2 = originY + ([brace bottom] / red);
                    [DRAWER drawLineWithWidth:xPos1 :yPos1 :xPos1 :yPos2 :6.0 / red];
				}
			}
		}
    }
}
/**********************************/
- (BOOL)checkScroll:(id)score :(NSPoint)mLoc :(NSPoint *)offset
{
    float originX = viewRect.origin.x;
    float width = viewRect.size.width;
	float midX = originX + (width / 2.0);
	if ([score multiPageDisplay]) {
		if (midX < pageRect.origin.x && [score cPage] > 0) {
			[score previousPage];
//			offset->x -=(pageRect.size.width);
			[self setViewRect];
			return YES;
		}
		else if (midX > NSMaxX(pageRect) && [score cPage] < [[score pageViewList] count]-1) {
			[score nextPage];
//			offset->x +=(pageRect.size.width);
			[self setViewRect];
			return YES;
		}
	}
	return NO;
}
/**********************************/
- (void)mouseDown:(NSEvent *)event
{
    BOOL waiting = YES;
	BOOL didScroll;
    NSRect updateRect;
    NSPoint lastLoc, offset;
    NSPoint mLoc = [event locationInWindow];
    int checkMask = (NSEventMaskLeftMouseDragged | NSEventMaskLeftMouseUp);
    ScoreView *score = [controller scoreView];
    mLoc = [self convertPoint:mLoc fromView:nil];
    if ([score isKindOfClass:[ScoreView class]]) {
		[score setDragOverview:YES];
		if (NSPointInRect(mLoc, viewRect)) {
			lastLoc = mLoc;
			offset.x = mLoc.x - viewRect.origin.x;
			offset.y = mLoc.y - viewRect.origin.y;
			while (waiting) {
				event = [[self window] nextEventMatchingMask:checkMask];
				mLoc = [event locationInWindow];
				mLoc = [self convertPoint:mLoc fromView:nil];
				if (mLoc.x != lastLoc.x || mLoc.y != lastLoc.y) {
					updateRect = viewRect;
					[self constrainRect:score :mLoc :offset];
					if ([score multiPageDisplay]) {
						didScroll = [self checkScroll:score :mLoc :&offset];
						if (!didScroll) [self scrollScore:score];
						[self display];
					}
					else {
						[self scrollScore:score];
						[self display];
					}
					lastLoc = mLoc;
				}
				waiting = ([event type] != NSEventTypeLeftMouseUp);
			}
		}
		[score setDragOverview:NO];
		[self scrollScore:score];
    }
}

/*********************************************************************/
- (void)constrainRect:(id)score :(NSPoint)mLoc :(NSPoint)off
{
    float newX = mLoc.x - off.x;
    float newY = mLoc.y - off.y;
    float width = viewRect.size.width;
    float height = viewRect.size.height;
	if ([score multiPageDisplay]) {
		if (newY < pageRect.origin.y) newY = pageRect.origin.y;
		else if (newY + height > NSMaxY(pageRect)) newY = NSMaxY(pageRect)-height;
		if (viewOrigin.x == pageRect.origin.x) {
			if (newX < pageRect.origin.x) newX = pageRect.origin.x;
		}
		viewRect = NSMakeRect(newX, newY, width, height);
	}
	else {
		if (newX < pageRect.origin.x) newX = pageRect.origin.x;
		else if (newX + width > NSMaxX(pageRect)) newX = NSMaxX(pageRect)-width;
		if (newY < pageRect.origin.y) newY = pageRect.origin.y;
		else if (newY + height > NSMaxY(pageRect)) newY = NSMaxY(pageRect)-height;
		viewRect = NSMakeRect(newX, newY, width, height);
	}
}
/*********************************************************************/
- (void)scrollScore:(id)score
{
    float red = (SIZEDIV / scale);
    float originX = (viewRect.origin.x - pageRect.origin.x) * red;
    float originY = (viewRect.origin.y - pageRect.origin.y) * red;
	if ([score multiPageDisplay]) {
		originX += [[score cPageView] multiPageStartX];
	}
	[[NSApp mainWindow] makeKeyAndOrderFront:self];
	[score scrollToOrigin:originX :originY];
}
/*********************************************************************/
- (void)setPageRect
{
    ScoreView *score = [controller scoreView];
    NSRect pRect;
    float red;
    float originX;
    float originY;
    if ([score isKindOfClass:[ScoreView class]]) {
        pRect = [score docRect];
        red = (SIZEDIV / scale);
        originX = MIDWIDTH - (pRect.size.width / (red * 2));
        originY = MIDHEIGHT - (pRect.size.height / (red * 2));
        pageRect = NSMakeRect(originX, originY, pRect.size.width / red, pRect.size.height / red);
    }
}
/*********************************************************************/
- (void)setViewRect
{
    ScoreView *score = [controller scoreView];
    NSRect sRect;
    float red;
    float originX;
    float originY;
    if ([score isKindOfClass:[ScoreView class]]) {
        if (@available(macOS 14.0, *)) {
            sRect = [score documentVisibleRect];
        } else {
            sRect = [score docRect];  // should never be called
        }
		if ([score multiPageDisplay]) {
			viewOrigin = pageRect.origin;
			viewOrigin.x -= ([score cPage] * pageRect.size.width);
		}
		else viewOrigin = pageRect.origin;
		red = (SIZEDIV / scale);
		originX = viewOrigin.x + (sRect.origin.x / red);
		originY = viewOrigin.y + (sRect.origin.y / red);
		viewRect = NSMakeRect(originX, originY, sRect.size.width / red, sRect.size.height / red);
	}
}
/*********************************************************************/
- (void)displayPageNumber:(int)cPage :(NSRect)pRect
{
	NSString *string = [NSString stringWithFormat:@"%d", cPage + 1];
	float sWidth = [CONTROLLER widthOfString:font :string];
    float originX = NSMidX(pRect) - (sWidth / 2);
	float originY = NSMidY(pRect) - 100.0/(SIZEDIV / scale);
    [DRAWER placeColouredCharAt:(char *)[string UTF8String] :originX :originY :font :keithColor];
}
/*********************************************************************/
- (void)drawScorePage:(id)score :(int)cPage :(NSPoint)origin
{
	NSRect tempRect = pageRect;
	tempRect.origin.x = origin.x;
	tempRect.origin.y = origin.y;
    [[NSColor whiteColor] set];
    NSRectFill(tempRect);
    [[NSColor blackColor] set];
    NSFrameRect(tempRect);
	[self drawStaves:score :cPage :tempRect];
	[self displayPageNumber:cPage :tempRect];
}
/*********************************************************************/
#define OVERVIEWLINEWIDTH 1.0
/*********************************************************************/
- (void)drawRect:(NSRect)rects
{
	NSPoint origin = pageRect.origin;
    ScoreView *score = [controller scoreView];
	int cPage;
    [[NSColor lightGrayColor] set];
    NSRectFill([self bounds]);
	if ([score isKindOfClass:[ScoreView class]]) {
		cPage = [score cPage];
		[self drawScorePage:score :cPage :origin];

 //   drawDoubleRLineWithWidth(pageRect.origin.x + OVERVIEWLINEWIDTH, pageRect.origin.y - OVERVIEWLINEWIDTH, pageRect.size.width, 0.0, 0.0, pageRect.size.height, OVERVIEWLINEWIDTH);
		if ([score multiPageDisplay]) {
			if ([score cPage] > 0 ) {
				origin.x = pageRect.origin.x - pageRect.size.width;
				[self drawScorePage:score :cPage-1 :origin];
			}
			if ([score cPage] < [[score pageViewList] count] - 1 ) {
				origin.x = pageRect.origin.x + pageRect.size.width;
				[self drawScorePage:score :cPage+1 :origin];
			}
		}
		[middleCColor set];
		NSRectFillUsingOperation(viewRect, NSCompositingOperationPlusDarker);
	//	[self displayPageNumber:score];
	}
}
/*********************************************************************/
- (void)setScaleFrom:(id)theScore
{
    NSRect pRect;
    if ([theScore isKindOfClass:[ScoreView class]]) {
        pRect = [theScore docRect];
        if (pRect.size.height > pRect.size.width) {
            scale = 1200 / pRect.size.height;
        }
        else scale = 1200 / pRect.size.width;
    }
	font = [NSFont fontWithName:@"Helvetica" size:240.0/(SIZEDIV / scale)];
}
/*********************************************************************/
@end
