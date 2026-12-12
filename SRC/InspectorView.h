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


#import <Cocoa/Cocoa.h>

@interface InspectorView : NSView
{
	NSMutableArray *visibleViews;
	NSMutableArray *orderedViews;
	NSPopUpButton *controlMenu;
	NSButton *collapseButton;
	float maxHeight;
	float controlHeight;
	float controlWidth;
}

- (void)adjustPositionsAbove:(int)index;
- (void)setPosition:(id)aView :(int)pos :(int)viewTag;
- (void)doClick:(id)sender;
- (void)loadControlView:(id)aView;
- (void)collapse:(id)sender;
- (void)setControlHeight:(float)topHeight;
- (void)setInitialState;
- (void)loadView:(int)viewNum;
- (void)loadControlView:(id)aView withImage:(NSImage *)mainImage andImage:(NSImage *)altImage andRolling:(NSImage *)rollingImage;
- (void)loadControlView:(id)aView withImage:(NSImage *)mainImage andImage:(NSImage *)altImage andRolling:(NSImage *)rollingImage andTip:(NSString *)toolTip;
- (int)activeButtons;
- (void)addVisibleView:(id)aView;
- (void)removePane:(int)whichTag;
- (id)findViewWithTag:(int)whichTag;
- (void)goHome:sender;
- (void)viewDidCollapse:(id)view :(float)frameChange;
- (void)collapseAll:sender;
- (void)loadControlView:(id)aView menuItem:(int)index visible:(BOOL)isVisible;
- (void)showHideView:(BOOL)shouldShow :(int)tag;
- (void)loadView:(id)mItem :(int)index :(BOOL)isVisible;
- (void)viewDidCollapse:(id)view :(float)frameChange :(BOOL)update;
- (void)loadControlView:(id)aView menuItem:(int)index visible:(BOOL)isVisible collapse:(BOOL)shouldCollapse;
- (void)calcViews:(int *)cViews :(int *)cVis;
- (void)collapseAllExcept:(id)aView;
- (void)configureViews:(int)cViews :(int)numItems;
- (float)showHideViewNoUpdate:(BOOL)shouldShow :(int)tag;
- (void)collapseNoUpdate;
- (void)remoteCollapse:(BOOL)yesOrNo;
- (BOOL)collapseState;
- (void)collapseFast:(id)sender;
@end
