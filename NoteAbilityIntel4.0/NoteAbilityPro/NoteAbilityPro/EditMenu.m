//
//  EditMenu.m
//  NoteAbilityPro
//
/*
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
 */

#import "EditMenu.h"
#import "Drawer.h"
#import "NWAll.h"

@implementation EditMenu

- (void)drawRect:(NSRect)dirtyRect {
    [super drawRect:dirtyRect];
    [[NSColor colorWithCalibratedWhite:0.5 alpha:0.2] set];
    NSRectFill([self bounds]);
    [[NSColor grayColor] set];
    [DRAWER PSFrameRoundedRectWithWidth:[self bounds] :1.0 : 5.0];
}

@end
