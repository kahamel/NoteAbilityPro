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


#import "KHFieldEditor.h"

/***********************************/
#define NO_ROW -1
#define NO_COL -1
/***********************************/

@implementation KHFieldEditor

/***********************************/
- (id)initWithFrame:(NSRect)frameRect
{
	self = [super initWithFrame:frameRect];
	if (self) {
        lastRow = NO_ROW;
        lastCol = NO_COL;
        tableView = nil;
    }
	return self;
}
/***********************************/
- (void)setLastKnownColumn:(int)aCol andRow:(int)aRow
{
	lastRow = aRow;
	lastCol = aCol;
}
/***********************************/
- (void)setTableView:(NSTableView *)tv
{
	tableView = tv;
}
/***********************************/
- (void) keyDown:(NSEvent *) event
{
    int newRow = lastRow;
	int newCol = lastCol;
    switch ([event keyCode])
    {		
        case 126: // Up
            if (lastRow > 0)
				newRow = lastRow - 1;
            break;
		case 125: // Down
			if (lastRow < [tableView numberOfRows] - 1)
				newRow = lastRow + 1;
			break;
		case 123: // Left
		case 48: // TAB
			if (lastCol > 0)
				newCol = lastCol - 1;
			break;
		case 124: // Right
			if (lastCol < [tableView numberOfColumns] - 1)
				newCol = lastCol + 1;
			break;
		case 36: // return
			[tableView deselectAll:self];
			return;
		default:
			[super keyDown:event];
			return;
	}
	[tableView selectRowIndexes:[NSIndexSet indexSetWithIndex:newRow] byExtendingSelection:NO];
	[tableView editColumn:newCol row:newRow withEvent:nil select:YES];
	lastRow = newRow;
	lastCol = newCol;
}


@end
