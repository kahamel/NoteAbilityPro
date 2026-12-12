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
#import "BreakPointView.h"
#import "BreakPoint.h"
#import "NWImportBPF.h"
#import "Controller.h"
#import "ScoreView.h"
#import "Editor.h"
#import "KHMarker.h"


@implementation BreakPointView


#define MARKER_MIN 2.0
#define FRAME_WIDTH 500.0
#define FRAME_HEIGHT 160.0
#define GRID_LEFT 20.0
#define GRID_RIGHT 10.0
#define GRID_TOP 180.0
#define GRID_BOTTOM 20.0
#define TEXT_OFF 3.0
#define TEXT_OFF2 5.0
#define TEXT_SIZE 8.0
#define GRID_DISTANCE_Y 40.0
#define GRID_DISTANCE_X (frameWidth / 10.0)
#define GRID_START GRID_BOTTOM+GRID_DISTANCE_Y
#define NUM_LINES 4
#define GRID_TEMPO 30
#define START_TEXT2 2.0
#define START_TEXT 3.0
#define CHAR_WIDTH 2.5
#define TEXT_BOTTOM 10.0
//#define OVAL_WIDTH 4.0
//#define OVAL_HWIDTH (OVAL_WIDTH/2.0)
#define OVAL_LWIDTH 0.5
#define MARKER_WIDTH 6.0
#define MARKER_HWIDTH (MARKER_WIDTH/2.0)
#define TEXT_UP 2.0
#define GRAPH_LWIDTH 0.5

