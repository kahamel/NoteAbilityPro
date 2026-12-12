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

#import "JumpView.h"
#import "ScoreView.h"

extern NSColor *backgroundColor;

static NSColor *color1 = nil;
static NSColor *color2 = nil;
static NSColor *color3 = nil;

@implementation JumpView

/***************************/
- (void)setNAScore:(ScoreView *)theScore
{
	score = theScore;
}
/***************************/
- (void)resetCursorRects
{
    NSRect visible = [self bounds];
    if (!NSIsEmptyRect(visible)) {
        [self addCursorRect:visible cursor:[NSCursor arrowCursor]];
	}
}
/***************************/
- (BOOL)isOpaque
{
	return NO;
}
/***************************/
- (id)initWithFrame:(NSRect)frameRect {
    
	if ((self = [super initWithFrame:frameRect]) != nil) {
		jumpFont = [NSFont fontWithName:@"Helvetica" size:13.0];
    }
	return self;	
}
/***********************************/
- (void)updateView
{
	[self display];
}
/***********************************/
- (void)drawRect:(NSRect)rect 
{
    [[NSColor whiteColor] set];
    NSRectFill([self bounds]);
    [[NSColor blueColor] set];
    NSFrameRectWithWidth([self bounds], 0.5);
	[super drawRect:rect];
	if (score) {
		[self drawScoreGrid];
	}
}
/***********************************/
#define BASE_Y 5.0
#define X_INSET 4.0
#define WIDTH_INSET (X_INSET * 2.0)
#define LINE_HEIGHT 18.0

#define NUM_OFFSET 4.0

-(void)drawScoreGrid
{
	NSRect frame = [self frame];
	char num[6];
	int markerMeasure;
	NSRect drawRect;
	float width = frame.size.width - WIDTH_INSET;
	int numPages, i, j, numMeasures;
	float pWidth, xPos, markerPos, tickPos, mDist;
	int cPage = [score cPage];
	NSMutableArray *pList = [score pageList];
	numPages = (int)[pList count];
	pWidth = width / numPages;
	xPos = X_INSET;	
	markerMeasure = [score cMeasure];
	
	drawRect = NSMakeRect(xPos, 1.0, pWidth, frame.size.height-2.0);
	for (i = 0; i < numPages; ++i) {
		if (i == cPage) [color3 set];
		else if (i % 2 == 0) [color1 set];
		else [color2 set];
		NSRectFill(drawRect);
		drawRect.origin.x += pWidth;
	}
	[[NSColor darkGrayColor] set];
    [DRAWER drawRLineWithWidth:X_INSET  :BASE_Y :width :0.0 :1.0];
	xPos = X_INSET;
	[[NSColor blackColor] set];
	sprintf((char *)num, "%d", 1); 
	[DRAWER placeCharAt:(char *)num : xPos + NUM_OFFSET : BASE_Y : jumpFont];
	if (pWidth > 100.0) {
		numMeasures = [[pList objectAtIndex:0] totalMeasures];
		tickPos = xPos;
		mDist = pWidth / numMeasures;
		for (j = 0; j < numMeasures - 1; ++j) {
			tickPos += mDist;
			[DRAWER drawRLineWithWidth:tickPos : BASE_Y : 0.0  : 5.0 : 1.0];
		}
	}
	xPos += pWidth;
	for (i = 1; i < numPages; ++i) {
		if (pWidth > 100.0) {
			[DRAWER drawRLineWithWidth:xPos : BASE_Y : 0.0  : LINE_HEIGHT : 0.5];
			sprintf((char *)num, "%d", i+1); 
			[DRAWER placeCharAt:(char *)num : xPos + NUM_OFFSET : BASE_Y : jumpFont];
			numMeasures = [[pList objectAtIndex:i] totalMeasures];
			tickPos = xPos;
			mDist = pWidth / numMeasures;
			for (j = 0; j < numMeasures - 1; ++j) {
				tickPos += mDist;
				[DRAWER drawRLineWithWidth:tickPos : BASE_Y : 0.0  : 5.0 : 1.0];
			}			
		}
		else if (pWidth > 60.0) {
				[DRAWER drawRLineWithWidth:xPos : BASE_Y : 0.0  : LINE_HEIGHT : 0.5];
				sprintf((char *)num, "%d", i+1); 
				[DRAWER placeCharAt:(char *)num : xPos + NUM_OFFSET : BASE_Y : jumpFont];
		}
		else if (pWidth > 30.0) {
			if(i % 2 == 1) {
				[DRAWER drawRLineWithWidth:xPos : BASE_Y : 0.0  : LINE_HEIGHT : 0.5];
				sprintf((char *)num, "%d", i+1); 
				[DRAWER placeCharAt:(char *)num : xPos + NUM_OFFSET : BASE_Y : jumpFont];
			}
		}
		else if (pWidth > 15.0) {
			if(i % 5 == 4) {
				[DRAWER drawRLineWithWidth:xPos : BASE_Y : 0.0  : LINE_HEIGHT : 0.5];
				sprintf((char *)num, "%d", i+1); 
				[DRAWER placeCharAt:(char *)num : xPos + NUM_OFFSET : BASE_Y : jumpFont];
			}
		}
		else {
			if(i % 10 == 9) {
				[DRAWER drawRLineWithWidth:xPos : BASE_Y : 0.0  : LINE_HEIGHT : 0.5];
				sprintf((char *)num, "%d", i+1); 
				[DRAWER placeCharAt:(char *)num : xPos + NUM_OFFSET : BASE_Y : jumpFont];
			}
		}
		xPos += pWidth;
	}
	[[NSColor blueColor] set];
	markerPos = X_INSET + (cPage * pWidth) + ([score measurePortion :cPage :markerMeasure] * pWidth);
	[DRAWER drawRLineWithWidth:markerPos : 1.0 : 0.0  : 16.0 : 2.0];
}

