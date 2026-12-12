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

@interface GFWDController:NSObject <NSWindowDelegate>  /* Specify a superclass (eg: NSObject or NSView) */

{

	IBOutlet NSPanel *gfwdEditorPanel;
	IBOutlet NSScrollView *gfwdScrollView;
//	IBOutlet NSTextField *gf0;
//	IBOutlet NSTextField *gf1;
//	IBOutlet NSTextField *gf2;
//	IBOutlet NSScrollView *gs0;
//	IBOutlet NSScrollView *gs1;
//	IBOutlet NSScrollView *gs2;
	
	NSMutableArray *gfwdNameFields;
	NSMutableArray *gfwdCodeFields;
	NSMutableArray *fwdTypeArray;
	int lastRow;
	NSFont *editorFont;
	
}

- (void)addGFWD:(id)sender;
- (void)close:(id)sender;
- (void)load:(id)sender;
- (void)save:(id)sender;
- (void)clear:(id)sender;
- (void)addMacro:(id)sender;
- (void)addLFWD:(id)sender;
- (void)addFunction:(id)sender;

- (void)showEditor;
- (NSPanel *)gfwdEditorPanel;
- (void)loadNewGFWDWith:(NSString *)newString;
- (NSString *)findCodeWithName:(NSString *)str;
- (int)alreadyExists:(NSString *)newString;
- (float)durationOf:(NSString *)code;
- (float)calculateDurationOf:(NSString *)str;
- (int)dataCount;
- (void)setDataCount:(int)dc;
- (NSString *)nameAt:(int)index;
- (NSString *)codeAt:(int)index;
- (int)typeAt:(int)index;
- (void) syncWithScore:(GFWDStruct) gfwdData;
- (void)readGFWDLibrary:(NSString *)fileName;
- (void)appendNewGFWD:(NSString *)name :(NSString *)code :(int)type;
- (void)findLastRow;
- (void)updateCodeWithName:(NSString *)str with:(NSString *)data;
- (void)insertNewModule:(int)type;
- (void)loadNewLFWDWith:(NSString *)newString;

@end
