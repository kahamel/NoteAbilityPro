/*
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
 */


#import "NWAll.h"
#import "NWNoteWriterStaff.h"

#define VA_TOTALHEIGHT 6.0
#define VA_TOTALBELOW 2.5
#define VA_TOTALABOVE 3.5
#define VA_HEIGHT 4
#define GRAB_HEIGHT 4
#define GRAB_WIDTH .5
#define VA_WIDTH 2.25
#define VAUP_HEIGHT .75
#define VADOWN_HEIGHT .75

#define ARROW_X (VAUP_HEIGHT * .5 * [self pointSize])
#define ARROW_Y (VAUP_HEIGHT * .5 * [self pointSize])
#define STEP ([self pointSize] / 4)
#define LEDGER_WIDTH ([self pointSize] / 2 )
#define INSET_X ([self pointSize] / 2.4)
#define INSET_Y ([self pointSize] * .75)
#define MIN_PSIZE 4.0

static NSColor *lightBlueColor = nil;
static NSColor *lighterBlueColor = nil;
static NSColor *lightestBlueColor = nil;
static NSColor *transColor = nil;
static NSColor *medBlueColor = nil;
static NSColor *lightRedColor = nil;
static NSColor *lightYellowColor = nil;

@implementation VABar

/********************************/
- (id)init
{
    if (!(self = [super init])) return nil;
    pointSize = 24.0;
    currentStaff = nil;
    if (!lightBlueColor) {
        lightBlueColor = [NSColor colorWithCalibratedRed:0.065 green:0.6 blue:0.8 alpha:1.0];
        lighterBlueColor = [NSColor colorWithCalibratedRed:0.067 green:0.7 blue:0.9 alpha:1.0];
        lightestBlueColor = [NSColor colorWithCalibratedRed:0.069 green:0.8 blue:1.0 alpha:1.0];
        transColor = [NSColor colorWithCalibratedRed:0.2 green:0.2 blue:0.2 alpha:1.0];
        medBlueColor = [NSColor colorWithCalibratedRed:0.2 green:0.2 blue:1.0 alpha:1.0];
        lightYellowColor = [NSColor colorWithCalibratedRed:1.0 green:1.0 blue:.5 alpha:.5];
        lightRedColor = [NSColor colorWithCalibratedRed:1.0 green:0.7 blue:.7 alpha:1.0];
    }
    positionFont = [NSFont fontWithName:@"Helvetica" size:pointSize / 2.0];
    tupletFont = [NSFont fontWithName:@"Helvetica" size:pointSize];
    [self setVABox];
	prevPageView = nil;
	selected = NO;
    return self;
}
/********************************/
- (float)pointSize
{
//	if ([score multiPageDisplay]) return pointSize * [score pageScale];
//	else return pointSize;
	return pointSize;
}
/********************************/
- (void)setNAScore:(ScoreView *)theScore
{
    score = theScore;
}
/********************************/
// USE locations independent of the page scale....//
- (void)vANewPos:(float)xPos onStaff:(NWStaff *)theStaff onPage:(id)aPageView
{
	float yPos;
    if (currentStaff != theStaff) {
        [self vANewStaff:theStaff];
    }
	prevPageView = aPageView;
    yPos = [theStaff bottom] - (pointSize * VA_TOTALBELOW);
    vAPos.x = xPos;
    vAPos.y = yPos;
    [self setVABox];
}
/********************************/
- (id)prevPageView
{
	return prevPageView;
}
/********************************/
- (void)vANewStaff:(NWStaff *)theStaff
{
    float oldPS = pointSize;
    int newGNum;
    int prevGNum = [currentStaff gStaffNum];
    Controller *theC = CONTROLLER;
    pointSize = [theStaff pointSize];
    if (pointSize <= 0.0) pointSize = MIN_PSIZE;
    currentStaff = theStaff;
    if (pointSize != oldPS) {
        positionFont = [NSFont fontWithName:@"Helvetica" size:[self pointSize] / 2.0];
        tupletFont = [NSFont fontWithName:@"Helvetica" size:[self pointSize]];
    }
    if ([theC quicktimeOn] && prevGNum != [currentStaff gStaffNum]) {
        newGNum = [currentStaff gStaffNum];
    }
	if (![[score controller] imageSizeIsLocked]) {
		[(ImageView2 *)[[score controller] imageView] setImageSizeTo:(int)pointSize];
    	[[score controller] setCurrentPointSize:pointSize];
	}
}
/********************************/
- (void)resetSize
{
    float oldPS = pointSize;
    pointSize = [currentStaff pointSize];
    if (pointSize <= 0.0) pointSize = MIN_PSIZE;
    if (pointSize != oldPS) {
        positionFont = [NSFont fontWithName:@"Helvetica" size:[self pointSize] / 2.0];
        tupletFont = [NSFont fontWithName:@"Helvetica" size:[self pointSize]];
	}
	if (![[score controller] imageSizeIsLocked]) {
		[(ImageView2 *)[[score controller] imageView] setImageSizeTo:(int)pointSize];
    	[[score controller] setCurrentPointSize:pointSize];
	}
}
/********************************/
- (void)drawAccidentals
{
   [lightBlueColor set];    
    [DRAWER PSFillRect:sharpBox];
    [DRAWER PSFillRect:flatBox];
    [DRAWER PSFillRect:restBox];
    [DRAWER PSFillRect:undoBox];
    [[NSColor blackColor] set];
    [DRAWER PSFrameRectWithWidth:sharpBox : 0.5];
    [DRAWER PSFrameRectWithWidth:flatBox : 0.5];
    [DRAWER PSFrameRectWithWidth:restBox : 0.5];
    [DRAWER PSFrameRectWithWidth:undoBox : 0.5];
    [medBlueColor set];
    [DRAWER PSSharpButton:CGPointMake(CGRectGetMidX(sharpBox), CGRectGetMidY(sharpBox)) : pointSize];
    [DRAWER PSFlatButton:CGPointMake(CGRectGetMidX(flatBox), CGRectGetMidY(flatBox)) : pointSize];
    [DRAWER PSRestButton:CGPointMake(CGRectGetMidX(restBox), CGRectGetMidY(restBox)) : pointSize];
    [DRAWER PSUndoButton:CGPointMake(CGRectGetMidX(undoBox), CGRectGetMidY(undoBox)) : pointSize];
}
/********************************/
- (void)drawVABar:(int)mNum :(float)bPos
{
 	if ([[score controller] playingScore] != score) {
        if (selected) {
            [lightYellowColor set];
            [DRAWER PSFillRect:vABox];
            [[NSColor blueColor] set];
            NSFrameRectWithWidth(vABox, 0.5);
            NSFrameRectWithWidth(vABoxDown, 0.5);
            NSFrameRectWithWidth(vABoxUp, 0.5);
            NSFrameRectWithWidth(iosGrabBox, 0.5);  
            NSFrameRectWithWidth(iosBackBox, 0.5);
            [self drawLedgers];
            [self drawArrows];
        }
        else {
            [lightBlueColor set];
            NSFrameRectWithWidth(vABox, 0.5);
            NSFrameRectWithWidth(vABoxDown, 0.5);
            NSFrameRectWithWidth(vABoxUp, 0.5);
            NSFrameRectWithWidth(iosGrabBox, 0.5);  
            NSFrameRectWithWidth(iosBackBox, 0.5);
            [self drawLedgers];
            [self drawArrows];
        }
        [self drawColourBar:bPos];
        [self drawAccidentals];
        [[NSColor blackColor] set];
        [self drawVAText:mNum :bPos];
    }
}
/********************************/
- (void)drawGrabBox
{
    NSPoint midArrow = NSMakePoint(NSMidX(iosGrabBox), NSMaxY(iosGrabBox) - VAUP_HEIGHT * [self pointSize] * .5);
    [medBlueColor set];
    [DRAWER PSDragArrow:midArrow :[self pointSize]];
}
/********************************/
- (void)drawColourBar:(float)bPos
{
    NSRect marker;
    [self drawGrabBox];
    [medBlueColor set];
    [DRAWER PSBackArrow:NSMidX(iosBackBox) :NSMidY(iosBackBox):[self pointSize]];
    if (fmod(bPos, 1.0) == 0.0) {
	 	
        marker = NSMakeRect(NSMaxX(vABoxDown) - [self pointSize] * .4, NSMaxY(vABoxDown) +  ([self pointSize] * .15), [self pointSize] * .25, [self pointSize] * .25);
        [[NSColor redColor] set];
        [DRAWER PSFillOval:marker.origin.x : marker.origin.y : marker.size.width : marker.size.height];
    }
}
/********************************/
- (void)drawVAText:(int)mNum :(float)bPos
{
    char vAText[6];
    char tupletStr[4];
    int tuplet;
	if ([currentStaff isKindOfClass:[NWNoteWriterStaff class]]) {}
	else {
		sprintf((char *)vAText, "%.2f", bPos + 1.0);
        [DRAWER placeCharAt:(char *)vAText :vAPos.x :NSMaxY(vABoxDown) :positionFont];
		tuplet = [score getTuplet];
		if (tuplet) {
			sprintf((char *)tupletStr, "%d", tuplet);
            [DRAWER placeCharAt:(char *)tupletStr :vAPos.x + INSET_X :vABoxUp.origin.y - INSET_Y :tupletFont];
		}
	}
}
/********************************/
- (void)drawLedgers
{
    int i;
    float yPos;
#ifdef _OSX_
    NSBezierPath *path = [NSBezierPath bezierPath];
    yPos = vAPos.y + (VA_TOTALBELOW * [self pointSize]) - STEP;
    [path setLineWidth:1.0];
    for (i = 0; i < 5; i++){
        [path moveToPoint:NSMakePoint(vAPos.x,yPos)];
        [path relativeLineToPoint:NSMakePoint(LEDGER_WIDTH,0.0)];
        yPos -= STEP;
    }
    yPos = vAPos.y + ((VA_TOTALBELOW + 1.0) * [self pointSize]) + STEP;
    for (i = 0; i < 5; i++) {
        [path moveToPoint:NSMakePoint(vAPos.x,yPos)];
        [path relativeLineToPoint:NSMakePoint(LEDGER_WIDTH,0.0)];
        yPos += STEP;
    }
    [path stroke];
#else
    yPos = vAPos.y + (VA_TOTALBELOW * [self pointSize]) - STEP;
    PSsetlinewidth(1.0);
    for (i = 0; i < 5; i++){
        PSmoveto (vAPos.x,yPos);
        PSrlineto(LEDGER_WIDTH,0.0);
        yPos -= STEP;
    }
    yPos = vAPos.y + ((VA_TOTALBELOW + 1.0) * [self pointSize]) + STEP;
    for (i = 0; i < 5; i++) {
        PSmoveto (vAPos.x,yPos);
        PSrlineto(LEDGER_WIDTH,0.0);
        yPos += STEP;
    }
    PSstroke();
#endif
}
/********************************/
#define IOS_GRAB_WIDTH 1.0

