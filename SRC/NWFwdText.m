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
#import "NWFwdText.h"
/*******************************/
#define MAX_FRAME_WIDTH 1.0
#define OUTLET_WIDTH (pointSize / 3)
#define OUTLET_HEIGHT (pointSize / 24)
#define FWD_DURATION_BAR_WIDTH 10.0
#define FWD_MIN_WIDTH 72.0
#define BAR_LINE_WIDTH 0.5

static NSColor *lightColor = nil;

/*******************************/
/*******************************/

@implementation NWFwdText

/*******************************/
/*******************************/
- (id)initTextFrame:(NSRect)theFrame inView:(id)pageView
{
    NSSize maxTextMin;
    self = [super initTextFrame:theFrame inView:pageView];
    if (self) {
        maxTextMin.width = FWD_MIN_WIDTH;
        maxTextMin.height = MAXTEXT_MIN_HEIGHT * pointSize;
        [text setMinSize:maxTextMin];
        fwdDuration = 0.0;
        lastLength = -1;
        if (!lightColor) {
            lightColor = [NSColor colorWithCalibratedRed:0.5 green:0.5 blue:1.0 alpha:0.75];
        }
    }
    return self;
}
/*******************************/
- (void)setMyColor
{
	[lightColor set];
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
    [self drawFwdFrame];
	[self drawDuration];
}
/*******************************/
- (void)calcFWDDuration
{
	NSInteger i, len;
	float dur;
	fwdDuration = 0.0;
	NSArray *strings = [[text string] componentsSeparatedByString:@"\n"];
	NSString *line;
	NSScanner *scan;
	for (i = 0; i < [strings count]; ++i) {
		line = [strings objectAtIndex:i];
		len = [line length];
		if (len > 0) {
			dur = 0.0;
			scan = [NSScanner scannerWithString:line];
			[scan setCharactersToBeSkipped:[NSCharacterSet whitespaceCharacterSet]];
			[scan scanFloat:&dur];
			fwdDuration += dur;
		}
	}
	[self calculateDuration];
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
        [self drawFwdFrame];
        [self drawDuration];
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
		[self drawFwdFrame];
		[self drawDuration];
	}
}
/*******************************/
/*******************************/
/*******************************/
- (void)calculateDuration
{
	float xPos2;
	int mNum2 = measureNum;
	System *system1, *system2;
	system1 = [score findSystemFromMeasure:measureNum];
	if (fwdDuration == 0.0) {
		xBarEnd = x1;
		yBarEnd = y1 - FWD_DURATION_BAR_WIDTH;
		measureNum2 = measureNum;
	}
	else {
		xPos2 = [[score editor] calcXPositionStartingAt:&mNum2 :beatPos with:fwdDuration inScore:score];
		measureNum2 = mNum2;
		xBarEnd = xPos2 + [staffAssoc x1];
		system2 = [score findSystemFromMeasure:measureNum2];
		if (system1 != system2) {
			yBarEnd = [[system2 findGlobalStaff:[staffAssoc gStaffNum]] y1] + (steps * [staffAssoc staffSpace]) - DURATION_BAR_WIDTH;
		}
	}
}
/*******************************/
- (void)drawDuration
{
	System *system1, *system2;
	NSRect frame = [text frame];
	NSRect drawRect;
	Page *thisPage;
	float yPos;
	if (fwdDuration > 0.0) {
		system1 = [score findSystemFromMeasure:measureNum];
		system2 = [score findSystemFromMeasure:measureNum2];
		[self setMyColor];
		if (system1 == system2) {
			drawRect = NSMakeRect(x1, frame.origin.y - FWD_DURATION_BAR_WIDTH, xBarEnd - x1, FWD_DURATION_BAR_WIDTH);
			NSFrameRectWithWidth(drawRect, BAR_LINE_WIDTH);
			NSRectFillUsingOperation(drawRect, NSCompositingOperationPlusDarker);
		}
		else {
			thisPage = [score findPageOfSystem:system1];
			drawRect = NSMakeRect(x1, frame.origin.y - FWD_DURATION_BAR_WIDTH, [system1 rightEdge] - x1, FWD_DURATION_BAR_WIDTH);
			NSFrameRectWithWidth(drawRect, BAR_LINE_WIDTH);
			NSRectFillUsingOperation(drawRect, NSCompositingOperationPlusDarker);
			do {
				system1 = [score nextSystem:system1];
				if ([score findPageOfSystem:system1] == thisPage) {
					yPos = [[system1 findGlobalStaff:[staffAssoc gStaffNum]] y1] + (steps * [staffAssoc staffSpace]) - FWD_DURATION_BAR_WIDTH;				
					if (system1 != system2) {
						drawRect = NSMakeRect([system1 leftEdge], yPos, [system1 rightEdge] - [system1 leftEdge], FWD_DURATION_BAR_WIDTH);
					}
					else {
						drawRect = NSMakeRect([system1 leftEdge], yPos, xBarEnd - [system1 leftEdge], FWD_DURATION_BAR_WIDTH);
					}
					NSFrameRectWithWidth(drawRect, BAR_LINE_WIDTH);
					NSRectFillUsingOperation(drawRect, NSCompositingOperationPlusDarker);
				}
			}
			while (system1 != system2);
		}
	}
}
/*************************************/
- (void)drawPartialFWDFrom:(int)mNum
{
	NSRect drawRect;
	float yPos;
	System *system1, *system2;
	Page *thisPage;
	system1 = [score findSystemFromMeasure:mNum];
	system2 = [score findSystemFromMeasure:measureNum2];
	thisPage = [score findPageOfSystem:system1];
	[self setMyColor];
	if (system1 == system2) {
		yPos = [[system1 findGlobalStaff:[staffAssoc gStaffNum]] y1] + (steps * [staffAssoc staffSpace]) - FWD_DURATION_BAR_WIDTH;				
		drawRect = NSMakeRect([system1 leftEdge], yPos, xBarEnd - [system1 leftEdge], FWD_DURATION_BAR_WIDTH);
		NSFrameRectWithWidth(drawRect, BAR_LINE_WIDTH);
		NSRectFillUsingOperation(drawRect, NSCompositingOperationPlusDarker);
	}
	else {
		yPos = [[system1 findGlobalStaff:[staffAssoc gStaffNum]] y1] + (steps * [staffAssoc staffSpace]) - FWD_DURATION_BAR_WIDTH;				
		drawRect = NSMakeRect([system1 leftEdge], yPos, [system1 rightEdge] - [system1 leftEdge], FWD_DURATION_BAR_WIDTH);
		NSFrameRectWithWidth(drawRect, BAR_LINE_WIDTH);
		NSRectFillUsingOperation(drawRect, NSCompositingOperationPlusDarker);
		do {
			system1 = [score nextSystem:system1];
			if ([score findPageOfSystem:system1] == thisPage) {
				yPos = [[system1 findGlobalStaff:[staffAssoc gStaffNum]] y1] + (steps * [staffAssoc staffSpace]) - FWD_DURATION_BAR_WIDTH;				
				if (system1 != system2) {
					drawRect = NSMakeRect([system1 leftEdge], yPos, [system1 rightEdge] - [system1 leftEdge], FWD_DURATION_BAR_WIDTH);
				}
				else {
					drawRect = NSMakeRect([system1 leftEdge], yPos, xBarEnd - [system1 leftEdge], FWD_DURATION_BAR_WIDTH);
				}
				NSFrameRectWithWidth(drawRect, BAR_LINE_WIDTH);
				NSRectFillUsingOperation(drawRect, NSCompositingOperationPlusDarker);
			}
		}
		while (system1 != system2);
	}
}
/*******************************/
- (void)setx1:(float)xPos
{
	[super setx1:xPos];
	[self calculateDuration];
}
/*******************************/
- (float)adjustToClosestPoint:(float)xPos
{
	MSpine *mSpine;
	if (routineCode != AS_FWDTEXT) {
		mSpine = [score spineFromMeasure:measureNum];
		return [mSpine closestQuarterBeatTo:xPos];
	}
	return xPos;
}
/*******************************/
- (void)calcOffsets
{
	[score checkInSameMeasure:self];
	if (![CONTROLLER lockGFWDBeats]) beatPos = roundThree([score getBeatPosFromX:x1 inMeasure:measureNum]);
	else beatPos = roundTwo([score getBeatPosFromX:x1 inMeasure:measureNum]);
	[self calculateDuration];
	[self countSteps];
}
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
- (void)drawFwdFrame
{
    NSRect fRect;
    if ([[text string] length]) {
        [[NSColor blueColor] set];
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
- (void)displayBeatPos:(float)originX :(float)originY
{
    float convBeat = roundThree(beatPos);
    [DRAWER PSFwdBeat:originX :originY :convBeat : pointSize];
}
/*******************************/
- (void)setFwdDuration:(float) dur { fwdDuration = dur; }
- (float)fwdDuration { return fwdDuration; }
/*******************************/
- (void)afterMove
{
	NSRect frame = [text frame];
    if (![CONTROLLER lockGFWDBeats]) x1 = [self adjustToClosestPoint:x1];
    frame.origin.y -= pointSize;
    frame.size.height += (pointSize * 2);
    frame.origin.x -= pointSize;
    frame.size.width += (pointSize * 2);
    [inView setNeedsDisplayInRect:NSInsetRect(frame, pointSize* -.25, pointSize * -.25)];
    [text setFrameOrigin:NSMakePoint(x1, y1)];
    [self setCoords];
    [self calcOffsets];
    [self displayBeatPos:x1 :y2];	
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
    if (pos->x < frame->origin.x + FWD_MIN_WIDTH)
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
#define EXTRA_SPACE_AT_TOP 48.0
- (NSRect)getEraseRect
{
	float leftEdge, rightEdge, topEdge, bottomEdge;
    NSRect theRect = [text frame];
	System *system1 = [score findSystemFromMeasure:measureNum];
	System *system2 = [score findSystemFromMeasure:measureNum2];
	if (theRect.size.width < FWD_MIN_WIDTH) theRect.size.width = FWD_MIN_WIDTH;
	theRect.size.height += 12.0;
	if (system1 == system2) {		
		theRect.size.height += (pointSize + FWD_DURATION_BAR_WIDTH);
		theRect.origin.y -= FWD_DURATION_BAR_WIDTH;
		if (fwdDuration > 0.0) {
			theRect.size.width = xBarEnd - theRect.origin.x;
		}
	}	
	else if ([score findPageOfSystem:system1] == [score findPageOfSystem:system2]) {
		leftEdge = [system2 leftEdge];
		rightEdge = [system1 rightEdge];
		topEdge = NSMaxY(theRect) + (pointSize * .5);
		bottomEdge = yBarEnd - (pointSize * .5);
		theRect = NSMakeRect(leftEdge, bottomEdge, rightEdge - leftEdge, topEdge - bottomEdge);
	}
	else {
		leftEdge = [system2 leftEdge];
		rightEdge = [system1 rightEdge];
		topEdge =  [[score topStaffOnThisPage] y1] + EXTRA_SPACE_AT_TOP;
		bottomEdge = 0.0;
		theRect = NSMakeRect(leftEdge, bottomEdge, rightEdge - leftEdge, topEdge - bottomEdge);
	}
	return NSInsetRect(theRect, pointSize*-.25, pointSize * -.25);	
}
/*******************************/
- (void)setxBarEnd:(float)pos { xBarEnd = pos; }
- (void)setyBarEnd:(float)pos { yBarEnd = pos; }
- (void)setMeasureNum2:(float)mNum { measureNum2 = mNum; }
- (int)measureNum2 { return measureNum2; }
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	[super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
	    [aCoder encodeFloat:routineCode forKey:@"fwdDuration"];
	    [aCoder encodeFloat:xBarEnd forKey:@"xBarEnd"];
	    [aCoder encodeFloat:yBarEnd forKey:@"yBarEnd"];
	    [aCoder encodeInt:measureNum2 forKey:@"measureNum2"];    
	}
	else {
		[aCoder encodeValuesOfObjCTypes:"fffi", &fwdDuration, &xBarEnd, &yBarEnd, &measureNum2];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
	if ([CONTROLLER importFromIPad] == YES) {
		fwdDuration = [aDecoder decodeFloatForKey:@"fwdDuration"];
		xBarEnd = [aDecoder decodeFloatForKey:@"xBarEnd"];
		yBarEnd = [aDecoder decodeFloatForKey:@"yBarEnd"];
		measureNum2 = [aDecoder decodeIntForKey:@"measureNum2"];
	}
	else {
		[aDecoder decodeValuesOfObjCTypes:"fffi", &fwdDuration, &xBarEnd, &yBarEnd, &measureNum2];
	}
	if (!lightColor) {
		lightColor = [NSColor colorWithCalibratedRed:0.5 green:0.5 blue:1.0 alpha:0.75] ;
	}	
    return self;
}
/*******************************/
- (void)copyDataTo:(NWFwdText *)newObj
{
    [super copyDataTo:newObj];
	[newObj setFwdDuration:fwdDuration];
	[newObj setxBarEnd:xBarEnd];
	[newObj setxBarEnd:yBarEnd];
	[newObj setMeasureNum2:measureNum2];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWFwdText *newObj = [[NWFwdText allocWithZone:zone] init];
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
	NSLog(@"DEALLOC NWFwdText\n");
#endif	

}

/*******************************/

@end
