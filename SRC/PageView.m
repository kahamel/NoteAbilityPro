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
#import <ApplicationServices/ApplicationServices.h>
#import <Quartz/Quartz.h>
#import "PreviewView.h"
#import "NWNoteWriterStaff.h"
#ifdef NA_VERSION_3
#import "TempView.h"
#endif
/*********************************************************************/
@implementation PageView
/*********************************************************************/
#define OUTSIDE_STAFF 20.0
#define MAX_RECTS 128
#define SELECT_ARROW_WIDTH 24.0
/*********************************************************************/
static 	NSPoint startPoint;
static	int 	startMNum;
static	int 	endMNum;
static	int 	startStaffNum;
static	int 	endStaffNum;
static	NSRect rectList[MAX_RECTS];
static int 	pageList[MAX_RECTS];
static 	int	numRects = 0;
static float startX;
static float endX;
static NWStaff *startStaff;
static NWStaff *endStaff;
static int printingPage = 0;
static BOOL cPState = NO;
static float scaleDown = 1.0;
static NWImage *activeImage = nil;	// holds the active image during input...
extern NSColor *naBlueColor;
extern NSColor *naRedColor;
extern NSColor *lizColor;
extern NSColor *nathanColor;
extern NSColor *naYellowColor;
static NSColor *selColor = nil;
static int lastNotePlayed = 0;
BOOL inPrint = NO;
/*******************************/
#define LAST_RECT_ORIGIN -100.0
#define LAST_RECT_SIZE 6.0
/*******************************/

- (BOOL) wantsLayer { return YES; }

- (void)initVars
{
    [self setWantsLayer:YES];
    cBeatPos = 0.0;
    cMeasure = 0;
    cStaff = 0;
    scale = 1.0;
    hGuideList = [[NSMutableArray alloc] initWithCapacity:2];
    vGuideList = [[NSMutableArray alloc] initWithCapacity:2];
    lastvp = -1.0;
    lasthp = -1.0;
    cursorRect = NSMakeRect(LAST_RECT_ORIGIN, LAST_RECT_ORIGIN, LAST_RECT_SIZE, LAST_RECT_SIZE);
    if (!selColor) selColor = [NSColor colorWithCalibratedRed:0.2 green:0.2 blue:0.4 alpha:0.1];

    playbackCursor = [CALayer layer];
    playbackCursor.backgroundColor = [NSColor blueColor].CGColor;
    playbackCursor.frame = offScreenRect;
    playbackCursor.shouldRasterize= YES;
    
    [self.layer addSublayer:playbackCursor];

    
//    playbackBeatCursor = [CALayer layer];
//   NSImage *image = [NSImage imageNamed:@"playbackMarker"];
//    playbackBeatCursor.contents = image;
//    playbackBeatCursor.contentsGravity = kCAGravityCenter;
//    playbackBeatCursor.frame = offScreenRect;
//    [self.layer addSublayer:playbackBeatCursor];
}

- (id)initWithFrame:(NSRect)frameRect
{
    self = [super initWithFrame:frameRect];
    if (self) {
        [self initVars];
    }
    return self;
}
/*******************************/
- (void)checkLyric
{
    id  eList = [[score controller] editList];
    if ([eList count] && isALyric([[eList objectAtIndex:0] routineCode]) &&
        [[score controller] shouldEditLyrics]) {
        [[score chooser] setCommand:[[eList objectAtIndex:0] getText]];
        if ([[eList objectAtIndex:0] hasDash])
            [[score chooser] addCommand:@"-"];
        else if ([[eList objectAtIndex:0] hasUnderscore])
            [[score chooser] addCommand:@"_"];
    }
}
/*******************************/
- (void)setPageValues:(int)staff :(int)measure :(float)bPos
{
    cStaff = staff;
    cMeasure = measure;
    cBeatPos = bPos;
}
/*******************************/
- (void)setNAScore:(ScoreView *)theScore
{
    score = theScore;
}
/*******************************/
- (void)setPageNumber:(int)pNum
{
    pageNumber = pNum;
    printingPage = pNum;		/* should normally be itself */
}
/*******************************/

- (void)dragVABar
{
    int checkMask = (NSEventMaskLeftMouseDragged | NSEventMaskLeftMouseUp);
//    [self lockFocus];
    [self placeCursorProc:[[self window] currentEvent] :checkMask withOffset:VADRAG_OFFSET];
//    [self unlockFocus];
}
/*******************************/
- (void)mouseUp:(NSEvent *)theEvent
{
    [score setOMDirty:YES];
}
/*******************************/
- (void)mouseDown:(NSEvent *)theEvent
{
    [score setOMDirty:NO];

   int whatFlag = [score whatFlag];
    int checkMask = (NSEventMaskLeftMouseDragged | NSEventMaskLeftMouseUp | NSEventMaskLeftMouseDown);
#ifdef NA_VERSION_3
    [super mouseDown:theEvent];
#endif
    
    NSInteger clickCount = [theEvent clickCount];
    if (clickCount == 2) {
	    NSPoint mouseStart = [self convertPoint:[theEvent locationInWindow] fromView:nil];
		if ([score findClosestPedal:mouseStart]) {
			return;
		}
	}

    if ([theEvent modifierFlags] & NSEventModifierFlagCommand) whatFlag = PLACE_CURSOR;
#ifdef NA_VERSION_2
    if ((whatFlag != SELECT)  && ([theEvent modifierFlags] & NSEventModifierFlagControl))
        whatFlag = SELECT;
    if ((whatFlag != SELECT) && [theEvent modifierFlags] & NSEventModifierFlagOption)
        whatFlag = QUICKSCRAWL;
#else 
    if ((whatFlag != SELECT) && ([theEvent modifierFlags] & NSEventModifierFlagOption) &&
		([theEvent modifierFlags] & NSEventModifierFlagCommand))
        whatFlag = QUICKSCRAWL;
	else if ((whatFlag != SELECT)  && ([theEvent modifierFlags] & NSEventModifierFlagOption))
        whatFlag = SELECT;
#endif
    
    [score setDirty:YES];
    [score moveToPage:pageNumber];
#ifdef SMART_SLUR
	[score clearRecentNotes];
#endif
    switch(whatFlag) {
        case INSERT:
            [self insertProc:theEvent :checkMask]; break;
        case SELECT:
            [self  selectProc:theEvent :checkMask]; break;
        case PLACE_CURSOR:
			if ([score multiPageDisplay]) [score placeCursorProc:theEvent :checkMask withOffset:0.0]; 
            else [self placeCursorProc:theEvent :checkMask withOffset:0.0]; 
			break;
        case SELECT_SCORE:
            [self selectScoreProc:theEvent :checkMask]; break;
        case INSERT_TEXT:
            [self insertTextProc:theEvent :checkMask]; break;
        case INSERT_LYRICS:
			if ([score multiPageDisplay]) [score placeCursorProc:theEvent :checkMask withOffset:0.0];
            else [self placeCursorProc:theEvent :checkMask withOffset:0.0];
			break;
        case INSERT_DIM:
            [self insertDimProc:theEvent :checkMask]; break;
        case DRAW_ARP:
            [self drawArpProc:theEvent :checkMask]; break;
        case DRAW_BEAM:
            [self drawBeamProc:theEvent :checkMask]; break;
        case DRAW_SLUR:
            [self drawSlurProc:theEvent :checkMask]; break;
        case DRAW_DOUBLESLUR:
            [self drawSlur5Proc:theEvent :checkMask]; break;
        case DRAW_MREST:
            [self drawMRestProc:theEvent :checkMask]; break;
        case DRAW_TUPLET:
            [self drawTupletProc:theEvent :checkMask]; break;
        case DRAW_CRESC:
            [self drawCrescProc:theEvent :checkMask]; break;
        case DRAW_TRILL:
            [self drawTrillProc:theEvent :checkMask]; break;
        case DRAW_LINE:
            [self drawLineProc:theEvent :checkMask]; break;
        case DRAW_OCT:
            [self drawOctProc:theEvent :checkMask]; break;
        case DRAW_RECT:
            [self drawRectProc:theEvent :checkMask]; break;
        case DRAW_CIRCLE:
            [self drawCircleProc:theEvent :checkMask]; break;
        case DRAW_CURVE:
            [self drawCurveProc:theEvent :checkMask]; break;
        case INSERT_MAX:
            [self insertMaxProc:theEvent :checkMask]; break;
        case QUICKSCRAWL:
            [self quickScrawlProc:theEvent :checkMask]; break;
		case INSERT_FWD:
			[self insertFWDProc:theEvent :checkMask]; break;
		case INSERT_PFWD:
			[self insertPFWDProc:theEvent :checkMask]; break;
		case INSERT_GFWD:
			[self insertGFWDProc:theEvent :checkMask]; break;
		case INSERT_LFWD:
			[self insertLFWDProc:theEvent :checkMask]; break;
		case INSERT_KILLFWD:
			[self insertKillFWDProc:theEvent :checkMask]; break;
		case DRAW_FREEHAND:
            [self drawFreehandProc:theEvent :checkMask :0]; break;
		case DRAW_FREEHAND2:
            [self drawFreehandProc:theEvent :checkMask :1]; break;
    }
}
/*******************************/
#import "quickScrawl.h"
#import "quickDefs.h"
NSBezierPath *quickScrawlPath;
/*******************************/
- (void)quickScrawlProc:(NSEvent *)theEvent :(int)theMask
{
    int whichScrawl, rCode;
    int process = 0;
    NSPoint prevMouse;
    BOOL waiting = YES;
//    [self lockFocus];
    [score setEditMode:QUICKSCRAWL_MODE];
    mouseStart = [theEvent locationInWindow];
    mouseStart = [self convertPoint:mouseStart fromView:nil];
    [[score chooser] collectPoints:mouseStart];
    prevMouse = lastMouse = mouseStart;
    clearVectors();
//    [self lockFocus];
    quickScrawlPath = [NSBezierPath bezierPath];
    [quickScrawlPath moveToPoint:NSMakePoint(mouseStart.x, mouseStart.y)];
    while (waiting) {
        theEvent = [[self window] nextEventMatchingMask:theMask];
        mouseEnd = [theEvent locationInWindow];
        mouseEnd = [self convertPoint:mouseEnd fromView:nil];
        if ((prevMouse.x != mouseEnd.x) || (prevMouse.y != mouseEnd.y)) {
            [quickScrawlPath lineToPoint:NSMakePoint(mouseEnd.x, mouseEnd.y)];
            [self setNeedsDisplayInRect:NSInsetRect([quickScrawlPath bounds], -1.0, -1.0)];
            prevMouse.x = mouseEnd.x;
            prevMouse.y = mouseEnd.y;
            if (khAbs(mouseEnd.x - lastMouse.x) > VECTORLENGTH ||
                khAbs(mouseEnd.y - lastMouse.y) > VECTORLENGTH) {
                dragVector = findVectorDirection(lastMouse, mouseEnd);
                checkDirection();
                lastMouse = mouseEnd;
            }
        }
        waiting = ([theEvent type] != NSEventTypeLeftMouseUp);
    }
    whichScrawl = compareVector();
    if (whichScrawl < ALLVECTORS) {
        rCode = quickScrawlImages[whichScrawl];
        if (rCode==PLAYSCORE) process=PLAYSCORE;
        else if (rCode==ADDSHARP) process=ADDSHARP;
        else if (rCode==ADDNATURAL) process=ADDNATURAL;
        else if (rCode==ADDFLAT) process=ADDFLAT;
        else if (rCode) [[score chooser] scrawlImage:rCode];
    }
//    [self unlockFocus];
    [score setEditMode:NULL_MODE];
    [self setNeedsDisplayInRect:[quickScrawlPath bounds]];
    if (process == PLAYSCORE) [[score controller] playScore:self];
    else if (process == ADDFLAT) [[score editor] editAddAccidental:-1];
    else if (process == ADDNATURAL) [[score editor] editAddAccidental:0];
    else if (process == ADDSHARP) [[score editor] editAddAccidental:1];
}

/*******************************/
- (BOOL)checkVerticalPos:(NSPoint)cPos
{
    int rCode = [[score chooser] check1Click];
    if (!isANoteOrNathan(rCode)) return YES;
    if (cPos.y > [[score vABar] top] || cPos.y < [[score vABar] bottom])
        return NO;
    else return YES;
}
/*******************************/
- (void)insertProc:(NSEvent *)theEvent :(int)theMask
{
    id theImage, lastImage, nextNote;
    BOOL waiting = YES;
    NSRect oldRect;
    float saveBeatPos = [score beatCounter];
    int saveMeasure = [score cMeasure];
    NSPoint currentPos, newPos,savePos;
	if ([theEvent modifierFlags] & NSEventModifierFlagShift) gShift = YES;
	else gShift = NO;
    currentPos = [theEvent locationInWindow];
    currentPos = [self convertPoint:currentPos fromView:nil];
    lastNotePlayed = 0;
    if (![score checkVABox:currentPos]) {
        if ([self checkVerticalPos:currentPos]) {
            [[score chooser] collectPoints:currentPos];
			
//            [self lockFocus];
			
            [[score controller] setActivity:DRAGGING];
//            [[[score controller] selectionColour] set];

            theImage = [[score chooser] chooseImage];	// this draws but doesn't appear
            if (theImage) {
                activeImage = theImage;	// set as activeImage
                oldRect = [score clearEditList];
                if (!NSIsEmptyRect(oldRect))
                    [self setNeedsDisplayInRect:NSUnionRect(oldRect, [theImage getExtendedEraseRect])];
                else
                    [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];
                [self drawRulerPos:currentPos];
                [[[score controller] editList] addObject:theImage];
                [theImage setIsSelected:YES];
				
				[self adjustToImageGrid:theImage :&currentPos];
				
                if (isAnyNote([theImage routineCode])) {
                    [[[score controller] player] playScreenNote:theImage inScore:score];  // CHANGED TO NEW ROUTINES...
                }
/** ADDED **/	
				if (isAnyNote([theImage routineCode])) {
					currentPos.x = [theImage x1];
					[theImage adjustToNewPoint:currentPos];
					[theImage calcOffsets];
					[theImage calcValuesInMove];
			}
/** ADDED **/
                while (waiting) {
                    theEvent = [[self window] nextEventMatchingMask:theMask];
                    newPos = [theEvent locationInWindow];
                    newPos = [self convertPoint:newPos fromView:nil];
					[self drawRulerPos:newPos];
                    if (theImage) {
                        [self adjustToImageGridY:theImage :&newPos];
                        savePos = newPos;
                        
                        if (isADynamicOrCresc([theImage routineCode]) && [CONTROLLER shouldAlignDynamics]){
                            newPos.y = currentPos.y = [theImage y1];
                        }
                        if (isANoteOrRest([theImage routineCode])) {
                            newPos.x = currentPos.x = [theImage x1];
                        }
                        if (newPos.y != currentPos.y || newPos.x != currentPos.x) {
                            [self checkScroll:newPos];
                            [self moveAndPlayAndAdjust:theImage :newPos];
                            currentPos = newPos;
                        }
                    }
                    waiting = ([theEvent type] != NSEventTypeLeftMouseUp);
                }
                [self mouseUp:theEvent];
                [self updateRulers:NSZeroPoint];
                if (isAnyNote([theImage routineCode])) {
                    [[[score controller] player] lastNoteOffInScore:score];
                }
                activeImage = nil;	// reset to nil...
            }
            [[score controller] setActivity:NULL_ACTIVITY];
			
			[self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];
//			[score doCache:[theImage getExtendedEraseRect] onPageView:self];
			
//            [self unlockFocus];
			
            if (theImage) {
                if (isANoteOrNathan([theImage routineCode])) {
                    [score insertNewNote:theImage];
//KH ADDED 
//					[self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];
//KH ADDED
                    if (isANathanNote([theImage routineCode])) lastImage = nil;
                    else lastImage = [[score chooser] buildTiesFrom:theImage];
                    if (!gShift) [score incrementCursorPast:(lastImage? lastImage : theImage)];
                    [score setPreviousPos:saveBeatPos :saveMeasure];
                    nextNote = [theImage tiedTo];
                    while (nextNote) {
                        [[[score controller] editList] addObject:nextNote];
                        [nextNote setIsSelected:YES];
                        nextNote = [nextNote tiedTo];
                    }
					if ([score multiPageDisplay]) [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];
                }
                else if (isARest([theImage routineCode])) {
                    [score insertNewRest:theImage];
                    lastImage = [[score chooser] buildOtherRestsFrom:theImage inScore:score];
                    [score incrementCursorPast:(lastImage? lastImage : theImage)];
                }
                else [score imageToCache:theImage];
            }
        }
    }
}
/*******************************/
- (BOOL) scrollPointToVisible:(NSPoint)point
{
    NSRect r;
    r.origin.x = point.x - 5.0;
    r.origin.y = point.y - 5.0;
    r.size.width = r.size.height = 10.0;
    return [self scrollRectToVisible:r];
}
/*******************************/
- (void)checkScroll:(NSPoint)cPoint
{
    BOOL canScroll;
    NSRect visibleRect;
//	if ([score multiPageDisplay]) [score checkScroll:cPoint]; // pass all scroll checks...
//    else { 
		visibleRect = [self visibleRect];
		canScroll = !NSEqualRects(visibleRect , [self bounds]);
		if (canScroll && !NSPointInRect(cPoint , visibleRect)) {
			[self scrollPointToVisible:cPoint];
		}
//    }
}
/*******************************/
- (void)selectProc:(NSEvent *)theEvent :(int)theMask
{
    NSPoint currentPos = [theEvent locationInWindow];
    NSRect lastRect;
	BOOL bpfResult = NO;
    NSMutableArray *eList = [[score controller] editList];
//    [self lockFocus];
    currentPos = [self convertPoint:currentPos fromView:nil];
    if ([score checkVABox:currentPos] == NO) {
        [score resetEditMenu]; // Don't alter the link button
        if ([score isShiftKeyDown:theEvent] && numRects < MAX_RECTS - 1) {
            startPoint = currentPos;
			[self drawRulerPos:startPoint];
            [self createEditRect:theMask];
            lastRect = rectList[numRects-1];
            [score addImageFromRect:lastRect];
            [self graySelectedNotes];
			[self updateRulers:NSZeroPoint];
            
            if ([eList count])[score showEditMenuAt:lastRect];
            
        }
        else if ([score editMode] == MADE_RECT) {
			[score checkSmartSlurs:eList];  
            [self moveSelectedImages:currentPos :theEvent :theMask];
            if ([score editMode] == OUTSIDE_RECT) {
                [self removeEditRectAndReset];
                [score setEditMode:NULL_MODE];
            }
        }
        if ([score editMode] == NULL_MODE) {
			if ([theEvent modifierFlags] & NSEventModifierFlagOption) {
				bpfResult = [score scoreCheckAndModifyBPF:currentPos :theEvent onPage:pageNumber];
			}
			
            if (!bpfResult) {
				[score findImage:currentPos];
				if ([[[score controller] editList] count]) {
					[self graySelectedNotes];
					[self moveImage:[eList objectAtIndex:0] :theEvent :&currentPos
								   :theMask];
                    
                    [score showEditMenuAt:NSMakeRect(currentPos.x, currentPos.y, 2.0, 2.0)];

				}
				if ([score editMode] == NULL_MODE) {
					startPoint = currentPos;
					[self createEditRect:theMask];
					lastRect = rectList[numRects-1];
					[score findImageFromRect:lastRect];
					[self graySelectedNotes];
					[self checkLyric];
                    
                    if ([eList count]) [score showEditMenuAt:lastRect];

				}
			}
        }
        if ([score editMode] == JUST_MOVED) {
            [self removeEditRectAndReset];
            [score setEditMode:NULL_MODE];
        }
    }
//    [self unlockFocus];
}
/*******************************/

