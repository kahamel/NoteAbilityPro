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

#import "GFWDNoteController.h"
#import "NWAll.h"
#import "KHFieldEditor.h"

/***************************************/
/***************************************/
// tDurOff tName tPitch tVel tDur tP1 tP2 tP3 tP4 tP5
@implementation GFWDNoteController

static int gfwdCounter = 0;
/***************************************/
- (void)setChecks
{
	[pitchCheck setState:YES];
	[durCheck setState:YES];
	[velCheck setState:YES];
	[durCheck setState:YES];
	[par1Check setState:YES];
	[par2Check setState:YES];
	[par3Check setState:YES];
	[par4Check setState:YES];
	[par5Check setState:YES];
}
/***************************************/
- (void)toggleChecks:(id)sender
{
	BOOL state = [(NSButton *)sender state];
	NSInteger tag = [(NSButton *)sender tag];
	if (state == NO) {
		switch (tag) {
			case 2:
				[velCheck setState:NO];
			case 3:
				[durCheck setState:NO];
			case 4:
				[par1Check setState:NO];
			case 5:
				[par2Check setState:NO];
			case 6:
				[par3Check setState:NO];
			case 7:
				[par4Check setState:NO];
			case 8:
				[par5Check setState:NO];
				break;							
		}
	}
}
/***************************************/
- (void)fillDown:(id)sender
{
	NSInteger col = -1;
	NSString *val = nil;
	NSEnumerator *enum1;
	GFWDData *data;
	NSInteger tag = [(NSButton *)sender tag];
	switch (tag) {
		case 1: 
			col = [tableView columnWithIdentifier:@"tName"];
			val = [fillNameOutlet stringValue];
			break;
		case 2: 
			col = [tableView columnWithIdentifier:@"tPitch"];
			val = [fillPitchOutlet stringValue];
			break;
		case 3: 
			col = [tableView columnWithIdentifier:@"tVel"];
			val = [fillVelOutlet stringValue];
			break;
		case 4: 
			col = [tableView columnWithIdentifier:@"tDur"];
			val = [fillDurOutlet stringValue];
			break;
		case 5: 
			col = [tableView columnWithIdentifier:@"tP1"];
			val = [fillP1Outlet stringValue];
			break;
		case 6: 
			col = [tableView columnWithIdentifier:@"tP2"];
			val = [fillP2Outlet stringValue];
			break;
		case 7: 
			col = [tableView columnWithIdentifier:@"tP3"];
			val = [fillP3Outlet stringValue];
			break;
		case 8: 
			col = [tableView columnWithIdentifier:@"tP4"];
			val = [fillP4Outlet stringValue];
			break;
		case 9: 
			col = [tableView columnWithIdentifier:@"tP5"];
			val = [fillP5Outlet stringValue];
			break;			
	}
	if (col != -1 && val) {
		[tableView selectColumnIndexes:[NSIndexSet indexSetWithIndex:col] byExtendingSelection:NO];
		enum1 = [dataList objectEnumerator];
		while ((data = [enum1 nextObject])) [data setData:val atIndex:(int)col];
	}
	[tableView reloadData];
}
/***************************************/

- (BOOL)tableView:(NSTableView *)aTableView shouldEditTableColumn:(NSTableColumn *)aTableColumn row:(NSInteger)rowIndex
{
    if ([aTableView isEqual:tableView])
        [myFieldEditor setLastKnownColumn:(int)[[aTableView tableColumns] indexOfObject:aTableColumn] andRow:(int)rowIndex];
 	return YES;
}