- (void)setVABox
{
	float pSize = [self pointSize];
    vABox = NSMakeRect(vAPos.x, vAPos.y, VA_WIDTH * pSize, VA_TOTALHEIGHT * pSize);
	vABoxUp = NSMakeRect(NSMinX(vABox) + VAUP_HEIGHT * pSize, NSMaxY(vABox) - VAUP_HEIGHT * pSize, VAUP_HEIGHT * pSize, VAUP_HEIGHT * pSize);
	vABoxDown = NSMakeRect(NSMinX(vABox) + VAUP_HEIGHT * pSize, NSMinY(vABox), VAUP_HEIGHT * pSize, VAUP_HEIGHT * pSize);
//    iosGrabBox = NSMakeRect(NSMaxX(vABox) - (IOS_GRAB_WIDTH * pSize * .9), NSMaxY(vABox) + (pSize * 1.5) , IOS_GRAB_WIDTH * pSize * .9, IOS_GRAB_WIDTH * pSize);
//    iosBackBox = NSMakeRect(NSMaxX(vABox) - (IOS_GRAB_WIDTH * pSize * .9), NSMidY(vABox) - (pSize * 2.5), IOS_GRAB_WIDTH * pSize * .9, IOS_GRAB_WIDTH * pSize);
    iosBackBox = NSMakeRect(NSMaxX(vABox) - VAUP_HEIGHT * pSize,  NSMinY(vABox) + VAUP_HEIGHT * pSize, VAUP_HEIGHT * pSize, VAUP_HEIGHT * pSize);
    iosGrabBox = NSMakeRect(NSMaxX(vABox) - VAUP_HEIGHT * pSize , NSMaxY(iosBackBox), VAUP_HEIGHT * pSize, VAUP_HEIGHT * pSize * 5.0);
    sharpBox = NSMakeRect(NSMinX(vABox), NSMaxY(vABox) - VAUP_HEIGHT * pSize, VAUP_HEIGHT * pSize, VAUP_HEIGHT * pSize);
    flatBox = NSMakeRect(NSMaxX(vABox) - (VAUP_HEIGHT * pSize), NSMaxY(vABox) - VAUP_HEIGHT * pSize, VAUP_HEIGHT * pSize, VAUP_HEIGHT * pSize);
    restBox = NSMakeRect(NSMinX(vABox), NSMinY(vABox), VAUP_HEIGHT * pSize, VAUP_HEIGHT * pSize);
    undoBox = NSMakeRect(NSMaxX(vABox) - (VAUP_HEIGHT * pSize), NSMinY(vABox), VAUP_HEIGHT * pSize, VAUP_HEIGHT * pSize);
}
/********************************/
- (void)drawArrows
{
    NSBezierPath *path = [NSBezierPath bezierPath];
    NSBezierPath *path2 = [NSBezierPath bezierPath];  // could use reset...
    [[NSGraphicsContext currentContext] setCompositingOperation: NSCompositingOperationPlusDarker];
    [path moveToPoint:NSMakePoint(NSMinX(vABoxUp), NSMinY(vABoxUp))];
    [path relativeLineToPoint:NSMakePoint(ARROW_X, ARROW_Y*2)];
    [path relativeLineToPoint:NSMakePoint(ARROW_X, -ARROW_Y*2)];
    [path closePath];
    [path fill];
    [path2 moveToPoint:NSMakePoint(NSMinX(vABoxDown), NSMinY(vABoxDown) + VAUP_HEIGHT * [self pointSize])];
    [path2 relativeLineToPoint:NSMakePoint(ARROW_X, -ARROW_Y*2)];
    [path2 relativeLineToPoint:NSMakePoint(ARROW_X, ARROW_Y*2)];
    [path2 closePath];
    [path2 fill];
    [[NSGraphicsContext currentContext] setCompositingOperation: NSCompositingOperationCopy];
}
/********************************/
- (float)top
{
    return (NSMaxY(vABox));
}
/********************************/
- (float)bottom
{
    return vABox.origin.y;
}
/********************************/
- (NSRect)getVABox
{
    return vABox;
}
/********************************/
- (NSRect)getVABoxUp
{
    return vABoxUp;
}
/********************************/
- (NSRect)getVABoxDown
{
    return vABoxDown;
}
/********************************/
- (NSRect)getSharpBox { return sharpBox; }
- (NSRect)getFlatBox { return flatBox; }
- (NSRect)getRestBox { return restBox; }
- (NSRect)getUndoBox { return undoBox; }

/********************************/
- (NSRect)getGrabBox
{
    return iosGrabBox;
}
/********************************/
- (NSRect)getBackBox
{
    return iosBackBox;
}
/********************************/
- (NSRect)bounds
{
	return NSInsetRect(vABox, -2.0, -2.0);
}
/********************************/
- (float)vAPosX
{
    return vAPos.x;
}
/********************************/
- (float)staffTop
{
    return [currentStaff top];
}
/********************************/
- (float)staffBottom
{
    return [currentStaff bottom];
}
/********************************/
- (NWStaff *)currentStaff
{
    return currentStaff;
}
/********************************/
- (int)staffNum
{
    return [currentStaff staffNum];
}
/********************************/
- (int)gStaffNum
{
    return [currentStaff gStaffNum];
}
/********************************/
- (void)setSelected:(BOOL)yesOrNo { selected = yesOrNo; }
- (BOOL)selected { return selected; }
/********************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC vABar\n");
#endif	
    {  return; };
}
/********************************/
@end