- (void)moveAndPlayAndAdjust:(id)theImage :(NSPoint)thePos
{
    NSRect oldRect = [theImage getExtendedEraseRect];
//    NSRect newRect;
    [theImage adjustToNewPoint:thePos];
    [theImage calcOffsets];
    [theImage calcValuesInMove];
    if (isAnyNote([theImage routineCode])) {
        if ([theImage keyNote] != lastNotePlayed) {
            [[[score controller] player] changeNote:theImage inScore:score];
        }
        lastNotePlayed = [theImage keyNote];
    }
    if ([score multiPageDisplay]) {
		[self redrawMultiplePages:theImage :oldRect];
	}
	else [self setNeedsDisplayInRect:NSUnionRect(oldRect, [theImage getExtendedEraseRect])];
}
/*******************************/
- (void)moveAndPlay:(id)theImage :(NSPoint)thePos
{
    NSRect oldRect = [theImage getExtendedEraseRect];
    [theImage howardAdjustToNewPoint:thePos];
    [theImage calcOffsets];
    [theImage calcValuesInMove];
    if (isAnyNote([theImage routineCode])) {
        if ([theImage keyNote] != lastNotePlayed) {
            [[[score controller] player] changeNote:theImage inScore:score];
        }
        lastNotePlayed = [theImage keyNote];
    }
    if ([score multiPageDisplay]) {
		[self redrawMultiplePages:theImage :oldRect];
	}
	else [self setNeedsDisplayInRect:NSUnionRect(oldRect, [theImage getExtendedEraseRect])];
}
/*******************************/
- (void)adjustOneImage:(id)theImage :(NSPoint)newPos
{
    NSRect theRect = [theImage getExtendedEraseRect];
    [theImage adjustToNewPoint2:newPos];
    [self setNeedsDisplayInRect:NSUnionRect(theRect, [theImage getExtendedEraseRect])];
}
/*******************************/
- (void)stretchOneImage:(id)theImage :(NSPoint)newPos
{
    NSRect theRect = [theImage getExtendedEraseRect];
    [theImage adjustToNewPoint3:newPos];
    [self setNeedsDisplayInRect:NSUnionRect(theRect, [theImage getExtendedEraseRect])];
}
/*******************************/
- (void)moveImage:(id)theImage :(NSEvent *)theEvent :(NSPoint *)cPos :(int)theMask
{
    BOOL waiting = YES;
    NSPoint prevPos,newPos;
    [[score controller] setActivity:DRAGGING];
    //    if (!isATextImage([theImage routineCode]))
    //        [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];
    prevPos = *cPos;
    [[score undoer] setUndoType:MOVE_IMAGE];
    [[score undoer] setNAScore:score];
    [[score undoer] copyImage:theImage];    
    if (isANoteOrRest([theImage routineCode])) [theImage saveXPos];
    if ([theEvent modifierFlags] & NSEventModifierFlagOption) {
        [theImage selectAllCP];
    }
    lastNotePlayed = 0;
	[self drawRulerPos:*cPos];
    while (waiting) {
        theEvent = [[self window] nextEventMatchingMask:theMask];
        *cPos = [theEvent locationInWindow];
        *cPos = [self convertPoint:*cPos fromView:nil];
		[self drawRulerPos:*cPos];
        [self adjustToImageGridY:theImage :cPos];
		if (isANoteWriterNoteOrRest([theImage routineCode])) [self adjustToImageGridX:theImage :cPos];
		if (isANoteWriterBeam([theImage routineCode])) [self adjustToImageGridX:theImage :cPos];
		if (isANoteOrRest([theImage routineCode]) && !([theEvent modifierFlags] & NSEventModifierFlagControl)) cPos->x = prevPos.x;
        if (cPos->x != prevPos.x || cPos->y != prevPos.y) {
            [self checkScroll:*cPos];
            
             if ([theImage gotFirstCP]) {
                newPos.x = [theImage x1] + (cPos->x - prevPos.x);
                newPos.y = [theImage y1] + (cPos->y - prevPos.y);
                [self adjustToImageGridY:theImage :&newPos];
                if (isANoteWriterNoteOrRest([theImage routineCode])) [self adjustToImageGridX:theImage :&newPos];
                if (isANoteWriterBeam([theImage routineCode])) [self adjustToImageGridX:theImage :&newPos];
                [theImage restrainMove:&newPos];
                [self moveAndPlay:theImage :newPos];
            }
            if ([theImage gotSecondCP]) {
                newPos.x = [theImage x2] + (cPos->x - prevPos.x);
                newPos.y = [theImage y2] + (cPos->y - prevPos.y);
                [self adjustToImageGridY:theImage :&newPos];
                if (isANoteWriterNoteOrRest([theImage routineCode])) [self adjustToImageGridX:theImage :&newPos];
                if (isANoteWriterBeam([theImage routineCode])) [self adjustToImageGridX:theImage :&newPos];
                [self adjustOneImage:theImage :newPos];
            }
            if ([theImage gotThirdCP]) {
                newPos.x = [theImage x3] + (cPos->x - prevPos.x);
                newPos.y = [theImage y3] + (cPos->y - prevPos.y);
                [self stretchOneImage:theImage :newPos];
            }
            if ([theImage gotFourthCP]) {
                if ([theImage routineCode] == DOUBLESLUR) {
                    newPos.x = [theImage eX1] + (cPos->x - prevPos.x);
                    newPos.y = [theImage eY1] + (cPos->y - prevPos.y);
                    NSRect theRect = [theImage getExtendedEraseRect];
                    [theImage adjustToNewPointE1:newPos];
                    [self setNeedsDisplayInRect:NSUnionRect(theRect, [theImage getExtendedEraseRect])];
                }
                else {
                    newPos.x = [theImage x4] + (cPos->x - prevPos.x);
                    newPos.y = [theImage y4] + (cPos->y - prevPos.y);
                    NSRect theRect = [theImage getExtendedEraseRect];
                    [theImage adjustToNewPoint4:newPos];
                    [self setNeedsDisplayInRect:NSUnionRect(theRect, [theImage getExtendedEraseRect])];
                 }
            }
            if ([theImage gotFifthCP]) {
                if ([theImage routineCode] == DOUBLESLUR) {
                    newPos.x = [theImage eX2] + (cPos->x - prevPos.x);
                    newPos.y = [theImage eY2] + (cPos->y - prevPos.y);
                    NSRect theRect = [theImage getExtendedEraseRect];
                    [theImage adjustToNewPointE2:newPos];
                    [self setNeedsDisplayInRect:NSUnionRect(theRect, [theImage getExtendedEraseRect])];
                }
                else {
                    newPos.x = [theImage x5] + (cPos->x - prevPos.x);
                    newPos.y = [theImage y5] + (cPos->y - prevPos.y);
                    NSRect theRect = [theImage getExtendedEraseRect];
                    [theImage adjustToNewPoint5:newPos];
                    [self setNeedsDisplayInRect:NSUnionRect(theRect, [theImage getExtendedEraseRect])];
               }
            }
            if ([theImage selectedCP] >= SELECT_EXTRA && ([theImage routineCode] == FREEGRAPHIC || [theImage routineCode] == EXTENDED_PEDAL)) {
                int whichCP = [theImage gotSelectedExtra];
                if (whichCP) {
                    newPos.x = (cPos->x - prevPos.x);
                    newPos.y = (cPos->y - prevPos.y);
                    NSRect theRect = [theImage getExtendedEraseRect];
                    [theImage adjustToNewPointExtra:whichCP by:newPos];
                    [self setNeedsDisplayInRect:NSUnionRect(theRect, [theImage getExtendedEraseRect])];
                }
            }
            prevPos = *cPos;
        }
        waiting = ([theEvent type] != NSEventTypeLeftMouseUp);
    }
    [self mouseUp:theEvent];
    [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];
	[self updateRulers:NSZeroPoint];
    if (isAnyNote([theImage routineCode]))
        [[[score controller] player] lastNoteOffInScore:score];
    //    if ([theImage routineCode] == TUPLET) [theImage drawImage];
    [[score controller] setActivity:NULL_ACTIVITY];
    [[score editor] adjustMovedImage:theImage]; /// KAH HERE 
    [self removeEditRectAndReset];
    [score setEditMode:JUST_MOVED];
}
/*******************************/
- (void)placeCursorProc:(NSEvent *)theEvent :(int)theMask withOffset:(float)dist
{
    BOOL waiting = YES;
    NSPoint currentPos = [theEvent locationInWindow];
    NSPoint newPos;
    [[self window] makeKeyAndOrderFront:nil];
//    [self lockFocus];
    currentPos = [self convertPoint:currentPos fromView:nil];
    currentPos.x += dist;
	[[score vABar] setSelected:YES];
    [self positionCursor:currentPos];
    while (waiting) {
        theEvent = [[self window] nextEventMatchingMask:theMask];
        newPos = [theEvent locationInWindow];
        newPos.x += dist;
        newPos = [self convertPoint:newPos fromView:nil];
        if (currentPos.x != newPos.x || currentPos.y != newPos.y)
            [self positionCursor:newPos];
        currentPos = newPos;
        waiting = ([theEvent type] != NSEventTypeLeftMouseUp);
    }
	[[score vABar] setSelected:NO];
//    [self unlockFocus];
	[score setCursor];
}
/*******************************/
- (void)positionCursor:(NSPoint)currentPos
{
    System *system;
    id theStaff;
    int mNum;
    float bPos;
	Page *aPage;
	if ([[[score vABar] currentStaff] isKindOfClass:[NWNoteWriterStaff class]]) {
		aPage = [[score pageList] objectAtIndex:pageNumber];
		bPos = ((int)(currentPos.x / 6.0)) * 6.0;
		if (bPos < 6.0) bPos = 6.0;
		if (bPos > [score width] - 48.0) bPos = [score width] - 48.0;
		theStaff = [score closestStaff:currentPos.y];
		[aPage setCursorPos:bPos];
		[score setCursor];
	}
	else {
		system = [score systemFrom:currentPos.y];
		theStaff = [score closestStaffInSystem:system :currentPos.y];
		mNum = [score findMeasureFrom:currentPos.x onSystem:system];
		bPos = [score getBeatPosFromX:currentPos.x inMeasure:mNum];		
		if (bPos < 0.0) bPos = 0.0;
		else if (bPos > [score getBeatMax:mNum])
			bPos = [score getBeatMax:mNum] - 0.25;
		bPos = (khRound(bPos * 4)) / 4;
		[score repositionCursorOnStaff:theStaff atMeasure:mNum atBeat:bPos];
	}
}
/*******************************/
- (void)selectScoreProc:(NSEvent *)theEvent :(int)theMask
{
    BOOL waiting = YES;
    BOOL firstTime = YES;
    NSRect oldRect, arrowRect, saveRect;
    NSPoint currentPos = [theEvent locationInWindow];
//    [self lockFocus];
    currentPos = [self convertPoint:currentPos fromView:nil];
    if ([score checkVABox:currentPos] == NO) {
        if ([score editMode] != FIRST_CLICK) {
            oldRect = [score clearEditList];
            [self removeEditRect];
            [score setEditMode:FIRST_CLICK];
            while (waiting) {
                startStaff = [self getPosition:&startMNum from:currentPos];
                startStaffNum = [startStaff gStaffNum];
                startX = currentPos.x;
                [self checkScroll:currentPos];
                arrowRect = NSMakeRect(startX-2.0,[startStaff y1] - OUTSIDE_STAFF, SELECT_ARROW_WIDTH, [startStaff pointSize] + OUTSIDE_STAFF + OUTSIDE_STAFF + 4.0);
                if (firstTime) [self setNeedsDisplayInRect:arrowRect];
                else [self setNeedsDisplayInRect:NSUnionRect(arrowRect, saveRect)];
                saveRect = arrowRect;
                firstTime = NO;
                theEvent = [[self window] nextEventMatchingMask:theMask];
                currentPos = [theEvent locationInWindow];
                currentPos = [self convertPoint:currentPos fromView:nil];
                waiting = ([theEvent type] != NSEventTypeLeftMouseUp);
            }
        }
        else {
            [score setEditMode:SECOND_CLICK];
            [self createScoreArrow:theEvent :theMask];
            [score collectImagesFrom:startMNum :startX :startStaffNum
                                  to:endMNum :endX :endStaffNum];
            [self grayNotes];
            
            [score showEditMenu2At:NSMakeRect(currentPos.x-10.0, currentPos.y, 20.0, 24.0)];
            
            if ([score multiPageDisplay]) [[score documentView] setNeedsDisplay:YES];
			else [self setNeedsDisplay:YES];
        }
    }
//    [self unlockFocus];
}
/*******************************/
- (void)insertTextProc:(NSEvent *)theEvent :(int)theMask
{
    NSPoint currentPos = [theEvent locationInWindow];
    currentPos = [self convertPoint:currentPos fromView:nil];
    if ([score checkVABox:currentPos] == NO) {
        [[score chooser] createTextWith:currentPos inView:self];
    }
}
/*******************************/
- (void)insertDimProc:(NSEvent *)theEvent :(int)theMask
{
    NSPoint currentPos = [theEvent locationInWindow];
    currentPos = [self convertPoint:currentPos fromView:nil];
    if ([score checkVABox:currentPos] == NO) {
        [[score chooser] createDimTextWith:currentPos inView:self];
    }
}
/*******************************/
- (void)insertMaxProc:(NSEvent *)theEvent :(int)theMask
{
    NSPoint currentPos = [theEvent locationInWindow];
    currentPos = [self convertPoint:currentPos fromView:nil];
    if ([score checkVABox:currentPos] == NO) {
        [[score chooser] createMaxTextWith:currentPos inView:self];
    }
}
/*******************************/
- (void)insertFWDProc:(NSEvent *)theEvent :(int)theMask
{
    NSPoint currentPos = [theEvent locationInWindow];
    currentPos = [self convertPoint:currentPos fromView:nil];
    if ([score checkVABox:currentPos] == NO) {
        [[score chooser] createFWDTextWith:currentPos inView:self];
    }
}
/*******************************/
- (void)insertPFWDProc:(NSEvent *)theEvent :(int)theMask
{
    NSPoint currentPos = [theEvent locationInWindow];
    currentPos = [self convertPoint:currentPos fromView:nil];
    if ([score checkVABox:currentPos] == NO) {
        [[score chooser] createPFWDTextWith:currentPos inView:self];
    }
}
/*******************************/
- (void)insertGFWDProc:(NSEvent *)theEvent :(int)theMask
{
    NSPoint currentPos = [theEvent locationInWindow];
    currentPos = [self convertPoint:currentPos fromView:nil];
    if ([score checkVABox:currentPos] == NO) {
        [[score chooser] createGFWDTextWith:currentPos inView:self];
    }
}
/*******************************/
- (void)insertLFWDProc:(NSEvent *)theEvent :(int)theMask
{
    NSPoint currentPos = [theEvent locationInWindow];
    currentPos = [self convertPoint:currentPos fromView:nil];
    if ([score checkVABox:currentPos] == NO) {
        [[score chooser] createLFWDTextWith:currentPos inView:self];
    }
}
/*******************************/
- (void)insertKillFWDProc:(NSEvent *)theEvent :(int)theMask
{
    NSPoint currentPos = [theEvent locationInWindow];
    currentPos = [self convertPoint:currentPos fromView:nil];
    if ([score checkVABox:currentPos] == NO) {
        [[score chooser] createKillFWDTextWith:currentPos inView:self];
    }
}
/*******************************/
- (void)drawSlur5Proc:(NSEvent *)theEvent :(int)theMask
{
    NSEvent *nextEvent;
    NSPoint nextPos;
    NSRect oldRect;
    NWSlur5 *theImage;
    BOOL waiting = YES;
    float x1, y1, x2, y2, x3, y3, x4, y4, x5, y5;
    [[self window] setAcceptsMouseMovedEvents:YES];
//    [self lockFocus];
    startPoint = [theEvent locationInWindow];
    startPoint = [self convertPoint:startPoint fromView:nil];
    theMask = theMask | NSEventMaskMouseMoved;
    if ([score checkVABox:startPoint] == NO) {
        [self drawRulerPos:startPoint];
        x1 = startPoint.x;
        y1 = startPoint.y;
        x3 = x2 = x1 + 1.0;// to ensure it draws.
        y3 = y2 = y1;
        theImage = [[score chooser] createSlur5:x1 :y1 :x2 :y2 :x2 :y2 :x2 :y2 :x2 :y2];
        activeImage = theImage;	// set as activeImage
		[theImage setDrawing:YES];
        oldRect = [score clearEditList];
		if (!NSIsEmptyRect(oldRect))
            [self setNeedsDisplayInRect:NSUnionRect(oldRect, [theImage getExtendedEraseRect])];
        else
            [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];
        [[[score controller] editList] addObject:theImage];
        [theImage setIsSelected:YES];
        while (waiting) {
            nextEvent = [[self window] nextEventMatchingMask:theMask];
            nextPos = [nextEvent locationInWindow];
            nextPos = [self convertPoint:nextPos fromView:nil];
            [self drawRulerPos:nextPos];
            [self checkScroll:nextPos];
            x3 = x2 = nextPos.x;
            y3 = y2 = nextPos.y;
            if (x1 == x2) {
                x2 += 1.0; x3 += 1.0;
            }
            [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];
            [theImage adjustToNewPoint2:NSMakePoint(x2,y2)];
            [theImage adjustToNewPoint3:NSMakePoint(x3,y3)];
            [theImage calcValuesInMove];
            [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];
            waiting = ([nextEvent type] != NSEventTypeLeftMouseDown);
        }
        waiting = YES;
        while (waiting) {
            nextEvent = [[self window] nextEventMatchingMask:theMask];
            nextPos = [nextEvent locationInWindow];
            nextPos = [self convertPoint:nextPos fromView:nil];
            [self checkScroll:nextPos];
            [self drawRulerPos:nextPos];
            x3 = nextPos.x;
            y3 = nextPos.y;
            if (x1 == x3) x3 += 1.0;
            [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];
            [theImage adjustToNewPoint3:NSMakePoint(x3,y3)];
            [theImage calcValuesInMove];
            [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];
            waiting = ([nextEvent type] != NSEventTypeLeftMouseDown);
		}
        waiting = YES;
        while (waiting) {
            nextEvent = [[self window] nextEventMatchingMask:theMask];
            nextPos = [nextEvent locationInWindow];
            nextPos = [self convertPoint:nextPos fromView:nil];
            [self checkScroll:nextPos];
            [self drawRulerPos:nextPos];
            x4 = nextPos.x;
            y4 = nextPos.y;
            if (x1 == x4) x4 += 1.0;
            [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];
            [theImage adjustToNewPointE1:NSMakePoint(x4,y4)];
            [theImage calcValuesInMove];
            [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];
            waiting = ([nextEvent type] != NSEventTypeLeftMouseDown);
		}
        waiting = YES;
        while (waiting) {
            nextEvent = [[self window] nextEventMatchingMask:theMask];
            nextPos = [nextEvent locationInWindow];
            nextPos = [self convertPoint:nextPos fromView:nil];
            [self checkScroll:nextPos];
            [self drawRulerPos:nextPos];
            x5 = nextPos.x;
            y5 = nextPos.y;
            if (x1 == x5) x5 += 1.0;
            [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];
            [theImage adjustToNewPointE2:NSMakePoint(x5,y5)];
            [theImage calcValuesInMove];
            [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];
            waiting = ([nextEvent type] != NSEventTypeLeftMouseDown);
        }
        [self mouseUp:theEvent];
        
        [theImage setDrawing:NO];
        activeImage = nil;
        [self updateRulers:NSZeroPoint];
        [score setEditMode:NULL_MODE];
    }
//    [self unlockFocus];
    [[self window] setAcceptsMouseMovedEvents:NO];
}
/*******************************/
- (void)drawSlurProc:(NSEvent *)theEvent :(int)theMask
{
    NSEvent *nextEvent;
    NSPoint nextPos;
    NSRect oldRect;
    NWSlur *theImage;
    BOOL waiting = YES;
    float x1,y1,x2,y2,x3,y3;
    [[self window] setAcceptsMouseMovedEvents:YES];
//    [self lockFocus];
    startPoint = [theEvent locationInWindow];
    startPoint = [self convertPoint:startPoint fromView:nil];
    theMask = theMask | NSEventMaskMouseMoved;
    if ([score checkVABox:startPoint] == NO) {
        [self drawRulerPos:startPoint];
        x1 = startPoint.x;
        y1 = startPoint.y;
        x3 = x2 = x1 + 1.0;// to ensure it draws.
        y3 = y2 = y1;
        theImage = [[score chooser] createSlur:x1 :y1 :x2 :y2 :x2 :y2];
		[theImage setDrawing:YES];
        activeImage = theImage;	// set as activeImage
        oldRect = [score clearEditList];
		if (!NSIsEmptyRect(oldRect))
            [self setNeedsDisplayInRect:NSUnionRect(oldRect, [theImage getExtendedEraseRect])];
        else
            [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];
        [[[score controller] editList] addObject:theImage];
        [theImage setIsSelected:YES];
        while (waiting) {
            nextEvent = [[self window] nextEventMatchingMask:theMask];
            nextPos = [nextEvent locationInWindow];
            nextPos = [self convertPoint:nextPos fromView:nil];
            [self drawRulerPos:nextPos];
            [self checkScroll:nextPos];
            x3 = x2 = nextPos.x;
            y3 = y2 = nextPos.y;
            if (x1 == x2) {
                x2 += 1.0; x3 += 1.0;
            }
            [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];
            [theImage adjustToNewPoint2:NSMakePoint(x2,y2)];
            [theImage adjustToNewPoint3:NSMakePoint(x3,y3)];
            [theImage calcValuesInMove];
            [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];
            waiting = ([nextEvent type] != NSEventTypeLeftMouseUp);
        }
        waiting = YES;
        while (waiting) {
            nextEvent = [[self window] nextEventMatchingMask:theMask];
            nextPos = [nextEvent locationInWindow];
            nextPos = [self convertPoint:nextPos fromView:nil];
            [self checkScroll:nextPos];
            [self drawRulerPos:nextPos];
            x3 = nextPos.x;
            y3 = nextPos.y;
            if (x1 == x3) x3 += 1.0;
            [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];
            [theImage adjustToNewPoint3:NSMakePoint(x3,y3)];
            [theImage calcValuesInMove];
            [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];
            waiting = ([nextEvent type] != NSEventTypeLeftMouseDown);
        }
        [self mouseUp:theEvent];
		[theImage calcExtraPointsOnNew];
		[theImage setDrawing:NO];
        activeImage = nil;
        [self updateRulers:NSZeroPoint];
        [score setEditMode:NULL_MODE];
    }
//    [self unlockFocus];
    [[self window] setAcceptsMouseMovedEvents:NO];
}
/*******************************/  // ALTERED
- (void)drawCrescProc:(NSEvent *)theEvent :(int)theMask
{
    NSEvent *nextEvent;
    NSPoint nextPos;
    BOOL waiting = YES;
    NWGraphics *theImage;
    NSRect theRect, oldRect;
    CGFloat gridSize = [score currentImageSize] / 8;
    float x1,y1,x2,y2;	
    float height = [PREFERENCES crescWidth] * gridSize;
	BOOL shiftDown = (([theEvent modifierFlags] & NSEventModifierFlagShift)  ? YES : NO);
//    [self lockFocus];
    startPoint = [theEvent locationInWindow];
    startPoint = [self convertPoint:startPoint fromView:nil];
    if ([score checkVABox:startPoint] == NO) {
        [self drawRulerPos:startPoint];
        [self adjustToGrid:&startPoint.y :gridSize];
        
        x1 = x2 = startPoint.x;
        y1 = y2 = startPoint.y;
        y2 = y1 + height;
        theImage = [[score chooser] createCresc:x1 :y1 :x2 :y1 :shiftDown];
        activeImage = theImage;	// set as activeImage
        oldRect = [score clearEditList];
	    if (!NSIsEmptyRect(oldRect))
            [self setNeedsDisplayInRect:NSUnionRect(oldRect, [theImage getExtendedEraseRect])];
        else
            [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];             
        [[[score controller] editList] addObject:theImage];
        [theImage setIsSelected:YES];
        
        y1 = [theImage y1];  // reset y1 after adjustment
        while (waiting) {
            nextEvent = [[self window] nextEventMatchingMask:theMask];
            nextPos = [nextEvent locationInWindow];
            nextPos = [self convertPoint:nextPos fromView:nil];
            [self drawRulerPos:nextPos];
            [self adjustToGrid:&nextPos.y :gridSize];
            [self checkScroll:nextPos];
            theRect = [theImage getExtendedEraseRect];
            x2 = nextPos.x;
            y2 = [theImage y1] + height;
            [theImage adjustToNewPoint2:NSMakePoint(x2,y2)];
            
            [theImage setCrescMidY:[theImage y1]];
            
            [theImage calcValuesInMove];
            [self setNeedsDisplayInRect:NSUnionRect(theRect, [theImage getExtendedEraseRect])];
            waiting = ([nextEvent type] != NSEventTypeLeftMouseUp);
        }
        [self mouseUp:theEvent];
       activeImage = nil;
        [self updateRulers:NSZeroPoint];
        [score setEditMode:NULL_MODE];
    }
//    [self unlockFocus];
}
/*******************************/
#define BEAM_CENTRE (pSize / 16)
- (void)drawBeamProc:(NSEvent *)theEvent :(int)theMask
{
    NSEvent *nextEvent;
    NSPoint nextPos;
    BOOL waiting = YES;
    NWGraphics *theImage;
    NSRect theRect, oldRect;
    CGFloat gridSize = [score currentImageSize] / 8;
    float pSize = [score currentImageSize];
    float x1,y1,x2,y2;
//    [self lockFocus];
    startPoint = [theEvent locationInWindow];
    startPoint = [self convertPoint:startPoint fromView:nil];
    if ([score checkVABox:startPoint] == NO) {
        [self drawRulerPos:startPoint];
        [self adjustToGrid:&startPoint.y :gridSize];
        x1 = x2 = startPoint.x;
        y1 = y2 = startPoint.y - BEAM_CENTRE;
        theImage = [[score chooser] createMoveableBeam:x1 :y1 : x2 : y2];
        /// INSERTED FOR INPUT
        activeImage = theImage;	// set as activeImage
        oldRect = [score clearEditList];
	if (!NSIsEmptyRect(oldRect))
            [self setNeedsDisplayInRect:NSUnionRect(oldRect, [theImage getExtendedEraseRect])];
        else
            [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];             
        [[[score controller] editList] addObject:theImage];
        [theImage setIsSelected:YES];
        /// INSERTED FOR INPUT
        while (waiting) {
            nextEvent = [[self window] nextEventMatchingMask:theMask];
            nextPos = [nextEvent locationInWindow];
            nextPos = [self convertPoint:nextPos fromView:nil];
            [self drawRulerPos:nextPos];
            [self adjustToGrid:&nextPos.y :gridSize];
            [self checkScroll:nextPos];
            theRect = [theImage getExtendedEraseRect];
            x2 = nextPos.x;
            y2 = nextPos.y - BEAM_CENTRE;
            [theImage adjustToNewPoint2:NSMakePoint(x2,y2)];
            [theImage calcValuesInMove];
            [self setNeedsDisplayInRect:NSUnionRect(theRect, [theImage getExtendedEraseRect])];
            waiting = ([nextEvent type] != NSEventTypeLeftMouseUp);
        }
        [self mouseUp:theEvent];
       activeImage = nil;
        [self updateRulers:NSZeroPoint];
        [score setEditMode:NULL_MODE];
    }
//    [self unlockFocus];
}
/*******************************/

