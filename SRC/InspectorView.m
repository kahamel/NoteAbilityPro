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

#import "InspectorView.h"
#import "RollingButtonCell.h"
#import "ButtonView.h"
#import "TaggedBox.h"
#import "NWAll.h"
#define MAX_VIEWS 20
#define NUMBER_VIEWS 4
static BOOL wasOpened[MAX_VIEWS] = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0};

@implementation InspectorView
/*
startegy..
 1) load all the views that are possible on this window
 and store them in an arraw (orderedViews) (have checks in the menus)
 2) load the visible views (in order) and indicate whether they are closed or open...
 
 
 
*/
/***********************/
- (id)initWithFrame:(NSRect)frameRect
{
    self = [super initWithFrame:frameRect];
    if (self) {
        visibleViews = [[NSMutableArray alloc] initWithCapacity:NUMBER_VIEWS];
        orderedViews = [[NSMutableArray alloc] initWithCapacity:NUMBER_VIEWS];
      maxHeight = 0.0;
        controlHeight = 24.0;
    }
	return self;
}
/*******************************/
#define SCREEN_MENU_HEIGHT 24.0
#define SLIGHT_INSET 4.0
- (void)goHome:sender
{
	NSInteger tag = [(NSButton *)sender tag];
    NSRect wFrame = [[self window] frame];
	NSRect screenRect = [[NSScreen mainScreen] frame];
	if (tag == 0) {
        wFrame.origin.x =  NSMaxX(screenRect) - (wFrame.size.width  + SLIGHT_INSET);
        wFrame.origin.y = NSMaxY(screenRect) - (wFrame.size.height + SCREEN_MENU_HEIGHT);
	}
	else {
        wFrame.origin.x = NSMaxX(screenRect) - (wFrame.size.width + SLIGHT_INSET);
        wFrame.origin.y =  NSMidY(screenRect) - wFrame.size.height;
	}
	[[self window] setFrame:wFrame display:YES animate:YES];    
}
/***********************/
- (void)loadView:(int)viewNum
{
    NSInteger index = NSNotFound;
    id aView = nil;
    if (viewNum < [orderedViews count]) {
        aView = [orderedViews objectAtIndex:viewNum];
        if (aView) index = [visibleViews indexOfObject:aView];
        if (index == NSNotFound) {
//            [self addView:viewNum];
//            [self engageButton:viewNum];
        }
    }	
}
/***********************/
- (void)setControlHeight:(float)topHeight
{
	controlHeight = topHeight;
}
/***********************/
- (void)loadControlView:(id)aView
{
	[aView setFrameOrigin:NSMakePoint(0.0,0.0)];
	[orderedViews addObject:aView];
}
/***********************/
- (int)activeButtons
{
    return (int)[orderedViews count];
}
/***********************/

- (void)loadControlView:(id)aView withImage:(NSImage *)mainImage andImage:(NSImage *)altImage andRolling:(NSImage *)rollingImage andTip:(NSString *)toolTip
{
    NSInteger count = [orderedViews count];
    if (count < MAX_VIEWS) {
        [aView setFrameOrigin:NSMakePoint(0.0,0.0)];
        [orderedViews addObject:aView];
        [(NSControl *)aView setTag:count];
		[aView setInspectorView:self];  // for links
    }
}
/***********************/
- (void)loadControlView:(id)aView withImage:(NSImage *)mainImage andImage:(NSImage *)altImage andRolling:(NSImage *)rollingImage
{
    [self loadControlView:aView withImage:mainImage andImage:altImage andRolling:rollingImage andTip:@""];
}
/***********************/
- (void)setInitialState
{
	NSRect wFrame = [[self window] frame];
	NSRect frame = [self  frame];
	float origSize = wFrame.size.height;
        controlHeight = wFrame.size.height - frame.size.height;
	wFrame.size.height = controlHeight;
	wFrame.origin.y += origSize - controlHeight;
	frame.size.height = 0.0;
//	[self setFrame:frame];
	controlWidth = frame.size.width - 6.0;
	[[self window] setFrame:wFrame display:YES animate:NO];
	[[self window] setMaxSize:NSMakeSize(controlWidth, maxHeight + controlHeight)];
	[[self window] setMinSize:NSMakeSize(controlWidth, controlHeight)];
}
/***********************/
- (void)collapseNoUpdate
{
	NSRect wFrame = [[self window] frame];
	float origSize = wFrame.size.height;
	float newSize;
	newSize = controlHeight + maxHeight;
	wFrame.size.height = newSize;
	wFrame.origin.y -= newSize - origSize;
	[[self window] setFrame:wFrame display:YES animate:NO];
}
/***********************/
- (void)remoteCollapse:(BOOL)yesOrNo
{
	if ([collapseButton state] != yesOrNo) {
		[collapseButton setState:yesOrNo];
		[self collapseFast:collapseButton];
	}
}
/***********************/
- (void)collapseFast:(id)sender
{
	NSRect wFrame = [[self window] frame];
	float origSize = wFrame.size.height;
	float newSize;
	if ([(NSButton *)sender state]) {
		wFrame.size.height = controlHeight;
		wFrame.origin.y += origSize - controlHeight;
		[[self window] setFrame:wFrame display:YES animate:NO];
	}
	else {
		newSize = controlHeight + maxHeight;
		wFrame.size.height = newSize;
		wFrame.origin.y -= newSize - origSize;
		[[self window] setFrame:wFrame display:YES animate:NO];
	}
}