static id originalBPF = nil;
/**********************************/
- (id)initWithFrame:(NSRect)frameRect
{
	if ((self = [super initWithFrame:frameRect]) != nil) {
		font = [NSFont fontWithName:@"Helvetica" size:TEXT_SIZE];
        
		currentBPF = nil;
		displayLayer = 0;
	}
	return self;
}
/**********************************/
- (BOOL)acceptsFirstMouse:(NSEvent *)event { return YES; }
/**********************************/
#define DOMAIN_SHIFT 5.0
/**********************************/
- (void)incrementWhichMarker:(id)sender
{
	int value = [sender intValue];
	[whichMarkerOutlet setIntValue:value];
	[self display];					

}
/**********************************/
- (void)countMarkers
{
	int mMax;
	if (!currentBPF) {
		[markerStepper setMaxValue:0];
		[whichMarkerOutlet setIntValue:0];
	}
	else {
		mMax = (int)[[currentBPF markerArray] count];
		if ([whichMarkerOutlet intValue] > mMax) [whichMarkerOutlet setIntValue:mMax];
		[markerStepper setMaxValue:mMax];
	}
}
/**********************************/
- (void)shiftMarker:(id)sender;
{
	int direction = (int)[(NSButton *)sender tag];
	KHMarker *mark;
	int whichMark = [whichMarkerOutlet intValue];
	if (currentBPF &&  whichMark > 0 && whichMark <= [[currentBPF markerArray] count]) {
		mark = [[currentBPF markerArray] objectAtIndex:whichMark - 1];
		[mark setStartPos:[mark startPos] + (direction * DOMAIN_SHIFT)];
		if ([mark startPos] < 0.0) [mark setStartPos:0.0];
		if ([mark startPos] > [currentBPF domain]) [mark setStartPos:[currentBPF domain]];
		if (whichMark > 1) {
			if ([mark startPos] <= [[[currentBPF markerArray] objectAtIndex:whichMark-2] startPos])
				[mark setStartPos:[[[currentBPF markerArray] objectAtIndex:whichMark-2] startPos] + 1.0];
		}
		if (whichMark < [[currentBPF markerArray] count]) {
			if ([mark startPos] >= [[[currentBPF markerArray] objectAtIndex:whichMark] startPos])
				[mark setStartPos:[[[currentBPF markerArray] objectAtIndex:whichMark] startPos] - 1.0];
		}
		[self display];
	}
}
/**********************************/
- (void)removeThisMarker:(id)sender
{
	int whichMark = [whichMarkerOutlet intValue];
	if (currentBPF &&  whichMark > 0 && whichMark <= [[currentBPF markerArray] count]) {
		[[currentBPF markerArray] removeObjectAtIndex:whichMark-1];
	}
	[self countMarkers];
	[self display];
}
/**********************************/
- (float)findMaxY
{
	NSMutableArray *whichArray;
	NSEnumerator *enum1;
	BreakPoint *bpf;
	float maxY = 0.0;
	float cY = 0.0;
	if (currentBPF) {
		if (displayLayer == 0) whichArray = [currentBPF bpfArray];
		else if (displayLayer == 1) whichArray = [currentBPF bpf2Array];
		else if (displayLayer == 2) whichArray = [currentBPF bpf3Array];
		else if (displayLayer == 3) whichArray = [currentBPF bpf4Array];
		else if (displayLayer == 4) whichArray = [currentBPF bpf5Array];
		else if (displayLayer == 5) whichArray = [currentBPF bpf6Array];
		else whichArray = nil;
		enum1 = [whichArray objectEnumerator];
		while ((bpf = [enum1 nextObject])) {
			cY = [bpf getY];
			if (cY > maxY) maxY = cY;
		}
	}
	return maxY;
}
/**********************************/
#define MIN_DENSITY 20
- (void)generateMarkers:(id)sender
{
	float y1, y2, y3;
	NSMutableArray *whichArray;
	NSEnumerator *enum1;
	BreakPoint *bpf;
	float prevMarker = -20.0;
	float cx, maxY;
	y1 = y2 = y3 = 0.0;
	int mCounter = 1;
	if (currentBPF) {
		if (displayLayer == 0) whichArray = [currentBPF bpfArray];
		else if (displayLayer == 1) whichArray = [currentBPF bpf2Array];
		else if (displayLayer == 2) whichArray = [currentBPF bpf3Array];
		else if (displayLayer == 3) whichArray = [currentBPF bpf4Array];
		else if (displayLayer == 4) whichArray = [currentBPF bpf5Array];
		else if (displayLayer == 5) whichArray = [currentBPF bpf6Array];
		else whichArray = nil;
		enum1 = [whichArray objectEnumerator];
		maxY = [self findMaxY];
		while ((bpf = [enum1 nextObject])) {
			y1 = y2;
			y2 = y3;
			y3 = [bpf getY];
			if (y3 < 0.1 * maxY && y1 > 0.5 * maxY) {
				cx = [bpf getX];
				if (cx - prevMarker >= MIN_DENSITY) {
					prevMarker = cx;
					[self insertNewMarkerAt:cx using:[NSString stringWithFormat:@"m%d", mCounter]];
					mCounter++;
				}
			}
			else if (y3 > 0.5 * maxY && y1 < 0.1 * maxY) {
				cx = [bpf getX];
				if (cx - prevMarker >= MIN_DENSITY) {
					prevMarker = cx;
					[self insertNewMarkerAt:cx using:[NSString stringWithFormat:@"m%d", mCounter]];
					mCounter++;
				}
			}
		}
	}
	[self display];
}
/**********************************/
- (void)removeLastMarker:(id)sender
{
	if (currentBPF && [[currentBPF markerArray] count]) {
		[[currentBPF markerArray] removeLastObject];
		[self display];
	}
	[self countMarkers];
}
/**********************************/
- (void)removeAllMarkers:(id)sender
{
	if (currentBPF && [[currentBPF markerArray] count]) {
		[[currentBPF markerArray] removeAllObjects];
		[self display];
	}
	[self countMarkers];
}
/**********************************/
- (void)setDisplayLayer:(id)sender
{
	displayLayer = (int)[sender selectedTag];
	[self display];
}
/**********************************/
- (void)loadNextBPF:(id)sender
{
	NWImportBPF *nextOne = nil;
	if (currentBPF) {
	}
	nextOne = [CONTROLLER nextBPF:originalBPF];
	if (nextOne) [self loadBPF:nextOne];
	[self countMarkers];
}
/***************************************/
- (void)saveBPFData:(id)sender
{
	if (originalBPF) {
		[originalBPF setBPFTitle:[messageOutlet stringValue]];
		[originalBPF setRange:[rangeOutlet floatValue]];
		[originalBPF setDomain:[domainOutlet floatValue]];
		[originalBPF setRangeOffset:[rangeOffsetOutlet floatValue]];
		[originalBPF copyBPFArrayFrom:[currentBPF bpfArray]];
		[originalBPF copyBPF2ArrayFrom:[currentBPF bpf2Array]];
		[originalBPF copyBPF3ArrayFrom:[currentBPF bpf3Array]];
		[originalBPF copyBPF4ArrayFrom:[currentBPF bpf4Array]];
		[originalBPF copyBPF5ArrayFrom:[currentBPF bpf5Array]];
		[originalBPF copyBPF6ArrayFrom:[currentBPF bpf6Array]];
		[originalBPF copyMarkerArrayFrom:[currentBPF markerArray]];
		[originalBPF adjustBPFDuration:[bpfDurationOutlet floatValue]];
		[[originalBPF score] updateImage:originalBPF];
	}
	[self loadNextBPF:self];
}
/***************************************/
- (void)clearBPF:(id)sender
{
	currentBPF = nil;
	originalBPF = nil;
	[self countMarkers];
	[self display];
}
/***************************************/
- (void)loadBPF:(NWImportBPF *)bpf
{
	float durValue;
	char numberString[12];
	if (bpf) {
		originalBPF = bpf;
		currentBPF = [bpf copy];
		[messageOutlet setStringValue:[currentBPF title]];
		[rangeOutlet setFloatValue:[currentBPF range]];
		[domainOutlet setFloatValue:[currentBPF domain]];
		[rangeOffsetOutlet setFloatValue:[currentBPF rangeOffset]];
		displayLayer = 0;
		[displayLayerOutlet selectCellAtRow:0 column:0];
		durValue = roundThree([currentBPF bpfDuration]);
		sprintf((char *)numberString, "%.3f", durValue);
		[bpfDurationOutlet setStringValue:[NSString stringWithCString:(char *)numberString encoding:NSUTF8StringEncoding]];
		[self display];
	}
}
/**********************************/
- (void)update:(id)sender
{
	[self display];
}
/**********************************/
- (void)adjustMarker:(KHMarker *)mark at:(int)index from:(float)previousX to:(float)currentX using:(float)width :(float)domain
{
	float oldX = ((float)(previousX - GRID_LEFT) / width) * domain;
	float newX = ((float)(currentX - GRID_LEFT) / width) * domain;
	[self adjustBeatPointsFrom:oldX to:newX withMarker:index :domain];
	[mark setStartPos:newX];	
	[xOutlet setFloatValue:newX];
	
}
/**********************************/
- (void)adjustBeatPointsFrom:(float)prevX to:(float)currentX withMarker:(int)index :(float)domain
{
	float startX, endX, diff, cx;
	BreakPoint *bpf;
	NSEnumerator *enum1;
	if (index == 0) startX = 0.0;
	else startX = [[[currentBPF markerArray] objectAtIndex:index-1] startPos];
	if (index == [[currentBPF markerArray] count] - 1) endX = domain;
	else endX = [[[currentBPF markerArray] objectAtIndex:index+1] startPos];
	if (endX > [[[currentBPF bpfArray] lastObject] getX]) endX = [[[currentBPF bpfArray] lastObject] getX];
	
	diff = (currentX - prevX);
	enum1 = [[currentBPF bpfArray] objectEnumerator];
	while ((bpf = [enum1 nextObject])) {
		cx = [bpf getX];
		if (cx > startX && cx <= prevX) {
			cx +=  (cx - startX) / (prevX - startX) * diff;
			[bpf setX:cx];
		}
		else if (cx > prevX && cx < endX) {
			cx +=  (endX - cx) / (endX - prevX) * diff;
			[bpf setX:cx];
		}
	}
	if ([[currentBPF bpf2Array] count]) {
		enum1 = [[currentBPF bpf2Array] objectEnumerator];
		while ((bpf = [enum1 nextObject])) {
			cx = [bpf getX];
			if (cx > startX && cx <= prevX) {
				cx +=  (cx - startX) / (prevX - startX) * diff;
				[bpf setX:cx];
			}
			else if (cx > prevX && cx < endX) {
				cx +=  (endX - cx) / (endX - prevX) * diff;
				[bpf setX:cx];
			}
		}
	}
	if ([[currentBPF bpf3Array] count]) {
		enum1 = [[currentBPF bpf3Array] objectEnumerator];
		while ((bpf = [enum1 nextObject])) {
			cx = [bpf getX];
			if (cx > startX && cx <= prevX) {
				cx +=  (cx - startX) / (prevX - startX) * diff;
				[bpf setX:cx];
			}
			else if (cx > prevX && cx < endX) {
				cx +=  (endX - cx) / (endX - prevX) * diff;
				[bpf setX:cx];
			}
		}
	}
	if ([[currentBPF bpf4Array] count]) {
		enum1 = [[currentBPF bpf4Array] objectEnumerator];
		while ((bpf = [enum1 nextObject])) {
			cx = [bpf getX];
			if (cx > startX && cx <= prevX) {
				cx +=  (cx - startX) / (prevX - startX) * diff;
				[bpf setX:cx];
			}
			else if (cx > prevX && cx < endX) {
				cx +=  (endX - cx) / (endX - prevX) * diff;
				[bpf setX:cx];
			}
		}
	}
	if ([[currentBPF bpf5Array] count]) {
		enum1 = [[currentBPF bpf5Array] objectEnumerator];
		while ((bpf = [enum1 nextObject])) {
			cx = [bpf getX];
			if (cx > startX && cx <= prevX) {
				cx +=  (cx - startX) / (prevX - startX) * diff;
				[bpf setX:cx];
			}
			else if (cx > prevX && cx < endX) {
				cx +=  (endX - cx) / (endX - prevX) * diff;
				[bpf setX:cx];
			}
		}
	}
	if ([[currentBPF bpf6Array] count]) {
		enum1 = [[currentBPF bpf6Array] objectEnumerator];
		while ((bpf = [enum1 nextObject])) {
			cx = [bpf getX];
			if (cx > startX && cx <= prevX) {
				cx +=  (cx - startX) / (prevX - startX) * diff;
				[bpf setX:cx];
			}
			else if (cx > prevX && cx < endX) {
				cx +=  (endX - cx) / (endX - prevX) * diff;
				[bpf setX:cx];
			}
		}
	}
	
}
/**********************************/
- (void)mouseDown:(NSEvent *)theEvent
{
    NSPoint currentPos;
	BreakPoint *bp;
	KHMarker *mark;
	float xValue, yValue;
	NSMutableArray *whichArray = 0;
	NSRect bRect = [self bounds];
	float frameWidth = bRect.size.width - (GRID_LEFT + GRID_RIGHT);
    NSEvent *nextEvent;
    BOOL waiting = YES;
	BOOL selected = NO;
	BOOL shiftDown = ([theEvent modifierFlags] & NSEventModifierFlagShift ? YES : NO);
	BOOL optionDown = ([theEvent modifierFlags] & NSEventModifierFlagOption ? YES : NO);
    int checkMask;
	int index = -1;
	NSPoint previousPos;
    NSPoint mLoc = [theEvent locationInWindow];
	mLoc = [self convertPoint:mLoc fromView:nil];
	float range = [rangeOutlet floatValue];
	float domain = [domainOutlet floatValue];
	float rangeOffset = [rangeOffsetOutlet floatValue];
	bp = nil;
	index = [self findHitMarker:mLoc];
	if (index != -1) {
		[whichMarkerOutlet setIntValue:index+1];
		[markerStepper setIntValue:index+1];
		mark = [[currentBPF markerArray] objectAtIndex:index];
		checkMask = (NSEventMaskLeftMouseDragged | NSEventMaskLeftMouseUp);
		previousPos = mLoc;
//		[self lockFocus];
		while (waiting) {
			nextEvent = [[self window] nextEventMatchingMask:checkMask];
			waiting = ([nextEvent type] != NSEventTypeLeftMouseUp);
			if (waiting) {
				currentPos = [nextEvent locationInWindow];
				currentPos = [self convertPoint:currentPos fromView:nil];
				[self constrainMarkerPoint:&currentPos :index :domain];
				if (currentPos.x != previousPos.x) {
					[self adjustMarker:mark at:index from:previousPos.x to:currentPos.x using:frameWidth :domain];
				}
				previousPos = currentPos;
				[self display];
			}
		}
//		[self unlockFocus];
	}
	else {
		if (displayLayer == 0) whichArray = [currentBPF bpfArray];
		else if (displayLayer == 1) whichArray = [currentBPF bpf2Array];
		else if (displayLayer == 2) whichArray = [currentBPF bpf3Array];
		else if (displayLayer == 3) whichArray = [currentBPF bpf4Array];
		else if (displayLayer == 4) whichArray = [currentBPF bpf5Array];
		else if (displayLayer == 5) whichArray = [currentBPF bpf6Array];
		index = [self findHitBP:mLoc :whichArray];
		checkMask = (NSEventMaskLeftMouseDragged | NSEventMaskLeftMouseUp);
		if (index == -1) {
			if (optionDown) [self insertNewMarkerAt:mLoc :domain];
			else {
				index = [self insertNewPointAt:mLoc :domain :range :rangeOffset :whichArray];
			}
		}
		if (index != -1) {
			selected = YES;
			bp = [whichArray objectAtIndex:index];
			[xOutlet setFloatValue:[bp getX]];
			[yOutlet setFloatValue:[bp getY]];
			if (shiftDown) [self removePoint:index :whichArray];
			else {
//				[self lockFocus];
				while (waiting) {
					nextEvent = [[self window] nextEventMatchingMask:checkMask];
					waiting = ([nextEvent type] != NSEventTypeLeftMouseUp);
					if (waiting) {
						currentPos = [nextEvent locationInWindow];
						currentPos = [self convertPoint:currentPos fromView:nil];
						[self constrainPoint:&currentPos :index :domain :whichArray];
						xValue = ((currentPos.x - GRID_LEFT) / frameWidth) * domain;
						yValue = (((currentPos.y - GRID_BOTTOM) / FRAME_HEIGHT) * range) + rangeOffset;
						[xOutlet setFloatValue:xValue];
						[yOutlet setFloatValue:yValue];
						[bp setCoords:xValue :yValue];
						[self display];
					}
				}
//				[self unlockFocus];
			}
		}
	}
	[self display];
}
/********************************/
- (void)insertNewMarkerAt:(NSPoint)pos :(float)d
{
	float xPos;
	NSEnumerator *enum1;
	KHMarker *mkElement;
	KHMarker *new;
	int index = 0;
	NSRect bRect = [self bounds];
	float frameWidth = bRect.size.width - (GRID_LEFT + GRID_RIGHT);
	if (pos.x < GRID_LEFT + MARKER_MIN) pos.x = GRID_LEFT + MARKER_MIN;
	if (pos.x > GRID_LEFT + frameWidth - MARKER_MIN) pos.x = GRID_LEFT+frameWidth-MARKER_MIN;
	if (currentBPF) {
		new = [[KHMarker alloc] init];
		[new setStartPos:((pos.x - GRID_LEFT) / frameWidth) * d];
		[new setMarkerName:[markerOutlet stringValue]];
		enum1 = [[currentBPF markerArray] objectEnumerator];
		while ((mkElement = [enum1 nextObject])) {
			xPos = (([mkElement startPos] / d) * frameWidth) + GRID_LEFT;
			if (xPos > pos.x) {
				[[currentBPF markerArray] insertObject:new atIndex:index];
				[whichMarkerOutlet setIntValue:index+1];
				[markerStepper setIntValue:index+1];
				[self countMarkers];
				return;
			}
			index++;
		}
		[[currentBPF markerArray] addObject:new];
		[whichMarkerOutlet setIntValue:index+1];
		[markerStepper setIntValue:index+1];
	}
	[self countMarkers];
}
/********************************/
- (void)insertNewMarkerAt:(float)xPos using:(NSString *)autoName
{
	float oldPos;
	NSEnumerator *enum1;
	KHMarker *mkElement;
	KHMarker *new;
	int index = 0;
	if (currentBPF) {
		new = [[KHMarker alloc] init];
		[new setStartPos:xPos];
		[new setMarkerName:autoName];
		enum1 = [[currentBPF markerArray] objectEnumerator];
		while ((mkElement = [enum1 nextObject])) {
			oldPos = [mkElement startPos];
			if (oldPos > xPos) {
				[[currentBPF markerArray] insertObject:new atIndex:index];
				[self countMarkers];
				return;
			}
			index++;
		}
		[[currentBPF markerArray] addObject:new];
	}
	[self countMarkers];
}

