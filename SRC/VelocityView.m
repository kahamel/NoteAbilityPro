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

#import "VelocityView.h"
#import "VelocityData.h"
#import "VelocityMeasure.h"
#import "Utilities.h"
#import "NWAll.h"


@implementation VelocityView


#define TEXT_SIZE 8.0
#define TOPMARGIN 10.0
#define LEFTMARGIN 20.0
#define RIGHTMARGIN 10.0
#define BOTTOMMARGIN 5.0
#define HEIGHTMULT 1.0
#define MAX_VEL 128;
#define V32 32 * HEIGHTMULT
#define BACK_LWIDTH 0.5
#define START_TEXT 3.0
#define TEXT_BELOW 3.0
#define INITIAL_XOFFSET 10.0
#define VIEW_HEIGHT 170.0
#define WIDTH_EXTRA 60.0
#define GRABWIDTH 3.0
#define SELECTWIDTH 4.0
#define MINIMUM_VEL 5
#define MAXIMUM_VEL 127
#define ADD_VALUE 10
#define MEASURE_TOP 138.0
#define BARLINE_OFFSET 0.2
#define MEAUSURE_TEXT_BELOW 2.0

enum {DRAW_TOOL = 0, SELECTION_TOOL = 1, DRAWLINE_TOOL = 2, DRAWCURVE_TOOL = 3 };


static NSPoint startPoint;
static NSPoint endPoint;




- (id)initWithFrame:(NSRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        localList = [[NSMutableArray alloc] initWithCapacity:16];
        measureList = [[NSMutableArray alloc] initWithCapacity:4];
        playList = [[NSMutableArray alloc] initWithCapacity:4];
        magScale = 8.0;
        maxLoc = 0.0;
        selectedTool = DRAW_TOOL;
        measureColor = [NSColor colorWithCalibratedRed:0.0 green:0.6 blue:0.0 alpha:1.0];
        selectionRect = NSZeroRect;
        isPlaying = NO;
    }
    
    return self;
}
/*********************************/
- (IBAction)selectTool:(id)sender
{
    NSInteger item = [sender selectedTag];
    if (item != selectedTool) {
        selectedTool = (int)item;
        if (selectedTool == SELECTION_TOOL) [self setSelected:NO];
        else [self setSelected:YES];
    }
    [self display];
    
}
/*********************************/
- (void)setSelected:(BOOL)yesOrNo
{
    NSEnumerator *enum1 = [localList objectEnumerator];
    VelocityData *data;
    while ((data = [enum1 nextObject])) {
        data.selected = yesOrNo;
    }
}
/*********************************/
- (void)drawRect:(NSRect)dirtyRect
{
	char string[32];
    [[NSColor whiteColor] set];
    NSRectFill([self bounds]);
    [[NSColor blueColor] set];
    NSRect graphBounds = NSMakeRect(LEFTMARGIN, BOTTOMMARGIN, NSMaxX([self bounds]) - (LEFTMARGIN + RIGHTMARGIN), NSMaxY([self bounds]) - (BOTTOMMARGIN + TOPMARGIN));
    NSFrameRectWithWidth(graphBounds, 0.5);
    [[NSColor lightGrayColor] set];
    int i;
	NSBezierPath *path = [NSBezierPath bezierPath];
	[path setLineWidth:BACK_LWIDTH];
    for (i = 0; i < 5; ++i) {
        sprintf((char *)string, "%d", i * 32);
		[DRAWER placeCharAt:(char *)string : START_TEXT : BOTTOMMARGIN + (i * V32 * HEIGHTMULT) - TEXT_BELOW : [NSFont fontWithName:@"Helvetica" size:TEXT_SIZE]];

        [path moveToPoint:NSMakePoint(NSMinX(graphBounds), BOTTOMMARGIN + (i * V32 * HEIGHTMULT))];
        [path lineToPoint:NSMakePoint(NSMaxX(graphBounds), BOTTOMMARGIN + (i * V32 * HEIGHTMULT))];
    }
    [path stroke];
    [[NSColor darkGrayColor] set];
	path = [NSBezierPath bezierPath];
 	[path setLineWidth:BACK_LWIDTH];
    [path moveToPoint:NSMakePoint(NSMinX(graphBounds), BOTTOMMARGIN + (4 * V32 * HEIGHTMULT))];
    [path lineToPoint:NSMakePoint(NSMaxX(graphBounds), BOTTOMMARGIN + (4 * V32 * HEIGHTMULT))];
    [path moveToPoint:NSMakePoint(NSMinX(graphBounds), BOTTOMMARGIN + 5.0 * HEIGHTMULT)];
    [path lineToPoint:NSMakePoint(NSMaxX(graphBounds), BOTTOMMARGIN + 5.0 * HEIGHTMULT)];
    [path stroke];
  
    [self drawVelocities];
    [self drawMeasures];
    if (selectedTool == SELECTION_TOOL) {
        [[NSColor blueColor] set];
            [DRAWER PSFrameRectWithWidth:selectionRect : 1.0];
    }
    else if (selectedTool == DRAWLINE_TOOL && startPoint.y != 0.0) {
        [[NSColor blackColor] set];
        [DRAWER drawLineWithWidth:startPoint.x : startPoint.y : endPoint.x : endPoint.y : 3.0];
        int newVel = endPoint.y - BOTTOMMARGIN;
        if (newVel < MINIMUM_VEL) newVel = MINIMUM_VEL;
        if (newVel > MAXIMUM_VEL) newVel = MAXIMUM_VEL;
        [velocityLabel setStringValue:[NSString stringWithFormat:@"%d", newVel]];

        
    }
    else if (selectedTool == DRAWCURVE_TOOL && startPoint.y != 0.0) {
        [[NSColor blackColor] set];
        [self drawCurve];
        int newVel = endPoint.y - BOTTOMMARGIN;
        if (newVel < MINIMUM_VEL) newVel = MINIMUM_VEL;
        if (newVel > MAXIMUM_VEL) newVel = MAXIMUM_VEL;
        [velocityLabel setStringValue:[NSString stringWithFormat:@"%d", newVel]];
    }
}
/**************************/
- (void)drawCurve
{
   NSPoint c1 = NSMakePoint((startPoint.x + endPoint.x) / 2.0, startPoint.y);
   NSPoint c2 = NSMakePoint(endPoint.x, (startPoint.y + endPoint.y) / 2.0);
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:3.0];
    [path moveToPoint: NSMakePoint(startPoint.x, startPoint.y)];
    [path curveToPoint: NSMakePoint(endPoint.x, endPoint.y)
        controlPoint1:c1
        controlPoint2:c2];
    [path stroke];
}
/**************************/
// we don't need the mid point - make a triangle...

