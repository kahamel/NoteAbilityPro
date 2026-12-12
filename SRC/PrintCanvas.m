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

/************
CONTENTS OF FILE:	implementation of PrintView (subClass of NSView)
*************/
/*********************************************************************/
#import "PrintCanvas.h"
#import "NWAll.h"

/*********************************************************************/
@implementation PrintCanvas

static NSInteger printingPage = 0;
extern BOOL inPrint;
static BOOL cPState;
static float scaleDown = 1.0;
static int savePage = 0;


extern NSRect updateRect;
extern int drawingPage;
/*********************************************************************/
- (id)initWithFrame:(NSRect)frameRect
{
    self = [super initWithFrame:frameRect];
    return self;
}
- (void)setShowIcon:(int)whichIcon { showIcon = whichIcon; }
- (int)showIcon { return showIcon; }

/*********************************************************************/
- (void)drawRect:(NSRect)rects
{
    Page *page;
	PageView *pView;
    updateRect = [self bounds];
    if ([NSGraphicsContext currentContextDrawingToScreen]) {
        NSLog(@"Drawing to screen - shouldn't be here");
	}
	else {
		drawingPage = (int)printingPage;
		page = [[score pageList] objectAtIndex:printingPage];
		pView = [[score pageViewList] objectAtIndex:printingPage];
		[pView ungrayNotes];	
		[[NSColor whiteColor] set];
		NSRectFill([self bounds]);
		[[NSColor blackColor] set];
		[page drawBackGroundGraphics];
		[page drawSystemStructure];
		[page drawPageNumber];
		[page drawSystemDividers];
		[page drawImages];
		[score checkBPFsCrossingPage:(int)printingPage];
		[score checkFWDsCrossingPage:(int)printingPage];
		[score checkDurationBarsCrossingPage:(int)printingPage];
		[score checkSplitGraphicsCrossingPage:(int)printingPage];
		[score printTextOnPage:(int)printingPage :self];
        [page drawSymbolText:self];
		[pView regrayNotes];
        if (showIcon) {
            NSImage *stamp = ( showIcon == NA_FILE ? [NSImage imageNamed:@"naStamp.png"] : [NSImage imageNamed:@"napStamp.png"]);;
            NSRect newRect;
            if (self.bounds.size.height > self.bounds.size.width) newRect = NSMakeRect(0, 0, self.bounds.size.width, self.bounds.size.width * 500.0 / 650.0);
            else newRect = NSMakeRect(0, 0, 650.0, 500.0);
            if (stamp) [stamp drawInRect:newRect fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0];
            NSFrameRectWithWidth(NSInsetRect([self bounds], 1.0, 1.0), 2.0);
        }
 	}
}
/*********************************************************************/
- (void)setNAScore:(ScoreView *)theScore { score = theScore; }
- (void)setPrintingPage:(int)pp { printingPage = pp; }
- (void)setScaleDown:(float)sd { scaleDown = sd; }
- (void)clearScore { score = nil; }
/*********************************************************************/
- (NSData *)dataWithPDFInsideRect:(NSRect)rect
{
    NSData *data = nil;
    printingPage = [score cPage];
    data = [super dataWithPDFInsideRect:rect];
    return data;
}
/*******************************/
- (void)writePDFInsideRect:(NSRect)aRect toPasteboard:(NSPasteboard *)pboard
{
    printingPage = [score cPage];
    scaleDown = 1.0;
   [super writePDFInsideRect:aRect toPasteboard:pboard]; 
}
/*******************************/
- (NSData *)dataWithEPSInsideRect:(NSRect)rect
{
    NSData *data = nil;
    printingPage = [score cPage];
//    scaleDown = 1.0;
    data = [super dataWithEPSInsideRect:rect];
    return data;
}
/*******************************/
- (void)writeEPSInsideRect:(NSRect)aRect toPasteboard:(NSPasteboard *)pboard
{
    printingPage = [score cPage];
    scaleDown = 1.0;
   [super writeEPSInsideRect:aRect toPasteboard:pboard]; 
}
/*******************************/

- (void)beginDocument
{
	inPrint = YES;
    cPState = [score cPOn];
	savePage = [score cPage];
    if (cPState) [[score controller] setCPState:NO];
//	[[score window] disableFlushWindow];
    [super beginDocument];
}

/*******************************/
- (void)endDocument
{
	inPrint = NO;
    [super endDocument];
    [[score controller] setCPState:cPState];
//	[[score window] enableFlushWindow];
	[score setDocumentViewToPage:savePage];
}
/*******************************/
- (void)beginPageInRect:(NSRect)r atPlacement:(NSPoint)loc
{
    inPrint = YES;
 	[self scaleUnitSquareToSize:NSMakeSize(scaleDown, scaleDown)];
    [super beginPageInRect:r atPlacement:loc];
}
/*******************************/
- (void)endPage
{
	[self scaleUnitSquareToSize:NSMakeSize(1.0/scaleDown, 1.0/scaleDown)];
    inPrint = NO;
    [super endPage];
}
/*******************************/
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
    if (offset != 0.0) origin.x -= offset; 
	return origin;
}
/*******************************/
- (NSRect)rectForPage:(NSInteger)page
{
    if ([[score controller] runAsDemo]) printingPage = 0;
    else printingPage = page - 1;
	[score setDocumentViewToPage:(int)printingPage];
    [self addSubview: [[score pageViewList] objectAtIndex:printingPage]];
	NSRect theRect = [[[score pageViewList] objectAtIndex:printingPage] bounds];
    theRect = [self bounds];
    return theRect;
}

- (BOOL)clipToBounds
{
    return NO;
}
/******************************/


@end