- (void)drawMRestProc:(NSEvent *)theEvent :(int)theMask
{
    NSEvent *nextEvent;
    NSPoint nextPos;
    BOOL waiting = YES;
    BOOL fixed = NO;
    NWGraphics *theImage;
    NSRect theRect, oldRect;
    CGFloat gridSize = [score currentImageSize] / 8;
    float x1,y1,x2;
//    [self lockFocus];
    startPoint = [theEvent locationInWindow];
    startPoint = [self convertPoint:startPoint fromView:nil];
    if ([theEvent modifierFlags] & NSEventModifierFlagShift) fixed = YES;
    if ([score checkVABox:startPoint] == NO) {
        [self drawRulerPos:startPoint];
        [self adjustToGrid:&startPoint.y :gridSize];
        x1 = x2 = startPoint.x;
        y1 = startPoint.y;
        theImage = [[score chooser] createMRest:x1 :y1 :x2 :y1 :fixed];
        /// INSERTED FOR INPUT
        activeImage = theImage;	// set as activeImage
        oldRect = [score clearEditList];
	if (!NSIsEmptyRect(oldRect))
            [self setNeedsDisplayInRect:NSUnionRect(oldRect, [theImage getExtendedEraseRect])];
        else
            [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];             
        [[[score controller] editList] addObject:theImage];
        [theImage setIsSelected:YES];
        /// INSERTED FOR INPUT
        while (waiting) {
            nextEvent = [[self window] nextEventMatchingMask:theMask];
            nextPos = [nextEvent locationInWindow];
            nextPos = [self convertPoint:nextPos fromView:nil];
            [self drawRulerPos:nextPos];
            [self adjustToGrid:&nextPos.y :gridSize];
            [self checkScroll:nextPos];
            theRect = [theImage getExtendedEraseRect];
            x2 = nextPos.x;
            y1 = nextPos.y;
            [theImage adjustToNewPoint2:NSMakePoint(x2,y1)];
            [theImage calcValuesInMove];
            [self setNeedsDisplayInRect:NSUnionRect(theRect, [theImage getExtendedEraseRect])];
            waiting = ([nextEvent type] != NSEventTypeLeftMouseUp);
        }
        [self mouseUp:theEvent];
       activeImage = nil;
        [self updateRulers:NSZeroPoint];
        [score setEditMode:NULL_MODE];
    }
//    [self unlockFocus];
}
/*******************************/
- (void)drawTrillProc:(NSEvent *)theEvent :(int)theMask
{
    NSEvent *nextEvent;
    NSPoint nextPos;
    BOOL waiting = YES;
    NWGraphics *theImage;
    NSRect theRect, oldRect;
    CGFloat gridSize = [score currentImageSize] / 8;
    float x1,y1,x2;
//    [self lockFocus];
    startPoint = [theEvent locationInWindow];
    startPoint = [self convertPoint:startPoint fromView:nil];
    if ([score checkVABox:startPoint] == NO) {
        [self drawRulerPos:startPoint];
        [self adjustToGrid:&startPoint.y :gridSize];
        x1 = x2 = startPoint.x;
        y1 = startPoint.y;
        theImage = [[score chooser] createTrill:x1 :y1 :x2 :y1];
        /// INSERTED FOR INPUT
        activeImage = theImage;	// set as activeImage
        oldRect = [score clearEditList];
	if (!NSIsEmptyRect(oldRect))
            [self setNeedsDisplayInRect:NSUnionRect(oldRect, [theImage getExtendedEraseRect])];
        else
            [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];             
        [[[score controller] editList] addObject:theImage];
        [theImage setIsSelected:YES];
        /// INSERTED FOR INPUT
        while (waiting) {
            nextEvent = [[self window] nextEventMatchingMask:theMask];
            nextPos = [nextEvent locationInWindow];
            nextPos = [self convertPoint:nextPos fromView:nil];
            [self drawRulerPos:nextPos];
            [self adjustToGrid:&nextPos.y :gridSize];
            [self checkScroll:nextPos];
            theRect = [theImage getExtendedEraseRect];
            if (x1 > nextPos.x) {
                x2 = x1;
                x1 = nextPos.x;
                [theImage adjustToNewPoint:NSMakePoint(x1, y1)];
            }
            else x2 = nextPos.x;
            y1 = nextPos.y;
            [theImage adjustToNewPoint2:NSMakePoint(x2, y1)];
            [theImage calcValuesInMove];
            [self setNeedsDisplayInRect:NSUnionRect(theRect, [theImage getExtendedEraseRect])];
            waiting = ([nextEvent type] != NSEventTypeLeftMouseUp);
        }
        [self mouseUp:theEvent];
       activeImage = nil;
        [self updateRulers:NSZeroPoint];
        [score setEditMode:NULL_MODE];
    }
//    [self unlockFocus];
}
/*******************************/
- (void)drawArpProc:(NSEvent *)theEvent :(int)theMask
{
    NSEvent *nextEvent;
    NSPoint nextPos;
    NWGraphics *theImage;
    NSRect theRect, oldRect;
    BOOL waiting = YES;
    float gridSize = [score currentImageSize] / 8;
    float x1,y1,y2;
//    [self lockFocus];
    startPoint = [theEvent locationInWindow];
    startPoint = [self convertPoint:startPoint fromView:nil];
    if ([score checkVABox:startPoint] == NO) {
        [self drawRulerPos:startPoint];
        [self adjustToGrid:&startPoint.y :gridSize];
        x1 = startPoint.x;
        y1 = y2 = startPoint.y;
        theImage = [[score chooser] createArp:x1 :y1 :x1 :y2];
        /// INSERTED FOR INPUT
        activeImage = theImage;	// set as activeImage
        oldRect = [score clearEditList];
	if (!NSIsEmptyRect(oldRect))
            [self setNeedsDisplayInRect:NSUnionRect(oldRect, [theImage getExtendedEraseRect])];
        else
            [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];             
        [[[score controller] editList] addObject:theImage];
        [theImage setIsSelected:YES];
        /// INSERTED FOR INPUT
        while (waiting) {
            nextEvent = [[self window] nextEventMatchingMask:theMask];
            nextPos = [nextEvent locationInWindow];
            nextPos = [self convertPoint:nextPos fromView:nil];
            [self drawRulerPos:nextPos];
            [self checkScroll:nextPos];
            theRect = [theImage getExtendedEraseRect];
            if (y1 > nextPos.y) {
                y2 = y1;
                y1 = nextPos.y;
                [theImage adjustToNewPoint:NSMakePoint(x1,y1)];
            }
            else y2 = nextPos.y;
            x1 = nextPos.x;
            [theImage adjustToNewPoint2:NSMakePoint(x1, y2)];
            [theImage calcValuesInMove];
            [self setNeedsDisplayInRect:NSUnionRect(theRect, [theImage getExtendedEraseRect])];
            waiting = ([nextEvent type] != NSEventTypeLeftMouseUp);
        }
        [self mouseUp:theEvent];
       activeImage = nil;
        [self updateRulers:NSZeroPoint];
        [score setEditMode:NULL_MODE];
    }
//    [self unlockFocus];
}
/*******************************/
- (void)drawOctProc:(NSEvent *)theEvent :(int)theMask
{
    NSEvent *nextEvent;
    NSPoint nextPos;
    NSRect theRect, oldRect;
    NWGraphics *theImage;
    BOOL waiting = YES;
    int direction = UP;
    CGFloat gridSize = [score currentImageSize] / 8;
    float x1,y1,x2;
//    [self lockFocus];
    startPoint = [theEvent locationInWindow];
    if ([theEvent modifierFlags] & NSEventModifierFlagShift) direction = DOWN;
    startPoint = [self convertPoint:startPoint fromView:nil];
    if ([score checkVABox:startPoint] == NO) {
        [self drawRulerPos:startPoint];
        [self adjustToGrid:&startPoint.y :gridSize];
        x1 = x2 = startPoint.x;
        y1 = startPoint.y;
        theImage = [[score chooser] createOct:x1 :y1 :x2 :y1 :direction];
        /// INSERTED FOR INPUT
        activeImage = theImage;	// set as activeImage
        oldRect = [score clearEditList];
	if (!NSIsEmptyRect(oldRect))
            [self setNeedsDisplayInRect:NSUnionRect(oldRect, [theImage getExtendedEraseRect])];
        else
            [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];             
        [[[score controller] editList] addObject:theImage];
        [theImage setIsSelected:YES];
        /// INSERTED FOR INPUT
        while (waiting) {
            nextEvent = [[self window] nextEventMatchingMask:theMask];
            nextPos = [nextEvent locationInWindow];
            nextPos = [self convertPoint:nextPos fromView:nil];
            [self drawRulerPos:nextPos];
            [self adjustToGrid:&nextPos.y :gridSize];
            [self checkScroll:nextPos];
            theRect = [theImage getExtendedEraseRect];
            if (x1 > nextPos.x) {
                x2 = x1;
                x1 = nextPos.x;
                [theImage adjustToNewPoint:NSMakePoint(x1, y1)];
            }
            else x2 = nextPos.x;
            y1 = nextPos.y;
            [theImage adjustToNewPoint2:NSMakePoint(x2, y1)];
            [theImage calcValuesInMove];
            [self setNeedsDisplayInRect:NSUnionRect(theRect, [theImage getExtendedEraseRect])];
            waiting = ([nextEvent type] != NSEventTypeLeftMouseUp);
        }
        [self mouseUp:theEvent];
       activeImage = nil;
        [self updateRulers:NSZeroPoint];
        [score setEditMode:NULL_MODE];
    }
//    [self unlockFocus];
}
/*******************************/
/*******************************/
static void constrainLine(CGFloat x1, CGFloat y1, CGFloat *x2, CGFloat *y2)
{
    float height = *y2 - y1;
    float width = *x2 - x1;
	float min;
	if (width != 0.0 && height != 0.0 && fabs(width) != 0.0 && fabs(height) != 0.0) {
		if (width > 0.0) { //RIGHT
			if (height > 0.0) { //QUAD1
				if (width / height > 2.0) *y2 = y1;
				else if (width / height < 0.5) *x2 = x1;
				else {
					min = (height < width ? height : width);
					*y2 = y1 + min;
					*x2 = x1 + min;
				}
			}
			else { // QUAD2
				if (width / fabs(height) > 2.0) *y2 = y1;
				else if (width / fabs(height) < 0.5) *x2 = x1;
				else {
					min = (fabs(height) < width ? fabs(height) : width);
					*y2 = y1 - min;
					*x2 = x1 + min;
				}
			}
		}
		else { //LEFT
			if (height < 0.0) { //QUAD3
				if (fabs(width) / fabs(height) > 2.0) *y2 = y1;
				else if (fabs(width) / fabs(height) < 0.5) *x2 = x1;
				else {
					min = (fabs(height) < fabs(width) ? fabs(height) : fabs(width));
					*y2 = y1 - min;
					*x2 = x1 - min;
				}
			}
			else { // QUAD4
				if (fabs(width) / height > 2.0) *y2 = y1;
				else if (fabs(width) / height < 0.5) *x2 = x1;
				else {
					min = (height < fabs(width) ? height :  fabs(width));
					*y2 = y1 + min;
					*x2 = x1 - min;
				}
			}
		}
	}
}
/******************************/
-(void)drawLineProc:(NSEvent *)theEvent :(int)theMask
{
    NSPoint nextPos;
    BOOL waiting = YES;
    NSRect theRect, oldRect;
    NWGraphics *theImage;
    CGFloat gridSize = [score currentImageSize] / 8;
    CGFloat x1,y1,x2,y2,prevX2, prevY2;
    BOOL shiftKey = ([theEvent modifierFlags] & NSEventModifierFlagShift ? YES : NO);
//    [self lockFocus];
    startPoint = [theEvent locationInWindow];
    startPoint = [self convertPoint:startPoint fromView:nil];
    if ([score checkVABox:startPoint] == NO) {
        [self drawRulerPos:startPoint];
        [self adjustToGrid:&startPoint.y :gridSize];
        prevX2 = x2 = x1 = startPoint.x;
        prevY2 = y2 = y1 = startPoint.y;
        theImage = [[score chooser] createLine:x1 :y1 :x2 :y2];
        /// INSERTED FOR INPUT
        activeImage = theImage;	// set as activeImage
        oldRect = [score clearEditList];
	if (!NSIsEmptyRect(oldRect))
            [self setNeedsDisplayInRect:NSUnionRect(oldRect, [theImage getExtendedEraseRect])];
        else
            [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];             
        [[[score controller] editList] addObject:theImage];
        [theImage setIsSelected:YES];
        /// INSERTED FOR INPUT
        while (waiting) {
            theEvent = [[self window] nextEventMatchingMask:theMask];
            nextPos = [theEvent locationInWindow];
            nextPos = [self convertPoint:nextPos fromView:nil];
            [self adjustToGrid:&nextPos.y :gridSize];
            [self drawRulerPos:nextPos];
            [self checkScroll:nextPos];
            x2 = nextPos.x;
            y2 = nextPos.y;
            if (y2 != prevY2 || x2 != prevX2) {
                theRect = [theImage getExtendedEraseRect];
				if (shiftKey) constrainLine(x1, y1, &x2, &y2);
                prevX2 = x2; prevY2 = y2;
                [theImage adjustToNewPoint2:NSMakePoint(x2,y2)];
                [theImage calcValuesInMove];
                [self setNeedsDisplayInRect:NSUnionRect(theRect, [theImage getExtendedEraseRect])];
             }
            waiting = ([theEvent type] != NSEventTypeLeftMouseUp);
        }
        [self mouseUp:theEvent];
        activeImage = nil;
        [self updateRulers:NSZeroPoint];
        [score setEditMode:NULL_MODE];
    }
//    [self unlockFocus];
}
/*******************************/
static void makeSquare(NSPoint *point1, NSPoint *point2, float *x1, float *y1, float *x2, float *y2)
{
    float height = *y2 - *y1;
    float width = *x2 - *x1;
    if (height < width) {
        if ((*point2).x < (*point1).x) {*x1 = *x2 - height; (*point2).x = *x1;}
        else {*x2 = *x1 + height; (*point2).x = *x2;}
    }
    else {
        if ((*point2).y < (*point1).y) {*y1 = *y2 - width; (*point2).y = *y1;}
        else {*y2 = *y1 + width; (*point2).y = *y2;}
    }
}
/*******************************/
- (void)drawRectProc:(NSEvent *)theEvent :(int)theMask
{
    NSEvent *nextEvent;
    NSPoint nextPos;
    NSRect theRect, eRect, otherRect;
    NWGraphics *theImage;
    NSRect oldRect = NSMakeRect(0.0,0.0,0.0,0.0);
    CGFloat gridSize = [score currentImageSize] / 8;
    BOOL waiting = YES;
    BOOL shiftKey = ([theEvent modifierFlags] & NSEventModifierFlagShift ? YES : NO);
    float x1,y1,x2,y2;
//    [self lockFocus];

    startPoint = [theEvent locationInWindow];
    startPoint = [self convertPoint:startPoint fromView:nil];
    if ([score checkVABox:startPoint] == NO) {
        [self drawRulerPos:startPoint];
        [self adjustToGrid:&startPoint.y :gridSize];
        x1 = x2 = startPoint.x;
        y1 = y2 = startPoint.y;
        theImage = [[score chooser] createRect:x1 :y1 :x2 :y2];
        /// INSERTED FOR INPUT
        activeImage = theImage;	// set as activeImage
        otherRect = [score clearEditList];
	if (!NSIsEmptyRect(otherRect))
            [self setNeedsDisplayInRect:NSUnionRect(otherRect, [theImage getExtendedEraseRect])];
        else
            [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];             
        [[[score controller] editList] addObject:theImage];
        [theImage setIsSelected:YES];
        /// INSERTED FOR INPUT
        while (waiting) {
            nextEvent = [[self window] nextEventMatchingMask:theMask];
            nextPos = [nextEvent locationInWindow];
            nextPos = [self convertPoint:nextPos fromView:nil];
            [self adjustToGrid:&nextPos.y :gridSize];
            [self drawRulerPos:nextPos];
            [self checkScroll:nextPos];
            if (nextPos.x < startPoint.x) {x1 = nextPos.x; x2 = startPoint.x;}
            else {x1 = startPoint.x; x2 = nextPos.x;}
            if (nextPos.y < startPoint.y) {y1 = nextPos.y; y2 = startPoint.y;}
            else {y1 = startPoint.y; y2 = nextPos.y;}
            if (shiftKey) makeSquare(&startPoint,&nextPos,&x1,&y1,&x2,&y2);
            theRect = NSMakeRect(x1, y1, x2-x1, y2-y1);
            if (!NSEqualRects(theRect,oldRect)) {
                oldRect = theRect;
                eRect = [theImage getExtendedEraseRect];
                [theImage adjustToNewPoint:NSMakePoint(x1,y1)];
                [theImage adjustToNewPoint2:NSMakePoint(x2,y2)];
                [theImage calcValuesInMove];
                [self setNeedsDisplayInRect:NSUnionRect(eRect, [theImage getExtendedEraseRect])];
            }
            waiting = ([nextEvent type] != NSEventTypeLeftMouseUp);
        }
        [self mouseUp:theEvent];
       activeImage = nil;
        [self updateRulers:NSZeroPoint];
        [score setEditMode:NULL_MODE];
    }
//    [self unlockFocus];
}
/*******************************/
- (void)drawCircleProc:(NSEvent *)theEvent :(int)theMask
{
    NSEvent *nextEvent;
    NSPoint nextPos;
    NSRect theRect,otherRect;
    NWGraphics *theImage;
    NSRect oldRect = NSMakeRect(0.0,0.0,0.0,0.0);
    CGFloat gridSize = [score currentImageSize] / 8;
    BOOL waiting = YES;
    BOOL shiftKey = ([theEvent modifierFlags] & NSEventModifierFlagShift ? YES : NO);
    float x1,y1,x2,y2;
//    [self lockFocus];
    startPoint = [theEvent locationInWindow];
    startPoint = [self convertPoint:startPoint fromView:nil];
    if ([score checkVABox:startPoint] == NO) {
        [self drawRulerPos:startPoint];
        [self adjustToGrid:&startPoint.y :gridSize];
        x1 = x2 = startPoint.x;
        y1 = y2 = startPoint.y;
        theImage = [[score chooser] createOval:x1 :y1 :x2 :y2];
        /// INSERTED FOR INPUT
        activeImage = theImage;	// set as activeImage
        otherRect = [score clearEditList];
	if (!NSIsEmptyRect(otherRect))
            [self setNeedsDisplayInRect:NSUnionRect(otherRect, [theImage getExtendedEraseRect])];
        else
            [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];             
        [[[score controller] editList] addObject:theImage];
        [theImage setIsSelected:YES];
        /// INSERTED FOR INPUT
        while (waiting) {
            nextEvent = [[self window] nextEventMatchingMask:theMask];
            nextPos = [nextEvent locationInWindow];
            nextPos = [self convertPoint:nextPos fromView:nil];
            [self adjustToGrid:&nextPos.y :gridSize];
            [self drawRulerPos:nextPos];
            [self checkScroll:nextPos];
            if (nextPos.x < startPoint.x) {x1 = nextPos.x; x2 = startPoint.x;}
            else {x1 = startPoint.x; x2 = nextPos.x;}
            if (nextPos.y < startPoint.y) {y1 = nextPos.y; y2 = startPoint.y;}
            else {y1 = startPoint.y; y2 = nextPos.y;}
            if (shiftKey) makeSquare(&startPoint,&nextPos,&x1,&y1,&x2,&y2);
            theRect = NSMakeRect(x1, y1, x2-x1, y2-y1);
            if (!NSEqualRects(theRect,oldRect)) {
                [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];
                oldRect = theRect;
                [theImage adjustToNewPoint:NSMakePoint(x1,y1)];
                [theImage adjustToNewPoint2:NSMakePoint(x2,y2)];
                [theImage calcValuesInMove];
                [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];
            }
            waiting = ([nextEvent type] != NSEventTypeLeftMouseUp);
        }
        [self mouseUp:theEvent];
       activeImage = nil;
        [self updateRulers:NSZeroPoint];
        [score setEditMode:NULL_MODE];
    }
 //   [self unlockFocus];
}
/*******************************/
- (void)drawTupletProc:(NSEvent *)theEvent :(int)theMask
{
    NSEvent *nextEvent;
    NSPoint nextPos;
    NSRect theRect, oldRect;
    NWGraphics *theImage;
    BOOL waiting = YES;
    int direction = UP;
    CGFloat gridSize = [score currentImageSize] / 8;
    float x1,y1,x2,y2;
//    [self lockFocus];
    startPoint = [theEvent locationInWindow];
    if ([theEvent modifierFlags] & NSEventModifierFlagShift) direction = DOWN;
    startPoint = [self convertPoint:startPoint fromView:nil];
    if ([score checkVABox:startPoint] == NO) {
        [self drawRulerPos:startPoint];
        [self adjustToGrid:&startPoint.y :gridSize];
        x1 = x2 = startPoint.x;
        y1 = y2 = startPoint.y;
        theImage = [[score chooser] createTuplet:x1 :y1 :x2 :y2 :direction];
        /// INSERTED FOR INPUT
        activeImage = theImage;	// set as activeImage
        oldRect = [score clearEditList];
	if (!NSIsEmptyRect(oldRect))
            [self setNeedsDisplayInRect:NSUnionRect(oldRect, [theImage getExtendedEraseRect])];
        else
            [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];             
        [[[score controller] editList] addObject:theImage];
        [theImage setIsSelected:YES];
        /// INSERTED FOR INPUT
        while (waiting) {
            nextEvent = [[self window] nextEventMatchingMask:theMask];
            nextPos = [nextEvent locationInWindow];
            nextPos = [self convertPoint:nextPos fromView:nil];
            [self adjustToGrid:&nextPos.y :gridSize];
            [self drawRulerPos:nextPos];
            [self checkScroll:nextPos];
            theRect = [theImage getExtendedEraseRect];
            if (x1 > nextPos.x) {
                x2 = x1; x1 = nextPos.x;
            }
            else x2 = nextPos.x;
            y2 = nextPos.y;
            [theImage adjustToNewPoint2:NSMakePoint(x2,y2)];
            [theImage calcValuesInMove];
            [self setNeedsDisplayInRect:NSUnionRect(theRect, [theImage getExtendedEraseRect])];
            waiting = ([nextEvent type] != NSEventTypeLeftMouseUp);
        }
        [self mouseUp:theEvent];
        activeImage = nil;
        [self updateRulers:NSZeroPoint];
        [score setEditMode:NULL_MODE];
    }
//    [self unlockFocus];
}
/*******************************/
/*******************************/
- (void)drawCurveProc:(NSEvent *)theEvent :(int)theMask
{
    NSEvent *nextEvent;
    NSPoint nextPos;
    NWSlur *theImage;
    NSRect oldRect;
    BOOL waiting = YES;
    BOOL shiftKey = ([theEvent modifierFlags] & NSEventModifierFlagShift ? YES : NO);
    float x1,y1,x2,y2,x3,y3;
    [[self window] setAcceptsMouseMovedEvents:YES];
//    [self lockFocus];
    startPoint = [theEvent locationInWindow];
    startPoint = [self convertPoint:startPoint fromView:nil];
    theMask = theMask | NSEventMaskMouseMoved;
    if ([score checkVABox:startPoint] == NO) {
        [self drawRulerPos:startPoint];
        x1 = startPoint.x;
        y1 = startPoint.y;
        x3 = x2 = x1 + 1.0;// to ensure it draws.
        y3 = y2 = y1;
        theImage = [[score chooser] createCurve:x1 :y1 :x2 :y2 :x3 :y3 :shiftKey];
		[theImage setDrawing:YES];
        activeImage = theImage;	// set as activeImage
        oldRect = [score clearEditList];
		if (!NSIsEmptyRect(oldRect))
            [self setNeedsDisplayInRect:NSUnionRect(oldRect, [theImage getExtendedEraseRect])];
        else
            [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];
        [[[score controller] editList] addObject:theImage];
        [theImage setIsSelected:YES];
        while (waiting) {
            nextEvent = [[self window] nextEventMatchingMask:theMask];
            nextPos = [nextEvent locationInWindow];
            nextPos = [self convertPoint:nextPos fromView:nil];
            [self drawRulerPos:nextPos];
            [self checkScroll:nextPos];
            x3 = x2 = nextPos.x;
            y3 = y2 = nextPos.y;
            if (x1 == x2) {
                x2 += 1.0; x3 += 1.0;
            }
            [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];
            [theImage adjustToNewPoint2:NSMakePoint(x2,y2)];
            [theImage adjustToNewPoint3:NSMakePoint(x3,y3)];
            [theImage calcValuesInMove];
            [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];
            waiting = ([nextEvent type] != NSEventTypeLeftMouseUp);
        }
        waiting = YES;
        while (waiting) {
            nextEvent = [[self window] nextEventMatchingMask:theMask];
            nextPos = [nextEvent locationInWindow];
            nextPos = [self convertPoint:nextPos fromView:nil];
            [self checkScroll:nextPos];
            [self drawRulerPos:nextPos];
            x3 = nextPos.x;
            y3 = nextPos.y;
            if (x1 == x3) x3 += 1.0;
            [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];
            [theImage adjustToNewPoint3:NSMakePoint(x3,y3)];
            [theImage calcValuesInMove];
            [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];
            waiting = ([nextEvent type] != NSEventTypeLeftMouseDown);
        }
        [self mouseUp:theEvent];
		[theImage calcExtraPointsOnNew];
		[theImage setDrawing:NO];
        activeImage = nil;
        [self updateRulers:NSZeroPoint];
        [score setEditMode:NULL_MODE];
    }
//    [self unlockFocus];
    [[self window] setAcceptsMouseMovedEvents:NO];
}
/*******************************/
/*******************************/
/*******************************/
- (void)moveSelectedImages:(NSPoint)mPos :(NSEvent *)theEvent :(int)theMask
{
    NSMutableArray *eList = [[score controller] editList];
    NSEnumerator *enumerator = [eList objectEnumerator];
    id image;
	int lastPage;
    NSRect *lastRect;
    NSPoint currentPos,offPos,lastPos;
    BOOL waiting = YES;
    [[score controller] setActivity:DRAGGING];
    if ([eList count]) {
        [[score editor] cleanEditList];
        [[score undoer] setUndoType:MOVE_IMAGE];
        [[score undoer] setNAScore:score];
        [[score undoer] copyEditList:eList];   // CHECK THIS - DO WE NEED TO COPY THIS NOW???
         if (numRects) {
            lastRect = &(rectList[numRects-1]);
			lastPage = pageList[numRects-1];
            [self undrawEditRect];
            if (NSPointInRect(mPos, *lastRect) && lastPage == pageNumber) {
                lastPos = mPos;
                while ((image = [enumerator nextObject])) {
                    if (!isATextImage([image routineCode])) [image drawImage];
                    if ([theEvent modifierFlags] & NSEventModifierFlagOption)
                        [image selectAllCP];
                    if (isANoteOrRest([image routineCode])) [image saveXPos];
                }
//				[self drawRulerPos:currentPos];
                while (waiting) {
                    theEvent = [[self window] nextEventMatchingMask:theMask];
                    currentPos = [theEvent locationInWindow];
                    currentPos = [self convertPoint:currentPos fromView:nil];
					[self drawRulerPos:currentPos];
					[self adjustToImageGridY:[eList objectAtIndex:0]:&currentPos];
					if (isANoteWriterNoteOrRest([[eList objectAtIndex:0] routineCode])) [self adjustToImageGridX:[eList objectAtIndex:0] :&currentPos];
					if (isANoteWriterBeam([[eList objectAtIndex:0] routineCode])) [self adjustToImageGridX:[eList objectAtIndex:0] :&currentPos];
					if (isANoteOrRestOrCypher([[eList objectAtIndex:0] routineCode]) &&  // KAH ALTERED
                        !([theEvent modifierFlags] & NSEventModifierFlagControl)) currentPos.x= lastPos.x;
                    if (currentPos.x != lastPos.x || currentPos.y != lastPos.y) {
						[self checkScroll:currentPos];
						enumerator = [eList objectEnumerator];
                        while ((image = [enumerator nextObject])) {
                            offPos.x = (currentPos.x - lastPos.x);
                            offPos.y = (currentPos.y - lastPos.y);
                            [self moveSelectedImage:image :offPos];
                        }
 //                       [self mouseUp:theEvent];
                        lastPos = currentPos;
                    }
                    waiting = ([theEvent type] != NSEventTypeLeftMouseUp);
                }
                [self mouseUp:theEvent];
				[self updateRulers:NSZeroPoint];
				[[score controller] setActivity:NULL_ACTIVITY];
                [[score editor] adjustMovedImages:eList];
                [score setEditMode:JUST_MOVED];
            }
            else [score setEditMode:OUTSIDE_RECT];
        }
        else [score setEditMode:OUTSIDE_RECT];
    }
    else [score setEditMode:OUTSIDE_RECT];
    [[score controller] setActivity:NULL_ACTIVITY];
}
/*******************************/
- (void)graySelectedNotes
{
    [self grayNotes];
}
/*******************************/
- (void)showSelectedNotes
{
	NSRect rect;
	NSMutableArray *eList = [[score controller] editList];
    NSEnumerator *enum1 = [eList objectEnumerator];
	int fMeasure = [[[score pageList] objectAtIndex:pageNumber] firstMeasure];
	int lMeasure = [[[score pageList] objectAtIndex:pageNumber] lastMeasure];
    id image;
	if ([eList count]) {
		
		image = [enum1 nextObject];
		[image setIsSelected:YES];
		rect = [image getEraseRect];
		while ((image = [enum1 nextObject])) {
			[image setIsSelected:YES];
			if ([image measureNum] >= fMeasure && [image measureNum] <= lMeasure)
				rect = NSUnionRect(rect, [image getEraseRect]);
		}
		rectList[0] = NSInsetRect(rect, 2.0, 2.0);
		numRects = 1;
		pageList[0] = pageNumber;
		[score setEditMode:MADE_RECT];

		[self setNeedsDisplayInRect:rect];
	}
}
/*******************************/
- (void)unShowSelectedNotes
{
	NSRect rect;
	NSMutableArray *eList = [[score controller] editList];
    NSEnumerator *enum1 = [eList objectEnumerator];
    id image;
	[self removeEditRect];
	if ([eList count]) {
		image = [enum1 nextObject];
		[image setIsSelected:NO];
		rect = [image getEraseRect];
		while ((image = [enum1 nextObject])) {
			[image setIsSelected:NO];
			rect = NSUnionRect(rect, [image getEraseRect]);
		}
		[self setNeedsDisplayInRect:rect];
	}
}	
/*******************************/
- (void)grayNotes
{
    register int i;
//    NSEnumerator *enum1 = [[[score controller] editList] objectEnumerator];
//    id image;
    NSRect allRects;
    for (id image in [[score controller] editList]) {
//    while ((image = [enum1 nextObject])) {
        [image setIsSelected:YES];
    }
    allRects = rectList[0];
    for (i = 1; i < numRects; i++) {
        if (pageList[i] == pageNumber) allRects = NSUnionRect(allRects, rectList[i]);
    }
    [self setNeedsDisplayInRect:allRects];
}
/*******************************/
- (void)ungrayNotes
{
//    register int i;
//    NSEnumerator *enum1 = [[[score controller] editList] objectEnumerator];
//    id image;
    for (id image in [[score controller] editList]) {
//    while ((image = [enum1 nextObject])) {
        [image setIsSelected:NO];
    }
}
/*******************************/
- (void)regrayNotes
{
//    register int i;
//    NSEnumerator *enum1 = [[[score controller] editList] objectEnumerator];
//    id image;
//    NSRect allRects;
    for (id image in [[score controller] editList]) {
//    while ((image = [enum1 nextObject])) {
        [image setIsSelected:YES];
    }
}
/*******************************/
- (void)undrawEditRect
{
    register int i;
    NSRect allRects;
	if ([score multiPageDisplay]) [[score documentView] undrawEditRect:numRects :&pageList[0] :&rectList[0]];
	else {
		allRects = rectList[0];
		for (i = 1; i < numRects; i++) {
			if (pageList[i] == pageNumber) allRects = NSUnionRect(allRects, rectList[i]);
		}
		[self setNeedsDisplayInRect:allRects];
	}
	numRects = 0;

}
/*******************************/
- (void)removeEditRectAndReset
{
    [self undrawEditRect];
    rectList[numRects] = NSMakeRect(0.0, 0.0, 0.0, 0.0);
    if ([score editMode] == SECOND_CLICK) [self clearScoreArrows];
    if ([score editMode] != FIRST_CLICK) [score setEditMode:NULL_MODE];
}
/*******************************/
- (void)removeEditRect
{
    [self undrawEditRect];
    rectList[numRects] = NSMakeRect(0.0, 0.0, 0.0, 0.0);
    if ([score editMode] == SECOND_CLICK) [self clearScoreArrows];
    if ([score editMode] != FIRST_CLICK) [score setEditMode:NULL_MODE];
    [score hideEditMenu];
    
}
/*******************************/
- (NSRect)calcEditRects
{
    register int i;
    NSRect allRects = rectList[0];
    for (i = 1; i < numRects; i++) {
        if (pageList[i] == pageNumber) allRects = NSUnionRect(allRects, rectList[i]);
    }
    numRects = 0;
    rectList[numRects] = NSMakeRect(0.0, 0.0, 0.0, 0.0);
    if ([score editMode] == SECOND_CLICK) [self clearScoreArrows];
    if ([score editMode] != FIRST_CLICK) [score setEditMode:NULL_MODE];
    return allRects;
}
/*******************************/
- (void)createEditRect:(int)checkMask
{
    NSEvent *nextEvent;
    BOOL waiting = YES;
    [score setEditMode:DRAWING_RECT];
    pageList[numRects] = pageNumber;
    while (waiting) {
        nextEvent = [[self window] nextEventMatchingMask:checkMask];
        [self drawEditRect:nextEvent];
        waiting = ([nextEvent type] != NSEventTypeLeftMouseUp);
    }
    numRects++;
    [score setEditMode:MADE_RECT];
}
/*******************************/
- (void)drawEditRect:(NSEvent *)nextEvent
{
    NSPoint nextPos;
    float x1,y1,x2,y2;
    NSRect oldRect = rectList[numRects];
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
    rectList[numRects] = NSMakeRect(x1, y1, x2-x1, y2-y1);
	[self drawRulerPos:nextPos];
    [self checkScroll:nextPos];
    [self setNeedsDisplayInRect:NSUnionRect(oldRect, rectList[numRects])];
}
/*******************************/
- (void)drawAllEditRects
{
    register int i;
	NSColor *frameColor = [[score controller] selectionColour];
	if ([score multiPageDisplay]) [[score documentView] drawAllEditRects:numRects :&pageList[0] :&rectList[0] last:NO];
	else {
		for (i = 0; i < numRects; i++)  {
			if (pageList[i] == pageNumber) {
			 	[selColor set];
				NSRectFillUsingOperation(rectList[i], NSCompositingOperationPlusDarker);
				[frameColor set];
				NSFrameRectWithWidth(rectList[i] , 1.0);
			}
		}
	}
}
/*******************************/
// called by redraw in case we are in the middle of drawing a rectangle
- (void)displayAllEditRects
{
    register int i;
    NSColor *frameColor = [[score controller] selectionColour];
	if ([score multiPageDisplay]) [[score documentView] drawAllEditRects:numRects :&pageList[0] :&rectList[0] last:YES];
	else {
		for (i = 0; i <= numRects; i++)  {
			if (pageList[i] == pageNumber) {
			 	[selColor set];
				NSRectFillUsingOperation(rectList[i], NSCompositingOperationPlusDarker);
				[frameColor set];
				NSFrameRectWithWidth(rectList[i] , 1.0);
			}
		}
	}
//	NSFrameRectWithWidth(rectList[numRects] , 1.0); // was < numRect...
}
/*******************************/
- (void)reselect
{
    register int i;
    NSColor *frameColor = [[score controller] selectionColour];
	if ([score multiPageDisplay]) [[score documentView] drawAllEditRects:numRects :&pageList[0] :&rectList[0] last:NO];
	else {
		for (i = 0; i < numRects; i++) {
			if (pageList[i] == pageNumber) {
				[selColor set];
				NSRectFillUsingOperation(rectList[i], NSCompositingOperationPlusDarker);
				[frameColor set];
				NSFrameRectWithWidth(rectList[i] , 1.0);
			}
		}
	}
    [self graySelectedNotes];
}
/*******************************/
- (void)selectEntirePage
{
    numRects = 0;
//    [self lockFocus];
    rectList[numRects] = NSMakeRect([self bounds].origin.x, [self bounds].origin.y, [self bounds].size.width, [self bounds].size.height);
    pageList[numRects] = pageNumber;
    numRects++;
    [score findImageFromRect:(rectList[numRects-1])];
    [self graySelectedNotes];
    [score setEditMode:MADE_RECT];
//    [self unlockFocus];
}