/***************************************/
- (void)tableView:(NSTableView *)tableView setObjectValue:(id)object forTableColumn:(NSTableColumn *)tableColumn row:(NSInteger)row;
{
	if ([[tableColumn identifier] isEqualToString:@"tDurOff"]) [self setData:object :row :0];
	else if ([[tableColumn identifier] isEqualToString:@"tName"]) [self setData:object :row :1];
	else if ([[tableColumn identifier] isEqualToString:@"tPitch"]) [self setData:object :row :2];
	else if ([[tableColumn identifier] isEqualToString:@"tVel"]) [self setData:object :row :3];
	else if ([[tableColumn identifier] isEqualToString:@"tDur"]) [self setData:object :row :4];
	else if ([[tableColumn identifier] isEqualToString:@"tP1"]) [self setData:object :row :5];
	else if ([[tableColumn identifier] isEqualToString:@"tP2"]) [self setData:object :row :6];
	else if ([[tableColumn identifier] isEqualToString:@"tP3"]) [self setData:object :row :7];
	else if ([[tableColumn identifier] isEqualToString:@"tP4"]) [self setData:object :row :8];
	else if ([[tableColumn identifier] isEqualToString:@"tP5"]) [self setData:object :row :9];
}
/***************************************/
- (void)setData:(id)object :(NSInteger)rowIndex :(NSInteger)colIndex
{
	GFWDData *data;
	if (rowIndex < [dataList count]) {
		data = [dataList objectAtIndex:rowIndex];
		[data setData:object atIndex:colIndex];
	}
}
/***************************************/
- (NSInteger)numberOfRowsInTableView:(NSTableView*)tableView
{
	return [dataList count];
}
/***************************************/
- (id)tableView:(NSTableView*)tableView objectValueForTableColumn:(NSTableColumn*)column row:(NSInteger)rowIndex
{
	GFWDData *data;
	if (rowIndex < [dataList count]) {
		data = [dataList objectAtIndex:rowIndex];
		return [self getValueUsing:data fromTableColumn:column];
	}
	return @"";
}
/***************************************/
- (NSString *)getValueUsing:(GFWDData *)data fromTableColumn:(NSTableColumn*)column
{
	if ([[column identifier] isEqualToString:@"tDurOff"]) return [data getDataAt:0];
	else if ([[column identifier] isEqualToString:@"tName"]) return [data getDataAt:1];
	else if ([[column identifier] isEqualToString:@"tPitch"]) return [data getDataAt:2];
	else if ([[column identifier] isEqualToString:@"tVel"]) return [data getDataAt:3];
	else if ([[column identifier] isEqualToString:@"tDur"]) return [data getDataAt:4];
	else if ([[column identifier] isEqualToString:@"tP1"]) return [data getDataAt:5];
	else if ([[column identifier] isEqualToString:@"tP2"]) return [data getDataAt:6];
	else if ([[column identifier] isEqualToString:@"tP3"]) return [data getDataAt:7];
	else if ([[column identifier] isEqualToString:@"tP4"]) return [data getDataAt:8];
	else if ([[column identifier] isEqualToString:@"tP5"])return [data getDataAt:9];
	else return @"";
}
/***************************************/
- (void)loadSelectedNotes:(id)sender
{
	NSMutableArray *editList = [CONTROLLER editList];
	NSEnumerator *enum1 = [editList objectEnumerator];
	GFWDData *data;
	BOOL isFirst = YES;
	ScoreView *score = nil;
	id image, tempImage;
	int i, j;
	float startBeatPos = 0.0;
	[eList removeAllObjects];
	[dataList removeAllObjects];
	[self setChecks];
	while ((image = [enum1 nextObject])) {
		[image setPasteOffset:[EDITOR calcDurFrom:0 :0.0 to:[image measureNum] :[image beatPos] inScore:[image score]]];
		score = [image score];
	}
	for (i = 0; i < [editList count] - 1; ++i) {
		for (j = i; j < [editList count]; ++j) {
			if ([[editList objectAtIndex:j] pasteOffset] < [[editList objectAtIndex:i] pasteOffset]) {
				tempImage = [editList objectAtIndex:i];
				[editList replaceObjectAtIndex:i withObject:[editList objectAtIndex:j]];
				[editList replaceObjectAtIndex:j withObject:tempImage];
			}
		}
	}
	if (score) gfwdCounter = [score nextID];
	else gfwdCounter++;
	enum1 = [editList objectEnumerator];
	while ((image = [enum1 nextObject])) {
		if (isAnyNote([image routineCode])) {
			if (![image endsTie]) {
				if (isFirst) {
					startBeatPos = [image pasteOffset];
					isFirst = NO;
					[gfwdNameOutlet setStringValue:[NSString stringWithFormat:@"gEvent%d", gfwdCounter]];
				}
				if ([eList indexOfObject:image] == NSNotFound) {
					[eList addObject:image];					
					if ([image isGFWDNote]) {
						data = [[GFWDData alloc] initWithGFWDData:[image getGFWDData]];
						[gfwdNameOutlet setStringValue:[data gfwdName]];
					}
					else data = [[GFWDData alloc] initWithNote:image offset:[image pasteOffset] - startBeatPos name:[gfwdNameOutlet stringValue]];
					startBeatPos = [image pasteOffset];
					[dataList addObject:data];
				}
			}
		}
	}
	[tableView reloadData];
}
/***************************************/
- (void)clearSelectedNotes:(id)sender
{
	NSMutableArray *editList = [CONTROLLER editList];
	NSEnumerator *enum1 = [editList objectEnumerator];
	id image;
	while ((image = [enum1 nextObject])) {
		if (isAnyNote([image routineCode])) {
			if (![image endsTie]) {
				if ([image isGFWDNote]) {
					[image setIsGFWDNote:NO];
					[image setIsMainGFWDNote:NO];
					[image setGFWDData:nil];
				}
			}
		}
	}
}
/***************************************/
- (void)clearData:(id)sender
{
	if ([eList count]) {
		[eList removeAllObjects];
		[dataList removeAllObjects];
		[tableView reloadData];
		[myFieldEditor setLastKnownColumn:-1 andRow:-1];
	}	
}
/***************************************/
- (void)saveData:(id)sender
{
	NSEnumerator *enum1 = [eList objectEnumerator];
	NSEnumerator *enum2 = [dataList objectEnumerator];
	id image;
	BOOL isFirst = YES;
	GFWDData *data;
	[tableView deselectAll:self];
	while ((image = [enum1 nextObject])) {
		data = [enum2 nextObject];
		if (image && data) {
			if (isFirst) {
				[image setIsMainGFWDNote:YES];
				isFirst = NO;
			}
			else [image setIsMainGFWDNote:NO];
			[image setIsGFWDNote:YES];
			data = [self modifyDataUsingChecks:data];
			[image setGFWDData:data];
		}
	}
}
/***************************************/
- (GFWDData *)modifyDataUsingChecks:(GFWDData *)oldData
{
	GFWDData *newData = [[GFWDData alloc] initWithGFWDData:oldData];
	int i;
	for (i = 2 ; i < gfwdDataArraySize; ++i) {
		if (i == 2 && ![pitchCheck state]) [newData setData:@"" atIndex:i];
		if (i == 3 && ![velCheck state]) [newData setData:@"" atIndex:i];
		if (i == 4 && ![durCheck state]) [newData setData:@"" atIndex:i];
		if (i == 5 && ![par1Check state]) [newData setData:@"" atIndex:i];
		if (i == 6 && ![par2Check state]) [newData setData:@"" atIndex:i];
		if (i == 7 && ![par3Check state]) [newData setData:@"" atIndex:i];
		if (i == 8 && ![par4Check state]) [newData setData:@"" atIndex:i];
		if (i == 9 && ![par5Check state]) [newData setData:@"" atIndex:i];
	}
	return newData;
}	
/***************************************/
- (void)openGFWDNotePanel:(id)sender
{
	if ([gfwdNotePanel isVisible]) 	[gfwdNotePanel orderOut:self];
	else {
		[gfwdNotePanel setFloatingPanel:YES];
		[gfwdNotePanel orderFront:self];
	}
}
/***************************************/
- (BOOL)isVisible 
{
	return [gfwdNotePanel isVisible];
}
/***************************************/
- (NSPanel *)gfwdNotePanel
{
	return gfwdNotePanel;
}
/***************************************/
- (void)awakeFromNib
{
	eList = [[NSMutableArray alloc] initWithCapacity:8];
	dataList = [[NSMutableArray alloc] initWithCapacity:8];
}
/***************************************/
- (void)dealloc
{
	if (eList) {
		[eList removeAllObjects];
	}
	if (dataList) {
		[dataList removeAllObjects];
	}
}
/***************************************/
/***************************************/
/***************************************/
/***************************************/
- (id)windowWillReturnFieldEditor:(NSWindow *) aWindow toObject:(id) anObject
{
    if ([anObject isEqual:tableView])
    {
        if (!myFieldEditor)
        {
            myFieldEditor = [[KHFieldEditor alloc] init];
            [myFieldEditor setTableView:anObject];
        }
        return myFieldEditor;
    }
    else
    {
        return nil;
    }
}
/***************************************/
- (void)textDidChange:(NSNotification *)aNotification
{
//	[super textDidChange:aNotification];

}
/***************************************/
- (NSDragOperation) tableView: (NSTableView*) tableView
                 validateDrop: (id ) info
                  proposedRow: (int) row
        proposedDropOperation: (NSTableViewDropOperation) op
{
    int result = NSDragOperationNone;
	
    if (op == NSTableViewDropAbove) {
        result = NSDragOperationMove;
    }
	
    return (result);
	
} // validateDrop
/***************************************/
- (BOOL) tableView: (NSTableView *) view
        acceptDrop: (id ) info
               row: (NSInteger) row
     dropOperation: (NSTableViewDropOperation) op
{
    if (op == NSTableViewDropOn) {
        // replace existing
		
    } else if (op == NSTableViewDropAbove) {
        // add new
		
    } else {
        NSLog (@"unexpected operation (%lu) in %s", (unsigned long)op, __FUNCTION__);
    }
	return (YES);	
}
/***************************************/
@end
