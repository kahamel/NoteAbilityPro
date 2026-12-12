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

#import "TabControlView.h"
#import "TaggedBox.h"
#import "Controller.h"
#import "InspectorView.h"


@implementation TabControlView
/*******************************/
- (id)initWithFrame:(NSRect)frameRect
{
	if (!(self = [super initWithFrame:frameRect])) return nil;
	return self;
}
/*******************************/
- (void)changeTabView:sender
{
	NSString *label;
    NSInteger tag = [(NSButton *)[sender selectedCell] tag];
	NSEvent *event = [NSApp currentEvent];
    if (tabView) {
		if ([event modifierFlags] & NSEventModifierFlagControl) {
			[[taggedBox inspectorView] collapseAllExcept:taggedBox];
		}		
		label = [[tabView selectedTabViewItem] label]; // previous label
		if ([[[tabView tabViewItemAtIndex:tag] label] isEqualToString:label]) {
			if ([taggedBox isHidden]) {
				[toggleButton setState:YES];
				[taggedBox showHideTab:toggleButton];
			}
			else {
				[toggleButton setState:NO];
				[taggedBox showHideTab:toggleButton];
			}
		}
		else {
			[tabView selectTabViewItemAtIndex:tag];
			if ([taggedBox isHidden]) {
				[toggleButton setState:YES];
				[taggedBox showHideTab:toggleButton];
			}
		}
		
		if ([[[tabView tabViewItemAtIndex:tag] label] isEqualToString:@"Delete Page"]) {
			[CONTROLLER setDeletePage];
		}
		else if ([[[tabView tabViewItemAtIndex:tag] label] isEqualToString:@"Info"]) {
			[CONTROLLER findNextImage:self];
		}
		else if ([[[tabView tabViewItemAtIndex:tag] label] isEqualToString:@"Beams"]) {
			[[CONTROLLER beamView] loadNextBeam:self];
		}
		
    }
}
/*******************************/
- (id)toggleButton { return toggleButton; }
/*******************************/
- (void)awakeFromNib
{
    NSInteger i;
    NSInteger count = [[tabMatrix cells] count];
    for (i = 0; i < count; i++) {
        [[tabMatrix cellAtRow:0 column:i] setImagePosition:NSImageOverlaps];
        [[tabMatrix cellAtRow:0 column:i] setFont:[NSFont fontWithName:@"Helvetica" size:10.0]];
    }
}
/*******************************/
@end
