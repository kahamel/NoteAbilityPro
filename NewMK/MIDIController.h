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



#import <Foundation/Foundation.h>



@interface MIDIController : NSObject


@property (nonatomic, strong) NSMutableArray *notes;
@property (nonatomic, strong) NSMutableArray *driversIn;
@property (nonatomic, strong) NSMutableArray *driversOut;
@property (nonatomic, weak) Player *player;

- (void)setupMidi;
- (void)getInputSources;
- (void)getOutputSources;
- (void)connectToInputDriverNumber:(NSInteger)whichDriver;
- (void)connectToOutputDriverNumber:(NSInteger)whichDriver;
- (void)midiNoteOnTestOnBank:(NSInteger)bank;
- (void)midiNoteOffTestOnBank:(NSInteger)bank;
- (void)shutDownMidi;
- (void)playMidiOnDevice:(Byte)status :(Byte)data1 :(Byte)data2 :(Byte)channel :(int)device; // for 3 byte messages
- (void)playMidiProgramOnDevice:(Byte)status :(Byte)data1 :(Byte)channel :(int)device; // for 2 byte messages


@end

