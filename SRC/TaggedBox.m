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

#import "TaggedBox.h"
#import "TabControlView.h"
#import "InspectorView.h"

extern  NSColor *backgroundColor;
/**********************************/
@implementation TaggedBox
/**********************************/
- (void)setTag:(int)newTag
{
    tag = newTag;
}
/**********************************/
- (id)init
{
	self = [super init];
    if (self) {
        isHidden = NO;
     }
	return self;
}
- (void)drawRect:(NSRect)rects
{
	[super drawRect:rects];
    [[NSColor colorWithCalibratedRed:0.9 green:0.9 blue:0.9 alpha:1.0] set];
    NSRectFill([self bounds]);
}

/**********************************/
- (void)awakeFromNib
{
	NSRect border = [self borderRect];
	collapseHeight = border.size.height - 22.0;
}
/**********************************/
- (void)setInspectorView:(id)inspector
{
	inspectorView = inspector;
}
/**********************************/
- (NSInteger)tag
{
    return tag;
}
/**********************************/
- (id)tabMatrix
{
    return tabMatrix;
}
/**********************************/
- (id)tabView
{
    return tabView;
}
/**********************************/
- (void)showHideTab:sender
{
	NSRect tabRect = [self frame];
	if (![sender state]) {
		[self setFrame:NSMakeRect(tabRect.origin.x, tabRect.origin.y, tabRect.size.width,  tabRect.size.height-collapseHeight)];
		[inspectorView viewDidCollapse:self :collapseHeight];
		isHidden = YES;
	}
	else {
		[self setFrame:NSMakeRect(tabRect.origin.x, tabRect.origin.y, tabRect.size.width,  tabRect.size.height+collapseHeight)];
		[inspectorView viewDidCollapse:self :-collapseHeight];
		isHidden = NO;
	}
}
/**********************************/
- (void)showHideTabNoUpdate:sender
{
	NSRect tabRect = [self frame];
	if (![sender state]) {
		[self setFrame:NSMakeRect(tabRect.origin.x, tabRect.origin.y, tabRect.size.width,  tabRect.size.height-collapseHeight)];
		[inspectorView viewDidCollapse:self :collapseHeight :NO];
		isHidden = YES;
	}
	else {
		[self setFrame:NSMakeRect(tabRect.origin.x, tabRect.origin.y, tabRect.size.width,  tabRect.size.height+collapseHeight)];
		[inspectorView viewDidCollapse:self :-collapseHeight :NO];
		isHidden = NO;
	}
}
/*******************************/
- (float)performHide
{
	NSRect tabRect = [self frame];
	[self setFrame:NSMakeRect(tabRect.origin.x, tabRect.origin.y, tabRect.size.width,  tabRect.size.height-collapseHeight)];
	[inspectorView viewDidCollapse:self :collapseHeight :NO];
	[[tabControl toggleButton] setState:NO];
	return collapseHeight;
}	
/*******************************/
- (float)performShow
{
	NSRect tabRect = [self frame];
	[self setFrame:NSMakeRect(tabRect.origin.x, tabRect.origin.y, tabRect.size.width,  tabRect.size.height+collapseHeight)];
	[inspectorView viewDidCollapse:self :-collapseHeight :NO];
	isHidden = NO;
	[[tabControl toggleButton] setState:YES];
	return -collapseHeight;
}
/*******************************/
- (id)inspectorView { return inspectorView; }
/*******************************/
- (float)collapseHeight
{
	return collapseHeight;
}
/*******************************/
- (BOOL)isHidden
{
	return isHidden;
}
/*******************************/
@end