/*******************************/
/*
sets the measure that the point is in and returns the staff
 */
/*******************************/
- (NWStaff *)getPosition:(int *)theMeasure from:(NSPoint)thePoint
{
    NWStaff *theStaff;
    *theMeasure = [score findMeasureFromCoords:thePoint.x:thePoint.y];
    theStaff = [score closestStaff:thePoint.y];
    return theStaff;
}
/*******************************/
/*
this is called on the second mouse down. It finds the end measure and
	staff, and calls another routine to draw the arrows at the beginning
	and the end, across selected staves
 */
/*******************************/
- (void)createScoreArrow:(NSEvent *)theEvent :(int)checkMask
{
    BOOL waiting = YES;
    [self drawScoreArrow:theEvent];
    while (waiting) {
        theEvent = [[self window] nextEventMatchingMask:checkMask];
        [self drawScoreArrow:theEvent];
        waiting = ([theEvent type] != NSEventTypeLeftMouseUp);
    }
}
/*******************************/
- (void)drawScoreArrow:(NSEvent *)nextEvent
{
    NSPoint nextPos = [nextEvent locationInWindow];
    nextPos = [self convertPoint:nextPos fromView:nil];
    endStaff = [self getPosition:&endMNum from:nextPos];
    endStaffNum = [endStaff gStaffNum];
    endX = nextPos.x;
    [self checkScroll:nextPos];
//	if ([score multiPageDisplay) [[score documentView] setNeedsDisplay:YES]
    [self setNeedsDisplay:YES];	
}
/*******************************/
- (void)drawStartScoreArrow
{
    float x1,y1,y2;
    System *cSystem, *bSystem;
	Page *cPage, *bPage;
    NWStaff *sStaff;
    int firstM, lastM; 
	if ([score multiPageDisplay]) {
		firstM = [[[score pageList] objectAtIndex:pageNumber] firstMeasure]; // on this page
		cPage = [score findPageOfMeasure:startMNum];
		bPage = [score findPageOfMeasure:firstM];
		if (cPage == bPage) {
			cSystem = [score findSystemFromMeasure:startMNum];
			bSystem = [score findSystemFromMeasure:firstM];
			x1 = startX;
			sStaff = [cSystem closestGStaffBelow:startStaffNum];
			if (sStaff) {
				y2 = [sStaff top] + OUTSIDE_STAFF;
				y1 = [sStaff y1] - OUTSIDE_STAFF;
				[nathanColor set];
                [DRAWER PSStartArrow:x1 :y2 :y1];
			}
		}
	}
	else {
		firstM = [[score page] firstMeasure];
		lastM = [[score page] lastMeasure];
		if (startMNum > lastM) return;
		if (startMNum < firstM) {
			cSystem = [[score page] systemFromMeasure:firstM];
			x1 = [[[cSystem staffList] objectAtIndex:0] x1] - OUTSIDE_STAFF;
		}
		else {
			cSystem = [[score page] systemFromMeasure:startMNum];
			x1 = startX;
		}
		sStaff = [cSystem closestGStaffBelow:startStaffNum];
		if (sStaff) {
			y2 = [sStaff top] + OUTSIDE_STAFF;
			y1 = [sStaff y1] - OUTSIDE_STAFF;
			[nathanColor set];
            [DRAWER PSStartArrow:x1 :y2 :y1];
		}
	}
}
/*******************************/
- (void)drawAllScoreArrows
{
    float x1,y1,x2,y2;
    System *cSystem, *lastSystem;
    NWStaff *sStaff,*eStaff;
	Page *cPage, *sPage, *ePage;
	int cPageNum, sPageNum, ePageNum;
    float startPos;
    float endPos;
	int firstM, lastM;
	if ([score multiPageDisplay]) {
		firstM = [[[score pageList] objectAtIndex:pageNumber] firstMeasure]; // on this page
		sPage = [score findPageOfMeasure:startMNum];
		cPage = [score findPageOfMeasure:firstM];
		ePage = [score findPageOfMeasure:endMNum];
		cPageNum = [cPage pageNumber];
		sPageNum = [sPage pageNumber];
		ePageNum = [ePage pageNumber];
		if (cPage == sPage) {
			cSystem = [score findSystemFromMeasure:startMNum];
			x1 = startX;
			sStaff = [cSystem closestGStaffBelow:startStaffNum];
			eStaff = [cSystem closestGStaffAbove:endStaffNum];
			if (sStaff && eStaff) {
				y2 = [sStaff top] + OUTSIDE_STAFF;
				y1 = [eStaff y1] - OUTSIDE_STAFF;
				[nathanColor set];
                [DRAWER PSStartArrow:x1 :y2 : y1];
			}
		}
		if (cPage == ePage) {
			cSystem = [score findSystemFromMeasure:endMNum];
			sStaff = [cSystem closestGStaffBelow:startStaffNum];
			eStaff = [cSystem closestGStaffAbove:endStaffNum];
			if (eStaff) {
				endPos = endX;
				y2 = [sStaff top] + OUTSIDE_STAFF;
				x2 = endPos;
				y1 = [eStaff y1] - OUTSIDE_STAFF;
				[nathanColor set];
                [DRAWER PSEndArrow:x2 : y2 : y1];
			}
		}
		if (cPageNum > sPageNum && cPageNum <= ePageNum) {
			cSystem = [score findSystemFromMeasure:firstM];
			startPos = [[[cSystem staffList] objectAtIndex:0] x1] - OUTSIDE_STAFF;
			sStaff = [cSystem closestGStaffBelow:startStaffNum];
			eStaff = [cSystem closestGStaffAbove:endStaffNum];
			if (sStaff && eStaff) {
				x1 = startPos;
				y2 = [sStaff top] + OUTSIDE_STAFF;
				y1 = [eStaff y1] - OUTSIDE_STAFF;
				[nathanColor set];
                [DRAWER PSContinueArrow:x1 :y2 :y1];
			}
		}
		if (cPageNum < ePageNum && cPageNum >= sPageNum ) {
			lastM = [[[score pageList] objectAtIndex:pageNumber] lastMeasure];
			lastSystem = [score findSystemFromMeasure:lastM];
			endPos = [[[lastSystem staffList] objectAtIndex:0] x2] + OUTSIDE_STAFF;
			sStaff = [lastSystem closestGStaffBelow:startStaffNum];
			eStaff = [lastSystem closestGStaffAbove:endStaffNum];
			if (eStaff && sStaff) {
				y2 = [sStaff top] + OUTSIDE_STAFF;
				x2 = endPos;
				y1 = [eStaff y1] - OUTSIDE_STAFF;
				[nathanColor set];
                [DRAWER PSContinueArrow:x2 :y2 :y1];
			}
		}
	}
	else {	
		firstM = [[score page] firstMeasure];
		lastM = [[score page] lastMeasure];
		if (startMNum > lastM || endMNum < firstM) return;
		if (startMNum < firstM) {
			cSystem = [[score page] systemFromMeasure:firstM];
			startPos = [[[cSystem staffList] objectAtIndex:0] x1] - OUTSIDE_STAFF;
		}
		else {
			cSystem = [[score page] systemFromMeasure:startMNum];
			startPos = startX;
		}
		if (endMNum > lastM) {
			lastSystem = [[score page] systemFromMeasure:lastM];
			endPos = [[[lastSystem staffList] objectAtIndex:0] x2] + OUTSIDE_STAFF;
		}
		else {
			lastSystem = [[score page] systemFromMeasure:endMNum];
			endPos = endX;
		}
		[nathanColor set];
		x1 = startPos;
		sStaff = [cSystem closestGStaffBelow:startStaffNum];
		if (sStaff) {
			y2 = [sStaff top] + OUTSIDE_STAFF;
			x2 = endPos;
			if (cSystem == lastSystem) {
				eStaff = [lastSystem closestGStaffAbove:endStaffNum];
				if (eStaff) {
					y1 = [eStaff y1] - OUTSIDE_STAFF;
                    [DRAWER PSStartArrow:x1 :y2 :y1];
                     [DRAWER PSEndArrow:x2 :y2 :y1];
				}
			}
			else {
				eStaff = [cSystem closestGStaffAbove:endStaffNum];
				if (eStaff) {
					y1 = [eStaff y1] - OUTSIDE_STAFF;
                    [DRAWER PSStartArrow:x1 :y2 :y1];
                    sStaff = [lastSystem closestGStaffBelow:startStaffNum];
					if (sStaff) {
						y2 = [sStaff top] + OUTSIDE_STAFF;
						eStaff = [lastSystem closestGStaffAbove:endStaffNum];
						if (eStaff) {
							y1 = [eStaff y1] - OUTSIDE_STAFF;
                            [DRAWER PSEndArrow:x2 :y2 :y1];
						}
					}
				}
			}
		}
	}
}
/*******************************/
- (void)clearScoreArrows
{
    float x1,y1,x2,y2;
    System *cSystem, *lastSystem;
    NWStaff *sStaff,*eStaff;
    float startPos;
    float endPos;
    NSRect startRect, endRect;
    int firstM = [[score page] firstMeasure];
    int lastM = [[score page] lastMeasure];
	if ([score multiPageDisplay]) [[score documentView] setNeedsDisplay:YES];
    if (startMNum > lastM || endMNum < firstM) return;
    if (startMNum < firstM) {
        cSystem = [[score page] systemFromMeasure:firstM];
        startPos = [[[cSystem staffList] objectAtIndex:0] x1] - OUTSIDE_STAFF;
    }
    else {
        cSystem = [[score page] systemFromMeasure:startMNum];
        startPos = startX;
    }
    if (endMNum > lastM) {
        lastSystem = [[score page] systemFromMeasure:lastM];
        endPos = [[[lastSystem staffList] objectAtIndex:0] x2] + OUTSIDE_STAFF;
    }
    else {
        lastSystem = [[score page] systemFromMeasure:endMNum];
        endPos = endX;
    }
    x1 = startPos;
    sStaff = [cSystem closestGStaffBelow:startStaffNum];
    if (sStaff) {
        y2 = [sStaff top] + OUTSIDE_STAFF;
        x2 = endPos;
        if (cSystem == lastSystem) {
            eStaff = [lastSystem closestGStaffAbove:endStaffNum];
            if (eStaff) {
                y1 = [eStaff y1] - OUTSIDE_STAFF;
                startRect = NSMakeRect(x1 - 5.0, y1 - 10.0, 20.0, y2 - y1 + 20.0);
                endRect = NSMakeRect(x2 - 15.0, y1 - 10.0, 20.0, y2 - y1 + 20.0);
                [self setNeedsDisplayInRect:startRect];
                [self setNeedsDisplayInRect:endRect];
            }
        }
        else {
            eStaff = [cSystem closestGStaffAbove:endStaffNum];
            if (eStaff) {
                y1 = [eStaff y1] - OUTSIDE_STAFF;
                startRect = NSMakeRect(x1 - 5.0, y1 - 10.0, 20.0, y2 - y1 + 20.0);
                [self setNeedsDisplayInRect:startRect];
                sStaff = [lastSystem closestGStaffBelow:startStaffNum];
                if (sStaff) {
                    y2 = [sStaff top] + OUTSIDE_STAFF;
                    eStaff = [lastSystem closestGStaffAbove:endStaffNum];
                    if (eStaff) {
                        y1 = [eStaff y1] - OUTSIDE_STAFF;
                        endRect = NSMakeRect(x2 - 15.0, y1 - 10.0, 20.0, y2 - y1 + 20.0);
                        [self setNeedsDisplayInRect:endRect];
                    }
                }
            }
        }
    }
}
/*******************************/
- (void)removeInstance // this should unselect all selected notes and undraw the editRects
{
	fprintf(stderr, "deprecated function removeInstance\n");
//    NSRect eRect = [self calcEditRects];
//    NSRect uRect = [score clearEditList];
//	if (!NSIsEmptyRect(uRect))
//		[self setNeedsDisplayInRect:NSUnionRect(eRect, uRect)];
//	else [self setNeedsDisplayInRect:eRect];
}
/*******************************/
- (void)moveSelectedImage:(id)theImage :(NSPoint)offPos
{
    NSPoint newPos;
    NSRect oldRect = [theImage getExtendedEraseRect];
    if ([theImage gotFirstCP]) {
        newPos.x = [theImage x1] + offPos.x;
        newPos.y = [theImage y1] + offPos.y;
        [self adjustToImageGridY:theImage :&newPos];
		if (isANoteWriterNoteOrRest([theImage routineCode])) [self adjustToImageGridX:theImage :&newPos];
		if (isANoteWriterBeam([theImage routineCode])) [self adjustToImageGridX:theImage :&newPos];
        [theImage restrainMove:&newPos];
        [theImage howardAdjustToNewPoint:newPos];
        [theImage calcOffsets];
    }
    if ([theImage gotSecondCP]) {
        newPos.x = [theImage x2] + offPos.x;
        newPos.y = [theImage y2] + offPos.y;
        [theImage adjustToNewPoint2:newPos];
    }
    if ([theImage gotThirdCP]) {
        newPos.x = [theImage x3] + offPos.x;
        newPos.y = [theImage y3] + offPos.y;
        [theImage adjustToNewPoint3:newPos];
    }
    if ([theImage gotOtherCP]) {
        newPos.x = [theImage extraX] + offPos.x;
        newPos.y = [theImage extraY] + offPos.y;
        [theImage adjustToNewPointExtra:newPos];
    }
    if ([theImage gotFourthCP]) {
        if ([theImage routineCode] == DOUBLESLUR) {
            newPos.x = [theImage eX1] + offPos.x;
            newPos.y = [theImage eY1] + offPos.y;
            [theImage adjustToNewPointE1:newPos];
        }
        else {
            newPos.x = [theImage x4] + offPos.x;
            newPos.y = [theImage y4] + offPos.y;
            [theImage adjustToNewPoint4:newPos];
        }
    }
    if ([theImage gotFifthCP]) {
        if ([theImage routineCode] == DOUBLESLUR) {
            newPos.x = [theImage eX2] + offPos.x;
            newPos.y = [theImage eY2] + offPos.y;
            [theImage adjustToNewPointE2:newPos];
        }
        else {
            newPos.x = [theImage x5] + offPos.x;
            newPos.y = [theImage y5] + offPos.y;
            [theImage adjustToNewPoint5:newPos];
        }
    }
	if ([theImage selectedCP] >= SELECT_EXTRA && ([theImage routineCode] == FREEGRAPHIC || [theImage routineCode] == EXTENDED_PEDAL)) {
		int i;
		for (i = 6; i <= [theImage numCP]; ++i) {
            if ([theImage selectedCP] & ((UInt64)(1) << (i - 1) )) {
            	[theImage adjustToNewPointExtra:i by:offPos];
			}
        }
    }
    if ([score multiPageDisplay]) {
		[self redrawMultiplePages:theImage :oldRect];
	}
	else [self setNeedsDisplayInRect:NSUnionRect(oldRect, [theImage getExtendedEraseRect])];
}
/*******************************/
- (void)moveOneImage:(id)theImage :(NSPoint)newPos	// doesn't appear to be referenced.... KAH
{
	fprintf(stderr, "deprecated function moveOneImage\n");
}
/*******************************/
#define CURSOR_WIDTH 4.0
/*******************************/
static BOOL isUpdating = NO;