/**********************************/
- (void)mouseDown:(NSEvent *)event
{
    BOOL waiting = YES;
	NSRect frame = [self frame];
	float width = frame.size.width - WIDTH_INSET;
    NSPoint lastLoc;
    NSPoint mLoc = [event locationInWindow];
    int checkMask = (NSEventMaskLeftMouseDragged | NSEventMaskLeftMouseUp);
	float pWidth = (width / [[score pageList] count] ); 
    mLoc = [self convertPoint:mLoc fromView:nil];
	lastLoc = mLoc;
    if (mLoc.x < 0.0) mLoc.x = 0.0;
	[self findMeasureFrom:mLoc :pWidth :width];
	while (waiting) {
		event = [[self window] nextEventMatchingMask:checkMask];
		mLoc = [event locationInWindow];
		mLoc = [self convertPoint:mLoc fromView:nil];
		if (mLoc.x != lastLoc.x) {
            if (mLoc.x < 0.0) mLoc.x = 0.0;
			[self findMeasureFrom:mLoc :pWidth :width];
		}
		lastLoc = mLoc;
        waiting = ([event type] != NSEventTypeLeftMouseUp);
		[self display];
	}
	[self display];
	[[self window] makeFirstResponder:[score documentView]]; 
}
/*****************************/
- (void)findMeasureFrom:(NSPoint)mLoc :(float)pWidth :(float)entireWidth
{
	float mouseX = mLoc.x - X_INSET;
	int thisPage = (int)(mouseX / pWidth);
	Page *page;
	if (thisPage >= (int)[[score pageList] count]) thisPage = (int)[[score pageList] count] - 1;
	page = [[score pageList] objectAtIndex:thisPage];
	int fMeasure = [page firstMeasure];
	int numMeasures = [page lastMeasure] - fMeasure + 1;
	float xStart = (pWidth * thisPage) + X_INSET;
	int mNum = (int)(((mouseX - xStart) / pWidth) * numMeasures) + fMeasure;
	if (mNum < 0) mNum = 0;
	if (mNum >= [[score mInfoList] count]) mNum = (int)[[score mInfoList] count] - 1;
	[score jumpMeasure:mNum + 1];
}
/*****************************/
- (void)awakeFromNib
{
	if (!color1) {
		color1 = [NSColor colorWithCalibratedRed:0.8 green:.9 blue:.9 alpha:1.0] ;
		color2 = [NSColor colorWithCalibratedRed:0.8 green:.95 blue:.95 alpha:1.0];
		color3 = [NSColor colorWithCalibratedRed:0.9 green:1.0 blue:.9 alpha:1.0];
	}		
}
- (BOOL)acceptsFirstResponder {return YES;}
- (BOOL)acceptsFirstMouse:(NSEvent *)theEvent { return YES; }
- (BOOL)canBecomeKeyView{ return NO; }
/***********************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC Jumpiew\n");
#endif	
	return;
}
/***********************************/
@end