/********************************/
- (void)removeMarker:(int)index
{
	if (currentBPF) {
		[[currentBPF markerArray] removeObjectAtIndex:index];
		[self countMarkers];
	}
}
/********************************/
- (void)removePoint:(int)index :(NSMutableArray *)theArray
{
	if (currentBPF) {
		[theArray removeObjectAtIndex:index];
	}
}
/********************************/
- (int)insertNewPointAt:(NSPoint)pos :(float)d :(float)r :(float)rOff :(NSMutableArray *)theArray
{
	float xPos;
	NSEnumerator *enum1;
	BreakPoint *bpElement;
	BreakPoint *new;
	int index = 0;
	NSRect bRect = [self bounds];
	float frameWidth = bRect.size.width - (GRID_LEFT + GRID_RIGHT);
	if (pos.x < GRID_LEFT) pos.x = GRID_LEFT;
	if (pos.x > GRID_LEFT + frameWidth) pos.x = GRID_LEFT+frameWidth;
	if (pos.y < GRID_BOTTOM) pos.y = GRID_BOTTOM;
	if (pos.y > GRID_BOTTOM + FRAME_HEIGHT) pos.y =  GRID_BOTTOM + FRAME_HEIGHT;
	if (currentBPF) {
		new = [[BreakPoint alloc] init];
		[new setCoords:((pos.x - GRID_LEFT) / frameWidth) * d :(((pos.y - GRID_BOTTOM) / FRAME_HEIGHT) * r) + rOff];
		enum1 = [theArray objectEnumerator];
		while ((bpElement = [enum1 nextObject])) {
			xPos = (([bpElement getX] / d) * frameWidth) + GRID_LEFT;
			if (xPos > pos.x) {
				[theArray insertObject:new atIndex:index];	
				return index;
			}
			index++;
		}
		[theArray addObject:new];
		return index;
	}
	return index;
}