/*********************************/
- (void)drawMeasures
{
    float xLoc;
    char string[32];
    NSEnumerator *enum1 = [measureList objectEnumerator];
    NSBezierPath *path = [NSBezierPath bezierPath];
    [measureColor set];
	[path setLineWidth:0.5];
    VelocityMeasure *data;
    while ((data = [enum1 nextObject])) {
        xLoc = LEFTMARGIN + INITIAL_XOFFSET - (BARLINE_OFFSET * magScale) + ([data xLoc] * magScale);
        
        sprintf((char *)string, "%d", data.measureNum + 2);
        [DRAWER placeCharAt:(char *)string :xLoc + MEAUSURE_TEXT_BELOW :MEASURE_TOP - MEAUSURE_TEXT_BELOW  :[NSFont fontWithName:@"Helvetica" size:TEXT_SIZE]];
        
        [path moveToPoint:NSMakePoint(xLoc, BOTTOMMARGIN)];
        [path lineToPoint:NSMakePoint(xLoc, MEASURE_TOP)];
        
        
    }
    [path stroke];
}
/*********************************/
- (void)drawVelocities
{
    int vel = 0;
    NSPoint grabPoint;
    NSEnumerator *enum1 = [localList objectEnumerator];
    NSBezierPath *path = [NSBezierPath bezierPath];
    VelocityData *data;
    if (selectedTool == SELECTION_TOOL) {
        while ((data = [enum1 nextObject])) {
            vel = [data tempVel];
            grabPoint = NSMakePoint(LEFTMARGIN + INITIAL_XOFFSET + (data.xLoc * magScale), BOTTOMMARGIN + vel);
            if (data.selected) [[NSColor redColor] set];
            else [[NSColor darkGrayColor] set];
            [DRAWER drawLineWithWidth:LEFTMARGIN + INITIAL_XOFFSET + (data.xLoc * magScale) :BOTTOMMARGIN :grabPoint.x :grabPoint.y :1.0];
             [DRAWER PSFillOval:grabPoint.x - GRABWIDTH :grabPoint.y - GRABWIDTH :GRABWIDTH * 2 :GRABWIDTH * 2];
        }
    }
    else {
        [path setLineWidth:1.0];
        [[NSColor redColor] set];
        while ((data = [enum1 nextObject])) {
            vel = [data tempVel];
            grabPoint = NSMakePoint(LEFTMARGIN + INITIAL_XOFFSET + (data.xLoc * magScale), BOTTOMMARGIN + vel);
            [path moveToPoint:NSMakePoint(LEFTMARGIN + INITIAL_XOFFSET + (data.xLoc * magScale), BOTTOMMARGIN)];
            [path lineToPoint:grabPoint];
            [DRAWER PSFillOval:grabPoint.x - GRABWIDTH :grabPoint.y - GRABWIDTH :GRABWIDTH * 2 :GRABWIDTH * 2];
        }
        [path stroke];
    }
}
/*********************************/
- (IBAction)revertNotes:(id)sender
{
    NSEnumerator *enum1 = [localList objectEnumerator];
    VelocityData *data;
    while ((data = [enum1 nextObject])) {
        data.tempVel = data.originalVel;
    }
    [self display];
}
/*********************************/
- (IBAction)saveChanges:(id)sender
{
    NSEnumerator *enum1 = [localList objectEnumerator];
    VelocityData *data;
    NWNote *note;
    ScoreView *score = nil;
    if ([localList count]) {
        score = [[(VelocityData *)[localList objectAtIndex:0] note] score];
        if (score) {
            [[score undoer] setUndoType:UNDO_VELOCITY];
            [[score undoer] setNAScore:score];
            [[score undoer] emptyCopyList];
            while ((data = [enum1 nextObject])) {
                note = [data note];
                if (isAnyNote([note routineCode])) {
                    [note setNoteVelocity:data.tempVel];
                    [[score undoer] saveCopy:note];
                }
            }
        }
        [[score pageView] removeEditRect];
        [[NSApp mainWindow] makeKeyAndOrderFront:self];
    }
}
/*********************************/
- (IBAction)loadNotes:(id)sender
{
    [localList removeAllObjects];
    NSMutableArray *eList = [CONTROLLER editList];
    NSEnumerator *enum1 = [eList objectEnumerator];
    id image;
    int mNum = 0;
    float beatPos = 0.0;
    VelocityData *data;
    if ([eList count]) {
        image = [EDITOR findTrueFirstNote:eList];
        if (image) {
            mNum = [image measureNum];
            beatPos = [image beatPos];
            while ((image = [enum1 nextObject])) {
                if (isAnyNote([image routineCode])) {
                    if (![image tiedFrom]) {
                        data = [[VelocityData alloc] initWithNote:image :mNum :beatPos];
                        [localList addObject:data];
                    }
                }
            }
        }
    }
    [self calculateInitialMag];
    [self calculateMeasureData:eList :mNum :beatPos];
    [self display];
    [CONTROLLER clearEditRect];

}
/*********************************/
- (void)scoreLeaving:(ScoreView *)byeScore
{
    ScoreView *score;
    if ([localList count]) {
        score = [[(VelocityData *)[localList objectAtIndex:0] note] score];
        if (score == byeScore) {
            [self clearNotes:self];
        }
    }
    
}
/*********************************/
- (IBAction)clearNotes:(id)sender
{
    [localList removeAllObjects];
    [measureList removeAllObjects];
    [self display];
}
/*********************************/
- (IBAction)playNotes:(id)sender
{
    [playList removeAllObjects];
    ScoreView *score;
    VelocityData *vd;
    NSEnumerator *enum1 = [localList objectEnumerator];
    if ([localList count]) {
        score = [[(VelocityData *)[localList objectAtIndex:0] note] score];
        if (score) {
            while ((vd = [enum1 nextObject])) {
                [vd swapVelocities];
                [playList addObject:vd.note];
            }
            isPlaying = YES;
            [CONTROLLER playSelectionFromVelocityEditor:score :playList];
        }
    }
}
/*********************************/
- (void)stopPlaying
{
    VelocityData *vd;
    NSEnumerator *enum1 = [localList objectEnumerator];
    [playButton setState:0];
    isPlaying = NO;
    if ([localList count]) {
        while ((vd = [enum1 nextObject])) {
            [vd unswapVelocities];
            [playList addObject:vd.note];
        }
    }
}
/*********************************/
- (void)calculateMeasureData:(NSMutableArray *)eList :(int)mNum :(float)beatPos
{
    ScoreView *score;
    int startM, endM;
    float firstBeat;
    NSMutableArray *mList;
    if ([localList count]) {
        score = [[eList objectAtIndex:0] score];
        if (score) {
            mList = [score mInfoList];
            startM = [self findFirstMeasure];
            endM = [self findLastMeasure];
            firstBeat = beatPos;
            [self buildVelMeasure:mList :startM :endM :beatPos :score];
            
        }
    }
}
/*********************************/
- (void)buildVelMeasure:(NSMutableArray *)mList :(int)startM :(int)endM :(float)firstBeat :(ScoreView *)score
{
    int i;
    [measureList removeAllObjects];
    for (i = startM; i <= endM; ++i) {
        float numBeats = [[mList objectAtIndex:i] numBeats];
        float beatDist = [[CONTROLLER editor] calcDurFrom:startM :firstBeat to:i :numBeats inScore:score];
        VelocityMeasure *vm = [[VelocityMeasure alloc] initWithMeasure:i beatPos:beatDist];
        [measureList addObject:vm];
    }
}
/*********************************/
- (int)findLastMeasure
{
    NSEnumerator *enum1 = [localList objectEnumerator];
    VelocityData *vd;
    int lastM = 0;
    while ((vd = [enum1 nextObject])) {
        if (vd.measureNum > lastM) lastM = vd.measureNum;        
    }
    return lastM;
}
/*********************************/
- (int)findFirstMeasure
{
    NSEnumerator *enum1 = [localList objectEnumerator];
    VelocityData *vd;
    int firstM = 10000;
    while ((vd = [enum1 nextObject])) {
		if ([vd measureNum] < firstM) firstM = [vd measureNum];
	}
    return firstM;
}
/*********************************/
- (void)calculateInitialMag
{
    maxLoc = 0.0;
    NSEnumerator *enum1 = [localList objectEnumerator];
    VelocityData *data;
    while ((data = [enum1 nextObject])) {
        if (data.xLoc > maxLoc) maxLoc = data.xLoc;
    }
    
    if (maxLoc < 25.0) magScale = 32.0;
    else if (maxLoc < 50.0) magScale = 16.0;
    else if (maxLoc < 100.0) magScale = 8.0;
    else if (maxLoc < 200.0) magScale = 4.0;
    else if (maxLoc < 400.0) magScale = 2.0;
    else magScale = 1.0;

	NSRect frame = [self frame];
    frame.size.width = (maxLoc * magScale) + WIDTH_EXTRA;
    NSRect scrollRect = enclosingScrollView.frame;
    if (frame.size.width > scrollRect.size.width) {
        [self setFrame:frame];
        [self setNeedsDisplayInRect:[self frame]];
    }
 }
