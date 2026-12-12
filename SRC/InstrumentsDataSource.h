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
#import "DLSAudioSystem.h"
/**************************/
/**************************/
@interface InstrumentsDataSource : NSObject <NSTableViewDataSource, NSTableViewDelegate>
{
    DLSAudioSystem* audioSystem;
}
/**************************/
/**************************/
- (id)initWithAudioSystem:(DLSAudioSystem*)newAudioSystem;
- (void)dealloc;
- (int)numberOfRowsInTableView:(NSTableView*)tableView;
- (id)tableView:(NSTableView*)tableView objectValueForTableColumn:(NSTableColumn*)column row:(int)rowIndex;
- (void)replaceAudioSystem:(id)newSystem;
- (int)findPatchNumber:(int)patchNum;
@end
