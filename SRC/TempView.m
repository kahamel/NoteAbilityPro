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

#import "TempView.h"
#import "ScoreView.h"
//#import "AMRollOverButton.h"


extern NSColor *backgroundColor;
#define NO_VIEW -1
#define ARRAY_START_SIZE 4
#define TRANSITION_TIME 0.5
#define TIMER_INTERVAL 0.01
#define FADE_ADDITION 0.2

enum {FADE_OFF = 0, FADE_DELAY, FADE_OUT, FADE_IN, FADE_DONE};

@implementation TempView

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
		viewArray = [[NSMutableArray alloc] initWithCapacity:ARRAY_START_SIZE];
		imageArray = [[NSMutableArray alloc] initWithCapacity:ARRAY_START_SIZE];
		currentView = NO_VIEW;
		transitionView = NO_VIEW;
    }
	return self;	
}
/***********************************/
/* add the view to the viewArray and grab the image and store it in the imageArray 
window flushing is disabled so that the image does not appear onscreen and our
view size is checked to make sure it is large enough to hold the image */
/***********************************/
- (void)addView:(NSView *)newView
{
	[viewArray addObject:newView];
}
/***********************************/
/* grabs the current view and stores it in the imageArray replacing the existing image */
/***********************************/
- (void)grabCurrentImage
{
	NSImage *anImage = [[NSImage alloc] initWithSize:[self bounds].size];
	[self display];
//	[self lockFocus];
//	NSBitmapImageRep *aBitmap = [[NSBitmapImageRep alloc] initWithFocusedViewRect:[self bounds]];
    NSBitmapImageRep *aBitmap = [NSBitmapImageRep alloc];
    [self cacheDisplayInRect:[self bounds] toBitmapImageRep:aBitmap];                                 
//	[self unlockFocus];
	[anImage addRepresentation:aBitmap];
	[imageArray replaceObjectAtIndex:currentView withObject:anImage];
}
/***********************************/
/* in case an external object (controller) wants to know the currentView number */
/***********************************/
- (int)currentView 
{
	return currentView;
}
/***********************************/
/* fades to a view number (no fade if the currentView is NO_VIEW) 
the image is grabbed and the timer is started
currentView is the previous view while transitionView is the nextView */
/***********************************/
- (void)setViewTo:(int)viewIndex
{
	NSEnumerator *enum1;
	NSView *sView;
	NSView *aView;
	if (viewIndex < [viewArray count] && viewIndex != currentView) {
		aView = [viewArray objectAtIndex:viewIndex];
		if (currentView == NO_VIEW) {
			[self addSubview:aView];
		}
		else {
			[[viewArray objectAtIndex:currentView] removeFromSuperview];
			[self addSubview:aView];
		}
		currentView = viewIndex;
		if (currentView == 2) {
			enum1 = [[aView subviews] objectEnumerator];
			while ((sView = [enum1 nextObject])) {
//				if ([sView isKindOfClass:[AMRollOverButton class]]) {
//					[(AMRollOverButton *)sView am_resetTrackingRect];
//				}
			}
		}
	}
}
/***********************************/
- (void)jumpViewTo:(int)viewIndex
{
	NSEnumerator *enum1;
	NSView *sView;
	NSView *aView;
	if (viewIndex < [viewArray count] && viewIndex != currentView) {
		aView = [viewArray objectAtIndex:viewIndex];
		if (currentView == NO_VIEW) {
			[self addSubview:aView];
		}
		else {
			[[viewArray objectAtIndex:currentView] removeFromSuperview];
			[self addSubview:aView];
		}
		currentView = viewIndex;
		if (currentView == 2) {
			enum1 = [[aView subviews] objectEnumerator];
			while ((sView = [enum1 nextObject])) {
//				if ([sView isKindOfClass:[AMRollOverButton class]]) {
//					[(AMRollOverButton *)sView am_resetTrackingRect];
//				}
			}
		}
	}
}
/***********************************/
- (void)updateRect:(NSRect)uRect fromPageView:(id)pView
{
	//	NSRect newRect = uRect;
	//	NSRect pRect = [pView bounds];
	//	newRect.origin.y = 0.0;
	//	newRect.size.height = 30.0;
	//	[self displayRectIgnoringOpacity:newRect];
}
/***********************************/
- (void)drawRect:(NSRect)rect 
{
    [backgroundColor set];
    NSRectFill([self bounds]);
    [[NSColor darkGrayColor] set];
    NSFrameRectWithWidth([self bounds], 0.5);
	[super drawRect:rect];
}
/***********************************/
- (void)awakeFromNib
{
//	[self setPostsBoundsChangedNotifications:YES];
//	[[NSNotificationCenter defaultCenter] addObserver:self
//	selector:@selector(boundsChanged:) name:NSViewBoundsDidChangeNotification object:nil];	
}
- (BOOL)acceptsFirstResponder {return YES;}
- (BOOL)acceptsFirstMouse:(NSEvent *)theEvent { return YES; }
/***********************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC TempView\n");
#endif	
	[imageArray removeAllObjects];
	[viewArray removeAllObjects];
}
/***********************************/
@end