/*******************************/
- (void)drawPlaybackCursor
{
	CGContextRef context = (CGContextRef)[[NSGraphicsContext currentContext] CGContext];
	CGContextSaveGState (context);
	CGContextSetShouldAntialias(context, 0);
	CGContextSetRGBFillColor (context, 0.0, 0.0, 1.0, 1.0);
	CGContextFillRect (context, *(CGRect *)&cursorRect);
	CGContextSetShouldAntialias(context, 1);
	CGContextRestoreGState(context);
}

/*******************************/
- (void)drawFlashOnly:(NSRect)where :(float)tempo :(float)bMult
{
    where.size.width = CURSOR_WIDTH;
    NSRect oldRect = cursorRect;
    if (cursorRect.origin.x == LAST_RECT_ORIGIN) [self setNeedsDisplayInRect:where];
    else [self setNeedsDisplayInRect:NSUnionRect(oldRect, where)];
    cursorRect = where;
    
//    [self setPlayBackCursor:where :tempo :bMult];
}

/*******************************/
- (void)drawLastLocation
{
}
/*******************************/
- (void)resetCursorRect
{
    [self setPlayBackCursor:offScreenRect :120.0 :1.0];
	cursorRect = NSMakeRect(LAST_RECT_ORIGIN, LAST_RECT_ORIGIN, LAST_RECT_SIZE, LAST_RECT_SIZE);
}
/*******************************/
NSRect updateRect;	// for now this is a global...
int drawingPage;	// for now this is a global...
int drawCounter = 0;  // this is a global counter...
/*******************************/
static int saveFlashType = FLASH_BEAT;
- (void)setFlashType:(int)sType { saveFlashType = sType; }



