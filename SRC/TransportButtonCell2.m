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

#import "TransportButtonCell2.h"

@implementation TransportButtonCell2

/***************************************/
- (void)setTransitionImages:(NSImage *)down :(NSImage *)up
{
    [self setBordered:NO];
    [self setHighlightsBy:NSPushInCellMask];
    tempImage = [self image];
    tempAImage = [self alternateImage];
	if (down) downImage = down;
	if (up) upImage = up;
}
/***************************/
- (void)drawWithFrame:(NSRect)cellFrame inView:(NSView *)controlView
{
	[self setHighlighted:NO];
	[super drawWithFrame:cellFrame inView:controlView];
}
/***************************************/
- (BOOL)trackMouse:(NSEvent *)theEvent inRect:(NSRect)cellFrame ofView:(NSView *)controlView untilMouseUp:(BOOL)untilMouseUp
{
	BOOL returnValue;
	BOOL originalState = [self state];
	if (originalState) {
		if (upImage) {
			[self setImage:upImage]; 
			[self setAlternateImage:upImage]; 
		}
	}
	else {
		if (downImage) {
			[self setImage:downImage]; 
			[self setAlternateImage:downImage];
		}
	}
	returnValue = [super trackMouse:theEvent inRect:cellFrame ofView:controlView untilMouseUp:NO];
	[self setImage:tempImage];
	[self setAlternateImage:tempAImage];		   
	return returnValue;
}
/***************************************/
- (void)awakeFromNib
{
	if ([[self title] isEqualToString:@"toolPlay"]) {
		[self setTransitionImages:[NSImage imageNamed:@"ltPlayEdgeDep.tiff"] :[NSImage imageNamed:@"ltStopEdgeDep.tiff"]];
	}
	else if ([[self title] isEqualToString:@"toolPlayFrom"]) {
		[self setTransitionImages:[NSImage imageNamed:@"ltPlayFromEdgeRDep.tiff"] :[NSImage imageNamed:@"ltStopEdgeRDep.tiff"]];
	}
	else if ([[self title] isEqualToString:@"tempPlay"]) {
		[self setTransitionImages:[NSImage imageNamed:@"smPlayDep.tiff"] :[NSImage imageNamed:@"smStopDep.tiff"]];
	}
	else if ([[self title] isEqualToString:@"tempPlayFrom"]) {
		[self setTransitionImages:[NSImage imageNamed:@"smPlayFromDep.tiff"] :[NSImage imageNamed:@"smStopMidDep.tiff"]];
	}
	else if ([[self title] isEqualToString:@"tempPause"]) {
		[self setTransitionImages:[NSImage imageNamed:@"smPauseDep.tiff"] :[NSImage imageNamed:@"smPauseHDep.tiff"]];
	}
}
/****************************/
+ (BOOL)prefersTrackingUntilMouseUp
{
	return YES;
}
/****************************/
@end
