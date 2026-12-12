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

#import "RollingButtonCell.h"

@implementation RollingButtonCell

- (void)setRollingImage:(NSImage *)image
{
    [self setShowsBorderOnlyWhileMouseInside:YES];
    [self setBordered:NO];
    [self setHighlightsBy:NSPushInCellMask];
    tempImage = [self image];
    tempAImage = [self alternateImage];
    rollingImage = image;
}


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

- (void)resetImages
{
    [self setAlternateImage:tempAImage];
    [self setImage:tempImage];
    [[self controlView] display];
}
    
- (BOOL)trackMouse:(NSEvent *)theEvent inRect:(NSRect)cellFrame ofView:(NSView *)controlView untilMouseUp:(BOOL)untilMouseUp
{
    BOOL originalState = [self state];
    BOOL returnValue = [super trackMouse:theEvent inRect:cellFrame ofView:controlView untilMouseUp:NO];
    if (rollingImage) {
        if ([self state]) {
            [self setAlternateImage:tempAImage];
            [self setImage:tempImage];
		}
        else {
            if (originalState != [self state]) {
                [self setAlternateImage:rollingImage];
                [self setImage:rollingImage]; 
            }
        }
    }
    return returnValue;
}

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
//	[self setHighlighted:NO];
	[super drawWithFrame:cellFrame inView:controlView];
}
/***************************/
- (void)awakeFromNib
{
//	if ([[self title] isEqualToString:@"play"]) [self setRollingImage:[NSImage imageNamed:@"playRolling.tiff"]];
//	else if ([[self title] isEqualToString:@"playFrom"]) [self setRollingImage:[NSImage imageNamed:@"playFromRolling.tiff"]];
//	else if ([[self title] isEqualToString:@"pause"]) [self setRollingImage:[NSImage imageNamed:@"pauseRolling.tiff"]];
//	else if ([[self title] isEqualToString:@"readMidiFile"]) {
//		[self setRollingImage:[NSImage imageNamed:@"midiFileRoll.tiff"]];
//	}
	if ([[self title] isEqualToString:@"play"]) [self setRollingImage:[NSImage imageNamed:@"ltPlayEdgeRoll.tiff"]];
	else if ([[self title] isEqualToString:@"playFrom"]) [self setRollingImage:[NSImage imageNamed:@"ltPlayFromMidRoll.tiff"]];
	else if ([[self title] isEqualToString:@"pause"]) [self setRollingImage:[NSImage imageNamed:@"ltPauseRoll.tiff"]];
	else if ([[self title] isEqualToString:@"readMidiFile"]) {
		[self setRollingImage:[NSImage imageNamed:@"ltMidiFileRoll.tiff"]];
	}
	else [self setRollingImage:[NSImage imageNamed:@"tinyButtonLtBlue.tiff"]];
}
/***************************/

@end