/***********************/
- (void)collapse:sender
{
	NSRect wFrame = [[self window] frame];
	float origSize = wFrame.size.height;
	float newSize;
	if ([(NSButton *)sender state]) {
		wFrame.size.height = controlHeight;
		wFrame.origin.y += origSize - controlHeight;
		[[self window] setFrame:wFrame display:YES animate:YES];
	}
	else {
		newSize = controlHeight + maxHeight;
		wFrame.size.height = newSize;
		wFrame.origin.y -= newSize - origSize;
		[[self window] setFrame:wFrame display:YES animate:YES];
	}
}
/******************/
- (void)setPosition:(id)aView :(int)pos :(int)viewTag
{
    NSRect frame = [aView frame];
    NSRect vFrame;
    float height = frame.size.height;
    float ypos = 0.0;
    id checkView;
    NSEnumerator *enum1 = [visibleViews reverseObjectEnumerator];
    [self addSubview:aView];
    
    while ((checkView = [enum1 nextObject])) {
        if (viewTag < [(NSControl *)checkView tag]) {
            vFrame = [checkView frame];
            ypos += vFrame.size.height;
        }
        else {
            vFrame = [checkView frame];
            vFrame.origin.y += height;
            [checkView setFrame:vFrame];
        }
    }
    frame.origin.y = ypos;
    [aView setFrame:frame];
    [self addVisibleView:aView];
  }