/********************************/
- (void)constrainMarkerPoint:(NSPoint *)pos :(int)index :(float)dom
{
	float x1, x2;
	float dx1, dx2;
	float frac1, frac2;
	NSRect bRect = [self bounds];
	float frameWidth = bRect.size.width - (GRID_LEFT + GRID_RIGHT);
	if (index > 0) {
		dx1 = [[[currentBPF markerArray] objectAtIndex:index-1] startPos];
		frac1 = (dx1 / dom);
		x1 = (frac1 * frameWidth) + GRID_LEFT + MARKER_MIN;
	}
	else x1 = GRID_LEFT + MARKER_MIN;
	if (index < [[currentBPF markerArray] count] -1) {
		dx2 = [[[currentBPF markerArray] objectAtIndex:index+1] startPos];
		frac2 = (dx2 / dom);
		x2 = (frac2 * frameWidth) + GRID_LEFT - MARKER_MIN;
	}
	else x2 = frameWidth + GRID_LEFT - MARKER_MIN;
	if (pos->x < x1) pos->x = x1;
	if (pos->x > x2) pos->x = x2;
	if (pos->y < GRID_BOTTOM) pos->y = GRID_BOTTOM;
	if (pos->y > GRID_BOTTOM + FRAME_HEIGHT) pos->y = GRID_BOTTOM + FRAME_HEIGHT;
}

