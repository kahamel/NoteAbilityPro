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
#import "SmallPopUpButton.h"

@implementation SmallPopUpButton
static NSImage *menuImage = nil;
static NSImage *menuHImage = nil;
static BOOL isDown = NO;

- (void)mouseDown:(NSEvent *)theEvent
{
    isDown = YES;
    [super mouseDown:theEvent];
    isDown = NO;
    [self display];
}
- (BOOL)isFlipped { return NO; }
/*****************************/
- (void)drawRect:(NSRect)rects
{
    if (!menuImage) {
        menuImage = [NSImage imageNamed:@"menuDrop.tiff"];
        menuHImage = [NSImage imageNamed:@"menuDropH.tiff"];
    }
//    if (isDown)
//		[menuHImage drawAtPoint:NSMakePoint(0.0,0.0) fromRect:NSZeroRect operation:NSCompositeSourceAtop fraction:1.0];
//
//    else
//		[menuImage drawAtPoint:NSMakePoint(0.0,0.0) fromRect:NSZeroRect operation:NSCompositeSourceAtop fraction:1.0];
    NSRect buttonRect = NSMakeRect(0.0, 0.0, menuImage.size.width, menuImage.size.height);
    if (isDown) [menuHImage drawInRect:buttonRect];
    else [menuImage drawInRect:buttonRect];
}
/*****************************/
- (void)awakeFromNib
{
    if (!menuImage) {
        menuImage = [NSImage imageNamed:@"menuDrop.tiff"];
        menuHImage = [NSImage imageNamed:@"menuDropH.tiff"];
    }
}

@end
