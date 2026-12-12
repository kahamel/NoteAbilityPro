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

#import "CircleTextFieldCell.h"

@implementation CircleTextFieldCell



- (id)init
{
    self = [super init];
    if (self) {
        
    }
    return self;
}

- (void)setTag:(NSInteger)t { tag = t; }

- (void)drawInteriorWithFrame:(NSRect)cellFrame inView:(NSView *)controlView
{
    [super drawInteriorWithFrame:cellFrame inView:controlView];
    
    NSRect drawRect = cellFrame;
    drawRect.size.width = 8.0;
    drawRect.size.height = 8.0;
    float difX = cellFrame.size.width - drawRect.size.width;
    float difY = cellFrame.size.height - drawRect.size.height;

    drawRect.origin.x += difX / 2.0;
    drawRect.origin.y += difY / 2.0;

     NSBezierPath *path = [NSBezierPath bezierPathWithOvalInRect:drawRect];
    [self setColorForTag];
    [path fill];
}
/***********************/
- (void)setColorForTag
{
    NSInteger staffNum = tag;
    if (staffNum < 10) {
        [[NSColor colorWithCalibratedRed:(staffNum * .1) green:0.0 blue:1.0 - (staffNum * .1) alpha:1.0] set];
    }
    else if (staffNum < 20) {
        [[NSColor colorWithCalibratedRed:1.0 green:((staffNum - 10) * .1) blue:((staffNum - 10) * .1)  alpha:1.0] set];
    }
    else if (staffNum < 30) {
        [[NSColor colorWithCalibratedRed:1.0 - ((staffNum - 20) * .1) green:1.0 - ((staffNum - 20) * .1) blue:1.0  alpha:1.0] set];
    }
    else if (staffNum < 40) {
        [[NSColor colorWithCalibratedRed:((staffNum - 30) * .1) green:0.0 blue:1.0 - ((staffNum - 30) * .1) alpha:1.0] set];
    }
    else if (staffNum < 50) {
        [[NSColor colorWithCalibratedRed:1.0 green:((staffNum - 40) * .1) blue:((staffNum - 40) * .1)  alpha:1.0] set];
    }
    else if (staffNum < 60) {
        [[NSColor colorWithCalibratedRed:1.0 - ((staffNum - 50) * .1) green:1.0 - ((staffNum - 50) * .1) blue:1.0  alpha:1.0] set];
    }
    else [[NSColor grayColor] set];
}
/***********************/

@end
