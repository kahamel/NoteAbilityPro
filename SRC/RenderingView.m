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


#import "RenderingView.h"

@implementation RenderingView

- (id)initWithFrame:(NSRect)frame image:(NSImage *)theImage at:(NSPoint)fromOrigin
 {
    self = [super initWithFrame:frame];
    if (self) {
        _image = theImage;
		_origin = fromOrigin;
    }
    return self;
}

- (void)dealloc {
}

- (void)drawRect:(NSRect)rect 
{
    NSGraphicsContext *currentContext = [NSGraphicsContext currentContext];
	[currentContext saveGraphicsState];
	[(NSImageRep *)[[_image representations] objectAtIndex:0] drawAtPoint:_origin];
	[currentContext restoreGraphicsState];
}

- (BOOL)isOpaque {
    return NO;
}

- (BOOL)isFlipped {
    return NO;
}

@end
