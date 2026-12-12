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


#import "InstrumentsDataSource.h"
/**************************/
/**************************/
@implementation InstrumentsDataSource
/**************************/
/**************************/
- (id)initWithAudioSystem:(DLSAudioSystem*)newAudioSystem
{
    audioSystem = newAudioSystem;
    return self;
}
/**************************/
- (void)replaceAudioSystem:(id)newSystem
{
	audioSystem = newSystem;
}
/**************************/
- (void)dealloc
{
}
/**************************/
/**************************/
- (int)numberOfRowsInTableView:(NSTableView*)tableView
{
    return [audioSystem instrumentCount];
}
/**************************/
- (int)findPatchNumber:(int)patchNum
{
	MusicDeviceInstrumentID instrumentID;
	MIDIInstrumentKH instrument;
	int maxCount = [audioSystem instrumentCount];
	int i;
	for (i = 0; i < maxCount; ++i) {
    	instrumentID = [audioSystem instrumentIDAtIndex:i];
    	instrument = [DLSAudioSystem instrumentIDToInstrumentKH:instrumentID];
		if (instrument.programChange + 1 == patchNum) return i;
	}
	return 0;
}
/**************************/
- (id)tableView:(NSTableView*)tableView objectValueForTableColumn:(NSTableColumn*)column row:(int)rowIndex
{
    MusicDeviceInstrumentID instrumentID = [audioSystem instrumentIDAtIndex:rowIndex];
    MIDIInstrumentKH instrument = [DLSAudioSystem instrumentIDToInstrumentKH:instrumentID];    
    NSString* text = @"";
	NSNumber* number;
	if ([[column identifier] isEqualToString:@"number"]) {
        number = [NSNumber numberWithInt:instrument.programChange + 1];
		return number;
    }	
	if ([[column identifier] isEqualToString:@"MSB"]) {
        number = [NSNumber numberWithInt:(instrument.bankData & 0x00FF)];
		return number;
    }	
    if ([[column identifier] isEqualToString:@"Name"]) {
        text = [audioSystem nameOfInstrument:instrumentID];
    }
    return text;
}
/**************************/
/**************************/
@end