/******************/
- (void)addVisibleView:(id)aView
 {
    id checkView;
    NSEnumerator *enum1 = [visibleViews objectEnumerator];
    int count = 0;
    while ((checkView = [enum1 nextObject])) {
        if ([(NSControl *)aView tag] < [(NSControl *)checkView tag]) {
            [visibleViews insertObject:aView atIndex:count];
            return;
        }
        else count++;
    }
    [visibleViews addObject:aView];
}
/******************/
- (id)findViewWithTag:(int)whichTag
{
    NSEnumerator *enum1 = [visibleViews objectEnumerator];
    id aView;
    while ((aView = [enum1 nextObject])) {
        if ([(NSControl *)aView tag] == whichTag) return aView;
    }
    return nil;
}
/******************/
- (void)removePane:(int)whichTag
{
    NSRect wFrame = [[self window] frame];
    NSRect frame = [self frame];
    NSRect cFrame;
    float vHeight;
    NSInteger index;
    id aView = [self findViewWithTag:whichTag];
    if (aView) {
        cFrame = [aView frame];
        vHeight = cFrame.size.height;
         [aView removeFromSuperview];
        index = [visibleViews indexOfObject:aView];
        NSLog(@"index of view is %ld", index);
        [self adjustPositionsAbove:(int)index];
        [visibleViews removeObject:aView];
        
        wFrame.size.height -= vHeight;
        wFrame.origin.y += vHeight;
        frame.size.height -= vHeight;
        maxHeight -= vHeight;
        if (wFrame.size.height < controlHeight) {
            wFrame.origin.y += wFrame.size.height - controlHeight;
            wFrame.size.height = controlHeight;
        }
        [[self window] setMaxSize:NSMakeSize(controlWidth, maxHeight + controlHeight)];
        [[self window] setFrame:wFrame display:YES animate:YES];
    }
}
/******************************/
- (void)doClick:sender
{	
	NSInteger tag = [sender selectedTag];
	id menuItem = [sender selectedItem];
	if ([(NSMenuItem *)menuItem state]) {
		[self showHideView:NO :(int)tag];
		[menuItem setState:NO];
	}
	else {
		[self showHideView:YES : (int)tag];
		[menuItem setState:YES];		
	}
}
/******************************/
#define BYTE_VALUE 256
- (void)configureViews:(int)cViews :(int)numItems
{
	register int i;
	BOOL visible = NO;
	NSMenuItem *mItem;
	unsigned short mask = 1;
	float windowChangeSize = 0.0;
    NSRect wFrame;
 	if ([collapseButton state]) {
		[self collapseNoUpdate];
		[collapseButton setState:NO];
	}
    wFrame = [[self window] frame];
	for (i = 1; i <= numItems; i++) {
 		mItem = (NSMenuItem *)([[controlMenu menu] itemAtIndex:i]);
		if (mask == BYTE_VALUE) {
			mask = 1;
			cViews = cViews >> 8;
		}
		visible = (cViews & mask);
		if (visible && ![mItem state]) {
			windowChangeSize += [self showHideViewNoUpdate:YES :(int)[mItem tag]];
			[mItem setState:YES];
		}
		else if (!visible && [mItem state]) {
  
			windowChangeSize += [self showHideViewNoUpdate:NO :(int)[mItem tag]];
			[mItem setState:NO];
 		}
		mask = mask << 1;
	}
	wFrame.origin.y -= windowChangeSize;
	wFrame.size.height += windowChangeSize;
	[[self window] setMaxSize:NSMakeSize(controlWidth, maxHeight + controlHeight)];
	[[self window] setFrame:wFrame display:YES animate:NO];
}
/******************************/
- (float)showHideViewNoUpdate:(BOOL)shouldShow :(int)tag
{
    NSRect wFrame = [[self window] frame];
    NSRect frame = [self frame];
    NSUInteger index;
    NSRect cFrame;
    float vHeight;
	id aView, matrix, cView;
    aView = [orderedViews objectAtIndex:tag];
    cFrame = [aView frame];
    vHeight = cFrame.size.height;
    cView = [aView tabView];
    matrix = [aView tabMatrix];
    if (cView) [cView selectFirstTabViewItem:self];
    if (matrix) [matrix selectCellAtRow:0 column:0];
    if (shouldShow) {
		wFrame.size.height += vHeight;
		wFrame.origin.y -= vHeight;
		frame.size.height += vHeight;
		maxHeight += vHeight;
		[self setPosition:aView :(int)[visibleViews count] :(int)[(NSControl *)aView  tag]];
		return vHeight;
    }
    else {
//        NSLog(@"about to hide tag %d", tag);
		aView = [orderedViews objectAtIndex:tag];
        
        if ([aView isHidden]) {
//            NSLog(@"it was hidden");
            [aView performShow];
            cFrame = [aView frame];
            maxHeight -= (cFrame.size.height - 22.0);
        }
        [aView removeFromSuperview];

        index = [visibleViews indexOfObject:aView];
		[self adjustPositionsAbove:(int)index];
        
		[visibleViews removeObject:aView];

 //       NSLog(@"since it is hidden this should just be 22");
		wFrame.size.height -= vHeight;
		wFrame.origin.y += vHeight;
		frame.size.height -= vHeight;
        
        
        
		maxHeight -= vHeight;
		if (wFrame.size.height < controlHeight) {
			wFrame.origin.y += wFrame.size.height - controlHeight;
			wFrame.size.height = controlHeight;
		}
		return (-vHeight);
    }
}
/******************************/
- (void)showHideView:(BOOL)shouldShow :(int)tag
{
    NSRect wFrame = [[self window] frame];
    NSRect frame = [self frame];
    NSInteger index;
    NSRect cFrame;
    float vHeight;
    id aView, matrix, cView;
    aView = [orderedViews objectAtIndex:tag];
    cFrame = [aView frame];
    vHeight = cFrame.size.height;
    cView = [aView tabView];
    matrix = [aView tabMatrix];
    
    if (cView) [cView selectFirstTabViewItem:self];
    if (matrix) [matrix selectCellAtRow:0 column:0];
    
 
    
    if (shouldShow) {
		wFrame.size.height += vHeight;
		wFrame.origin.y -= vHeight;
		frame.size.height += vHeight;
		maxHeight += vHeight;
		[self setPosition:aView :(int)[visibleViews count] :(int)[(NSControl *)aView  tag]];
    }
    else {
        if ([aView isHidden]) {
            [aView performShow];
            cFrame = [aView frame];
            maxHeight -= (cFrame.size.height - 22.0);

        }
		aView = [orderedViews objectAtIndex:tag];
        [aView removeFromSuperview];
        
		index = [visibleViews indexOfObject:aView];
		[self adjustPositionsAbove:(int)index];

		[visibleViews removeObject:aView];
        
		wFrame.size.height -= vHeight;
		wFrame.origin.y += vHeight;
		frame.size.height -= vHeight;
		maxHeight -= vHeight;
		if (wFrame.size.height < controlHeight) {
			wFrame.origin.y += wFrame.size.height - controlHeight;
			wFrame.size.height = controlHeight;
		}

    }
    [[self window] setMaxSize:NSMakeSize(controlWidth, maxHeight + controlHeight)];
    [[self window] setFrame:wFrame display:YES animate:NO];
}
/***********************/
- (void)loadControlView:(id)aView menuItem:(int)index visible:(BOOL)isVisible
{
	id mItem;
	NSUInteger count = [orderedViews count];
    if (count < MAX_VIEWS) {
        [aView setFrameOrigin:NSMakePoint(0.0,0.0)];
        [orderedViews addObject:aView];
        [(NSControl *)aView setTag:index];
		[aView setInspectorView:self];  // for links
		mItem = [[controlMenu menu] itemAtIndex:count+1];
		[(NSMenuItem *)mItem setTag:index];
		if (isVisible) [self loadView:mItem :index :isVisible];
	}
}
/***********************/
// THIS IS THE ROUTINE CALLED BY Controller

