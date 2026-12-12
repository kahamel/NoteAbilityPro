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

#import <Cocoa/Cocoa.h>
#import "NWTypes.h"
#import "GFWDData.h"
#import "KHFieldEditor.h"

@interface GFWDNoteController : NSObject
{
	IBOutlet NSTableView *tableView;
	IBOutlet NSPanel *gfwdNotePanel;
	IBOutlet NSTextField *gfwdNameOutlet;
	IBOutlet NSTextField *fillNameOutlet;
	IBOutlet NSTextField *fillPitchOutlet;
	IBOutlet NSTextField *fillVelOutlet;
	IBOutlet NSTextField *fillDurOutlet;
	IBOutlet NSTextField *fillP1Outlet;
	IBOutlet NSTextField *fillP2Outlet;
	IBOutlet NSTextField *fillP3Outlet;
	IBOutlet NSTextField *fillP4Outlet;
	IBOutlet NSTextField *fillP5Outlet;
	IBOutlet NSButton *pitchCheck;
	IBOutlet NSButton *velCheck;
	IBOutlet NSButton *durCheck;
	IBOutlet NSButton *par1Check;
	IBOutlet NSButton *par2Check;
	IBOutlet NSButton *par3Check;
	IBOutlet NSButton *par4Check;
	IBOutlet NSButton *par5Check;	
	NSMutableArray *eList;
	NSMutableArray *dataList;
	KHFieldEditor *myFieldEditor;
}
- (void)clearSelectedNotes:(id)sender;
- (void)loadSelectedNotes:(id)sender;
- (void)saveData:(id)sender;
- (void)clearData:(id)sender;
- (NSPanel *)gfwdNotePanel;
- (void)openGFWDNotePanel:(id)sender;
- (void)fillDown:(id)sender;
- (BOOL)isVisible;
- (NSString *)getValueUsing:(GFWDData *)data fromTableColumn:(NSTableColumn *)column;
- (void)setData:(id)object :(NSInteger)rowIndex :(NSInteger)colIndex;
- (void)toggleChecks:(id)sender;
- (void)setChecks;
- (GFWDData *)modifyDataUsingChecks:(GFWDData *)oldData;
@end
