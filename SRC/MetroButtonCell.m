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


#import "MetroButtonCell.h"
#import "RoutineCodes.h"


@implementation MetroButtonCell


- (void)awakeFromNib
{
	strongImage = [NSImage imageNamed:@"circle_red.tiff"];
	weakImage = [NSImage imageNamed:@"circle_blue.tiff"];
	midImage = [NSImage imageNamed:@"circle_orange.tiff"];
}

- (void)setStrength:(int)strength
{
	switch (strength) {
		case 0: [self setAlternateImage:strongImage]; break;
		case 1: [self setAlternateImage:midImage]; break;
		case 2: [self setAlternateImage:weakImage]; break;
	}
}

@end