/*******************************/
void transPlaybackCursor (CGContextRef c, NSRect cRect)
{
   	CGLayerRef layer = CGLayerCreateWithContext(c,  CGSizeMake(cRect.size.width, cRect.size.height), NULL);
	CGContextRef layerContext = CGLayerGetContext (layer);
    CGContextSetRGBFillColor (layerContext, 0, 1, 0, 1);
    CGContextFillRect(layerContext, CGRectMake(0.0, 0.0, cRect.size.width, cRect.size.height));
    CGContextSetRGBFillColor (layerContext, 0, 0, 1, 1);
    CGContextFillRect(layerContext, CGRectMake(2.0, 0.0, 2.0, cRect.size.height));
	CGContextClipToRect(layerContext, CGRectMake(0.0, 0.0, cRect.size.width, cRect.size.height));
	CGContextBeginTransparencyLayer(c, NULL);
	CGContextTranslateCTM (c, cRect.origin.x, cRect.origin.y);
	CGContextDrawLayerAtPoint (c, CGPointZero, layer);
	CGContextEndTransparencyLayer(c);
	CGLayerRelease(layer);
}
/*******************************/
void newPlaybackCursor (CGContextRef c, NSRect cRect)
{
    
   	CGLayerRef layer = CGLayerCreateWithContext(c,  CGSizeMake(cRect.size.width, cRect.size.height), NULL);
	CGContextRef layerContext = CGLayerGetContext (layer);
    CGContextSetRGBFillColor (layerContext, 0, 0, 1.0, 0.75);
    CGContextFillRect(layerContext, CGRectMake(0.0, 0.0, cRect.size.width, cRect.size.height));
	CGContextSaveGState(c);
	CGContextTranslateCTM (c, cRect.origin.x, cRect.origin.y);
	CGContextDrawLayerAtPoint (c, CGPointZero, layer);
	CGContextRestoreGState(c);
	CGLayerRelease(layer);
}



