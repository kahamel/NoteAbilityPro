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
@class InstrumentData;


@interface InstrumentController : NSObject 
{

	IBOutlet NSView *view;
	IBOutlet NSTextField *staffNumber;
	IBOutlet NSTextField *label;
	IBOutlet NSTextField *abbrev;
	IBOutlet NSTextField *patchName;
	IBOutlet NSPopUpButton *keyMenu;
	IBOutlet NSPopUpButton *octaveMenu;
	InstrumentData *data;
    NSArray *topLevel;

	
}

- (IBAction)doDelete:(id)sender;
- (IBAction)shiftPosition:(id)sender;
- (IBAction)deleteLabel:(id)sender;


- (NSView *)view;
- (void)setAttributesFor:(int)sNum :(int)cat :(int)item;
- (void)setAttributesUsing:(InstrumentData *)data :(int)sNum;
- (void)setTranspositionFrom:(int)t;
- (void)setStaffNumTo:(int)sNum;
- (int)numStaves;
- (InstrumentData *)data;
- (NSTextField *)labelOutlet;
- (NSTextField *)abbrevOutlet;
- (void)setData:(InstrumentData *)d;

@end
