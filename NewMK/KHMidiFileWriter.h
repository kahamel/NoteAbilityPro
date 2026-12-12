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
#import "midi_spec.h"
#import "KHMidiFileWriter.h"


@class KHScore;
@class KHNote;


@interface KHMidiFileWriter : NSObject
{
    double tempo;
    double timeScale;
    int currentTrack;
    int division;
    int currentCount;
    int lastTime;
    int quantaSize;
    BOOL evaluateTempo;
    
}
@property (nonatomic, weak) KHScore *score;


- (id)init;
- (int)writeHeader:(NSMutableData *)stream;
- (int)writeTrackStart:(NSMutableData *)stream :(NSString *)title;
- (int)writeBytes:(NSMutableData *)p :(const unsigned char *)bytes :(int)count;
- (int)writeByte:(NSMutableData *)p :(unsigned char)n;
- (int)writeShort:(NSMutableData *)p :(short)n;
- (int)writeLong:(NSMutableData *)p :(int)n;
- (int)writeChunkType:(NSMutableData *)p :(char *)buf;
- (int)writeVariableQuantity:(NSMutableData *)p :(int)n;
- (int)writeNoteOn:(NSMutableData*)stream :(unsigned char)keyNum :(unsigned char)velocity :(unsigned char)chan;
- (int)writeNoteOff:(NSMutableData*)stream :(unsigned char)keyNum :(unsigned char)chan;
- (int)writeProgramChange:(NSMutableData*)stream :(unsigned char)pc :(unsigned char)chan;
- (int)writeControlChange:(NSMutableData*)stream :(unsigned char)cc :(unsigned char)cv :(unsigned char)chan;
- (int)writeTimeSig:(NSMutableData*)stream :(NSString *)message;
- (int)writeKeySig:(NSMutableData*)stream :(NSString *)message;
- (int)writePitchBend:(NSMutableData*)stream :(int)value :(unsigned char)chan;
- (int)writeTempo:(NSMutableData *)stream :(int)beats_per_minute;
- (int)writeTime:(NSMutableData *)stream :(int)timeTag;
- (int)writeNoteToMidifile:(NSMutableData *)stream :(KHNote *)note :(int)defaultChan;
- (int)writeTrackEnd:(NSMutableData *)stream :(double)time;
- (int)writeFileEnd:(NSMutableData *)stream;
@end