/*********************************/
- (IBAction)changeMagnification:(id)sender
{
    NSInteger dir = [(NSButton *)sender tag];
    if (dir == DOWN) magScale = magScale * .5;
    else magScale = magScale * 2.0;    
	NSRect frame = [self frame];
    frame.size.width = (maxLoc * magScale) + WIDTH_EXTRA;
    NSRect scrollRect = enclosingScrollView.frame;
    if (frame.size.width > scrollRect.size.width) {
        [self setFrame:frame];
    }
    [self display];
}
/*********************************/
enum { ADD_VEL, SUB_VEL, MULT_VEL, DIV_VEL};

/*********************************/
- (IBAction)scaleVelocities:(id)sender
{
    NSInteger tag = [(NSButton *)sender selectedTag];
    switch (tag) {
        case ADD_VEL: [self doAddition]; break;
        case SUB_VEL: [self doSubtraction]; break;
        case MULT_VEL: [self doExpansion]; break;
        case DIV_VEL: [self doCompression]; break;
    }
}
/*********************************/
- (void)doAddition
{
     VelocityData *data;
    int vel, newVel;
    NSEnumerator *enum1 = [localList objectEnumerator];
    while ((data = [enum1 nextObject])) {
        if (data.selected) {
            vel = [data tempVel];
            newVel = vel + ADD_VALUE;
            if (newVel > MAXIMUM_VEL) newVel = MAXIMUM_VEL;
            data.tempVel = newVel;
        }
    }
    [self display];
}
/*********************************/
- (void)doSubtraction
{
    VelocityData *data;
    int vel, newVel;
    NSEnumerator *enum1 = [localList objectEnumerator];
    while ((data = [enum1 nextObject])) {
        if (data.selected) {
            vel = [data tempVel];
            newVel = vel -  ADD_VALUE;
            if (newVel < MINIMUM_VEL) newVel = MINIMUM_VEL;
            data.tempVel = newVel;
        }
    }
    [self display];
}
/*********************************/
- (void)doExpansion
{
    VelocityData *data;
    int vel, newVel;
    NSEnumerator *enum1 = [localList objectEnumerator];
    while ((data = [enum1 nextObject])) {
        if (data.selected) {
            vel = [data tempVel];
            newVel = iRound(((vel - 64) * 1.25) + 64);
            if (newVel > MAXIMUM_VEL) newVel = MAXIMUM_VEL;
            if (newVel < MINIMUM_VEL) newVel = MINIMUM_VEL;
            data.tempVel = newVel;
        }
    }
    [self display];
}
/*********************************/
- (void)doCompression
{
    VelocityData *data;
    int vel, newVel;
    NSEnumerator *enum1 = [localList objectEnumerator];
    while ((data = [enum1 nextObject])) {
        if (data.selected) {
            vel = [data tempVel];
            newVel = iRound(((vel - 64) * .875) + 64);
            if (newVel > MAXIMUM_VEL) newVel = MAXIMUM_VEL;
            if (newVel < MINIMUM_VEL) newVel = MINIMUM_VEL;
            data.tempVel = newVel;
        }
    }
    [self display];
}