/********************************/
- (void)constrainPoint:(NSPoint *)pos :(int)index :(float)dom :(NSMutableArray *)theArray
{
	float x1, x2;
	float dx1, dx2;
	float frac1, frac2;
	NSRect bRect = [self bounds];
	float frameWidth = bRect.size.width - (GRID_LEFT + GRID_RIGHT);
	if (index > 0) {
		dx1 = [[theArray objectAtIndex:index-1] getX];
		frac1 = (dx1 / dom);
		x1 = (frac1 * frameWidth) + GRID_LEFT;
	}
	else x1 = GRID_LEFT;
	if (index < [theArray count] -1) {
		dx2 = [[theArray objectAtIndex:index+1] getX];
		frac2 = (dx2 / dom);
		x2 = (frac2 * frameWidth) + GRID_LEFT;
	}
	else x2 = frameWidth + GRID_LEFT;
	if (pos->x < x1) pos->x = x1;
	if (pos->x > x2) pos->x = x2;
	if (pos->y < GRID_BOTTOM) pos->y = GRID_BOTTOM;
	if (pos->y > GRID_BOTTOM + FRAME_HEIGHT) pos->y = GRID_BOTTOM + FRAME_HEIGHT;
}
/********************************/
- (int)findHitMarker:(NSPoint)cPoint
{
	int index = 0;
	float xPos, yPos;
	float domain = [domainOutlet floatValue];
	NSRect bRect = [self bounds];
	float frameWidth = bRect.size.width - (GRID_LEFT + GRID_RIGHT);
	NSRect checkRect;
	NSEnumerator *enum1;
	KHMarker *mkElement;
	if (!currentBPF) return -1;
	enum1 = [[currentBPF markerArray] objectEnumerator];
	while ((mkElement = [enum1 nextObject])) {
		xPos = (([mkElement startPos] / domain) * frameWidth) + GRID_LEFT;
		yPos = GRID_BOTTOM;
		checkRect = NSMakeRect(xPos - 3.0, yPos - 3.0, 6.0, 6.0);
		if (NSPointInRect(cPoint, checkRect)) {
			return index;
		}
		index++;
	}
	return -1;
}	
/********************************/
- (int)findHitBP:(NSPoint)cPoint :(NSMutableArray *)theArray
{
	int index = 0;
	float xPos, yPos;
	float range = [rangeOutlet floatValue];
	float domain = [domainOutlet floatValue];
	float rangeOffset = [rangeOffsetOutlet floatValue];	
	NSRect bRect = [self bounds];
	float frameWidth = bRect.size.width - (GRID_LEFT + GRID_RIGHT);
	NSRect checkRect;
	NSEnumerator *enum1 = [theArray objectEnumerator];
	BreakPoint *bpElement;
	if (!currentBPF) return -1;
	if (enum1) {
		while ((bpElement = [enum1 nextObject])) {
			xPos = (([bpElement getX] / domain) * frameWidth) + GRID_LEFT;
			yPos = ((([bpElement getY] - rangeOffset) / range) * FRAME_HEIGHT) + GRID_BOTTOM;
			checkRect = NSMakeRect(xPos - 3.0, yPos - 3.0, 6.0, 6.0);
			if (NSPointInRect(cPoint, checkRect)) {
				return index;
			}
			index++;
		}
	}
	return -1;
}	
/**********************************/
- (void)drawRect:(NSRect)rects
{
    NSInteger i, len;
	NSRect bRect = [self bounds];
	float frameWidth = bRect.size.width - (GRID_LEFT + GRID_RIGHT);
	NSRect frame = NSMakeRect(GRID_LEFT, GRID_BOTTOM, frameWidth, FRAME_HEIGHT);
	float xPos, yPos, qRange, qDomain, toX, toY, gridXDistance;
	float range = [rangeOutlet floatValue];
	float domain = [domainOutlet floatValue];
	float rangeOffset = [rangeOffsetOutlet floatValue];
	int hLines = 10;
	NSEnumerator *enum1;
	BreakPoint *bpfElement;
	char string[32];
    NSBezierPath *path;
    [[NSColor whiteColor] set];
    NSRectFill([self bounds]);
    [[NSColor blackColor] set];
    NSFrameRect([self bounds]);
    [[NSColor blueColor] set];
	path = [NSBezierPath bezierPath];
	[path setLineWidth:GRAPH_LWIDTH];
	NSFrameRect(frame);
    [[NSColor grayColor] set];
	hLines = (frameWidth / 50.0);
	qRange = range/4.0;
	qDomain = domain/(frameWidth / 50.0);
	gridXDistance = (frameWidth / hLines);
    font = [NSFont fontWithName:@"Helvetica" size:TEXT_SIZE];
	for (i = 0; i < NUM_LINES; i++) {
		sprintf((char *)string, "%.2f", (qRange * i) + rangeOffset);
		[DRAWER placeCharAt:(char *)string : START_TEXT : (i * GRID_DISTANCE_Y) + GRID_BOTTOM - TEXT_OFF : font];
		[path moveToPoint:NSMakePoint(GRID_LEFT, i * GRID_DISTANCE_Y + GRID_START)];
		[path relativeLineToPoint:NSMakePoint(frameWidth, 0.0)];
	}
	sprintf((char *)string, "%.2f", (qRange * 4.0) + rangeOffset);
	[DRAWER placeCharAt:(char *)string : START_TEXT : (4.0 * GRID_DISTANCE_Y) + GRID_BOTTOM - TEXT_OFF : font];
	[DRAWER placeCharAt:"0" : GRID_LEFT : TEXT_BOTTOM : font];
	for (i = 1; i <= hLines; i++) {
		[path moveToPoint:NSMakePoint(GRID_LEFT + i * gridXDistance, GRID_BOTTOM)];
		[path relativeLineToPoint:NSMakePoint(0.0, FRAME_HEIGHT)];
		sprintf((char *)string, "%.2f", (qDomain * i));
		len = strlen((char *)string);
		[DRAWER placeCharAt:(char *)string : (i * gridXDistance) + GRID_LEFT - (len * CHAR_WIDTH) : TEXT_BOTTOM : font];
	}
	[path stroke];
	if (currentBPF) {
		[[NSColor redColor] set];
		enum1 = [[currentBPF bpfArray] objectEnumerator];
		if ([[currentBPF bpfArray] count]) {
			bpfElement = [enum1 nextObject];
			xPos = (([bpfElement getX] / domain) * frameWidth) + GRID_LEFT;
			yPos = ((([bpfElement getY] - rangeOffset) / range) * FRAME_HEIGHT) + GRID_BOTTOM;
			if (displayLayer == 0) {
				if ([bpfElement getY] == 0.0) [DRAWER PSFrameOval:xPos - OVAL_HWIDTH : yPos - OVAL_HWIDTH : OVAL_WIDTH : OVAL_WIDTH : OVAL_LWIDTH];
				else [DRAWER PSFillOval:xPos - OVAL_HWIDTH : yPos - OVAL_HWIDTH : OVAL_WIDTH : OVAL_WIDTH];
			}
			while ((bpfElement = [enum1 nextObject])) { 
				toX = (([bpfElement getX] / domain) * frameWidth) + GRID_LEFT;
				toY = ((([bpfElement getY] - rangeOffset) / range) * FRAME_HEIGHT) + GRID_BOTTOM;
				[DRAWER drawLineWithWidth:xPos : yPos : toX : toY : OVAL_LWIDTH];
				if (displayLayer == 0) {
					if ([bpfElement getY] == 0.0) [DRAWER PSFrameOval:toX - OVAL_HWIDTH : toY - OVAL_HWIDTH : OVAL_WIDTH : OVAL_WIDTH : OVAL_LWIDTH];
					else [DRAWER PSFillOval:toX - OVAL_HWIDTH : toY - OVAL_HWIDTH : OVAL_WIDTH : OVAL_WIDTH];
				}
				xPos = toX;
				yPos = toY;
			}	
		}
		if ([[currentBPF bpf2Array] count]) {
			[[NSColor blueColor] set];
			enum1 = [[currentBPF bpf2Array] objectEnumerator];
			bpfElement = [enum1 nextObject];
			xPos = (([bpfElement getX] / domain) * frameWidth) + GRID_LEFT;
			yPos = ((([bpfElement getY] - rangeOffset) / range) * FRAME_HEIGHT) + GRID_BOTTOM;
			if (displayLayer == 1) {
				if ([bpfElement getY] == 0.0) [DRAWER PSFrameOval:xPos - OVAL_HWIDTH : yPos - OVAL_HWIDTH : OVAL_WIDTH : OVAL_WIDTH : OVAL_LWIDTH];
				else [DRAWER PSFillOval:xPos - OVAL_HWIDTH : yPos - OVAL_HWIDTH : OVAL_WIDTH : OVAL_WIDTH];
			}
			while ((bpfElement = [enum1 nextObject])) { 
				toX = (([bpfElement getX] / domain) * frameWidth) + GRID_LEFT;
				toY = ((([bpfElement getY] - rangeOffset) / range) * FRAME_HEIGHT) + GRID_BOTTOM;
				[DRAWER drawLineWithWidth:xPos : yPos : toX : toY : OVAL_LWIDTH];
				if (displayLayer == 1) {
					if ([bpfElement getY] == 0.0) [DRAWER PSFrameOval:toX - OVAL_HWIDTH : toY - OVAL_HWIDTH : OVAL_WIDTH : OVAL_WIDTH : OVAL_LWIDTH];
					else [DRAWER PSFillOval:toX - OVAL_HWIDTH : toY - OVAL_HWIDTH : OVAL_WIDTH : OVAL_WIDTH];
				}
				xPos = toX;
				yPos = toY;
			}	
		}
		if ([[currentBPF bpf3Array] count]) {
			[[NSColor greenColor] set];
			enum1 = [[currentBPF bpf3Array] objectEnumerator];
			bpfElement = [enum1 nextObject];
			xPos = (([bpfElement getX] / domain) * frameWidth) + GRID_LEFT;
			yPos = ((([bpfElement getY] - rangeOffset) / range) * FRAME_HEIGHT) + GRID_BOTTOM;
			if (displayLayer == 2) {
				if ([bpfElement getY] == 0.0) [DRAWER PSFrameOval:xPos - OVAL_HWIDTH : yPos - OVAL_HWIDTH : OVAL_WIDTH : OVAL_WIDTH : OVAL_LWIDTH];
				else [DRAWER PSFillOval:xPos - OVAL_HWIDTH : yPos - OVAL_HWIDTH : OVAL_WIDTH : OVAL_WIDTH];
			}
			while ((bpfElement = [enum1 nextObject])) { 
				toX = (([bpfElement getX] / domain) * frameWidth) + GRID_LEFT;
				toY = ((([bpfElement getY] - rangeOffset) / range) * FRAME_HEIGHT) + GRID_BOTTOM;
				[DRAWER drawLineWithWidth:xPos : yPos : toX : toY : OVAL_LWIDTH];
				if (displayLayer == 2) {
					if ([bpfElement getY] == 0.0) [DRAWER PSFrameOval:toX - OVAL_HWIDTH : toY - OVAL_HWIDTH : OVAL_WIDTH : OVAL_WIDTH : OVAL_LWIDTH];
					else [DRAWER PSFillOval:toX - OVAL_HWIDTH : toY - OVAL_HWIDTH : OVAL_WIDTH : OVAL_WIDTH];
				}
				xPos = toX;
				yPos = toY;
			}	
		}
		if ([[currentBPF bpf4Array] count]) {
			[[NSColor orangeColor] set];
			enum1 = [[currentBPF bpf4Array] objectEnumerator];
			bpfElement = [enum1 nextObject];
			xPos = (([bpfElement getX] / domain) * frameWidth) + GRID_LEFT;
			yPos = ((([bpfElement getY] - rangeOffset) / range) * FRAME_HEIGHT) + GRID_BOTTOM;
			if (displayLayer == 3) {
				if ([bpfElement getY] == 0.0) [DRAWER PSFrameOval:xPos - OVAL_HWIDTH : yPos - OVAL_HWIDTH : OVAL_WIDTH : OVAL_WIDTH : OVAL_LWIDTH];
				else [DRAWER PSFillOval:xPos - OVAL_HWIDTH : yPos - OVAL_HWIDTH : OVAL_WIDTH : OVAL_WIDTH];
			}
			while ((bpfElement = [enum1 nextObject])) { 
				toX = (([bpfElement getX] / domain) * frameWidth) + GRID_LEFT;
				toY = ((([bpfElement getY] - rangeOffset) / range) * FRAME_HEIGHT) + GRID_BOTTOM;
				[DRAWER drawLineWithWidth:xPos : yPos : toX : toY : OVAL_LWIDTH];
				if (displayLayer == 3) {
					if ([bpfElement getY] == 0.0) [DRAWER PSFrameOval:toX - OVAL_HWIDTH : toY - OVAL_HWIDTH : OVAL_WIDTH : OVAL_WIDTH : OVAL_LWIDTH];
					else [DRAWER PSFillOval:toX - OVAL_HWIDTH : toY - OVAL_HWIDTH : OVAL_WIDTH : OVAL_WIDTH];
				}
				xPos = toX;
				yPos = toY;
			}
		}
		if ([[currentBPF bpf5Array] count]) {
			[[NSColor brownColor] set];
			enum1 = [[currentBPF bpf5Array] objectEnumerator];
			bpfElement = [enum1 nextObject];
			xPos = (([bpfElement getX] / domain) * frameWidth) + GRID_LEFT;
			yPos = ((([bpfElement getY] - rangeOffset) / range) * FRAME_HEIGHT) + GRID_BOTTOM;
			if (displayLayer == 4) {
				if ([bpfElement getY] == 0.0) [DRAWER PSFrameOval:xPos - OVAL_HWIDTH : yPos - OVAL_HWIDTH : OVAL_WIDTH : OVAL_WIDTH : OVAL_LWIDTH];
				else [DRAWER PSFillOval:xPos - OVAL_HWIDTH : yPos - OVAL_HWIDTH : OVAL_WIDTH : OVAL_WIDTH];
			}
			while ((bpfElement = [enum1 nextObject])) { 
				toX = (([bpfElement getX] / domain) * frameWidth) + GRID_LEFT;
				toY = ((([bpfElement getY] - rangeOffset) / range) * FRAME_HEIGHT) + GRID_BOTTOM;
				[DRAWER drawLineWithWidth:xPos : yPos : toX : toY : OVAL_LWIDTH];
				if (displayLayer == 4) {
					if ([bpfElement getY] == 0.0) [DRAWER PSFrameOval:toX - OVAL_HWIDTH : toY - OVAL_HWIDTH : OVAL_WIDTH : OVAL_WIDTH : OVAL_LWIDTH];
					else [DRAWER PSFillOval:toX - OVAL_HWIDTH : toY - OVAL_HWIDTH : OVAL_WIDTH : OVAL_WIDTH];
				}
				xPos = toX;
				yPos = toY;
			}	
		}		
		if ([[currentBPF bpf6Array] count]) {
			[[NSColor purpleColor] set];
			enum1 = [[currentBPF bpf6Array] objectEnumerator];
			bpfElement = [enum1 nextObject];
			xPos = (([bpfElement getX] / domain) * frameWidth) + GRID_LEFT;
			yPos = ((([bpfElement getY] - rangeOffset) / range) * FRAME_HEIGHT) + GRID_BOTTOM;
			if (displayLayer == 5) {
				if ([bpfElement getY] == 0.0) [DRAWER PSFrameOval:xPos - OVAL_HWIDTH : yPos - OVAL_HWIDTH : OVAL_WIDTH : OVAL_WIDTH : OVAL_LWIDTH];
				else [DRAWER PSFillOval:xPos - OVAL_HWIDTH : yPos - OVAL_HWIDTH : OVAL_WIDTH : OVAL_WIDTH];
			}
			while ((bpfElement = [enum1 nextObject])) { 
				toX = (([bpfElement getX] / domain) * frameWidth) + GRID_LEFT;
				toY = ((([bpfElement getY] - rangeOffset) / range) * FRAME_HEIGHT) + GRID_BOTTOM;
				[DRAWER drawLineWithWidth:xPos : yPos : toX : toY : OVAL_LWIDTH];
				if (displayLayer == 5) {
					if ([bpfElement getY] == 0.0) [DRAWER PSFrameOval:toX - OVAL_HWIDTH : toY - OVAL_HWIDTH : OVAL_WIDTH : OVAL_WIDTH : OVAL_LWIDTH];
					else [DRAWER PSFillOval:toX - OVAL_HWIDTH : toY - OVAL_HWIDTH : OVAL_WIDTH : OVAL_WIDTH];
				}
				xPos = toX;
				yPos = toY;
			}	
		}		
		[self drawMarkers:(NSRect)frame :domain];
	}
}
/**********************************/
- (void)drawMarkers:(NSRect)frame :(float)domain
{
	KHMarker *mark;
	float xPos = 0.0;
	float yBot = frame.origin.y;
	float yTop = NSMaxY(frame);
	float width = frame.size.width;
	float xStart = frame.origin.x;
	int selectedMarker = [whichMarkerOutlet intValue];
	int counter = 1;
 	NSEnumerator *enum1;
	[[NSColor darkGrayColor] set];
	if ([[currentBPF markerArray] count]) {
		enum1 = [[currentBPF markerArray] objectEnumerator];
		while ((mark = [enum1 nextObject])) {
			if (counter == selectedMarker) 	[[NSColor blackColor] set];
			else [[NSColor darkGrayColor] set];
			xPos = (([mark startPos] / domain) * width) + xStart;
			[DRAWER drawLineWithWidth:xPos : yBot : xPos : yTop : 0.5];
			[DRAWER PSFillOval:xPos - MARKER_HWIDTH : yBot - MARKER_HWIDTH : MARKER_WIDTH : MARKER_WIDTH];
			if ([mark markerName]) {
                [DRAWER placeColouredStringAt:[mark markerName] :xPos - ([[mark markerName] length] * CHAR_WIDTH) :yTop+TEXT_UP :font :[NSColor darkGrayColor]];
			}
			counter++;
		}
	}
	[[NSColor blackColor] set];
}
/**********************************/
- (NWImportBPF *)currentBPF { return currentBPF; }
/**********************************/
- (void)pasteBPF:(id)sender;
{
//	NSRect frame = NSMakeRect(0.0, 0.0, 124.0, 32.0);
	float dur = [bpfDurationOutlet floatValue];
	if (dur < 4.0) dur = 4.0;

	NSMutableArray *eList = [CONTROLLER editList];
	if (currentBPF) {
		[eList removeAllObjects];
		[currentBPF setRoutineCode:IMPORT_BPF];
//		[currentBPF setBounds:frame];
		[currentBPF setNAScore:[CONTROLLER scoreView]];
		[currentBPF setBPFTitle:[messageOutlet stringValue]];
		[currentBPF setRange:[rangeOutlet floatValue]];
		[currentBPF setDomain:[domainOutlet floatValue]];
		[currentBPF setRangeOffset:[rangeOffsetOutlet floatValue]];
		[currentBPF setImageID:[[CONTROLLER scoreView] nextID]];
		[currentBPF setBPFPath:@""];
		[currentBPF setMeasureNum:0];
		[currentBPF setMeasureNum2:0];
		[currentBPF setBeatPos: 0.0];
		[currentBPF setBeatPos2:dur];
		[currentBPF setBPFDuration:dur];
		[currentBPF setSteps:0];
		[currentBPF setSteps2:10];
		[currentBPF setBPFHeight:BPF_BOX_HEIGHT];
		[CONTROLLER setActivity:COPYING];
		if (currentBPF) [eList addObject:currentBPF];
		[EDITOR nACopy];
		[CONTROLLER setActivity:EXACT_PASTING];
		[EDITOR doPasteExact];
		[CONTROLLER setActivity:NULL_ACTIVITY];
	}
}
/**********************************/
- (void)newBPF:(id)sender
{
	originalBPF = nil;
	currentBPF = [[NWImportBPF alloc] init];
	displayLayer = 0;
	[displayLayerOutlet selectCellAtRow:0 column:0];
	[currentBPF setRange:[rangeOutlet floatValue]];
	[currentBPF setDomain:[domainOutlet floatValue]];
	[currentBPF setRangeOffset:[rangeOffsetOutlet floatValue]];
}
/**********************************/
- (void)stretchWindow:(id)sender
{
	NSRect frame = [self frame];
	float w = frame.size.width - (GRID_LEFT + GRID_RIGHT);
	if (w >= 8000.0) return;
	else {
		w = w * 2.0;
		frame.size.width = w + GRID_LEFT + GRID_RIGHT;
		[self setFrame:frame];
		[self setNeedsDisplayInRect:[self frame]];
	}
}
/**********************************/
- (void)shrinkWindow:(id)sender
{
	NSRect frame = [self frame];
	float w = frame.size.width - (GRID_LEFT + GRID_RIGHT);
	if (w <= 250.0) return;
	else {
		w = w / 2.0;
		frame.size.width = w + GRID_LEFT + GRID_RIGHT;
		[self setFrame:frame];
		[self setNeedsDisplayInRect:[self frame]];
	}
}
/**********************************/
@end