/*******************************/

- (void)drawRect:(NSRect)rects
{
    Page *page;
    int eMode = [score editMode];
    updateRect = rects;
//    updateRect = [self visibleRect]; 
// JUST TRY THIS TEMPORARILY..
 	drawingPage = pageNumber;
	drawCounter++;
	if (inPrint) {
		updateRect = [self bounds];
	}
    else if ([score redrawEverything]) {
       updateRect = [self visibleRect];
    }
    if ([NSGraphicsContext currentContextDrawingToScreen]) { 
		isUpdating = YES;
		page = [[score pageList] objectAtIndex:pageNumber];
		[page drawBackgroundNumber:pageNumber in:[self bounds]];
        if ([score momentaryFlashMeasure] != NO_FLASH_MEASURE) [score showFlashMeasure:pageNumber];
		[page drawBackGroundGraphics];
        [page drawSystemStructure];
		[page drawSpine];
		[page drawPageButtons];
		[[NSColor blackColor] set];
		[score drawHeaderTextInView:self];
		[[NSColor blackColor] set];
		[page drawPageNumber];
		[page drawSystemDividers];
		[page drawImages];
		[score drawTitleText:pageNumber];
		[score checkBPFsCrossingPage:pageNumber];
		[score checkFWDsCrossingPage:pageNumber];
		[score checkDurationBarsCrossingPage:pageNumber];
        [score checkSplitGraphicsCrossingPage:pageNumber];
		[page drawScoreDurations];
		if (activeImage) {
			[[[score controller] selectionColour] set];
			[activeImage drawImage];
		}
		if (eMode == DRAWING_RECT) [self displayAllEditRects];
		else if (eMode == MADE_RECT) [self drawAllEditRects];
		if ([score multiPageDisplay]) {
			if ([score cPageView] == self) [score drawVABar];
		}
        else {
          [score drawVABar];
        }
		if (eMode == FIRST_CLICK)
			[self drawStartScoreArrow];
		if (eMode == SECOND_CLICK)
			[self drawAllScoreArrows];
		if (eMode == QUICKSCRAWL_MODE) {
			[nathanColor set];
			[quickScrawlPath stroke];
		}
		[score drawPageOutline:self];
		[self drawGuides];
		[[score tempView] updateRect:rects fromPageView:self];
//		if (saveFlashType == FLASH_SUBBEAT) [self drawLastLocation];
		isUpdating = NO;
        [score doOMUpdate];
        
        if (!inPrint) {
            if ([[[score controller] player] scorePlaying]) {
                if (saveFlashType == FLASH_SUBBEAT) {
                    [score drawFlashOnPage:pageNumber];
                    [[NSColor blackColor] set];

                }
                else {
                    [score drawFlashOnPage:pageNumber];
                    [[NSColor blackColor] set];
                }
            }
            else [score checkScoreDurations];  // in case they need to be updated...
        }

	}
	else {
/*		drawingPage = printingPage;
		[self ungrayNotes];	
		[[NSColor whiteColor] set];
		NSRectFill([self bounds]);
		[[NSColor blackColor] set];
		page = [[score pageList] objectAtIndex:printingPage];
		[page drawBackGroundGraphics];
		[page drawSystemStructure];
		[page drawPageNumber];
		[page drawSystemDividers];
		[page drawSymbolText:self];
		[page drawImages];
		[score checkBPFsCrossingPage:printingPage];
		[score checkFWDsCrossingPage:printingPage];
		[score checkDurationBarsCrossingPage:printingPage];
        [score checkSplitGraphicsCrossingPage:printingPage];
		if (NSAppKitVersionNumber >= NSAppKitVersionNumber10_7) [score printTextOnPage:printingPage :(PrintCanvas *)self];  // KAH ADDED THIS...
		else if (printingPage != pageNumber) [score printTextOnPage:printingPage :(PrintCanvas *)self];
		else [score printHeaderTextOnly:self];		
		[self regrayNotes];
 */
	}

}
/*******************************/
/*******************************/
- (void)setPrintingPage
{
	printingPage = pageNumber;
}
/*******************************/
- (NSData *)dataWithPDFInsideRect:(NSRect)rect
{
    NSData *data = nil;
    printingPage = pageNumber;
//    scaleDown = 1.0;
    data = [super dataWithPDFInsideRect:rect];
    return data;
}
/*******************************/
- (void)writePDFInsideRect:(NSRect)aRect toPasteboard:(NSPasteboard *)pboard
{
    printingPage = pageNumber;
    scaleDown = 1.0;
   [super writePDFInsideRect:aRect toPasteboard:pboard]; 
}
/*******************************/
- (NSData *)dataWithEPSInsideRect:(NSRect)rect
{
    NSData *data = nil;
    printingPage = pageNumber;
//    scaleDown = 1.0;
    data = [super dataWithEPSInsideRect:rect];
    return data;
}
/*******************************/
- (void)writeEPSInsideRect:(NSRect)aRect toPasteboard:(NSPasteboard *)pboard
{
    printingPage = pageNumber;
    scaleDown = 1.0;
   [super writeEPSInsideRect:aRect toPasteboard:pboard]; 
}
/*******************************/
- (NSArray *)hideButtons
{
    NSArray *subviewList = [self subviews];
//    id subview;
//    NSEnumerator *enum1 = [subviewList objectEnumerator];
 //   [self lockFocus];
    for (id subview in subviewList) {
//    while ((subview = [enum1 nextObject])) {
        if ([subview isKindOfClass:[NSButton class]])
            [subview setTransparent:YES];
    }
//    [self unlockFocus];
    return subviewList;
}
/*******************************/
- (void)restoreButtons:(NSArray *)viewList
{
//    id subview;
//    NSEnumerator *enum1 = [viewList objectEnumerator];
//    [self lockFocus];
    for (id subview in viewList) {
//    while ((subview = [enum1 nextObject])) {
        if ([subview isKindOfClass:[NSButton class]])
            [subview setTransparent:NO];
    }
//    [self unlockFocus];
}
/*******************************/
- (int)cStaff
{
    return cStaff;
}
/*******************************/
- (int)cMeasure
{
    return cMeasure;
}
/*******************************/
- (void)setCMeasure:(int)newMeasure
{
	cMeasure = newMeasure;
}
/*******************************/
- (float)cBeatPos
{
    return cBeatPos;
}
/*******************************/
- (float)scale
{
    return scale;
}
/*******************************/
- (void)setPageScale:(float)newScale
{
    if (newScale != scale) {
        [self scaleUnitSquareToSize:NSMakeSize((newScale / scale), (newScale / scale))];
        scale = newScale;
    }
}
/*******************************/
- (void)adjustToGrid:(CGFloat *)pos :(CGFloat)gSize
{
    float units;
	units = khRound (*pos / gSize);
    *pos =  (gSize * units);
}
/*******************************/
- (void)adjustToImageGrid:(id)theImage :(NSPoint *)thePoint
{
    CGFloat gridSize;
    if ([[score controller] gridOn]) {
        if ([theImage staffAssoc])
            gridSize = [[theImage staffAssoc] pointSize] / 8;
        else gridSize = 3.0;
        [self adjustToGrid:&(thePoint->x):gridSize];
        [self adjustToGrid:&(thePoint->y):gridSize];
    }
}
/*******************************/
- (void)adjustToImageGridY:(id)theImage :(NSPoint *)thePoint
{
    CGFloat gridSize;
    if ([[score controller] gridOn]) {
        if ([theImage staffAssoc])
            gridSize = [[theImage staffAssoc] pointSize] / 8;
        else gridSize = 3.0;
        [self adjustToGrid:&(thePoint->y):gridSize];
    }
}
/*******************************/
- (void)adjustToImageGridX:(id)theImage :(NSPoint *)thePoint
{
    CGFloat gridSize;
    if ([[score controller] gridOn]) {
        if ([theImage staffAssoc])
            gridSize = [[theImage staffAssoc] pointSize] / 8;
        else gridSize = 3.0;
        [self adjustToGrid:&(thePoint->x):gridSize];
    }
}
/*******************************/
- (NSRect)editRect
{
    return rectList[0];
}
/*******************************/
- (int)startStaffNum
{
    return startStaffNum;
}
/*******************************/
- (int)endStaffNum
{
    return endStaffNum;
}
/*******************************/
- (int)startMNum
{
    return startMNum;
}
/*******************************/
- (int)endMNum
{
    return endMNum;
}
/*******************************/
-(int)pageNumber
{
    return pageNumber;
}
/*******************************/
- (NSRect)editRectAt:(int)index
{
    return (rectList[index]);
}
/*******************************/
- (const NSRect *)rectList
{
    return &(rectList[0]);
}
/*******************************/
- (int)numRects
{
    return numRects;
}
/*******************************/
- (void)linkObjects:(ScoreView *)theScore
{
    score = theScore;
}
/*******************************/
/*******************************/
- (void)setScaleDown:(float)sd
{
	scaleDown = sd;
}
/*******************************/
/*******************************/
/*******************************/
/*******************************/
/*******************************/

- (void)beginDocument
{
	inPrint = YES;
    cPState = [score cPOn];
    if (cPState) [[score controller] setCPState:NO];
    [super beginDocument];
}
/*******************************/
- (void)endDocument
{
	inPrint = NO;
    [super endDocument];
    [[score controller] setCPState:cPState];

}
/*******************************/
- (void)beginPageInRect:(NSRect)r atPlacement:(NSPoint)loc
{
 	[self scaleUnitSquareToSize:NSMakeSize(scaleDown, scaleDown)];			
    [super beginPageInRect:r atPlacement:loc];
}
/*******************************/
- (void)endPage
{
	[self scaleUnitSquareToSize:NSMakeSize(1.0/scaleDown, 1.0/scaleDown)];		
    [super endPage];    
}
/*******************************/
//- (BOOL)knowsPageRange:(NSRangePointer)range
//{
 //   return NO;
//}
/*******************************/
- (BOOL)knowsPagesFirst:(int *)firstPageNum last:(int *)lastPageNum
{
	NSPrintInfo *pInfo = [[NSPrintOperation currentOperation] printInfo];
    scaleDown = [[[pInfo dictionary] objectForKey:NSPrintScalingFactor] floatValue];
    scaleDown = scaleDown / [score pageScale];
    return [score knowsPagesFirst:firstPageNum last:lastPageNum];
}
/*******************************/
- (NSPoint)locationOfPrintRect:(NSRect)aRect
{
    NSPoint origin = aRect.origin;
    NSRect theRect = aRect;
    NSPrintInfo *pInfo = [[NSPrintOperation currentOperation] printInfo];
    NSSize paperSize = [pInfo paperSize];
    float offset = 0.0;
    theRect.size.width = theRect.size.width * scaleDown;
    theRect.size.height = theRect.size.height * scaleDown;  
    offset = (printingPage % 2 == 0 ? [[score controller] evenMarginOffset] : [[score controller] oddMarginOffset]);
    switch([[score controller] pagePosition]) {
        case CENTRED_ON_PAGE:
             if ([pInfo orientation] == NSPaperOrientationLandscape) {
                origin.x = ((paperSize.width - theRect.size.width) / 2);
                origin.y = ((paperSize.height - theRect.size.height) / 2);
             }
            else {
                origin.x = ((paperSize.width - theRect.size.width) / 2);
                origin.y = ((paperSize.height - theRect.size.height) / 2);
            }
            break;
        case DRAW_FROM_TOP:
            if ([pInfo orientation] == NSPaperOrientationLandscape) 
                origin.y = (paperSize.height - theRect.size.height);
            else origin.y = (paperSize.height - theRect.size.height);
            origin.x = 0;
            break;
        case DRAW_FROM_ORIGIN:
            if ([pInfo orientation] == NSPaperOrientationLandscape) {
                origin.x = [pInfo leftMargin];
                origin.y = (paperSize.height - [pInfo topMargin]) - theRect.size.height;
            }
             else {
                origin.y = paperSize.height - (theRect.size.height + [pInfo topMargin]);
                origin.x = [pInfo leftMargin];
            }
            break;
    }
    if (offset != 0.0) origin.x -= offset; // added AUG 15/01
    return origin;
}
/*******************************/
- (NSRect)rectForPage:(int)page
{
    NSRect theRect;
    if ([[score controller] runAsDemo]) printingPage = 0;
    else printingPage = page - 1;
    theRect = [self bounds];
    return theRect;
}