/*********************************/
- (void)drawMouse:(NSEvent *)theEvent
{
    NSPoint currentPos;
    int newVel;
	VelocityData *velElement = nil;
    NSEvent *nextEvent;
    BOOL waiting = YES;
    int checkMask;
	NSPoint previousPos;
    NSPoint mLoc = [theEvent locationInWindow];
	mLoc = [self convertPoint:mLoc fromView:nil];
	velElement = [self findHitMarker:mLoc];
    checkMask = (NSEventMaskLeftMouseDragged | NSEventMaskLeftMouseDragged);
    previousPos = mLoc;
    if (velElement) {
//        [self lockFocus];
        while (waiting) {
            nextEvent = [[self window] nextEventMatchingMask:checkMask];
            waiting = ([nextEvent type] != NSEventTypeLeftMouseUp);
            if (waiting) {
                currentPos = [nextEvent locationInWindow];
                currentPos = [self convertPoint:currentPos fromView:nil];
                previousPos = currentPos;
                newVel = currentPos.y - BOTTOMMARGIN;
                if (newVel < MINIMUM_VEL) newVel = MINIMUM_VEL;
                if (newVel > MAXIMUM_VEL) newVel = MAXIMUM_VEL;
                velElement.tempVel = newVel;
                [velocityLabel setStringValue:[NSString stringWithFormat:@"%d", newVel]];
                [self display];
            }
        }
//        [self unlockFocus];
    }
    else {
//        [self lockFocus];
        while (waiting) {
            nextEvent = [[self window] nextEventMatchingMask:checkMask];
            waiting = ([nextEvent type] != NSEventTypeLeftMouseUp);
            if (waiting) {
                currentPos = [nextEvent locationInWindow];
                currentPos = [self convertPoint:currentPos fromView:nil];
                [self adjustVelsUsing:previousPos to:currentPos];
                previousPos = currentPos;
                [velocityLabel setStringValue:[NSString stringWithFormat:@"%d", (int)(currentPos.y - BOTTOMMARGIN)]];
                [self display];
            }
        }
//        [self unlockFocus];
    }
}
/*********************************/

