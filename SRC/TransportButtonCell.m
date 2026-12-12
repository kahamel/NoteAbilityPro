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

#import "TransportButtonCell.h"

@implementation TransportButtonCell

/******************************/
- (void)setRollingImage:(NSImage *)image
{
    [self setShowsBorderOnlyWhileMouseInside:YES];
    [self setBordered:NO];
    [self setHighlightsBy:NSPushInCellMask];
    tempImage = [self image];
    tempAImage = [self alternateImage];
    rollingImage = image;
}
/*
 - (void)setState:(BOOL)newState
{
	if ([[self title] isEqualToString:@"toolPlay"]) {
		[self setImage:[NSImage imageNamed:@"ltPlayEdge.tiff"]];
		[self setAlternateImage:[NSImage imageNamed:@"ltStopEdge.tiff"]];
	}
	else if ([[self title] isEqualToString:@"toolPlayFrom"]) {
		[self setImage:[NSImage imageNamed:@"ltPlayFromEdgeR.tiff"]];
		[self setAlternateImage:[NSImage imageNamed:@"ltStopEdgeR.tiff"]];
	}
	if ([[self title] isEqualToString:@"tempPlay"]) {
		[self setImage:[NSImage imageNamed:@"smPlay.tiff"]];
		[self setAlternateImage:[NSImage imageNamed:@"smStop.tiff"]];
	}
	else if ([[self title] isEqualToString:@"tempPlayFrom"]) {
		[self setImage:[NSImage imageNamed:@"smPlayFrom.tiff"]];
		[self setAlternateImage:[NSImage imageNamed:@"smStopMid.tiff"]];
	}
	[super setState:newState];
}
*/	
/***************************************/
- (void)setTransitionImages:(NSImage *)down :(NSImage *)up
{
	if (down) downImage = down;
	if (up) upImage = up;
}
/******************************/
- (void) mouseEntered:(NSEvent *)theEvent
{
    if (rollingImage) {
        if (![self state]) {
            [self setAlternateImage:rollingImage];
            [self setImage:rollingImage];
        }
    }
    [super mouseEntered:theEvent];
}
/***************************/
- (void) mouseExited:(NSEvent *)theEvent
{
    if (rollingImage) {
        [self setAlternateImage:tempAImage];
        [self setImage:tempImage];
    }
    [super mouseExited:theEvent];
	
}
/***************************/
- (void)drawWithFrame:(NSRect)cellFrame inView:(NSView *)controlView
{
	[self setHighlighted:NO];
	[super drawWithFrame:cellFrame inView:controlView];
}
/***************************/
- (void)resetImages
{
    [self setAlternateImage:tempAImage];
    [self setImage:tempImage];
    [[self controlView] display];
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
   if (! returnValue) {
	   if ([self state] == 0) {
		   [self setImage:tempImage];
		   [self setAlternateImage:tempAImage];		   
	   }
	   if ([self state] == 1) {
		   [self setImage:tempImage];
		   [self setAlternateImage:tempAImage];		   
	   }
   }
   else {
		if (rollingImage) {
			if ([self state]) {
				[self setAlternateImage:tempAImage];
				[self setImage:tempImage];
			}			
			else {
				[self setAlternateImage:rollingImage];
				[self setImage:rollingImage];
			}
		}
   }
    return returnValue;
}
/***************************************/
- (void)awakeFromNib
{
	if ([[self title] isEqualToString:@"newPlay"]) {
		[self setRollingImage:[NSImage imageNamed:@"ltPlayEdgeRoll.tiff"]];
		[self setTransitionImages:[NSImage imageNamed:@"ltPlayEdgeDep.tiff"] :[NSImage imageNamed:@"ltStopEdgeDep.tiff"]];
	}
	else if ([[self title] isEqualToString:@"newPlayFrom"]) {
		[self setRollingImage:[NSImage imageNamed:@"ltPlayFromMidRoll.tiff"]];
		[self setTransitionImages:[NSImage imageNamed:@"ltPlayFromMidDep.tiff"] :[NSImage imageNamed:@"ltStopMidDep.tiff"]];
	}
	else if ([[self title] isEqualToString:@"newPause"]) {
		[self setRollingImage:[NSImage imageNamed:@"ltPauseRoll.tiff"]];
		[self setTransitionImages:[NSImage imageNamed:@"ltPauseDep.tiff"] :[NSImage imageNamed:@"ltPauseHDep.tiff"]];
	}
//	else if ([[self title] isEqualToString:@"toolPlay"]) {
//		[self setRollingImage:[NSImage imageNamed:@"ltPlayEdgeRoll.tiff"]];
//		[self setTransitionImages:[NSImage imageNamed:@"ltPlayEdgeDep.tiff"] :[NSImage imageNamed:@"ltStopEdgeDep.tiff"]];
//	}
//	else if ([[self title] isEqualToString:@"toolPlayFrom"]) {
//		[self setRollingImage:[NSImage imageNamed:@"ltPlayFromEdgeRRoll.tiff"]];
//		[self setTransitionImages:[NSImage imageNamed:@"ltPlayFromEdgeRDep.tiff"] :[NSImage imageNamed:@"ltStopEdgeRDep.tiff"]];
//	}
//	else if ([[self title] isEqualToString:@"tempPlay"]) {
//		[self setRollingImage:[NSImage imageNamed:@"smPlayRoll.tiff"]];
//		[self setTransitionImages:[NSImage imageNamed:@"smPlayDep.tiff"] :[NSImage imageNamed:@"smStopDep.tiff"]];
//	}
//	else if ([[self title] isEqualToString:@"tempPlayFrom"]) {
//		[self setRollingImage:[NSImage imageNamed:@"smPlayFromRoll.tiff"]];
//		[self setTransitionImages:[NSImage imageNamed:@"smPlayFromDep.tiff"] :[NSImage imageNamed:@"smStopMidDep.tiff"]];
//	}
//	else if ([[self title] isEqualToString:@"tempPause"]) {
//		[self setTransitionImages:[NSImage imageNamed:@"smPauseDep.tiff"] :[NSImage imageNamed:@"smPauseHDep.tiff"]];
//	}
	else if ([[self title] isEqualToString:@"recorderRecord"]) {
		[self setRollingImage:[NSImage imageNamed:@"ltRecordRoll.tiff"]];
		[self setTransitionImages:[NSImage imageNamed:@"ltRecordDep.tiff"] :[NSImage imageNamed:@"ltRecordHDep.tiff"]];
	}
	else if ([[self title] isEqualToString:@"recorderPlay"]) {
		[self setRollingImage:[NSImage imageNamed:@"ltPlayMidRoll.tiff"]];
		[self setTransitionImages:[NSImage imageNamed:@"ltPlayMidDep.tiff"] :[NSImage imageNamed:@"ltPlayMidHDep.tiff"]];
	}
	else if ([[self title] isEqualToString:@"recorderPlayQ"]) {
		[self setRollingImage:[NSImage imageNamed:@"ltPlayQRoll.tiff"]];
		[self setTransitionImages:[NSImage imageNamed:@"ltPlayQDep.tiff"] :[NSImage imageNamed:@"ltPlayQHDep.tiff"]];
	}
}
/****************************/
+ (BOOL)prefersTrackingUntilMouseUp
{
	return YES;
}
/*
	if ([[self title] isEqualToString:@"newPlay"]) {
		[self setRollingImage:[NSImage imageNamed:@"newPlayEdgeRoll.tiff"]];
		[self setTransitionImages:[NSImage imageNamed:@"newPlayEdgeDep.tiff"] :[NSImage imageNamed:@"newStopEdgeDep.tiff"]];
	}
	else if ([[self title] isEqualToString:@"newPlayFrom"]) {
		[self  Image:[NSImage imageNamed:@"newPlayFromMidRoll.tiff"]];
		[self setTransitionImages:[NSImage imageNamed:@"newPlayFromMidDep.tiff"] :[NSImage imageNamed:@"newStopMidDep.tiff"]];
	}
	else if ([[self title] isEqualToString:@"newPause"]) {
		[self setRollingImage:[NSImage imageNamed:@"newPauseEdgeRoll.tiff"]];
		[self setTransitionImages:[NSImage imageNamed:@"newPauseEdgeDep.tiff"] :[NSImage imageNamed:@"newPauseEdgeHDep.tiff"]];
	}
	else if ([[self title] isEqualToString:@"toolPlay"]) {
		[self setRollingImage:[NSImage imageNamed:@"newPlayEdgeRoll.tiff"]];
		[self setTransitionImages:[NSImage imageNamed:@"newPlayEdgeDep.tiff"] :[NSImage imageNamed:@"newStopEdgeDep.tiff"]];
	}
	else if ([[self title] isEqualToString:@"toolPlayFrom"]) {
		[self setRollingImage:[NSImage imageNamed:@"newPlayFromEdgeRoll.tiff"]];
		[self setTransitionImages:[NSImage imageNamed:@"newPlayFromEdgeDep.tiff"] :[NSImage imageNamed:@"newStopEdgeRDep.tiff"]];
	}
	else if ([[self title] isEqualToString:@"tempPlay"]) {
		[self setRollingImage:[NSImage imageNamed:@"smPlayEdgeRoll.tiff"]];
		[self setTransitionImages:[NSImage imageNamed:@"smPlayEdgeDep.tiff"] :[NSImage imageNamed:@"smStopEdgeDep.tiff"]];
	}
	else if ([[self title] isEqualToString:@"tempPlayFrom"]) {
		[self setRollingImage:[NSImage imageNamed:@"smPlayFromMidRoll.tiff"]];
		[self setTransitionImages:[NSImage imageNamed:@"smPlayFromMidDep.tiff"] :[NSImage imageNamed:@"smStopMidDep.tiff"]];
	}
	else if ([[self title] isEqualToString:@"tempPause"]) {
		[self setRollingImage:[NSImage imageNamed:@"smPauseEdgeRoll.tiff"]];
		[self setTransitionImages:[NSImage imageNamed:@"smPauseEdgeDep.tiff"] :[NSImage imageNamed:@"smPauseEdgeHDep.tiff"]];
	}
	else if ([[self title] isEqualToString:@"recorderRecord"]) {
		[self setRollingImage:[NSImage imageNamed:@"recordRoll.tiff"]];
		[self setTransitionImages:[NSImage imageNamed:@"recordDep.tiff"] :[NSImage imageNamed:@"recordHDep.tiff"]];
	}
	else if ([[self title] isEqualToString:@"recorderPlay"]) {
		[self setRollingImage:[NSImage imageNamed:@"playRoll.tiff"]];
		[self setTransitionImages:[NSImage imageNamed:@"playDep.tiff"] :[NSImage imageNamed:@"playHDep.tiff"]];
	}
	else if ([[self title] isEqualToString:@"recorderPlayQ"]) {
		[self setRollingImage:[NSImage imageNamed:@"playQRoll.tiff"]];
		[self setTransitionImages:[NSImage imageNamed:@"playQDep.tiff"] :[NSImage imageNamed:@"playQHDep.tiff"]];
	}
}
*/
/***************************************/
@end