- (void)loadControlView:(id)aView menuItem:(int)index visible:(BOOL)isVisible collapse:(BOOL)shouldCollapse
{
	id mItem;
	NSUInteger count = [orderedViews count];
    if (count < MAX_VIEWS) {
        [aView setFrameOrigin:NSMakePoint(0.0,0.0)];
        [orderedViews addObject:aView];
        [(NSControl *)aView setTag:index];
		[aView setInspectorView:self];  // for links
		mItem = [[controlMenu menu] itemAtIndex:count+1];
		[(NSMenuItem *)mItem setTag:index];
		if (isVisible) {
			[self loadView:mItem :index :isVisible];
			if (shouldCollapse) {
                NSRect wFrame;
                float windowChangeSize = 0.0;
				wFrame = [[self window] frame];
				windowChangeSize = [aView performHide];
 				wFrame.origin.y += windowChangeSize;
				wFrame.size.height -= windowChangeSize;
				[[self window] setFrame:wFrame display:YES animate:YES];
            }
		}
	}
}
/***********************/
/***********************/
- (void)loadView:(id)mItem :(int)index :(BOOL)isVisible
{
    NSRect wFrame = [[self window] frame];
    NSRect frame = [self frame];
    NSRect cFrame;
    float vHeight;
    id aView, matrix, cView;
    aView = [orderedViews objectAtIndex:index];
    cFrame = [aView frame];
    vHeight = cFrame.size.height;
    cView = [aView tabView];
    matrix = [aView tabMatrix];
    if (cView) [cView selectFirstTabViewItem:self];
    if (matrix) [matrix selectCellAtRow:0 column:0];
    if (isVisible) {
		wFrame.size.height += vHeight;
		wFrame.origin.y -= vHeight;
		frame.size.height += vHeight;
		maxHeight += vHeight;
		[self setPosition:aView :(int)[visibleViews count] :(int)[(NSControl *)aView  tag]];
    }
	if (isVisible) [mItem setState:YES];
	else [mItem setState:NO];
	[[self window] setMaxSize:NSMakeSize(controlWidth, maxHeight + controlHeight)];
    [[self window] setFrame:wFrame display:YES animate:YES];
}
/************************/
- (void)adjustPositionsAbove:(int)index
{
    id view;
    int i;
    NSRect frame = [[visibleViews objectAtIndex:index] frame];
    float vHeight = frame.size.height;
    for (i = 0; i < index; i++) {
        view = [visibleViews objectAtIndex:i];
        frame = [view frame];
        frame.origin.y -= vHeight;
        [view setFrame:frame];
    }	
}
/************************/
- (void)calcViews:(int *)cViews :(int *)cVis
{
    id aView;
	NSInteger tag;
	BOOL hidden;
	NSEnumerator *enum1 = [visibleViews objectEnumerator];
    while ((aView = [enum1 nextObject])) {
		tag = [(NSControl *)aView tag];
		hidden = [aView isHidden];
		*cViews += (int)(pow(2, tag));
		if (hidden) *cVis += (int)(pow(2, tag));
	}
}
/************************/
- (void)viewDidCollapse:(id)view :(float)frameChange :(BOOL)update
{
 	NSInteger tag = [(NSControl *)view tag];
    id aView;
	NSEnumerator *enum1 = [visibleViews objectEnumerator];
	NSRect frame;
    NSRect wFrame = [[self window] frame];
    while ((aView = [enum1 nextObject])) {
		if ([(NSControl *)aView tag] == tag) break;
        frame = [aView frame];
        frame.origin.y -= frameChange;
        [aView setFrame:frame];
    }	
	wFrame.origin.y += frameChange;
	wFrame.size.height -= frameChange;
	if (update) [[self window] setFrame:wFrame display:YES animate:NO];
	maxHeight -= frameChange;
}	
/************************/
- (void)viewDidCollapse:(id)view :(float)frameChange
{
	NSInteger tag = [(NSControl *)view tag];
    id aView;
	NSEnumerator *enum1 = [visibleViews objectEnumerator];
	NSRect frame;
    NSRect wFrame = [[self window] frame];
    while ((aView = [enum1 nextObject])) {
		if ([(NSControl *)aView tag] == tag) break;
        frame = [aView frame];
        frame.origin.y -= frameChange;
        [aView setFrame:frame];
        
    }
    
    if (frameChange > 0) {
        NSLog(@"collapsing");
//        [view removeFromSuperview];
//       [self addSubview:view positioned:NSWindowAbove relativeTo:self];
     }
    else {
        NSLog(@"expanding");
    }
	wFrame.origin.y += frameChange;
	wFrame.size.height -= frameChange;
	[[self window] setFrame:wFrame display:YES animate:NO];
	maxHeight -= frameChange;
}	
/************************/
- (BOOL) isOpaque
{ 
	return NO;
}
/************************/
- (void)collapseAllExcept:(id)aView
{
	NSInteger i;
	BOOL isHidden;
	id view;
	float windowChangeSize = 0.0;
	NSRect wFrame = [[self window] frame];
	for (i = [visibleViews count] - 1; i >= 0; i--) {
		view = [visibleViews objectAtIndex:i];
		if (view != aView) {
			isHidden = [view isHidden];
			if (!isHidden) windowChangeSize -= [view performHide];
		}
	}
	wFrame.origin.y -= windowChangeSize;
	wFrame.size.height += windowChangeSize;
	[[self window] setFrame:wFrame display:YES animate:NO];
}
/************************/
- (void)collapseAll:sender
{
	NSInteger i;
	BOOL isHidden, wasHidden;
	id view;
	float windowChangeSize = 0.0;
	NSRect wFrame = [[self window] frame];
	if ([(NSButton *)sender state]) {
		for (i = 0; i < [visibleViews count]; i++) {
			view = [visibleViews objectAtIndex:i];
			wasHidden = wasOpened[i];
			if (wasHidden) windowChangeSize -= [view performShow];
		}
	}
	else {		
		for (i = [visibleViews count] - 1; i >= 0; i--) {
			view = [visibleViews objectAtIndex:i];
			isHidden = [view isHidden];
			wasOpened[i] = !isHidden;
			if (!isHidden) windowChangeSize -= [view performHide];
		}
	}
	wFrame.origin.y -= windowChangeSize;
	wFrame.size.height += windowChangeSize;
	[[self window] setFrame:wFrame display:YES animate:NO];
}

- (BOOL)collapseState { return [ collapseButton state]; }
/************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC InspectorView\n");
#endif	
	[visibleViews removeAllObjects];
	[orderedViews removeAllObjects];
}
/************************/
@end