/*******************************/
- (void)drawGuides
{
//    NSEnumerator *enum1;
//    id marker;
    float pos;
    NSImage *image;
    NSSize imageSize;
	NSRect pageBounds = [self bounds];
    float pHeight = NSMaxY([self bounds]);
    float pWidth = NSMaxX([self bounds]);
    NSScrollView *scrollView = [self enclosingScrollView];
    NSArray *hMarkers, *vMarkers;
    if (!scrollView) return;
    if ([scrollView hasVerticalRuler]) {
        [nathanColor set];
        hMarkers = [[scrollView horizontalRulerView] markers];
        vMarkers = [[scrollView verticalRulerView] markers];
//        enum1 = [hMarkers objectEnumerator];
 		if ([score multiPageDisplay]) {
            for (id marker in hMarkers) {
//			while ((marker = [enum1 nextObject])) {
				if (marker != nil) {
					image = [marker image];
					imageSize = [image size];
					if (imageSize.height == 20.0 && imageSize.width == 12.0) {
						pos = [marker markerLocation];
						if (pos >= multiPageStartX && pos <= multiPageStartX + pageBounds.size.width) {
                            [DRAWER PSDrawHGuide:pos-multiPageStartX :pHeight];
						}
					}
				}
			}
		}
		else {
            for (id marker in hMarkers) {
//			while ((marker = [enum1 nextObject])) {
				if (marker != nil) {
					image = [marker image];
					imageSize = [image size];
					pos = [marker markerLocation];
					if (imageSize.height == 20.0 && imageSize.width == 12.0) {
                        [DRAWER PSDrawHGuide:pos :pHeight];
					}
				}
			}
		}
//        enum1 = [vMarkers objectEnumerator];
//        while ((marker = [enum1 nextObject])) {
        for (id marker in vMarkers) {
          if (marker != nil) {
              pos = [marker markerLocation];
              [DRAWER PSDrawVGuide:pos :pWidth];
            }
        }
    }
}
/*******************************/
enum {VERTICAL = 0, HORIZONTAL};
/*******************************/
- (NSMutableArray *)vGuideList
{
    return vGuideList;
}
/*******************************/
- (NSMutableArray *)hGuideList
{
    return hGuideList;
}
/*******************************/
/* USED ONLY FOR TESTING */
/*******************************/
/*******************************/
- (BOOL)isTransparent
{
    return NO;
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    NSRect theFrame;
    theFrame = [self frame];
    if (scale != 1.0) {
        theFrame.origin.x = theFrame.origin.x / scale;
        theFrame.origin.y = theFrame.origin.y / scale;
        theFrame.size.height = theFrame.size.height / scale;
        theFrame.size.width = theFrame.size.width / scale;
    }
	if ([CONTROLLER activity] == EXPORTING_IPAD) {
		[aCoder encodeFloat:theFrame.origin.x forKey:@"theFrame.x"];
		[aCoder encodeFloat:theFrame.origin.y forKey:@"theFrame.y"];
		[aCoder encodeFloat:theFrame.size.width forKey:@"theFrame.w"];
		[aCoder encodeFloat:theFrame.size.height forKey:@"theFrame.h"];	   
		[aCoder encodeInt:pageNumber forKey:@"pageNumber"];
		[aCoder encodeInt:cStaff forKey:@"cStaff"];
		[aCoder encodeInt:cMeasure forKey:@"cMeasure"];
		[aCoder encodeFloat:cBeatPos forKey:@"cBeatPos"];
		[aCoder encodeObject:hGuideList forKey:@"hGuideList"];
		[aCoder encodeObject:vGuideList forKey:@"vGuideList"];   
}
else {

		[aCoder encodeRect:theFrame];
		[aCoder encodeValuesOfObjCTypes:"iiif",&pageNumber, &cStaff, &cMeasure,
			&cBeatPos];
		[aCoder encodeObject:hGuideList];
		[aCoder encodeObject:vGuideList];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    int activity = [CONTROLLER activity];
    int rVersion = [CONTROLLER readVersion];
    NSRect theFrame;
    
	if ([CONTROLLER importFromIPad] == YES) {
		theFrame.origin.x = [aDecoder decodeFloatForKey:@"theFrame.x"]; 	// WAS IOS_MULT;
		theFrame.origin.y = [aDecoder decodeFloatForKey:@"theFrame.y"];	// WAS IOS_MULT;
		theFrame.size.width = [aDecoder decodeFloatForKey:@"theFrame.w"];	// WAS IOS_MULT;
		theFrame.size.height = [aDecoder decodeFloatForKey:@"theFrame.h"];	// WAS IOS_MULT;
		theFrame.origin.x = 0.0;  // force this -- it may have been changed by multipage display settings..
        self = [super initWithFrame:theFrame];
        [self initVars];
        self = [super initWithFrame:theFrame];  // was self
		pageNumber = [aDecoder decodeIntForKey:@"pageNumber"];
		cStaff = [aDecoder decodeIntForKey:@"cStaff"];
		cMeasure = [aDecoder decodeIntForKey:@"cMeasure"];
		cBeatPos = [aDecoder decodeFloatForKey:@"cBeatPos"];
		if (activity == OPENING_FILE && rVersion < 118) {
			hGuideList = [[NSMutableArray alloc] initWithCapacity:2];
			vGuideList = [[NSMutableArray alloc] initWithCapacity:2];
		}
		else {
			hGuideList = [aDecoder decodeObjectForKey:@"hGuideList"];
			vGuideList = [aDecoder decodeObjectForKey:@"vGuideList"];
		}
	}
	else {
		theFrame = [aDecoder decodeRect];
		self = [super initWithFrame:theFrame];
        [self initVars];
		[aDecoder decodeValuesOfObjCTypes:"iiif",&pageNumber, &cStaff, &cMeasure,
			&cBeatPos];
		if (activity == OPENING_FILE && rVersion < 118) {
			hGuideList = [[NSMutableArray alloc] initWithCapacity:2];
			vGuideList = [[NSMutableArray alloc] initWithCapacity:2];
		}
		else {
            hGuideList = [aDecoder decodeObject];
            vGuideList = [aDecoder decodeObject];
		}
	}
    score = nil;
    scale = 1.0;
#ifdef NA_VERSION_3
    [self setMenu:[CONTROLLER scoreMenu]];
#endif
    return self;
}
/*******************************/
- (void)keyDown:(NSEvent *)theEvent
{
    [score keyDown:theEvent];
}
/*******************************/
- (BOOL)acceptsFirstResponder
{
    return YES;
}
/*******************************/
- (BOOL)acceptsFirstMouse:(NSEvent *)theEvent
{
    return YES;
}
/*******************************/
- (void)drawRulerPos:(NSPoint)location
{
    if ([score hasVerticalRuler]) {
        [self updateRulers:location];
    }
}
/*******************************/
- (BOOL)isOpaque
{
    return NO;
}
/*******************************/
- (float)multiPageStartX {return multiPageStartX; }
/*******************************/
- (void)setMultiPageStartX:(float)pos
{
	multiPageStartX = pos;
}
/*******************************/
- (const int *)pageNumList
{
    return &(pageList[0]);
}
/*******************************/
- (int)printingPage
{
	return printingPage;
}
/*******************************/
- (void)mouseMoved:(NSEvent *)theEvent
{
	NSPoint location;
	[super mouseMoved:theEvent];
	if ([score hasVerticalRuler]) {
		location = [theEvent locationInWindow];
		location = [self convertPoint:location fromView:nil];
        [self updateRulers:location];
    }
}
/*******************************/
- (void)checkRulerGuides
{
	if ([score hasVerticalRuler]) {
		if ([score multiPageDisplay]) [[score documentView] saveGuides];
		else [self saveGuides];
	}
}/*******************************/
- (void)adjustSlurExtra:(id)theImage :(NSEvent *)theEvent :(NSPoint *)cPos :(int)theMask :(int)slurControl
{
    BOOL waiting = YES;
    NSPoint prevPos;
//	NSRect theRect;
    [[score controller] setActivity:DRAGGING];
    prevPos = *cPos;
    [[score undoer] setUndoType:MOVE_IMAGE];
    [[score undoer] setNAScore:score];
    [[score undoer] copyImage:theImage];    
	[self drawRulerPos:*cPos];
    while (waiting) {
        theEvent = [[self window] nextEventMatchingMask:theMask];
        *cPos = [theEvent locationInWindow];
        *cPos = [self convertPoint:*cPos fromView:nil];
		[self drawRulerPos:*cPos];
        if (cPos->x != prevPos.x || cPos->y != prevPos.y) {
            [self checkScroll:*cPos];
            if (slurControl == 4) {
//				theRect = [theImage getExtendedEraseRect];				
//				[theImage adjustExtraCP:4 to:*cPos];
//				theRect = NSUnionRect(theRect, [theImage getExtendedEraseRect]);
//				[self setNeedsDisplayInRect:theRect];
            }
            else if (slurControl == 5) {
//				theRect = [theImage getExtendedEraseRect];				
//				[theImage adjustExtraCP:5 to:*cPos];
//				theRect = NSUnionRect(theRect, [theImage getExtendedEraseRect]);
//				[self setNeedsDisplayInRect:theRect];
            }
			prevPos = *cPos;
        }
        waiting = ([theEvent type] != NSEventTypeLeftMouseUp);
    }
    [self mouseUp:theEvent];
	[self updateRulers:NSZeroPoint];
    [[score controller] setActivity:NULL_ACTIVITY];
	//    [[score editor] adjustMovedImage:theImage]; /// KAH HERE 
    [self removeEditRectAndReset];
    [score setEditMode:JUST_MOVED];
}
- (float)startX { return startX; }
- (float)endX { return endX; }
/*******************************/
- (void)addHeaderTextToSelection
{
	NSRect lastRect;
	if (numRects > 0) {
		lastRect = rectList[numRects-1];
		[score addHeaderTextFromRect:lastRect];
	}
}
/*******************************/
- (void)clearRects { numRects = 0; }

/*******************************/
- (BOOL)gShift { return gShift;  }
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC PageView.......................................\n");
#endif

}
/*******************************/
#define MAX_FREEHANDPOINTS 32

/*******************************/
- (void)drawFreehandProc:(NSEvent *)theEvent :(int)theMask :(int)whichType
{
    NSEvent *nextEvent;
    NSPoint nextPos;
	NSPoint checkPoint;
    NSRect oldRect;
    int clickCount = 1;
    NWFreeGraphic *theImage;
    BOOL waiting = YES;
    float x1, y1, x2, y2;
    [[self window] setAcceptsMouseMovedEvents:YES];
	BOOL shiftKey = ([theEvent modifierFlags] & NSEventModifierFlagShift ? YES : NO);
//    [self lockFocus];
    startPoint = [theEvent locationInWindow];
    startPoint = [self convertPoint:startPoint fromView:nil];
    theMask = theMask | NSEventMaskMouseMoved;
    if ([score checkVABox:startPoint] == NO) {
        [self drawRulerPos:startPoint];
        x1 = startPoint.x;
        y1 = startPoint.y;
        x2 = x1;
        y2 = y1;
		checkPoint = startPoint;
        theImage = [[score chooser] createFreehand:x1 :y1 :x2 :y2 :whichType];
        activeImage = theImage;	// set as activeImage
		[theImage setDrawing:YES];
        oldRect = [score clearEditList];
		if (!NSIsEmptyRect(oldRect))
            [self setNeedsDisplayInRect:NSUnionRect(oldRect, [theImage getExtendedEraseRect])];
        else
            [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];
        [[[score controller] editList] addObject:theImage];
        [theImage setIsSelected:YES];
        while (waiting && clickCount < MAX_FREEHANDPOINTS) {
            nextEvent = [[self window] nextEventMatchingMask:theMask];
			shiftKey = ([nextEvent modifierFlags] & NSEventModifierFlagShift ? YES : NO);
            if ([nextEvent clickCount] >= 2) waiting = NO;
            nextPos = [nextEvent locationInWindow];
            nextPos = [self convertPoint:nextPos fromView:nil];
            [self drawRulerPos:nextPos];
            [self checkScroll:nextPos];
			if (shiftKey) constrainLine(checkPoint.x, checkPoint.y, &nextPos.x, &nextPos.y);
            if ([nextEvent type] == NSEventTypeLeftMouseUp) {
                clickCount++;
                if (clickCount == 2) {
                    [theImage setx2:nextPos.x];
                    [theImage sety2:nextPos.y];
                    [theImage calcOffsets2];
					checkPoint = nextPos;
                }
                else {
					[theImage addNewPoint:nextPos];
					checkPoint = nextPos;
				}
            }
            
            [theImage setDrawingPoint:nextPos];
            
            [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];
            [self setNeedsDisplayInRect:[theImage getExtendedEraseRect]];
            waiting = ([nextEvent clickCount] < 2);
        }
        [self mouseUp:theEvent];
        [theImage setDrawing:NO];
        activeImage = nil;
        [self updateRulers:NSZeroPoint];
        [score setEditMode:NULL_MODE];
    }
//    [self unlockFocus];
    [[self window] setAcceptsMouseMovedEvents:NO];
}
/*******************************/
- (void)redrawMultiplePages:(NWImage *)theImage :(NSRect)oldRect
{
	PageView *pView = [score findPageViewOfMeasure:[theImage measureNum]];
	[pView setNeedsDisplayInRect:NSUnionRect(oldRect, [theImage getExtendedEraseRect])];
	if ([theImage isSplitGraphic]) {
		PageView *pView2 = [score findPageViewOfMeasure:[(NWGraphics *)theImage measureNum2]];
		if (pView != pView2) {
			int pNum1 = [pView pageNumber];
			int pNum2 = [pView2 pageNumber];
			if (abs(pNum2 - pNum1) == 1) {
				[pView2 setNeedsDisplayInRect:NSUnionRect(oldRect, [theImage getExtendedEraseRect])];
			}
			else {
				int i;
				if (pNum2 > pNum1) {
					for (i = pNum1; i <= pNum2; ++i) {
						pView2 = [[score pageViewList] objectAtIndex:i];
						[pView2 setNeedsDisplayInRect:NSUnionRect(oldRect, [theImage getExtendedEraseRect])];
					}
				}
				else {
					for (i = pNum1; i >= pNum2; --i) {
						pView2 = [[score pageViewList] objectAtIndex:i];
						[pView2 setNeedsDisplayInRect:NSUnionRect(oldRect, [theImage getExtendedEraseRect])];
					}
				}
			}
		}
	}
	else [self setNeedsDisplayInRect:NSUnionRect(oldRect, [theImage getExtendedEraseRect])];
}
/*---------------------------------------*/
/*---------------------------------------*/
#define PLAYBACKMARKER_WIDTH 22.0
#define PLAYBACKMARKER_HEIGHT 28.0
#define PLAYBACKMARKER_HWIDTH 11.0
#define DEGREES_TO_RADIANS(angle) ((angle) / 180.0 * M_PI)


NSRect newCursorRect;


- (void)setPlayBackCursor:(CGRect)rect :(float)tempo :(float)bMult
{
    if ([PREFS smoothPlaybackCursor]) {

        if (oldPlaybackRect.origin.y == rect.origin.y) {
            float duration = 0.15;
            [CATransaction begin];
            [CATransaction setAnimationDuration:duration];
            [CATransaction setAnimationTimingFunction:[CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionLinear]];
            playbackCursor.frame = rect;
            [CATransaction commit];
        }
        else {
             [CATransaction begin];
            [CATransaction setAnimationDuration:0.0];
            playbackCursor.frame = rect;
            [CATransaction commit];
        }
    }
    else {
        CGContextRef  cgContext = [[NSGraphicsContext currentContext] CGContext];
        if (cgContext != nil) {
            newCursorRect = rect;
            [[NSColor blueColor] set];
            NSRectFill(rect);
            [self setNeedsDisplayInRect:newCursorRect];
            [self setNeedsDisplayInRect:oldPlaybackRect];
        }
    }
    oldPlaybackRect = rect;
}


@end