- (void)selectionMouse:(NSEvent *)theEvent
{
    NSEvent *nextEvent;
    BOOL waiting = YES;
    int checkMask;
    NSPoint mLoc = [theEvent locationInWindow];
	mLoc = [self convertPoint:mLoc fromView:nil];
    checkMask = (NSEventMaskLeftMouseDragged | NSEventMaskLeftMouseUp);
    startPoint = mLoc;
    selectionRect = NSMakeRect(startPoint.x, startPoint.y, 0.0, 0.0);
//    [self lockFocus];
    while (waiting) {
        nextEvent = [[self window] nextEventMatchingMask:checkMask];
        waiting = ([nextEvent type] != NSEventTypeLeftMouseUp);
        if (waiting) {
            [self drawEditRect:nextEvent];
        }
    }
    [self selectImagesInRect:selectionRect];
    selectionRect = NSZeroRect;
    startPoint = NSZeroPoint;
    endPoint = NSZeroPoint;
//    [self unlockFocus];
    [self display];

}
/*******************************/
- (void)selectImagesInRect:(NSRect)selRect
{
    NSEnumerator *enum1 = [localList objectEnumerator];
    VelocityData *data;
    NSPoint grabPoint;
    int vel;
    while ((data = [enum1 nextObject])) {
        vel = [data tempVel];        
        grabPoint = NSMakePoint(LEFTMARGIN + INITIAL_XOFFSET + (data.xLoc * magScale), BOTTOMMARGIN + vel);
        if (NSPointInRect(grabPoint, selRect)) data.selected = YES;
        else data.selected = NO;
    }
    
}
/*******************************/
- (void)drawEditRect:(NSEvent *)nextEvent
{
    NSPoint nextPos;
    float x1,y1,x2,y2;
    nextPos = [nextEvent locationInWindow];
    nextPos = [self convertPoint:nextPos fromView:nil];
    
    if (nextPos.x > startPoint.x) {
        x1 = startPoint.x;
        x2 = nextPos.x;
    }
    else {
        x1 = nextPos.x;
        x2 = startPoint.x;
    }
    if (nextPos.y > startPoint.y) {
        y1 = startPoint.y;
        y2 = nextPos.y;
    }
    else {
        y1 = nextPos.y;
        y2 = startPoint.y;
    }
    selectionRect = NSMakeRect(x1, y1, x2 - x1, y2 - y1);
    [self display];
}
/*********************************/
- (void)lineMouse:(NSEvent *)theEvent
{
    NSEvent *nextEvent;
    BOOL waiting = YES;
    int checkMask;
    NSPoint mLoc = [theEvent locationInWindow];
	mLoc = [self convertPoint:mLoc fromView:nil];
    checkMask = (NSEventMaskLeftMouseDragged | NSEventMaskLeftMouseUp);
    startPoint = endPoint = mLoc;
    selectionRect = NSMakeRect(startPoint.x, startPoint.y, 0.0, 0.0);
//    [self lockFocus];
    while (waiting) {
        nextEvent = [[self window] nextEventMatchingMask:checkMask];
        waiting = ([nextEvent type] != NSEventTypeLeftMouseUp);
        if (waiting) {
            endPoint = [nextEvent locationInWindow];
            endPoint = [self convertPoint:endPoint fromView:nil];
            [self display];
        }
    }
    if (startPoint.x < endPoint.x) [self adjustVelsUsing:startPoint to:endPoint];
    else [self adjustVelsUsing:endPoint to:startPoint];
    startPoint = NSZeroPoint;
    endPoint = NSZeroPoint;
//    [self unlockFocus];
    [self display];
 
}
/*********************************/
- (void)curveMouse:(NSEvent *)theEvent
{
    NSEvent *nextEvent;
    BOOL waiting = YES;
    int checkMask;
    NSPoint mLoc = [theEvent locationInWindow];
	mLoc = [self convertPoint:mLoc fromView:nil];
    checkMask = (NSEventMaskLeftMouseDragged | NSEventMaskLeftMouseUp);
    startPoint = endPoint = mLoc;
    selectionRect = NSMakeRect(startPoint.x, startPoint.y, 0.0, 0.0);
//    [self lockFocus];
    while (waiting) {
        nextEvent = [[self window] nextEventMatchingMask:checkMask];
        waiting = ([nextEvent type] != NSEventTypeLeftMouseUp);
        if (waiting) {
            endPoint = [nextEvent locationInWindow];
            endPoint = [self convertPoint:endPoint fromView:nil];
            [self display];
        }
    }
    [self checkForPointInCurve];
    startPoint = NSZeroPoint;
    endPoint = NSZeroPoint;
//    [self unlockFocus];
    [self display];
}
/*********************************/
- (void)checkForPointInCurve
{
    NSPoint c1 = NSMakePoint((startPoint.x + endPoint.x) / 2.0, startPoint.y);
    NSPoint c2 = NSMakePoint(endPoint.x, (startPoint.y + endPoint.y) / 2.0);
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path setLineWidth:3.0];
    [path moveToPoint: NSMakePoint(startPoint.x, startPoint.y)];
    [path curveToPoint: NSMakePoint(endPoint.x, endPoint.y)
         controlPoint1:c1
         controlPoint2:c2];
   
    NSBezierPath *flatPath = [path bezierPathByFlatteningPath];
    NSInteger count = [flatPath elementCount];
    NSPoint prev, curr;
    NSInteger i;
     for (i = 0; i < count; ++i) {
        NSBezierPathElement type = [flatPath elementAtIndex:i associatedPoints:&curr];
         if (type == NSBezierPathElementLineTo) {
         [self adjustVelsUsing:prev to:curr];
       }
        prev = curr;
    }
}
/*********************************/
- (void)mouseDown:(NSEvent *)theEvent
{
    switch (selectedTool) {
        case DRAW_TOOL: [self drawMouse:theEvent]; break;
        case SELECTION_TOOL: [self selectionMouse:theEvent]; break;
        case DRAWLINE_TOOL: [self lineMouse:theEvent]; break;
        case DRAWCURVE_TOOL: [self curveMouse:theEvent]; break;
    }
}
/*********************************/
- (void)adjustVelsUsing:(NSPoint)checkPoint1 to:(NSPoint)checkPoint2
{
    NSEnumerator *enum1 = [localList objectEnumerator];
    VelocityData *velElement;
    float velX, interp;
    int newVel;
    float minX = (checkPoint1.x < checkPoint2.x ? checkPoint1.x - 4.0 : checkPoint2.x - 4.0);
    float maxX = (checkPoint1.x > checkPoint2.x ? checkPoint1.x + 4.0 : checkPoint2.x + 4.0);
    
    while ((velElement = [enum1 nextObject])) {
        velX = LEFTMARGIN + INITIAL_XOFFSET + (velElement.xLoc * magScale);
        if (velX >= minX && velX <= maxX) {
            if (checkPoint1.x != checkPoint2.x) {
                interp = ((velX - checkPoint1.x) / (checkPoint2.x - checkPoint1.x)) * (checkPoint2.y - checkPoint1.y) + checkPoint1.y;
            }
            else interp = checkPoint2.y;
            newVel = interp - BOTTOMMARGIN;
            if (newVel < MINIMUM_VEL) newVel = MINIMUM_VEL;
            if (newVel > MAXIMUM_VEL) newVel = MAXIMUM_VEL;
            velElement.tempVel = newVel;
        }
    }
}
/*********************************/
- (VelocityData *)findHitMarker:(NSPoint)cPoint
{
    NSRect checkRect;
    NSPoint grabPoint;
    NSEnumerator *enum1 = [localList objectEnumerator];
    VelocityData *velElement;
    while ((velElement = [enum1 nextObject])) {
        grabPoint = NSMakePoint(LEFTMARGIN + INITIAL_XOFFSET + (velElement.xLoc * magScale), BOTTOMMARGIN + [velElement tempVel]);
        checkRect = NSMakeRect(grabPoint.x - SELECTWIDTH, grabPoint.y - SELECTWIDTH, SELECTWIDTH * 2, SELECTWIDTH * 2);
        if (NSPointInRect(cPoint, checkRect)) {
            return velElement;
        }
    }
    return nil;
}
/*********************************/
- (void)dealloc
{
    NSLog(@"DEALLOC VELOCITY VIEW");
    [playList removeAllObjects];
    [localList removeAllObjects];
    [measureList removeAllObjects];
}
/*********************************/
- (BOOL)acceptsFirstResponder { return YES; }
/*********************************/
/*******************************/
- (void)resetCursorRects
{
//	[self addCursorRect:[self bounds] cursor:[NSCursor arrowCursor]];
	[self addCursorRect:[self bounds] cursor:[NSCursor crosshairCursor]];
}

/**********************************/
- (BOOL)acceptsFirstMouse:(NSEvent *)event { return YES; }

@end
