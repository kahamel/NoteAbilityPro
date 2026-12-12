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
#import "PreviewView.h"
//#import "Controller.h"
/************************************/

@implementation PreviewView

/*******************************/
/*******************************/
- (void)keyDown:(NSEvent *)theEvent
{
	[super keyDown:theEvent];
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
- (void)drawAllEditRects:(int)numRects :(int *)pList :(const NSRect *)rList last:(BOOL)drawLast
{
    register int i;
	ScoreView *score = (ScoreView *)[self enclosingScrollView];
	NSColor *sColor = [CONTROLLER selectionColour];
	NSMutableArray *pageViewList = [score pageViewList];
	PageView *pView;
	int max = (drawLast ? numRects+1 : numRects);
	for (i = 0; i < max; i++)  {
		pView = [pageViewList objectAtIndex:*pList];
//		[pView lockFocus];
		[sColor set];
        NSFrameRectWithWidth(*rList , 1.0);
//		[pView unlockFocus];
		rList++;
		pList++;
	}
}
/*******************************/
- (void)undrawEditRect:(int)numRects :(int *)pList :(const NSRect *)rList
{
    register int i;
//    NSRect allRects;
	ScoreView *score = (ScoreView *)[self enclosingScrollView];
	NSMutableArray *pageViewList = [score pageViewList];
	PageView *pView;
	for (i = 0; i < numRects; i++)  {
		pView = [pageViewList objectAtIndex:*pList];
		[pView setNeedsDisplayInRect:*rList];
		rList++;
		pList++;
	}
}

@end
